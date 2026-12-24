# Drivers y licencias en ChaseOS Debian (M-386)

Autor: Lucas Mateo Tabares Franco · Licencia MIT (este documento)

ChaseOS precarga drivers para que el equipo funcione al arrancar:
WiFi, vídeo, audio, Bluetooth, impresoras y escáner. Todo sale de los
repositorios oficiales de Debian trixie; nada se descarga de sitios
sueltos. La sección `non-free-firmware` de Debian contiene firmware
privativo cuya licencia permite redistribuirlo tal cual (por eso
Debian lo distribuye); no es software libre y se declara como es.

## Firmware privativo redistribuible (non-free-firmware)

| Paquete | Para qué | Licencia (resumen honesto) |
|---|---|---|
| firmware-iwlwifi | WiFi Intel | Licencia Intel: redistribución permitida sin modificar, uso solo con hardware Intel |
| firmware-realtek | WiFi/red Realtek | Licencia Realtek: redistribución permitida |
| firmware-atheros | WiFi Atheros/Qualcomm | Licencia Qualcomm Atheros: redistribución permitida |
| firmware-brcm80211 | WiFi Broadcom | Licencia Broadcom: redistribución permitida |
| firmware-amd-graphics | GPU AMD (amdgpu) | Licencia AMD: redistribución permitida |
| firmware-nvidia-graphics | GPU NVIDIA con nouveau | Licencia NVIDIA: redistribución permitida |
| firmware-misc-nonfree | Varios (red, GPU, etc.) | Licencias de cada fabricante, redistribución permitida |
| firmware-linux-nonfree | Metapaquete de firmware | Agrupa los anteriores |
| firmware-sof-signed | Audio Intel SOF | BSD/Intel, redistribución permitida |
| intel-microcode | Microcódigo CPU Intel | Licencia Intel: redistribución permitida, sin benchmark comparativo |
| amd64-microcode | Microcódigo CPU AMD | Licencia AMD: redistribución permitida |

## Drivers libres

- Vídeo: Mesa (OpenGL/Vulkan), `xserver-xorg-video-all` e Intel,
  nouveau (NVIDIA libre) y amdgpu; aceleración VA-API Intel.
- Impresora básica funcional: CUPS con Gutenprint (GPL) y foo2zjs
  (sin `printer-driver-all`, HPLIP ni Foomatic, recorte liviano);
  descubrimiento en red con Avahi/cups-browsed e IPP-USB instalados
  pero desactivados por defecto en vivo (se activan con
  `sudo systemctl enable --now cups-browsed avahi-daemon`); escáner con SANE,
  sane-airscan (eSCL/AirScan) y Simple Scan; gestor gráfico
  system-config-printer. Todo en español.
- Bluetooth (BlueZ, desactivado por defecto en vivo), audio ALSA,
  red NetworkManager.

## Declarado sin fingir

- El driver privativo completo de NVIDIA (`nvidia-driver`, sección
  non-free) NO va en la ISO: es grande, compila módulos DKMS contra el
  kernel y su licencia es más restrictiva. Con nouveau más
  firmware-nvidia-graphics la pantalla funciona; quien necesite el
  privativo puede instalarlo desde la tienda/repos tras instalar.
- Algunos WiFi muy nuevos o impresoras muy específicas pueden pedir
  firmware o PPD adicionales; el Centro ChaseOS y la tienda ayudan.
- Modelo local: motor llama.cpp (MIT) y Qwen2.5 GGUF (Apache-2.0)
  configurados con descarga guiada verificada por SHA-256; el modelo
  no viene precargado en la ISO por tamaño (0,4–1,1 GB según RAM).
