import 'package:flutter/material.dart';

// Импорты всех экранов
import 'features/calculator_pension/pension_calculator_screen.dart';
import 'features/reminders_medicine/medicine_reminder_screen.dart';
import 'features/quick_call/quick_call_screen.dart';
import 'features/health_diary/health_diary_screen.dart';
import 'features/sos/sos_screen.dart';
import 'features/ai_assistant/ai_assistant_screen.dart'; // ← ИИ Помощник

void main() {
  runApp(const PensionHelperApp());
}

class PensionHelperApp extends StatelessWidget {
  const PensionHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Помощник пенсионера',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blue,
          accentColor: Colors.teal,
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 24),
          labelLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            textStyle: const TextStyle(fontSize: 28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 4,
            minimumSize: const Size(double.infinity, 80),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
        ),
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой помощник'),
        centerTitle: true,
        toolbarHeight: 90,
        titleTextStyle: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        backgroundColor: Colors.blue[700],
        elevation: 4,
        shadowColor: Colors.blue.withOpacity(0.5),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.person, size: 80, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Добрый день!',
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Чем я могу помочь сегодня?',
                style: TextStyle(fontSize: 28, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Калькулятор пенсии
              _buildFeatureCard(
                icon: Icons.calculate,
                title: 'Калькулятор пенсии',
                color: Colors.blue,
                onTap: () =>
                    _navigateTo(context, const PensionCalculatorScreen()),
              ),

              // Напоминания о лекарствах
              _buildFeatureCard(
                icon: Icons.medication,
                title: 'Напоминания о лекарствах',
                color: Colors.teal,
                onTap: () =>
                    _navigateTo(context, const MedicineReminderScreen()),
              ),

              // Быстрый звонок близким
              _buildFeatureCard(
                icon: Icons.phone_in_talk,
                title: 'Быстрый звонок близким',
                color: Colors.orange,
                onTap: () => _navigateTo(context, const QuickCallScreen()),
              ),

              // Дневник здоровья
              _buildFeatureCard(
                icon: Icons.health_and_safety,
                title: 'Дневник здоровья',
                color: Colors.green,
                onTap: () => _navigateTo(context, const HealthDiaryScreen()),
              ),

              // SOS
              _buildFeatureCard(
                icon: Icons.sos,
                title: 'Мне плохо! SOS',
                color: Colors.red,
                onTap: () => _navigateTo(context, const SosScreen()),
              ),

              // ИИ Помощник
              _buildFeatureCard(
                icon: Icons.smart_toy,
                title: 'Спросить у ИИ',
                color: Colors.purple,
                onTap: () => _navigateTo(context, const AiAssistantScreen()),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Упрощённый метод навигации
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, size: 48, color: color),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 32, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
