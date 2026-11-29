import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_picker.g.dart';

enum PhotoSource { camera, gallery }

/// Takes or picks a meter photo. An interface so tests need no camera.
abstract interface class PhotoPicker {
  /// Path of a temporary picture file, or `null` if the user cancelled.
  Future<String?> pick(PhotoSource source);
}

class ImagePickerPhotoPicker implements PhotoPicker {
  const new([this._picker]);

  final ImagePicker? _picker;

  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await (_picker ?? ImagePicker()).pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      // Enough to read every digit, small enough for PDF exports.
      maxWidth: 2048,
      imageQuality: 85,
    );
    return file?.path;
  }
}

@Riverpod(keepAlive: true)
PhotoPicker photoPicker(Ref ref) => const ImagePickerPhotoPicker();
