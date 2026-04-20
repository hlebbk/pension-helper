import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  String _relativeName = 'Близкий человек';
  String _relativePhone = '';

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _relativeName = prefs.getString('sos_name') ?? 'Близкий человек';
      _relativePhone = prefs.getString('sos_phone') ?? '';
    });
  }

  Future<void> _saveData(String name, String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sos_name', name);
    await prefs.setString('sos_phone', phone);
    setState(() {
      _relativeName = name;
      _relativePhone = phone;
    });
  }

  Future<void> _callNumber(String phone) async {
    final Uri url = Uri.parse('tel:$phone');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось совершить звонок')),
        );
      }
    }
  }

  Future<void> _sendSms() async {
    if (_relativePhone.isEmpty) {
      _showEnterPhoneDialog();
      return;
    }
    final Uri url = Uri.parse(
      'sms:$_relativePhone?body=Мне плохо! Срочно нужна помощь. Я нахожусь дома.',
    );
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось отправить SMS')),
        );
      }
    }
  }

  void _showEnterPhoneDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Номер не указан'),
        content: const Text('Добавьте номер телефона близкого человека.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  Future<void> _editRelativeContact() async {
    final nameController = TextEditingController(
      text: _relativeName == 'Близкий человек' ? '' : _relativeName,
    );
    final phoneController = TextEditingController(text: _relativePhone);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Контакт для SOS'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Имя контакта'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Номер телефона'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              String name = nameController.text.trim();
              String phone = phoneController.text.trim().replaceAll(' ', '');
              if (name.isNotEmpty && phone.isNotEmpty) {
                _saveData(name, phone);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Заполните оба поля')),
                );
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPhone = _relativePhone.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Мне плохо! SOS'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        // Главное исправление — добавили прокрутку
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Большая красная кнопка
            GestureDetector(
              onTap: () => _callNumber('103'),
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.red[700],
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emergency, size: 70, color: Colors.white),
                    SizedBox(height: 8),
                    Text(
                      'Мне плохо!',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Вызвать скорую 103',
                      style: TextStyle(fontSize: 20, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Вызвать экстренную службу',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                _buildEmergencyButton(
                  'Скорая',
                  '103',
                  Colors.red,
                  Icons.medical_services,
                ),
                const SizedBox(width: 12),
                _buildEmergencyButton(
                  'Полиция',
                  '102',
                  Colors.blue,
                  Icons.local_police,
                ),
                const SizedBox(width: 12),
                _buildEmergencyButton(
                  'МЧС',
                  '101',
                  Colors.orange,
                  Icons.fire_truck,
                ),
              ],
            ),

            const SizedBox(height: 40),

            const Text(
              'Или быстро связаться с близкими',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _editRelativeContact,
                icon: const Icon(Icons.edit),
                label: const Text('Изменить контакт'),
              ),
            ),

            const SizedBox(height: 8),

            _buildActionButton(
              icon: Icons.phone,
              title: 'Позвонить $_relativeName',
              subtitle: hasPhone ? _relativePhone : 'Номер не указан',
              color: Colors.green,
              onTap: () => _callNumber(_relativePhone),
            ),

            const SizedBox(height: 12),

            _buildActionButton(
              icon: Icons.message,
              title: 'Отправить SMS',
              subtitle: hasPhone ? 'Сообщение "Мне плохо"' : 'Номер не указан',
              color: Colors.orange,
              onTap: _sendSms,
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyButton(
    String label,
    String number,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _callNumber(number),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                number,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 32),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
