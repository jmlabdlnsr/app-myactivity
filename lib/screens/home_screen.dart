import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/reminder_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_widgets.dart';
import 'reminder_screen.dart';
import 'daily_activity_screen.dart';
import 'task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
      context.read<ScheduleProvider>().fetchSchedules();
      context.read<ReminderProvider>().fetchReminders();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<TaskProvider>().fetchTasks();
          await context.read<ScheduleProvider>().fetchSchedules();
          await context.read<ReminderProvider>().fetchReminders();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildAppBar(user?.name ?? 'User'),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    _buildStatsGrid(),
                    const SizedBox(height: 32),
                    
                    // NEW: Upcoming Tasks Section
                    SectionHeader(
                      title: 'Tugas Mendatang',
                      actionLabel: 'Lihat Semua',
                      onAction: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TaskScreen()),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildUpcomingTasks(),
                    const SizedBox(height: 32),

                    const SectionHeader(title: 'Menu Cepat'),
                    const SizedBox(height: 16),
                    _buildQuickMenuRow(context),
                    const SizedBox(height: 32),
                    
                    SectionHeader(
                      title: 'Jadwal Hari Ini',
                      actionLabel: 'Lihat Semua',
                      onAction: () {},
                    ),
                    const SizedBox(height: 16),
                    _buildScheduleList(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(String name) {
    return SliverAppBar(
      expandedHeight: 140.0,
      collapsedHeight: 80,
      floating: false,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppConstants.backgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        expandedTitleScale: 1,
        background: Container(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppConstants.primaryColor.withOpacity(0.2), width: 2),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                  child: Text(
                    name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppConstants.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getGreeting(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppConstants.textSecondary,
                      ),
                    ),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppConstants.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              _buildNotificationButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : AppConstants.softShadow,
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
      ),
      child: IconButton(
        icon: Icon(LucideIcons.bell, size: 22, color: isDark ? Colors.white : AppConstants.textPrimary),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReminderScreen()),
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Tugas Aktif',
            context.watch<TaskProvider>().tasks.where((t) => t.status != 'done').length.toString(),
            LucideIcons.listTodo,
            AppConstants.primaryColor,
            AppConstants.primaryDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Jadwal',
            context.watch<ScheduleProvider>().schedules.length.toString(),
            LucideIcons.calendar,
            AppConstants.secondaryColor,
            const Color(0xFF7C3AED),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color startColor, Color endColor) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusExtraLarge),
        boxShadow: [
          BoxShadow(
            color: startColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingTasks() {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        final upcomingTasks = provider.tasks
            .where((t) => t.status != 'done')
            .toList()
          ..sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));

        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (upcomingTasks.isEmpty) {
          return const CustomCard(
            padding: EdgeInsets.all(20),
            child: Text('Tidak ada tugas mendatang', textAlign: TextAlign.center),
          );
        }

        return Column(
          children: upcomingTasks.take(2).map((task) {
            final isUrgent = task.daysRemaining <= 2;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomCard(
                padding: const EdgeInsets.all(16),
                useGradient: isUrgent,
                border: isUrgent ? Border.all(color: AppConstants.error.withOpacity(0.3)) : null,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (isUrgent ? AppConstants.error : AppConstants.primaryColor).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.clipboardList,
                        color: isUrgent ? AppConstants.error : AppConstants.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isUrgent ? AppConstants.error : AppConstants.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        task.remainingText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildQuickMenuRow(BuildContext context) {
    return Row(
      children: [
        _buildQuickMenuItem(
          context,
          'Pengingat',
          LucideIcons.alarmClock,
          Colors.orange,
          const ReminderScreen(),
        ),
        const SizedBox(width: 16),
        _buildQuickMenuItem(
          context,
          'Aktivitas',
          LucideIcons.activity,
          AppConstants.success,
          const DailyActivityScreen(),
        ),
      ],
    );
  }

  Widget _buildQuickMenuItem(BuildContext context, String label, IconData icon, Color color, Widget screen) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        child: CustomCard(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          useGradient: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola ${label.toLowerCase()}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleList() {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }
        if (provider.schedules.isEmpty) {
          return const EmptyState(
            title: 'Belum Ada Jadwal',
            subtitle: 'Kamu tidak memiliki jadwal kelas hari ini.',
            icon: LucideIcons.calendarX,
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.schedules.length > 3 ? 3 : provider.schedules.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final item = provider.schedules[index];
            return CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      color: AppConstants.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(LucideIcons.bookOpen, color: AppConstants.primaryColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.courseName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(LucideIcons.clock, size: 14, color: AppConstants.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              item.startTime,
                              style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(width: 16),
                            const Icon(LucideIcons.mapPin, size: 14, color: AppConstants.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              item.location,
                              style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.chevronRight, size: 20, color: AppConstants.textLight),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
