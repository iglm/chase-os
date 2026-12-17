# Probar ChaseOS sin tocar el disco — el semáforo

[Español](probar-sin-tocar-disco.md) · [English](try-without-touching-disk.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Arrancas el PC desde la USB de ChaseOS y ya estás **probando en
vivo**: el sistema completo corre en RAM, Chase responde en la
consola o el escritorio, y **el disco interno no se toca**.
Apagas, retiras la USB y el PC vuelve a ser el de siempre, con
su Windows intacto. Tu cerebro y configuración viven en la USB
(`CHASEDATA`/`ChaseUSB`), no en el disco.

## El semáforo: `chase-semaforo`

En la consola de ChaseOS, un comando de **solo lectura** (no
monta, no escribe, no particiona) traduce el preflight del
instalador a un semáforo en lenguaje simple:

```bash
chase-semaforo
```

| Color | Qué significa | Qué hacer |
|---|---|---|
| 🟢 **VERDE** — Probar sin tocar el disco | Siempre seguro en vivo desde la USB | Prueba tranquilo; `chase-install probar` lo explica |
| 🟡 **AMARILLO** — Instalar al ladito de Windows | El preflight no encontró bloqueos | Respaldo fuera del equipo + clave BitLocker a mano; plan exacto con `chase-install junto` antes de escribir |
| 🔴 **ROJO** — Junto a Windows todavía no | Hay bloqueos (hibernación, BitLocker, sin espacio sin asignar, ESP…) | Probar en vivo sigue verde; resuelve cada `BLOQUEO=` y repite `chase-semaforo` |
| 🔴 **ROJO** — Todo el disco | Borra Windows y todo el disco elegido | Solo PC viejo dedicado, respaldo verificado y confirmación escrita; plan con `chase-install todo` |

Salida máquina para scripts: `SEMAFORO_PROBAR=VERDE`,
`SEMAFORO_JUNTO=AMARILLO|ROJO`, `SEMAFORO_TODO=ROJO`,
`SOLO_LECTURA=si`.

## Lo que probar nunca hace

- No encoge ni escribe la partición de Windows, no toca la EFI
  ni el arranque, no pide ni guarda tu clave de BitLocker.
- Instalar es otra decisión, explícita y separada: ver
  [live-e-instalador.md](live-e-instalador.md) (plan antes que
  escritura, preflight solo lectura, confirmación escrita).
