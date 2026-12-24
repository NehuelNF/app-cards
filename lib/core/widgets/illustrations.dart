import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// La portada está compuesta con la luna y las dos personas a la derecha.
class NightScene extends StatelessWidget {
  const NightScene({super.key});

  static const image = AssetImage('assets/art/noche.png');

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth > bounds.maxHeight * 1.55;
        final size = (bounds.maxHeight * 2.06).clamp(0.0, bounds.maxWidth);
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.night),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Image(
                    image: image,
                    fit: BoxFit.cover,
                    alignment: Alignment(.56, -.55),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: wide
                            ? const [
                                AppColors.night,
                                Color(0x95101022),
                                Color(0x00101022),
                              ]
                            : const [
                                Color(0x33101022),
                                Color(0x77101022),
                                Color(0x00101022),
                              ],
                        stops: wide ? const [0, .25, .65] : const [0, .54, .79],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x60101022),
                    Color(0x00101022),
                    Color(0x00101022),
                    AppColors.night,
                  ],
                  stops: [0, .26, .72, 1],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Ventana a una celda del atlas de 3 × 2. El margen evita que el filtrado
/// muestre píxeles de la ilustración vecina al cambiar de escala.
class DeckArt extends StatelessWidget {
  const DeckArt(this.id, {super.key, this.alignment = Alignment.topCenter});

  static const image = AssetImage('assets/art/mazos.png');
  final String id;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final index = switch (id) {
      'rompehielos' => 0,
      'conexion_profunda' => 1,
      'romanticas' => 2,
      'futuro_metas' => 3,
      'picantes' => 4,
      _ => 5,
    };
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: alignment,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.square(
          dimension: 506,
          child: Stack(
            children: [
              Positioned(
                left: -3 - 512.0 * (index % 3),
                top: -3 - 512.0 * (index ~/ 3),
                child: const Image(
                  image: image,
                  width: 1536,
                  height: 1024,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
