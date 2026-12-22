// chaseos-toon convierte entre JSON y TOON (Token-Oriented Object Notation),
// un subconjunto fiel de la especificación v4.4: forma inline, tabular,
// tabular con clave, listas con "- " y objetos anidados por indentación de
// 2 espacios, con delimitador coma. Solo biblioteca estándar.
package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"math"
	"os"
	"regexp"
	"strconv"
	"strings"
	"unicode"
	"unicode/utf8"
)

// ---------- Modelo de datos con orden de claves preservado ----------

type Kind int

const (
	KindNull Kind = iota
	KindBool
	KindNumber
	KindString
	KindArray
	KindObject
)

type Pair struct {
	Key string
	Val *Value
}

type Value struct {
	Kind Kind
	Bool bool
	Num  string // lexema original del número, sin reinterpretar
	Str  string
	Arr  []*Value
	Obj  []Pair
}

func (v *Value) isPrimitive() bool { return v.Kind != KindArray && v.Kind != KindObject }

// ---------- JSON: lectura con orden y UseNumber ----------

func parseJSON(data []byte) (*Value, error) {
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.UseNumber()
	v, err := parseJSONValue(dec)
	if err != nil {
		return nil, err
	}
	if _, err := dec.Token(); err != io.EOF {
		return nil, fmt.Errorf("sobra contenido después del valor JSON principal")
	}
	return v, nil
}

func parseJSONValue(dec *json.Decoder) (*Value, error) {
	tok, err := dec.Token()
	if err != nil {
		return nil, fmt.Errorf("JSON no válido o incompleto")
	}
	switch t := tok.(type) {
	case json.Delim:
		switch t {
		case '{':
			v := &Value{Kind: KindObject}
			for dec.More() {
				kt, err := dec.Token()
				if err != nil {
					return nil, fmt.Errorf("JSON no válido dentro de un objeto")
				}
				key, ok := kt.(string)
				if !ok {
					return nil, fmt.Errorf("clave de objeto no válida en el JSON")
				}
				val, err := parseJSONValue(dec)
				if err != nil {
					return nil, err
				}
				v.Obj = append(v.Obj, Pair{Key: key, Val: val})
			}
			if _, err := dec.Token(); err != nil {
				return nil, fmt.Errorf("objeto JSON sin cerrar")
			}
			return v, nil
		case '[':
			v := &Value{Kind: KindArray}
			for dec.More() {
				val, err := parseJSONValue(dec)
				if err != nil {
					return nil, err
				}
				v.Arr = append(v.Arr, val)
			}
			if _, err := dec.Token(); err != nil {
				return nil, fmt.Errorf("array JSON sin cerrar")
			}
			return v, nil
		}
		return nil, fmt.Errorf("delimitador JSON inesperado")
	case bool:
		return &Value{Kind: KindBool, Bool: t}, nil
	case json.Number:
		return &Value{Kind: KindNumber, Num: t.String()}, nil
	case string:
		return &Value{Kind: KindString, Str: t}, nil
	case nil:
		return &Value{Kind: KindNull}, nil
	}
	return nil, fmt.Errorf("valor JSON no reconocido")
}

// ---------- JSON: escritura ----------

func marshalJSONString(s string) string {
	var buf bytes.Buffer
	enc := json.NewEncoder(&buf)
	enc.SetEscapeHTML(false)
	_ = enc.Encode(s)
	return strings.TrimRight(buf.String(), "\n")
}

func encodeJSON(v *Value, pretty bool) string {
	var sb strings.Builder
	writeJSON(&sb, v, pretty, 0)
	return sb.String()
}

func writeJSON(sb *strings.Builder, v *Value, pretty bool, indent int) {
	switch v.Kind {
	case KindNull:
		sb.WriteString("null")
	case KindBool:
		if v.Bool {
			sb.WriteString("true")
		} else {
			sb.WriteString("false")
		}
	case KindNumber:
		sb.WriteString(v.Num)
	case KindString:
		sb.WriteString(marshalJSONString(v.Str))
	case KindArray:
		if len(v.Arr) == 0 {
			sb.WriteString("[]")
			return
		}
		sb.WriteString("[")
		for i, e := range v.Arr {
			if i > 0 {
				sb.WriteString(",")
			}
			if pretty {
				sb.WriteString("\n" + strings.Repeat(" ", indent+2))
			}
			writeJSON(sb, e, pretty, indent+2)
		}
		if pretty {
			sb.WriteString("\n" + strings.Repeat(" ", indent))
		}
		sb.WriteString("]")
	case KindObject:
		if len(v.Obj) == 0 {
			sb.WriteString("{}")
			return
		}
		sb.WriteString("{")
		for i, p := range v.Obj {
			if i > 0 {
				sb.WriteString(",")
			}
			if pretty {
				sb.WriteString("\n" + strings.Repeat(" ", indent+2))
			}
			sb.WriteString(marshalJSONString(p.Key))
			sb.WriteString(":")
			if pretty {
				sb.WriteString(" ")
			}
			writeJSON(sb, p.Val, pretty, indent+2)
		}
		if pretty {
			sb.WriteString("\n" + strings.Repeat(" ", indent))
		}
		sb.WriteString("}")
	}
}

// ---------- TOON: tokens primitivos y claves ----------

