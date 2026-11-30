/// What a backup holds, stored as `manifest.json` in the archive.
class BackupManifest {
  const new({
    required this.schemaVersion,
    required this.createdAt,
    required this.properties,
    required this.readings,
    required this.photos,
    this.formatVersion = currentFormat,
  });

  factory fromJson(Map<String, Object?> json) {
    if (json['format'] != format) {
      throw const BackupException(BackupError.notABackup);
    }
    final version = json['formatVersion'];
    final schema = json['schemaVersion'];
    final created = DateTime.tryParse('${json['createdAt']}');
    if (version is! int || schema is! int || created == null) {
      throw const BackupException(BackupError.damaged);
    }
    int count(String key) => switch (json[key]) {
      final int n => n,
      _ => 0,
    };
    return BackupManifest(
      formatVersion: version,
      schemaVersion: schema,
      createdAt: created,
      properties: count('properties'),
      readings: count('readings'),
      photos: count('photos'),
    );
  }

  /// Marks the archive as a Pay Rent backup.
  static const format = 'pay-rent-backup';

  /// Layout of the archive: bumped when files move or change meaning.
  static const currentFormat = 1;

  final int formatVersion;

  /// The database schema version the backup was made with.
  final int schemaVersion;
  final DateTime createdAt;
  final int properties;
  final int readings;
  final int photos;

  Map<String, Object?> toJson() => {
    'format': format,
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'properties': properties,
    'readings': readings,
    'photos': photos,
  };
}

/// Why a file cannot be restored.
enum BackupError {
  /// Not a zip, or a zip without a Pay Rent manifest.
  notABackup,

  /// Made by a newer version of the app.
  tooNew,

  /// The manifest or the database is unreadable.
  damaged,
}

class BackupException implements Exception {
  const new(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}
