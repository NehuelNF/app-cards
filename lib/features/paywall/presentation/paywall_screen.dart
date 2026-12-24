import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/entre_dos_logo.dart';
import '../../../core/widgets/premium_badge.dart';

/// 4.6 Paywall / Suscripción de Entre Dos.
/// No inventa precios ni descuentos: reserva la visualización para Google Play Billing.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    this.reason,
    this.categoryTitle,
  });

  final String? reason;
  final String? categoryTitle;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _annualSelected = true;

  String get _headline {
    if (widget.reason == 'limit') {
      return 'Ya disfrutaron sus preguntas gratis. Sigan conversando sin límites';
    }
    if (widget.reason == 'category' &&
        widget.categoryTitle != null &&
        widget.categoryTitle!.isNotEmpty) {
      return 'Desbloqueen ${widget.categoryTitle} y sigan descubriéndose';
    }
    return 'Que las conversaciones no tengan límites';
  }

  String get _subtitle {
    return 'Accedan a todas las categorías y a cada nueva colección para sus momentos juntos.';
  }

  void _onSubscribePressed() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.secondarySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.subtleOutline),
        ),
        title: Text(
          'Suscripción vía Google Play',
          style: Theme.of(ctx).textTheme.titleLarge,
        ),
        content: Text(
          'Plan seleccionado: ${_annualSelected ? "Anual" : "Mensual"}.\n\n'
          'Los precios reales, el cobro y la restauración se conectarán con Google Play Billing en la etapa de monetización.',
          style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                color: AppColors.secondaryText,
              ),
        ),
        actions: [
          AppPrimaryButton(
            label: 'Entendido',
            expand: false,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  void _showInfoMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.plumNight,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.7),
            radius: 1.0,
            colors: [
              Color(0x55623447),
              AppColors.plumNight,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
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
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                const EntreDosLogo(
                  size: 76,
                  primaryColor: AppColors.premiumGold,
                  secondaryColor: AppColors.bondPink,
                ),
                const SizedBox(height: 20),

                Text(
                  _headline,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  _subtitle,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Beneficios
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.subtleOutline,
                      width: 1,
                    ),
                  ),
                  child: const Column(
                    children: [
                      _BenefitItem(
                        icon: Icons.lock_open_rounded,
                        text: 'Todas las categorías desbloqueadas',
                      ),
                      SizedBox(height: 14),
                      _BenefitItem(
                        icon: Icons.all_inclusive_rounded,
                        text: 'Preguntas ilimitadas sin cupo gratuito',
                      ),
                      SizedBox(height: 14),
                      _BenefitItem(
                        icon: Icons.auto_awesome_outlined,
                        text: 'Acceso a nuevas colecciones de preguntas',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Selector de planes (Anual destacado y Mensual)
                _PlanOptionTile(
                  title: 'Plan anual',
                  subtitle: 'Facturación anual • Precio según Google Play',
                  highlightLabel: 'Recomendado',
                  selected: _annualSelected,
                  onTap: () => setState(() => _annualSelected = true),
                ),
                const SizedBox(height: 12),
                _PlanOptionTile(
                  title: 'Plan mensual',
                  subtitle: 'Facturación mensual • Precio según Google Play',
                  selected: !_annualSelected,
                  onTap: () => setState(() => _annualSelected = false),
                ),
                const SizedBox(height: 24),

                // CTA principal
                AppPrimaryButton(
                  label: 'Desbloquear Premium',
                  backgroundColor: AppColors.bondPink,
                  foregroundColor: AppColors.plumNight,
                  onPressed: _onSubscribePressed,
                ),
                const SizedBox(height: 14),

                // Transparencia de renovación automática
                Text(
                  'La suscripción se renueva automáticamente al finalizar cada período. Pueden cancelar en cualquier momento desde Google Play.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: AppColors.secondaryText.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),

                // Enlaces legales y restauración
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4,
                  children: [
                    AppTertiaryButton(
                      label: 'Restaurar compras',
                      color: AppColors.ivory,
                      onPressed: () => _showInfoMessage(
                        'La restauración de compras se conectará con Google Play Billing.',
                      ),
                    ),
                    AppTertiaryButton(
                      label: 'Términos de uso',
                      onPressed: () => _showInfoMessage(
                        'Los términos de uso estarán disponibles antes del lanzamiento.',
                      ),
                    ),
                    AppTertiaryButton(
                      label: 'Privacidad',
                      onPressed: () => _showInfoMessage(
                        'La política de privacidad estará disponible antes del lanzamiento.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  const _BenefitItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.premiumGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppColors.premiumGold),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

class _PlanOptionTile extends StatelessWidget {
  const _PlanOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.highlightLabel,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final String? highlightLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.deepWine : AppColors.secondarySurface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? AppColors.premiumGold
                  : AppColors.subtleOutline,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? AppColors.premiumGold
                    : AppColors.secondaryText,
                size: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        if (highlightLabel != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.premiumGold,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              highlightLabel!,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.plumNight,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