var (
	numberRe     = regexp.MustCompile(`^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?$`)
	numberLikeRe = regexp.MustCompile(`^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$`)
)

func needsQuotes(s string) bool {
	if s == "" {
		return true
	}
	if s == "true" || s == "false" || s == "null" {
		return true
	}
	if numberLikeRe.MatchString(s) {
		return true
	}
	if strings.HasPrefix(s, "-") {
		return true // no confundir con un ítem de lista
	}
	for _, r := range s {
		if unicode.IsSpace(r) && r != ' ' {
			return true // saltos, tabuladores y demás espacios de control
		}
		if unicode.IsControl(r) {
			return true
		}
		switch r {
		case ',', ':', '[', ']', '{', '}', '"', '\\':
			return true
		}
	}
	if strings.TrimSpace(s) != s {
		return true // espacios extremos
	}
	return false
}

func formatToken(v *Value) string {
	switch v.Kind {
	case KindNull:
		return "null"
	case KindBool:
		if v.Bool {
			return "true"
		}
		return "false"
	case KindNumber:
		return v.Num
	case KindString:
		if needsQuotes(v.Str) {
			return marshalJSONString(v.Str)
		}
		return v.Str
	}
	return ""
}

func validKey(s string) bool {
	if s == "" {
		return false
	}
	for i, r := range s {
		if i == 0 {
			if !unicode.IsLetter(r) && r != '_' {
				return false
			}
			continue
		}
		if !unicode.IsLetter(r) && !unicode.IsDigit(r) && r != '_' && r != '.' && r != '-' {
			return false
		}
	}
	return true
}

func formatKey(s string) string {
	if validKey(s) {
		return s
	}
	return marshalJSONString(s)
}

func parseToken(tok string) (*Value, error) {
	tok = strings.TrimSpace(tok)
	if tok == "" {
		return nil, fmt.Errorf("valor vacío donde se esperaba un dato")
	}
	if strings.HasPrefix(tok, "\"") {
		var s string
		if err := json.Unmarshal([]byte(tok), &s); err != nil {
			return nil, fmt.Errorf("string entre comillas no válido: %s", tok)
		}
		return &Value{Kind: KindString, Str: s}, nil
	}
	switch tok {
	case "null":
		return &Value{Kind: KindNull}, nil
	case "true":
		return &Value{Kind: KindBool, Bool: true}, nil
	case "false":
		return &Value{Kind: KindBool, Bool: false}, nil
	}
	if numberRe.MatchString(tok) {
		return &Value{Kind: KindNumber, Num: tok}, nil
	}
	return &Value{Kind: KindString, Str: tok}, nil
}

// splitCSV divide por comas que no estén dentro de comillas.
func splitCSV(s string) []string {
	var parts []string
	var cur strings.Builder
	inQuote := false
	for i := 0; i < len(s); i++ {
		c := s[i]
		if inQuote {
			cur.WriteByte(c)
			if c == '\\' && i+1 < len(s) {
				i++
				cur.WriteByte(s[i])
			} else if c == '"' {
				inQuote = false
			}
			continue
		}
		switch c {
		case '"':
			inQuote = true
			cur.WriteByte(c)
		case ',':
			parts = append(parts, strings.TrimSpace(cur.String()))
			cur.Reset()
		default:
			cur.WriteByte(c)
		}
	}
	parts = append(parts, strings.TrimSpace(cur.String()))
	return parts
}

// ---------- TOON: campos tabulares ----------

type Field struct {
	Name string
	Sub  []Field // grupo anidado, p. ej. temp{min,max}
}

func formatFields(fields []Field) string {
	parts := make([]string, len(fields))
	for i, f := range fields {
		if len(f.Sub) > 0 {
			parts[i] = formatKey(f.Name) + "{" + formatFields(f.Sub) + "}"
		} else {
			parts[i] = formatKey(f.Name)
		}
	}
	return strings.Join(parts, ",")
}

func leafCount(fields []Field) int {
	n := 0
	for _, f := range fields {
		if len(f.Sub) > 0 {
			n += leafCount(f.Sub)
		} else {
			n++
		}
	}
	return n
}

// shapeFields devuelve los campos si el objeto es tabularizable: no vacío,
// hojas primitivas y objetos anidados también tabularizables. Sin arrays.
func shapeFields(v *Value) ([]Field, bool) {
	if v.Kind != KindObject || len(v.Obj) == 0 {
		return nil, false
	}
	fields := make([]Field, 0, len(v.Obj))
	for _, p := range v.Obj {
		if p.Val.isPrimitive() {
			fields = append(fields, Field{Name: p.Key})
			continue
		}
		if p.Val.Kind == KindObject {
			sub, ok := shapeFields(p.Val)
			if !ok {
				return nil, false
			}
			fields = append(fields, Field{Name: p.Key, Sub: sub})
			continue
		}
		return nil, false // array dentro: no tabular
	}
	return fields, true
}

func sameShape(a, b *Value) bool {
	if a.Kind != KindObject || b.Kind != KindObject || len(a.Obj) != len(b.Obj) {
		return false
	}
	for i := range a.Obj {
		if a.Obj[i].Key != b.Obj[i].Key {
			return false
		}
		av, bv := a.Obj[i].Val, b.Obj[i].Val
		if av.isPrimitive() && bv.isPrimitive() {
			continue
		}
		if av.Kind == KindObject && bv.Kind == KindObject && sameShape(av, bv) {
			continue
		}
		return false
	}
	return true
}

