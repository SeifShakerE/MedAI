import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatMessage {
  final String message;
  final String response;
  final DateTime? createdAt;

  ChatMessage({
    required this.message,
    required this.response,
    this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      message: json['message'] ?? json['Message'] ?? '',
      response: json['response'] ?? json['Response'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}

class ChatProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  bool _isSending = false;
  String? _error;
  final List<ChatMessage> _messages = [];

  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;
  List<ChatMessage> get messages => _messages;

  Future<void> loadHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getChatHistory();
      final data = response.data as List? ?? [];

      _messages
        ..clear()
        ..addAll(data.map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e))));
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> send(String text) async {
    if (text.trim().isEmpty) return;

    _isSending = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.sendMessage(text.trim());
      final data = Map<String, dynamic>.from(response.data as Map);

      _messages.add(
        ChatMessage(
          message: text.trim(),
          response: (data['response'] ?? '').toString(),
          createdAt: DateTime.now(),
        ),
      );
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}