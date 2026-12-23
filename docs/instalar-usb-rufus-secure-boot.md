# Instalar ChaseOS en una USB con Rufus (y qué hacer si sale «Secure Boot Violation»)

[Español](instalar-usb-rufus-secure-boot.md) · [English](install-usb-rufus-secure-boot.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Esta guía nació de una prueba real el 23 de diciembre de 2026: ChaseOS
arrancó desde una USB en un portátil HP, pero antes hubo que pasar por
Rufus y por el candado de arranque seguro del computador. Aquí queda
todo explicado en español simple, paso a paso, para que nadie tenga que
descubrirlo a punta de fotos.

![Diagrama: descargar la ISO, grabarla con Rufus, desactivar el arranque seguro si el PC lo exige y arrancar desde la USB](assets/instalar-usb-rufus.svg)

## Antes de empezar

- Una USB de 8 GB o más. **Grabarla borra todo su contenido**: copia
  primero lo que necesites.
- La ISO de escritorio de ChaseOS, desde la
  [vitrina](https://chase.lucasmateo.cloud/#descargar-chaseos) o la
  [release](https://github.com/iglm/chase-os/releases). Es el archivo
  `chaseos-0.56-debian-x86_64.iso`; los archivos `.sha256` y `latest.json`
  son solo verificación, no se graban.
- [Rufus](https://rufus.ie), gratis, en Windows.

## Paso 1: grabar la USB con Rufus

1. Conecta la USB y abre Rufus.
2. En **Dispositivo** elige tu USB. Revisa dos veces que sea la USB y
   no otro disco: lo que elijas se borra.
3. En **Elección de arranque** pulsa **SELECCIONAR** y escoge
   `chaseos-0.56-debian-x86_64.iso`.
4. Deja el resto como Rufus lo propone, que es lo que funcionó en la
   prueba real:

   | Ajuste de Rufus | Valor |
   |---|---|
   | Esquema de partición | **MBR** |
   | Sistema de destino | **BIOS o UEFI** |
   | Sistema de archivos | **FAT32** (por defecto) |
   | Tamaño del clúster | 8192 bytes (por defecto) |
   | Partición persistente | 0 (no persistente) |

5. Pulsa **EMPEZAR** y acepta el aviso de que la USB se borra. Si
   Rufus pregunta el modo de escritura, deja el recomendado.
6. Cuando diga **PREPARADO**, cierra Rufus. La USB ya es arrancable.

## Paso 2: arrancar el computador desde la USB

1. Deja la USB conectada y reinicia el computador.
2. Al encender, entra al menú de arranque. La tecla depende de la
   marca: **HP: Esc y luego F9**; Lenovo: F12; Dell: F12; Asus: Esc o
   F8; Acer: F12.
3. Elige tu unidad flash USB en la lista.
4. ChaseOS carga en vivo, sin tocar tu disco: primero verás texto de
   arranque y después el escritorio liviano con Chase.

## Paso 3: si sale «Secure Boot Violation»

Esa pantalla azul que dice «Se ha detectado una firma no válida» **no
es un daño de la USB ni de Rufus**. Es el arranque seguro (Secure
Boot) de tu computador: un candado que solo deja arrancar sistemas
firmados por Microsoft, y la ISO normal de ChaseOS todavía no va
firmada. Tienes dos caminos:

- **Camino corto, el que funcionó en la prueba real:** desactivar el
  arranque seguro en la configuración del computador, arrancar
  ChaseOS, y volver a activarlo cuando termines si quieres.
- **Camino firmado:** la variante `-secureboot` de la ISO trae la
  cadena firmada estándar (shim de Microsoft) y arranca sin tocar
  nada, pero hoy se construye en local y no viene como archivo en la
  release; ver [iso-booteable.md](iso-booteable.md).

### Desactivar el arranque seguro en un HP (paso a paso real)

1. Enciende el portátil y oprime **Esc** varias veces hasta ver el
   **Menú de inicio** azul de HP.
2. Oprime **F10** (Configuración del BIOS).
3. Con la flecha derecha ve a la pestaña **Opciones de arranque**.
4. Baja hasta **Arranque seguro [Activado]**, oprime **Intro** y
   cámbialo a **Desactivado**. No muevas nada más.
5. Oprime **F10** para guardar y salir, y acepta el cambio.
6. Al reiniciar, oprime **Esc** y luego **F9** (Menú de arranque) y
   elige tu unidad flash USB. ChaseOS debe cargar.

En otras marcas la idea es la misma: entra a la configuración
(BIOS/UEFI, normalmente F2, Suprimir o F10 al encender), busca
**Secure Boot** en las pestañas Boot, Security o Authentication,
ponlo en **Disabled**, guarda con F10 y arranca desde la USB.

> **Avisos honestos:** desactivar el arranque seguro baja una
> protección del computador; hazlo solo en tu equipo, entiende que
> cualquier USB podrá arrancar mientras esté desactivado, y vuelve a
> activarlo al terminar si no vas a usar ChaseOS seguido. Si tu
> Windows usa BitLocker, ten tu clave de recuperación a mano antes de
> cambiar ajustes de arranque, porque Windows puede pedirla. Probar
> ChaseOS en vivo desde la USB no toca tu disco ni tu Windows.

## Teclado en español Latinoamérica

Desde la próxima ISO, ChaseOS trae por defecto el teclado **español
Latinoamérica (latam)** en consola y escritorio, para que la ñ, las
tildes y los signos queden donde están en los teclados de Colombia y
la región. En la ISO Debian vigente el teclado latinoamericano (latam) es el defecto en consola, X11 y lightdm; en la ISO 0.54 la consola cargaba primero el mapa de
España (`es`); si una tecla no coincide, en consola se corrige con
`loadkeys latam` y en escritorio con `setxkbmap latam`.

## Qué sigue

- Primer arranque: Chase abre su asistente en español para elegir
  modelo local, API o solo herramientas.
- Persistencia y modos: [guía USB](guia-usb.md).
- Probar sin USB, en máquina virtual: [vitrina, sección
  VirtualBox](https://chase.lucasmateo.cloud/#virtualbox).

## Shim firmado: evaluación honesta

La solución de fondo es publicar la ISO con la cadena firmada
estándar: **shim** firmado por la UEFI CA de Microsoft, que verifica
GRUB firmado, que verifica el kernel firmado. Estado real hoy: la
variante `-secureboot` ya se construye en local con
`scripts/build-iso.sh --secure-boot` y está probada en QEMU/OVMF con
claves Microsoft, pero **no viene como archivo en la release** y la
instalación a disco aún no instala la cadena firmada. Publicarla
exige: construirla en CI en cada release, probarla en hardware real
con arranque seguro activado (HP incluido), declarar licencias
(shim BSD-2-Clause, GRUB GPL-3.0, kernel GPL-2.0, con fuente
correspondiente) y mantenerla al día con las revocaciones. Hasta
entonces, esta guía es el camino honesto: Rufus bien configurado y,
si tu PC lo exige, desactivar el arranque seguro sabiendo qué haces.
