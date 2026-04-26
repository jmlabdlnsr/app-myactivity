class User {
  final int id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

class Task {
  final int? id;
  final int? userId;
  final String title;
  final String description;
  final String deadline;
  final String status;

  Task({
    this.id,
    this.userId,
    required this.title,
    required this.description,
    required this.deadline,
    required this.status,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      description: json['description'],
      deadline: json['deadline'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'deadline': deadline,
      'status': status,
    };
  }

  int get daysRemaining {
    try {
      final due = DateTime.parse(deadline);
      final now = DateTime.now();
      final difference = due.difference(DateTime(now.year, now.month, now.day)).inDays;
      return difference;
    } catch (e) {
      return 0;
    }
  }

  String get remainingText {
    final days = daysRemaining;
    if (days == 0) return 'Hari ini';
    if (days == 1) return 'Besok';
    if (days < 0) return 'Terlambat ${days.abs()} hari';
    return '$days hari lagi';
  }
}

class Schedule {
  final int? id;
  final int? userId;
  final String courseName;
  final String day;
  final String startTime;
  final String endTime;
  final String location;

  Schedule({
    this.id,
    this.userId,
    required this.courseName,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.location,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'],
      userId: json['user_id'],
      courseName: json['course_name'],
      day: json['day'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_name': courseName,
      'day': day,
      'start_time': startTime,
      'end_time': endTime,
      'location': location,
    };
  }
}

class Reminder {
  final int? id;
  final int? userId;
  final String title;
  final String reminderTime;

  Reminder({
    this.id,
    this.userId,
    required this.title,
    required this.reminderTime,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      reminderTime: json['reminder_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'reminder_time': reminderTime,
    };
  }
}

class DailyActivity {
  final int? id;
  final int? userId;
  final String activityTitle;
  final String description;
  final String activityDate;

  DailyActivity({
    this.id,
    this.userId,
    required this.activityTitle,
    required this.description,
    required this.activityDate,
  });

  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      id: json['id'],
      userId: json['user_id'],
      activityTitle: json['activity_title'],
      description: json['description'],
      activityDate: json['activity_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activity_title': activityTitle,
      'description': description,
      'activity_date': activityDate,
    };
  }
}
