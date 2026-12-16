//! ChaseOS kernel, written from scratch in Rust.
//!
//! Stage 2 (this file): a terminal-only operating system seed.
//! A `no_std`, zero-external-crate UEFI x86_64 binary. The firmware
//! loads it from `EFI/BOOT/BOOTX64.EFI` on a USB stick or in
//! QEMU/OVMF. There is no desktop, no windows and no mouse: the
//! whole system is a text terminal, like DOS or the Alpine terminal
//! edition, which is exactly the point Lucas asked for
//! (2026-12-16): "no se puede un sistema operativo de mero terminal?"
//! Yes, and this is it, growing stage by stage:
//!
//! 1. We control the machine from our own entry point (`efi_main`).
//! 2. We talk to the human: UEFI text console (mirrored to serial
//!    by firmware with a serial console, as OVMF does) plus direct
//!    serial markers. Input comes from the UEFI SimpleTextInput
//!    protocol only: the real keyboard on a PC, and the firmware
//!    serial terminal under OVMF, which is how the QEMU test types
//!    commands. Polling the UART too would double every keystroke.
//! 3. We read the real firmware memory map and report usable RAM.
//! 4. We run an interactive shell (`chase>`) with real commands:
//!    ayuda/help, memoria, eco/echo, version, quien, limpiar/clear,
//!    reiniciar and apagar (firmware ResetSystem).
//!
//! Honest limits, not hidden: this stage still lives on UEFI boot
//! services. It does NOT exit boot services yet, has no own disk or
//! network drivers, and does not run the Chase agent (the Go binary
//! needs a userland layer or a ported agent core). The Alpine USB
//! route stays the working product. See `docs/kernel-rust.md`.
//!
//! Honesty rule inherited from Chase: say only what is verified.
//! `CHASEOS_RUST_BOOT_OK` is printed only after the banner and the
//! memory-map report, `CHASEOS_RUST_TERMINAL_OK` only after the
//! first prompt is on screen, and the QEMU test sends real commands
//! over serial and greps for their real answers.

#![no_std]
#![no_main]

use core::arch::asm;
use core::ffi::c_void;
use core::panic::PanicInfo;
use core::ptr;

// ---------------------------------------------------------------------
// Minimal UEFI types (UEFI spec 2.x), defined by hand: zero crates.
// ---------------------------------------------------------------------

type EfiStatus = usize;
type EfiHandle = *mut c_void;
const EFI_SUCCESS: EfiStatus = 0;

#[repr(C)]
struct TableHeader {
    signature: u64,
    revision: u32,
    header_size: u32,
    crc32: u32,
    reserved: u32,
}

type EfiTextReset = unsafe extern "efiapi" fn(*mut SimpleTextOutput, bool) -> EfiStatus;
type EfiTextString = unsafe extern "efiapi" fn(*mut SimpleTextOutput, *const u16) -> EfiStatus;
type EfiTextFn = unsafe extern "efiapi" fn(*mut SimpleTextOutput) -> EfiStatus;

#[repr(C)]
struct SimpleTextOutput {
    reset: EfiTextReset,
    output_string: EfiTextString,
    test_string: EfiTextString,
    query_mode: *const c_void,
    set_mode: *const c_void,
    set_attribute: *const c_void,
    clear_screen: EfiTextFn,
    set_cursor_position: *const c_void,
    enable_cursor: *const c_void,
    mode: *mut c_void,
}

#[repr(C)]
#[derive(Clone, Copy)]
struct InputKey {
    scan_code: u16,
    unicode_char: u16,
}

type EfiInputReset = unsafe extern "efiapi" fn(*mut SimpleTextInput, bool) -> EfiStatus;
type EfiReadKeyStroke =
    unsafe extern "efiapi" fn(*mut SimpleTextInput, *mut InputKey) -> EfiStatus;

#[repr(C)]
struct SimpleTextInput {
    reset: EfiInputReset,
    read_key_stroke: EfiReadKeyStroke,
    wait_for_key: *mut c_void,
}

