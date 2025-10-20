import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini ChatBot',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ChatBotPage(),
    );
  }
}

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];

  // 🔑 Replace with your real API key from Google AI Studio
  final String _apiKey = "AIzaSyDQOQkrJUbOjqSv_xyuRKMsChFcGhmcrlU";

  // ✅ Use a model available in your account
  final String _model = "gemini-2.5-flash";

  // 📩 Send user message to Gemini API
  Future<void> _sendMessage(String message) async {
    if (message.isEmpty) return;

    setState(() {
      _messages.add("You: $message");
    });
    _controller.clear();

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1/models/$_model:generateContent?key=$_apiKey",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "contents": [
            {
              "parts": [
                {"text": message},
              ],
            },
          ],
          // optional tuning
          "generationConfig": {"temperature": 0.7, "maxOutputTokens": 150},
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final answer =
            data["candidates"][0]["content"]["parts"][0]["text"] ?? "No reply";

        setState(() {
          _messages.add("Bot: $answer");
        });
      } else {
        setState(() {
          _messages.add(
            "❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}",
          );
        });
      }
    } catch (e) {
      setState(() {
        _messages.add("⚠️ Network Error: $e");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gemini ChatBot")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.startsWith("You:");
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          isUser
                              ? Colors.blueAccent.withOpacity(0.8)
                              : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      msg,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type your message...",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => _sendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
