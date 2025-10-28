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
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFF1F3F6),
      ),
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

  final String _apiKey = "AIzaSyBehFpoBypr2vebIQrAiQgohK2LgHbuRJ4";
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
      "https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "contents": [
            {
              "role": "user",
              "parts": [
                {
                  "text":
                      "Give a short, clear, and professional reply (2 sentences max) with no metadata: $message",
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        String extractText(dynamic json) {
          if (json == null) return "";
          if (json is Map) {
            if (json["text"] is String) return json["text"];
            return json.values.map(extractText).join("\n");
          } else if (json is List) {
            return json.map(extractText).join("\n");
          } else if (json is String) {
            return json;
          }
          return "";
        }

        String answer = extractText(data).trim();

        String cleanedAnswer =
            answer
                .replaceAll(RegExp(r'\\|\*|#+'), '')
                .replaceAll(
                  RegExp(
                    r'\b(model|STOP|TEXT|gemini[\w\.\-]*|[A-Za-z0-9_-]{8,})\b',
                    caseSensitive: false,
                  ),
                  '',
                )
                .replaceAll(RegExp(r'[-_]{2,}'), '')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();

        if (cleanedAnswer.isEmpty) {
          cleanedAnswer = "⚠ No clear reply found.";
        }

        setState(() {
          _messages.add("Bot: $cleanedAnswer");
          _isSending = false;
        });
      } else {
        setState(() {
          _messages.add("❌ Error: ${response.body}");
          _isSending = false;
        });
      }
    } catch (e) {
      setState(() {
        _messages.add("⚠ Network Error: $e");
        _isSending = false;
      });
    }

    _scrollToBottom();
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
    final List<Color> gradientColors = [
      const Color.fromRGBO(38, 1, 243, 1),
      const Color.fromRGBO(23, 1, 223, 1),
      const Color.fromRGBO(136, 2, 224, 1),
      const Color.fromRGBO(231, 3, 220, 0.702),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "AI Assistant",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(38, 1, 243, 1),
        elevation: 5,
      ),
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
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
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors:
                                isUser
                                    ? [
                                      Colors.blueAccent,
                                      Colors.lightBlueAccent,
                                    ]
                                    : [Colors.white, Colors.grey.shade200],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(2, 3),
                            ),
                          ],
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(isUser ? 10 : 0),
                            topRight: Radius.circular(isUser ? 0 : 10),
                            bottomLeft: const Radius.circular(10),
                            bottomRight: const Radius.circular(10),
                          ),
                        ),
                        child: Text(
                          msg
                              .replaceFirst("You: ", "")
                              .replaceFirst("Bot: ", ""),
                          style: TextStyle(
                            color: isUser ? Colors.white : Colors.black87,
                            fontSize: 16,
                            fontWeight:
                                isUser ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(25),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: "Type your message...",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: _sendMessage,
                        enabled: !_isSending,
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor:
                          _isSending
                              ? Colors.grey
                              : const Color.fromRGBO(38, 1, 243, 1),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed:
                            _isSending
                                ? null
                                : () => _sendMessage(_controller.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
