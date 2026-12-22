# chaseos-toon

Herramienta propia de ChaseOS para convertir entre JSON y TOON (Token-Oriented
Object Notation), una codificación compacta del modelo JSON pensada para
prompts de modelos de lenguaje. Solo biblioteca estándar de Go; binario
estático `linux/amd64`.

## Uso

```sh
chaseos-toon ejemplo                 # ejemplo de clima/campo: JSON contra TOON
chaseos-toon codificar [archivo.json]   # JSON -> TOON (stdin si no hay archivo)
chaseos-toon decodificar [archivo.toon] # TOON -> JSON
chaseos-toon comparar [archivo.json]    # bytes, tokens estimados y ahorro medido
chaseos-toon ayuda
```

El orden de claves del JSON de entrada se preserva. La estimación de tokens
es caracteres/4 redondeado hacia arriba, declarada como método propio; no es
una cifra de ningún tokenizador concreto.

## Alcance y límites

Subconjunto fiel de la especificación TOON v4.4: forma inline
(`alertas[2]: helada,viento`), tabular (`pronostico[3]{dia,temp{min,max}}:`
con filas CSV indentadas), tabular con clave
(`entornos[2:]{region,replicas}:` con filas `produccion: eu,6`), listas con
`- ` para lo no uniforme, objetos anidados por indentación de 2 espacios y
strings sin comillas salvo que parezcan número/booleano/null o traigan coma,
dos puntos, corchetes, llaves, comillas, saltos o espacios extremos (entonces
comillas con escapes JSON). Delimitador coma únicamente; sin opciones de
delimitador alternativo ni conformidad oficial completa con la spec.

---

# chaseos-toon (English)

ChaseOS's own tool to convert between JSON and TOON (Token-Oriented Object
Notation), a compact encoding of the JSON data model for LLM prompts.
Standard library only; static `linux/amd64` binary.

```sh
chaseos-toon ejemplo                 # weather/field example: JSON vs TOON
chaseos-toon codificar [file.json]   # JSON -> TOON (stdin if no file)
chaseos-toon decodificar [file.toon] # TOON -> JSON
chaseos-toon comparar [file.json]    # bytes, estimated tokens, measured saving
chaseos-toon ayuda                   # help (Spanish CLI)
```

Input key order is preserved. Token estimates are characters/4 rounded up,
declared as our own method, not any specific tokenizer's count. This is a
faithful subset of the TOON v4.4 spec (inline, tabular, keyed-tabular, list
and nested-object forms, comma delimiter only), not full official conformance.
