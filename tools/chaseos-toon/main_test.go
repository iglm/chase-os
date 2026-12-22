package main

import (
	"bytes"
	"strings"
	"testing"
)

// roundTrip: JSON -> TOON -> JSON debe dar el mismo JSON compacto,
// con el orden de claves intacto.
func roundTrip(t *testing.T, jsonIn string) string {
	t.Helper()
	v, err := parseJSON([]byte(jsonIn))
	if err != nil {
		t.Fatalf("parseJSON(%s): %v", jsonIn, err)
	}
	toon := encodeTOON(v)
	back, err := decodeTOON([]byte(toon))
	if err != nil {
		t.Fatalf("decodeTOON falló para %s\nTOON:\n%s\nerror: %v", jsonIn, toon, err)
	}
	want := encodeJSON(v, false)
	got := encodeJSON(back, false)
	if got != want {
		t.Fatalf("ida y vuelta con pérdida\nJSON: %s\nTOON:\n%s\nvuelta: %s", want, toon, got)
	}
	return toon
}

func TestClimaGrupoAnidado(t *testing.T) {
	toon := roundTrip(t, `{"ubicacion":"Sevilla","pronostico":[
		{"dia":"lunes","temp":{"min":17,"max":28},"condicion":"soleado"},
		{"dia":"martes","temp":{"min":16,"max":27},"condicion":"nublado"},
		{"dia":"miércoles","temp":{"min":15,"max":25},"condicion":"lluvia"}]}`)
	if !strings.Contains(toon, "pronostico[3]{dia,temp{min,max},condicion}:") {
		t.Fatalf("falta el encabezado tabular con grupo anidado:\n%s", toon)
	}
	if !strings.Contains(toon, "  lunes,17,28,soleado") {
		t.Fatalf("falta la fila CSV indentada:\n%s", toon)
	}
}

func TestEntornosConClave(t *testing.T) {
	toon := roundTrip(t, `{"entornos":{
		"produccion":{"region":"eu","replicas":6},
		"pruebas":{"region":"us","replicas":2}}}`)
	if !strings.Contains(toon, "entornos[2:]{region,replicas}:") {
		t.Fatalf("falta el encabezado con clave:\n%s", toon)
	}
	if !strings.Contains(toon, "  produccion: eu,6") {
		t.Fatalf("falta la fila con clave:\n%s", toon)
	}
}

func TestArrayPrimitivoInline(t *testing.T) {
	toon := roundTrip(t, `{"alertas":["helada","viento"]}`)
	if toon != "alertas[2]: helada,viento" {
		t.Fatalf("inline inesperado: %q", toon)
	}
	roundTrip(t, `[1,2,3]`)
	roundTrip(t, `["a b","c"]`)
}

func TestObjetoAnidado(t *testing.T) {
	roundTrip(t, `{"contexto":{"tarea":"riego","lugar":{"vereda":"El Venado","altura":1450}},"activo":true}`)
	roundTrip(t, `{"a":{"b":{"c":{"d":"fondo"}}}}`)
}

func TestListaMixta(t *testing.T) {
	toon := roundTrip(t, `{"items":[1,"dos",{"nombre":"tres","cantidad":3},[4,5],null,true,{"anidado":{"x":1},"lista":["a","b"]}]}`)
	if !strings.Contains(toon, "items[7]:") || !strings.Contains(toon, "  - nombre: tres") {
		t.Fatalf("lista mixta inesperada:\n%s", toon)
	}
	roundTrip(t, `[{"a":1},{"b":2,"c":3}]`) // objetos no uniformes: lista
	roundTrip(t, `[[1,2],[3]]`)
	roundTrip(t, `{"filas":[{"tags":["a","b"]},{"tags":["c"]}]}`) // array en campo: lista
}

func TestStringsTramposos(t *testing.T) {
	roundTrip(t, `{"a":"123","b":"true","c":"null","d":"1.5e3","e":"-5","f":"con,coma",
		"g":"con: dos puntos","h":"[corchetes]","i":"{llaves}","j":"con \"comillas\"",
		"k":"salto\nde línea","l":" espacios extremos ","m":"","n":"- guion inicial",
		"o":"barra\\invertida","p":"0123","q":"+7","r":".5","s":"texto normal con espacios"}`)
	roundTrip(t, `["123","a,b","true",""]`)
	roundTrip(t, `{"clave rara":1,"123":2,"con:colon":3}`)
}

func TestNumerosNullVacios(t *testing.T) {
	roundTrip(t, `{"entero":42,"negativo":-7,"decimal":3.14,"exponente":1.2e-5,"cero":0,"nada":null,"si":true,"no":false}`)
	roundTrip(t, `{}`)
	roundTrip(t, `[]`)
	roundTrip(t, `{"vacio":{},"listaVacia":[],"texto":""}`)
	roundTrip(t, `[{"a":1},{}]`)
	roundTrip(t, `42`)
	roundTrip(t, `"solo texto"`)
	roundTrip(t, `null`)
}

