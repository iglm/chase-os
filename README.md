<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Mini sistema operativo agente en USB: arranca el PC y Chase ya está ahí

**Alpine Linux diskless en RAM + Chase en la consola + persistencia en `CHASEDATA`, sin instalar nada en el disco interno.**

[Vitrina](https://chase.lucasmateo.cloud) · [Chase, el agente](https://github.com/iglm/chase)

[![Release de Chase](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.63)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml)
[![ChaseOS release](https://img.shields.io/github/v/release/iglm/chase-os?label=ChaseOS&color=84cc16)](https://github.com/iglm/chase-os/releases/tag/v0.63-debian)
[![Vitrina](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Arquitectura de arranque: USB, Alpine Linux, Chase y persistencia CHASEDATA](docs/assets/arquitectura-arranque.svg)

**Autor: Lucas Mateo Tabares Franco · Licencia MIT**

</div>

---

## Qué es ChaseOS (y qué no es)

**ChaseOS es el repo hermanito de [Chase](https://github.com/iglm/chase).**
Chase sigue siendo el agente: binario Go único, liviano, cerebro
Markdown tuyo, herramientas locales primero y modelo solo cuando hace
falta. ChaseOS no cambia ese esquema: es solo la cáscara mínima que
permite arrancar un computador x86_64 desde una USB y que Chase
aparezca directamente en la consola, como un mini sistema operativo
agente, sin instalar nada en el disco interno.

Separarlos es deliberado: el agente evoluciona en `iglm/chase` y la
capa de arranque, persistencia y hardware evoluciona aquí, sin meter
lógica de sistema operativo dentro del agente ni lógica de agente
dentro del arranque.

> **La verdad que no se negocia: Chase sí usa IA, extremadamente
> eficientemente.** Lo frecuente se resuelve con herramientas locales
> exactas a 0 tokens; el modelo entra solo donde aporta lenguaje o
> juicio. Nunca se dice «no usa IA».

| Pieza | Repo | Responsabilidad única |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | El agente: router, memoria, herramientas, modelos, canales, frenos |
| **ChaseOS** | `iglm/chase-os` (este repo) | Arranque USB: Alpine diskless, consola, red, persistencia, modo |
| **Kernel Rust** | [`kernel-rust/`](kernel-rust/) | Vía nativa desde cero, etapa 3 sin firmware: ExitBootServices, asignador, GOP y PS/2 propios, verificada en QEMU |
| **Vitrina** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Instaladores, repos y presentación pública |

---

## Descargar e instalar

> **Honestidad de releases:** este repo (`iglm/chase-os`) **sí publica
> releases propias de ISO**: la vigente es
> [ChaseOS v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian)
> (una sola ISO Debian liviana estilo Puppy con su `.sha256`; trae
> Chase v0.63 precargado y el agente suelto vigente es Chase v0.63). La
> capa `chaseusb.apkovl.tar.gz` sigue viajando dentro de cada release
> de Chase. La variante `-secureboot` se construye en local con
> `--secure-boot` y **no** viene como asset en la release v0.63-debian: si el PC exige Secure Boot, la guía Rufus de la vitrina explica desactivarlo (en HP, Esc+F10 y luego Esc+F9).

| Qué quieres | Dónde está | Cómo |
|---|---|---|
| **ISO booteable con Chase precargado** (Debian liviano, un solo archivo) | [Release ChaseOS v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) | Graba la ISO en una USB y arranca; detalle y límites en [docs/iso-booteable.md](docs/iso-booteable.md) |
| **Capa USB mini sistema operativo** (`chaseusb.apkovl.tar.gz`) | [Release más reciente de Chase](https://github.com/iglm/chase/releases/tag/v0.63) | Descárgala de esa release, verifica su SHA-256 publicado y sigue la [guía USB](docs/guia-usb.md) |
| **USB portable** (corre dentro de Windows/Linux/macOS ya encendido) | Release de Chase + [guía USB portable](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Doble clic al lanzador; config y cerebro quedan en la USB |
| **Preparar la USB arrancable paso a paso** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + overlay en la raíz + persistencia `CHASEDATA` |
| **Probar en vivo o instalar junto a Windows** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` detecta y muestra el plan; nunca encoge Windows por su cuenta |
| **Probar sin tocar el disco (semáforo)** | [docs/probar-sin-tocar-disco.md](docs/probar-sin-tocar-disco.md) | `chase-semaforo` solo lectura: 🟢 probar en vivo, 🟡 junto a Windows si el preflight lo permite, 🔴 no todavía / todo el disco |
| **Todos los instaladores y repos en un solo lugar** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Vitrina pública (fuente en [`site/`](site/)) |
| **Construir la capa tú mismo** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | Ver «Construir la capa» abajo |

### Arranque en 6 pasos (resumen; detalle en la [guía USB](docs/guia-usb.md))

1. USB de 2 GB o más (8 GB si guardarás documentos). **Prepararla borra su contenido**: respaldo primero.
2. Descarga la imagen **standard x86_64** de Alpine Linux desde su sitio oficial y verifica su checksum.
3. Crea el medio arrancable de Alpine en una partición FAT32 (`setup-bootable` es la ruta oficial).
4. Copia `chaseusb.apkovl.tar.gz` de la [release de Chase](https://github.com/iglm/chase/releases/tag/v0.63) a la raíz de la partición de arranque. El nombre importa: el hostname es `chaseusb`.
5. Crea la persistencia: segunda partición etiquetada exactamente `CHASEDATA` (recomendado) o carpeta `ChaseUSB/` en la partición de arranque.
6. Arranca desde la USB (menú UEFI/BIOS). La primera vez, Chase abre `setup` en consola y guarda la configuración en la USB. No pegues claves en chats ni repos.

## 📊 ChaseOS v0.63-debian y Chase v0.63: versiones, ISO e instaladores reales

Datos verificados contra las releases reales el 2026-12-23: [ChaseOS v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) es la ISO booteable Debian trixie liviana estilo Puppy (Xfce en español, teclado latinoamericano, WiFi gráfico, Go preinstalado, sin modelo precargado y sin LibreOffice) con Chase v0.63 precargado; [Chase v0.63](https://github.com/iglm/chase/releases/tag/v0.63) es el agente suelto más reciente, con fuentes de modelo escogibles (Hugging Face, Ollama, API o automático) y capa agéntica en Go. La ISO y el agente suelto coinciden en 0.59: el desfase anterior quedó cerrado al reconstruir la ISO fijando la 0.59 con las correcciones de seguridad M-392.

### Comparativa de versiones vigentes

| Pieza | Versión y fecha | Qué es | Dónde |
|---|---|---|---|
| **ChaseOS** | v0.63-debian · 2026-12-23 | Sistema operativo booteable Debian liviano estilo Puppy con Chase v0.63 precargado | [release v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) |
| **Chase** | v0.63 · 2026-12-23 | El agente personal liviano (binario Go único) para tu sistema de siempre, fuentes de modelo escogibles y capa agéntica en Go | [release v0.63](https://github.com/iglm/chase/releases/tag/v0.63) |

### ISO de ChaseOS v0.63-debian (tamaño real, un solo archivo)

| Edición | Archivo (descarga directa) | Tamaño real |
|---|---|---|
| Debian liviano estilo Puppy (la única recomendada) | [chaseos-0.63-debian-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.63-debian/chaseos-0.63-debian-x86_64.iso) | 1 693 972 480 B |
| Huella SHA-256 de la ISO | [chaseos-0.63-debian-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.63-debian/chaseos-0.63-debian-x86_64.iso.sha256) | 97 B |

#### ⬇️ Cuál descargar y cómo probarla en VirtualBox (64 bits, nunca 32)

**Si no sabes cuál archivo bajar, baja solo este: la ISO Debian [`chaseos-0.63-debian-x86_64.iso`](https://github.com/iglm/chase-os/releases/download/v0.63-debian/chaseos-0.63-debian-x86_64.iso) (1 693 972 480 B), la única recomendada.** Arranca en vivo a un escritorio Xfce liviano en español con Chase v0.63 visible, teclado latinoamericano, WiFi gráfico y Go preinstalado, sin modelo precargado y sin LibreOffice. No hay edición solo terminal en esta release. El archivo `.sha256` es solo verificación: no se usa para arrancar nada. Guía visual completa con botón único de descarga: [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/#descargar-chaseos).

**VirtualBox, paso a paso** (guía completa en la
[vitrina](https://chase.lucasmateo.cloud/#virtualbox)):

1. Descarga la ISO de escritorio recomendada, la de arriba.
2. En VirtualBox pulsa **Nueva**; nombre `ChaseOS v0.63-debian`, **Tipo:
   Linux**, **Versión: Other Linux (64-bit)**. **Nunca una versión de
   32-bit**: ChaseOS es x86_64.
3. Memoria: **4096 MB recomendados** (mínimo 2048 MB escritorio,
   1024 MB solo terminal). Procesadores: 2 si tu equipo lo permite.
4. Disco duro virtual: VDI dinámico de **16 GB** (para probar en vivo
   no se instala nada; 16 GB es el mínimo del instalador si luego
   quieres instalar dentro de la máquina virtual).
5. **Configuración → Almacenamiento**: adjunta
   `chaseos-0.63-debian-x86_64.iso` como disco óptico.
6. **Configuración → Sistema**: EFI es opcional (la ISO arranca en
   BIOS y en UEFI; no actives Secure Boot, la ISO normal no va
   firmada). Red en NAT.
7. Pulsa **Iniciar** y elige «ChaseOS live – escritorio liviano» en
   el menú de arranque.

| Ajuste | Valor |
|---|---|
| Tipo / Versión | Linux / **Other Linux (64-bit)**, nunca 32-bit |
| RAM | 4096 MB recomendado · 2048 MB mínimo escritorio · 1024 MB terminal |
| Disco virtual | VDI dinámico 16 GB (live no instala nada) |
| EFI | Opcional: BIOS y UEFI soportados; sin Secure Boot |
| Red / óptica | NAT · ISO de escritorio adjunta como disco óptico |

> **Error «kernel requires x86-64, only detected i686»:** creaste la
> máquina virtual de 32 bits y el núcleo de ChaseOS es de 64 bits
> (x86_64); no es daño de la ISO. Arreglo: apaga la máquina, cambia
> en **Configuración → General → Básico** el Tipo a Linux y la
> Versión a **Other Linux (64-bit)**, o crea una máquina nueva de
> 64 bits y adjúntale la misma ISO. Si no aparece ninguna opción
> «(64-bit)», activa la virtualización VT-x/AMD-V en la BIOS/UEFI de
> tu computador. Detalle en la
> [solución de problemas de la vitrina](https://chase.lucasmateo.cloud/#virtualbox-error-i686).
>
> **Estado honesto:** la ISO v0.63-debian se construyó y publicó por CI con arranque verificado en **QEMU UEFI** (aserciones de listo). La ruta USB con Rufus y Secure Boot se probó en hardware real en el portátil HP de Lucas el 2026-12-23 con la edición anterior; la prueba de esta ISO en VirtualBox y en hardware real sigue pendiente de su confirmación.

**¿USB en computador real?** Guía simple con Rufus y qué hacer si sale «Secure Boot Violation» (en HP: Esc, F10, desactivar arranque seguro, F9 y elegir la USB), probada en hardware real el 2026-12-23: [docs/instalar-usb-rufus-secure-boot.md](docs/instalar-usb-rufus-secure-boot.md).

### ¿Qué quieres? ¿Dónde está? ¿Cómo se usa?

| Qué quieres | Dónde | Cómo |
|---|---|---|
| ISO booteable ChaseOS v0.63-debian | [release v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) | USB → live · [docs/iso-booteable.md](docs/iso-booteable.md) |
| `chaseusb.apkovl.tar.gz` | [Chase v0.63](https://github.com/iglm/chase/releases/download/v0.63/chaseusb.apkovl.tar.gz) · 9 804 593 B | Alpine + overlay + `CHASEDATA` · [docs/guia-usb.md](docs/guia-usb.md) |
| USB portable Windows/Linux/macOS | [Chase v0.63](https://github.com/iglm/chase/releases/download/v0.63/chase-usb-portable.zip) · 47 275 277 B | [docs/usb-portable.md](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) |
| `chase-install` | [docs/live-e-instalador.md](docs/live-e-instalador.md) | live → junto a Windows / todo el disco; nunca encoge Windows |
| `chase-semaforo` 🟢🟡🔴 | [rootfs/usr/local/bin/chase-semaforo](rootfs/usr/local/bin/chase-semaforo) | 🟢 live · 🟡 junto a Windows · 🔴 todavía no |
| Vitrina / Showcase | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/) | [site/](site/) |
| `scripts/build-overlay.sh` | [scripts/build-overlay.sh](scripts/build-overlay.sh) | binario Chase verificado → `chaseusb.apkovl.tar.gz` |

### Flujo de arranque de ChaseOS

```mermaid
flowchart TD
    USB["USB · ISO ChaseOS v0.63-debian o Alpine + chaseusb.apkovl.tar.gz"] --> ALP["Alpine Linux 3.25.1 diskless en RAM"]
    ALP --> DATA{"¿CHASEDATA verificada?"}
    DATA -->|"sí / yes"| PERS["Persistencia CHASEDATA / ChaseUSB"]
    DATA -->|"no"| RAM["Sesión RAM declarada"]
    PERS --> CH["Chase v0.63 en consola / escritorio"]
    RAM --> CH
    CH --> SEM["chase-semaforo 🟢🟡🔴 solo lectura"]
    SEM --> INST["chase-install: live · junto a Windows · todo el disco"]
```

---

## Cómo funciona

| Capa | Qué hace |
|---|---|
| **Alpine Linux diskless** | Sistema mínimo que corre en RAM desde la USB; el disco interno no se toca |
| **Overlay `chaseusb.apkovl.tar.gz`** | Pone Chase en `/usr/local/bin/chase` y lo abre en tty1; tty2/tty3 quedan de rescate |
| **Red cableada DHCP (`eth0`)** | Conectividad al arrancar por la ruta confiable |
| **Persistencia `CHASEDATA` / `ChaseUSB/`** | Fuera de RAM: ahí viven `config/chase.env`, `cerebro/` y el modo de arranque |
| **Telegram seguro por defecto** | En modo `chat` queda `standby` para no robar mensajes a otra instancia; solo el modo `telegram` explícito es el único escuchante activo del bot |

---

## Modos de arranque

![Modos de ChaseOS: chat, telegram, desktop, scheduler y shell](docs/assets/modos.svg)

El archivo `chase-usb-mode.txt` en la persistencia decide el modo.
Si no existe, se crea con `chat`. Para cambiarlo, edítalo desde otro
computador o desde la consola de rescate y reinicia.

| Modo | Resultado | Telegram |
|---|---|---|
| `chat` (defecto) | Consola principal con Chase en tty1 | `standby`: no roba mensajes |
| `telegram` | Chase escucha el bot como instancia activa única | Activo: úsalo solo si ningún servidor/PC escucha el mismo bot |
| `desktop` | Interfaz local de `chase desktop` | Según configuración; el chat es la ruta confiable sin navegador |
| `scheduler` | Solo programador seguro de tareas | Sin escucha de chat |
| `shell` | Consola de rescate para mantenimiento | Apagado |

Detalle completo: [docs/arquitectura.md](docs/arquitectura.md).

---

## Alpine hoy vs. Rust mañana

![Ecosistema Chase: ChaseOS, Chase, GemBridge opcional y vitrina](docs/assets/ecosistema.svg)

| | **ChaseOS sobre Alpine (hoy)** | **ChaseOS nativo en Rust (mañana)** |
|---|---|---|
| Estado honesto | Producto vigente: Alpine diskless en USB + Chase en consola/desktop | Etapa 3 verificada en QEMU/OVMF: salió de boot services, asignador, pantalla GOP y teclado PS/2 propios; laboratorio, no producto |
| Base | Alpine Linux mínimo en RAM + overlay apkovl | Núcleo propio desde cero en [`kernel-rust/`](kernel-rust/), cero crates externos |
| Agente | Chase (Go) corriendo de verdad | Todavía no corre al agente |
| Persistencia | `CHASEDATA` / `ChaseUSB/` | Cuando existan disco y espacio de usuario verificados |
| Live e instalador | Live desde USB + `chase-install` con planes y frenos | Mismo contrato de experiencia; no se promete antes de probarlo |
| Para quién | Usarlo hoy en PCs x86_64, revivir equipos viejos | Construir, etapa por etapa, la base propia sin sistema operativo debajo |

La ruta Alpine es el producto que funciona hoy y queda intacta; la
vía Rust nace en paralelo sin frenarla. Detalle:
[docs/kernel-rust.md](docs/kernel-rust.md) y
[docs/vision.md](docs/vision.md).

---

## Live e instalador guiado

Como al instalar Linux: probar en vivo desde la USB sin tocar el
disco y, desde ahí, instalar **al ladito de Windows** (arranque dual)
o **tomando todo el disco**. `chase-install` detecta, muestra el plan
y **nunca encoge la partición de Windows por su cuenta**: junto a
Windows solo instala en espacio libre sin asignar (mínimo 16 GB) y
guía a reducir el volumen desde el propio Windows si hace falta.
Respaldo primero, siempre. Detalle:
[docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## Construir la capa

Descarga el binario Linux x86_64 de una
[release de Chase](https://github.com/iglm/chase/releases), verifica
su SHA-256 publicado y:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

La prueba simula modos, roles de Telegram, persistencia y contenido
del apkovl sin hardware. Preparar la USB y arrancar:
[docs/guia-usb.md](docs/guia-usb.md).

---

## Límites honestos

| Límite | Qué significa en la práctica |
|---|---|
| Solo x86_64 (Intel/AMD) hoy | ARM, Raspberry Pi y Apple Silicon están fuera por ahora |
| Red cableada es la ruta confiable | Wi-Fi depende del chip y no se promete en cualquier portátil |
| La USB guarda claves en `config/chase.env` | Trátala como llave: respaldo cifrado y rotación si se pierde |
| Falta prueba en hardware real por equipo | Hay que arrancar una USB concreta y confirmar red, consola y persistencia tras reiniciar; la capa se prueba sin hardware con [`tests/test-usb-os.sh`](tests/test-usb-os.sh) |
| Release propia de ISO en este repo | La ISO v0.63-debian (un solo archivo Debian con su `.sha256`, trae Chase v0.63 precargado) está en las [releases de ChaseOS](https://github.com/iglm/chase-os/releases); el overlay se descarga de las [releases de Chase](https://github.com/iglm/chase/releases/tag/v0.63) |
| Kernel Rust en etapa 3 | Ya salió de boot services: asignador, pantalla GOP y teclado PS/2 propios, verificada en QEMU tecleando tras la salida; aún no corre al agente ni promete fechas |
| ISO publicada con Chase v0.63 precargado, agente suelto en v0.63 | Desfase cerrado el 2026-12-24 reconstruyendo la ISO fijando la 0.63: pin `CHASE_VERSION=0.63` e `ISO_PUBLICADA_CHASE_VERSION=0.63`, estado vigente en `latest.json`; verificada en QEMU UEFI, hardware real de esta ISO pendiente |
| Secure Boot solo en arranque live y sin asset publicado | La variante `-secureboot` se construye en local con `--secure-boot` (probada en QEMU/OVMF) y no viene en la release v0.63-debian (la guía Rufus/Secure Boot de la vitrina explica desactivarlo, en HP Esc+F10 y Esc+F9); la instalación a disco aún no instala la cadena firmada |
| Persistencia sin cifrar | `CHASEDATA` guarda claves en claro: quien tenga la USB puede leerlas; trátala como llave y respalda cifrado |
| Escritura junto a Windows bloqueada | El instalador detecta y planea; escribir en arranque dual espera prueba en hardware real con respaldo |

---

## Mapa de documentación bilingüe

Toda la documentación existe en español y en inglés, espejo completo.

| Tema | Español | English |
|---|---|---|
| Visión: dos caminos, dos ediciones | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Arquitectura y frontera entre hermanitos | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| Guía USB paso a paso | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| ISO booteable y Secure Boot | [docs/iso-booteable.md](docs/iso-booteable.md) | [docs/iso-booteable.en.md](docs/iso-booteable.en.md) |
| Kernel Rust nativo | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live e instalador guiado | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Probar sin tocar el disco (semáforo) | [docs/probar-sin-tocar-disco.md](docs/probar-sin-tocar-disco.md) | [docs/try-without-touching-disk.en.md](docs/try-without-touching-disk.en.md) |
| Tarjeta USB imprimible | [docs/tarjeta-usb.md](docs/tarjeta-usb.md) | [docs/usb-card.en.md](docs/usb-card.en.md) |
| Kernel Rust: compuerta etapa 4 | [docs/kernel-rust-etapa4.md](docs/kernel-rust-etapa4.md) | [docs/kernel-rust-stage4.en.md](docs/kernel-rust-stage4.en.md) |
| Interconexiones del ecosistema | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Filosofía | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Licencias y monetización | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Seis estrategias aplicadas | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Segunda opinión de Gemini aplicada | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase como proveedor de modelos locales | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Cambios | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Vitrina (fuente) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Comunidad y proyecto | Enlace |
|---|---|
| Cómo contribuir | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Código de conducta | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Seguridad | [SECURITY.md](SECURITY.md) |
| Soporte | [SUPPORT.md](SUPPORT.md) |
| Avisos de terceros | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| Licencia | [LICENSE](LICENSE) |

---


---

<!-- m374-mapa-visual -->
## 🗺️ Mapa visual del repositorio

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

Este mapa resume solo lo que el repositorio contiene de verdad hoy: 143 archivos en el árbol, lenguaje principal Shell y licencia MIT. Los distintivos de arriba son dinámicos de GitHub (último commit, tamaño y lenguaje), no cifras escritas a mano; si algo cambia en el repo, el distintivo cambia solo.

### Arquitectura y flujo, de un vistazo

```mermaid
flowchart LR
  U["USB o ISO grabada"]
  B["Arranque Alpine diskless en RAM"]
  CO["Consola o escritorio liviano con Chase"]
  P["Persistencia en CHASEDATA"]
  K["Kernel Rust experimental (kernel-rust/)"]
  D["Documentación (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| Qué quieres | Dónde está | Cómo se usa / cómo entrar |
|---|---|---|
| Documentación (docs/) | [`docs/`](docs/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Kernel Rust experimental (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Arranque Alpine diskless en RAM | [`rootfs-desktop/`](rootfs-desktop/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Arranque Alpine diskless en RAM | [`rootfs/`](rootfs/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Scripts de la casa (scripts/) | [`scripts/`](scripts/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Perfil del autor | [`site/`](site/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Verificación y evidencia | [`tests/`](tests/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |
| Plantillas y herramientas | [`tools/`](tools/) | Abrir la carpeta o archivo enlazado y seguir su propio README o guía. |

### Formas, plataformas y versiones reales

| Forma / plataforma | Dónde está | Nota honesta |
|---|---|---|
| ISO Debian liviana v0.63-debian | [Release v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) | Descarga y notas en la página de releases enlazada. |
| ISO Debian (unico archivo, sin edicion terminal) v0.63-debian | [Release v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian) | Descarga y notas en la página de releases enlazada. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Detalle paso a paso en las secciones de arriba de este README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Detalle paso a paso en las secciones de arriba de este README. |
| Releases anteriores (historia) | [Releases](https://github.com/iglm/chase-os/releases) | Descarga y notas en la página de releases enlazada. |

Autor: **Lucas Mateo Tabares Franco** · Licencia MIT · Repositorio: [`iglm/chase-os`](https://github.com/iglm/chase-os)

## Donaciones

Si ChaseOS te sirve, puedes apoyar el trabajo de Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, mínimo >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Autor: **Lucas Mateo Tabares Franco** · Licencia [MIT](LICENSE)

[Vitrina](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Releases de Chase](https://github.com/iglm/chase/releases/tag/v0.63)

*Chase sí usa IA, extremadamente eficientemente: herramientas locales primero, modelo solo cuando hace falta.*

</div>
