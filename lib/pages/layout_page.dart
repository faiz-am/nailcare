import 'dart:io';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';

import '../services/history_service.dart';

class LayoutPage extends StatefulWidget {
  final String baseImagePath;
  final String nailArtImage; // asset path
  final String selectedShape;

  const LayoutPage({
    super.key,
    required this.baseImagePath,
    required this.nailArtImage,
    required this.selectedShape,
  });

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  ScreenshotController screenshotController = ScreenshotController();

  Offset position = const Offset(120, 250);
  double scale = 1;
  double rotation = 0;
  bool isDeleted = false;

  Future<void> _saveLayout() async {
    final imageBytes = await screenshotController.capture();
    if (imageBytes == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        "layout_${DateTime.now().millisecondsSinceEpoch}.png";
    final file = File("${dir.path}/$fileName");

    await file.writeAsBytes(imageBytes);

    await HistoryService.saveHistory({
      "image": file.path,
      "shape": widget.selectedShape,
      "date": DateTime.now().toString(),
      "nailArt": widget.nailArtImage,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Layout berhasil disimpan")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Atur Nail Art"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveLayout,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Screenshot(
              controller: screenshotController,
              child: Stack(
                children: [
                  Image.file(
                    File(widget.baseImagePath),
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),

                  if (!isDeleted)
                    Positioned(
                      left: position.dx,
                      top: position.dy,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            position += details.delta;
                          });
                        },
                        child: Transform.rotate(
                          angle: rotation,
                          child: Transform.scale(
                            scale: scale,
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Image.asset(
                                  widget.nailArtImage,
                                  width: 140,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isDeleted = true;
                                    });
                                  },
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 🔥 CONTROL BUTTONS
          if (!isDeleted)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey[200],
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        scale += 0.1;
                      });
                    },
                    child: const Text("Zoom +"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        scale =
                            scale > 0.2 ? scale - 0.1 : scale;
                      });
                    },
                    child: const Text("Zoom -"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        rotation += 0.2;
                      });
                    },
                    child: const Text("Rotate"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
