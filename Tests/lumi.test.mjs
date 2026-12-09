import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync, existsSync } from "node:fs";

const base = new URL("../Game/", import.meta.url);
const datos = JSON.parse(readFileSync(new URL("data/lumi/dialogos_es.json", base), "utf8"));
const lineas = datos.lineas;
const EXPRESIONES = ["feliz", "sonriente", "emocionada", "sorprendida", "confundida", "triste", "preocupada", "dormida", "guinando"];
const ACCIONES = ["saludo", "alegria", "sorpresa", "tristeza", "preocupacion", "explicacion", "celebracion", "descanso", "despedida", "aparecer", "desaparecer"];

test("toda linea tiene texto y una emocion valida", () => {
  for (const [id, l] of Object.entries(lineas)) {
    assert.ok(l.texto && l.texto.length > 10, `${id}: texto`);
    assert.ok(EXPRESIONES.includes(l.emocion), `${id}: emocion ${l.emocion}`);
    if (l.accion) assert.ok(ACCIONES.includes(l.accion), `${id}: accion ${l.accion}`);
  }
});

test("los enlaces siguiente y ir_a apuntan a lineas que existen", () => {
  for (const [id, l] of Object.entries(lineas)) {
    if (l.siguiente) assert.ok(lineas[l.siguiente], `${id} -> ${l.siguiente}`);
    for (const o of l.opciones ?? []) assert.ok(lineas[o.ir_a], `${id} opcion -> ${o.ir_a}`);
  }
});

test("las nueve expresiones se usan al menos una vez", () => {
  const usadas = new Set(Object.values(lineas).map((l) => l.emocion));
  for (const e of EXPRESIONES) assert.ok(usadas.has(e), `sin linea con ${e}`);
});

test("cubre las situaciones pedidas", () => {
  const cats = new Set(Object.values(lineas).map((l) => l.categoria));
  for (const c of ["tutorial", "mecanicas", "pista", "descubrimiento", "peligro", "estrategia", "celebracion", "animo", "descanso", "despedida"])
    assert.ok(cats.has(c), `falta categoria ${c}`);
  assert.ok(Object.values(lineas).filter((l) => l.consejo).length >= 3);
});

test("existen los recursos de arte de Lumi", () => {
  assert.ok(existsSync(new URL("art/lumi/lumi_portrait.png", base)));
  assert.ok(existsSync(new URL("art/lumi/lumi_ref.jpg", base)));
});
