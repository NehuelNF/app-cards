import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/favorites/presentation/favorites_provider.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';
import 'app_buttons.dart';
import 'entre_dos_logo.dart';
import 'premium_badge.dart';

enum AppSection {
  home('Inicio', AppRoutes.home, Icons.home_outlined, Icons.home_rounded),
  favorites(
    'Favoritas',
    AppRoutes.favorites,
    Icons.favorite_border_rounded,
    Icons.favorite_rounded,
  ),
  settings(
    'Ajustes',
    AppRoutes.settings,
    Icons.settings_outlined,
    Icons.settings_rounded,
  );

  const AppSection(this.label, this.route, this.icon, this.selectedIcon);
  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
}

void backOrHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.home);
  }
}

bool useTopNavigation(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 800 &&
    MediaQuery.textScalerOf(context).scale(14) < 19;

double pageMargin(double width) => ((width - 1200) / 2).clamp(
  width < 600 ? (width < 360 ? 16.0 : 20.0) : width * .055,
  double.infinity,
);

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.section});
  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final wide = useTopNavigation(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: wide ? 20 : 10),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Wordmark(size: wide ? 32 : 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (wide) ...[
            _Navigation(section: section, horizontal: true),
            const SizedBox(width: 30),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? 180 : MediaQuery.sizeOf(context).width * .38,
            ),
            child: TextButton(
              onPressed: () => context.push(AppRoutes.paywall),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
              ),
              child: const PremiumBadge(),
            ),
          ),
        ],
      ),
    );
  }
}

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.section});
  final AppSection section;

  @override
  Widget build(BuildContext context) {
    if (useTopNavigation(context)) return const SizedBox.shrink();
    return Material(
      color: const Color(0xFF17172C),
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        child: _Navigation(section: section, horizontal: false),
      ),
    );
  }
}

class _Navigation extends ConsumerWidget {
  const _Navigation({required this.section, required this.horizontal});
  final AppSection section;
  final bool horizontal;

  void _open(BuildContext context, AppSection destination) {
    if (destination == section) return;
    if (destination == AppSection.home) {
      backOrHome(context);
    } else if (section == AppSection.home) {
      context.push(destination.route);
    } else {
      context.pushReplacement(destination.route);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(favoritesProvider).length;
    return Row(
      mainAxisSize: horizontal ? MainAxisSize.min : MainAxisSize.max,
      children: AppSection.values.map((tab) {
        final selected = section == tab;
        final color = selected ? AppColors.rose : AppColors.muted;
        final children = [
          Badge(
            isLabelVisible: tab == AppSection.favorites && count > 0,
            backgroundColor: AppColors.rose,
            textColor: AppColors.night,
            label: Text('$count'),
            child: Icon(
              selected ? tab.selectedIcon : tab.icon,
              size: horizontal ? 21 : 24,
              color: color,
            ),
          ),
          SizedBox(height: 4, width: horizontal ? 10 : 0),
          Text(
            tab.label,
            style: TextStyle(
              fontSize: horizontal ? 15 : 12,
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ];
        final button = Semantics(
          selected: selected,
          button: true,
          child: Tooltip(
            message: tab.label,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _open(context, tab),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: horizontal ? 18 : 2,
                ),
                child: horizontal
                    ? Row(mainAxisSize: MainAxisSize.min, children: children)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: children,
                      ),
              ),
            ),
          ),
        );
        return horizontal ? button : Expanded(child: button);
      }).toList(),
    );
  }
}

/// Marco de las dos secciones secundarias. El contenido central conserva un
/// ancho de lectura cómodo aunque la barra de navegación ocupe toda la ventana.
class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.section,
    required this.child,
    this.trailing,
  });
  final AppSection section;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final wide = useTopNavigation(context);
    return Scaffold(
      bottomNavigationBar: AppBottomBar(section: section),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (wide)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: pageMargin(MediaQuery.sizeOf(context).width),
                ),
                child: AppHeader(section: section),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 14, bottom: 20),
                          child: Row(
                            children: [
                              AppIconButton(
                                icon: Icons.arrow_back_rounded,
                                tooltip: 'Volver',
                                onPressed: () => backOrHome(context),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  section.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ),
                              ?trailing,
                            ],
                          ),
                        ),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
