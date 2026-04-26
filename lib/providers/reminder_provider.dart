import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ReminderProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Reminder> _reminders = [];
  bool _isLoading = false;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;

  Future<void> fetchReminders() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/reminders');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _reminders = data.map((item) => Reminder.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching reminders: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addReminder(Reminder reminder) async {
    try {
      final response = await _apiService.post('/api/reminders', reminder.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchReminders();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding reminder: $e');
    }
    return false;
  }

  Future<bool> updateReminder(int id, Reminder reminder) async {
    try {
      final response = await _apiService.put('/api/reminders/$id', reminder.toJson());
      if (response.statusCode == 200) {
        await fetchReminders();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating reminder: $e');
    }
    return false;
  }

  Future<bool> deleteReminder(int id) async {
    try {
      final response = await _apiService.delete('/api/reminders/$id');
      if (response.statusCode == 200) {
        await fetchReminders();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
    }
    return false;
  }
}
