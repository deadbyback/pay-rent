import 'dart:convert';

import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'scan_frame_store.g.dart';

/// Remembers where the scan frame was for each meter, so next month it is
/// already in place (a meter mounted on its side keeps a tall frame).
class ScanFrameStore {
  new(this._prefs);

  static const key = 'ocr.scan_frames';

  final SharedPreferencesWithCache _prefs;

  Map<String, Object?> _all() {
    final raw = _prefs.getString(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, Object?>();
    } on FormatException {
      return {};
    }
  }

  /// The frame last used for [meterId], as fractions of the camera view.
  FrameRect? frameFor(String meterId) {
    if (_all()[meterId] case [
      final num left,
      final num top,
      final num width,
      final num height,
    ]) {
      return FrameRect(
        left.toDouble(),
        top.toDouble(),
        width.toDouble(),
        height.toDouble(),
      );
    }
    return null;
  }

  Future<void> save(String meterId, FrameRect frame) {
    final all = _all()
      ..[meterId] = [
        for (final v in [frame.left, frame.top, frame.width, frame.height])
          double.parse(v.toStringAsFixed(4)),
      ];
    return _prefs.setString(key, jsonEncode(all));
  }
}

@Riverpod(keepAlive: true)
ScanFrameStore scanFrameStore(Ref ref) =>
    ScanFrameStore(ref.watch(sharedPreferencesProvider));
