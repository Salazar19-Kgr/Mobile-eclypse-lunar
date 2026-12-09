import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const leer = (r) => JSON.parse(readFileSync(new URL('../Game/data/' + r, import.meta.url), 'utf8'));
const combate = leer('combate.json');
const enemigos = leer('enemigos.json').enemigos;
const naciones = leer('naciones.json');
const personajes = leer('personajes.json').personajes;
const ELEM = ['water', 'ice', 'fire', 'wind', 'earth', 'nature'];

test('la tabla de reacciones cubre las 15 parejas de elementos', () => {
  const parejas = new Set(combate.reacciones.map((r) => [...r.elementos].sort().join('+')));
  assert.equal(combate.reacciones.length, 15);
  assert.equal(parejas.size, 15);
  for (let i = 0; i < ELEM.length; i++) for (let j = i + 1; j < ELEM.length; j++)
    assert.ok(parejas.has([ELEM[i], ELEM[j]].sort().join('+')), `falta ${ELEM[i]}+${ELEM[j]}`);
});

test('cada reaccion tiene tipo valido y sus datos', () => {
  const tipos = ['amplificar', 'quemadura', 'semilla', 'congelar', 'ralentizar', 'escudo', 'dispersion'];
  for (const r of combate.reacciones) {
    assert.ok(tipos.includes(r.tipo), r.id);
    if (r.tipo === 'amplificar') for (const e of r.elementos) assert.ok(r.multiplicador[e] > 1, r.id);
  }
});

test('los elementos tienen color y forma', () => {
  for (const e of ELEM) {
    assert.match(combate.elementos[e].color, /^#[0-9a-f]{6}$/i);
    assert.ok(['anillo', 'columna', 'espiral'].includes(combate.elementos[e].forma));
  }
});

test('cada pareja de enemigos da dos variantes con el elemento de su nacion', () => {
  const porNacion = Object.fromEntries(naciones.naciones.map((n) => [n.id, n]));
  const normales = enemigos.filter((e) => !e.jefe);
  assert.equal(normales.length, naciones.naciones.length * 4);
  for (const e of normales) {
    assert.equal(e.elemento, porNacion[e.nacion].elemento, e.id);
    assert.ok(['monedas', 'libros'].includes(e.drop));
  }
  assert.equal(new Set(enemigos.map((e) => e.id)).size, enemigos.length, 'ids repetidos');
});

test('hay un jefe en Lunaria con estadisticas', () => {
  const j = enemigos.filter((e) => e.jefe);
  assert.equal(j.length, 1);
  assert.equal(j[0].nacion, 'lunaria');
  assert.ok(j[0].estadisticas_base.vida > 1000);
});

test('todos los personajes tienen kit de combate completo', () => {
  for (const p of personajes) {
    assert.ok(p.ataque_basico.golpes.length >= 3 && p.ataque_basico.alcance > 0, p.id);
    assert.ok(p.habilidad.multiplicador > 0 && p.habilidad.alcance > 0 && p.habilidad.enfriamiento_s > 0, p.id);
    assert.ok(p.gran_poder.multiplicador > p.habilidad.multiplicador && p.gran_poder.radio > 0 && p.gran_poder.energia > 0, p.id);
  }
});
