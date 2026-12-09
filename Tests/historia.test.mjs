import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const rd = (p) => JSON.parse(readFileSync(new URL(`../Game/data/${p}`, import.meta.url), "utf8"));
const mundo = rd("naciones.json");
const historia = rd("historia.json");
const pj = rd("personajes.json");
const ELEM = ["water", "ice", "fire", "wind", "earth", "nature"];
const ARMAS = ["sword", "spear", "bow", "catalyst"];

test("la historia sigue el orden de progresion del mundo", () => {
  assert.deepEqual(historia.capitulos.map((c) => c.nacion), mundo.mundo.orden_progresion);
  assert.deepEqual(historia.orden_nacional, mundo.mundo.orden_progresion);
});

test("cada capitulo tiene tantas misiones como pide su nacion", () => {
  for (const c of historia.capitulos) {
    const n = mundo.naciones.find((x) => x.id === c.nacion);
    assert.equal(c.misiones.length, n.misiones_gobernante, `${c.nacion}`);
    for (const m of c.misiones) assert.ok(m.id && m.titulo && m.resumen.length > 10, `${c.nacion}/${m.id}`);
  }
});

test("los ids de mision son unicos", () => {
  const ids = historia.capitulos.flatMap((c) => c.misiones.map((m) => m.id));
  assert.equal(new Set(ids).size, ids.length);
});

test("cada gobernante es un personaje con su elemento y arma", () => {
  for (const n of mundo.naciones) {
    const p = pj.personajes.find((x) => x.nacion === n.id);
    assert.ok(p, `falta el gobernante de ${n.id}`);
    assert.equal(p.elemento, n.elemento);
    assert.equal(p.arma, n.gobernante.arma);
    assert.ok(p.nombre === n.gobernante.nombre, `${n.id}: nombre`);
  }
});

test("los personajes tienen datos completos y validos", () => {
  assert.ok(pj.personajes.some((p) => p.id === "portador"));
  const ids = pj.personajes.map((p) => p.id);
  assert.equal(new Set(ids).size, ids.length);
  for (const p of pj.personajes) {
    assert.ok(ELEM.includes(p.elemento) && ARMAS.includes(p.arma), p.id);
    assert.ok(p.estadisticas_nivel1.vida > 0 && p.estadisticas_nivel1.ataque > 0 && p.estadisticas_nivel1.defensa > 0, p.id);
    assert.ok(p.habilidad.nombre && p.gran_poder.nombre && p.gran_poder.energia > 0, p.id);
  }
});
