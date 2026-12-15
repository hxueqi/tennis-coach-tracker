# Entrega del proyecto final · Trazo

Todo lo que pide «Especificacions de Projecte» y dónde está.

## 16 de diciembre · CIFO Virtual

| Qué | Archivo / enlace | Estado |
|---|---|---|
| Memoria (PDF) | `docs/entrega/Trazo_Memoria_XueqiHuang.pdf` | Lista (revisar la reflexión personal) |
| Código fuente | https://github.com/hxueqi/tennis-coach-tracker | Falta subir los últimos cambios |
| APK de Android | `build/app/outputs/flutter-apk/app-debug.apk` (~200 MB) | Generado el 15 dic |
| Usuario de prueba | **demo@trazo.app** · **trazo1234** | Con datos hasta el 21 dic |

El APK se genera con:

```bash
flutter build apk --debug --dart-define-from-file=supabase.env.json
```

Si CIFO Virtual no acepta 200 MB, subir el APK a Google Drive y entregar el enlace.

## 17 de diciembre · día antes de la presentación

| Qué | Archivo |
|---|---|
| Presentación | `docs/entrega/Trazo_Presentacion_XueqiHuang.pptx` (con notas y el vídeo dentro) |
| Presentación en PDF (copia de seguridad) | `docs/entrega/Trazo_Presentacion_XueqiHuang.pdf` |
| Vídeo de demostración | `docs/entrega/Trazo_Demo.mp4` |

## 18 de diciembre · presentación (10 minutos)

| Diapositiva | Tiempo |
|---|---|
| 1–4 Portada, problema, solución, identidad | 2 min 20 s |
| 5 Vídeo de demostración | 3 min |
| 6–8 Funcionalidades, pantallas, mejoras | 1 min 30 s |
| 9–11 Arquitectura, calidad, cambios | 1 min 45 s |
| 12–13 Futuro y cierre | 1 min |

Las notas del orador están en el PPTX (Ver › Notas).

Antes de presentar:

- Probar el PPTX en el ordenador del aula: el vídeo debe reproducirse al hacer clic. Si no se reproduce, abrir `Trazo_Demo.mp4` aparte.
- Llevar el PDF de la presentación en un USB por si falla PowerPoint.

## Datos de ejemplo

Los datos de la cuenta de prueba se crean relativos a una fecha. Para que haya clases «hoy» el día que el profesor pruebe la app o el día de la presentación:

```bash
dart run tool/seed_supabase.dart --reset --date=2026-12-16
```

`--reset` borra los datos de la cuenta de prueba y los vuelve a crear (las fotos también se borran).

## Criterios de evaluación

| Parte | Peso | Qué se valora |
|---|---|---|
| Memoria | 20 % | Claridad, redacción, presentación visual |
| App | 70 % | Diseño, funcionalidad, complejidad, buenas prácticas, arquitectura |
| Presentación | 10 % | Comunicación, estructura, tiempo, contenido audiovisual |

## Fuentes de las diapositivas y la memoria

- `docs/entrega/memoria.html` → PDF con Chrome («Imprimir › Guardar como PDF», sin encabezados).
- `docs/entrega/presentacion/deck.html` → imágenes en `presentacion/slides/` → `build_pptx.js` monta el PPTX.
