import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class HealthDiaryScreen extends StatefulWidget {
  const HealthDiaryScreen({super.key});

  @override
  State<HealthDiaryScreen> createState() => _HealthDiaryScreenState();
}

class _HealthDiaryScreenState extends State<HealthDiaryScreen> {
  final _upperController = TextEditingController();
  final _lowerController = TextEditingController();
  final _pulseController = TextEditingController();
  final _commentController = TextEditingController();

  List<HealthRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('health_records');
    if (jsonString != null) {
      setState(() {
        _records = (json.decode(jsonString) as List)
            .map((item) => HealthRecord.fromJson(item))
            .toList();
      });
    }
  }

  Future<void> _saveRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = json.encode(
      _records.map((r) => r.toJson()).toList(),
    );
    await prefs.setString('health_records', jsonString);
  }

  Color _getPressureColor(int upper, int lower) {
    if (upper == 0 && lower == 0) return Colors.grey;
    if (upper < 90 || lower < 60) return Colors.blue;
    if (upper > 140 || lower > 90) return Colors.red;
    if (upper > 130 || lower > 85) return Colors.orange;
    return Colors.green;
  }

  void _addRecord() {
    if (_upperController.text.isEmpty || _lowerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите верхнее и нижнее давление')),
      );
      return;
    }

    final record = HealthRecord(
      upper: int.tryParse(_upperController.text) ?? 0,
      lower: int.tryParse(_lowerController.text) ?? 0,
      pulse: int.tryParse(_pulseController.text) ?? 0,
      comment: _commentController.text.trim(),
      date: DateTime.now(),
    );

    setState(() {
      _records.insert(0, record);
    });

    _saveRecords();

    _upperController.clear();
    _lowerController.clear();
    _pulseController.clear();
    _commentController.clear();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Запись сохранена')));
  }

  void _deleteRecord(int index) {
    setState(() {
      _records.removeAt(index);
    });
    _saveRecords();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Запись удалена')));
  }

  void _showNorms() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Нормы давления и пульса',
          style: TextStyle(fontSize: 24),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Для взрослых (включая пожилых):',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              _normRow('Оптимальное', 'менее 120', 'менее 80'),
              _normRow('Нормальное', '120–129', '80–84'),
              _normRow('Повышенное', '130–139', '85–89'),
              _normRow('Высокое (гипертония)', '140 и выше', '90 и выше'),
              const Divider(height: 30),
              const Text(
                'Пульс в покое:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                '• Норма: 60–90 ударов в минуту',
                style: TextStyle(fontSize: 18),
              ),
              const Text(
                '• Для пожилых людей часто нормально 70–85',
                style: TextStyle(fontSize: 17, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              const Text(
                'Важно: Если давление выше 140/90 несколько раз — обязательно обратитесь к врачу.',
                style: TextStyle(fontSize: 17, color: Colors.red),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  Widget _normRow(String title, String upper, String lower) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18))),
          Text(
            '$upper / $lower',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Дневник здоровья'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Новая запись',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _upperController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 26),
                      decoration: InputDecoration(
                        labelText: 'Верхнее давление',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding: const EdgeInsets.all(20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _lowerController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 26),
                      decoration: InputDecoration(
                        labelText: 'Нижнее давление',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding: const EdgeInsets.all(20),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _pulseController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 26),
                decoration: InputDecoration(
                  labelText: 'Пульс (ударов в минуту)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _commentController,
                maxLines: 3,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  labelText: 'Самочувствие / комментарий',
                  hintText: 'Как вы себя чувствуете?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              const SizedBox(height: 32),

              // Кнопка "Узнать норму"
              SizedBox(
                width: double.infinity,
                height: 60,
                child: OutlinedButton.icon(
                  onPressed: _showNorms,
                  icon: const Icon(Icons.info_outline, size: 28),
                  label: const Text(
                    'Узнать норму давления и пульса',
                    style: TextStyle(fontSize: 20),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.green[700]!),
                    foregroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Кнопка "Сохранить запись"
              SizedBox(
                width: double.infinity,
                height: 72,
                child: ElevatedButton(
                  onPressed: _addRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 6,
                  ),
                  child: const Text(
                    'Сохранить запись',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              if (_records.isNotEmpty)
                const Text(
                  'История измерений',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              const SizedBox(height: 16),

              ..._records.asMap().entries.map((entry) {
                final index = entry.key;
                final record = entry.value;
                final color = _getPressureColor(record.upper, record.lower);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.favorite, color: color, size: 32),
                                const SizedBox(width: 12),
                                Text(
                                  '${record.upper}/${record.lower}',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                const Text(
                                  ' мм рт.ст.',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 32,
                              ),
                              onPressed: () => _deleteRecord(index),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${record.pulse} ударов в минуту',
                          style: const TextStyle(fontSize: 20),
                        ),
                        if (record.comment.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            record.comment,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          DateFormat('dd.MM.yyyy   HH:mm').format(record.date),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class HealthRecord {
  final int upper;
  final int lower;
  final int pulse;
  final String comment;
  final DateTime date;

  HealthRecord({
    required this.upper,
    required this.lower,
    required this.pulse,
    required this.comment,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'upper': upper,
    'lower': lower,
    'pulse': pulse,
    'comment': comment,
    'date': date.toIso8601String(),
  };

  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
    upper: json['upper'],
    lower: json['lower'],
    pulse: json['pulse'],
    comment: json['comment'] ?? '',
    date: DateTime.parse(json['date']),
  );
}
