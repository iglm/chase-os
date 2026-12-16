# Seis estrategias aplicadas — Chase y ChaseOS

[Español](seis-estrategias-aplicadas.md) · [English](six-strategies-applied.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

Unidad de avance desde hoy: **capacidad verificada de principio a fin**,
no cantidad de versiones ni de repositorios. Cada afirmación lleva
etiqueta: `PROBADO_PRODUCCION`, `PROBADO_SIMULACION`, `HIPOTESIS`,
`DECISION_LUCAS` o `REVISION_LEGAL`.

## 1. Presupuesto de fricción humana y de entorno

Además de tokens y RAM, cada flujo clave mide: tiempo hasta el
primer resultado útil, tasa de éxito sin intervención manual y
número de decisiones técnicas pedidas al usuario (meta: cero en la
ruta normal). Flujos medidos: instalación, primer chat, consulta
offline, modelo local, recuperación tras error. Si el modelo local
falla o tarda, degradación limpia a respuesta determinista o
aclaración breve, nunca respuesta confusa larga. Todo error dice en
español simple: qué ocurrió, qué riesgo existe y el único siguiente
paso seguro.

## 2. Anillos de validación, no releases en cadena

Canal experimental interno para compilar/empaquetar rápido; release
estable solo con lista corta de salida: arranque/ejecución limpia,
flujo determinista intacto, SHA-256 y manifiesto verificados,
prueba en entorno real o VM según el caso, notas bilingües e
informe de mejoras. Cambios pequeños se agrupan por objetivo
funcional. La regla de Lucas sigue intacta: todo cambio de Chase
obliga instaladores; el ajuste es menos frentes por release, no
releases sin instaladores.

## 3. Tres carriles con fronteras duras

- **Núcleo Chase (Go):** estabilidad, determinismo a 0 tokens en lo
  frecuente, seguridad, documentación clara. Prioridad máxima.
- **Producto portable (Alpine + USB + modelo local):** arranque
  predecible, persistencia segura, cero fricción en hardware modesto.
- **Laboratorio (kernel Rust, dual-boot real, gestionador avanzado):**
  bloques acotados con criterio de pausa; no bloquea el núcleo ni
  se narra como producto.

Nada depende de todo: contratos versionados y degradación elegante.

## 4. Pruebas de resistencia y fidelidad en español

Corpus pequeño y exigente de casos reales multi-paso en español:
entradas incompletas, datos ambiguos, seguimiento, entradas
engañosas. Por modelo soportado se mide exactitud factual,
adherencia a formato, tasa de invención cuando falta el dato,
latencia sostenida y RAM libre real. Pruebas de regresión separadas
de pruebas de evaluación de modelos, para no ajustar al examen.

## 5. Trazabilidad de artefactos y licencias

Cada artefacto descargable o empaquetado es una entidad con origen
exacto, versión, SHA-256 y licencia verificada del artefacto exacto,
no de la familia. Puerta permanente en
[licencias-monetizacion.md](licencias-monetizacion.md). Antes de
cobrar: qué es abierto MIT, qué exige cumplimiento de terceros
(GPL Alpine, licencias de modelos, términos de APIs) y qué no se
incluye (soporte 24/7, garantías sobre modelos externos).
`REVISION_LEGAL` antes de vender USB, paquetes o servicios.

## 6. Degradación elegante

Escrituras atómicas con respaldo previo en configuración y estado
crítico; corte de luz o USB desconectada no deja archivos a medias.
Cada flujo declara qué requiere red, qué funciona 100 % local y qué
pasa si Hugging Face, OpenRouter o GitHub no responden: mensaje
claro en español, herramientas locales intactas, cero resultados
inventados, cero reintentos ciegos.

## Orden de ejecución

1. Protocolo de pruebas reales USB/modelos en español (estrategias
   1 y 4) y matriz de licencias/distribución (5), en paralelo.
2. Anillos de validación en el proceso de release (2).
3. Escrituras atómicas y declaración red/local por flujo (6).
4. Carriles (3) como regla permanente de foco 30/90 días ya vigente
   en [segunda-opinion-gemini-aplicada.md](segunda-opinion-gemini-aplicada.md).
