import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  late final GenerativeModel _model;
  late final ChatSession _chat;

  @override
  void initState() {
    super.initState();
    _initializeGemini();
  }

  Future<void> _initializeGemini() async {
    await dotenv.load(); // Загружаем .env файл

    final apiKey = dotenv.env['GEMINI_API_KEY'];

    if (apiKey == null || apiKey.isEmpty) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': 'Ошибка: GEMINI_API_KEY не найден в файле .env',
        });
      });
      return;
    }

    try {
      _model = GenerativeModel(
        model: 'gemini-2.5-flash', // актуальная модель на 2026 год
        apiKey: apiKey,
      );

      _chat = _model.startChat();

      setState(() {
        _messages.add({
          'role': 'assistant',
          'content':
              'Здравствуйте! 👋\n\n'
              'Я ваш ИИ-помощник для пенсионеров.\n\n'
              'Можете спрашивать меня о:\n'
              '• пенсии и перерасчётах\n'
              '• льготах и выплатах\n'
              '• госуслугах и документах\n'
              '• здоровье и лекарствах\n\n'
              'Чем могу помочь сегодня?',
        });
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content':
              'Не удалось подключиться к Gemini.\nПроверьте интернет и ключ.',
        });
      });
    }
  }

  Future<void> _sendMessage() async {
    final userText = _messageController.text.trim();
    if (userText.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'role': 'user', 'content': userText});
      _isLoading = true;
    });

    _messageController.clear();

    try {
      final response = await _chat.sendMessage(Content.text(userText));
      final aiReply = response.text?.trim() ?? 'Извините, не смог ответить.';

      setState(() {
        _messages.add({'role': 'assistant', 'content': aiReply});
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content':
              'Ошибка соединения с Gemini.\nПроверьте интернет и попробуйте ещё раз.',
        });
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('ИИ Помощник'),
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
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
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
                          child: CircularProgressIndicator(strokeWidth: 2),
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