// uniformFields: campos si todos los objetos comparten forma tabularizable.
func uniformFields(objs []*Value) ([]Field, bool) {
	if len(objs) == 0 {
		return nil, false
	}
	fields, ok := shapeFields(objs[0])
	if !ok {
		return nil, false
	}
	for _, o := range objs[1:] {
		if !sameShape(objs[0], o) {
			return nil, false
		}
	}
	return fields, true
}

func flattenTokens(v *Value, fields []Field) []string {
	var out []string
	for i, f := range fields {
		child := v.Obj[i].Val
		if len(f.Sub) > 0 {
			out = append(out, flattenTokens(child, f.Sub)...)
		} else {
			out = append(out, formatToken(child))
		}
	}
	return out
}

func unflatten(tokens []string, fields []Field, pos *int) (*Value, error) {
	v := &Value{Kind: KindObject}
	for _, f := range fields {
		if len(f.Sub) > 0 {
			child, err := unflatten(tokens, f.Sub, pos)
			if err != nil {
				return nil, err
			}
			v.Obj = append(v.Obj, Pair{Key: f.Name, Val: child})
			continue
		}
		if *pos >= len(tokens) {
			return nil, fmt.Errorf("faltan valores en la fila tabular")
		}
		tok, err := parseToken(tokens[*pos])
		*pos++
		if err != nil {
			return nil, err
		}
		v.Obj = append(v.Obj, Pair{Key: f.Name, Val: tok})
	}
	return v, nil
}

// ---------- TOON: codificación ----------

func encodeTOON(v *Value) string {
	var sb strings.Builder
	switch v.Kind {
	case KindObject:
		if len(v.Obj) == 0 {
			sb.WriteString("{}\n")
		} else if fields, ok := keyedFields(v); ok {
			writeKeyedRows(&sb, v, fields, 0, "")
		} else {
			writeObject(&sb, v, 0)
		}
	case KindArray:
		writeArray(&sb, v, 0, "")
	default:
		sb.WriteString(formatToken(v) + "\n")
	}
	return strings.TrimRight(sb.String(), "\n")
}

// keyedFields: objeto de >=2 entradas cuyos valores son objetos uniformes.
func keyedFields(v *Value) ([]Field, bool) {
	if v.Kind != KindObject || len(v.Obj) < 2 {
		return nil, false
	}
	objs := make([]*Value, len(v.Obj))
	for i, p := range v.Obj {
		if p.Val.Kind != KindObject {
			return nil, false
		}
		objs[i] = p.Val
	}
	return uniformFields(objs)
}

func spaces(n int) string { return strings.Repeat(" ", n) }

func writeObject(sb *strings.Builder, v *Value, indent int) {
	for _, p := range v.Obj {
		writeEntry(sb, p, indent, spaces(indent))
	}
}

// writeEntry escribe una pareja; prefix ocupa el lugar de la indentación en
// la primera línea (p. ej. "  - " en un ítem de lista) e indent es la
// indentación lógica de la clave.
func writeEntry(sb *strings.Builder, p Pair, indent int, prefix string) {
	key := formatKey(p.Key)
	switch {
	case p.Val.isPrimitive():
		sb.WriteString(prefix + key + ": " + formatToken(p.Val) + "\n")
	case p.Val.Kind == KindObject && len(p.Val.Obj) == 0:
		sb.WriteString(prefix + key + ":\n")
	case p.Val.Kind == KindObject:
		if fields, ok := keyedFields(p.Val); ok {
			writeKeyedRows(sb, p.Val, fields, indent, prefix+key)
		} else {
			sb.WriteString(prefix + key + ":\n")
			writeObject(sb, p.Val, indent+2)
		}
	case p.Val.Kind == KindArray:
		writeArray(sb, p.Val, indent, prefix+key)
	}
}

// writeKeyedRows: headerPrefix ya trae indentación y clave (o vacío en raíz).
func writeKeyedRows(sb *strings.Builder, v *Value, fields []Field, indent int, headerPrefix string) {
	fmt.Fprintf(sb, "%s[%d:]{%s}:\n", headerPrefix, len(v.Obj), formatFields(fields))
	for _, p := range v.Obj {
		sb.WriteString(spaces(indent+2) + formatKey(p.Key) + ": " +
			strings.Join(flattenTokens(p.Val, fields), ",") + "\n")
	}
}

// writeArray: headerPrefix ya trae indentación y clave/dash (o vacío en raíz).
func writeArray(sb *strings.Builder, v *Value, indent int, headerPrefix string) {
	n := len(v.Arr)
	if n == 0 {
		fmt.Fprintf(sb, "%s[0]:\n", headerPrefix)
		return
	}
	allPrim := true
	for _, e := range v.Arr {
		if !e.isPrimitive() {
			allPrim = false
			break
		}
	}
	if allPrim {
		toks := make([]string, n)
		for i, e := range v.Arr {
			toks[i] = formatToken(e)
		}
		fmt.Fprintf(sb, "%s[%d]: %s\n", headerPrefix, n, strings.Join(toks, ","))
		return
	}
	if fields, ok := uniformFields(v.Arr); ok {
		fmt.Fprintf(sb, "%s[%d]{%s}:\n", headerPrefix, n, formatFields(fields))
		for _, e := range v.Arr {
			sb.WriteString(spaces(indent+2) + strings.Join(flattenTokens(e, fields), ",") + "\n")
		}
		return
	}
	fmt.Fprintf(sb, "%s[%d]:\n", headerPrefix, n)
	for _, e := range v.Arr {
		writeListItem(sb, e, indent+2)
	}
}

