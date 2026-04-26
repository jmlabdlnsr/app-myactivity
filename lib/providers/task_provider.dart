import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/tasks');
      debugPrint('Fetch Tasks Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _tasks = data.map((item) => Task.fromJson(item)).toList();
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        _errorMessage = 'SESSION_EXPIRED';
      } else {
        _errorMessage = 'Gagal mengambil data: Kode ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Tidak dapat terhubung ke server. Periksa koneksi atau URL API.';
      debugPrint('Error fetching tasks: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask(Task task) async {
    try {
      final response = await _apiService.post('/api/tasks', task.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchTasks();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding task: $e');
    }
    return false;
  }

  Future<bool> updateTask(int id, Task task) async {
    try {
      final response = await _apiService.put('/api/tasks/$id', task.toJson());
      if (response.statusCode == 200) {
        await fetchTasks();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating task: $e');
    }
    return false;
  }

  Future<bool> deleteTask(int id) async {
    try {
      final response = await _apiService.delete('/api/tasks/$id');
      if (response.statusCode == 200) {
        await fetchTasks();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting task: $e');
    }
    return false;
  }
}