type EfiGetMemoryMap = unsafe extern "efiapi" fn(
    *mut usize, // MemoryMapSize (in/out)
    *mut MemoryDescriptor,
    *mut usize, // MapKey
    *mut usize, // DescriptorSize
    *mut u32,   // DescriptorVersion
) -> EfiStatus;

#[repr(C)]
struct BootServices {
    hdr: TableHeader,
    raise_tpl: *const c_void,
    restore_tpl: *const c_void,
    allocate_pages: *const c_void,
    free_pages: *const c_void,
    get_memory_map: EfiGetMemoryMap,
    // Later fields exist; this stage needs nothing past GetMemoryMap.
}

type EfiResetSystem = unsafe extern "efiapi" fn(usize, EfiStatus, usize, *mut c_void) -> !;
// Reset types: 0 = cold, 1 = warm, 2 = shutdown.
const EFI_RESET_COLD: usize = 0;
const EFI_RESET_SHUTDOWN: usize = 2;

#[repr(C)]
struct RuntimeServices {
    hdr: TableHeader,
    get_time: *const c_void,
    set_time: *const c_void,
    get_wakeup_time: *const c_void,
    set_wakeup_time: *const c_void,
    set_virtual_address_map: *const c_void,
    convert_pointer: *const c_void,
    get_variable: *const c_void,
    get_next_variable_name: *const c_void,
    set_variable: *const c_void,
    get_next_high_monotonic_count: *const c_void,
    reset_system: EfiResetSystem,
}

#[repr(C)]
struct SystemTable {
    hdr: TableHeader,
    firmware_vendor: *const u16,
    firmware_revision: u32,
    _pad: u32,
    console_in_handle: EfiHandle,
    con_in: *mut SimpleTextInput,
    console_out_handle: EfiHandle,
    con_out: *mut SimpleTextOutput,
    standard_error_handle: EfiHandle,
    std_err: *mut SimpleTextOutput,
    runtime_services: *mut RuntimeServices,
    boot_services: *mut BootServices,
    number_of_table_entries: usize,
    configuration_table: *mut c_void,
}

#[repr(C)]
#[derive(Clone, Copy)]
struct MemoryDescriptor {
    ty: u32,
    _pad: u32,
    physical_start: u64,
    virtual_start: u64,
    number_of_pages: u64,
    attribute: u64,
}

/// EfiConventionalMemory: RAM the OS may use freely.
const EFI_CONVENTIONAL_MEMORY: u32 = 7;
const PAGE_BYTES: u64 = 4096;

// ---------------------------------------------------------------------
// Serial COM1 (0x3F8): the testable console. QEMU captures it; on
// real hardware it is simply silent if the UART is absent.
// ---------------------------------------------------------------------

const COM1: u16 = 0x3F8;

unsafe fn outb(port: u16, value: u8) {
    asm!("out dx, al", in("dx") port, in("al") value, options(nomem, nostack));
}

unsafe fn inb(port: u16) -> u8 {
    let value: u8;
    asm!("in al, dx", out("al") value, in("dx") port, options(nomem, nostack));
    value
}

unsafe fn serial_init() {
    outb(COM1 + 1, 0x00); // interrupts off
    outb(COM1 + 3, 0x80); // DLAB on
    outb(COM1, 0x01); // divisor 1 -> 115200 baud
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x03); // 8N1, DLAB off
    outb(COM1 + 2, 0xC7); // FIFO on, clear, 14-byte threshold
    outb(COM1 + 4, 0x0B); // DTR + RTS + OUT2
}

unsafe fn serial_putc(byte: u8) {
    // Bounded wait: a missing UART must never hang the boot.
    for _ in 0..100_000 {
        if inb(COM1 + 5) & 0x20 != 0 {
            break;
        }
    }
    outb(COM1, byte);
}

unsafe fn serial_write(text: &str) {
    for byte in text.bytes() {
        if byte == b'\n' {
            serial_putc(b'\r');
        }
        serial_putc(byte);
    }
}

