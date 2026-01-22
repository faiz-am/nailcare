import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  static Interpreter? _interpreter;

  // ================= LOAD MODEL =================
  static Future<void> loadModel() async {
    if (_interpreter != null) return;

    _interpreter = await Interpreter.fromAsset(
      'assets/models/nail_seg_fp16.tflite',
      options: InterpreterOptions()..threads = 4,
    );
  }

  // ================= SEGMENTATION =================
  static Future<img.Image> segment(File imageFile) async {
    await loadModel();

    final raw = imageFile.readAsBytesSync();
    final original = img.decodeImage(raw)!;

    final resized = img.copyResize(
      original,
      width: 256,
      height: 256,
      interpolation: img.Interpolation.linear,
    );

    /// INPUT
    final input = List.generate(
      1,
      (_) => List.generate(
        256,
        (y) => List.generate(
          256,
          (x) {
            final p = resized.getPixel(x, y);
            return [
              p.r / 255.0,
              p.g / 255.0,
              p.b / 255.0,
            ];
          },
        ),
      ),
    );

    /// OUTPUT
    final output = List.generate(
      1,
      (_) => List.generate(
        256,
        (_) => List.generate(
          256,
          (_) => List.filled(1, 0.0),
        ),
      ),
    );

    _interpreter!.run(input, output);

    final smallMask = img.Image(width: 256, height: 256);

    for (int y = 0; y < 256; y++) {
      for (int x = 0; x < 256; x++) {
        final v = output[0][y][x][0];
        final c = v > 0.25 ? 255 : 0;
        smallMask.setPixelRgb(x, y, c, c, c);
      }
    }

    /// 🔥 Manual Morphological Closing
    final dilated = _dilate(smallMask);
    final refined = _erode(dilated);

    final fullMask = img.copyResize(
      refined,
      width: original.width,
      height: original.height,
      interpolation: img.Interpolation.nearest,
    );

    return fullMask;
  }

  // ================= MANUAL DILATE =================
  static img.Image _dilate(img.Image src) {
    final out = img.Image.from(src);

    for (int y = 1; y < src.height - 1; y++) {
      for (int x = 1; x < src.width - 1; x++) {
        bool shouldFill = false;

        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            if (src.getPixel(x + kx, y + ky).r > 128) {
              shouldFill = true;
            }
          }
        }

        if (shouldFill) {
          out.setPixelRgb(x, y, 255, 255, 255);
        }
      }
    }

    return out;
  }

  // ================= MANUAL ERODE =================
  static img.Image _erode(img.Image src) {
    final out = img.Image.from(src);

    for (int y = 1; y < src.height - 1; y++) {
      for (int x = 1; x < src.width - 1; x++) {
        bool shouldRemove = false;

        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            if (src.getPixel(x + kx, y + ky).r < 128) {
              shouldRemove = true;
            }
          }
        }

        if (shouldRemove) {
          out.setPixelRgb(x, y, 0, 0, 0);
        }
      }
    }

    return out;
  }
}
