import 'dart:io';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// A thumbnail of a photo on disk that grows into a full-screen viewer
/// when tapped, and shrinks back when the viewer closes.
class PhotoThumbnail extends StatelessWidget {
  const new({
    required this.path,
    required this.size,
    this.semanticLabel,
    super.key,
  });

  final String path;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    child: GestureDetector(
      onTap: () => PhotoViewer.open(context, path),
      child: Hero(
        tag: PhotoViewer.heroTag(path),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: size,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Symbols.broken_image_rounded),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The photo on black, with pinch to zoom. Tap or back closes it.
class PhotoViewer extends StatelessWidget {
  const new({required this.path, super.key});

  final String path;

  static Object heroTag(String path) => 'photo:$path';

  static Future<void> open(BuildContext context, String path) =>
      Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: false,
          barrierColor: Colors.black,
          transitionDuration: Motion.of(context, Motion.long),
          reverseTransitionDuration: Motion.of(context, Motion.medium),
          pageBuilder: (context, animation, _) => FadeTransition(
            opacity: animation,
            child: PhotoViewer(path: path),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      leading: const CloseButton(),
    ),
    extendBodyBehindAppBar: true,
    body: GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Hero(tag: heroTag(path), child: Image.file(File(path))),
        ),
      ),
    ),
  );
}
