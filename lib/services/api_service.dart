import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String authTokenKey = 'auth_token';

  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://oncoscanai.somee.com',
        connectTimeout: const Duration(minutes: 2),
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );

    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(authTokenKey);

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          print('REQUEST => ${options.method} ${options.path}');
          print('HEADERS => ${options.headers}');
          print('DATA => ${options.data}');

          handler.next(options);
        },
        onError: (e, handler) {
          print('ERROR STATUS => ${e.response?.statusCode}');
          print('ERROR DATA => ${e.response?.data}');
          print('ERROR MESSAGE => ${e.message}');
          handler.next(e);
        },
      ),
    );
  }

  String _extractErrorMessage(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    String? serverMessage;

    if (data is Map<String, dynamic>) {
      serverMessage =
          data['message']?.toString() ??
              data['Message']?.toString() ??
              data['error']?.toString() ??
              data['title']?.toString();
    } else if (data is String && data.trim().isNotEmpty) {
      serverMessage = data;
    }

    if (statusCode == 400) {
      if (serverMessage != null &&
          serverMessage.toLowerCase().contains('already')) {
        return 'This email is already registered.';
      }
      return serverMessage ?? 'Invalid data. Please check your input.';
    }

    if (statusCode == 401) {
      return 'Wrong email or password.';
    }

    if (statusCode == 404) {
      return 'No account found with this email.';
    }

    if (statusCode == 409) {
      return 'This account already exists.';
    }

    if (statusCode == 422) {
      return 'Please check the entered data.';
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Please try again.';
    }

    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection.';
    }

    return serverMessage ?? 'Something went wrong. Please try again.';
  }

  Future<Response> register(Map<String, dynamic> data) async {
    try {
      return await _dio.post('/api/Auth/register', data: data);
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/Auth/login',
        data: {
          'Email': email,
          'Password': password,
        },
      );

      if (response.statusCode == 200 && response.data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(authTokenKey, response.data['token']);
      } else {
        throw Exception('Login failed. Please try again.');
      }
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<Response> getProfile() async {
    try {
      return await _dio.get('/api/Auth/profile');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<Response> scanImage(File imageFile) async {
    try {
      final fileName = imageFile.path.split('/').last;

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post('/api/AI/xray', data: formData);

      print('SCAN RESPONSE STATUS => ${response.statusCode}');
      print('SCAN RESPONSE DATA => ${response.data}');

      return response;
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<Response> sendMessage(String message) async {
    try {
      return await _dio.post(
        '/api/AI/chat',
        data: {'Message': message},
      );
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<Response> getChatHistory() async {
    try {
      return await _dio.get('/api/AI/chat/history');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }
}