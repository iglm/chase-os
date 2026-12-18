# Visión ChaseOS — una nueva generación de sistemas operativos agénticos

[Español](vision.md) · [English](vision.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> **Esto es visión, no estado:** lo de abajo es la idea de Lucas y
> hacia dónde va el proyecto. El estado medido hoy —ISO con Chase
> v0.46.0 precargado (publicada vigente y coincidente con
> manifiesto.env 2026-12-18) probada en QEMU, Secure Boot solo en arranque
> live y sin asset `-secureboot` en la release,
> hardware real por modelo pendiente y kernel Rust en etapa 3
> de laboratorio— está en [iso-booteable.md](iso-booteable.md) y
> [kernel-rust.md](kernel-rust.md).


> **La idea de Lucas:** ChaseOS sobre Alpine y ChaseOS nativo en Rust
> serán dos caminos del mismo producto. Tendrán una versión liviana,
> solo terminal, y una versión con el escritorio de `chase desktop`.
> Si las herramientas de coordinación se implementan bien, un PC viejo
> podrá arrancar desde una USB y despertar convertido en una máquina
> agéntica útil. Ese es el nacimiento de una nueva generación de
> sistemas operativos agénticos.

## Qué significa “sistema operativo agéntico”

Un sistema operativo tradicional arranca y espera órdenes programa
por programa. Un sistema operativo agéntico arranca con un agente
residente que conoce su memoria, sus herramientas, sus límites y su
trabajo pendiente, y coordina las piezas por el usuario en lenguaje
natural. El agente no reemplaza al sistema: lo habita. Abajo quedan
el arranque, el hardware, la red y la persistencia; arriba, Chase
decide qué herramienta local resuelve, cuándo hace falta un modelo y
cuándo debe pedir autorización.

La precisión que no se negocia: **Chase sí usa IA, extremadamente
eficientemente.** Lo frecuente se resuelve con herramientas locales
exactas; el modelo entra solo donde aporta lenguaje o juicio.

## Los dos caminos, sin fricción entre ellos

| Camino | Estado honesto | Para qué |
|---|---|---|
| **ChaseOS sobre Alpine** (`iglm/chase-os`) | Producto vigente: Alpine diskless en USB + Chase en consola | Usarlo hoy en PCs x86_64, revivir equipos viejos, persistencia en `CHASEDATA` |
| **ChaseOS nativo en Rust** (`kernel-rust/`) | Etapa 3 verificada en QEMU: salió de boot services, asignador, GOP y PS/2 propios; laboratorio | Construir, etapa por etapa, la base propia sin sistema operativo debajo |
| **Chase, el agente en Go** (`iglm/chase`) | Producto maduro: binario único, terminal y `chase desktop` | La inteligencia operativa que habita ambos caminos sin cambiar su esquema |

Separarlos evita la fricción: el agente evoluciona en su repo, la
cáscara Alpine en el hermanito y el núcleo Rust como vía nativa. El
contrato entre piezas es explícito —binario publicado, entorno,
persistencia y rol de instancia— para que ninguna capa parchee a la
otra ni duplique su lógica.

## Dos ediciones en cada camino

### Edición liviana — solo terminal

- Arranca directo al chat de Chase en consola, sin entorno gráfico.
- Pensada para PCs viejos, servidores sin pantalla, gateways y
  equipos con poca RAM: lo mínimo para red, persistencia y agente.
- Modos de servicio: `chat`, `telegram`, `scheduler` y `shell` de
  rescate, con un solo escuchante activo por bot.

### Edición desktop — el escritorio de Chase

- El mismo agente con la interfaz de `chase desktop`: chat
  principal, chats paralelos, canales de solo visualización,
  conectores, grafo, notas y ajustes.
- En Alpine, modo `desktop` sobre la misma persistencia. En la vía
  Rust, llegará cuando existan pantalla, entrada y espacio de
  usuario verificados; no se promete antes de probarlo.
- Terminal y desktop comparten cerebro, configuración y ledger: no
  son dos productos, son dos caras del mismo Chase.

## Las herramientas de coordinación que lo hacen posible

La visión solo funciona si todo coordina sin que el usuario sea el
pegamento. Las piezas necesarias, en orden:

1. **Identidad de instancia y roles** — cada Chase sabe si es USB,
   servidor, PC o teléfono, y si escucha Telegram como activo,
   standby u off. Nunca dos escuchantes peleando mensajes.
2. **Persistencia portable** — cerebro, configuración y modo viajan
   en la USB (`CHASEDATA`/`ChaseUSB/`); el disco interno no se toca.
3. **Actualización segura** — `/update` con checksum verificado e
   informe de mejoras; instaladores regenerados en cada cambio.
4. **Herramientas locales primero** — cálculo, datos, documentos,
   memoria y planificación exactos sin gastar modelo; la ruta
   interna no se le narra al usuario en cada respuesta.
5. **Frenos operativos** — pagos, publicaciones, eliminaciones y
   firmas solo con autorización previa; secretos nunca en el repo.
6. **Abstracción de hardware honesta** — red cableada primero,
   Wi-Fi chip por chip con prueba real, swap opcional apagado por
   defecto y sensores como lecturas hacia un gateway, no firmware.
7. **Prueba por etapa** — cada avance entra con prueba automática
   (QEMU en Rust, simulación en Alpine) y, cuando aplique, prueba
   en hardware real declarada como tal.

## PCs viejos: la primera frontera

Un computador que ya no sirve para un sistema pesado todavía tiene
procesador, red y disco. Con una USB ChaseOS puede volver como
terminal agéntica, nodo de tareas programadas, puerta de sensores o
escritorio liviano, sin instalar nada en su disco. Esa es la prueba
de fuego de la visión: utilidad real con hardware humilde, medida
en RAM y arranque, no en promesas.

## La vitrina: chase.lucasmateo.cloud

El proyecto ya es lo bastante maduro para tener página propia:
**https://chase.lucasmateo.cloud** es la vitrina pública de Chase y
ChaseOS —qué es, instaladores, repos, instaladores del sistema
operativo, videos y donaciones—. La fuente de la página vive en
`site/` de este repo para que evolucione con el producto.

## Monetización: después, con el proyecto sólido

Lucas no ha buscado monetizar todavía, esperando un proyecto sólido
y maduro. Cuando llegue el momento, las rutas naturales —sin cerrar
el núcleo abierto MIT— son: donaciones (ya activas), soporte e
instalación asistida, agentes gestionados para profesionales y
pymes, USB ChaseOS preconfiguradas, cursos y libros del autor. La
regla: primero que funcione y se pruebe en manos reales; el dinero
sigue a la utilidad, no al revés.

## Límites honestos de hoy

- Alpine: x86_64, red cableada confiable, Wi-Fi sin promesa
  universal, prueba en hardware real aún por equipo.
- Rust: semilla etapa 1; todavía no corre al agente ni tiene
  drivers reales. El binario Go necesitará espacio de usuario o un
  núcleo de agente portado.
- Desktop en USB: modo existente sobre Alpine; su fluidez en PCs
  viejos se mide equipo por equipo antes de afirmarla.