// ---------------------------------------------------------------------
// Console: every line goes to the UEFI screen AND to serial, so the
// terminal works the same on a real display and over a serial line.
// ---------------------------------------------------------------------

static mut CON_IN: *mut SimpleTextInput = ptr::null_mut();
static mut CON_OUT: *mut SimpleTextOutput = ptr::null_mut();
static mut BOOT_SERVICES: *mut BootServices = ptr::null_mut();
static mut RUNTIME_SERVICES: *mut RuntimeServices = ptr::null_mut();

unsafe fn console_write(text: &str) {
    let con_out = ptr::addr_of!(CON_OUT).read();
    if con_out.is_null() {
        return;
    }
    // ASCII -> UTF-16 on the stack, chunked. UEFI wants CRLF.
    let mut buf = [0u16; 128];
    let mut len = 0usize;
    let flush = |buf: &mut [u16; 128], len: &mut usize| {
        buf[*len] = 0;
        ((*con_out).output_string)(con_out, buf.as_ptr());
        *len = 0;
    };
    for byte in text.bytes() {
        if byte == b'\n' {
            buf[len] = b'\r' as u16;
            len += 1;
        }
        buf[len] = byte as u16;
        len += 1;
        if len >= buf.len() - 2 {
            flush(&mut buf, &mut len);
        }
    }
    if len > 0 {
        flush(&mut buf, &mut len);
    }
}

/// Print once, to the UEFI console. Firmware that has a serial
/// console (OVMF in QEMU, verified by the test) mirrors ConOut to
/// serial, so the shell is fully usable over a serial line there;
/// writing to the UART as well would double and interleave every
/// line. Direct serial output is reserved for boot markers and
/// panics. Input is polled from both keyboard and UART either way.
unsafe fn print(text: &str) {
    console_write(text);
}

unsafe fn print_u64(mut value: u64) {
    let mut digits = [0u8; 20];
    let mut i = digits.len();
    if value == 0 {
        print("0");
        return;
    }
    while value > 0 {
        i -= 1;
        digits[i] = b'0' + (value % 10) as u8;
        value /= 10;
    }
    // digits[i..] is valid ASCII by construction.
    let text = core::str::from_utf8_unchecked(&digits[i..]);
    print(text);
}

/// One keyboard byte from the UEFI console input, if a key is ready.
/// Scan-code-only keys (arrows, function keys) are ignored in this
/// stage; Enter arrives as '\r' and Backspace as 0x08.
unsafe fn keyboard_read_byte() -> Option<u8> {
    let con_in = ptr::addr_of!(CON_IN).read();
    if con_in.is_null() {
        return None;
    }
    let mut key = InputKey {
        scan_code: 0,
        unicode_char: 0,
    };
    let status = ((*con_in).read_key_stroke)(con_in, &mut key);
    if status != EFI_SUCCESS {
        return None; // EFI_NOT_READY: nobody pressed anything
    }
    if key.unicode_char != 0 && key.unicode_char < 128 {
        Some(key.unicode_char as u8)
    } else {
        None
    }
}

// ---------------------------------------------------------------------
// Memory map: read the firmware's real map and summarise usable RAM.
// ---------------------------------------------------------------------

static mut MEMORY_MAP: [u8; 32 * 1024] = [0; 32 * 1024];

