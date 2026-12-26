import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/categories/presentation/catalog_providers.dart';
import '../config/app_config.dart';
import 'firebase_bootstrap.dart';

enum SubscriptionPlanType { annual, monthly }

enum PurchaseOutcome { success, cancelled, unavailable, error }

class PurchaseActionResult {
  const PurchaseActionResult({
    required this.outcome,
    required this.message,
  });

  final PurchaseOutcome outcome;
  final String message;

  bool get isSuccess => outcome == PurchaseOutcome.success;
}

class SubscriptionPlanInfo {
  const SubscriptionPlanInfo({
    required this.type,
    required this.title,
    this.priceString,
    this.package,
  });

  final SubscriptionPlanType type;
  final String title;

  /// Precio real formateado por Google Play. `null` si aún no se cargó desde tienda
  /// (nunca se inventan precios ni descuentos).
  final String? priceString;
  final Package? package;
}

class SubscriptionState {
  const SubscriptionState({
    this.isPremium = false,
    this.isBusy = false,
    this.isStoreConfigured = false,
    this.isSandboxMode = false,
    this.plans = const [
      SubscriptionPlanInfo(
        type: SubscriptionPlanType.annual,
        title: 'Plan anual',
      ),
      SubscriptionPlanInfo(
        type: SubscriptionPlanType.monthly,
        title: 'Plan mensual',
      ),
    ],
    this.activePlanLabel,
    this.lastError,
  });

  final bool isPremium;
  final bool isBusy;
  final bool isStoreConfigured;
  final bool isSandboxMode;
  final List<SubscriptionPlanInfo> plans;
  final String? activePlanLabel;
  final String? lastError;

  SubscriptionPlanInfo planFor(SubscriptionPlanType type) {
    return plans.firstWhere(
      (p) => p.type == type,
      orElse: () => SubscriptionPlanInfo(
        type: type,
        title: type == SubscriptionPlanType.annual
            ? 'Plan anual'
            : 'Plan mensual',
      ),
    );
  }

