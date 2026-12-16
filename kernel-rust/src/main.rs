//! ChaseOS kernel seed, written from scratch in Rust.
//!
//! Stage 1 (this file): a `no_std`, zero-external-crate UEFI x86_64
//! binary. The firmware loads it from `EFI/BOOT/BOOTX64.EFI` on a USB
//! stick or in QEMU/OVMF. It proves the three things every later stage
//! stands on:
//!
//! 1. We control the machine from our own entry point (`efi_main`).
//! 2. We can talk to the human: UEFI text console + serial COM1.
//! 3. We can read the real firmware memory map and report usable RAM.
//!
//! It deliberately does NOT exit boot services yet, does not claim to
//! run the Chase agent, and does not replace the Alpine USB route,
//! which stays the working product. See `docs/kernel-rust.md` for the
//! staged roadmap (allocator, paging, interrupts, drivers, userland).
//!
//! Honesty rule inherited from Chase: say only what is verified. The
//! serial marker `CHASEOS_RUST_BOOT_OK` is printed only after the
//! banner and the memory-map report have actually been emitted, and
//! the QEMU test greps for exactly that marker.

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
    // Later fields exist; stage 1 needs nothing past GetMemoryMap.
}

#[repr(C)]
struct SystemTable {
    hdr: TableHeader,
    firmware_vendor: *const u16,
    firmware_revision: u32,
    _pad: u32,
    console_in_handle: EfiHandle,
    con_in: *mut c_void,
    console_out_handle: EfiHandle,
    con_out: *mut SimpleTextOutput,
    standard_error_handle: EfiHandle,
    std_err: *mut SimpleTextOutput,
    runtime_services: *mut c_void,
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
// Serial COM1 (0x3F8): the testable console. QEMU captures it with
// `-serial file:...`; on real hardware it is simply silent if absent.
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
// Console: every line goes to serial AND to the UEFI text console.
// ---------------------------------------------------------------------

static mut CON_OUT: *mut SimpleTextOutput = ptr::null_mut();

unsafe fn console_write(text: &str) {
    // UEFI console only here: some firmware (OVMF in QEMU) mirrors it
    // to serial, so also writing serial would double every line.
    // Serial carries only the boot marker and panics.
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

unsafe fn console_write_u64(mut value: u64) {
    let mut digits = [0u8; 20];
    let mut i = digits.len();
    if value == 0 {
        console_write("0");
        return;
    }
    while value > 0 {
        i -= 1;
        digits[i] = b'0' + (value % 10) as u8;
        value /= 10;
    }
    // digits[i..] is valid ASCII by construction.
    let text = core::str::from_utf8_unchecked(&digits[i..]);
    console_write(text);
}

// ---------------------------------------------------------------------
// Memory map: read the firmware's real map and summarise usable RAM.
// ---------------------------------------------------------------------

static mut MEMORY_MAP: [u8; 32 * 1024] = [0; 32 * 1024];

unsafe fn report_memory_map(boot_services: *mut BootServices) -> bool {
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
        console_write("memory map: GetMemoryMap failed\n");
        return false;
    }
    let entries = map_size / descriptor_size;
    let mut usable_pages: u64 = 0;
    let mut largest_region_pages: u64 = 0;
    for index in 0..entries {
        let desc = &*((ptr::addr_of!(MEMORY_MAP) as *const u8)
            .add(index * descriptor_size) as *const MemoryDescriptor);
        if desc.ty == EFI_CONVENTIONAL_MEMORY {
            usable_pages += desc.number_of_pages;
            if desc.number_of_pages > largest_region_pages {
                largest_region_pages = desc.number_of_pages;
            }
        }
    }
    console_write("memory map: ");
    console_write_u64(entries as u64);
    console_write(" regions, usable RAM ");
    console_write_u64(usable_pages * PAGE_BYTES / (1024 * 1024));
    console_write(" MiB, largest free region ");
    console_write_u64(largest_region_pages * PAGE_BYTES / (1024 * 1024));
    console_write(" MiB\n");
    true
}

// ---------------------------------------------------------------------
// Entry point. The firmware calls this; returning would hand control
// back to the boot manager, so stage 1 parks the CPU after reporting.
// ---------------------------------------------------------------------

#[no_mangle]
#[allow(private_interfaces)]
pub extern "efiapi" fn efi_main(_image: EfiHandle, system_table: *mut SystemTable) -> EfiStatus {
    unsafe {
        serial_init();
        if !system_table.is_null() {
            CON_OUT = (*system_table).con_out;
        }
        console_write("\nChaseOS kernel seed (Rust, from scratch) - stage 1\n");
        console_write("Alpine USB route stays the working product; this is the native track.\n");

        let mut ok = false;
        if !system_table.is_null() && !(*system_table).boot_services.is_null() {
            ok = report_memory_map((*system_table).boot_services);
        }
        if ok {
            console_write("next: allocator, paging, interrupts, drivers, userland for Chase.\n");
            console_write("CHASEOS_RUST_BOOT_OK\n");
            serial_write("CHASEOS_RUST_BOOT_OK\n");
        } else {
            console_write("CHASEOS_RUST_BOOT_FAIL\n");
            serial_write("CHASEOS_RUST_BOOT_FAIL\n");
        }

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
