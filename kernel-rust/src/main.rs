//! ChaseOS kernel, written from scratch in Rust.
//!
//! Stage 3: a terminal-only operating system that now stands on its
//! own. A `no_std`, zero-external-crate UEFI x86_64 binary. The
//! firmware loads it from `EFI/BOOT/BOOTX64.EFI`; after a short
//! banner it calls `ExitBootServices` and the firmware is gone:
//!
//! 1. Own memory: a bump allocator over the largest conventional
//!    RAM region from the firmware memory map (command `asignador`
//!    allocates, writes a pattern and verifies it, live).
//! 2. Own screen: text rendered by hand into the GOP framebuffer
//!    with a built-in 5x7 font (uppercase on screen; serial keeps
//!    the exact text). No firmware console after the exit.
//! 3. Own input: PS/2 keyboard polling (scancode set 1) plus the
//!    COM1 serial line, both polled directly. No interrupts yet:
//!    stage 4 brings the IDT, timer and paging.
//! 4. Interactive shell (`chase>`): ayuda/help, memoria, asignador,
//!    eco/echo, version, quien, limpiar/clear, reiniciar, apagar
//!    (runtime services stay valid after ExitBootServices).
//!
//! Honest limits, not hidden: no paging/IDT of our own yet, no disk
//! or network drivers, no filesystem, no userland, and the Chase Go
//! agent does not run on bare metal. The Alpine USB route stays the
//! working product. See `docs/kernel-rust.md`.
//!
//! Honesty rule inherited from Chase: markers are printed only when
//! true. `CHASEOS_RUST_EXIT_BOOT_OK` goes out over serial only after
//! ExitBootServices really returned success, and the QEMU test types
//! real commands over serial after that point and greps answers.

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

type EfiTextString = unsafe extern "efiapi" fn(*mut SimpleTextOutput, *const u16) -> EfiStatus;

#[repr(C)]
struct SimpleTextOutput {
    reset: *const c_void,
    output_string: EfiTextString,
    // Later fields exist; stage 3 needs nothing past OutputString.
}

type EfiGetMemoryMap = unsafe extern "efiapi" fn(
    *mut usize,
    *mut MemoryDescriptor,
    *mut usize,
    *mut usize,
    *mut u32,
) -> EfiStatus;
type EfiExitBootServices = unsafe extern "efiapi" fn(EfiHandle, usize) -> EfiStatus;
type EfiSetWatchdog = unsafe extern "efiapi" fn(usize, u64, usize, *const u16) -> EfiStatus;
type EfiLocateProtocol =
    unsafe extern "efiapi" fn(*const Guid, *mut c_void, *mut *mut c_void) -> EfiStatus;

#[repr(C)]
struct Guid {
    data1: u32,
    data2: u16,
    data3: u16,
    data4: [u8; 8],
}

/// EFI_GRAPHICS_OUTPUT_PROTOCOL_GUID.
const GOP_GUID: Guid = Guid {
    data1: 0x9042a9de,
    data2: 0x23dc,
    data3: 0x4a38,
    data4: [0x96, 0xfb, 0x7a, 0xde, 0xd0, 0x80, 0x51, 0x6a],
};

#[repr(C)]
struct BootServices {
    hdr: TableHeader,
    raise_tpl: *const c_void,
    restore_tpl: *const c_void,
    allocate_pages: *const c_void,
    free_pages: *const c_void,
    get_memory_map: EfiGetMemoryMap,
    allocate_pool: *const c_void,
    free_pool: *const c_void,
    create_event: *const c_void,
    set_timer: *const c_void,
    wait_for_event: *const c_void,
    signal_event: *const c_void,
    close_event: *const c_void,
    check_event: *const c_void,
    install_protocol_interface: *const c_void,
    reinstall_protocol_interface: *const c_void,
    uninstall_protocol_interface: *const c_void,
    handle_protocol: *const c_void,
    reserved: *const c_void,
    register_protocol_notify: *const c_void,
    locate_handle: *const c_void,
    locate_device_path: *const c_void,
    install_configuration_table: *const c_void,
    load_image: *const c_void,
    start_image: *const c_void,
    exit: *const c_void,
    unload_image: *const c_void,
    exit_boot_services: EfiExitBootServices,
    get_next_monotonic_count: *const c_void,
    stall: *const c_void,
    set_watchdog_timer: EfiSetWatchdog,
    connect_controller: *const c_void,
    disconnect_controller: *const c_void,
    open_protocol: *const c_void,
    close_protocol: *const c_void,
    open_protocol_information: *const c_void,
    protocols_per_handle: *const c_void,
    locate_handle_buffer: *const c_void,
    locate_protocol: EfiLocateProtocol,
    // Later fields exist; stage 3 needs nothing past LocateProtocol.
}

