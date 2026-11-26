import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Google Maps markers are pictures, not widgets, so the tasker's disc and the
/// customer's house pin are drawn here once and handed to the map as bitmaps.
class MapMarkers {
  const MapMarkers._();

  /// The tasker: their [initials] in a [color] disc ringed in white, inside a
  /// soft halo.
  static Future<BitmapDescriptor> tasker({
    required String initials,
    required Color color,
    required double pixelRatio,
  }) async {
    const double size = 72;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)..scale(pixelRatio);
    const Offset middle = Offset(size / 2, size / 2);
    canvas.drawCircle(middle, size / 2, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawCircle(
      middle.translate(0, 2),
      26,
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(middle, 26, Paint()..color = Colors.white);
    canvas.drawCircle(middle, 22, Paint()..color = color);
    _paintText(canvas, initials.isEmpty ? '?' : initials, middle, size: 16, weight: FontWeight.w800);
    return _finish(recorder, size, size, pixelRatio);
  }

  /// The customer's address: a [color] map pin with a house in a white disc.
  /// Its point is at the bottom middle.
  static Future<BitmapDescriptor> home({required Color color, required double pixelRatio}) async {
    const double width = 54;
    const double height = 58;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)..scale(pixelRatio);
    _paintIcon(canvas, Icons.location_on_rounded, const Offset(width / 2, height / 2), size: 58, color: color,
        shadow: true);
    canvas.drawCircle(const Offset(width / 2, 23), 12, Paint()..color = Colors.white);
    _paintIcon(canvas, Icons.home_rounded, const Offset(width / 2, 23), size: 16, color: color);
    return _finish(recorder, width, height, pixelRatio);
  }

  static void _paintIcon(
    Canvas canvas,
    IconData icon,
    Offset centre, {
    required double size,
    required Color color,
    bool shadow = false,
  }) {
    final TextPainter glyph = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          height: 1,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
          shadows: shadow ? const [Shadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 2))] : null,
        ),
      ),
    )..layout();
    glyph.paint(canvas, centre - Offset(glyph.width / 2, glyph.height / 2));
  }

  static void _paintText(Canvas canvas, String text, Offset centre,
      {required double size, required FontWeight weight}) {
    final TextPainter painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: size, fontWeight: weight, color: Colors.white),
      ),
    )..layout();
    painter.paint(canvas, centre - Offset(painter.width / 2, painter.height / 2));
  }

  static Future<BitmapDescriptor> _finish(
    ui.PictureRecorder recorder,
    double width,
    double height,
    double pixelRatio,
  ) async {
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(
      math.max(1, (width * pixelRatio).round()),
      math.max(1, (height * pixelRatio).round()),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return BitmapDescriptor.bytes(data!.buffer.asUint8List(), imagePixelRatio: pixelRatio);
  }
}