func writeListItem(sb *strings.Builder, v *Value, listIndent int) {
	prefix := spaces(listIndent) + "- "
	switch {
	case v.isPrimitive():
		sb.WriteString(prefix + formatToken(v) + "\n")
	case v.Kind == KindObject && len(v.Obj) == 0:
		sb.WriteString(prefix + "{}\n")
	case v.Kind == KindObject:
		for i, p := range v.Obj {
			if i == 0 {
				writeEntry(sb, p, listIndent+2, prefix)
			} else {
				writeEntry(sb, p, listIndent+2, spaces(listIndent+2))
			}
		}
	case v.Kind == KindArray:
		writeArray(sb, v, listIndent+2, prefix)
	}
}

// ---------- TOON: decodificación ----------

type toonLine struct {
	indent int
	text   string
	num    int
}

type toonParser struct {
	lines []toonLine
	pos   int
}

func decodeTOON(data []byte) (*Value, error) {
	raw := strings.ReplaceAll(string(data), "\r\n", "\n")
	var lines []toonLine
	for i, l := range strings.Split(raw, "\n") {
		if strings.TrimSpace(l) == "" {
			continue
		}
		indent := 0
		for indent < len(l) && l[indent] == ' ' {
			indent++
		}
		if indent < len(l) && l[indent] == '\t' {
			return nil, fmt.Errorf("línea %d: indentación con tabulador; TOON usa 2 espacios por nivel", i+1)
		}
		if indent%2 != 0 {
			return nil, fmt.Errorf("línea %d: indentación de %d espacios; debe ser múltiplo de 2", i+1, indent)
		}
		lines = append(lines, toonLine{indent: indent, text: strings.TrimRight(l[indent:], " \t"), num: i + 1})
	}
	if len(lines) == 0 {
		return nil, fmt.Errorf("entrada TOON vacía")
	}
	p := &toonParser{lines: lines}
	v, err := p.parseRoot()
	if err != nil {
		return nil, err
	}
	if p.pos < len(p.lines) {
		return nil, fmt.Errorf("línea %d: contenido inesperado tras el valor principal", p.lines[p.pos].num)
	}
	return v, nil
}

func (p *toonParser) parseRoot() (*Value, error) {
	first := p.lines[0]
	if first.indent != 0 {
		return nil, fmt.Errorf("línea %d: el valor principal no debe llevar indentación", first.num)
	}
	switch {
	case first.text == "{}":
		p.pos++
		return &Value{Kind: KindObject}, nil
	case strings.HasPrefix(first.text, "["):
		p.pos++
		return p.parseBracketHeader(first.text, 0, first.num)
	case isListItem(first.text):
		return p.parseList(0, -1)
	case isEntryLike(first.text):
		return p.parseObject(0)
	default:
		if len(p.lines) > 1 {
			return nil, fmt.Errorf("línea %d: no se reconoce la forma TOON", p.lines[1].num)
		}
		p.pos++
		return parseToken(first.text)
	}
}

func isListItem(text string) bool { return text == "-" || strings.HasPrefix(text, "- ") }

// isEntryLike: clave (simple o entre comillas) seguida de ':' o '['.
func isEntryLike(text string) bool {
	if strings.HasPrefix(text, "\"") {
		end, err := scanQuoted(text)
		if err != nil {
			return false
		}
		rest := text[end:]
		return strings.HasPrefix(rest, ":") || strings.HasPrefix(rest, "[")
	}
	i := 0
	for i < len(text) {
		r, size := utf8.DecodeRuneInString(text[i:])
		if unicode.IsLetter(r) || unicode.IsDigit(r) || r == '_' || r == '.' || r == '-' {
			i += size
			continue
		}
		break
	}
	if i == 0 || i >= len(text) {
		return false
	}
	return (text[i] == ':' || text[i] == '[') && validKey(text[:i])
}

// scanQuoted devuelve el índice justo después de la comilla de cierre.
func scanQuoted(s string) (int, error) {
	for i := 1; i < len(s); i++ {
		if s[i] == '\\' {
			i++
			continue
		}
		if s[i] == '"' {
			return i + 1, nil
		}
	}
	return 0, fmt.Errorf("string entre comillas sin cerrar")
}

// splitKey separa la clave del resto (que empieza por ':' o '[').
func splitKey(text string, lineNum int) (key, rest string, err error) {
	if strings.HasPrefix(text, "\"") {
		end, e := scanQuoted(text)
		if e != nil {
			return "", "", fmt.Errorf("línea %d: %v", lineNum, e)
		}
		if e := json.Unmarshal([]byte(text[:end]), &key); e != nil {
			return "", "", fmt.Errorf("línea %d: clave entre comillas no válida", lineNum)
		}
		return key, text[end:], nil
	}
	idx := strings.IndexAny(text, ":[")
	if idx < 0 {
		return "", "", fmt.Errorf("línea %d: se esperaba «clave: valor» o «clave[N]: …»", lineNum)
	}
	key = strings.TrimSpace(text[:idx])
	if !validKey(key) {
		return "", "", fmt.Errorf("línea %d: clave no válida «%s»", lineNum, key)
	}
	return key, text[idx:], nil
}

