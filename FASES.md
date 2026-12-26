# Plan de Fases y Seguimiento del Proyecto

Documento vivo para planificar, ejecutar y monitorear el avance de la aplicación de preguntas para parejas (Flutter + Firebase, Android).

**Leyenda de estados:**
- `⏳ Pendiente` — Aún no iniciada
- `🚧 En progreso` — Trabajando actualmente en esta fase
- `✅ Completada` — Todos los objetivos y entregables verificados
- `⏸️ Pausada` — Detenida temporalmente por dependencia o decisión

---

## Resumen General de Progreso

| Fase | Nombre | Estado | Progreso | Entregable Principal |
| :--- | :--- | :--- | :---: | :--- |
| **Fase 0** | Definición y Preparación del Entorno | ✅ Completada | 100% | Documentación + Flutter instalado + Proyecto base corriendo en navegador |
| **Fase 1** | Diseño Visual (**Entre Dos**) y Prototipo Navegable | ✅ Completada | 100% | UI nocturna/íntima completa navegable con datos de prueba |
| **Fase 2** | Experiencia Core: Mazo Deslizable y Animaciones | ✅ Completada | 100% | Swipe fluido, animaciones, favoritas y háptica funcionando |
| **Fase 3** | Integración con Firebase (Firestore + Offline + Auth Anónima) | ✅ Completada | 100% | Datos reales desde nube, modo offline y carga masiva de preguntas |
| **Fase 4** | Límite Gratuito, Paywall y Suscripciones (Sin Login) | ✅ Completada | 100% | Paywall, recuperación de flujo, RevenueCat listo para Android y Sandbox en Chrome |
| **Fase 5** | Branding Final, Contenido Completo y QA | ✅ Completada | 100% | Nombre/ícono final (`Entre Dos`), 500 preguntas, Analytics/Crashlytics y QA web/tests |
| **Fase 6** | Publicación en Google Play Store | ⏳ Pendiente | 0% | Release `.aab` firmado, pruebas cerradas y salida a producción |

---

## Detalle por Fases

### Fase 0: Definición y Preparación del Entorno
**Objetivo:** Dejar lista la documentación de contexto, validar el entorno de desarrollo Flutter/Android y crear la estructura base del proyecto.

**Tareas:**
- [x] Definir visión, funcionalidades, stack y modelo de datos (`CONTEXTO.md`).
- [x] Definir plan de trabajo por fases y seguimiento (`FASES.md`).
- [x] Verificar entorno local (`flutter`, Git, Chrome, Firebase CLI).
- [x] Instalar Flutter SDK (`3.50.4` stable) dentro del proyecto (`flutter_sdk/`) y agregarlo al `PATH` de usuario.
- [x] Crear proyecto base de Flutter con soporte para Android y Web (`--platforms=android,web`) para previsualizar en navegador sin emuladores.
- [x] Configurar estructura de carpetas *feature-first*, paquetes iniciales (`flutter_riverpod`, `go_router`, `google_fonts`, `shared_preferences`) y reglas de linter.
- [x] Inicializar repositorio Git, `.gitignore` (excluyendo `flutter_sdk/`) y subir a GitHub (`NehuelNF/app-cards`).

**Qué se espera al terminar:**
- Proyecto Flutter creado, estructurado limpiamente y ejecutándose en Chrome (navegador) sin errores, listo para compilar en Android más adelante.

---

### Fase 1: Diseño visual de Entre Dos y prototipo navegable
**Objetivo:** Construir la identidad visual nocturna de Entre Dos y todas las pantallas principales conectadas entre sí usando datos locales de prueba (*mock data*).

