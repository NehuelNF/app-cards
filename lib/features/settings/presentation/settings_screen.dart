import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_navigation.dart';
import '../../../core/widgets/illustrations.dart';
import '../../categories/presentation/catalog_providers.dart';
import 'settings_provider.dart';

/// 4.7 Ajustes de Entre Dos (sin cuenta obligatoria en el MVP).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          AppPrimaryButton(
            label: 'Cerrar',
            expand: false,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final quota = ref.watch(freeQuotaProvider);
    final sub = ref.watch(subscriptionProvider);
    final catalog = ref.watch(catalogProvider);
    final textTheme = Theme.of(context).textTheme;

    return SectionPage(
      section: AppSection.settings,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              clipBehavior: Clip.antiAlias,
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                onTap: () => context.push(AppRoutes.paywall),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: Opacity(opacity: .55, child: NightScene()),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quota.isPremium ? 'Plan Premium' : 'Plan gratuito',
                            style: textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            quota.isPremium
                                ? 'Todas las preguntas disponibles'
                                : '${quota.remainingCount} de ${quota.limit} preguntas disponibles',
                            style: textTheme.bodyMedium!.copyWith(
                              color: AppColors.ivory,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  quota.isPremium
                                      ? 'Gestionar suscripción'
                                      : 'Ver planes Premium',
                                  style: textTheme.labelMedium!.copyWith(
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: AppColors.gold,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Experiencia presencial y accesibilidad
            Text('Experiencia', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _SettingsToggleRow(
                    icon: Icons.volume_up_outlined,
                    title: 'Efectos de sonido',
                    subtitle: 'Al pasar o guardar una carta',
                    value: settings.soundEnabled && !settings.calmReadingMode,
                    onChanged: settings.calmReadingMode
                        ? null
                        : (value) async {
                            await ref
                                .read(settingsProvider.notifier)
                                .setSoundEnabled(value);
                            if (value) {
                              await ref
                                  .read(feedbackServiceProvider)
                                  .playFavorite(added: true);
                            }
                          },
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsToggleRow(
                    icon: Icons.vibration_outlined,
                    title: 'Vibración',
                    subtitle: 'Respuesta táctil breve al deslizar',
                    value: settings.hapticsEnabled,
                    onChanged: (value) async {
                      await ref
                          .read(settingsProvider.notifier)
                          .setHapticsEnabled(value);
                      if (value) {
                        await ref.read(feedbackServiceProvider).playUndo();
                      }
                    },
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsToggleRow(
                    icon: Icons.self_improvement_outlined,
                    title: 'Modo lectura tranquila',
                    subtitle: 'Desactiva animaciones y sonidos',
                    value: settings.calmReadingMode,
                    onChanged: (value) => ref
                        .read(settingsProvider.notifier)
                        .setCalmReadingMode(value),
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsToggleRow(
                    icon: Icons.text_fields_rounded,
                    title: 'Modo mesa',
                    subtitle: 'Texto más grande y menos distracciones',
                    value: settings.tableMode,
                    onChanged: (value) =>
                        ref.read(settingsProvider.notifier).setTableMode(value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Compras e información
            Text('Información', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _SettingsLinkRow(
                    icon: Icons.restore_rounded,
                    title: sub.isBusy
                        ? 'Restaurando compras...'
                        : 'Restaurar compras',
                    onTap: () async {
                      final result = await ref
                          .read(subscriptionProvider.notifier)
                          .restorePurchases();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(result.message)),
                        );
                    },
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsLinkRow(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacidad',
                    onTap: () => _showInfoDialog(
                      context,
                      'Privacidad',
                      'Sus favoritas y preferencias se almacenan de forma local en este dispositivo. No se requiere cuenta para usar Entre Dos.',
                    ),
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsLinkRow(
                    icon: Icons.description_outlined,
                    title: 'Términos y condiciones',
                    onTap: () => _showInfoDialog(
                      context,
                      'Términos y condiciones',
                      'Las suscripciones y renovaciones se gestionan directamente a través de Google Play.',
                    ),
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsLinkRow(
                    icon: Icons.info_outline_rounded,
                    title: 'Acerca de Entre Dos',
                    onTap: () => _showInfoDialog(
                      context,
                      AppConfig.appName,
                      '${AppConfig.tagline}\n\nUn espacio tranquilo pensado para conversar cara a cara.\nVersión ${AppConfig.appVersion}',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Center(
              child: Column(
                children: [
                  AppTertiaryButton(
                    label: 'Reiniciar cupo gratuito (pruebas)',
                    onPressed: () {
                      ref.read(freeQuotaProvider.notifier).resetForDemo();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Cupo gratuito reiniciado.'),
                          ),
                        );
                    },
                  ),
                  if (sub.isSandboxMode && quota.isPremium)
                    AppTertiaryButton(
                      label: 'Volver a plan gratuito (pruebas)',
                      onPressed: () async {
                        await ref
                            .read(subscriptionProvider.notifier)
                            .resetSandboxPremium();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Modo pruebas: regresaste al plan gratuito.',
                              ),
                            ),
                          );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${AppConfig.brandWordmark} · v${AppConfig.appVersion} · ${catalog.fromCloud ? "Nube" : "Local"}',
                style: textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.lavender),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SettingsLinkRow extends StatelessWidget {
  const _SettingsLinkRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.lavender),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
