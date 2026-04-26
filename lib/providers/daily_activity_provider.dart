import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class DailyActivityProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<DailyActivity> _activities = [];
  bool _isLoading = false;

  List<DailyActivity> get activities => _activities;
  bool get isLoading => _isLoading;

  Future<void> fetchActivities() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/daily-activities');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _activities = data.map((item) => DailyActivity.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching activities: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addActivity(DailyActivity activity) async {
    try {
      final response = await _apiService.post('/api/daily-activities', activity.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchActivities();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding activity: $e');
    }
    return false;
  }

  Future<bool> updateActivity(int id, DailyActivity activity) async {
    try {
      final response = await _apiService.put('/api/daily-activities/$id', activity.toJson());
      if (response.statusCode == 200) {
        await fetchActivities();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating activity: $e');
    }
    return false;
  }

  Future<bool> deleteActivity(int id) async {
    try {
      final response = await _apiService.delete('/api/daily-activities/$id');
      if (response.statusCode == 200) {
        await fetchActivities();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting activity: $e');
    }
    return false;
  }
}
