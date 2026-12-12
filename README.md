# NEXO PLAY 1.0 — Prototipo Android

Prototipo Flutter con identidad negra y roja y navegación: Inicio, Películas, Series, TV en Vivo y Mi perfil.

## Incluye
- Inicio con banner y carruseles de contenido de demostración.
- Catálogos de películas y series, fichas y episodios de muestra.
- Pantalla de TV en Vivo con reproductor visual de demostración, canales y guía.
- Búsqueda, perfiles y panel administrativo de demostración.
- Workflow de GitHub Actions para compilar el APK Android en la nube.

## Importante
Esta versión no contiene canales, películas ni series reales de SoFast. Tampoco incluye backend, autenticación real, pagos, almacenamiento persistente ni reproducción de fuentes. La integración se realizará cuando existan autorización, documentación técnica y credenciales del proveedor. Usa únicamente contenido propio, de prueba o debidamente autorizado.

## Compilar localmente
Con Flutter instalado:

```bash
flutter create --platforms=android --project-name nexo_play .
flutter pub get
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Compilar desde Android con GitHub
1. Crea un repositorio nuevo en GitHub llamado `nexo-play`.
2. Sube todos los archivos de esta carpeta a la rama `main`.
3. Abre la pestaña **Actions** del repositorio.
4. Ejecuta **Build NEXO PLAY APK** (o espera a que termine el flujo tras subir el código).
5. Descarga el artefacto `nexo-play-1.0-apk` cuando el trabajo termine.
