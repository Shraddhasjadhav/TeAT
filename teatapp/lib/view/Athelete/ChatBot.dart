// AIzaSyDQOQkrJUbOjqSv_xyuRKMsChFcGhmcrlU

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
      debugShowCheckedModeBanner: false,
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
  final ScrollController _scrollController = ScrollController();
  final List<String> _messages = [];

  bool _isSending = false;

  // 🔑 Replace with your real API key from Google AI Studio
  final String _apiKey = "AIzaSyDZapgGL2vMDS9ThsRDtfUcQJwq2gDe5Bw";

  // ✅ Use a model available in your account
  final String _model = "gemini-2.5-flash";

  Future<void> _sendMessage(String message) async {
    if (message.isEmpty || _isSending) return;

    setState(() {
      _messages.add("You: $message");
      _isSending = true;
    });
    _controller.clear();
    _scrollToBottom();

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1/models/$_model:generateContent?key=$_apiKey",
    );

    try {
      final response = await http
          .post(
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
              "generationConfig": {"temperature": 0.7, "maxOutputTokens": 150},
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final answer =
            (data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"]) ??
            "No reply";

        setState(() {
          _messages.add("Bot: $answer");
          _isSending = false;
        });
        _scrollToBottom();
      } else {
        setState(() {
          _messages.add(
            "❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}",
          );
          _isSending = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      setState(() {
        _messages.add("⚠️ Network Error: $e");
        _isSending = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gemini ChatBot")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          isUser
                              ? Colors.blueAccent.withOpacity(0.8)
                              : Colors.grey.shade300,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(isUser ? 10 : 0),
                        topRight: Radius.circular(isUser ? 0 : 10),
                        bottomLeft: const Radius.circular(10),
                        bottomRight: const Radius.circular(10),
                      ),
                    ),
                    child: Text(
                      msg.replaceFirst("You: ", "").replaceFirst("Bot: ", ""),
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
                    enabled: !_isSending,
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  icon: Icon(
                    Icons.send,
                    color: _isSending ? Colors.grey : Colors.blue,
                  ),
                  onPressed:
                      _isSending ? null : () => _sendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
