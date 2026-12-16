# Arquitectura ChaseOS

[Español](arquitectura.md) · [English](architecture.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

## Frontera entre hermanitos

| Pieza | Repo | Responsabilidad |
|---|---|---|
| Chase | `iglm/chase` | Agente: router, memoria, herramientas, modelos, canales, frenos |
| ChaseOS | `iglm/chase-os` | Arranque USB: Alpine diskless, consola, red, persistencia, modo |

Contrato: ChaseOS solo consume el binario Linux x86_64 publicado de
Chase y le pasa entorno (`CHASE_PORTABLE_DIR`, `CHASE_CEREBRO`,
`CHASE_ENV_FILE`, `CHASE_INSTANCE_KIND=usb-os`, rol Telegram). No
parchea al agente ni duplica su lógica. Si Chase cambia su CLI, el
ajuste vive aquí en `rootfs/usr/local/bin/chase-usb-init`.

## Piezas

- `rootfs/` — capa apkovl: hostname `chaseusb`, inittab con Chase en
  tty1 y rescate en tty2/tty3, red DHCP, servicio local de arranque.
- `rootfs/usr/local/bin/chase-usb-init` — busca persistencia
  (`CHASEDATA` o `ChaseUSB/`), crea estructura, lee modo, fija rol
  Telegram seguro y ejecuta Chase.
- `scripts/build-overlay.sh` — empaqueta rootfs + binario Chase
  verificado en `chaseusb.apkovl.tar.gz` determinista.
- `tests/test-usb-os.sh` — simulación sin hardware: modos, roles,
  persistencia y contenido del apkovl.

## Hoja de ruta honesta

1. Prueba en hardware real x86_64 (red, consola, reinicio).
2. Imagen USB completa descargable, no solo apkovl.
3. Wi-Fi guiado por chip cuando haya prueba real.
4. ARM/Raspberry Pi solo con binario y arranque probados.
