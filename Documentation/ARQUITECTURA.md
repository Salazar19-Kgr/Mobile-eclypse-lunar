# Arquitectura

## Capas

| Capa | Tecnologia | Responsabilidad |
|---|---|---|
| Cliente del juego | Godot 4.7 (GDScript), renderizador Mobile, shaders propios, paquetes PCK | Render, combate local, interfaz, descarga de recursos |
| Web oficial | PWA en Cloudflare | Presentacion del juego, cuenta, tienda, enlace de descarga |
| API validada | Cloudflare Workers | Gacha, saldos, progreso, compras. Unica via de escritura critica |
| Datos | Supabase (Postgres, Auth, RLS) | Cuentas, progreso, inventario, monedero, historial |
| Recursos | Cloudflare R2 | Paquetes de recursos (paquetes PCK) por sector del mapa |
| CI | GitHub Actions | Validacion, pruebas, luego compilacion Android |

## Flujo de seguridad

1. El jugador inicia sesion en Supabase Auth (correo, Google o KRYTON Platform; ver decisiones abiertas).
2. El juego recibe un token del jugador y lo envia al Worker.
3. El Worker valida el token y ejecuta la operacion con `service_role`, guardado como secreto del Worker.
4. El juego lee con el token del jugador; RLS devuelve solo sus filas.

El juego nunca contiene `service_role`. Las tablas de progreso, monedero, inventario, historial de tiradas y compras no admiten escritura desde el cliente (comprobado en las pruebas de RLS).

## Modelo de datos (migraciones 0001 y 0002)

- Jugador: `profiles`, `player_settings`, `player_progress`, `player_stats`.
- Contenido: `characters`, `items`, `quests`.
- Pertenencias: `player_characters`, `inventory`, `player_quests`.
- Economia: `wallets` (monedas; eclypsegemas, que se ganan jugando; gemas, que se compran; no se convierten entre si), `wallet_ledger` (todo cambio de saldo deja una fila). `pull_history.paid_with` registra con que moneda se pago cada tirada (migracion 0003).
- Gacha: `banners`, `banner_items`, `pity_counters`, `pull_history`.
- Tienda: `products`, `purchases`.

Las instancias de armas y artefactos con atributos propios (mejoras, nivel) se disenan en la Etapa 9.

## Graficos y rendimiento

- Primer arranque: calidad Baja y 30 FPS. Opciones: Bajo, Medio, Alto, Iluminacion de imagen, FPS.
- Al subir la calidad, el juego pide reiniciar para aplicar el paquete grafico completo.
- Shaders toon propios (sombras suaves estilo anime), LOD, compresion de texturas y carga del mapa por sectores.

## Multijugador

Mundo abierto multijugador es la parte mas cara del proyecto. Orden propuesto: primero un mundo para un jugador con progreso en servidor; despues cooperativo para pocos jugadores con servidor autoritativo. Se evalua en la Etapa 10.