unsafe fn report_memory_map() -> bool {
    let boot_services = ptr::addr_of!(BOOT_SERVICES).read();
    if boot_services.is_null() {
        print("memory map: no boot services\n");
        return false;
    }
    let mut map_size = 32 * 1024;
    let mut map_key: usize = 0;
    let mut descriptor_size: usize = 0;
    let mut descriptor_version: u32 = 0;
    let status = ((*boot_services).get_memory_map)(
        &mut map_size,
        ptr::addr_of_mut!(MEMORY_MAP) as *mut MemoryDescriptor,
        &mut map_key,
        &mut descriptor_size,
        &mut descriptor_version,
    );
    if status != EFI_SUCCESS || descriptor_size == 0 {
        print("memory map: GetMemoryMap failed\n");
        return false;
    }
    let entries = map_size / descriptor_size;
    let mut usable_pages: u64 = 0;
    let mut largest_region_pages: u64 = 0;
    for index in 0..entries {
        let desc = &*((ptr::addr_of!(MEMORY_MAP) as *const u8).add(index * descriptor_size)
            as *const MemoryDescriptor);
        if desc.ty == EFI_CONVENTIONAL_MEMORY {
            usable_pages += desc.number_of_pages;
            if desc.number_of_pages > largest_region_pages {
                largest_region_pages = desc.number_of_pages;
            }
        }
    }
    print("memory map: ");
    print_u64(entries as u64);
    print(" regions, usable RAM ");
    print_u64(usable_pages * PAGE_BYTES / (1024 * 1024));
    print(" MiB, largest free region ");
    print_u64(largest_region_pages * PAGE_BYTES / (1024 * 1024));
    print(" MiB\n");
    true
}

// ---------------------------------------------------------------------
// The terminal shell. Deliberately tiny and honest: every command
// listed in `ayuda` really runs; nothing is faked or stubbed.
// ---------------------------------------------------------------------

fn eq_ignore_case(a: &[u8], b: &str) -> bool {
    if a.len() != b.len() {
        return false;
    }
    a.iter()
        .zip(b.bytes())
        .all(|(x, y)| x.to_ascii_lowercase() == y)
}

unsafe fn print_help() {
    print("comandos:\n");
    print("  ayuda | help      esta lista\n");
    print("  memoria           RAM real segun el firmware\n");
    print("  eco <texto>       repite el texto\n");
    print("  version           que es este sistema\n");
    print("  quien             para quien y por que existe\n");
    print("  limpiar | clear   limpia la pantalla\n");
    print("  reiniciar         reinicia el equipo\n");
    print("  apagar            apaga el equipo\n");
}

unsafe fn execute(line: &[u8]) {
    // Trim spaces on both ends.
    let mut start = 0;
    let mut end = line.len();
    while start < end && line[start] == b' ' {
        start += 1;
    }
    while end > start && line[end - 1] == b' ' {
        end -= 1;
    }
    let line = &line[start..end];
    if line.is_empty() {
        return;
    }
    // First word is the command; the rest is its argument.
    let mut split = line.len();
    for i in 0..line.len() {
        if line[i] == b' ' {
            split = i;
            break;
        }
    }
    let cmd = &line[..split];
    let mut arg_start = split;
    while arg_start < line.len() && line[arg_start] == b' ' {
        arg_start += 1;
    }
    let arg = &line[arg_start..];

    if eq_ignore_case(cmd, "ayuda") || eq_ignore_case(cmd, "help") || eq_ignore_case(cmd, "?") {
        print_help();
    } else if eq_ignore_case(cmd, "memoria") || eq_ignore_case(cmd, "memory") {
        report_memory_map();
    } else if eq_ignore_case(cmd, "eco") || eq_ignore_case(cmd, "echo") {
        // arg is typed ASCII by construction of the line editor.
        print(core::str::from_utf8_unchecked(arg));
        print("\n");
    } else if eq_ignore_case(cmd, "version") {
        print("ChaseOS Rust etapa 2: sistema de mero terminal, no_std, cero crates.\n");
        print("Sin escritorio: consola UEFI + serial. Alpine sigue siendo el producto.\n");
    } else if eq_ignore_case(cmd, "quien") {
        print("ChaseOS nace para equipos humildes: terminal liviana, sin gasto,\n");
        print("software libre, de Lucas Mateo Tabares Franco para quien lo necesite.\n");
    } else if eq_ignore_case(cmd, "limpiar") || eq_ignore_case(cmd, "clear") {
        let con_out = ptr::addr_of!(CON_OUT).read();
        if !con_out.is_null() {
            ((*con_out).clear_screen)(con_out);
        }
    } else if eq_ignore_case(cmd, "reiniciar") || eq_ignore_case(cmd, "apagar") {
        let runtime = ptr::addr_of!(RUNTIME_SERVICES).read();
        if runtime.is_null() {
            print("sin runtime services: no puedo reiniciar ni apagar\n");
            return;
        }
        let kind = if eq_ignore_case(cmd, "apagar") {
            print("apagando...\n");
            EFI_RESET_SHUTDOWN
        } else {
            print("reiniciando...\n");
            EFI_RESET_COLD
        };
        ((*runtime).reset_system)(kind, EFI_SUCCESS, 0, ptr::null_mut());
    } else if eq_ignore_case(cmd, "salir") || eq_ignore_case(cmd, "exit") {
        print("esto es el sistema: no hay escritorio al que salir.\n");
        print("Usa reiniciar o apagar. Escribe ayuda para ver comandos.\n");
    } else {
        print("comando no conocido: ");
        print(core::str::from_utf8_unchecked(cmd));
        print("\nEscribe ayuda para ver los comandos reales.\n");
    }
}