func TestOrdenDeClavesPreservado(t *testing.T) {
	toon := roundTrip(t, `{"zeta":1,"alfa":2,"medio":{"y":1,"b":2}}`)
	if strings.Index(toon, "zeta") > strings.Index(toon, "alfa") {
		t.Fatalf("orden de claves no preservado:\n%s", toon)
	}
}

func TestCompararAhorraEnTablaUniforme(t *testing.T) {
	v, err := parseJSON([]byte(`{"pronostico":[
		{"dia":"lunes","temp":{"min":17,"max":28},"condicion":"soleado"},
		{"dia":"martes","temp":{"min":16,"max":27},"condicion":"nublado"},
		{"dia":"miércoles","temp":{"min":15,"max":25},"condicion":"lluvia"},
		{"dia":"jueves","temp":{"min":16,"max":26},"condicion":"soleado"}]}`))
	if err != nil {
		t.Fatal(err)
	}
	c := compareValue(v)
	if !c.Saves || c.SavingPct <= 0 {
		t.Fatalf("la tabla uniforme debería ahorrar: %+v", c)
	}
}

func TestCompararNoAfirmaAhorroEnAnidadoProfundo(t *testing.T) {
	v, err := parseJSON([]byte(`{"a":{"b":{"c":{"d":{"e":{"f":"x"}}}}}}`))
	if err != nil {
		t.Fatal(err)
	}
	c := compareValue(v)
	if c.Saves {
		t.Fatalf("el anidado profundo no debería afirmar ahorro: %+v\nTOON:\n%s", c, encodeTOON(v))
	}
	var out, errb bytes.Buffer
	code := run([]string{"comparar"}, strings.NewReader(`{"a":{"b":{"c":{"d":{"e":{"f":"x"}}}}}}`), &out, &errb)
	if code != 0 || !strings.Contains(out.String(), "TOON no ahorra en este caso") {
		t.Fatalf("comparar debería decir que no ahorra (código %d):\n%s\n%s", code, out.String(), errb.String())
	}
}

func TestCLI(t *testing.T) {
	var out, errb bytes.Buffer
	if code := run([]string{"ejemplo"}, strings.NewReader(""), &out, &errb); code != 0 {
		t.Fatalf("ejemplo: código %d, stderr %s", code, errb.String())
	}
	for _, want := range []string{"JSON:", "TOON:", "pronostico[3]{dia,temp{min,max},condicion}:",
		"entornos[2:]{region,replicas}:", "alertas[2]: helada,viento", "caracteres/4"} {
		if !strings.Contains(out.String(), want) {
			t.Fatalf("ejemplo sin %q:\n%s", want, out.String())
		}
	}

	out.Reset()
	errb.Reset()
	if code := run([]string{"codificar"}, strings.NewReader(`{"alertas":["helada","viento"]}`), &out, &errb); code != 0 ||
		strings.TrimSpace(out.String()) != "alertas[2]: helada,viento" {
		t.Fatalf("codificar: código %d, salida %q, stderr %s", code, out.String(), errb.String())
	}

	out.Reset()
	errb.Reset()
	if code := run([]string{"decodificar"}, strings.NewReader("alertas[2]: helada,viento\n"), &out, &errb); code != 0 ||
		!strings.Contains(out.String(), `"helada"`) {
		t.Fatalf("decodificar: código %d, salida %q, stderr %s", code, out.String(), errb.String())
	}

	out.Reset()
	errb.Reset()
	if code := run([]string{"codificar"}, strings.NewReader(`{no es json`), &out, &errb); code == 0 ||
		!strings.Contains(errb.String(), "Siguiente paso:") {
		t.Fatalf("error JSON debería ser humano con siguiente paso: código %d, stderr %q", code, errb.String())
	}

	out.Reset()
	errb.Reset()
	if code := run([]string{"inventado"}, strings.NewReader(""), &out, &errb); code == 0 ||
		!strings.Contains(errb.String(), "ayuda") {
		t.Fatalf("comando desconocido: código %d, stderr %q", code, errb.String())
	}
}

func TestDecodificarErroresHumanos(t *testing.T) {
	for _, in := range []string{
		"",
		"alertas[3]: helada,viento",
		"pronostico[2]{dia,temp}:\n  lunes,17",
		"a:\n   b: 1",
		"entornos[2:]{region}:\n  produccion eu",
	} {
		if _, err := decodeTOON([]byte(in)); err == nil {
			t.Fatalf("decodeTOON(%q) debería fallar", in)
		}
	}
}
