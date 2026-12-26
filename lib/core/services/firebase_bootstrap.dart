import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../firebase_options.dart';

/// Indica si Firebase se inicializó correctamente en esta ejecución.
/// En tests de widgets permanece en `false` para correr 100% offline.
final firebaseReadyProvider = Provider<bool>((ref) => false);

/// Inicializa Firebase, configura Crashlytics (en Android producción),
/// habilita persistencia offline en Cloud Firestore e inicia sesión anónima.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<bool> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      // Crashlytics activo en dispositivos móviles (solo en modo release).
      if (!kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          !kDebugMode,
        );
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }

      // Persistencia offline para que la app funcione sin señal en citas.
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      // Sesión anónima invisible al abrir la app.
      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }

      final uid = auth.currentUser?.uid;
      if (uid != null) {
        await _ensureUserDocument(
          uid,
          isAnonymous: auth.currentUser!.isAnonymous,
        );
      }

      return true;
    } catch (error) {
      debugPrint('FirebaseBootstrap fallback local: $error');
      return false;
    }
  }

  static Future<void> _ensureUserDocument(
    String uid, {
    required bool isAnonymous,
  }) async {
    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
      final snapshot = await userRef.get();
      if (!snapshot.exists) {
        await userRef.set({
          'isAnonymous': isAnonymous,
          'isPremium': false,
          'freeQuestionsUsed': 0,
          'seenQuestionIds': <String>[],
          'favoriteQuestionIds': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      debugPrint('No se pudo inicializar users/$uid aún: $error');
    }
  }
}
