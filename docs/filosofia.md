# Filosofía de Chase y ChaseOS

[Español](filosofia.md) · [English](filosofia.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> Chase nació de una necesidad real: como colombiano y campesino, Lucas
> no tiene mucho dinero para gastar en APIs caras. Por eso Chase usa
> la IA extremadamente eficientemente. No es que no use IA: la usa
> donde aporta, y resuelve lo frecuente con herramientas locales exactas.

## Principios no negociables

1. **Eficiencia de tokens como filosofía de vida y de trabajo.** Cada
   token cuesta dinero real. Lo determinista se resuelve en local, a
   cero tokens; el modelo entra solo para lenguaje y juicio. Presupuesto
   duro, ledger y degradación limpia protegen el bolsillo del usuario.
2. **Open source indispensable.** Lucas aprendió y construyó gracias al
   código abierto, desde una condición de bajos recursos. Chase y
   ChaseOS devuelven eso: núcleo MIT, documentación bilingüe y método
   público para que otros aprendan igual.
3. **Bajos recursos primero, alta gama también.** Todo debe funcionar
   muy bien en equipos humildes —PCs viejos, poca RAM, USB, Termux— y
   escalar en equipos potentes sin cambiar de producto. La prueba de
   fuego es hardware real humilde, medida, no prometida.
4. **Accesible al público general.** Instalación intuitiva, lenguaje
   natural sin comandos que aprender, y elección simple entre modelo
   local según el hardware o API propia si la persona la tiene.
5. **Sin fricción entre capas.** Agente en Go, ChaseOS sobre Alpine hoy
   y ChaseOS nativo en Rust por etapas: cada pieza en su repo hermanito,
   contratos explícitos, ninguna capa parchea a la otra.
6. **Autonomía con frenos.** Chase ejecuta sin confirmaciones repetitivas;
   pagos, publicaciones, eliminaciones y firmas exigen autorización previa.
   Secretos nunca en repos ni en chat.
7. **Honestidad técnica.** Hechos, supuestos y desconocidos separados;
   límites declarados; nada se anuncia como hecho sin prueba verificable.

## GemBridge: a estudiar, sin dependencia

Sería genial integrar GemBridge a todo esto como mano externa opcional.
Hay que estudiar cómo hacerlo bien: contrato, seguridad, emparejamiento y
frontera de datos. Regla firme: **Chase nunca depende de GemBridge** ni de
un servidor; sin GemBridge, Chase sigue completo, local y eficiente.

## Roles

Lucas aporta la visión, el criterio de campo y las ideas; no es
programador ni técnico de sistemas, es ingeniero agrónomo. Muse aporta
la parte técnica: diseño, implementación, pruebas y documentación paso
a paso en GitHub, señalando riesgos con criterio independiente.

## Monetización

Después, con el proyecto sólido y maduro. Primero utilidad probada en
manos reales; el dinero sigue a la utilidad, sin cerrar el núcleo abierto.

## Actualización 2026-12-23: kernel básico, controladores bajo demanda

La filosofía completa registrada por orden de Lucas (kernel solo básico, lo pesado lo hace Chase por API/modelo local, solo WiFi/discos/pantalla/teclado/impresora/audio por defecto, controladores bajo demanda transformados a Go/Rust en el momento, precarga empresarial solo pagada, liviano como ley y no quemar API externa innecesaria) vive en [filosofia-kernel-controladores-2026-12-23.md](filosofia-kernel-controladores-2026-12-23.md) y su fuente canónica es `docs/FILOSOFIA.md` en https://github.com/iglm/chaseos-kernel, con código en `controladores-go/`.
