import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../providers/schedule_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_widgets.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScheduleProvider>().fetchSchedules();
    });
  }

  void _showScheduleDialog([Schedule? schedule]) {
    final courseController = TextEditingController(text: schedule?.courseName);
    final dayController = TextEditingController(text: schedule?.day);
    final startController = TextEditingController(text: schedule?.startTime);
    final endController = TextEditingController(text: schedule?.endTime);
    final locController = TextEditingController(text: schedule?.location);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 24,
          left: 24,
          right: 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusExtraLarge)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    schedule == null ? 'Tambah Jadwal Baru' : 'Edit Jadwal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: AppConstants.backgroundColor,
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: courseController,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  prefixIcon: Icon(LucideIcons.bookOpen, size: 20),
                  hintText: 'Contoh: Algoritma & Struktur Data',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: dayController,
                      decoration: const InputDecoration(
                        labelText: 'Hari',
                        prefixIcon: Icon(LucideIcons.calendar, size: 20),
                        hintText: 'Senin',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: locController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi',
                        prefixIcon: Icon(LucideIcons.mapPin, size: 20),
                        hintText: 'Ruang 402',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: startController,
                      decoration: const InputDecoration(
                        labelText: 'Mulai',
                        prefixIcon: Icon(LucideIcons.clock, size: 20),
                        hintText: '08:00',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: endController,
                      decoration: const InputDecoration(
                        labelText: 'Selesai',
                        prefixIcon: Icon(LucideIcons.clock, size: 20),
                        hintText: '10:00',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (courseController.text.isEmpty) return;
                  final newSchedule = Schedule(
                    courseName: courseController.text,
                    day: dayController.text,
                    startTime: startController.text,
                    endTime: endController.text,
                    location: locController.text,
                  );
                  bool success;
                  if (schedule == null) {
                    success = await context.read<ScheduleProvider>().addSchedule(newSchedule);
                  } else {
                    success = await context.read<ScheduleProvider>().updateSchedule(schedule.id!, newSchedule);
                  }
                  if (success && mounted) Navigator.pop(context);
                },
                child: Text(schedule == null ? 'Tambah Jadwal' : 'Simpan Perubahan'),
              ),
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
        title: const Text('Jadwal Kuliah'),
        scrolledUnderElevation: 0,
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.schedules.isEmpty) {
            return EmptyState(
              title: 'Jadwal Masih Kosong',
              subtitle: 'Kamu belum memiliki jadwal kuliah yang terdaftar.',
              icon: LucideIcons.calendarDays,
              onAction: () => _showScheduleDialog(),
              actionLabel: 'Tambah Jadwal',
            );
          }

          return RefreshIndicator(
            onRefresh: provider.fetchSchedules,
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: provider.schedules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = provider.schedules[index];
                return _buildScheduleCard(item);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showScheduleDialog(),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }

  Widget _buildScheduleCard(Schedule item) {
    return CustomCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _showScheduleDialog(item),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.day.length > 3 ? item.day.substring(0, 3).toUpperCase() : item.day.toUpperCase(),
                      style: const TextStyle(
                        color: AppConstants.primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.courseName,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppConstants.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(LucideIcons.clock, size: 14, color: AppConstants.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '${item.startTime} - ${item.endTime}',
                          style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 16),
                        Icon(LucideIcons.mapPin, size: 14, color: AppConstants.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          item.location,
                          style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _buildScheduleActions(item),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleActions(Schedule item) {
    return PopupMenuButton(
      icon: const Icon(LucideIcons.moreVertical, size: 18, color: AppConstants.textLight),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        PopupMenuItem(
          onTap: () => WidgetsBinding.instance.addPostFrameCallback((_) => _showScheduleDialog(item)),
          child: const Row(
            children: [
              Icon(LucideIcons.pencil, size: 16),
              SizedBox(width: 12),
              Text('Edit'),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () => context.read<ScheduleProvider>().deleteSchedule(item.id!),
          child: const Row(
            children: [
              Icon(LucideIcons.trash2, size: 16, color: AppConstants.error),
              SizedBox(width: 12),
              Text('Hapus', style: TextStyle(color: AppConstants.error)),
            ],
          ),
        ),
      ],
    );
  }
}
