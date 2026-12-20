import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'bag_frames_data.dart';
import 'logo_data.dart';

/// Footer bag: owner's own rotating-bag video frames, cropped tight,
/// seamless loop, drag with finger to revolve.
class RotatingBagFooter extends StatefulWidget {
  const RotatingBagFooter({super.key});
  @override
  State<RotatingBagFooter> createState() => _State();
}

class _State extends State<RotatingBagFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();
  // Decoded once: base64Decode in the builder re-decoded every frame.
  static final _frames = [for (final f in bagFramesBase64) base64Decode(f)];
  static final _logoBytes = base64Decode(manjitLogoBase64);
  double _dragOffset = 0;
  bool _dragging = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 8),
      child: Column(
        children: [
          // Exact logo centred above the bag, COLLECTIONS under MANJIT.
          Image.memory(
            _logoBytes,
            height: 72,
            fit: BoxFit.contain,
            cacheWidth: 640,
            semanticLabel: 'Manjit Collections',
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onHorizontalDragStart: (_) {
              _dragging = true;
              _c.stop();
            },
            onHorizontalDragUpdate: (d) {
              setState(() => _dragOffset += d.delta.dx / 320);
            },
            onHorizontalDragEnd: (_) {
              _dragging = false;
              _c.repeat();
            },
            child: SizedBox(
              height: 400,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final t = (_c.value + _dragOffset) % 1.0;
                  final idx =
                      (t * bagFramesBase64.length).floor() %
                      bagFramesBase64.length;
                  return Center(
                    child: Image.memory(
                      _frames[idx],
                      height: 400,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                      cacheWidth: 720,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _dragging ? '' : 'Drag to rotate',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Text(
            '© Manjit Collections',
            style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
