import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class MedicineReminderScreen extends StatefulWidget {
  const MedicineReminderScreen({super.key});

  @override
  State<MedicineReminderScreen> createState() => _MedicineReminderScreenState();
}

class _MedicineReminderScreenState extends State<MedicineReminderScreen> {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  List<bool> _selectedDays = List.generate(7, (_) => false);
  List<Medicine> _medicines = [];

  @override
  void initState() {
    super.initState();
    tz_data.initializeTimeZones();
    _initNotifications();
    _loadMedicines();
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {},
    );

    // Запрашиваем разрешение на уведомления (Android 13+)
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('medicines');
    if (jsonString != null) {
      setState(() {
        _medicines = (json.decode(jsonString) as List)
            .map((item) => Medicine.fromJson(item))
            .toList();
      });
    }
  }

  Future<void> _saveMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = json.encode(
      _medicines.map((m) => m.toJson()).toList(),
    );
    await prefs.setString('medicines', jsonString);
  }

  Future<void> _scheduleNotification(Medicine medicine) async {
    final now = tz.TZDateTime.now(tz.local);
    final int baseId = medicine.name.hashCode;

    for (int i = 0; i < 7; i++) {
      if (!medicine.selectedDays[i]) continue;

      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        medicine.time.hour,
        medicine.time.minute,
      );

      // Рассчитываем правильный день
      int daysToAdd = (i - (now.weekday - 1) + 7) % 7;
      if (daysToAdd == 0 && scheduledDate.isBefore(now)) {
        daysToAdd = 7;
      }
      scheduledDate = scheduledDate.add(Duration(days: daysToAdd));

      await _notifications.zonedSchedule(
        id: baseId + i,
        title: 'Время принимать лекарство',
        body: '${medicine.name} — ${medicine.dosage}',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'medicine_channel',
            'Напоминания о лекарствах',
            importance: Importance.max,
            priority: Priority.max,
            enableVibration: true,
            playSound: true,
            channelShowBadge: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode
            .exactAllowWhileIdle, // Важно для точного времени
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> _addMedicine() async {
    if (_nameController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Введите название лекарства')),
        );
      }
      return;
    }

    final medicine = Medicine(
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim().isEmpty
          ? "1 таблетка"
          : _dosageController.text.trim(),
      time: _selectedTime,
      selectedDays: List.from(_selectedDays),
    );

    setState(() => _medicines.add(medicine));
    await _saveMedicines();
    await _scheduleNotification(medicine);

    _nameController.clear();
    _dosageController.clear();
    setState(() => _selectedDays = List.generate(7, (_) => false));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Лекарство добавлено и уведомление настроено'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Напоминания о лекарствах'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Новое лекарство',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  labelText: 'Название лекарства',
                  hintText: 'Например: Аспирин',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _dosageController,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  labelText: 'Дозировка',
                  hintText: 'Например: 1 таблетка',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                'Время приёма',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                  );
                  if (picked != null) setState(() => _selectedTime = picked);
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Выбранное время',
                        style: TextStyle(fontSize: 20),
                      ),
                      Text(
                        _selectedTime.format(context),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Дни приёма',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(7, (index) {
                  final days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
                  return FilterChip(
                    label: Text(
                      days[index],
                      style: const TextStyle(fontSize: 18),
                    ),
                    selected: _selectedDays[index],
                    selectedColor: Colors.teal,
                    checkmarkColor: Colors.white,
                    backgroundColor: Colors.grey[200],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onSelected: (val) =>
                        setState(() => _selectedDays[index] = val),
                  );
                }),
              ),

              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => setState(
                  () => _selectedDays = [
                    false,
                    false,
                    false,
                    false,
                    false,
                    true,
                    true,
                  ],
                ),
                icon: const Icon(Icons.weekend, size: 28),
                label: const Text(
                  'Только выходные',
                  style: TextStyle(fontSize: 20),
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 72,
                child: ElevatedButton(
                  onPressed: _addMedicine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 6,
                  ),
                  child: const Text(
                    'Добавить лекарство',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              if (_medicines.isNotEmpty)
                const Text(
                  'Добавленные лекарства',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

              const SizedBox(height: 16),

              ..._medicines.map(
                (med) => Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Icon(
                      Icons.medication,
                      color: Colors.teal,
                      size: 50,
                    ),
                    title: Text(med.name, style: const TextStyle(fontSize: 22)),
                    subtitle: Text(
                      '${med.dosage} • ${med.time.format(context)}\n${med.getDaysString()}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 32,
                      ),
                      onPressed: () {
                        setState(() => _medicines.remove(med));
                        _saveMedicines();
                      },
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
}

// Класс Medicine
class Medicine {
  final String name;
  final String dosage;
  final TimeOfDay time;
  final List<bool> selectedDays;

  Medicine({
    required this.name,
    required this.dosage,
    required this.time,
    required this.selectedDays,
  });

  String getDaysString() {
    final days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    final selected = <String>[];
    for (int i = 0; i < 7; i++) {
      if (selectedDays[i]) selected.add(days[i]);
    }
    return selected.isEmpty ? 'Ежедневно' : selected.join(', ');
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'dosage': dosage,
    'hour': time.hour,
    'minute': time.minute,
    'selectedDays': selectedDays,
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    name: json['name'],
    dosage: json['dosage'],
    time: TimeOfDay(hour: json['hour'], minute: json['minute']),
    selectedDays: List<bool>.from(json['selectedDays']),
  );
}
