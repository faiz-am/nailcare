import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../models/nail_art.dart';
import '../services/nail_art_overlay_service.dart';
import '../services/nail_art_mask_service.dart';
import '../services/history_service.dart';
import '../services/auth_service.dart';

class LayoutPage extends StatefulWidget {
  final File originalImage;   // FOTO KUKU USER
  final img.Image userMask;   // MASK KUKU USER
  final NailArt nailArt;      // NAIL ART TERPILIH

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
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _process();
  }

  // ================= PROSES DOUBLE SEGMENTATION =================
  Future<void> _process() async {
    try {
      // 1️⃣ LOAD IMAGE NAIL ART (ASSET)
      final data = await rootBundle.load(widget.nailArt.image);
      final nailArtImage =
          img.decodeImage(data.buffer.asUint8List())!;

      // 2️⃣ BUAT MASK NAIL ART
      final nailArtMask =
          NailArtMaskService.extract(nailArtImage);

      // 3️⃣ OVERLAY KE KUKU USER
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

  // ================= SIMPAN KE BACKEND =================
  Future<void> _saveResult() async {
    if (result == null) return;

    setState(() => saving = true);

    try {
      // CEK LOGIN
      final token = await AuthService.getToken();
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Silakan login ulang")),
        );
        return;
      }

      // SIMPAN KE FILE TEMP
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/result.png');
      await file.writeAsBytes(img.encodePng(result!));

      // UPLOAD KE BACKEND
      final success = await HistoryService.saveHistory(file);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? "✅ Hasil berhasil disimpan"
                : "❌ Gagal menyimpan hasil",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => saving = false);
  }

  // ================= UI =================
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
                  child: Text("❌ Gagal memproses nail art"),
                )
              : Column(
                  children: [
                    const SizedBox(height: 16),

                    // ===== PREVIEW IMAGE =====
                    Expanded(
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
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

                    // ===== INFO =====
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.brush, color: Colors.pink),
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

                    // ===== BUTTON SIMPAN =====
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton.icon(
                        icon: saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(
                          saving ? "Menyimpan..." : "Simpan Hasil",
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          minimumSize:
                              const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: saving ? null : _saveResult,
                      ),
                    ),
                  ],
                ),
    );
  }
}
