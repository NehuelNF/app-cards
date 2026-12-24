import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/illustrations.dart';
import '../../../core/widgets/premium_badge.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.reason, this.categoryTitle});

  final String? reason;
  final String? categoryTitle;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _annual = true;

  String get _headline {
    if (widget.reason == 'limit') return 'Ya usaron sus preguntas gratis';
    if (widget.reason == 'category' &&
        (widget.categoryTitle?.isNotEmpty ?? false)) {
      return 'Desbloqueen ${widget.categoryTitle} y sigan descubriéndose';
    }
    return 'Una pregunta más antes de dormir';
  }

  void _subscribe() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_annual ? 'Plan anual' : 'Plan mensual'),
        content: const Text(
          'Las suscripciones aún no están disponibles. Podrán consultar el precio y confirmar la compra en Google Play.',
        ),
        actions: [
          AppPrimaryButton(
            label: 'Entendido',
            expand: false,
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _info(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
                              onPressed: () => backOrHome(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 116),
                        Text(
                          _headline,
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
                        _Plan(
                          label: 'Plan anual',
                          selected: _annual,
                          onTap: () => setState(() => _annual = true),
                        ),
                        const SizedBox(height: 10),
                        _Plan(
                          label: 'Plan mensual',
                          selected: !_annual,
                          onTap: () => setState(() => _annual = false),
                        ),
                        const SizedBox(height: 20),
                        AppPrimaryButton(
                          label: 'Desbloquear Premium',
                          color: AppColors.gold,
                          onPressed: _subscribe,
                        ),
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
                                onPressed: () => _info(
                                  'La restauración con Google Play aún no está disponible.',
                                ),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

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
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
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