func (p *toonParser) parseObject(indent int) (*Value, error) {
	v := &Value{Kind: KindObject}
	for p.pos < len(p.lines) {
		l := p.lines[p.pos]
		if l.indent < indent {
			break
		}
		if l.indent > indent {
			return nil, fmt.Errorf("línea %d: indentación inesperada", l.num)
		}
		if isListItem(l.text) {
			break
		}
		p.pos++
		pair, err := p.parseEntry(l.text, indent, l.num)
		if err != nil {
			return nil, err
		}
		v.Obj = append(v.Obj, pair)
	}
	if len(v.Obj) == 0 {
		return nil, fmt.Errorf("se esperaba un objeto TOON")
	}
	return v, nil
}

// parseEntry consume las líneas siguientes según la indentación lógica.
func (p *toonParser) parseEntry(text string, indent, lineNum int) (Pair, error) {
	key, rest, err := splitKey(text, lineNum)
	if err != nil {
		return Pair{}, err
	}
	switch {
	case strings.HasPrefix(rest, "["):
		val, err := p.parseBracketHeader(rest, indent, lineNum)
		if err != nil {
			return Pair{}, err
		}
		return Pair{Key: key, Val: val}, nil
	case strings.HasPrefix(rest, ":"):
		after := strings.TrimSpace(rest[1:])
		if after != "" {
			val, err := parseToken(after)
			if err != nil {
				return Pair{}, fmt.Errorf("línea %d: %v", lineNum, err)
			}
			return Pair{Key: key, Val: val}, nil
		}
		// Sin valor en la línea: objeto anidado o objeto vacío.
		if p.pos < len(p.lines) && p.lines[p.pos].indent > indent {
			next := p.lines[p.pos]
			if next.indent != indent+2 {
				return Pair{}, fmt.Errorf("línea %d: el objeto anidado debe indentarse 2 espacios más que su clave", next.num)
			}
			if isListItem(next.text) {
				return Pair{}, fmt.Errorf("línea %d: una lista debe llevar su conteo, p. ej. «clave[2]:»", next.num)
			}
			val, err := p.parseObject(indent + 2)
			if err != nil {
				return Pair{}, err
			}
			return Pair{Key: key, Val: val}, nil
		}
		return Pair{Key: key, Val: &Value{Kind: KindObject}}, nil
	}
	return Pair{}, fmt.Errorf("línea %d: forma no reconocida tras la clave «%s»", lineNum, key)
}

// parseBracketHeader maneja [N]: inline/lista, [N]{campos}: tabular y
// [N:]{campos}: tabular con clave. rest empieza por '['.
func (p *toonParser) parseBracketHeader(rest string, indent, lineNum int) (*Value, error) {
	closeIdx := strings.Index(rest, "]")
	if closeIdx < 0 {
		return nil, fmt.Errorf("línea %d: falta «]» en el encabezado", lineNum)
	}
	inside := strings.TrimSpace(rest[1:closeIdx])
	keyed := strings.HasSuffix(inside, ":")
	numStr := strings.TrimSpace(strings.TrimSuffix(inside, ":"))
	n, err := strconv.Atoi(numStr)
	if err != nil || n < 0 {
		return nil, fmt.Errorf("línea %d: conteo no válido «%s» en el encabezado", lineNum, inside)
	}
	after := rest[closeIdx+1:]

	if strings.HasPrefix(after, "{") {
		end, err := scanBraces(after)
		if err != nil {
			return nil, fmt.Errorf("línea %d: %v", lineNum, err)
		}
		if strings.TrimSpace(after[end:]) != ":" {
			return nil, fmt.Errorf("línea %d: tras los campos debe ir «:»", lineNum)
		}
		fields, err := parseFields(after[1 : end-1])
		if err != nil {
			return nil, fmt.Errorf("línea %d: %v", lineNum, err)
		}
		return p.parseTabularRows(fields, n, keyed, indent, lineNum)
	}

	if keyed {
		return nil, fmt.Errorf("línea %d: la forma con clave [N:] necesita campos {…}", lineNum)
	}
	if !strings.HasPrefix(after, ":") {
		return nil, fmt.Errorf("línea %d: tras «]» debe ir «:» o «{campos}:»", lineNum)
	}
	afterColon := strings.TrimSpace(after[1:])
	if afterColon != "" {
		parts := splitCSV(afterColon)
		if len(parts) != n {
			return nil, fmt.Errorf("línea %d: el encabezado anuncia %d valores pero hay %d", lineNum, n, len(parts))
		}
		v := &Value{Kind: KindArray}
		for _, part := range parts {
			tok, err := parseToken(part)
			if err != nil {
				return nil, fmt.Errorf("línea %d: %v", lineNum, err)
			}
			v.Arr = append(v.Arr, tok)
		}
		return v, nil
	}
	if n == 0 {
		return &Value{Kind: KindArray}, nil
	}
	return p.parseList(indent+2, n)
}

