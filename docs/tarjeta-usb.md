# ChaseOS — Tarjeta de arranque (imprimir y pegar a la USB)

[Español](tarjeta-usb.md) · [English](usb-card.en.md)

> Versión honesta al 2026-12-23: la ISO publicada vigente es
> **ChaseOS v0.57-debian** con Chase v0.57 precargado (una sola ISO
> Debian liviana con su `.sha256`, en las releases de `iglm/chase-os`);
> el agente suelto vigente es Chase v0.58. No viene asset firmado: si
> el PC exige Secure Boot, la guía Rufus de la vitrina explica
> desactivarlo (en HP, Esc+F10 y luego Esc+F9). La prueba en hardware
> real de esta ISO sigue pendiente; esta tarjeta no la promete.

## Para quien prepara la USB

1. **Una sola edición recomendada:** la ISO Debian liviana
   (`chaseos-0.57-debian-x86_64.iso`, 1.692.086.272 bytes, trae Chase
   v0.57 precargado). No le des a elegir entre varias ISO a quien no
   sabe qué es Secure Boot; no hay edición solo terminal en esta
   release.
2. **Grabar borra la USB, no el disco, si eliges bien:** desconecta las
   demás USB, confirma tamaño y nombre en voz alta y verifica el
   SHA-256 tú antes de grabar.
3. **La persistencia no viene de fábrica en modo DD:** grabando con
   dd/Rufus modo DD la sesión vive en RAM y al apagar se pierde, salvo
   que crees la partición `CHASEDATA` en el espacio libre y la
   compruebes arrancando dos veces (la segunda debe recordar). Si no,
   dilo claro: «prueba de un día, no guarda».
4. **La USB guarda claves en claro por defecto:** trátala como la llave
   de tu casa. ChaseOS lo declara en la primera pantalla. Si se
   pierde, revoca el token de Telegram y rota las claves API ese mismo
   día. LUKS opcional: ver la [guía USB](guia-usb.md).
5. **Secure Boot:** si el PC dice «Secure Boot Violation», la ISO
   normal no va firmada. No desactives nada a ciegas: la variante
   `-secureboot` se construye en local según la
   [guía de la ISO](iso-booteable.md).
6. **Semáforo:** `chase-semaforo` es un comando de solo lectura que
   dice si probar es verde y qué bloquea instalar. Córrelo tú en la
   primera pantalla si la persona quiere instalar algún día; instalar
   junto a Windows sigue bloqueado hasta probarlo en hardware real con
   respaldo.

## Para quien arranca

**Probar ChaseOS no toca el disco de tu computador.** Corre en memoria
desde la USB: no instala nada, no borra Windows, no cambia tus
archivos. Si algo sale mal: apaga, retira la USB y enciende normal. Tu
computador queda exactamente como estaba.

## Encender desde la USB

1. Apaga el computador. Conecta la USB de Chase.
2. Enciende y oprime varias veces la tecla de tu marca: **Dell** F12 ·
   **HP** Esc y luego F9 · **Lenovo** F12 · **Asus** F8 · **MSI** F11 ·
   **Acer** F12 · **Samsung** F10.
3. En el menú elige la USB —suele decir su marca o «UEFI: USB»—. Nunca
   elijas el disco interno: ese es tu Windows, no se toca.
4. Si ves el escritorio de Chase, ya estás dentro. Si ves Windows, no
   pasó nada malo: solo arrancó como siempre; apaga e inténtalo de
   nuevo oprimiendo la tecla desde el encendido.

## Salir sin miedo

Apaga desde el menú cuando puedas (así la USB termina de guardar),
retira la USB y enciende normal. Nada quedó instalado.
