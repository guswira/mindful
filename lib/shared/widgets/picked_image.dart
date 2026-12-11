import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

/// A photo just picked with image_picker, before it's uploaded anywhere.
///
/// On web the picked [XFile]'s path is a `blob:` URL rather than a file on
/// disk (`Image.file` asserts there), so it's drawn as a network image.
class PickedImage extends StatelessWidget {
  const PickedImage(
    this.file, {
    this.fit = BoxFit.cover,
    this.decodeWidth,
    super.key,
  });

  final XFile file;
  final BoxFit fit;

  /// Logical width to decode the photo at, for a thumbnail — a camera photo
  /// decoded at full size is tens of MB. Null decodes it at full size.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context) {
    final width = decodeWidth;
    final cacheWidth = width == null
        ? null
        : (width * MediaQuery.devicePixelRatioOf(context)).round();
    return kIsWeb
        ? Image.network(file.path, fit: fit, cacheWidth: cacheWidth)
        : Image.file(File(file.path), fit: fit, cacheWidth: cacheWidth);
  }
}
