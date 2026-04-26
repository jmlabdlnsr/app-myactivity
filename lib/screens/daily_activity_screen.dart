import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/daily_activity_provider.dart';

class DailyActivityScreen extends StatefulWidget {
  const DailyActivityScreen({super.key});

  @override
  State<DailyActivityScreen> createState() => _DailyActivityScreenState();
}

class _DailyActivityScreenState extends State<DailyActivityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyActivityProvider>().fetchActivities();
    });
  }

  void _showActivityDialog([DailyActivity? activity]) {
    final titleController = TextEditingController(text: activity?.activityTitle);
    final descController = TextEditingController(text: activity?.description);
    final dateController = TextEditingController(text: activity?.activityDate);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(activity == null ? 'Catat Aktivitas' : 'Edit Aktivitas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Judul Aktivitas')),
            const SizedBox(height: 8),
            TextField(controller: descController, decoration: const InputDecoration(hintText: 'Deskripsi')),
            const SizedBox(height: 8),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(hintText: 'Tanggal (YYYY-MM-DD)'),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                );
                if (picked != null) {
                  dateController.text = picked.toString().split(' ')[0];
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final newActivity = DailyActivity(
                activityTitle: titleController.text,
                description: descController.text,
                activityDate: dateController.text,
              );
              bool success;
              if (activity == null) {
                success = await context.read<DailyActivityProvider>().addActivity(newActivity);
              } else {
                success = await context.read<DailyActivityProvider>().updateActivity(activity.id!, newActivity);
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
      appBar: AppBar(title: const Text('Aktivitas Harian')),
      body: Consumer<DailyActivityProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.activities.isEmpty) return const Center(child: Text('Belum ada aktivitas.'));

          return RefreshIndicator(
            onRefresh: provider.fetchActivities,
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: provider.activities.length,
              itemBuilder: (context, index) {
                final item = provider.activities[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.history, color: Colors.green),
                    title: Text(item.activityTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.activityDate}\n${item.description}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showActivityDialog(item)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => provider.deleteActivity(item.id!)),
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
        onPressed: () => _showActivityDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