**Tareas:**
- [x] Definir en `AppTheme` y `AppColors` los colores de cada mazo y las tipografías locales Fraunces y DM Sans.
- [x] Compartir componentes de navegación, botones e ilustraciones entre las pantallas del juego.
- [x] Configurar navegación con `go_router` (Splash, Home, Mazo de preguntas, Favoritas, Paywall, Ajustes).
- [x] Implementar pantalla de **Home (Categorías)** con categorías abiertas y bloqueadas visualmente.
- [x] Implementar pantalla de **Ajustes** (estructura base + toggles de sonido y vibración con `shared_preferences`).
- [x] Crear repositorio *mock* con categorías y preguntas de ejemplo para probar la experiencia rápido.

**Qué se espera al terminar:**
- Los jugadores pueden elegir un mazo y recorrer la app desde el móvil o una pantalla amplia.

---

### Fase 2: Experiencia Core — Mazo Deslizable y Animaciones
**Objetivo:** Pulir el corazón de la app: deslizar preguntas con fluidez, sensaciones táctiles y animaciones que la hagan memorable.

**Tareas:**
- [x] Implementar mazo de tarjetas deslizables con `flutter_card_swiper` (inclinación, gestos izquierda/derecha suaves, tarjetas apiladas detrás y sello dinámico al arrastrar).
- [x] Agregar barra de acciones del mazo: **Volver** (deshacer swipe), **Favorita** (corazón animado), **Mezclar** (shuffle).
- [x] Agregar feedback háptico (`HapticFeedback`) y efectos de sonido locales (`.wav` con `audioplayers`) respetando Ajustes.
- [x] Integrar animaciones **Lottie** locales (`heart_pulse.json`, `heart_burst.json`, `celebration_stars.json`) en Splash, Favoritas y Fin de mazo.
- [x] Implementar pantalla de **Fin de mazo** (mezclar y jugar de nuevo, repetir en orden o volver a categorías).
- [x] Implementar pantalla de **Favoritas** persistida en `SharedPreferences` con opción de ver, quitar o deslizar como mazo propio.

**Qué se espera al terminar:**
- Una pareja ya puede usar la app en una cita con los datos de ejemplo y disfrutar una experiencia fluida, animada y divertida.

---

### Fase 3: Integración con Firebase (Firestore + Offline + Auth Anónima)
**Objetivo:** Conectar la app a la nube para gestionar categorías, preguntas y progreso en tiempo real, manteniendo funcionamiento sin internet.

**Tareas:**
- [x] Crear y configurar proyecto en Firebase Console (`entre-dos-d84ce`) para Android y Web (`flutterfire configure`).
- [x] Implementar **Firebase Anonymous Auth** automático al iniciar la app (`FirebaseBootstrap`, invisible para el usuario).
- [x] Configurar persistencia offline de Cloud Firestore (`persistenceEnabled: true`, caché ilimitada).
- [x] Conectar lectura de `config/app`, `categories` y `questions` desde Firestore (`FirestoreCatalogRepository` con respaldo local).
- [x] Sincronizar `users/{uid}` en Firestore (preguntas vistas, favoritas, contador `freeQuestionsUsed`) mediante `UserProgressRepository`.
- [x] Crear catálogo maestro (`tools/catalog_seed.json`), script de carga masiva (`tools/seed_firestore.mjs`) y reglas de seguridad (`firestore.rules` + `firestore.indexes.json`).

**Qué se espera al terminar:**
- App 100% conectada a Firebase, funcionando incluso en modo avión (offline) tras la primera carga, y lista para recibir nuevas preguntas sin recompilar.

---

### Fase 4: Límite Gratuito, Paywall y Suscripciones (Sin Login)
**Objetivo:** Implementar el modelo de monetización completo sin fricción de registro (sesión anónima + compras directas con Google Play / RevenueCat) y protección de contenido premium.