// scanBraces devuelve el índice justo después de la llave de cierre que
// equilibra la de apertura en s[0], respetando comillas.
func scanBraces(s string) (int, error) {
	depth := 0
	inQuote := false
	for i := 0; i < len(s); i++ {
		c := s[i]
		if inQuote {
			if c == '\\' {
				i++
			} else if c == '"' {
				inQuote = false
			}
			continue
		}
		switch c {
		case '"':
			inQuote = true
		case '{':
			depth++
		case '}':
			depth--
			if depth == 0 {
				return i + 1, nil
			}
		}
	}
	return 0, fmt.Errorf("llaves de campos sin cerrar")
}

func (p *toonParser) parseTabularRows(fields []Field, n int, keyed bool, indent, lineNum int) (*Value, error) {
	want := leafCount(fields)
	if keyed {
		v := &Value{Kind: KindObject}
		for i := 0; i < n; i++ {
			l, err := p.nextRow(indent, lineNum, n)
			if err != nil {
				return nil, err
			}
			rowKey, rest, err := splitKey(l.text, l.num)
			if err != nil {
				return nil, err
			}
			if !strings.HasPrefix(rest, ":") {
				return nil, fmt.Errorf("línea %d: cada fila con clave es «nombre: valores»", l.num)
			}
			obj, err := rowObject(strings.TrimSpace(rest[1:]), fields, want, l.num)
			if err != nil {
				return nil, err
			}
			v.Obj = append(v.Obj, Pair{Key: rowKey, Val: obj})
		}
		return v, nil
	}
	v := &Value{Kind: KindArray}
	for i := 0; i < n; i++ {
		l, err := p.nextRow(indent, lineNum, n)
		if err != nil {
			return nil, err
		}
		obj, err := rowObject(l.text, fields, want, l.num)
		if err != nil {
			return nil, err
		}
		v.Arr = append(v.Arr, obj)
	}
	return v, nil
}

func (p *toonParser) nextRow(indent, headerLine, n int) (toonLine, error) {
	if p.pos >= len(p.lines) || p.lines[p.pos].indent != indent+2 {
		return toonLine{}, fmt.Errorf("línea %d: el encabezado anuncia %d filas indentadas y no están todas", headerLine, n)
	}
	l := p.lines[p.pos]
	p.pos++
	return l, nil
}

func rowObject(csv string, fields []Field, want, lineNum int) (*Value, error) {
	parts := splitCSV(csv)
	if len(parts) != want {
		return nil, fmt.Errorf("línea %d: la fila trae %d valores y los campos piden %d", lineNum, len(parts), want)
	}
	pos := 0
	obj, err := unflatten(parts, fields, &pos)
	if err != nil {
		return nil, fmt.Errorf("línea %d: %v", lineNum, err)
	}
	return obj, nil
}

// parseList: expected < 0 significa conteo libre (raíz sin encabezado).
func (p *toonParser) parseList(indent, expected int) (*Value, error) {
	v := &Value{Kind: KindArray}
	for p.pos < len(p.lines) {
		l := p.lines[p.pos]
		if l.indent != indent || !isListItem(l.text) {
			break
		}
		p.pos++
		item, err := p.parseListItem(l, indent)
		if err != nil {
			return nil, err
		}
		v.Arr = append(v.Arr, item)
		if expected >= 0 && len(v.Arr) == expected {
			break
		}
	}
	if expected >= 0 && len(v.Arr) != expected {
		return nil, fmt.Errorf("la lista anuncia %d ítems pero solo hay %d", expected, len(v.Arr))
	}
	return v, nil
}

func (p *toonParser) parseListItem(l toonLine, listIndent int) (*Value, error) {
	content := strings.TrimSpace(strings.TrimPrefix(l.text, "-"))
	switch {
	case content == "" || content == "{}":
		return &Value{Kind: KindObject}, nil
	case strings.HasPrefix(content, "["):
		return p.parseBracketHeader(content, listIndent+2, l.num)
	case isEntryLike(content):
		// Objeto: primera pareja en la línea del dash, resto alineado a +2.
		obj := &Value{Kind: KindObject}
		pair, err := p.parseEntry(content, listIndent+2, l.num)
		if err != nil {
			return nil, err
		}
		obj.Obj = append(obj.Obj, pair)
		for p.pos < len(p.lines) {
			next := p.lines[p.pos]
			if next.indent != listIndent+2 || isListItem(next.text) {
				break
			}
			p.pos++
			pair, err := p.parseEntry(next.text, listIndent+2, next.num)
			if err != nil {
				return nil, err
			}
			obj.Obj = append(obj.Obj, pair)
		}
		return obj, nil
	default:
		val, err := parseToken(content)
		if err != nil {
			return nil, fmt.Errorf("línea %d: %v", l.num, err)
		}
		return val, nil
	}
}

// ---------- Campos: análisis de {a,b{c,d}} ----------

type fieldParser struct {
	s string
	i int
}

func parseFields(s string) ([]Field, error) {
	fp := &fieldParser{s: s}
	fields, err := fp.parseList()
	if err != nil {
		return nil, err
	}
	fp.skipSpaces()
	if fp.i != len(fp.s) {
		return nil, fmt.Errorf("campos tabulares no válidos cerca de «%s»", fp.s[fp.i:])
	}
	if len(fields) == 0 {
		return nil, fmt.Errorf("la forma tabular necesita al menos un campo")
	}
	return fields, nil
}