type EfiResetSystem = unsafe extern "efiapi" fn(usize, EfiStatus, usize, *mut c_void) -> !;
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
    con_in: *mut c_void,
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

const EFI_CONVENTIONAL_MEMORY: u32 = 7;
const PAGE_BYTES: u64 = 4096;

// GOP structures (only the fields stage 3 reads).
#[repr(C)]
struct GopModeInfo {
    version: u32,
    horizontal_resolution: u32,
    vertical_resolution: u32,
    pixel_format: u32, // 0 = RGBX, 1 = BGRX, 2 = bitmask, 3 = blt only
    pixel_information: [u32; 4],
    pixels_per_scan_line: u32,
}

#[repr(C)]
struct GopMode {
    max_mode: u32,
    mode: u32,
    info: *mut GopModeInfo,
    size_of_info: usize,
    frame_buffer_base: u64,
    frame_buffer_size: usize,
}

#[repr(C)]
struct GraphicsOutput {
    query_mode: *const c_void,
    set_mode: *const c_void,
    blt: *const c_void,
    mode: *mut GopMode,
}

// ---------------------------------------------------------------------
// Serial COM1 (0x3F8): direct UART, ours alone after the exit.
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
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x80);
    outb(COM1, 0x01);
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x03);
    outb(COM1 + 2, 0xC7);
    outb(COM1 + 4, 0x0B);
}

