import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_widgets.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  void _showTaskDialog([Task? task]) {
    final titleController = TextEditingController(text: task?.title);
    final descController = TextEditingController(text: task?.description);
    final deadlineController = TextEditingController(text: task?.deadline);
    String status = task?.status ?? 'pending';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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
                      task == null ? 'Tambah Tugas Baru' : 'Edit Tugas',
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
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Tugas',
                    hintText: 'Contoh: Kerjakan Tugas Matematika',
                    prefixIcon: Icon(LucideIcons.type, size: 20),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    hintText: 'Tambahkan detail tugas...',
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(LucideIcons.alignLeft, size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: deadlineController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Tenggat Waktu',
                    prefixIcon: Icon(LucideIcons.calendar, size: 20),
                  ),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2101),
                    );
                    if (pickedDate != null) {
                      deadlineController.text = pickedDate.toString().split(' ')[0];
                    }
                  },
                ),
                const SizedBox(height: 20),
                Text('Status Tugas', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _statusChip('Pending', 'pending', status, (val) => setModalState(() => status = val)),
                    const SizedBox(width: 12),
                    _statusChip('Selesai', 'done', status, (val) => setModalState(() => status = val)),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.isEmpty) return;
                    final newTask = Task(
                      title: titleController.text,
                      description: descController.text,
                      deadline: deadlineController.text,
                      status: status,
                    );
                    bool success;
                    if (task == null) {
                      success = await context.read<TaskProvider>().addTask(newTask);
                    } else {
                      success = await context.read<TaskProvider>().updateTask(task.id!, newTask);
                    }
                    if (success && mounted) Navigator.pop(context);
                  },
                  child: Text(task == null ? 'Tambah Tugas' : 'Simpan Perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String label, String value, String current, Function(String) onSelect) {
    bool isSelected = current == value;
    Color color = value == 'done' ? AppConstants.success : AppConstants.warning;
    return InkWell(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            if (isSelected) Icon(LucideIcons.check, size: 16, color: color),
            if (isSelected) const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppConstants.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const Center(child: CircularProgressIndicator());

                if (provider.errorMessage != null) {
                  if (provider.errorMessage == 'SESSION_EXPIRED') {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      context.read<AuthProvider>().logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sesi berakhir. Silakan login kembali.'))
                      );
                    });
                    return const SizedBox.shrink();
                  }

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.alertCircle, size: 64, color: AppConstants.error),
                          const SizedBox(height: 16),
                          Text(
                            'Ups! Terjadi Kesalahan',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppConstants.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: provider.fetchTasks,
                            icon: const Icon(LucideIcons.refreshCcw, size: 18),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                final filteredTasks = provider.tasks.where((task) {
                  if (_selectedFilter == 'Semua') return true;
                  if (_selectedFilter == 'Pending') return task.status == 'pending';
                  if (_selectedFilter == 'Selesai') return task.status == 'done';
                  return true;
                }).toList();

                if (filteredTasks.isEmpty) {
                  return EmptyState(
                    title: 'Tidak Ada Tugas',
                    subtitle: 'Klik tombol di bawah untuk menambah tugas baru.',
                    icon: LucideIcons.clipboardList,
                    onAction: () => _showTaskDialog(),
                    actionLabel: 'Tambah Tugas',
                  );
                }

                return RefreshIndicator(
                  onRefresh: provider.fetchTasks,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredTasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      return _buildTaskCard(task);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: ['Semua', 'Pending', 'Selesai'].map((filter) {
          bool isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedFilter = filter),
              selectedColor: AppConstants.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppConstants.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppConstants.primaryColor : Colors.grey.withOpacity(0.1),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    bool isDone = task.status == 'done';
    Color statusColor = isDone ? AppConstants.success : AppConstants.warning;
    
    return CustomCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _showTaskDialog(task),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppConstants.radiusLarge),
                    bottomLeft: Radius.circular(AppConstants.radiusLarge),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration: isDone ? TextDecoration.lineThrough : null,
                                color: isDone ? AppConstants.textLight : AppConstants.textPrimary,
                              ),
                            ),
                          ),
                          _buildTaskActions(task),
                        ],
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: const TextStyle(color: AppConstants.textSecondary, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppConstants.backgroundColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(LucideIcons.calendar, size: 14, color: AppConstants.textSecondary),
                                const SizedBox(width: 6),
                                Text(
                                  task.deadline,
                                  style: const TextStyle(color: AppConstants.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isDone ? 'Selesai' : 'Pending',
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskActions(Task task) {
    return PopupMenuButton(
      icon: const Icon(LucideIcons.moreVertical, size: 18, color: AppConstants.textLight),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        PopupMenuItem(
          onTap: () => WidgetsBinding.instance.addPostFrameCallback((_) => _showTaskDialog(task)),
          child: const Row(
            children: [
              Icon(LucideIcons.pencil, size: 16),
              SizedBox(width: 12),
              Text('Edit'),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () => context.read<TaskProvider>().deleteTask(task.id!),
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
