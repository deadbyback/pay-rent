import 'package:freezed_annotation/freezed_annotation.dart';

/// A `major.minor.patch` version, as in `pubspec.yaml` and release tags.
///
/// A leading `v` and anything after `+` or `-` are ignored, so `v0.2.0`,
/// `0.2.0+17` and `0.2.0` are the same version.
@immutable
final class AppVersion implements Comparable<AppVersion> {
  const new(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  static final _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)(?:[+-].*)?$');

  /// `null` when [text] isn't a version.
  static AppVersion? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    return AppVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