unsafe fn serial_putc(byte: u8) {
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

unsafe fn serial_read_byte() -> Option<u8> {
    if inb(COM1 + 5) & 0x01 != 0 {
        Some(inb(COM1))
    } else {
        None
    }
}

// ---------------------------------------------------------------------
// GOP text screen: 5x7 font, scaled x2, rendered by hand.
// Lowercase is shown as uppercase on screen (serial keeps exact
// text); accents are shown as '?' on screen. Declared, not hidden.
// ---------------------------------------------------------------------

static mut FB_BASE: u64 = 0;
static mut FB_WIDTH: u32 = 0;
static mut FB_HEIGHT: u32 = 0;
static mut FB_STRIDE: u32 = 0;
static mut FB_FORMAT: u32 = 1;
static mut CURSOR_COL: u32 = 0;
static mut CURSOR_ROW: u32 = 0;

const GLYPH_W: u32 = 6; // 5 px glyph + 1 spacing, before scaling
const GLYPH_H: u32 = 8; // 7 px glyph + 1 spacing
const SCALE: u32 = 2;

unsafe fn fb_color(r: u32, g: u32, b: u32) -> u32 {
    if ptr::addr_of!(FB_FORMAT).read() == 0 {
        r | (g << 8) | (b << 16) // RGBX in memory
    } else {
        b | (g << 8) | (r << 16) // BGRX in memory
    }
}

unsafe fn fb_put_pixel(x: u32, y: u32, color: u32) {
    let base = ptr::addr_of!(FB_BASE).read();
    let stride = ptr::addr_of!(FB_STRIDE).read();
    if base == 0 || x >= ptr::addr_of!(FB_WIDTH).read() || y >= ptr::addr_of!(FB_HEIGHT).read() {
        return;
    }
    let offset = (y as usize)
        .checked_mul(stride as usize)
        .and_then(|row| row.checked_add(x as usize));
    let Some(offset) = offset else { return };
    let pixel = (base as *mut u32).add(offset);
    ptr::write_volatile(pixel, color);
}

unsafe fn fb_clear() {
    let bg = fb_color(0x05, 0x10, 0x1e);
    let width = ptr::addr_of!(FB_WIDTH).read();
    let height = ptr::addr_of!(FB_HEIGHT).read();
    for y in 0..height {
        for x in 0..width {
            fb_put_pixel(x, y, bg);
        }
    }
    CURSOR_COL = 0;
    CURSOR_ROW = 0;
}

unsafe fn fb_scroll() {
    // Move every text row up one row by copying framebuffer lines.
    let base = ptr::addr_of!(FB_BASE).read() as *mut u32;
    let stride = ptr::addr_of!(FB_STRIDE).read() as usize;
    let height = ptr::addr_of!(FB_HEIGHT).read() as usize;
    let row_px = (GLYPH_H * SCALE) as usize;
    if base.is_null() || height <= row_px {
        return;
    }
    for y in 0..(height - row_px) {
        let src = base.add((y + row_px) * stride);
        let dst = base.add(y * stride);
        ptr::copy(src, dst, stride);
    }
    let bg = fb_color(0x05, 0x10, 0x1e);
    for y in (height - row_px)..height {
        for x in 0..stride {
            ptr::write_volatile(base.add(y * stride + x), bg);
        }
    }
}

/// 5x7 glyph rows, bit 4 = leftmost pixel. Uppercase set only.
fn glyph(ch: u8) -> [u8; 7] {
    match ch.to_ascii_uppercase() {
        b'A' => [0x0E, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11],
        b'B' => [0x1E, 0x11, 0x11, 0x1E, 0x11, 0x11, 0x1E],
        b'C' => [0x0E, 0x11, 0x10, 0x10, 0x10, 0x11, 0x0E],
        b'D' => [0x1C, 0x12, 0x11, 0x11, 0x11, 0x12, 0x1C],
        b'E' => [0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x1F],
        b'F' => [0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x10],
        b'G' => [0x0E, 0x11, 0x10, 0x17, 0x11, 0x11, 0x0F],
        b'H' => [0x11, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11],
        b'I' => [0x0E, 0x04, 0x04, 0x04, 0x04, 0x04, 0x0E],
        b'J' => [0x07, 0x02, 0x02, 0x02, 0x02, 0x12, 0x0C],
        b'K' => [0x11, 0x12, 0x14, 0x18, 0x14, 0x12, 0x11],
        b'L' => [0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x1F],
        b'M' => [0x11, 0x1B, 0x15, 0x15, 0x11, 0x11, 0x11],
        b'N' => [0x11, 0x19, 0x15, 0x13, 0x11, 0x11, 0x11],
        b'O' => [0x0E, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E],
        b'P' => [0x1E, 0x11, 0x11, 0x1E, 0x10, 0x10, 0x10],
        b'Q' => [0x0E, 0x11, 0x11, 0x11, 0x15, 0x12, 0x0D],
        b'R' => [0x1E, 0x11, 0x11, 0x1E, 0x14, 0x12, 0x11],
        b'S' => [0x0F, 0x10, 0x10, 0x0E, 0x01, 0x01, 0x1E],
        b'T' => [0x1F, 0x04, 0x04, 0x04, 0x04, 0x04, 0x04],
        b'U' => [0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E],
        b'V' => [0x11, 0x11, 0x11, 0x11, 0x11, 0x0A, 0x04],
        b'W' => [0x11, 0x11, 0x11, 0x15, 0x15, 0x1B, 0x11],
        b'X' => [0x11, 0x0A, 0x04, 0x04, 0x04, 0x0A, 0x11],
        b'Y' => [0x11, 0x11, 0x0A, 0x04, 0x04, 0x04, 0x04],
        b'Z' => [0x1F, 0x01, 0x02, 0x04, 0x08, 0x10, 0x1F],
        b'0' => [0x0E, 0x11, 0x13, 0x15, 0x19, 0x11, 0x0E],
        b'1' => [0x04, 0x0C, 0x04, 0x04, 0x04, 0x04, 0x0E],
        b'2' => [0x0E, 0x11, 0x01, 0x06, 0x08, 0x10, 0x1F],
        b'3' => [0x1F, 0x02, 0x04, 0x02, 0x01, 0x11, 0x0E],
        b'4' => [0x02, 0x06, 0x0A, 0x12, 0x1F, 0x02, 0x02],
        b'5' => [0x1F, 0x10, 0x1E, 0x01, 0x01, 0x11, 0x0E],
        b'6' => [0x06, 0x08, 0x10, 0x1E, 0x11, 0x11, 0x0E],
        b'7' => [0x1F, 0x01, 0x02, 0x04, 0x08, 0x08, 0x08],
        b'8' => [0x0E, 0x11, 0x11, 0x0E, 0x11, 0x11, 0x0E],
        b'9' => [0x0E, 0x11, 0x11, 0x0F, 0x01, 0x02, 0x0C],
        b'.' => [0, 0, 0, 0, 0, 0x0C, 0x0C],
        b',' => [0, 0, 0, 0, 0x0C, 0x04, 0x08],
        b':' => [0, 0x0C, 0x0C, 0, 0x0C, 0x0C, 0],
        b';' => [0, 0x0C, 0x0C, 0, 0x0C, 0x04, 0x08],
        b'-' => [0, 0, 0, 0x1F, 0, 0, 0],
        b'_' => [0, 0, 0, 0, 0, 0, 0x1F],
        b'/' => [0x01, 0x01, 0x02, 0x04, 0x08, 0x10, 0x10],
        b'\\' => [0x10, 0x10, 0x08, 0x04, 0x02, 0x01, 0x01],
        b'(' => [0x02, 0x04, 0x08, 0x08, 0x08, 0x04, 0x02],
        b')' => [0x08, 0x04, 0x02, 0x02, 0x02, 0x04, 0x08],
        b'>' => [0x08, 0x04, 0x02, 0x01, 0x02, 0x04, 0x08],
        b'<' => [0x02, 0x04, 0x08, 0x10, 0x08, 0x04, 0x02],
        b'=' => [0, 0, 0x1F, 0, 0x1F, 0, 0],
        b'+' => [0, 0x04, 0x04, 0x1F, 0x04, 0x04, 0],
        b'?' => [0x0E, 0x11, 0x01, 0x02, 0x04, 0, 0x04],
        b'!' => [0x04, 0x04, 0x04, 0x04, 0x04, 0, 0x04],
        b'\'' => [0x04, 0x04, 0x08, 0, 0, 0, 0],
        b'"' => [0x0A, 0x0A, 0x0A, 0, 0, 0, 0],
        b'|' => [0x04, 0x04, 0x04, 0x04, 0x04, 0x04, 0x04],
        b'%' => [0x18, 0x19, 0x02, 0x04, 0x08, 0x13, 0x03],
        b'*' => [0, 0x15, 0x0E, 0x1F, 0x0E, 0x15, 0],
        b'#' => [0x0A, 0x0A, 0x1F, 0x0A, 0x1F, 0x0A, 0x0A],
        b'@' => [0x0E, 0x11, 0x17, 0x15, 0x17, 0x10, 0x0E],
        b'$' => [0x04, 0x0F, 0x14, 0x0E, 0x05, 0x1E, 0x04],
        b'[' => [0x0E, 0x08, 0x08, 0x08, 0x08, 0x08, 0x0E],
        b']' => [0x0E, 0x02, 0x02, 0x02, 0x02, 0x02, 0x0E],
        _ => [0; 7],
    }
}

unsafe fn fb_putc(byte: u8) {
    if ptr::addr_of!(FB_BASE).read() == 0 {
        return;
    }
    let cols = ptr::addr_of!(FB_WIDTH).read() / (GLYPH_W * SCALE);
    let rows = ptr::addr_of!(FB_HEIGHT).read() / (GLYPH_H * SCALE);
    if cols == 0 || rows == 0 {
        return;
    }
    match byte {
        b'\n' => {
            CURSOR_COL = 0;
            CURSOR_ROW += 1;
        }
        b'\r' => CURSOR_COL = 0,
        0x08 => {
            if CURSOR_COL > 0 {
                CURSOR_COL -= 1;
                fb_draw_char(b' ');
            }
            return;
        }
        _ => {
            if CURSOR_COL >= cols {
                CURSOR_COL = 0;
                CURSOR_ROW += 1;
            }
            if CURSOR_ROW >= rows {
                fb_scroll();
                CURSOR_ROW = rows - 1;
            }
            fb_draw_char(if byte >= 0x20 && byte < 0x7f { byte } else { b'?' });
            CURSOR_COL += 1;
            return;
        }
    }
    if CURSOR_ROW >= rows {
        fb_scroll();
        CURSOR_ROW = rows - 1;
    }
}

unsafe fn fb_draw_char(byte: u8) {
    let fg = fb_color(0xe8, 0xf2, 0xff);
    let bg = fb_color(0x05, 0x10, 0x1e);
    let x0 = CURSOR_COL * GLYPH_W * SCALE;
    let y0 = CURSOR_ROW * GLYPH_H * SCALE;
    let rows = glyph(byte);
    for (ry, bits) in rows.iter().enumerate() {
        for rx in 0..5u32 {
            let on = bits & (0x10 >> rx) != 0;
            for sy in 0..SCALE {
                for sx in 0..SCALE {
                    fb_put_pixel(
                        x0 + rx * SCALE + sx,
                        y0 + ry as u32 * SCALE + sy,
                        if on { fg } else { bg },
                    );
                }
            }
        }
    }
}

unsafe fn fb_write(text: &str) {
    for byte in text.bytes() {
        fb_putc(byte);
    }
}

// ---------------------------------------------------------------------
// Console after the exit: serial exact text + GOP screen together.
// ---------------------------------------------------------------------

static mut RUNTIME_SERVICES: *mut RuntimeServices = ptr::null_mut();

unsafe fn print(text: &str) {
    serial_write(text);
    fb_write(text);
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
    print(core::str::from_utf8_unchecked(&digits[i..]));
}

// ---------------------------------------------------------------------
// Own bump allocator over the largest conventional RAM region.
// Simple and honest: allocations are never freed in this stage
// (arena style); the shell command proves it with a pattern test.
// ---------------------------------------------------------------------

static mut ARENA_BASE: u64 = 0;
static mut ARENA_SIZE: u64 = 0;
static mut ARENA_USED: u64 = 0;
static mut MAP_REGIONS: u64 = 0;
static mut USABLE_PAGES: u64 = 0;
static mut LARGEST_PAGES: u64 = 0;

unsafe fn arena_alloc(size: u64, align: u64) -> *mut u8 {
    let base = ptr::addr_of!(ARENA_BASE).read();
    let total = ptr::addr_of!(ARENA_SIZE).read();
    let used = ptr::addr_of!(ARENA_USED).read();
    if base == 0 || size == 0 || !align.is_power_of_two() {
        return ptr::null_mut();
    }
    // Checked arithmetic: a wrapped end must never look like room.
    let Some(cursor) = base.checked_add(used) else {
        return ptr::null_mut();
    };
    let Some(aligned) = cursor.checked_add(align - 1) else {
        return ptr::null_mut();
    };
    let start = aligned & !(align - 1);
    let Some(end) = start.checked_add(size) else {
        return ptr::null_mut();
    };
    let Some(limit) = base.checked_add(total) else {
        return ptr::null_mut();
    };
    if start < base || end > limit {
        return ptr::null_mut();
    }
    ARENA_USED = end - base;
    start as *mut u8
}

unsafe fn report_memory() {
    print("memory map: ");
    print_u64(ptr::addr_of!(MAP_REGIONS).read());
    print(" regions, usable RAM ");
    print_u64(ptr::addr_of!(USABLE_PAGES).read().saturating_mul(PAGE_BYTES) / (1024 * 1024));
    print(" MiB, largest free region ");
    print_u64(ptr::addr_of!(LARGEST_PAGES).read().saturating_mul(PAGE_BYTES) / (1024 * 1024));
    print(" MiB\n");
    print("asignador propio: arena ");
    print_u64(ptr::addr_of!(ARENA_SIZE).read() / (1024 * 1024));
    print(" MiB, usados ");
    print_u64(ptr::addr_of!(ARENA_USED).read() / 1024);
    print(" KiB (sin firmware: ya salimos de boot services)\n");
}

unsafe fn test_allocator() {
    // 1 MiB pattern test + a page-aligned block, verified bytewise.
    let size: u64 = 1024 * 1024;
    let block = arena_alloc(size, 4096);
    if block.is_null() {
        print("asignador: sin memoria en la arena\n");
        return;
    }
    for i in 0..size {
        ptr::write_volatile(block.add(i as usize), (i % 251) as u8);
    }
    let mut ok = true;
    for i in 0..size {
        if ptr::read_volatile(block.add(i as usize)) != (i % 251) as u8 {
            ok = false;
            break;
        }
    }
    print("asignador: bloque de 1 MiB en 0x");
    // Hex address, short form.
    let addr = block as u64;
    let mut shift = 60i32;
    let mut started = false;
    while shift >= 0 {
        let nibble = ((addr >> shift) & 0xF) as u8;
        if nibble != 0 || started || shift == 0 {
            started = true;
            let ch = if nibble < 10 { b'0' + nibble } else { b'a' + nibble - 10 };
            let buf = [ch];
            print(core::str::from_utf8_unchecked(&buf));
        }
        shift -= 4;
    }
    if ok {
        print(" patron verificado byte a byte: OK\n");
    } else {
        print(" patron NO coincide: FALLO\n");
    }
}

// ---------------------------------------------------------------------
// PS/2 keyboard polling (scancode set 1). Stage 4 replaces polling
// with interrupts; polling is honest and works on real hardware
// with a PS/2 controller and in QEMU.
// ---------------------------------------------------------------------

static mut SHIFT_DOWN: bool = false;

unsafe fn ps2_read_byte() -> Option<u8> {
    let status = inb(0x64);
    if status & 0x01 == 0 {
        return None;
    }
    let code = inb(0x60);
    if status & 0x20 != 0 {
        return None; // mouse byte: drain it, never read as a key
    }
    if code == 0xE0 {
        return None; // extended prefix; next byte maps on its own
    }
    match code {
        0x2A | 0x36 => {
            SHIFT_DOWN = true;
            None
        }
        0xAA | 0xB6 => {
            SHIFT_DOWN = false;
            None
        }
        0x80..=0xFF => None, // key release
        _ => {
            let shift = ptr::addr_of!(SHIFT_DOWN).read();
            let ch = match code {
                0x1C => b'\r',
                0x0E => 0x08,
                0x39 => b' ',
                0x02 => if shift { b'!' } else { b'1' },
                0x03 => if shift { b'@' } else { b'2' },
                0x04 => if shift { b'#' } else { b'3' },
                0x05 => if shift { b'$' } else { b'4' },
                0x06 => if shift { b'%' } else { b'5' },
                0x07 => if shift { b'^' } else { b'6' },
                0x08 => if shift { b'&' } else { b'7' },
                0x09 => if shift { b'*' } else { b'8' },
                0x0A => if shift { b'(' } else { b'9' },
                0x0B => if shift { b')' } else { b'0' },
                0x0C => if shift { b'_' } else { b'-' },
                0x0D => if shift { b'+' } else { b'=' },
                0x10 => b'q', 0x11 => b'w', 0x12 => b'e', 0x13 => b'r',
                0x14 => b't', 0x15 => b'y', 0x16 => b'u', 0x17 => b'i',
                0x18 => b'o', 0x19 => b'p',
                0x1A => if shift { b'{' } else { b'[' },
                0x1B => if shift { b'}' } else { b']' },
                0x1E => b'a', 0x1F => b's', 0x20 => b'd', 0x21 => b'f',
                0x22 => b'g', 0x23 => b'h', 0x24 => b'j', 0x25 => b'k',
                0x26 => b'l',
                0x27 => if shift { b':' } else { b';' },
                0x28 => if shift { b'"' } else { b'\'' },
                0x2B => if shift { b'|' } else { b'\\' },
                0x2C => b'z', 0x2D => b'x', 0x2E => b'c', 0x2F => b'v',
                0x30 => b'b', 0x31 => b'n', 0x32 => b'm',
                0x33 => if shift { b'<' } else { b',' },
                0x34 => if shift { b'>' } else { b'.' },
                0x35 => if shift { b'?' } else { b'/' },
                _ => return None,
            };
            Some(if shift && ch.is_ascii_lowercase() {
                ch.to_ascii_uppercase()
            } else {
                ch
            })
        }
    }
}

// ---------------------------------------------------------------------
// The terminal shell. Every command in `ayuda` really runs.
// ---------------------------------------------------------------------

fn eq_ignore_case(a: &[u8], b: &str) -> bool {
    a.len() == b.len()
        && a.iter()
            .zip(b.bytes())
            .all(|(x, y)| x.to_ascii_lowercase() == y)
}

unsafe fn print_help() {
    print("comandos:\n");
    print("  ayuda | help      esta lista\n");
    print("  memoria           RAM real y asignador propio\n");
    print("  asignador         prueba de memoria propia (1 MiB)\n");
    print("  eco <texto>       repite el texto\n");
    print("  version           que es este sistema\n");
    print("  quien             para quien y por que existe\n");
    print("  limpiar | clear   limpia la pantalla\n");
    print("  reiniciar         reinicia el equipo\n");
    print("  apagar            apaga el equipo\n");
}

unsafe fn execute(line: &[u8]) {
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
        report_memory();
    } else if eq_ignore_case(cmd, "asignador") || eq_ignore_case(cmd, "allocator") {
        test_allocator();
    } else if eq_ignore_case(cmd, "eco") || eq_ignore_case(cmd, "echo") {
        print(core::str::from_utf8(arg).unwrap_or("?"));
        print("\n");
    } else if eq_ignore_case(cmd, "version") {
        print("ChaseOS Rust etapa 3: sistema de mero terminal, no_std, cero crates.\n");
        print("Ya sin firmware: salimos de boot services; pantalla GOP, teclado\n");
        print("PS/2, serial y asignador propios. Alpine sigue siendo el producto.\n");
    } else if eq_ignore_case(cmd, "quien") {
        print("ChaseOS nace para equipos humildes: terminal liviana, sin gasto,\n");
        print("software libre, de Lucas Mateo Tabares Franco para quien lo necesite.\n");
    } else if eq_ignore_case(cmd, "limpiar") || eq_ignore_case(cmd, "clear") {
        fb_clear();
        serial_write("\x1b[2J\x1b[H");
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
        print(core::str::from_utf8(cmd).unwrap_or("?"));
        print("\nEscribe ayuda para ver los comandos reales.\n");
    }
}

