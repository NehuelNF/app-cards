import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/illustrations.dart';
import '../../../core/widgets/premium_badge.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.reason, this.categoryTitle});

  final String? reason;
  final String? categoryTitle;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _annual = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(analyticsServiceProvider).logPaywallOpened(
            reason: widget.reason,
            categoryTitle: widget.categoryTitle,
          );
    });
  }

  String get _headline {
    if (widget.reason == 'limit') return 'Ya usaron sus preguntas gratis';
    if (widget.reason == 'category' &&
        (widget.categoryTitle?.isNotEmpty ?? false)) {
      return 'Desbloqueen ${widget.categoryTitle} y sigan descubriéndose';
    }
    return 'Una pregunta más antes de dormir';
  }

  void _close({bool unlocked = false}) {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(unlocked);
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _subscribe() async {
    final plan =
        _annual ? SubscriptionPlanType.annual : SubscriptionPlanType.monthly;
    final result = await ref.read(subscriptionProvider.notifier).purchase(plan);
    if (!mounted) return;

    ref.read(analyticsServiceProvider).logPurchaseOutcome(
          plan: plan.name,
          outcome: result.outcome.name,
        );
    _info(result.message);
    if (result.isSuccess) {
      _close(unlocked: true);
    }
  }

  Future<void> _restore() async {
    final result =
        await ref.read(subscriptionProvider.notifier).restorePurchases();
    if (!mounted) return;

    _info(result.message);
    if (result.isSuccess) {
      _close(unlocked: true);
    }
  }

  void _info(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sub = ref.watch(subscriptionProvider);
    final annualPlan = sub.planFor(SubscriptionPlanType.annual);
    final monthlyPlan = sub.planFor(SubscriptionPlanType.monthly);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 570),
          child: SingleChildScrollView(
            child: Stack(
              children: [
                const Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  height: 260,
                  child: NightScene(),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: PremiumBadge(label: 'Entre Dos Premium'),
                            ),
                            const SizedBox(width: 12),
                            AppIconButton(
                              icon: Icons.close_rounded,
                              tooltip: 'Cerrar',
                              onPressed: sub.isBusy ? null : () => _close(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 116),
                        Text(
                          sub.isPremium
                              ? 'Ya tienen Entre Dos Premium'
                              : _headline,
                          style: AppTheme.display(31).copyWith(
                            shadows: const [
                              Shadow(color: AppColors.night, blurRadius: 14),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (final benefit in const [
                          (
                            Icons.lock_open_rounded,
                            'Todos los mazos desbloqueados',
                          ),
                          (Icons.all_inclusive_rounded, 'Preguntas sin límite'),
                          (
                            Icons.auto_awesome_outlined,
                            'Acceso a las nuevas colecciones',
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Icon(
                                  benefit.$1,
                                  color: AppColors.gold,
                                  size: 21,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    benefit.$2,
                                    style: text.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),
                        if (sub.isPremium) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.gold,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Suscripción activa',
                                  style: text.titleMedium!.copyWith(
                                    color: AppColors.gold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  sub.activePlanLabel ??
                                      'Acceso completo a todas las categorías y preguntas.',
                                  style: text.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          AppPrimaryButton(
                            label: 'Seguir conversando',
                            color: AppColors.gold,
                            onPressed: () => _close(unlocked: true),
                          ),
                        ] else ...[
                          _Plan(
                            label: annualPlan.title,
                            price: annualPlan.priceString,
                            selected: _annual,
                            onTap: sub.isBusy
                                ? null
                                : () => setState(() => _annual = true),
                          ),
                          const SizedBox(height: 10),
                          _Plan(
                            label: monthlyPlan.title,
                            price: monthlyPlan.priceString,
                            selected: !_annual,
                            onTap: sub.isBusy
                                ? null
                                : () => setState(() => _annual = false),
                          ),
                          const SizedBox(height: 20),
                          AppPrimaryButton(
                            label: sub.isBusy
                                ? 'Procesando...'
                                : 'Desbloquear Premium',
                            color: AppColors.gold,
                            onPressed: sub.isBusy ? null : _subscribe,
                          ),
                          if (sub.isSandboxMode) ...[
                            const SizedBox(height: 10),
                            Center(
                              child: Text(
                                'Modo pruebas: simula el desbloqueo sin cobro real.',
                                textAlign: TextAlign.center,
                                style: text.bodyMedium!.copyWith(
                                  fontSize: 12,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 16),
                        Text(
                          'Google Play mostrará el precio antes de confirmar la compra. El plan se renueva automáticamente y pueden cancelarlo en cualquier momento.',
                          textAlign: TextAlign.center,
                          style: text.bodyMedium!.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              AppTertiaryButton(
                                label: 'Restaurar compras',
                                onPressed: sub.isBusy ? null : _restore,
                              ),
                              AppTertiaryButton(
                                label: 'Términos de uso',
                                onPressed: () => _info(
                                  'Los términos de uso estarán disponibles antes del lanzamiento.',
                                ),
                              ),
                              AppTertiaryButton(
                                label: 'Privacidad',
                                onPressed: () => _info(
                                  'La política de privacidad estará disponible antes del lanzamiento.',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({
    required this.label,
    required this.selected,
    required this.onTap,
    this.price,
  });

  final String label;
  final String? price;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: selected ? const Color(0xFF352B36) : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: selected ? AppColors.gold : AppColors.line,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (price != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            price!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppColors.gold),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? AppColors.gold : AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