**Tareas:**
- [x] Implementar lógica del límite gratuito leyendo `freeQuestionsLimit` desde `config/app` (inicialmente `17`, ajustable en cualquier momento).
- [x] Mostrar indicador visual del cupo gratuito restante, disparar el **Paywall** contextual al llegar al límite o tocar una categoría bloqueada y **recuperar automáticamente el flujo** tras desbloquear.
- [x] Conectar pantalla de **Paywall** con estados de carga, cancelación, error, precios reales de tienda (sin inventar precios) y botón funcional de **Restaurar compras** (también en Ajustes).
- [x] Decisión de producto confirmada: **sin login obligatorio** (solo sesión anónima de Firebase + suscripción vinculada directamente a Google Play).
- [x] Integrar SDK de **RevenueCat** (`purchases_flutter` v12) en `SubscriptionNotifier` listo para Android (`--dart-define=REVENUECAT_ANDROID_API_KEY=...`) + **Modo pruebas (Sandbox)** en debug/Chrome y guía de conexión en `tools/REVENUECAT_SETUP.md`.
- [x] Mantener reglas de seguridad `firestore.rules` desplegadas (bloqueando lectura de `isFree == false` sin `isPremium == true`) y sincronización automática del catálogo al pasar a Premium.
- [x] Verificar flujo completo con test end-to-end: categoría bloqueada `+18` → Paywall → compra de prueba → confirmación `+18` → apertura directa del mazo → estado `Plan Premium` y reinicio en Ajustes.

**Qué se espera al terminar:**
- Flujo completo de monetización probado en Chrome (Sandbox) y listo para conectar con la API Key de RevenueCat y Google Play Console al pasar a Android físico.

---

### Fase 5: Branding Final, Contenido Completo y QA
**Objetivo:** Cerrar identidad definitiva de la marca, cargar el contenido real y asegurar calidad en distintos dispositivos Android.

**Tareas:**
- [x] Definir **nombre definitivo** (`Entre Dos`), `applicationId` final (`com.entredos.app`) y actualizar Android + Firebase (`flutterfire configure`).
- [x] Diseñar e integrar ícono adaptativo minimalista de Android/Web (`flutter_launcher_icons`) y splash nativo (`flutter_native_splash` para Android 12+ y Web).
- [x] Definir el valor final del límite gratuito (`freeQuestionsLimit: 15`, modalidad global) en app y Firestore `config/app`.
- [x] Redactar, revisar y cargar el catálogo completo de **500 preguntas** (100 por categoría + 500 en Modo mixto) en Firestore.
- [x] Activar **Firebase Analytics** (`AnalyticsService`: `category_opened`, `question_viewed`, `favorite_toggled`, `deck_completed`, `paywall_opened`, `subscription_attempt`) y **Firebase Crashlytics** (producción Android).
- [x] Ejecutar batería de pruebas QA automatizadas (`flutter analyze`, 6/6 tests cubriendo `320×568`, `1280×720`, texto `1.6x`, modos mesa/lectura tranquila, desbloqueo `+18` y `flutter build web`). *(Validación final en celular Android físico se hará al instalar Android SDK en Fase 6).*

**Qué se espera al terminar:**
- Versión *Release Candidate* pulida, estable y con contenido real lista para tienda.

---

### Fase 6: Publicación en Google Play Store
**Objetivo:** Preparar los requisitos legales, técnicos y comerciales para lanzar la app en Google Play.

**Tareas:**
- [ ] Configurar ficha de la tienda (título, descripción, capturas de pantalla llamativas, gráfico de funciones y clasificación de contenido).
- [ ] Publicar Política de Privacidad y Términos de Uso (obligatorios para login y suscripciones) + completar formulario de Seguridad de Datos de Google Play.
- [ ] Configurar firma de lanzamiento (*upload keystore*) y generar Android App Bundle (`.aab`) en modo release.
- [ ] Subir a pista de **Pruebas Internas / Cerradas** (requerido por Google Play para cuentas nuevas) y validar pagos reales/de prueba.
- [ ] Enviar a revisión y lanzar a **Producción**.

**Qué se espera al terminar:**
- Aplicación publicada y disponible para descargar y suscribirse en Google Play Store.

---

## Bitácora de Avances

