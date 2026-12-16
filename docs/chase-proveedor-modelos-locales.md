# Chase como proveedor y gestionador de modelos locales

[Español](chase-proveedor-modelos-locales.md) · [English](chase-local-model-provider.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> **La idea de Lucas:** Chase puede convertirse en un nuevo proveedor
> y gestionador de modelos locales. Su aporte de valor no sería otro
> motor más, sino el sistema que prioriza las herramientas locales:
> usando Chase en vez de solo Ollama, una persona tendría un modelo
> local verdadero sin las fricciones de quienes exigen grandes GPU y
> grandes capacidades de RAM y CPU.

## Veredicto: viable, con un matiz que no se negocia

**Sí es viable, y no son divagaciones.** Pero hay que separar dos
capas que se confunden fácil:

1. **El motor de inferencia** es quien corre los pesos del modelo:
   llama.cpp, Ollama, LM Studio, Jan, LocalAI, vLLM. Casi todos se
   apoyan en llama.cpp para GGUF. Escribir un motor nuevo desde cero
   no aporta: sería reinventar años de optimización de CPU/GPU y
   Chase no haría que un modelo de 3B pesara como uno de 0.5B. La
   RAM que pide el modelo la manda el modelo y su cuantización, no
   el gestor.
2. **El proveedor/gestionador** es quien decide qué modelo cabe en
   este equipo, lo descarga de la biblioteca (Hugging Face), lo
   arranca, lo apaga, lo cambia, lo expone a otras aplicaciones y
   —esto es lo de Chase— evita llamarlo cuando una herramienta local
   exacta ya resolvió la tarea. **Esa capa sí es territorio Chase.**

La frase honesta para el público: Chase no hace magia con la RAM del
modelo; hace que un modelo pequeño rinda como si fuera más grande,
porque el trabajo pesado exacto (cálculo, datos, documentos,
memoria, planificación) lo hacen herramientas locales y al modelo
solo le llega el lenguaje, con el contexto ya recortado a las líneas
relevantes. Eso ya está probado en Chase: la batería en español del
2026-12-15 corrió Qwen2.5 0.5B/1.5B/3B sin GPU, y lo frecuente se
resuelve sin modelo.

## Qué aportaría Chase frente a usar solo Ollama

| Fricción de hoy | Respuesta Chase |
|---|---|
| "¿Qué modelo bajo para mi PC viejo?" | Detecta RAM/disco y recomienda solo modelos probados en español para ese hardware (`chase modelo-local`, ya existe) |
| Descargar, configurar puertos y variables | Una pregunta simple: descargar local, pegar API o ahora no; configuración automática |
| El modelo queda residente comiendo RAM | Arranque bajo demanda y apagado por inactividad; un solo modelo residente a la vez |
| Cada app manda contextos enormes al modelo | Herramientas locales primero, extracción de líneas relevantes y presupuesto duro antes de llamar al modelo |
| Sin API no hay IA; con API se gasta | Local primero, API solo como respaldo opcional elegido por la persona |
| Otros programas no pueden usar "mi Chase" | Endpoint local compatible con OpenAI para que otras apps consuman el servicio gestionado |

Ollama (MIT), llama.cpp (MIT), Jan (Apache-2.0), GPT4All (MIT) y
LocalAI (MIT) son motores/servidores abiertos reutilizables según su
licencia; LM Studio es aplicación propietaria. Chase no compite
contra ellos en inferencia: los gestiona, los detecta si ya corren
y, si ninguno corre, descarga el modelo probado de Hugging Face y
usa la ruta más liviana. Hugging Face es la biblioteca, no el motor.

## Diseño propuesto (por etapas, cada una probada)

### Etapa 1 — Gestionador local dentro de Chase (siguiente paso)

- `chase modelos` en lenguaje simple: ver qué modelo hay, cuánto
  pesa, si está corriendo y cuánto RAM usa; bajar, cambiar y borrar
  con confirmación para lo destructivo.
- Ciclo de vida: Chase arranca el motor elegido (llama-server
  incluido en ChaseOS/USB; Ollama/LM Studio/Jan si ya están),
  espera salud, lo apaga por inactividad y libera la RAM.
- Catálogo curado y honesto: solo modelos probados en español por
  tramo de RAM (2/4/8 GB), con licencia, tamaño exacto y descarga
  verificada desde Hugging Face. Nada de catálogo infinito sin probar.
- En ChaseOS: el motor viaja en la imagen USB para que en un PC
  viejo sea conectar, elegir "1" y hablar, sin instalar nada más.

### Etapa 2 — Chase como proveedor para otras aplicaciones

- `chase servir-modelos`: endpoint local `127.0.0.1` compatible con
  OpenAI (`/v1/models`, `/v1/chat/completions`), apagado por
  defecto, nunca expuesto a la red sin decisión expresa y clave.
- Dos modos declarados: **crudo** (pasa al modelo local, compatibilidad
  total) y **Chase** (herramientas locales primero, contexto
  recortado y presupuesto; la respuesta llega resuelta con un modelo
  pequeño). El modo se elige por nombre de modelo, sin sorpresas.
- Ledger local de uso: qué se resolvió sin modelo, qué llamó al
  modelo local y qué, si acaso, salió a una API. Sin narrarlo en
  cada respuesta; visible a demanda.

### Etapa 3 — Solo si hay adopción real

- Catálogo ampliado por idioma/tarea con la misma regla de prueba,
  modelos de embeddings/voz locales gestionados igual, y paquetes
  USB preconfigurados para equipos humildes.

## ¿Repo nuevo o módulo?

**Hoy: módulo dentro de Chase, no repo nuevo.** Razones:

- El valor está en la coordinación con el agente (herramientas,
  memoria, presupuesto, frenos). Separarlo ahora duplicaría
  configuración, instaladores y releases, y crearía fricción entre
  hermanitos, justo lo que Lucas pidió evitar.
- ChaseOS ya es el hermanito de arranque; el gestionador vive en el
  agente (`internal/localmodel`) y ChaseOS solo incluye el motor en
  la imagen y ofrece la elección en el primer arranque.
- Criterio para que nazca repo hermanito (`chase-models` o similar):
  que aplicaciones ajenas consuman el endpoint de forma estable,
  que el catálogo/gestión pida releases con cadencia propia o que
  alguien quiera el gestionador sin el agente. Cuando eso pase, se
  extrae con contrato ya probado, no antes.

## Límites honestos

- Un modelo local pequeño no iguala a uno grande de nube en juicio
  abierto; Chase lo compensa con herramientas exactas, no lo oculta.
- Sin GPU, la velocidad manda el CPU: respuestas cortas y contexto
  pequeño son diseño, no defecto.
- Menos de 2 GB de RAM: ningún modelo local honesto; modo
  determinista o API opcional.
- Servir a terceros por red convierte el PC en servidor: fuera del
  alcance por defecto; local y privado primero.

Chase sí usa IA, extremadamente eficientemente. Como proveedor
local, la promesa es la misma filosofía de Lucas: que una persona
sin dinero para APIs caras y sin GPU grande tenga IA útil en su
propio equipo, en equipos humildes y también en alta gama.
