import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'clothing_icon_data.dart';

/// Generated clothing icon images (premium line-icon sheet, sliced
/// and embedded). Replaces hand-drawn painters the owner rated poor.
class ClothingIcon extends StatelessWidget {
  const ClothingIcon({
    super.key,
    required this.kind,
    this.size = 40,
    this.color,
  });

  final String kind;
  final double size;

  /// Kept for call-site compatibility; image icons keep their colours.
  final Color? color;

  static final Map<String, Uint8List> _cache = {};

  static Uint8List _bytes(String kind) {
    return _cache.putIfAbsent(
      kind,
      () => base64Decode(clothingIconData[kind] ?? clothingIconData['more']!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.55,
          0.35,
          0.10,
          0,
          28,
          0.55,
          0.35,
          0.10,
          0,
          28,
          0.55,
          0.35,
          0.10,
          0,
          28,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: Image.memory(
          _bytes(kind),
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}
