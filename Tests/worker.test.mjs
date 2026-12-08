import test from "node:test";
import assert from "node:assert/strict";
import worker from "../Cloudflare/worker/src/index.js";

test("GET /health responde ok con datos del servicio", async () => {
  const res = await worker.fetch(new Request("https://x.test/health"));
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.ok, true);
  assert.equal(body.service, "mobile-eclypse-lunar");
  assert.match(body.time, /^\d{4}-\d{2}-\d{2}T/);
});

test("la raiz tambien responde salud", async () => {
  const res = await worker.fetch(new Request("https://x.test/"));
  assert.equal(res.status, 200);
});

test("ruta desconocida devuelve 404", async () => {
  const res = await worker.fetch(new Request("https://x.test/no-existe"));
  assert.equal(res.status, 404);
});

test("metodos que escriben se rechazan con 405", async () => {
  const res = await worker.fetch(new Request("https://x.test/health", { method: "POST" }));
  assert.equal(res.status, 405);
});
