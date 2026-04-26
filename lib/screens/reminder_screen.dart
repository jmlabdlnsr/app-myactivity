import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/reminder_provider.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReminderProvider>().fetchReminders();
    });
  }

  void _showReminderDialog([Reminder? reminder]) {
    final titleController = TextEditingController(text: reminder?.title);
    final timeController = TextEditingController(text: reminder?.reminderTime);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reminder == null ? 'Tambah Pengingat' : 'Edit Pengingat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Judul')),
            const SizedBox(height: 8),
            TextField(
              controller: timeController,
              decoration: const InputDecoration(hintText: 'Waktu (YYYY-MM-DD HH:MM:SS)'),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                );
                if (picked != null) {
                  if (context.mounted) {
                    TimeOfDay? time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null) {
                      final dt = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute);
                      timeController.text = dt.toString().split('.')[0];
                    }
                  }
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final newReminder = Reminder(
                title: titleController.text,
                reminderTime: timeController.text,
              );
              bool success;
              if (reminder == null) {
                success = await context.read<ReminderProvider>().addReminder(newReminder);
              } else {
                success = await context.read<ReminderProvider>().updateReminder(reminder.id!, newReminder);
              }
              if (success) {
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengingat')),
      body: Consumer<ReminderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.reminders.isEmpty) return const Center(child: Text('Belum ada pengingat.'));

          return RefreshIndicator(
            onRefresh: provider.fetchReminders,
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: provider.reminders.length,
              itemBuilder: (context, index) {
                final item = provider.reminders[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.alarm, color: Colors.purple),
                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item.reminderTime),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showReminderDialog(item)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => provider.deleteReminder(item.id!)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
