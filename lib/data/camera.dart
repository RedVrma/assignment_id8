import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

Future<Uint8List?> capturePhoto() async {
  final image = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 1200,
    maxHeight: 1200,
    imageQuality: 75,
  );
  return image?.readAsBytes();
}
