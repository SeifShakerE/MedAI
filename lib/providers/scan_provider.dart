import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/scan_record.dart';
import '../services/api_service.dart';

class ScanProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  List<ScanRecord> _history = [];
  ScanRecord? _latestScan;
  String? _errorMessage;
  Map<String, dynamic>? _rawResponse;

  bool get isLoading => _isLoading;
  List<ScanRecord> get history => _history;
  ScanRecord? get latestScan => _latestScan;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get rawResponse => _rawResponse;

  Future<void> performScan(File imageFile, String email) async {
    _isLoading = true;
    _errorMessage = null;
    _rawResponse = null;
    notifyListeners();

    try {
      final response = await _apiService.scanImage(imageFile);
      final data = Map<String, dynamic>.from(response.data as Map);

      _rawResponse = data;

      final result = data['result'] is Map
          ? Map<String, dynamic>.from(data['result'])
          : <String, dynamic>{};

      final bool hasTumor = result['has_tumor'] == true;
      final double confidence =
          (result['classification_confidence'] as num?)?.toDouble() ?? 0.0;
      final String reportText = (result['Report'] ?? '').toString();

      final detections =
      result['detections'] is List ? List.from(result['detections']) : [];
      final int detectionCount = detections.length;

      final String? visualizationPath =
      (result['visualization']?.toString().trim().isNotEmpty ?? false)
          ? result['visualization'].toString()
          : null;

      final String? originalImagePath =
      (data['image']?.toString().trim().isNotEmpty ?? false)
          ? data['image'].toString()
          : null;

      final newRecord = ScanRecord(
        id: const Uuid().v4(),
        userEmail: email,
        timestamp: DateTime.now(),
        hasTumor: hasTumor,
        confidence: confidence,
        report: reportText,
        detectionCount: detectionCount,
        visualizationPath: visualizationPath,
        originalImagePath: originalImagePath,
      );

      _latestScan = newRecord;

      await _saveRecordLocally(email, newRecord);
      _history.add(newRecord);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Scan Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveRecordLocally(String email, ScanRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "scan_history_$email";
    final historyList = prefs.getStringList(key) ?? [];

    historyList.add(jsonEncode(record.toJson()));

    await prefs.setStringList(key, historyList);
    await prefs.setString(
      "last_scan_time_$email",
      DateTime.now().toIso8601String(),
    );
  }

  Future<bool> canScanToday({
    required String email,
    required bool isEnterprise,
  }) async {
    if (isEnterprise) return true;

    final prefs = await SharedPreferences.getInstance();
    final lastScan = prefs.getString("last_scan_time_$email");

    if (lastScan == null) return true;

    final lastDate = DateTime.tryParse(lastScan);
    if (lastDate == null) return true;

    final now = DateTime.now();

    final sameDay = lastDate.year == now.year &&
        lastDate.month == now.month &&
        lastDate.day == now.day;

    return !sameDay;
  }

  Future<String?> scanLimitMessage({
    required String email,
    required bool isEnterprise,
  }) async {
    final allowed = await canScanToday(
      email: email,
      isEnterprise: isEnterprise,
    );

    if (allowed) return null;

    return 'Free plan allows 1 X-ray upload per day. Upgrade to Enterprise for unlimited uploads.';
  }

  Future<void> loadHistory(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "scan_history_$email";
    final historyList = prefs.getStringList(key) ?? [];

    _history = historyList
        .map((item) => ScanRecord.fromJson(jsonDecode(item)))
        .toList();

    notifyListeners();
  }
}