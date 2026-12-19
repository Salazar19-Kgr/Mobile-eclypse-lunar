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

test('el equipo de prueba tiene 4 elementos distintos y permite reacciones', () => {
  const ids = ['portador', 'orsolo_marek', 'iskra_dorrel', 'aldara_quinn'];
  const equipo = ids.map((id) => personajes.find((p) => p.id === id));
  assert.ok(equipo.every(Boolean));
  const elementos = equipo.map((p) => p.elemento);
  assert.equal(new Set(elementos).size, 4);
  const parejas = new Set(combate.reacciones.map((r) => [...r.elementos].sort().join('+')));
  let posibles = 0;
  for (let i = 0; i < 4; i++) for (let j = i + 1; j < 4; j++)
    if (parejas.has([elementos[i], elementos[j]].sort().join('+'))) posibles++;
  assert.equal(posibles, 6);
});

test('la habilidad carga el gran poder y la carga alcanza para usarlo', () => {
  const carga = combate.constantes.energia_por_habilidad;
  assert.ok(carga > 0);
  assert.equal(combate.constantes.energia_por_golpe, 0);
  for (const p of personajes) {
    const usos = Math.ceil(p.gran_poder.energia / carga);
    assert.ok(usos >= 2 && usos <= 5, `${p.id}: ${usos} usos de habilidad para cargar`);
  }
});

test('cada arma tiene modelo', () => {
  const conocidas = ['sword', 'spear', 'bow', 'catalyst'];
  for (const p of personajes) assert.ok(conocidas.includes(p.arma), p.id);
});

const prog = leer('progresion.json');
const voces = leer('audio/voces_es.json').personajes;

test('progresion: tope por rango llega exactamente a 100', () => {
  const rangoMax = Math.ceil(prog.nivel_maximo / prog.niveles_por_rango) - 1;
  assert.equal(Math.min(prog.nivel_maximo, prog.niveles_por_rango * (rangoMax + 1)), 100);
  assert.equal(prog.nivel_maximo, 100);
});

test('progresion: los niveles de las naciones suben sin huecos hasta 100', () => {
  const orden = naciones.mundo.orden_progresion;
  let previoMax = 0;
  for (const id of orden) {
    const n = prog.naciones[id];
    assert.ok(n, id);
    assert.ok(n.nivel_min <= n.nivel_max && n.nivel_min >= 1 && n.nivel_max <= 100, id);
    assert.ok(n.nivel_min <= previoMax + 1, `hueco antes de ${id}`);
    assert.ok(n.nivel_max > previoMax, id);
    assert.ok(n.enemigos >= 1, id);
    previoMax = n.nivel_max;
  }
  assert.equal(previoMax, 100);
});

test('progresion: mas enemigos conforme avanzan las naciones y reaparicion de 2 horas', () => {
  const cant = naciones.mundo.orden_progresion.map((id) => prog.naciones[id].enemigos);
  for (let i = 1; i < cant.length; i++) assert.ok(cant[i] >= cant[i - 1]);
  assert.equal(prog.reaparicion_s, 7200);
  assert.ok(prog.reaparicion_jefe_s > prog.reaparicion_s);
});

test('voces: cada personaje tiene todas las lineas', () => {
  const lineas = ['ataque', 'habilidad', 'gran_poder', 'dano', 'cae', 'victoria', 'cambio', 'nivel'];
  for (const p of personajes) {
    assert.ok(voces[p.id], p.id);
    for (const l of lineas) {
      assert.ok(Array.isArray(voces[p.id][l]) && voces[p.id][l].length >= 1, `${p.id}.${l}`);
      for (const t of voces[p.id][l]) assert.ok(typeof t === 'string' && t.length > 2);
    }
  }
});

