import 'dart:typed_data';

/// Файл барои фиристодан бо multipart/form-data.
/// `field` — номи майдон айнан мисли Swagger (масалан `Images`, `File`, `Image`, `imageFile`).
class ApiFile {
  const ApiFile({
    required this.field,
    required this.fileName,
    required this.bytes,
  });

  final String field;
  final String fileName;
  final Uint8List bytes;
}
