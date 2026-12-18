import 'dart:typed_data';

import 'package:meta/meta.dart';

/// An image chosen by the user, as bytes (works on web and mobile; ADR-0001).
@immutable
class PickedImage {
  const PickedImage({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  /// Lower-cased extension without the dot (jpg, png, webp, ...).
  String get extension {
    final dot = fileName.lastIndexOf('.');
    return dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  int get sizeInBytes => bytes.lengthInBytes;
}
