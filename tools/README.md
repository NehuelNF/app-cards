# Herramientas de Carga Masiva — Entre Dos

Esta carpeta contiene el catálogo maestro (`catalog_seed.json`) y el script para subir o actualizar categorías, preguntas y configuración global en **Cloud Firestore** sin cargarlas una por una en la consola.

## Cómo subir o actualizar preguntas

1. Edita `tools/catalog_seed.json` (agrega preguntas, cambia textos o ajusta `freeQuestionsLimit`).
2. En Firebase Console (`entre-dos-d84ce`), ve a **Configuración del proyecto → Cuentas de servicio → Generar nueva clave privada** y guarda el JSON (ej. `tools/service-account.json`, ya protegido en `.gitignore`).
3. Instala `firebase-admin` una sola vez dentro de `tools/`:
   ```powershell
   cd tools
   npm init -y
   npm install firebase-admin
   cd ..
   ```
4. Ejecuta el script desde la raíz del proyecto:
   ```powershell
   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\Users\alfar\OneDrive\Desktop\Proyectos\aplicacion-flutter\tools\service-account.json"
   node tools/seed_firestore.mjs
   ```

## Desplegar reglas e índices de Firestore

Desde la raíz del proyecto:
```powershell
firebase deploy --only firestore:rules,firestore:indexes
```
