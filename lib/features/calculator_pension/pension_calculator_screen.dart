import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PensionCalculatorScreen extends StatefulWidget {
  const PensionCalculatorScreen({super.key});

  @override
  State<PensionCalculatorScreen> createState() =>
      _PensionCalculatorScreenState();
}

class _PensionCalculatorScreenState extends State<PensionCalculatorScreen> {
  final _salaryController = TextEditingController();
  final _experienceController = TextEditingController();
  final _ageController = TextEditingController();

  double _estimatedPension = 0.0;
  bool _showResult = false;
  List<Map<String, dynamic>> _history = [];

  // Данные 2026 года
  static const double spk = 156.76;
  static const double fixedPayment = 9584.69;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonData = prefs.getString('pension_history');
    if (jsonData != null) {
      setState(() {
        _history = List<Map<String, dynamic>>.from(json.decode(jsonData));
      });
    }
  }

  Future<void> _saveHistory(
    double pension,
    double salary,
    int years,
    int age,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    _history.insert(0, {
      'date': DateTime.now().toString().substring(0, 16),
      'pension': pension.round(),
      'salary': salary.round(),
      'years': years,
      'age': age,
    });
    if (_history.length > 15) _history.removeLast();
    await prefs.setString('pension_history', json.encode(_history));
  }

  void _calculate() {
    final salary =
        double.tryParse(
          _salaryController.text.replaceAll(' ', '').replaceAll(',', '.'),
        ) ??
        0.0;
    final years =
        int.tryParse(_experienceController.text.replaceAll(' ', '')) ?? 0;
    final age = int.tryParse(_ageController.text.replaceAll(' ', '')) ?? 0;

    if (salary <= 0 || years <= 0 || age <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля корректно')),
      );
      return;
    }

    double ipkPerYear = 10.0 * (salary / 248250).clamp(0.0, 1.0);
    double totalIpk = ipkPerYear * years;
    double pension = (totalIpk * spk) + fixedPayment;

    setState(() {
      _estimatedPension = pension.roundToDouble();
      _showResult = true;
    });

    _saveHistory(pension, salary, years, age);
  }

  void _reset() {
    _salaryController.clear();
    _experienceController.clear();
    _ageController.clear();
    setState(() {
      _estimatedPension = 0.0;
      _showResult = false;
    });
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const Text(
                'История расчётов',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _history.isEmpty
                    ? const Center(child: Text('История пока пуста'))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final item = _history[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.calendar_today),
                              title: Text('${item['pension']} ₽ / месяц'),
                              subtitle: Text(
                                '${item['date']} • ${item['salary']} ₽ • ${item['years']} лет • возраст ${item['age']}',
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // закрыть историю
                    Navigator.pop(context); // вернуться в главное меню
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Вернуться в главное меню',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор пенсии'),
        backgroundColor: Colors.blue[700],
        titleTextStyle: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        elevation: 4,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Рассчитайте примерную пенсию',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Возраст (лет)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _salaryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Среднемесячная зарплата (руб.)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _experienceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Страховой стаж (лет)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 40),

              // Две объёмные кнопки
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _calculate,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Рассчитать',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _reset,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: Colors.grey[700],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Сбросить',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              if (_showResult)
                Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          '≈ ${_estimatedPension.toStringAsFixed(0)} ₽ / месяц',
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Примерная страховая пенсия по старости'),
                        const SizedBox(height: 16),
                        const Text(
                          'Это примерный расчёт.\nДля точных данных обратитесь в Социальный фонд.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              if (_history.isNotEmpty)
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _showHistory,
                    icon: const Icon(Icons.history),
                    label: const Text(
                      'История расчётов',
                      style: TextStyle(fontSize: 20),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _experienceController.dispose();
    _ageController.dispose();
    super.dispose();
  }
}
