# Contexto General del Proyecto

> **Estado:** Fase 5 completada (Branding final `Entre Dos` / `com.entredos.app`, cupo `15`, 500 preguntas en Firestore, ícono minimalista, splash nativo, Analytics y Crashlytics) — Listo para Fase 6 (Publicación en Google Play Store)  
> **Nombre del proyecto:** **Entre Dos** (`entre dos.` — `com.entredos.app` — *Una pregunta. Mil conversaciones.*)  
> **Plataforma inicial:** Android (MVP enfocado exclusivamente en Android)  
> **Stack principal:** Flutter + Firebase + RevenueCat

---

## 1. Visión y Propuesta de Valor

Aplicación móvil diseñada para **parejas en encuentros presenciales**. La app muestra preguntas organizadas por categorías en formato de **tarjetas deslizables**: la pareja conversa y responde en la vida real, y al terminar desliza la tarjeta hacia un lado para pasar a la siguiente pregunta.

El objetivo es ofrecer una experiencia **sin fricción**, visualmente divertida, cálida y romántica, que invite a conversar, reír y conectar más profundamente, con un modelo **freemium** basado en suscripciones.

---

## 2. Decisiones de Producto Confirmadas

| Aspecto | Decisión |
| :--- | :--- |
| **Dinámica principal** | Ver pregunta en pantalla → responder en la vida real → deslizar tarjeta para la siguiente. |
| **Origen del contenido** | 100% precargado y curado por el equipo en Firebase. Los usuarios **no** crean preguntas propias. |
| **Acceso inicial** | **Sin registro obligatorio** al abrir la app (fricción cero mediante sesión anónima en segundo plano). |
| **Inicio de sesión** | **Sin login obligatorio:** sesión anónima automática de Firebase y suscripción gestionada directamente por Google Play / RevenueCat (cero fricción). |
| **Modelo gratuito** | Permite probar la app hasta **15 preguntas gratuitas globales** (valor definitivo publicado en Firestore `config/app`, editable en vivo sin actualizar la app). Al llegar al límite o tocar una categoría bloqueada, muestra el Paywall. |
| **Monetización** | **Suscripciones** para desbloquear todas las categorías y el catálogo completo de preguntas. |
| **Plataforma MVP** | Lanzamiento enfocado en **Android**; durante el desarrollo se habilita **Web (Chrome)** para previsualizar en el navegador sin usar emuladores. |
| **Estilo visual** | **Romanticismo contemporáneo, cálido, íntimo y nocturno** (juego de cartas físico elegante, según especificación *Entre Dos*). |

---

## 3. Identidad Visual y Experiencia de Usuario (UX/UI — Entre Dos)

Entre Dos recrea una cita al anochecer. La [vista previa móvil](docs/entre-dos.png) muestra el inicio y una pregunta. Las [ilustraciones](docs/ilustraciones.md) y las tipografías se incluyen en la app.

- El fondo azul noche (`#101022`) combina con texto marfil (`#FFF8F1`), acciones en rosa coral (`#FFA49F`) y acentos dorados (`#FFD48D`) para Premium.
- Fraunces identifica la marca, los encabezados y las preguntas. DM Sans se usa en controles, títulos de mazos y descripciones. Los archivos y sus licencias están en `assets/fonts/`.
- En el móvil, la barra inferior da acceso a Inicio, Favoritas y Ajustes. En pantallas amplias la navegación pasa a la cabecera. El botón **Mazo al azar** elige entre los mazos disponibles y respeta el cupo.
- Cada mazo conserva su ilustración y su color en el inicio, las preguntas y las favoritas. Las tarjetas se apilan en tres niveles, giran hasta 8° y avanzan al deslizar en cualquier dirección horizontal.
- El modo mesa amplía las preguntas y oculta la ilustración. El modo lectura tranquila elimina el movimiento del mazo y los sonidos. Se mantienen los controles Anterior, Siguiente y Mezclar, los objetivos táctiles de al menos 48 dp y la confirmación de edad.

---

## 4. Flujo Principal de la Aplicación

1. **Splash animado:** Inicialización de Firebase, sesión anónima automática y carga de configuración/categorías (con soporte offline).
2. **Inicio (Home / Categorías):**
   - Visualización de categorías disponibles (gratuitas) y categorías bloqueadas (premium con candado/insignia).
   - Indicador claro del cupo gratuito restante (si el usuario no es premium).
   - Acceso rápido a **Favoritas**, **Ajustes** y botón de **Hazte Premium**.
3. **Mazo de Preguntas (Juego / Swipe):**
   - Pila de tarjetas deslizables izquierda/derecha.
   - Controles inferiores: **Volver** (deshacer último swipe), **Favorita** (guardar/quitar), **Mezclar** (shuffle).
   - Al alcanzar el límite de preguntas gratuitas, se muestra el **Paywall**.
   - Al terminar todas las preguntas de una categoría, pantalla de cierre con animación y opción de reiniciar o elegir otra categoría.
4. **Paywall (Suscripción):**
   - Muestra los beneficios de desbloquear todas las categorías y preguntas con diseño animado y atractivo.
   - Planes de suscripción (ej. Mensual / Anual) y botón de *Restaurar compras*.
   - Si el usuario aún es anónimo al intentar suscribirse, primero pasa por el **Modal de Login** (Google Sign-In / Email) para vincular su cuenta.
5. **Favoritas:** Lista de preguntas guardadas por la pareja para volver a ellas cuando quieran.
6. **Ajustes:** Estado de la cuenta y suscripción, restaurar compras, toggle de sonidos/vibración, política de privacidad y términos.

