import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';

/// The latest published release.
@immutable
final class AppUpdate {
  const new({required this.version, required this.downloadUrl});

  final AppVersion version;

  /// The APK, or the release page when the release has no APK.
  final Uri downloadUrl;

  @override
  bool operator ==(Object other) =>
      other is AppUpdate &&
      other.version == version &&
      other.downloadUrl == downloadUrl;

  @override
  int get hashCode => Object.hash(version, downloadUrl);
}

/// Where releases are published.
abstract interface class UpdateSource {
  /// The latest release; `null` when there is none. Throws on network or
  /// server errors.
  Future<AppUpdate?> latest();
}
