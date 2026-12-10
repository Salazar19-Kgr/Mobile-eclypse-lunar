# Entornos: cómo ver y probar el juego

Todo se genera solo en GitHub Actions cuando se sube un commit a `main`.

| Qué | Dónde | Cuándo |
|---|---|---|
| Pruebas | Actions > "Godot" y "Validar" | Cada push |
| **Capturas de las 6 naciones** | Rama `capturas` (README con las imágenes) | Cada push |
| **Juego en el navegador** | https://salazar19-kgr.github.io/Mobile-eclypse-lunar/ | Cada push (tras activar Pages) |
| **APK de prueba** | Releases > "prueba" (descarga directa) | A mano: Actions > "Android (APK de prueba)" > Run workflow |
| Página de presentación | Cloudflare Worker (carpeta `Web/`) | Cada push |

## Pasos una sola vez
1. Activar Pages: Settings > Pages > Build and deployment > Source: **GitHub Actions**.
2. Lanzar el APK: Actions > "Android (APK de prueba)" > Run workflow. Al terminar, descargar el APK desde Releases > "prueba".

## Notas
- Las capturas usan un monitor virtual y gráficos por software (render de compatibilidad); la imagen es fiel en forma y color, no en rendimiento. Si falla, `registro.txt` en la rama `capturas` dice por qué.
- La versión web usa el render de compatibilidad (`rendering_method.web`). En el móvil se usa el render "mobile".
- La página de presentación enlaza a las tres.