---

## 5. Categorías Iniciales Propuestas (Borrador)

Las categorías se gestionarán dinámicamente desde Firestore, por lo que podrán agregarse, reordenarse o editarse en cualquier momento:

1. **Rompehielos / Divertidas** — Ligeras, curiosas y para reírse juntos.
2. **Conexión Profunda** — Valores, emociones, sueños y conversaciones significativas.
3. **Románticas y Recuerdos** — Nostalgia, detalles y lo que los enamoró.
4. **Futuro y Metas** — Viajes, proyectos, convivencia y visión compartida.
5. **Picantes / Intimidad** — Preguntas atrevidas para subir la temperatura (premium).
6. **Modo Mixto** — Mezcla aleatoria de preguntas entre categorías desbloqueadas.

---

## 6. Stack Tecnológico

### Frontend (Flutter - Android / Preview Web)
- **Framework:** Flutter `3.50.4` (Dart `3.14.4`, `package:material_ui/material_ui.dart`).
- **Gestión de estado:** `flutter_riverpod` (limpio, escalable y testeable).
- **Navegación:** `go_router`.
- **Tarjetas deslizables:** `flutter_card_swiper`.
- **Animaciones y UI:** `lottie`, animaciones de Flutter y fuentes locales.
- **Almacenamiento local ligero:** `shared_preferences` (preferencias de sonido/vibración y flags locales).

### Backend y Servicios (Firebase + Pagos)
- **Cloud Firestore:** Base de datos de categorías, preguntas, configuración remota y perfiles de usuario. Persistencia **offline** habilitada por defecto (ideal para citas sin conexión).
- **Firebase Authentication:**
  - `signInAnonymously()` al primer inicio.
  - `GoogleAuthProvider` (Google Sign-In) + vinculación de cuenta (`linkWithCredential`) al suscribirse o registrarse.
- **RevenueCat (`purchases_flutter`):** Gestión de suscripciones sobre Google Play Billing (validación de recibos, renovaciones, pruebas gratuitas, restauración y sincronización de estado premium).
- **Firebase Analytics & Crashlytics:** Seguimiento de uso (ej. conversión del paywall, categorías más usadas) y monitoreo de errores en producción.

---

## 7. Estructura de Carpetas Propuesta (Feature-First)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/          # Constantes, env, configuración remota
│   ├── router/          # Configuración de go_router
│   ├── theme/           # Paleta nocturna, tipografías, estilos de botones/tarjetas
│   ├── services/        # Firebase, RevenueCat, audio, háptica
│   └── widgets/         # Navegación, ilustraciones, botones e insignias
└── features/
    ├── splash/          # Carga inicial y bootstrap de sesión
    ├── auth/            # Auth anónima, Google Sign-In y vinculación de cuentas
    ├── categories/      # Home, tarjetas de categorías y progreso gratuito
    ├── deck/            # Mazo deslizable, lógica de swipe y fin de mazo
    ├── favorites/       # Preguntas favoritas guardadas
    ├── paywall/         # Pantalla de suscripción y lógica de desbloqueo
    └── settings/        # Cuenta, restaurar compras, sonido/vibración
```

---

## 8. Modelo de Datos en Cloud Firestore

### `config/app` (Documento de configuración global)
Permite ajustar reglas de negocio sin publicar una nueva versión en Google Play:
```json
{
  "freeQuestionsLimit": 17,
  "freeLimitMode": "global",
  "minSupportedVersion": "1.0.0"
}
```

### `categories/{categoryId}`
```json
{
  "title": "Conexión Profunda",
  "subtitle": "Preguntas para conocerse de verdad",
  "colorHex": "#FF6B8B",
  "accentColorHex": "#D94868",
  "animationAsset": "assets/lottie/heart_deep.json",
  "order": 2,
  "isPremium": false,
  "questionCount": 40,
  "active": true
}
```

### `questions/{questionId}`
```json
{
  "categoryId": "conexion_profunda",
  "text": "¿Cuál es un recuerdo conmigo que siempre te saca una sonrisa?",
  "isFree": true,
  "order": 1,
  "active": true,
  "createdAt": "Timestamp"
}
```

### `users/{uid}`
```json
{
  "isAnonymous": true,
  "email": null,
  "isPremium": false,
  "freeQuestionsUsed": 0,
  "seenQuestionIds": [],
  "favoriteQuestionIds": [],
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

> **Seguridad en Firestore:** Las reglas de seguridad restringirán la lectura de documentos en `questions` con `isFree == false` únicamente a usuarios autenticados cuyo estado `isPremium == true` (actualizado desde servidor/webhook de RevenueCat o Cloud Functions), evitando que las preguntas pagas puedan extraerse desde el cliente.

---

## 9. Decisiones Pendientes (Para Fase 6 — Publicación)

- [x] **Nombre definitivo de la app**, logotipo minimalista y `applicationId` de Android (`Entre Dos` / `com.entredos.app`).
- [x] **Regla final del límite gratuito:** `15` preguntas gratis globales (configurable remotamente en `config/app`).
- [x] **Catálogo de contenido:** 500 preguntas cargadas en Firestore (100 por categoría + 500 en Modo mixto).
- [ ] **Planes y precios de suscripción:** definir precios reales de Plan anual y Plan mensual en Google Play Console + conectar API Key de RevenueCat.
- [ ] **Política de privacidad y Términos públicos:** publicar URL pública requerida por Google Play Console.
- [ ] **Instalación de Android SDK + firma release (`.aab`):** generar y probar la build final en Android físico y subir a Google Play Console.
