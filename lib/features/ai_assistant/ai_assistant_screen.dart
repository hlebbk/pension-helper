import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  // ←←← ВСТАВЬ СЮДА СВОЙ GROQ API КЛЮЧ ←←←
  final String _groqApiKey =
      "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";

  final String _apiUrl = "https://api.groq.com/openai/v1/chat/completions";

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _addMessage(
      'assistant',
      'Здравствуйте! 👋\n\n'
          'Я Groq — быстрый ИИ-помощник.\n\n'
          'Могу помогать с вопросами о пенсии, льготах, госуслугах, здоровье и документах.\n\n'
          'Чем могу помочь сегодня?',
    );
  }

  void _addMessage(String role, String content) {
    setState(() {
      _messages.add({'role': role, 'content': content});
    });
  }

  Future<void> _sendMessage() async {
    final userText = _messageController.text.trim();
    if (userText.isEmpty || _isLoading) return;

    _addMessage('user', userText);
    _messageController.clear();
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile", // хорошая и быстрая модель
          "messages": [
            {
              "role": "system",
              "content":
                  "Ты дружелюбный и полезный помощник для пенсионеров в России. Отвечай просто, понятно и с уважением. Используй русский язык.",
            },
            {"role": "user", "content": userText},
          ],
          "temperature": 0.7,
          "max_tokens": 800,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiReply = data['choices'][0]['message']['content'] as String;

        _addMessage('assistant', aiReply.trim());
      } else {
        _addMessage(
          'assistant',
          'Ошибка сервера Groq (${response.statusCode}).\nПопробуйте ещё раз.',
        );
        print('Groq Error: ${response.body}');
      }
    } catch (e) {
      _addMessage(
        'assistant',
        'Не удалось подключиться к Groq.\n\n'
            'Проверьте интернет и попробуйте снова.',
      );
      print('Groq connection error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Groq Помощник'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue[700] : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      msg['content']!,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.4,
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Напишите свой вопрос...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.send, size: 28),
                  color: Colors.blue[700],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
