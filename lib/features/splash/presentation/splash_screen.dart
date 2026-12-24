import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entre_dos_logo.dart';
import '../../../core/widgets/illustrations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoNavigate = true});
  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoNavigate) {
      _timer = Timer(const Duration(milliseconds: 950), _goHome);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(DeckArt.image, context);
  }

  void _goHome() {
    _timer?.cancel();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: GestureDetector(
        onTap: _goHome,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Image(
              image: NightScene.image,
              fit: BoxFit.cover,
              alignment: Alignment(.62, 0),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.night,
                    Color(0xAA101022),
                    Color(0x33101022),
                    AppColors.night,
                  ],
                  stops: [0, .35, .65, 1],
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment(0, size.height < 460 ? 0 : -.52),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: TweenAnimationBuilder<double>(
                    duration: Duration(
                      milliseconds: MediaQuery.disableAnimationsOf(context)
                          ? 0
                          : 500,
                    ),
                    tween: Tween(begin: .15, end: 1),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, child) =>
                        Opacity(opacity: value, child: child),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const EntreDosLogo(),
                        const SizedBox(height: 14),
                        Text(
                          AppConfig.brandWordmark,
                          style: AppTheme.display(46),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          AppConfig.tagline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.ivory,
                          ),
                        ),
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
