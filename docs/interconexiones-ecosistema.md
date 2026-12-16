# Interconexiones del ecosistema Chase — mapa canónico

[Español](interconexiones-ecosistema.md) · [English](ecosystem-interconnections.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> **Idea de Lucas:** todo lo que hemos venido haciendo tiene
> interconexiones que hay que cablear y documentar muy bien, para que
> los repos no queden sueltos ni haya confusiones. GemBridge —donde
> Lucas contribuye y su companion propio— debe integrarse porque
> brinda un MCP potente. El valor no es traer programas precargados:
> si se necesita un programa específico, la persona lo descarga de
> internet y Chase/ChaseOS coordinan todo, como un instalador tipo
> Debian netinstall, no como una imagen de gigas con todo adentro.

Este documento es el mapa canónico. Si otro documento contradice
este mapa, manda este mapa y el otro se corrige.

## La regla que evita el enredo

**Todo se conecta, pero nada depende de todo.** Esa es la corrección
técnica más importante a la intuición inicial: si cada repo depende
de cada otro, un fallo tumba el conjunto y nadie sabe qué pieza
rompió qué. La forma sana es: cada pieza tiene una responsabilidad,
habla con las demás por un **contrato versionado** y **degrada con
elegancia** si la otra no está. Chase sin GemBridge sigue completo.
ChaseOS sin red sigue arrancando. Sin modelo local ni API, las
herramientas deterministas siguen resolviendo lo frecuente.

## Mapa de piezas

| Pieza | Repo | Responsabilidad única | Habla con | Si falta |
|---|---|---|---|---|
| **Chase** (agente Go) | `iglm/chase` | Router, memoria, herramientas locales, modelos, canales, frenos, ledger | ChaseOS (entorno), GemBridge (encargos), modelos locales/API, MCP/CLI | — es el centro operativo |
| **ChaseOS Alpine** | `iglm/chase-os` | Arranque USB live, red, persistencia, instalador guiado | Chase (binario publicado + entorno) | Chase corre igual en PC/servidor/teléfono |
| **ChaseOS Rust** | `iglm/chase-os` `kernel-rust/` | Núcleo nativo por etapas, hoy semilla UEFI en QEMU | Nada todavía; mañana espacio de usuario | Alpine sigue siendo el producto |
| **GemBridge** (upstream + fork) | `mingzi206-gh/GemBridge`, `iglm/GemBridge` | Puente MCP hacia Gemini: encargos con lease y evidencia | Companion, Chase por contrato `chase-gembridge-v1` | Chase sigue local; el encargo espera |
| **GemBridge companion** | `iglm/gembridge-companion-go` | Manos externas seguras solo lectura, perímetro y verificación | GemBridge, workspace conjunto | Sin manos externas; nada se rompe |
| **Lectura web universal** | `iglm/lectura-web-universal` | Leer web/X/Facebook sin cookies, con citas | Chase como dependencia versionada | Chase declara que no pudo leer |
| **Turbovec companion** | `iglm/turbovec-companion` | Memoria semántica híbrida junto a BM25 | Chase | Memoria BM25 sola |
| **Cerebro público** | `iglm/cerebro-muse-publico` | Método genérico bilingüe, sin datos privados | Humanos y agentes que aprenden el método | No es dependencia de ejecución |
| **Vitrina** | `chase.lucasmateo.cloud` (`site/` aquí) | Instaladores, repos, videos, donaciones | Releases de Chase/ChaseOS | Los repos siguen siendo la fuente |

El cerebro privado y los datos personales **nunca** son dependencia
de ningún repo público ni viajan en la USB de otra persona.

## Contratos, no parches

1. **ChaseOS → Chase:** binario Linux publicado con SHA-256
   verificado + variables de entorno (`CHASE_PORTABLE_DIR`,
   `CHASE_CEREBRO`, `CHASE_ENV_FILE`, `CHASE_INSTANCE_KIND`,
   rol Telegram). ChaseOS no parchea al agente.
2. **Chase ↔ GemBridge:** contrato `chase-gembridge-v1` — encargo
   inmutable, lease atómico con heartbeat, entrega con evidencia
   `sha256:` por archivo, verificación mecánica a 0 tokens,
   productor ≠ verificador. Perímetro: solo `encargos/` e
   `informes/`, sin shell arbitrario, sin cookies, sin secretos.
3. **Chase ↔ modelos:** catálogo vivo del proveedor o modelo local
   según hardware; herramientas locales primero, modelo solo donde
   aporta lenguaje. La ruta interna no se narra al usuario.
4. **Chase ↔ programas descargados:** manifiesto firmado (ver
   abajo), nunca “descargar y ejecutar lo que sea”.
5. **Instancias entre sí:** identidad de instancia y rol
   (activo/standby/off) para que nunca dos escuchantes peleen
   mensajes ni dos cerebros se pisen.

## Instalación tipo netinstall: base mínima, resto bajo demanda

Como el Debian netinstall que cita Lucas: la imagen trae lo mínimo
para arrancar, conectarse y preguntar; lo demás se descarga solo si
la persona lo necesita. Diseño obligatorio:

- **Base mínima firmada:** arranque, red cableada, consola/desktop
  liviano, Chase y el instalador. Nada de gigas precargadas.
- **Manifiesto de paquetes y modelos:** cada pieza descargable
  declara nombre, versión, tamaño, licencia, origen oficial y
  SHA-256. Sin manifiesto verificado no se instala.
- **Descarga bajo demanda y reanudable:** programa, modelo local o
  driver solo cuando hace falta y con el tamaño dicho antes, en
  lenguaje simple, pensando en conexiones lentas y datos caros.
- **Caché local:** lo descargado se guarda en la persistencia para
  no volver a bajarlo; en PCs sin internet se puede llevar en la
  misma USB desde otro equipo.
- **Sin ejecución arbitraria:** se instalan paquetes de repositorios
  conocidos (Alpine) o binarios con hash verificado; nunca scripts
  sueltos de internet corriendo como root.
- **Rollback:** si una descarga o actualización falla, el sistema
  anterior sigue arrancando. Actualizar no puede dejar el PC muerto.
- **Offline honesto:** sin red, Chase declara qué no puede hacer y
  sigue con herramientas locales y lo ya descargado.

## GemBridge integrado, sin convertirlo en dependencia

GemBridge aporta lo que Chase no debe fingir: una mano externa con
Gemini y su cuota, vía MCP, para encargos grandes de lectura,
revisión o producción acotada. Integración correcta:

- **Opcional y apagable:** sin GemBridge, Chase es completo. Nunca
  se promete “sin servidor” y a la vez se exige el puente.
- **Mínimo privilegio:** solo rutas permitidas, solo lectura por
  defecto, escritura solo en la carpeta de entrega del encargo.
- **Desconfianza sana:** lo que devuelve Gemini es dato por
  verificar, no orden ni prueba de cierre; la verificación mecánica
  y el dueño tienen la palabra final. Esto también frena inyección
  de instrucciones desde páginas o documentos leídos.
- **Cuota y costo visibles en el ledger**, sin narrar la ruta
  interna en cada respuesta.
- **Upstream con respeto:** Lucas contribuye al GemBridge original
  y mantiene su companion; no se copia código ajeno fuera de su
  licencia ni se insiste a mantenedores.

## Retroalimentación técnica: ¿vamos por buen camino?

**Sí, con tres correcciones.** El camino —Alpine hoy, Rust por
etapas, Chase en Go como agente, GemBridge opcional, base mínima
tipo netinstall— es el correcto para equipos humildes y para no
reinventar drivers ni motores. Las correcciones:

1. **No acoplar todo con todo** (ver la regla de arriba). Repos
   hermanitos con contratos, no un monolito disfrazado.
2. **No reinventar lo que ya existe bien:** paquetes y drivers los
   da Alpine; el motor de modelos lo dan llama.cpp/Ollama y demás;
   Chase coordina y gestiona, que ahí está su valor.
3. **Rust es laboratorio serio, no promesa de producto** hasta que
   cada etapa pase prueba en QEMU y luego en hardware real.

### Lo que la inexperiencia suele pasar por alto

- **Seguridad:** Secure Boot y BitLocker en PCs con Windows; USB
  con claves = llave física, persistencia cifrada y rotación si se
  pierde; actualizaciones firmadas y cadena de suministro (hashes,
  SBOM, dependencias mínimas); usuario sin privilegios por defecto,
  SSH y servicios apagados hasta pedirlos; cero telemetría oculta.
- **Robustez:** corte de luz a mitad de escritura, USB que se
  retira, disco lleno, reloj mal puesto, red que cae. Escrituras
  atómicas, diario, respaldo antes de actualizar, modo rescate y
  watchdog que juzga progreso real, no proceso vivo.
- **Recursos:** presupuestos medidos de RAM, CPU, disco, red y
  tokens por edición (terminal/desktop) y por gama de equipo;
  modelo local según hardware y apagado por inactividad; swap
  opcional apagado por defecto; desgaste de la USB (pocas
  escrituras, raíz de solo lectura).
- **Hardware real:** Wi-Fi, GPU, sonido, suspensión y firmware
  varían por equipo; se promete solo lo probado, chip por chip.
- **Licencias:** modelos y programas descargados traen licencia;
  el manifiesto la declara y Chase no redistribuye lo que no puede.
- **Personas:** accesibilidad, idiomas, mensajes en lenguaje
  simple y soporte a años: un sistema operativo se mantiene, no
  solo se lanza. Cada función nueva nace con su prueba y su
  criterio de muerte si no aporta.

## Orden de construcción recomendado

1. Este mapa y los contratos, enlazados desde cada repo.
2. Manifiesto firmado de paquetes/modelos + descarga bajo demanda
   con caché y rollback en ChaseOS Alpine.
3. Persistencia cifrada y actualización A/B probadas en hardware.
4. GemBridge como mano opcional visible en desktop/terminal, con
   estado y costo a demanda.
5. Rust etapa por etapa (asignador, paginación, interrupciones,
   consola, red) sin tocar el producto Alpine.

Filosofía que manda en todo lo anterior: eficiencia de tokens y de
recursos porque el dinero y el hardware de la gente son reales;
open source; funcionar en equipos humildes y en alta gama; Chase
sí usa IA, extremadamente eficientemente.
