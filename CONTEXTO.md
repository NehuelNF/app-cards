# Contexto General del Proyecto

> **Estado:** Rediseño **Entre Dos** aplicado (Fases 0, 1 y 2 completas) — Listo para definir arquitectura de datos (sin BD / híbrida / Firebase) y avanzar a Fase 3  
> **Nombre del proyecto:** *Provisional:* **Entre Dos** (`entre dos.` — *Una pregunta. Mil conversaciones.*)  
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
| **Inicio de sesión** | **Diferido:** se solicita iniciar sesión al momento de realizar una suscripción/microtransacción (o si el usuario quiere respaldar su cuenta), vinculando el progreso anónimo previo. |
| **Modelo gratuito** | Permite probar la app hasta un **límite configurable de preguntas gratuitas** (valor tentativo inicial: `17`, editable desde backend sin actualizar la app). Al llegar al límite o tocar una categoría bloqueada, muestra el Paywall. |
| **Monetización** | **Suscripciones** para desbloquear todas las categorías y el catálogo completo de preguntas. |
| **Plataforma MVP** | Lanzamiento enfocado en **Android**; durante el desarrollo se habilita **Web (Chrome)** para previsualizar en el navegador sin usar emuladores. |
| **Estilo visual** | **Romanticismo contemporáneo, cálido, íntimo y nocturno** (juego de cartas físico elegante, según especificación *Entre Dos*). |

---

## 3. Identidad Visual y Experiencia de Usuario (UX/UI — Entre Dos)

La interfaz busca sentirse como un **juego de cartas físico elegante**, cálido, íntimo y nocturno, priorizando la conversación presencial y la lectura cómoda a 60–100 cm de distancia.

- **Paleta cromática:**
  - Ciruela noche (`#241D2B`) fondo principal, Vino profundo (`#623447`) tarjeta principal, Superficie secundaria (`#3D3042`) listas y ajustes.
  - Rosa vínculo (`#F3B9C2`) acciones principales (con texto ciruela), Marfil (`#FFF7F2`) texto principal, Texto secundario (`#D5BDCC`), Lavanda (`#B9A7DC`) acentos y Dorado Premium (`#E9C783`) suscripción y bloqueos.
- **Tipografía:**
  - `Fraunces` (Semibold, 29–33 sp) para las preguntas principales y marca `entre dos.`.
  - `Plus Jakarta Sans` para títulos, navegación y botones.
  - `Nunito Sans` para descripciones y metadatos.
- **Interacción y accesibilidad presencial:**
  - Tarjetas apiladas (3 niveles visibles), rotación máxima de 8°, sombra creciente al arrastrar y ambos sentidos avanzan.
  - Controles inferiores (`Anterior`, `Siguiente` destacado, `Mezclar` solo pendientes), objetivos táctiles mínimos de `48×48 dp`.
  - **Modo lectura tranquila** (desactiva animaciones y sonidos), **Modo mesa** (texto ampliado y menos distracciones), confirmación `+18` y respeto por `disableAnimations`.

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
- **Animaciones y UI:** `lottie`, `flutter_animate`, `google_fonts`.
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
│   ├── theme/           # Paleta cartoon, tipografías, estilos de botones/tarjetas
│   ├── services/        # Firebase, RevenueCat, audio, háptica
│   └── widgets/         # Botones cartoon 3D, badges, diálogos reutilizables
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

## 9. Decisiones Pendientes (A definir más adelante)

- [ ] **Nombre definitivo de la app**, logotipo y `applicationId` de Android (ej. `com.tuempresa.nombreapp`).
- [ ] **Regla final del límite gratuito:** definir el número definitivo (actualmente `17` como referencia) y confirmar si será un cupo global o por categoría.
- [ ] **Planes y precios de suscripción:** mensual, anual, posible periodo de prueba gratuita.
- [ ] **Catálogo de contenido:** redacción y curaduría final de las preguntas por categoría.
- [ ] **Assets visuales finales:** paquete definitivo de ilustraciones/Lotties y efectos de sonido.