| Fecha | Fase | Resumen de lo realizado |
| :--- | :--- | :--- |
| 2026-12-23 | Fase 0 | Definición inicial del producto, decisiones clave, creación de `CONTEXTO.md` y `FASES.md`. |
| 2026-12-24 | Fase 0 | Verificación de entorno e instalación de Flutter SDK `3.50.4` (stable) en `flutter_sdk/` + configuración de `PATH`. Chrome y Edge detectados para desarrollo web. |
| 2026-12-24 | Fase 0 | Repositorio subido a GitHub (`app-cards`), proyecto base Flutter (`android,web`) creado, estructura *feature-first* + Riverpod/GoRouter/GoogleFonts/SharedPreferences configurados, `flutter analyze`, `flutter test` y `flutter build web` verificados sin errores. **Fase 0 completada.** |
| 2026-12-24 | Fase 1 | Sistema de diseño cartoon/romántico, widgets 3D reutilizables, marco móvil para preview en Chrome, catálogo mock (6 categorías, 24 preguntas), navegación completa (`Splash`, `Home`, `Deck`, `Favoritas`, `Paywall`, `Ajustes` con `SharedPreferences`) y pruebas pasando. **Fase 1 completada.** |
| 2026-12-24 | Fase 2 | `CardSwiper` físico izquierda/derecha con sello al arrastrar, deshacer/mezclar, `FeedbackService` (háptica + 3 sonidos `.wav`), 3 animaciones Lottie locales (`heart_pulse`, `heart_burst`, `celebration_stars`), favoritas persistidas con modo mazo deslizable, tests y build web OK. **Fase 2 completada.** |
| 2026-12-24 | Rediseño UI/UX | Rediseño integral aplicado según especificación **Entre Dos**: paleta nocturna (`#241D2B`, `#623447`, `#F3B9C2`, `#FFF7F2`, `#E9C783`), tipografías `Fraunces` + `Plus Jakarta Sans` + `Nunito Sans`, logotipo entrelazado, 7 pantallas renovadas, *Modo lectura tranquila*, *Modo mesa*, *Deshacer* al quitar favoritas, confirmación `+18` y conteos reales. |
| 2026-12-24 | Fase 3 | Proyecto Firebase `entre-dos-d84ce` vinculado (`android,web`), instalados `firebase_core`, `cloud_firestore` y `firebase_auth`, implementado `FirebaseBootstrap` (Auth anónima + persistencia offline), `FirestoreCatalogRepository`, `UserProgressRepository`, `firestore.rules`, `firestore.indexes.json` y script de carga masiva (`tools/seed_firestore.mjs` + `tools/catalog_seed.json`). Analyze, 5/5 tests y build web verificados. **Fase 3 completada.** |
| 2026-12-26 | Fase 4 | Integrado `purchases_flutter` v12 (`SubscriptionNotifier` listo para RevenueCat/Google Play sin login obligatorio + modo Sandbox en debug/Chrome), Paywall con recuperación automática del mazo bloqueado, Restaurar compras en Paywall y Ajustes, barra de progreso continua en mazos de 100/500 preguntas, 500 preguntas en Firestore, guía `tools/REVENUECAT_SETUP.md`, 6/6 tests y build web OK. **Fase 4 completada.** |
| 2026-12-26 | Fase 5 | Branding final aplicado (`Entre Dos`, `com.entredos.app` registrado en Firebase), cupo gratuito definitivo ajustado a `15` en código y Firestore `config/app`, ícono adaptativo minimalista (`assets/images/app_icon.png`) + `flutter_launcher_icons` + `flutter_native_splash` generados, **Firebase Analytics** (`AnalyticsService`) y **Firebase Crashlytics** integrados, `flutter analyze` (0), 6/6 tests y `flutter build web` OK. **Fase 5 completada.** |
| 2026-12-24 | Diseño ilustrado | Nueva [portada y cartas](docs/entre-dos.png), seis ilustraciones de mazos, iconos de Android y web, fuentes locales y navegación adaptada al ancho disponible. Se añadió la opción de elegir un mazo al azar. |
