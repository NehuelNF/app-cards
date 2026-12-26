# Configuración de Suscripciones (RevenueCat + Google Play Billing)

La app ya está integrada con `purchases_flutter` (RevenueCat) sin login obligatorio (asociado al UID anónimo de Firebase y a la cuenta de Google Play del dispositivo).

## 1. En Google Play Console
1. Crea tu app en Google Play Console con el `applicationId` final.
2. En **Monetizar → Suscripciones**, crea tus 2 planes:
   - Plan anual (ej. `entre_dos_annual`)
   - Plan mensual (ej. `entre_dos_monthly`)
3. Agrega tu cuenta de Gmail en **Configuración → Pruebas de licencias** para hacer compras de prueba sin cargo real.

## 2. En RevenueCat (plan gratuito hasta $2,500/mes)
1. Crea un proyecto en https://app.revenuecat.com y agrega una app **Google Play**.
2. Crea un **Entitlement** llamado exactamente: `premium`
3. Crea un **Offering** (`default`) con dos paquetes:
   - `$rc_annual` → vinculado a `entre_dos_annual`
   - `$rc_monthly` → vinculado a `entre_dos_monthly`
4. Copia tu **Public Google API Key** (`goog_...`).

## 3. Sincronización automática con Firestore (`users/{uid}.isPremium`)
Para que las reglas de seguridad de `firestore.rules` desbloqueen automáticamente las 200 preguntas Premium (`isFree == false`) desde la nube al pagar:
- En Firebase Console (`entre-dos-d84ce`) → **Extensiones** → instala la extensión oficial **In-App Purchases with RevenueCat**, o configura el webhook de RevenueCat hacia una Cloud Function que actualice `users/{app_user_id}.isPremium = true/false`.

## 4. Ejecutar en Android con tu API Key
```powershell
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_TU_CLAVE_AQUI
```

> **Nota para pruebas en Chrome (Web):** En modo debug sin clave de Google Play, la app activa automáticamente el **Modo pruebas (Sandbox)** para que puedas probar el Paywall, el desbloqueo inmediato, el regreso automático al mazo bloqueado y la restauración de compras desde el navegador.