  SubscriptionState copyWith({
    bool? isPremium,
    bool? isBusy,
    bool? isStoreConfigured,
    bool? isSandboxMode,
    List<SubscriptionPlanInfo>? plans,
    String? activePlanLabel,
    bool clearActivePlan = false,
    String? lastError,
    bool clearError = false,
  }) {
    return SubscriptionState(
      isPremium: isPremium ?? this.isPremium,
      isBusy: isBusy ?? this.isBusy,
      isStoreConfigured: isStoreConfigured ?? this.isStoreConfigured,
      isSandboxMode: isSandboxMode ?? this.isSandboxMode,
      plans: plans ?? this.plans,
      activePlanLabel:
          clearActivePlan ? null : (activePlanLabel ?? this.activePlanLabel),
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

/// Gestiona suscripciones vía RevenueCat (Google Play Billing en Android)
/// y ofrece un modo Sandbox (solo en debug/Chrome) para probar todo el flujo
/// de compra, desbloqueo y restauración sin dispositivo físico.
class SubscriptionNotifier extends Notifier<SubscriptionState> {
  static const _sandboxPremiumKey = 'debug_sandbox_premium';
  static const _sandboxPlanKey = 'debug_sandbox_plan';

  bool _listenerAttached = false;

  bool get _canUseRealAndroidStore =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      AppConfig.hasRevenueCatAndroidKey;

  @override
  SubscriptionState build() {
    Future.microtask(_initialize);
    return SubscriptionState(
      isSandboxMode: kDebugMode && !_canUseRealAndroidStore,
    );
  }

  Future<void> _initialize() async {
    if (_canUseRealAndroidStore) {
      await _initRevenueCat();
      return;
    }

    if (kDebugMode) {
      await _hydrateSandbox();
    }
  }

  Future<void> _initRevenueCat() async {
    try {
      String? appUserId;
      if (ref.read(firebaseReadyProvider)) {
        appUserId = FirebaseAuth.instance.currentUser?.uid;
      }

      final config = PurchasesConfiguration(AppConfig.revenueCatAndroidApiKey)
        ..appUserID = appUserId;

      if (!await Purchases.isConfigured) {
        await Purchases.configure(config);
      }

      if (!_listenerAttached) {
        _listenerAttached = true;
        Purchases.addCustomerInfoUpdateListener(_applyCustomerInfo);
      }

      final customerInfo = await Purchases.getCustomerInfo();
      _applyCustomerInfo(customerInfo);

      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      final annualPkg = current?.annual;
      final monthlyPkg = current?.monthly;

      state = state.copyWith(
        isStoreConfigured: true,
        isSandboxMode: false,
        plans: [
          SubscriptionPlanInfo(
            type: SubscriptionPlanType.annual,
            title: 'Plan anual',
            priceString: annualPkg?.storeProduct.priceString,
            package: annualPkg,
          ),
          SubscriptionPlanInfo(
            type: SubscriptionPlanType.monthly,
            title: 'Plan mensual',
            priceString: monthlyPkg?.storeProduct.priceString,
            package: monthlyPkg,
          ),
        ],
      );
    } catch (error) {
      debugPrint('RevenueCat init fallback: $error');
      state = state.copyWith(
        isStoreConfigured: false,
        isSandboxMode: kDebugMode,
      );
      if (kDebugMode) {
        await _hydrateSandbox();
      }
    }
  }

  void _applyCustomerInfo(CustomerInfo info) {
    final entitlement = info.entitlements.all[AppConfig.premiumEntitlementId];
    final active = entitlement?.isActive ?? false;
    state = state.copyWith(
      isPremium: active,
      activePlanLabel: active ? entitlement?.productIdentifier : null,
      clearActivePlan: !active,
    );
    ref.read(freeQuotaProvider.notifier).setPremiumFromStore(active);
  }

  Future<void> _hydrateSandbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final active = prefs.getBool(_sandboxPremiumKey) ?? false;
      final plan = prefs.getString(_sandboxPlanKey);
      state = state.copyWith(
        isPremium: active,
        isSandboxMode: true,
        activePlanLabel: active ? (plan ?? 'Sandbox') : null,
        clearActivePlan: !active,
      );
      if (active) {
        ref.read(freeQuotaProvider.notifier).setPremiumFromStore(true);
      }
    } catch (_) {
      // Mantiene estado en memoria en tests o sin almacenamiento local.
    }
  }

  /// Ejecuta la compra del plan elegido (Google Play Billing o Sandbox debug).
  Future<PurchaseActionResult> purchase(SubscriptionPlanType planType) async {
    if (state.isBusy) {
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.error,
        message: 'Ya hay una operación en curso.',
      );
    }

    state = state.copyWith(isBusy: true, clearError: true);

    try {
      if (state.isStoreConfigured) {
        final plan = state.planFor(planType);
        final package = plan.package;
        if (package == null) {
          state = state.copyWith(isBusy: false);
          return const PurchaseActionResult(
            outcome: PurchaseOutcome.unavailable,
            message:
                'No pudimos obtener este plan desde Google Play. Intenta de nuevo en unos momentos.',
          );
        }

        final result = await Purchases.purchase(
          PurchaseParams.package(package),
        );
        _applyCustomerInfo(result.customerInfo);
        state = state.copyWith(isBusy: false);

        if (state.isPremium) {
          return const PurchaseActionResult(
            outcome: PurchaseOutcome.success,
            message: '¡Entre Dos Premium activado! Todos los mazos están listos.',
          );
        }
        return const PurchaseActionResult(
          outcome: PurchaseOutcome.error,
          message: 'No se pudo confirmar la suscripción. Prueba restaurar compras.',
        );
      }

      if (state.isSandboxMode) {
        await Future<void>.delayed(const Duration(milliseconds: 220));
        final label = planType == SubscriptionPlanType.annual
            ? 'Plan anual (pruebas)'
            : 'Plan mensual (pruebas)';
        await _setSandboxPremium(true, planLabel: label);
        state = state.copyWith(isBusy: false);
        return const PurchaseActionResult(
          outcome: PurchaseOutcome.success,
          message: 'Modo pruebas: Entre Dos Premium activado.',
        );
      }

      state = state.copyWith(isBusy: false);
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.unavailable,
        message:
            'Las suscripciones solo están disponibles en Android a través de Google Play.',
      );
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      state = state.copyWith(isBusy: false);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return const PurchaseActionResult(
          outcome: PurchaseOutcome.cancelled,
          message: 'Compra cancelada. Pueden volver cuando quieran.',
        );
      }
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.error,
        message:
            'No pudimos completar la compra en Google Play. Verifiquen su conexión e intenten nuevamente.',
      );
    } catch (_) {
      state = state.copyWith(isBusy: false);
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.error,
        message: 'Ocurrió un error al procesar la suscripción.',
      );
    }
  }

  /// Restaura compras previas desde Google Play (o estado Sandbox en pruebas).
  Future<PurchaseActionResult> restorePurchases() async {
    if (state.isBusy) {
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.error,
        message: 'Ya hay una operación en curso.',
      );
    }

    state = state.copyWith(isBusy: true, clearError: true);

    try {
      if (state.isStoreConfigured) {
        final info = await Purchases.restorePurchases();
        _applyCustomerInfo(info);
        state = state.copyWith(isBusy: false);

        if (state.isPremium) {
          return const PurchaseActionResult(
            outcome: PurchaseOutcome.success,
            message: '¡Suscripción restaurada! Ya tienen acceso completo.',
          );
        }
        return const PurchaseActionResult(
          outcome: PurchaseOutcome.cancelled,
          message: 'No encontramos una suscripción activa en esta cuenta de Google Play.',
        );
      }

      if (state.isSandboxMode) {
        await _hydrateSandbox();
        state = state.copyWith(isBusy: false);
        if (state.isPremium) {
          return const PurchaseActionResult(
            outcome: PurchaseOutcome.success,
            message: 'Modo pruebas: suscripción restaurada.',
          );
        }
        return const PurchaseActionResult(
          outcome: PurchaseOutcome.cancelled,
          message: 'Modo pruebas: no hay una suscripción activa para restaurar.',
        );
      }

      state = state.copyWith(isBusy: false);
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.unavailable,
        message: 'La restauración está disponible en Android vía Google Play.',
      );
    } catch (_) {
      state = state.copyWith(isBusy: false);
      return const PurchaseActionResult(
        outcome: PurchaseOutcome.error,
        message: 'No pudimos restaurar las compras. Intenta de nuevo.',
      );
    }
  }

  /// Solo para pruebas en modo debug/Chrome: vuelve a estado Gratuito.
  Future<void> resetSandboxPremium() async {
    if (!state.isSandboxMode) return;
    await _setSandboxPremium(false);
  }

  Future<void> _setSandboxPremium(bool active, {String? planLabel}) async {
    state = state.copyWith(
      isPremium: active,
      activePlanLabel: active ? (planLabel ?? 'Pruebas') : null,
      clearActivePlan: !active,
    );
    ref.read(freeQuotaProvider.notifier).setPremiumFromStore(active);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sandboxPremiumKey, active);
      if (active && planLabel != null) {
        await prefs.setString(_sandboxPlanKey, planLabel);
      } else {
        await prefs.remove(_sandboxPlanKey);
      }
    } catch (_) {
      // Ignorar si almacenamiento local no está disponible.
    }
  }
}

final subscriptionProvider =
    NotifierProvider<SubscriptionNotifier, SubscriptionState>(
  SubscriptionNotifier.new,
);