unsafe fn shell() -> ! {
    let mut line = [0u8; 128];
    let mut len = 0usize;
    let mut last_was_cr = false;
    print("chase> ");
    serial_write("CHASEOS_RUST_TERMINAL_OK\n");
    loop {
        // Own input only: serial UART and PS/2 keyboard, polled.
        let byte = match serial_read_byte().or_else(|| ps2_read_byte()) {
            Some(b) => b,
            None => {
                asm!("pause", options(nomem, nostack));
                continue;
            }
        };
        if byte == b'\n' && last_was_cr {
            last_was_cr = false;
            continue;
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
                } else {
                    serial_putc(0x07); // line full: say so, never drop silently
                }
            }
            _ => {}
        }
    }
}

// ---------------------------------------------------------------------
// Boot: banner on the firmware console, grab GOP + memory map, then
// ExitBootServices and never look back.
// ---------------------------------------------------------------------

static mut MEMORY_MAP: [u8; 32 * 1024] = [0; 32 * 1024];

unsafe fn conout_write(con_out: *mut SimpleTextOutput, text: &str) {
    if con_out.is_null() {
        return;
    }
    let mut buf = [0u16; 128];
    let mut len = 0usize;
    for byte in text.bytes() {
        if byte == b'\n' {
            buf[len] = b'\r' as u16;
            len += 1;
        }
        buf[len] = byte as u16;
        len += 1;
        if len >= buf.len() - 2 {
            buf[len] = 0;
            ((*con_out).output_string)(con_out, buf.as_ptr());
            len = 0;
        }
    }
    if len > 0 {
        buf[len] = 0;
        ((*con_out).output_string)(con_out, buf.as_ptr());
    }
}

