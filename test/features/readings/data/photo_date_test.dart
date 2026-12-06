import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pay_rent/features/readings/data/photo_date.dart';

void main() {
  group('parseExifDate', () {
    test('reads the camera wall clock as local time', () {
      expect(
        parseExifDate('2026:11:30 18:42:07'),
        DateTime(2026, 11, 30, 18, 42, 7),
      );
    });

    test('accepts a date without seconds or with a T', () {
      expect(parseExifDate('2026:11:30T18:42'), DateTime(2026, 11, 30, 18, 42));
    });

    test('rejects blank, zeroed and impossible dates', () {
      for (final text in [
        null,
        '',
        '    :  :     :  :  ',
        '0000:00:00 00:00:00',
        '2026:02:31 10:00:00',
        '2026:13:01 10:00:00',
        '2026:11:30 25:00:00',
        'yesterday',
      ]) {
        expect(parseExifDate(text), isNull, reason: '$text');
      }
    });
  });

  group('ExifPhotoDateReader', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('photo_date'));
    tearDown(() => dir.deleteSync(recursive: true));

    String jpeg({Map<int, String> tags = const {}}) {
      final image = img.Image(width: 8, height: 8);
      for (final MapEntry(:key, :value) in tags.entries) {
        if (key == 0x0132) {
          image.exif.imageIfd[key] = img.IfdValueAscii(value);
        } else {
          image.exif.exifIfd[key] = img.IfdValueAscii(value);
        }
      }
      final file = File('${dir.path}/${tags.length}.jpg')
        ..writeAsBytesSync(img.encodeJpg(image));
      return file.path;
    }

    test('prefers the shutter moment', () async {
      final path = jpeg(
        tags: {0x9003: '2026:09:03 18:42:00', 0x0132: '2026:11:01 10:00:00'},
      );
      expect(
        await const ExifPhotoDateReader().takenAt(path),
        DateTime(2026, 9, 3, 18, 42),
      );
    });

    test('falls back to the file date', () async {
      final path = jpeg(tags: {0x0132: '2026:11:01 10:00:00'});
      expect(
        await const ExifPhotoDateReader().takenAt(path),
        DateTime(2026, 11, 1, 10),
      );
    });

    test('says nothing for a picture without a date', () async {
      expect(await const ExifPhotoDateReader().takenAt(jpeg()), isNull);
    });

    test('says nothing for a missing or broken file', () async {
      final broken = File('${dir.path}/broken.jpg')
        ..writeAsStringSync('not a jpeg');
      expect(await const ExifPhotoDateReader().takenAt(broken.path), isNull);
      expect(
        await const ExifPhotoDateReader().takenAt('${dir.path}/none.jpg'),
        isNull,
      );
    });
  });
}
