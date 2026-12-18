# Chase en USB como mini sistema operativo agente

[Español](guia-usb.md) · [English](usb-guide.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Hay dos formas de llevar Chase en una USB. No son lo mismo:

| Forma | Qué hace | Cuándo usarla |
|---|---|---|
| **USB portable** (`chase-usb-portable.zip`) | Corre dentro de Windows, Linux o macOS ya encendido. Doble clic al lanzador; config y cerebro quedan en la USB. | Uso diario en computadores conocidos. Guía en el repo Chase: https://github.com/iglm/chase/blob/main/docs/usb-portable.md |
| **USB mini sistema operativo** (`chaseusb.apkovl.tar.gz`) | El computador arranca desde la USB con Alpine Linux diskless mínimo en RAM y Chase aparece en la consola como agente. No instala nada en el disco interno. | Equipo sin sistema útil, rescate, kiosco agente o llevar tu Chase a una máquina x86_64 y encenderla con él. |

Chase sigue siendo Chase: binario Go único, cerebro Markdown tuyo,
herramientas locales primero, modelo solo cuando hace falta y frenos
para publicar, gastar, borrar o enviar a terceros. Alpine es solo la
cáscara mínima que enciende red, consola y persistencia; no convierte
a Chase en una distro pesada ni en un kernel propio.

## Qué trae el paquete

Cada release de Chase incluye `chaseusb.apkovl.tar.gz`; este repo hermanito es la fuente de esa capa y puede construirla con `scripts/build-overlay.sh` desde un binario Chase verificado, una capa (apkovl) para
Alpine diskless con:

- Chase Linux x86_64 en `/usr/local/bin/chase`.
- Arranque en consola: tty1 abre el chat de Chase; tty2/tty3 quedan
  como consolas de rescate.
- Red cableada por DHCP (`eth0`) al arrancar.
- Persistencia fuera de RAM: busca primero una partición etiquetada
  `CHASEDATA`; si no existe, usa una carpeta `ChaseUSB/` en la
  partición de arranque montada.
- Configuración y cerebro en esa persistencia:
  `config/chase.env` y `cerebro/`.
- Rol Telegram seguro por defecto: en modo chat queda `standby`, para
  no robar mensajes al Chase del servidor. Solo el modo `telegram`
  explícito se vuelve el único escuchante activo del bot.

## Preparar la USB arrancable

Necesitas una USB de 2 GB o más; 8 GB o más si guardarás documentos.
**Prepararla borra su contenido.** Haz respaldo antes.

1. Descarga la imagen **standard x86_64** de Alpine Linux desde su
   sitio oficial y verifica su checksum publicado.
2. Crea el medio arrancable personalizable de Alpine en una partición
   FAT32 de la USB. La ruta oficial es `setup-bootable` desde Alpine;
   también puedes grabar la ISO con una herramienta de USB arrancable
   y luego usar una segunda partición persistente.
3. Copia `chaseusb.apkovl.tar.gz` de la release de Chase a la raíz de
   la partición de arranque. El nombre importa: el hostname del mini
   sistema es `chaseusb`.
4. Crea la persistencia, una de estas dos:
   - Recomendado: segunda partición etiquetada exactamente
     `CHASEDATA`, en ext4 si solo la usará este sistema o exFAT si
     también quieres leerla desde Windows/macOS. La etiqueta sola no
     identifica: al primer arranque ChaseOS guarda en ella
     `chaseos-manifiesto.env` con el UUID de la partición y después
     solo la adopta si ese UUID coincide. Si hay dos particiones
     `CHASEDATA` conectadas no adivina: cae a sesión RAM declarada
     salvo que fijes `CHASEDATA_UUID=<uuid>` (míralo con `blkid`).
   - Simple: carpeta `ChaseUSB/` en la partición de arranque, con
     subcarpetas `config/` y `cerebro/` si quieres prepararlas antes.
     La carpeta tiene el mismo trato que la partición: solo se adopta
     en un medio removible/USB con UUID conocido y manifiesto que
     nombre ese UUID, y **nunca se crea en un disco interno** ni en el
     primer medio escribible que aparezca. Si hay varios medios
     removibles y ninguno verificado, ChaseOS cae a sesión RAM
     declarada en vez de adivinar.
5. Arranca el computador desde la USB (menú de arranque UEFI/BIOS).
   Si el PC dice «Secure Boot Violation», no desactives nada todavía:
   esta capa armada a mano no va firmada, y para esos equipos existe
   la [ISO edición `-secureboot`](iso-booteable.md), que arranca con
   Secure Boot activado. Desactivar Secure Boot es último recurso y
   solo si entiendes el riesgo en ese equipo.
6. Primera vez: Chase abre `setup` en consola y guarda la
   configuración en la USB. Elige proveedor/modelo y, si quieres,
   Telegram con un bot propio. No pegues claves en chats ni repos.

## Modos de arranque

El archivo `chase-usb-mode.txt` en la persistencia decide el modo.
Si no existe, se crea con `chat`.

| Modo | Resultado |
|---|---|
| `chat` | Consola principal con Chase. Telegram en espera. |
| `telegram` | Chase escucha el bot como instancia activa única. Úsalo solo si el servidor/PC no está escuchando el mismo bot. |
| `desktop` | Interfaz local de Chase. En consola sin navegador puede no abrir ventana; el chat es la ruta confiable del mini sistema. |
| `scheduler` | Solo programador seguro de tareas. |
| `shell` | Consola de rescate para mantenimiento. |

Para cambiarlo, edita ese archivo desde otro computador o desde la
consola de rescate y reinicia.

## Actualizar sin perder memoria

Descarga el nuevo `chaseusb.apkovl.tar.gz`, reemplaza el anterior en
la partición de arranque y conserva `CHASEDATA` o `ChaseUSB/`. Tu
configuración, cerebro, ledger y modo quedan intactos. Verifica
siempre el SHA-256 publicado en la release.

## Avisos en lenguaje llano, antes de empezar

- **La persistencia no va cifrada.** `CHASEDATA`/`ChaseUSB` guarda tu
  configuración y tus claves en claro: si pierdes la USB, quien la
  encuentre puede leerlas. Guárdala como una llave de la casa, haz
  respaldo cifrado en otro lugar y, si se pierde, revoca el token de
  Telegram y rota tus claves API ese mismo día.
- **BitLocker (Windows):** si tu Windows usa BitLocker y algún día
  instalas junto a él, ten tu clave de recuperación a mano antes de
  tocar particiones o el orden de arranque, porque Windows puede
  pedirla. ChaseOS no la pide ni la guarda. Probar en vivo desde la
  USB no toca tu disco ni tu BitLocker.
- **Secure Boot:** es el candado del PC que solo deja arrancar
  sistemas firmados. La ISO normal de ChaseOS no va firmada y ese
  candado la rechaza; la edición `-secureboot` trae la cadena firmada
  estándar y pasa sin desactivar nada. Si aun así tu PC la bloquea,
  anota marca, modelo y mensaje exacto antes de cambiar ajustes.
- **Corte de luz:** si se va la energía escribiendo en la USB, la
  persistencia puede quedar a medias. Apaga desde el menú cuando
  puedas y conserva el respaldo cifrado.

## Cifrado opcional con LUKS, cierre sucio y sincronización

- **Primera pantalla:** al arrancar, ChaseOS declara en pantalla si la
  persistencia va cifrada, sin cifrar o en RAM. Sin cifrar, quien tenga
  la USB lee cerebro y claves: trátala como llave.
- **LUKS opcional:** la ISO trae `cryptsetup` fijado por SHA-256
  (`scripts/base-packages.txt`). Si preparas la partición `CHASEDATA`
  como LUKS en otro Linux (formatearla borra su contenido: respaldo
  primero y frase que no pierdas, porque sin frase no hay acceso),
  ChaseOS pide la frase en la consola al arrancar, abre el volumen y
  verifica el UUID interno con el mismo manifiesto. Nada se formatea
  ni se cifra solo, y sin consola para la frase cae a RAM declarada.
  Dentro del volumen crea un sistema de archivos (ext4 recomendado) y
  deja que el primer arranque adopte y escriba el manifiesto.
- **Cierre sucio:** marcadores y manifiesto se escriben atómicos con
  sync de archivo y directorio; al arrancar se verifica la
  persistencia, se declara si la sesión anterior no cerró limpio y se
  conserva una copia de la última versión buena de `config/` +
  `cerebro/` con huellas SHA-256 (`.ultima-buena/`), que nunca se pisa
  con un estado sin verificar. Al salir Chase se hace sync y se marca
  el cierre limpio. Aun así, apaga desde el menú cuando puedas.
- **Sincronización al reconectar:** ChaseOS no inventa un servidor. Si
  dejas un ejecutable propio en `config/chase-sync-hook` dentro de la
  persistencia (el que sube lo encolado offline a tu destino), el
  enganche `chase-sync-reconectar` lo corre al volver la red
  (`/etc/network/if-up.d/chase-sync`), al arrancar con red y a mano,
  con candado, límite de tiempo, registro en `config/chase-sync.log` y
  sync al terminar. Sin hook declarado no corre nada solo; el hook
  debe ser idempotente para que reintentar no duplique.

## Límites honestos

- Hoy es **x86_64** (PC Intel/AMD). ARM, Raspberry Pi y Apple Silicon
  arrancando desde USB quedan fuera de este paquete.
- Red cableada es la ruta confiable. Wi-Fi depende del chip, firmware
  y configuración `wpa_supplicant`; no se promete en cualquier portátil.
- No hay autoejecución al conectar en Windows/macOS/Linux: eso lo
  bloquean los sistemas por seguridad. La forma portable exige abrir
  el lanzador; la forma mini sistema exige arrancar desde la USB.
- La USB contiene claves en `config/chase.env`. Trátala como llave:
  respaldo cifrado, no compartirla y, si se pierde, revocar token de
  Telegram y rotar claves API. FAT32/exFAT no dan permisos Unix reales.
- El disco interno no se toca por defecto. Las manos locales de Chase
  siguen pidiendo confirmación para acciones consecuentes.

## Verificación de esta capa

La capa se prueba sin hardware con `tests/test-usb-os.sh`:
modo chat en `standby`, modo telegram en `active`, persistencia
simulada y contenido del apkovl. La prueba que falta antes de
prometerlo en un equipo concreto es arrancar una USB real en ese
equipo y confirmar red, consola y persistencia tras reiniciar.

## Primer arranque: ¿modelo local o clave API?

No necesitas una clave API para usar ChaseOS. En el primer arranque,
Chase mira la RAM del PC donde conectaste la USB y te ofrece, en
lenguaje simple, descargar el mejor modelo local probado para ese
equipo (2 GB → Qwen2.5 0.5B, 4 GB → 1.5B, 8 GB+ → 1.5B (3B excluido: licencia no comercial)) para trabajar
sin internet y sin costo por uso, o pegar tu clave API si la tienes.
El modelo y la configuración quedan guardados en la USB
(`CHASEDATA`/`ChaseUSB`), así que el siguiente PC ya arranca listo.
Detalle: `chase modelo-local` en el repo `iglm/chase`,
`docs/modelo-local-segun-hardware.md`.
