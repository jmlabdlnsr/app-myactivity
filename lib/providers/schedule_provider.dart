import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Schedule> _schedules = [];
  bool _isLoading = false;

  List<Schedule> get schedules => _schedules;
  bool get isLoading => _isLoading;

  Future<void> fetchSchedules() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/schedules');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _schedules = data.map((item) => Schedule.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addSchedule(Schedule schedule) async {
    try {
      final response = await _apiService.post('/api/schedules', schedule.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchSchedules();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding schedule: $e');
    }
    return false;
  }

  Future<bool> updateSchedule(int id, Schedule schedule) async {
    try {
      final response = await _apiService.put('/api/schedules/$id', schedule.toJson());
      if (response.statusCode == 200) {
        await fetchSchedules();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating schedule: $e');
    }
    return false;
  }

  Future<bool> deleteSchedule(int id) async {
    try {
      final response = await _apiService.delete('/api/schedules/$id');
      if (response.statusCode == 200) {
        await fetchSchedules();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting schedule: $e');
    }
    return false;
  }
}
