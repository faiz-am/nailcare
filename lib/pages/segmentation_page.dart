import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../services/tflite_service.dart';
import '../services/nail_shape_rule.dart';
import 'result_page.dart';

class SegmentationPage extends StatefulWidget {
  final File imageFile;

  const SegmentationPage({
    super.key,
    required this.imageFile,
  });

  @override
  State<SegmentationPage> createState() => _SegmentationPageState();
}

class _SegmentationPageState extends State<SegmentationPage> {
  @override
  void initState() {
    super.initState();
    process();
  }

  Future<void> process() async {
    try {
      // 1️⃣ Segmentasi kuku (hanya untuk klasifikasi bentuk)
      final img.Image nailMask =
          await TFLiteService.segment(widget.imageFile);

      // 2️⃣ Klasifikasi bentuk kuku
      final String shape =
          NailShapeRule.classify(nailMask);

      // 3️⃣ Pindah ke ResultPage TANPA mask
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            shape: shape,
            imageFile: widget.imageFile,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal analisis: $e")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
