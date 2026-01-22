import 'dart:io';
import 'package:flutter/material.dart';

class DetailRiwayatPage extends StatelessWidget {
  final Map data;

  const DetailRiwayatPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Riwayat")),
      body: Column(
        children: [
          Expanded(
            child: Image.file(
              File(data["image"]),
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text("Shape: ${data["shape"]}"),
                const SizedBox(height: 8),
                Text("Tanggal: ${data["date"]}"),
              ],
            ),
          )
        ],
      ),
    );
  }
}