func (fp *fieldParser) skipSpaces() {
	for fp.i < len(fp.s) && fp.s[fp.i] == ' ' {
		fp.i++
	}
}

func (fp *fieldParser) parseList() ([]Field, error) {
	var fields []Field
	for {
		f, err := fp.parseField()
		if err != nil {
			return nil, err
		}
		fields = append(fields, f)
		fp.skipSpaces()
		if fp.i < len(fp.s) && fp.s[fp.i] == ',' {
			fp.i++
			continue
		}
		return fields, nil
	}
}

func (fp *fieldParser) parseField() (Field, error) {
	fp.skipSpaces()
	var name string
	if fp.i < len(fp.s) && fp.s[fp.i] == '"' {
		end, err := scanQuoted(fp.s[fp.i:])
		if err != nil {
			return Field{}, err
		}
		if err := json.Unmarshal([]byte(fp.s[fp.i:fp.i+end]), &name); err != nil {
			return Field{}, fmt.Errorf("nombre de campo entre comillas no válido")
		}
		fp.i += end
	} else {
		start := fp.i
		for fp.i < len(fp.s) {
			r, size := utf8.DecodeRuneInString(fp.s[fp.i:])
			if unicode.IsLetter(r) || unicode.IsDigit(r) || r == '_' || r == '.' || r == '-' {
				fp.i += size
				continue
			}
			break
		}
		name = fp.s[start:fp.i]
		if !validKey(name) {
			return Field{}, fmt.Errorf("nombre de campo no válido cerca de «%s»", fp.s[start:])
		}
	}
	fp.skipSpaces()
	if fp.i < len(fp.s) && fp.s[fp.i] == '{' {
		fp.i++
		sub, err := fp.parseList()
		if err != nil {
			return Field{}, err
		}
		fp.skipSpaces()
		if fp.i >= len(fp.s) || fp.s[fp.i] != '}' {
			return Field{}, fmt.Errorf("falta «}» tras los subcampos de «%s»", name)
		}
		fp.i++
		return Field{Name: name, Sub: sub}, nil
	}
	return Field{Name: name}, nil
}

// ---------- Comparación y estimación de tokens ----------

// estimateTokens: método propio declarado, caracteres/4 redondeado hacia
// arriba. No pretende ser la cifra de ningún tokenizador concreto.
func estimateTokens(s string) int {
	n := utf8.RuneCountInString(s)
	if n == 0 {
		return 0
	}
	return int(math.Ceil(float64(n) / 4))
}

type comparison struct {
	JSONBytes, TOONBytes   int
	JSONTokens, TOONTokens int
	SavingPct              float64 // sobre bytes; negativo si TOON pesa más
	Saves                  bool
}

func compareValue(v *Value) comparison {
	jsonCompact := encodeJSON(v, false)
	toon := encodeTOON(v)
	c := comparison{
		JSONBytes:  len(jsonCompact),
		TOONBytes:  len(toon),
		JSONTokens: estimateTokens(jsonCompact),
		TOONTokens: estimateTokens(toon),
	}
	if c.JSONBytes > 0 {
		c.SavingPct = float64(c.JSONBytes-c.TOONBytes) / float64(c.JSONBytes) * 100
	}
	c.Saves = c.TOONBytes < c.JSONBytes
	return c
}

// ---------- CLI en español ----------

const ejemploJSON = `{
  "ubicacion": "Sevilla, Valle del Cauca",
  "cultivo": "café",
  "alertas": ["helada", "viento"],
  "pronostico": [
    {"dia": "lunes", "temp": {"min": 17, "max": 28}, "condicion": "soleado"},
    {"dia": "martes", "temp": {"min": 16, "max": 27}, "condicion": "nublado"},
    {"dia": "miércoles", "temp": {"min": 15, "max": 25}, "condicion": "lluvia"}
  ],
  "entornos": {
    "produccion": {"region": "eu", "replicas": 6},
    "pruebas": {"region": "us", "replicas": 2}
  }
}`

const ayudaTexto = `chaseos-toon — convierte entre JSON y TOON (Token-Oriented Object Notation)

Uso:
  chaseos-toon ejemplo                  ejemplo de clima/campo: JSON contra TOON
  chaseos-toon codificar [archivo.json] JSON -> TOON (sin archivo lee de stdin)
  chaseos-toon decodificar [archivo.toon] TOON -> JSON (sin archivo lee de stdin)
  chaseos-toon comparar [archivo.json]  JSON compacto contra TOON: bytes,
                                        tokens estimados y ahorro medido
  chaseos-toon ayuda                    esta ayuda

El orden de claves del JSON se preserva. La estimación de tokens es
caracteres/4 redondeado hacia arriba, método propio declarado.
Alcance: subconjunto fiel de la spec TOON v4.4 (inline, tabular, tabular
con clave, listas y objetos anidados; delimitador coma), sin conformidad
oficial completa.
`

func main() {
	os.Exit(run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr))
}

