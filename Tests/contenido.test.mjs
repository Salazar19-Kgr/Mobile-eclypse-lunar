import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const m = JSON.parse(readFileSync(new URL("../Web/content/manifest.json", import.meta.url), "utf8"));

test("la lista de recursos tiene la forma esperada", () => {
  assert.equal(m.version, 1);
  assert.match(m.base_url, /^https:\/\/.+\/$/);
  assert.ok(Array.isArray(m.packs));
});

test("cada paquete anunciado esta completo y es seguro", () => {
  for (const p of m.packs) {
    assert.ok(p.id && p.file.endsWith(".pck"), p.id);
    assert.ok(!p.file.includes("/") && !p.file.includes(".."), p.id);
    assert.match(p.sha256, /^[0-9a-f]{64}$/, p.id);
    assert.ok(p.bytes > 0 && p.version >= 1, p.id);
  }
});
