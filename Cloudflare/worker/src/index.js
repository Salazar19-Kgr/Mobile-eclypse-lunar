// Mobile Eclypse Lunar - Worker de Cloudflare (Etapa 2)
// Solo expone un chequeo de salud. La logica validada por servidor
// (gacha, saldos, progreso) se agrega en la Etapa 10 usando secretos del Worker,
// nunca desde Unity.

const VERSION = "0.1.0";

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
    },
  });
}

export default {
  async fetch(request) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return json({ error: "method_not_allowed" }, 405);
    }
    const { pathname } = new URL(request.url);
    if (pathname === "/" || pathname === "/health") {
      return json({
        ok: true,
        service: "mobile-eclypse-lunar",
        version: VERSION,
        time: new Date().toISOString(),
      });
    }
    return json({ error: "not_found" }, 404);
  },
};