unsafe fn shell() -> ! {
    let mut line = [0u8; 128];
    let mut len = 0usize;
    let mut last_was_cr = false;
    print("chase> ");
    // Marker only after the first prompt is really on screen/serial.
    serial_write("CHASEOS_RUST_TERMINAL_OK\n");
    loop {
        // One input source only: the UEFI console input. On a real
        // PC that is the keyboard; under OVMF it also carries the
        // serial terminal, which is how the QEMU test types. Polling
        // the UART as well would deliver every serial keystroke
        // twice and interleave commands (caught by the QEMU test).
        let byte = keyboard_read_byte();
        let byte = match byte {
            Some(b) => b,
            None => {
                asm!("pause", options(nomem, nostack));
                continue;
            }
        };
        if byte == b'\n' && last_was_cr {
            last_was_cr = false;
            continue; // CRLF counts as one Enter
        }
        last_was_cr = byte == b'\r';
        match byte {
            b'\r' | b'\n' => {
                print("\n");
                execute(&line[..len]);
                len = 0;
                print("chase> ");
            }
            0x08 | 0x7f => {
                if len > 0 {
                    len -= 1;
                    print("\x08 \x08");
                }
            }
            0x20..=0x7e => {
                if len < line.len() {
                    line[len] = byte;
                    len += 1;
                    let buf = [byte];
                    print(core::str::from_utf8_unchecked(&buf));
                }
            }
            _ => {} // control bytes and accents: later stage, ignored
        }
    }
}

// ---------------------------------------------------------------------
// Entry point. The firmware calls this; stage 2 never returns,
// because the terminal IS the system.
// ---------------------------------------------------------------------

#[no_mangle]
#[allow(private_interfaces)]
pub extern "efiapi" fn efi_main(_image: EfiHandle, system_table: *mut SystemTable) -> EfiStatus {
    unsafe {
        serial_init();
        if !system_table.is_null() {
            CON_IN = (*system_table).con_in;
            CON_OUT = (*system_table).con_out;
            BOOT_SERVICES = (*system_table).boot_services;
            RUNTIME_SERVICES = (*system_table).runtime_services;
        }
        print("\nChaseOS Rust - sistema de mero terminal (etapa 2)\n");
        print("Sin escritorio ni ventanas: consola, teclado y serial.\n");
        print("Alpine USB sigue siendo el producto; esta es la via nativa.\n");

        if report_memory_map() {
            print("Escribe ayuda y pulsa Enter.\n");
            serial_write("CHASEOS_RUST_BOOT_OK\n");
            shell();
        }
        print("CHASEOS_RUST_BOOT_FAIL\n");
        serial_write("CHASEOS_RUST_BOOT_FAIL\n");
        loop {
            asm!("hlt", options(nomem, nostack));
        }
    }
}

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
    unsafe {
        serial_write("\nCHASEOS_RUST_PANIC\n");
        loop {
            asm!("hlt", options(nomem, nostack));
        }
    }
}
