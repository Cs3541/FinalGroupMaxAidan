import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PhotoSource { gallery, camera }

class PhotoService {
  final _picker = ImagePicker();

  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  }
}
