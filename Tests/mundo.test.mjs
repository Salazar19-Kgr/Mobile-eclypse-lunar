import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const datos = JSON.parse(readFileSync(new URL("../Game/data/naciones.json", import.meta.url), "utf8"));
const ELEMENTOS = ["water", "ice", "fire", "wind", "earth", "nature"];
const ARMAS = ["sword", "spear", "bow", "catalyst"];

test("hay una nacion por elemento", () => {
  assert.deepEqual(datos.naciones.map((n) => n.elemento).sort(), [...ELEMENTOS].sort());
});

test("ids unicos y orden de progresion completo", () => {
  const ids = datos.naciones.map((n) => n.id);
  assert.equal(new Set(ids).size, ids.length);
  assert.deepEqual([...datos.mundo.orden_progresion].sort(), [...ids].sort());
});

test("cada nacion cumple las reglas de diseno", () => {
  for (const n of datos.naciones) {
    assert.ok([4, 5, 8].includes(n.misiones_gobernante), `${n.id}: misiones 4, 5 u 8`);
    assert.ok(n.torres_nacion >= 1 && n.torres_nacion <= 2, `${n.id}: maximo 2 torres de nacion`);
    assert.ok(n.torres_pequenas >= 1, `${n.id}: torres pequenas`);
    assert.equal(n.materiales_ascension.length, 4, `${n.id}: 4 materiales`);
    assert.ok(ARMAS.includes(n.gobernante.arma), `${n.id}: arma valida`);
    assert.ok(n.enemigos.length >= 2, `${n.id}: pares de enemigos`);
    for (const e of n.enemigos) {
      assert.ok(e.monedas && e.libros && e.monedas !== e.libros, `${n.id}: variantes distintas`);
    }
  }
});

test("la primera nacion es la inicial provisional", () => {
  assert.equal(datos.mundo.orden_progresion[0], "lunaria");
  assert.equal(datos.naciones.find((n) => n.id === "lunaria").provisional, true);
});
