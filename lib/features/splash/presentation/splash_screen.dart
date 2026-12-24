import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entre_dos_logo.dart';

/// 4.1 Splash Screen:
/// Fondo ciruela, logotipo de dos elementos entrelazados,
/// nombre «entre dos.» en marfil y lema «Una pregunta. Mil conversaciones.».
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoNavigate = true});

  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();

    if (widget.autoNavigate) {
      _navigationTimer = Timer(const Duration(milliseconds: 950), _goHome);
    }
  }

  void _goHome() {
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const EntreDosLogo(size: 88),
        const SizedBox(height: 24),
        Text(
          AppConfig.brandWordmark,
          style: AppTheme.brandWordmarkStyle(fontSize: 38),
        ),
        const SizedBox(height: 10),
        Text(
          AppConfig.tagline,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.secondaryText,
            letterSpacing: 0.2,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );

    return GestureDetector(
      onTap: _goHome,
      child: Scaffold(
        backgroundColor: AppColors.plumNight,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.1),
              radius: 0.9,
              colors: [
                Color(0x55623447),
                AppColors.plumNight,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: disableAnimations
                    ? content
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: content,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
