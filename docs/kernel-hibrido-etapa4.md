# Kernel hibrido etapa 4 (2026-12-23)

Orden de Lucas: sistema operativo propio en Go o Rust, inspirado
en Linux, ultraliviano como Puppy, sin depender de Linux ni de
Windows. Kernel solo basico; lo pesado es Chase con API, modelo
local y auxiliares.

El prototipo real vive en el repo nuevo iglm/chaseos-kernel:
kernel Rust no_std cero crates de 13.824 bytes, arrancable UEFI,
ExitBootServices, pantalla GOP, serial, teclado PS/2, asignador,
IDT probada con int3, PCI, RTC, CPUID, tareas cooperativas y
Chase init, verificado en QEMU tecleando comandos reales.
Chase init en Go sugiere modelo segun RAM del equipo.

ChaseOS Debian sigue siendo el producto usable hoy; el kernel
propio crece por etapas verificadas. Ver docs del repo nuevo:
DISENO-HIBRIDO, COSECHA-GITHUB, ANDROID-KOTLIN y ROADMAP.
