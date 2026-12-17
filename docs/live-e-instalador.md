# ChaseOS live e instalador guiado — al ladito de Windows o todo el disco

[Español](live-e-instalador.md) · [English](live-and-installer.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> **La idea de Lucas:** como al instalar Linux, ChaseOS debe poder
> probarse en vivo desde la USB —todo el sistema funcionando sin
> tocar el disco— y desde ahí, con un botón o un comando simple,
> instalarse en el computador: **al ladito de Windows** o **tomando
> todo el disco**. Esa instalación guiada es indispensable, tanto en
> la versión Alpine de hoy como en la vía nativa Rust.

## Las tres opciones, en lenguaje simple

Al arrancar desde la USB, ChaseOS ya está en **modo live**: el
sistema completo corriendo en RAM, Chase en la consola o en el
escritorio, y el disco interno intacto. Desde ahí, `chase-install`
(en terminal) o el botón **Instalar ChaseOS** (en `chase desktop`,
contrato: el botón ejecuta `chase-install`) ofrece:

1. **Probar sin instalar.** Seguir en vivo desde la USB. Nada se
   escribe en el disco; cerebro y configuración viven en
   `CHASEDATA`/`ChaseUSB/`. Semáforo solo lectura:
   `chase-semaforo` — ver [probar-sin-tocar-disco.md](probar-sin-tocar-disco.md).
2. **Instalar al ladito de Windows (arranque dual).** Windows se
   conserva intacto y al encender el PC se elige Windows o ChaseOS.
3. **Instalar tomando todo el disco.** Para PCs viejos dedicados:
   borra el disco elegido, con confirmación escrita explícita.

## Seguridad: lo que el instalador nunca hace

- **Nunca encoge la partición de Windows por su cuenta.** Junto a
  Windows solo instala en espacio libre *sin asignar* (mínimo
  16 GB). Si no hay, guía a la persona a reducir el volumen desde
  el propio Windows (Administración de discos), reiniciar Windows
  una vez y volver a arrancar la USB. Así lo hacen las
  distribuciones serias y así se evita corromper NTFS.
- **BitLocker:** si el disco está cifrado, la persona debe tener su
  clave de recuperación a mano. ChaseOS no la pide ni la guarda.
- **Respaldo primero**, siempre, antes de cualquier instalación.
- **Plan antes que escritura:** por defecto `chase-install` solo
  detecta y muestra el plan verificado. La escritura real exige
  root, activación explícita y frase de confirmación escrita.
- **Preflight solo lectura, plan exportable:**
  `chase-install preflight junto --exportar plan.txt` (o `todo`) no
  monta ni escribe nada salvo ese plan, y declara cada bloqueo en su
  línea `BLOQUEO=`: Windows hibernado o sin verificar (escribir junto
  a un NTFS hibernado lo corrompe), ESP ausente, ambigua o menor de
  100 MiB, Windows/`CHASEDATA`/disco ambiguos, BitLocker activo o sin
  verificar y espacio libre insuficiente. `RESULTADO=LISTO|BLOQUEADO`
  y salida 0/3.
- **`CHASEDATA` por UUID y manifiesto, no solo etiqueta:** la
  partición se adopta solo si su UUID coincide con el
  `chaseos-manifiesto.env` guardado en ella (se crea atómico la
  primera vez sobre partición vacía o ya Chase). Dos `CHASEDATA`, un
  clon con otro UUID, datos ajenos bajo la etiqueta o falta de UUID
  caen a sesión RAM declarada; con varias USB, `CHASEDATA_UUID=<uuid>`
  fija la exacta.
- Se reutiliza la partición EFI existente y se agrega la entrada
  “ChaseOS” al menú de arranque; Windows sigue siendo opción.
- Secure Boot y arranque UEFI/BIOS se detectan y se declaran; no se
  promete lo no probado en ese equipo.

## Estado honesto por camino

| Camino | Live | Instalador |
|---|---|---|
| **Alpine (hoy)** | Diskless en USB, Chase en consola/desktop, persistencia `CHASEDATA` | `chase-install` con detección, planes de las 3 opciones y frenos; escritura junto a Windows bloqueada hasta prueba en hardware real con respaldo |
| **Rust nativo** | Etapa 1 en QEMU; live real cuando existan pantalla, disco y red verificados | Mismo contrato de experiencia: probar, junto a Windows o todo el disco; no se promete antes de probarlo |

La experiencia es una sola en ambos caminos; cambia la base, no lo
que la persona ve ni las preguntas que se le hacen.

## ¿Vamos por el camino correcto de lenguaje?

Sí, y esta es la recomendación técnica con alternativas examinadas:

- **Rust para el núcleo nativo:** es el lenguaje correcto para un
  sistema operativo desde cero hoy —control de memoria sin
  recolector, seguridad sin perder velocidad, ecosistema UEFI y
  precedente real (Redox OS, partes del kernel de Linux en Rust).
- **Go para Chase, el agente:** binario único, rápido de desarrollar
  y ya maduro; Go no es lenguaje de kernel y no debe serlo aquí.
- **Shell/POSIX como pegamento en Alpine:** el instalador guiado y
  el arranque live son scripts pequeños, auditables y sin
  dependencias; cuando la vía Rust madure, esa lógica migra a Rust
  sin cambiar la experiencia.
- **Alternativas descartadas por ahora:** C (más riesgo de memoria
  sin ventaja para un equipo pequeño), Zig (prometedor, ecosistema
  de sistema operativo aún menor), Go para el kernel (espera un
  sistema debajo; existen experimentos, no es la ruta seria).

Conclusión: Alpine funcionando hoy, Rust naciendo aparte, Go como
agente en ambos. Sin fricción y sin reescribir lo que ya sirve.
