import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../models/nail_art.dart';
import '../services/nail_art_overlay_service.dart';
import '../services/nail_art_mask_service.dart';

class LayoutPage extends StatefulWidget {
  final File originalImage;   // FOTO KUKU USER
  final img.Image userMask;   // MASK KUKU USER
  final NailArt nailArt;      // NAIL ART (E-COMMERCE)

  const LayoutPage({
    super.key,
    required this.originalImage,
    required this.userMask,
    required this.nailArt,
  });

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  img.Image? result;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _process();
  }

  Future<void> _process() async {
    try {
      /// 1️⃣ LOAD GAMBAR NAIL ART
      final data = await rootBundle.load(widget.nailArt.image);
      final nailArtImage =
          img.decodeImage(data.buffer.asUint8List())!;
      /// 2️⃣ BUAT MASK NAIL ART (IMAGE PROCESSING)
final nailArtMask =
    NailArtMaskService.extract(nailArtImage);

/// 3️⃣ OVERLAY
final output = NailArtOverlayService.applyDoubleMask(
  originalImage: widget.originalImage,
  userMask: widget.userMask,
  nailArtImage: nailArtImage,
  nailArtMask: nailArtMask,
);


      setState(() {
        result = output;
        loading = false;
      });
    } catch (e) {
      debugPrint("Layout error: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Preview Nail Art"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : result == null
              ? const Center(
                  child: Text("Gagal memproses nail art"),
                )
              : Column(
                  children: [
                    const SizedBox(height: 16),

                    /// PREVIEW IMAGE
                    Expanded(
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.memory(
                            img.encodePng(result!),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// INFO
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.brush,
                              color: Colors.pink),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Rekomendasi untuk acara: ${widget.nailArt.event}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// BUTTON SIMPAN (DUMMY)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text("Simpan Hasil"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          minimumSize:
                              const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Fitur simpan akan ditambahkan",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
