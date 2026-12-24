# Ilustraciones de Entre Dos

La portada y el atlas de mazos se crearon con la herramienta integrada de generación de imágenes. Flutter muestra las ilustraciones y añade los títulos, el progreso y los controles. El logotipo de los corazones se dibuja con `CustomPainter` en `lib/core/widgets/entre_dos_logo.dart`.

## Portada

[assets/art/noche.png](../assets/art/noche.png) · 1536 × 1024 px

### Instrucción de generación

Use case: illustration-story. A finished editorial illustration for the FULL-BLEED header background of a beautiful contemporary couples card game. Only artwork, no text whatsoever, no UI. Landscape 3:2. A dreamy cinematic illustrated date night high above a bay at twilight. TWO ADULT LOVERS seen from BEHIND in the LOWER RIGHT, sitting close together in a dark grassy wildflower meadow, the woman with long flowing very dark hair in a muted rose top is on the left of the pair leaning her head on her partner's shoulder, he has short messy dark hair and wears a dark navy sweater. They are looking at a glowing peach crescent moon and a pink streak of sunset mirrored in the lake far below, distant layered violet mountains, tiny golden lights in a village around the bay. Intimate, tender, romantic. Tall midnight leaves and a few vermilion flowers framing the far right corner. A few exquisite tiny four-point stars, stars like stippled gold dust, a single slim diagonal shooting star in a vast deep midnight indigo sky with subtle luminous mauve-pink sweeping clouds on the RIGHT. Composition for type overlay later: LEFT 50 percent is dark, calm and quiet negative space of indigo sky, shadowy mountain and meadow. All focal details, including moon at x 78% y 32%, peachy horizon, and both people, stay in the RIGHT 45 percent. Heads at 60 percent down. Couple occupies bottom right third, generously sized and rim-lit, both heads clearly legible against glowing sunset. Upper 18 percent dark midnight indigo. Bottom edge fades to very dark inky navy. Highly art directed, sophisticated hand-drawn gouache, nostalgic vintage travel poster and modern book cover, graphic shapes and soft rich grain, distinctive linework and tangible print texture, detailed but uncluttered, gorgeous saturated gradients. No photorealism, no typography, no frame, no watermark.

## Mazos

[assets/art/mazos.png](../assets/art/mazos.png) · 1536 × 1024 px

El atlas contiene seis celdas de 512 × 512 px. `DeckArt` selecciona la celda por identificador de categoría en `lib/core/widgets/illustrations.dart`. Así se conserva la misma portada aunque cambie el orden del catálogo.

### Instrucción de generación

Use case: illustration-story. Create ONE seamless sprite atlas, landscape 3:2 image subdivided into EXACTLY THREE equal columns and TWO equal rows, 6 independent SQUARE full-bleed richly colored printed illustrations for a chic couples card game. Perfectly aligned equal 3 by 2 rectangular grid touching edge to edge. Zero margins, zero gaps, NO borders or outlines between tiles, no rounded corners, NO TEXT OR LETTERING anywhere. Art direction: premium modern illustrated tarot meets hand-painted gouache with velvety subtle grainy screen print textures, stylized simple graphic shapes, flowing and playful, magical luminous highlights and a few tasteful tiny golden four-point sparkles around each motif, romantic and sophisticated, NOT realistic, NOT 3d. Consistent scale on all six. Each square has a SINGLE large clear iconic still-life motif horizontally centered in the UPPER 60% of the square, with a colored glow behind it on a rich deep color tonal gradient. Each object is about half a tile wide. The bottom 35% of EACH square is a dark rich wash of its own color, quiet negative space for later overlay, no objects. Each square bleeds to the edges. In exact reading order:
Top left: TWO peach and pink tropical COCKTAIL GLASSES with straws, citrus slices and a jaunty paper umbrella, tilted towards each other clinking in a toast with golden droplets, on sunset coral fading to dark burnt sienna, soft palm leaves at edges.
Top center: two luminous lavender and soft peach PLANETS ORBITING each other with delicate golden orbit rings, on a rich purple starry cosmic sky fading to deep violet.
Top right: peach LOVE LETTER ENVELOPE tilted slightly, with vivid red heart shaped seal and tiny pink flowers and leaves peeking out, on lush rose pink fading to deep cranberry.
Bottom left: an ivory origami PAPER AIRPLANE flying up and right leaving a loopy dotted contrail through soft turquoise clouds and little stars, background deep teal blue fading to petrol blue.
Bottom center: two curved bright red hot CHILI PEPPERS with elegant stems, sparks and little golden flames surrounding them, background vermilion fading to deep burgundy.
Bottom right: three colorful PLAYING CARDS fanned out, the face card ivory with a single big pink heart, the others periwinkle blue and peach with stars. Midnight cornflower blue backdrop fading to deep indigo.
No hands, no faces, no words, no letters, no numbers, no labels, no graphic interface. Precise 3x2 full bleed atlas.