test('cada nacion tiene tema visual completo y distinto', () => {
  const claves = ['semilla', 'arena', 'bajo', 'alto', 'roca', 'cielo_alto', 'horizonte', 'niebla', 'agua', 'hojas', 'troncos'];
  const vistos = new Set();
  for (const id of naciones.mundo.orden_progresion) {
    const t = prog.naciones[id].tema;
    for (const k of claves) assert.ok(t[k] !== undefined, `${id}.${k}`);
    for (const k of claves.slice(1)) assert.match(t[k], /^#[0-9a-f]{6}$/i, `${id}.${k}`);
    vistos.add(t.bajo + t.cielo_alto);
  }
  assert.equal(vistos.size, 6);
});

test('cada nacion tiene un estilo de relieve distinto, props y ambiente', () => {
  const estilos = new Set();
  for (const id of naciones.mundo.orden_progresion) {
    const t = prog.naciones[id].tema;
    assert.ok(['pradera', 'archipielago', 'islas_cielo', 'mesetas', 'volcan', 'glaciar'].includes(t.estilo), id);
    assert.ok(['agua', 'lava', 'nubes', 'ninguna'].includes(t.agua_tipo), id);
    assert.ok(t.props.length >= 3, id);
    for (const p of t.props) assert.ok(['arbol', 'cono', 'pilar', 'coral', 'roca'].includes(p.forma) && p.n > 0, id);
    assert.ok(t.ambiente.cantidad > 0 && t.sol.color && t.corona, id);
    estilos.add(t.estilo);
  }
  assert.equal(estilos.size, 6);
});

const bienvenida = leer('bienvenida.json');
const armas = leer('armas.json').armas;
const eventos = leer('eventos.json');

test('bienvenida: opciones de 5 y 4 estrellas existen con la rareza correcta', () => {
  const por = Object.fromEntries(personajes.map((p) => [p.id, p]));
  const o5 = bienvenida.elige_5_estrellas;
  const o4 = bienvenida.elige_4_estrellas;
  assert.equal(o5.opciones.length, 3);
  assert.equal(o5.cantidad, 1);
  assert.ok(o4.opciones.length >= o4.cantidad + 3, 'hay donde elegir');
  assert.equal(o4.cantidad, 3);
  for (const id of o5.opciones) assert.equal(por[id].rareza, 5, id);
  for (const id of o4.opciones) assert.equal(por[id].rareza, 4, id);
  assert.equal(new Set([...o5.opciones, ...o4.opciones]).size, o5.opciones.length + o4.opciones.length);
  assert.ok(bienvenida.eclypsegemas >= 450 && bienvenida.monedas > 0 && bienvenida.libros > 0);
  assert.ok(bienvenida.equipo_inicial.includes('portador'));
});

test('bienvenida: cada personaje tiene su arma propia del tipo correcto', () => {
  for (const p of personajes) {
    const a = armas[p.id];
    assert.ok(a, `arma de ${p.id}`);
    assert.equal(a.tipo, p.arma, p.id);
    assert.equal(a.rareza, p.rareza, p.id);
    assert.ok(a.ataque_base > 0 && a.nombre.length > 2, p.id);
  }
  const nombres = Object.values(armas).map((a) => a.nombre);
  assert.equal(new Set(nombres).size, nombres.length);
});

test('bienvenida: hay opciones de 4 estrellas para cada elemento', () => {
  const por = Object.fromEntries(personajes.map((p) => [p.id, p]));
  const els = new Set(bienvenida.elige_4_estrellas.opciones.map((id) => por[id].elemento));
  assert.equal(els.size, 6);
});

test('eventos: sin perdidas y con recompensas generosas', () => {
  assert.ok(eventos.principios.length >= 4);
  assert.ok(eventos.eventos.length >= 4);
  for (const e of eventos.eventos) {
    assert.ok(e.duracion_dias > 0 && Object.keys(e.recompensas).length > 0, e.id);
    if (e.duracion_dias > 7) assert.ok(e.gracia_dias >= 14, `${e.id} se puede reclamar tras terminar`);
  }
  const login = eventos.eventos.find((e) => e.tipo === 'inicio_de_sesion');
  assert.ok(login.recuperar_dias_perdidos);
});

test('invitado: el boton temporal existe y usa archivo aparte', () => {
  const t = readFileSync(new URL('../Game/scripts/ui/title_screen.gd', import.meta.url), 'utf8');
  const g = readFileSync(new URL('../Game/scripts/progress/save_game.gd', import.meta.url), 'utf8');
  assert.match(t, /invitado/i);
  assert.match(g, /RUTA_INVITADO/);
});

test('interfaz: arte clave presente y el HUD conserva su contrato', () => {
  assert.ok(readFileSync(new URL('../Game/art/menu/arte_clave.jpg', import.meta.url)).length > 100000);
  const h = readFileSync(new URL('../Game/scripts/ui/combat_hud.gd', import.meta.url), 'utf8');
  for (const n of ['signal atacar', 'signal habilidad', 'signal gran_poder', 'signal saltar', 'signal cambiar', 'signal ascender', 'signal libros', 'signal viajar',
    'func set_vida', 'func set_energia', 'func set_enfriamiento', 'func set_botin', 'func set_gemas', 'func crear_equipo', 'func set_miembro',
    'func marcar_activo', 'func set_progreso', 'func crear_viaje', 'func set_nivel_prom', 'func set_jugador']) {
    assert.ok(h.includes(n), n);
  }
});

test('entorno: la niebla no tine el cielo', () => {
  const w = readFileSync(new URL('../Game/scripts/world/prototype_world.gd', import.meta.url), 'utf8');
  assert.match(w, /fog_sky_affect = 0\.0/);
});

test('misiones: 35, en orden, con objetivos y recompensas validos', () => {
  const m = leer('misiones.json').misiones;
  assert.equal(m.length, 35);
  const ids = new Set(m.map((x) => x.id));
  assert.equal(ids.size, m.length);
  for (const x of m) {
    assert.ok(['hablar', 'viajar', 'derrotar', 'nivel', 'jefe'].includes(x.objetivo.tipo), x.id);
    assert.ok(x.titulo && x.resumen && x.capitulo, x.id);
    assert.ok(x.recompensa.eclypsegemas > 0, x.id);
  }
});

test('deseos: parametros pedidos por Pablo y destacados con la rareza correcta', () => {
  const b = leer('banners.json');
  const p = b.parametros;
  assert.equal(p.coste_tirada, 45);
  assert.equal(p.prob_5, 0.006);
  assert.equal(p.prob_4, 0.051);
  assert.equal(p.garantia_5, 60);
  assert.equal(p.garantia_4, 10);
  assert.equal(p.seleccion_permanente, 180);
  const pj = Object.fromEntries(leer('personajes.json').personajes.map((x) => [x.id, x]));
  for (const bn of b.banners) {
    if (bn.tipo === 'personaje') {
      assert.equal(pj[bn.destacado_5].rareza, 5, bn.id);
      for (const id of bn.destacados_4) assert.equal(pj[id].rareza, 4, id);
    } else {
      for (const id of bn.pool_5) assert.equal(pj[id].rareza, 5, id);
      for (const id of bn.pool_4) assert.equal(pj[id].rareza, 4, id);
    }
  }
});

test('eventos: el camino del eclipse tiene 30 dias y recupera los perdidos', () => {
  const e = leer('eventos.json');
  const c = e.eventos.find((x) => x.id === 'camino_del_eclipse');
  assert.equal(c.dias.length, 30);
  assert.ok(c.recuperar_dias_perdidos);
  assert.ok(e.segundos_por_dia_prueba < e.segundos_por_dia);
});
