import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/premium_badge.dart';
import '../../categories/presentation/catalog_providers.dart';
import 'settings_provider.dart';

/// 4.7 Ajustes de Entre Dos (sin cuenta obligatoria en el MVP).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.secondarySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.subtleOutline),
        ),
        title: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
        content: Text(
          message,
          style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                color: AppColors.secondaryText,
              ),
        ),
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.plumNight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Volver',
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 14),
                  Text('Ajustes', style: textTheme.headlineSmall),
                ],
              ),
              const SizedBox(height: 24),

              // Estado de suscripción
              Text('Suscripción', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.deepWine,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.goldOutline,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            quota.isPremium ? 'Plan Premium' : 'Plan Gratis',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (quota.isPremium)
                          const PremiumBadge(label: 'Activo', compact: true)
                        else
                          Flexible(
                            child: Text(
                              '${quota.remainingCount} de ${quota.limit} restantes',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.premiumGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      quota.isPremium
                          ? 'Tienen acceso completo a todas las categorías y preguntas.'
                          : 'Desbloqueen todas las categorías y conversen sin límite.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    AppPrimaryButton(
                      label: quota.isPremium
                          ? 'Gestionar suscripción'
                          : 'Conocer Entre Dos Premium',
                      onPressed: () => context.push(AppRoutes.paywall),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Experiencia presencial y accesibilidad
              Text('Experiencia', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.subtleOutline),
                ),
                child: Column(
                  children: [
                    _SettingsToggleRow(
                      icon: Icons.volume_up_outlined,
                      title: 'Efectos de sonido',
                      subtitle: 'Sonidos sutiles al pasar o guardar cartas',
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
                    const Divider(height: 1, indent: 18, endIndent: 18),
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
                    const Divider(height: 1, indent: 18, endIndent: 18),
                    _SettingsToggleRow(
                      icon: Icons.self_improvement_outlined,
                      title: 'Modo lectura tranquila',
                      subtitle: 'Desactiva animaciones y sonidos',
                      value: settings.calmReadingMode,
                      onChanged: (value) => ref
                          .read(settingsProvider.notifier)
                          .setCalmReadingMode(value),
                    ),
                    const Divider(height: 1, indent: 18, endIndent: 18),
                    _SettingsToggleRow(
                      icon: Icons.text_fields_rounded,
                      title: 'Modo mesa',
                      subtitle: 'Texto ampliado y menos elementos en el mazo',
                      value: settings.tableMode,
                      onChanged: (value) => ref
                          .read(settingsProvider.notifier)
                          .setTableMode(value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Compras e información
              Text('Información', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.subtleOutline),
                ),
                child: Column(
                  children: [
                    _SettingsLinkRow(
                      icon: Icons.restore_rounded,
                      title: 'Restaurar compras',
                      onTap: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'La restauración se conectará con Google Play Billing.',
                              ),
                            ),
                          );
                      },
                    ),
                    const Divider(height: 1, indent: 18, endIndent: 18),
                    _SettingsLinkRow(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacidad',
                      onTap: () => _showInfoDialog(
                        context,
                        'Privacidad',
                        'Sus favoritas y preferencias se almacenan de forma local en este dispositivo. No se requiere cuenta para usar Entre Dos.',
                      ),
                    ),
                    const Divider(height: 1, indent: 18, endIndent: 18),
                    _SettingsLinkRow(
                      icon: Icons.description_outlined,
                      title: 'Términos y condiciones',
                      onTap: () => _showInfoDialog(
                        context,
                        'Términos y condiciones',
                        'Las suscripciones y renovaciones se gestionan directamente a través de Google Play.',
                      ),
                    ),
                    const Divider(height: 1, indent: 18, endIndent: 18),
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

              // Herramienta discreta de reinicio durante pruebas
              AppSecondaryButton(
                label: 'Reiniciar cupo gratuito (pruebas)',
                icon: Icons.refresh_rounded,
                outlined: true,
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
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '${AppConfig.brandWordmark} • v${AppConfig.appVersion}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.lavender),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.bodyLarge),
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
            Icon(icon, size: 22, color: AppColors.bondPink),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondaryText,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