func run(args []string, stdin io.Reader, stdout, stderr io.Writer) int {
	if len(args) == 0 {
		fmt.Fprint(stdout, ayudaTexto)
		return 0
	}
	switch args[0] {
	case "ayuda", "-h", "--help", "help":
		fmt.Fprint(stdout, ayudaTexto)
		return 0
	case "ejemplo":
		if len(args) > 1 {
			return fail(stderr, "«ejemplo» no lleva argumentos", "ejecuta solo: chaseos-toon ejemplo")
		}
		return cmdEjemplo(stdout, stderr)
	case "codificar", "decodificar", "comparar":
		data, code := readInput(args[1:], stdin, stderr, args[0])
		if code >= 0 {
			return code
		}
		switch args[0] {
		case "codificar":
			return cmdCodificar(data, stdout, stderr)
		case "decodificar":
			return cmdDecodificar(data, stdout, stderr)
		default:
			return cmdComparar(data, stdout, stderr)
		}
	default:
		return fail(stderr, fmt.Sprintf("comando no reconocido: «%s»", args[0]),
			"ejecuta «chaseos-toon ayuda» para ver los comandos")
	}
}

func fail(stderr io.Writer, msg, next string) int {
	fmt.Fprintf(stderr, "Error: %s.\nSiguiente paso: %s.\n", msg, next)
	return 1
}

// readInput devuelve (datos, -1) si todo va bien, o (nil, código de salida).
func readInput(rest []string, stdin io.Reader, stderr io.Writer, cmd string) ([]byte, int) {
	if len(rest) > 1 {
		return nil, fail(stderr, fmt.Sprintf("«%s» lleva como máximo un archivo", cmd),
			fmt.Sprintf("ejecuta: chaseos-toon %s [archivo]", cmd))
	}
	if len(rest) == 0 {
		data, err := io.ReadAll(stdin)
		if err != nil {
			return nil, fail(stderr, "no pude leer la entrada estándar",
				"revisa lo que estás enviando por la tubería y reintenta")
		}
		return data, -1
	}
	data, err := os.ReadFile(rest[0])
	if err != nil {
		if os.IsNotExist(err) {
			return nil, fail(stderr, fmt.Sprintf("no existe el archivo «%s»", rest[0]),
				"comprueba la ruta o pasa el contenido por stdin sin archivo")
		}
		if os.IsPermission(err) {
			return nil, fail(stderr, fmt.Sprintf("sin permiso para leer «%s»", rest[0]),
				"revisa los permisos del archivo y reintenta")
		}
		return nil, fail(stderr, fmt.Sprintf("no pude leer «%s»", rest[0]),
			"comprueba que sea un archivo legible y reintenta")
	}
	return data, -1
}

func cmdEjemplo(stdout, stderr io.Writer) int {
	v, err := parseJSON([]byte(ejemploJSON))
	if err != nil {
		return fail(stderr, "el ejemplo interno no se pudo leer", "avisa de este fallo: es de la herramienta, no tuyo")
	}
	jsonText := encodeJSON(v, true)
	toonText := encodeTOON(v)
	fmt.Fprintln(stdout, "JSON:")
	fmt.Fprintln(stdout, jsonText)
	fmt.Fprintln(stdout)
	fmt.Fprintln(stdout, "TOON:")
	fmt.Fprintln(stdout, toonText)
	fmt.Fprintln(stdout)
	fmt.Fprintf(stdout, "Estimación de tokens (método propio: caracteres/4, redondeo hacia arriba, sobre los textos mostrados): JSON ≈ %d, TOON ≈ %d.\n",
		estimateTokens(jsonText), estimateTokens(toonText))
	return 0
}

func cmdCodificar(data []byte, stdout, stderr io.Writer) int {
	v, err := parseJSON(data)
	if err != nil {
		return fail(stderr, err.Error(), "revisa que la entrada sea JSON válido y reintenta")
	}
	fmt.Fprintln(stdout, encodeTOON(v))
	return 0
}

func cmdDecodificar(data []byte, stdout, stderr io.Writer) int {
	v, err := decodeTOON(data)
	if err != nil {
		return fail(stderr, err.Error(), "revisa la forma TOON (conteos, indentación de 2 espacios) y reintenta")
	}
	fmt.Fprintln(stdout, encodeJSON(v, true))
	return 0
}

func cmdComparar(data []byte, stdout, stderr io.Writer) int {
	v, err := parseJSON(data)
	if err != nil {
		return fail(stderr, err.Error(), "revisa que la entrada sea JSON válido y reintenta")
	}
	c := compareValue(v)
	fmt.Fprintf(stdout, "JSON compacto: %d bytes, ≈%d tokens estimados.\n", c.JSONBytes, c.JSONTokens)
	fmt.Fprintf(stdout, "TOON:          %d bytes, ≈%d tokens estimados.\n", c.TOONBytes, c.TOONTokens)
	fmt.Fprintln(stdout, "Estimación de tokens: caracteres/4, redondeo hacia arriba (método propio).")
	if c.Saves {
		fmt.Fprintf(stdout, "Ahorro medido en este caso: %.1f%% en bytes.\n", c.SavingPct)
	} else {
		fmt.Fprintf(stdout, "TOON no ahorra en este caso: pesa igual o más que el JSON compacto (%.1f%% en bytes). Suele pasar con objetos muy anidados y sin tablas uniformes.\n", c.SavingPct)
	}
	return 0
}
