# ChaseOS — mini sistema operativo agente en USB

[Español](README.md) · [English](README.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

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

## Visión y vitrina

La visión completa —dos caminos (Alpine hoy, Rust nativo mañana), edición liviana solo terminal y edición desktop, PCs viejos como primera frontera y monetización después del proyecto sólido— está en [docs/vision.md](docs/vision.md). La vitrina pública con instaladores y repos es [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) (fuente en `site/`).

El mapa canónico de interconexiones entre Chase, ChaseOS, GemBridge y demás hermanitos —contratos, instalación tipo netinstall sin precargar y retroalimentación técnica— está en [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md).

Chase como proveedor y gestionador de modelos locales —viabilidad frente a Ollama, diseño por etapas y por qué hoy es módulo y no repo nuevo— está en [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md).

Las seis estrategias aplicadas —fricción humana, anillos de validación, tres carriles, pruebas en español, trazabilidad y degradación elegante— están en [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md).

La segunda opinión de Gemini ya aplicada —foco 30/90 días, niveles de evidencia, puertas de seguridad y criterios de pausa del kernel Rust— está en [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md).

## Cómo funciona

- Alpine Linux diskless mínimo corre en RAM desde la USB.
- Una capa `chaseusb.apkovl.tar.gz` (apkovl) pone Chase en
  `/usr/local/bin/chase` y lo abre en tty1.
- Red cableada por DHCP (`eth0`) al arrancar.
- Persistencia fuera de RAM: partición etiquetada `CHASEDATA`
  (recomendado) o carpeta `ChaseUSB/` en la partición de arranque.
  Ahí viven `config/chase.env`, `cerebro/` y el modo de arranque.
- Telegram seguro por defecto: en modo chat queda `standby` para no
  robar mensajes a otra instancia; solo el modo `telegram` explícito
  se vuelve el único escuchante activo del bot.

## Modos

El archivo `chase-usb-mode.txt` en la persistencia decide el modo:
`chat` (defecto), `telegram`, `desktop`, `scheduler` o `shell`
(rescate). Detalle en [docs/arquitectura.md](docs/arquitectura.md).

## Construir la capa

Descarga el binario Linux x86_64 de una
[release de Chase](https://github.com/iglm/chase/releases), verifica
su SHA-256 publicado y:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

Preparar la USB y arrancar: [docs/guia-usb.md](docs/guia-usb.md).

## Vía nativa: sistema operativo desde cero en Rust

La ruta Alpine de arriba es el producto que funciona hoy y queda
intacta. En paralelo comenzó la vía nativa: `kernel-rust/` es la
semilla de un núcleo Rust `no_std` UEFI x86_64, cero crates externos,
que arranca sin sistema operativo debajo, reporta el mapa de memoria
real y se verifica en QEMU/OVMF con marcador serial. Etapa 1 de una
hoja de ruta por etapas; todavía no corre al agente. Detalle:
[docs/kernel-rust.md](docs/kernel-rust.md).

## Límites honestos

- Hoy x86_64 (Intel/AMD). ARM, Raspberry Pi y Apple Silicon fuera.
- Red cableada es la ruta confiable; Wi-Fi depende del chip y no se
  promete en cualquier portátil.
- La USB guarda claves en `config/chase.env`: trátala como llave,
  respaldo cifrado y rotación si se pierde.
- Falta la prueba en hardware real por equipo: arrancar una USB
  concreta y confirmar red, consola y persistencia tras reiniciar.
  La capa se prueba sin hardware con `tests/test-usb-os.sh`.

## Donaciones

Si ChaseOS te sirve, puedes apoyar el trabajo de Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, mínimo >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

## Live e instalador guiado

Probar sin instalar desde la USB, instalar al ladito de Windows
(arranque dual) o tomar todo el disco: `chase-install` detecta,
muestra el plan y nunca encoge la partición de Windows por su
cuenta. Detalle: [docs/live-e-instalador.md](docs/live-e-instalador.md).
