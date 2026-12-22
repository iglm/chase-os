# Prueba de ChaseOS en hardware real — guía de hoy

[Español](prueba-hardware-real.md) · [English](real-hardware-test.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Esta es la primera prueba en un equipo real. Hasta hoy la ISO
solo estaba probada en máquina virtual (QEMU), así que tu
prueba es la compuerta: lo que pase aquí manda sobre cualquier
promesa. La prueba es **en vivo desde USB**: el sistema corre
en RAM, el disco interno no se toca, y al apagar y retirar la
USB el equipo vuelve a ser el de siempre.

## 1. Bajar y verificar

- **Escritorio liviano** (la recomendada): la ISO `x86_64` sin
  «terminal» en el nombre, de la release que te entreguemos
  hoy con su enlace directo y SHA-256. Ojo: `releases/latest`
  puede seguir mostrando la ISO anterior sin wifi hasta que
  publiquemos esta; baja la del enlace entregado, no otra.
- **Solo terminal**: para equipos con poca RAM.
- **RAM honesta**: todo el sistema vive en RAM. Escritorio:
  4 GB recomendados. Terminal: 2 GB mínimo. Con menos, la
  sesión puede quedarse sin memoria y no es culpa del equipo.
- Verifica el SHA-256 contra el `.sha256` de la misma release
  antes de grabar. En Windows:
  `Get-FileHash .\la-iso.iso -Algorithm SHA256`; en Linux:
  `sha256sum -c la-iso.iso.sha256`.

## 2. Pasar a USB

- **Windows**: Rufus o balenaEtcher, elige la ISO y tu USB.
  Si Rufus pregunta el modo, «imagen ISO» o «DD» sirven; la
  USB se borra completa, respalda antes lo que tenga.
- **Linux**: balenaEtcher, o
  `sudo dd if=la-iso.iso of=/dev/sdX bs=4M status=progress conv=fsync`
  cambiando `sdX` por tu USB (verifica con `lsblk` cuál es:
  equivocarse de disco borra ese disco).

## 3. Arrancar sin instalar

1. Apaga el equipo por completo (no suspender).
2. Enciende y abre el menú de arranque (suele ser F12, F8,
   Esc o F2 según la marca) y elige la USB.
3. En el menú de ChaseOS deja «escritorio liviano» o elige
   «solo terminal». No instales nada hoy: instalar junto a
   Windows sigue bloqueado hasta esta prueba con respaldo.
4. Si el equipo dice «Secure Boot Violation», anótalo o
   tómale foto: la ISO normal no va firmada porque Alpine no
   publica artefactos firmados, y la variante firmada se
   construye aparte. No desactives cosas a ciegas; el mensaje
   exacto es el dato que necesitamos.

## 4. Qué probar, en orden

1. **Arranque**: llega al escritorio o a la consola sin
   quedarse colgado. Anota cuánto tardó más o menos.
2. **Pantalla, teclado, ratón/táctil**: se ve bien, el
   teclado escribe la ñ y las tildes (distribución latam),
   el táctil mueve y hace clic.
3. **Bienvenida**: clic derecho en el escritorio →
   «Que probar hoy», o en terminal `chase-bienvenida`.
4. **Red cableada**: conecta el cable; debe entrar sola.
5. **Wifi**: menú → «Conectar wifi» o en terminal
   `chase-wifi`. Lista las redes, eliges la tuya y escribes
   la clave oculta. La clave queda solo en RAM.
6. **Diagnóstico**: `chaseos-diag` — semáforos de equipo,
   red, wifi, disco y Chase, con siguiente paso si algo no
   está verde.
7. **Chase responde**: en la consola o en el navegador
   (Chase Desktop). Sin clave igual resuelve lo local a
   0 tokens; con `chase-asistente` eliges modelo.
8. **Paquetes nuevos**: `nano`, `htop`, `tmux`, `rg`
   (ripgrep), `eza`, `fd`, `hx` (helix), `dust`, `sd`,
   `lspci`, `lsusb`, `smartctl`, y en el escritorio
   archivos (pcmanfm), PDF (mupdf), imágenes (feh) y
   editor gráfico (mousepad) desde la terminal; el menú trae
   Archivos (pcmanfm).
9. **Rustyard**: `rustyard search grep` busca alternativas
   Rust; instalar es solo si tú lo ordenas:
   `rustyard install ripgrep` te pedirá confirmación y
   verifica el checksum. Nada se instala solo.
10. **TOON**: `chaseos-toon ejemplo` muestra JSON contra
    TOON y los tokens estimados de cada uno en ese ejemplo.
11. **Apagado limpio**: menú → «Apagar». Retira la USB y
    enciende: tu sistema de siempre, intacto.

## 5. Si algo falla

No pelees con el equipo: anota en qué paso ibas y pásanos
una de estas tres cosas, la que puedas:

- La salida de `chaseos-diag` (foto legible sirve).
- El archivo de `chaseos-diag exportar`, que se guarda en
  la USB para pasarlo desde otro equipo.
- Una foto de la pantalla con el mensaje exacto.

Con el fallo exacto se repara; sin eso, sería adivinar.

## Qué entró en esta mejora

- **Paquetes Alpine declarados**: firmware y drivers de
  wifi/red/gráficos comunes, `wpa_supplicant` + `iw` +
  `dhcpcd` para wifi de verdad, diagnóstico y rescate,
  editor y terminal decentes, visor de PDF y de archivos,
  fuentes e idioma español, y alternativas Rust del
  catálogo Rustyard que cupieron con utilidad real.
- **Herramientas propias en Go**: `chaseos-diag`
  (diagnóstico en paralelo con goroutines, contexto y
  cota) y `chaseos-toon` (TOON para ahorrar tokens con
  tablas), binarios estáticos sin dependencias.
- **Rustyard CLI** precargada y verificada por SHA-256:
  buscar es libre, instalar solo con tu confirmación.

Límites honestos: sigue sin probar en hardware real hasta
tu prueba de hoy; el navegador sigue siendo liviano
(NetSurf), no un navegador completo; el firmware Cypress
(CYW) quedó fuera por tamaño, así que un portátil con ese
chip puede no ver wifi y el diagnóstico lo dirá; los
binarios que Rustyard instale son de su catálogo y en esta
ISO musl algunos pueden no correr, por eso instalar es solo
con tu confirmación; y la persistencia en USB sin cifrar se
trata como una llave.
