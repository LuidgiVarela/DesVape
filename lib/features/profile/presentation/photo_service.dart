import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

class PhotoService {
  final _picker = ImagePicker();
  Future<Uint8List?> pick() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      requestFullMetadata: false,
    );
    return file == null ? null : _normalize(file);
  }

  Future<Uint8List?> recover() async {
    if (!Platform.isAndroid) return null;
    final lost = await _picker.retrieveLostData();
    if (lost.exception != null) throw lost.exception!;
    return lost.files?.isNotEmpty == true
        ? _normalize(lost.files!.first)
        : null;
  }

  Future<Uint8List> _normalize(XFile file) async {
    if (await file.length() > 20 * 1024 * 1024) {
      throw ArgumentError('Image too large');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await file.readAsBytes(),
    );
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? original;
    ui.Image? cropped;
    ui.Picture? picture;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      if (descriptor.width > 16000 || descriptor.height > 16000) {
        throw ArgumentError('Image dimensions too large');
      }
      codec = await descriptor.instantiateCodec(
        targetWidth: math.min(descriptor.width, 1024),
      );
      original = (await codec.getNextFrame()).image;
      final side = math.min(original.width, original.height).toDouble();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        original,
        ui.Rect.fromLTWH(
          (original.width - side) / 2,
          (original.height - side) / 2,
          side,
          side,
        ),
        const ui.Rect.fromLTWH(0, 0, 512, 512),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      picture = recorder.endRecording();
      cropped = await picture.toImage(512, 512);
      final bytes = (await cropped.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
      if (bytes.length > 2 * 1024 * 1024) {
        throw ArgumentError('Image too large');
      }
      return bytes;
    } finally {
      cropped?.dispose();
      picture?.dispose();
      original?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }
}
