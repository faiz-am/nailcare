import 'package:flutter/material.dart';
import '../services/chat_service.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, String>> messages = [];

  bool isSending = false; // 🔥 kontrol kirim

  Future<void> sendMessage() async {
    if (isSending) return; // 🔥 cegah spam
    String text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"role": "user", "text": text});
      isSending = true; // 🔥 disable kirim
    });

    _controller.clear();

    try {
      String reply = await ChatService.sendMessage(text);

      setState(() {
        messages.add({"role": "bot", "text": reply});
        isSending = false; // 🔥 aktif lagi setelah balasan
      });
    } catch (e) {
      setState(() {
        messages.add({"role": "bot", "text": "Terjadi kesalahan"});
        isSending = false;
      });
    }
  }

  Widget buildMessage(Map<String, String> msg) {
    bool isUser = msg["role"] == "user";

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: isUser ? Colors.pink : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          msg["text"] ?? "",
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Beauty Assistant"),
        backgroundColor: Colors.pink,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: messages.map(buildMessage).toList(),
            ),
          ),

          // 🔥 Loading kecil saat menunggu balasan
          if (isSending)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: CircularProgressIndicator(),
            ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !isSending, // 🔥 disable input
                    decoration: const InputDecoration(
                      hintText: "Ketik pertanyaan...",
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.send,
                    color: isSending
                        ? Colors.grey // 🔥 jadi abu saat disabled
                        : Colors.pink,
                  ),
                  onPressed:
                      isSending ? null : sendMessage, // 🔥 disable tombol
                )
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
