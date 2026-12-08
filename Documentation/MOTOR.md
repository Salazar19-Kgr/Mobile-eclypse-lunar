# Decision de motor

**Motor: Godot 4.7.2** (licencia MIT: sin cuotas, sin archivo de licencia, sin cuenta).

## Por que no Unity
Unity Personal necesita un archivo de licencia `.ulf` para compilar en GitHub Actions. Ese archivo solo se genera con Unity Hub (Windows, Mac o Linux), no desde Termux. Pablo decidio un motor sin licencia.

## Que esta verificado y que no
- VERIFICADO: existe la version 4.7.2 estable de Godot (descargada de la pagina oficial de lanzamientos) y la imagen `barichello/godot-ci:4.7.2`.
- SIN VERIFICAR: ninguna prueba de GDScript se ha ejecutado todavia (en la sesion de trabajo no se pudo ejecutar el binario). La primera ejecucion de `godot.yml` en GitHub es la prueba.
- SIN VERIFICAR: exportar APK (version exacta de Android SDK y JDK, firma). Se hara en un flujo manual aparte cuando existan las pruebas.

## Riesgos conocidos para un mundo abierto grande
- No hay una carga de mundo por sectores ya hecha: hay que construirla (chunks, LOD, rangos de visibilidad, oclusion).
- El rendimiento en moviles de gama baja hay que medirlo en un telefono real.
- Si Godot se queda corto en algun punto, el proyecto tiene la logica (backend, base de datos, reglas) separada del motor.
