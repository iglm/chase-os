//! Idea 81: audio DMA zero-copy ring buffer (pure logic, no_std).
//!
//! Single-producer/single-consumer ring over a caller-owned slice:
//! the DMA engine (producer) and userspace (consumer) share the same
//! memory; `write`/`read` only move indices, never copy blocks.
//! Bounded scope: this module is NOT wired into main.rs yet (no audio
//! driver exists in the kernel seed) and was not compiled in the
//! authoring VM (no rustc); tests below are written for
//! `cargo test` on a host target / CI. Zero `unsafe` in this file:
//! the future DMA mapping is the HAL's job (idea 84).

/// Fixed-capacity ring over borrowed storage. Capacity must be a
/// power of two so index wrapping is a mask, not a division.
pub struct RingBuffer<'a> {
    buf: &'a mut [i16],
    mask: usize,
    head: usize, // next write position (producer)
    tail: usize, // next read position (consumer)
}

impl<'a> RingBuffer<'a> {
    /// Returns None if capacity is not a power of two >= 2.
    pub fn new(buf: &'a mut [i16]) -> Option<Self> {
        let cap = buf.len();
        if cap < 2 || !cap.is_power_of_two() {
            return None;
        }
        Some(Self { buf, mask: cap - 1, head: 0, tail: 0 })
    }

    pub fn capacity(&self) -> usize {
        self.buf.len()
    }

    /// Samples currently available to read.
    pub fn available(&self) -> usize {
        self.head.wrapping_sub(self.tail) & (self.mask * 2 + 1)
    }

    /// Free slots; one slot stays empty to tell full from empty.
    pub fn free(&self) -> usize {
        self.capacity() - 1 - self.available()
    }

    /// Producer side (DMA): writes as many samples as fit, returns
    /// how many were accepted. Never overwrites unread audio.
    pub fn write(&mut self, samples: &[i16]) -> usize {
        let n = core::cmp::min(samples.len(), self.free());
        for (i, s) in samples.iter().take(n).enumerate() {
            let pos = (self.head + i) & self.mask;
            self.buf[pos] = *s;
        }
        self.head = (self.head + n) & (self.mask * 2 + 1);
        n
    }

    /// Consumer side: reads up to `out.len()` samples, in order.
    pub fn read(&mut self, out: &mut [i16]) -> usize {
        let n = core::cmp::min(out.len(), self.available());
        for (i, slot) in out.iter_mut().take(n).enumerate() {
            let pos = (self.tail + i) & self.mask;
            *slot = self.buf[pos];
        }
        self.tail = (self.tail + n) & (self.mask * 2 + 1);
        n
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rechaza_capacidad_no_potencia_de_dos() {
        let mut buf = [0i16; 3];
        assert!(RingBuffer::new(&mut buf).is_none());
    }

    #[test]
    fn escribe_y_lee_en_orden_con_vuelta() {
        let mut buf = [0i16; 4];
        let mut rb = RingBuffer::new(&mut buf).unwrap();
        assert_eq!(rb.write(&[1, 2, 3]), 3);
        assert_eq!(rb.write(&[9]), 0); // lleno: no pisa audio sin leer
        let mut out = [0i16; 2];
        assert_eq!(rb.read(&mut out), 2);
        assert_eq!(out, [1, 2]);
        assert_eq!(rb.write(&[4, 5]), 2); // da la vuelta al inicio
        let mut out2 = [0i16; 3];
        assert_eq!(rb.read(&mut out2), 3);
        assert_eq!(out2, [3, 4, 5]);
        assert_eq!(rb.available(), 0);
    }
}