#[no_mangle]
#[allow(private_interfaces)]
pub extern "efiapi" fn efi_main(image: EfiHandle, system_table: *mut SystemTable) -> EfiStatus {
    unsafe {
        serial_init();
        if system_table.is_null() {
            serial_write("CHASEOS_RUST_BOOT_FAIL no system table\n");
            loop {
                asm!("hlt", options(nomem, nostack));
            }
        }
        let con_out = (*system_table).con_out;
        let boot_services = (*system_table).boot_services;
        if boot_services.is_null() {
            serial_write("CHASEOS_RUST_BOOT_FAIL no boot services\n");
            loop {
                asm!("hlt", options(nomem, nostack));
            }
        }
        RUNTIME_SERVICES = (*system_table).runtime_services;

        conout_write(con_out, "\nChaseOS Rust - sistema de mero terminal (etapa 3)\n");
        conout_write(con_out, "Saliendo de boot services: desde aqui, solos con la maquina.\n");

        // Framebuffer first: after the exit there is no console.
        let mut gop_ptr: *mut c_void = ptr::null_mut();
        let status = ((*boot_services).locate_protocol)(&GOP_GUID, ptr::null_mut(), &mut gop_ptr);
        if status == EFI_SUCCESS && !gop_ptr.is_null() {
            let gop = gop_ptr as *mut GraphicsOutput;
            let mode = (*gop).mode;
            if !mode.is_null() && !(*mode).info.is_null() {
                let info = (*mode).info;
                FB_BASE = (*mode).frame_buffer_base;
                FB_WIDTH = (*info).horizontal_resolution;
                FB_HEIGHT = (*info).vertical_resolution;
                FB_STRIDE = (*info).pixels_per_scan_line;
                FB_FORMAT = (*info).pixel_format;
                // Validate geometry against the real framebuffer
                // size before trusting any of it after the exit.
                let need = (FB_STRIDE as u64)
                    .checked_mul(FB_HEIGHT as u64)
                    .and_then(|px| px.checked_mul(4));
                if FB_FORMAT > 1
                    || FB_WIDTH == 0
                    || FB_HEIGHT == 0
                    || FB_STRIDE < FB_WIDTH
                    || need.map_or(true, |n| n > (*mode).frame_buffer_size as u64)
                {
                    FB_BASE = 0; // unusable GOP: serial-only, declared
                }
            }
        }

        // No watchdog resets while we own the machine.
        ((*boot_services).set_watchdog_timer)(0, 0, 0, ptr::null());

        // Exit loop: GetMemoryMap -> compute arena -> ExitBootServices
        // with that exact map key. A failed exit changes the map, so
        // retry with a fresh one. Interrupts off before the exit so
        // no firmware timer handler fires into a dead IDT afterwards.
        asm!("cli", options(nomem, nostack));
        let mut exited = false;
        for _ in 0..8 {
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
            if status != EFI_SUCCESS
                || descriptor_size < core::mem::size_of::<MemoryDescriptor>()
                || map_size > 32 * 1024
            {
                break;
            }
            let entries = map_size / descriptor_size;
            let mut usable: u64 = 0;
            let mut largest_pages: u64 = 0;
            let mut largest_start: u64 = 0;
            for index in 0..entries {
                let desc = &*((ptr::addr_of!(MEMORY_MAP) as *const u8)
                    .add(index * descriptor_size) as *const MemoryDescriptor);
                if desc.ty == EFI_CONVENTIONAL_MEMORY {
                    usable += desc.number_of_pages;
                    if desc.number_of_pages > largest_pages {
                        largest_pages = desc.number_of_pages;
                        largest_start = desc.physical_start;
                    }
                }
            }
            MAP_REGIONS = entries as u64;
            USABLE_PAGES = usable;
            LARGEST_PAGES = largest_pages;
            // Arena: largest conventional region, capped at 64 MiB.
            // Conventional memory is free RAM: our image and stack
            // live in loader memory, never inside this arena.
            ARENA_BASE = largest_start;
            ARENA_SIZE = core::cmp::min(largest_pages.saturating_mul(PAGE_BYTES), 64 * 1024 * 1024);
            ARENA_USED = 0;

            let status = ((*boot_services).exit_boot_services)(image, map_key);
            if status == EFI_SUCCESS {
                exited = true;
                break;
            }
        }
        if !exited {
            // Boot services are still alive: hand control back to
            // the firmware with an error instead of hanging dead
            // with interrupts off.
            serial_write("CHASEOS_RUST_BOOT_FAIL ExitBootServices\n");
            asm!("sti", options(nomem, nostack));
            return 1;
        }

        // ---- Firmware boot services are gone. We own the machine. ----
        fb_clear();
        print("ChaseOS Rust - sistema de mero terminal (etapa 3)\n");
        print("Sin escritorio ni ventanas: pantalla, teclado y serial propios.\n");
        report_memory();
        print("Escribe ayuda y pulsa Enter.\n");
        serial_write("CHASEOS_RUST_EXIT_BOOT_OK\n");
        serial_write("CHASEOS_RUST_BOOT_OK\n");
        shell();
    }
}

#[panic_handler]
fn panic(info: &PanicInfo) -> ! {
    unsafe {
        serial_write("\nCHASEOS_RUST_PANIC");
        if let Some(loc) = info.location() {
            serial_write(" at ");
            serial_write(loc.file());
            serial_write(":");
            let mut line = loc.line();
            let mut digits = [0u8; 10];
            let mut i = digits.len();
            if line == 0 {
                serial_putc(b'0');
            }
            while line > 0 {
                i -= 1;
                digits[i] = b'0' + (line % 10) as u8;
                line /= 10;
            }
            for d in &digits[i..] {
                serial_putc(*d);
            }
        }
        serial_write("\n");
        loop {
            asm!("hlt", options(nomem, nostack));
        }
    }
}
