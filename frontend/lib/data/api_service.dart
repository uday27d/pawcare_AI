import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late final Dio _dio;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ));
  }

  // ── Auth ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final r = await _dio.post('/auth/register', data: {'name': name, 'email': email, 'password': password});
    if (r.data['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);
    }
    return r.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    if (r.data['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);
    }
    return r.data;
  }

  // ── Pets ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getPets() async {
    final r = await _dio.get('/pets');
    return r.data;
  }

  Future<Map<String, dynamic>> addPet(Map<String, dynamic> data) async {
    final r = await _dio.post('/pets', data: data);
    return r.data;
  }

  Future<Map<String, dynamic>> getPet(int id) async {
    final r = await _dio.get('/pets/$id');
    return r.data;
  }

  Future<Map<String, dynamic>> updatePet(int id, Map<String, dynamic> data) async {
    final r = await _dio.put('/pets/$id', data: data);
    return r.data;
  }

  Future<Map<String, dynamic>> deletePet(int id) async {
    final r = await _dio.delete('/pets/$id');
    return r.data;
  }

  // ── Assessments ───────────────────────────────────────────────
  Future<Map<String, dynamic>> createAssessment(Map<String, dynamic> data) async {
    final r = await _dio.post('/assessments', data: data);
    return r.data;
  }

  Future<Map<String, dynamic>> scanPetPhoto(Map<String, dynamic> data) async {
    final r = await _dio.post('/assessments/scan', data: data);
    return r.data;
  }

  Future<Map<String, dynamic>> getAssessments({int? petId}) async {
    final r = await _dio.get('/assessments', queryParameters: petId != null ? {'pet_id': petId} : null);
    return r.data;
  }

  // ── AI Chat ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> chat(String message, {int? petId, List? history}) async {
    final r = await _dio.post('/ai/chat', data: {
      'message': message,
      if (petId != null) 'pet_id': petId,
      if (history != null) 'history': history,
    });
    return r.data;
  }

  // ── Clinics ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> getClinics({String? city}) async {
    final r = await _dio.get('/clinics', queryParameters: city != null ? {'city': city} : null);
    return r.data;
  }

  // ── Vaccinations ──────────────────────────────────────────────
  Future<Map<String, dynamic>> addVaccination(Map<String, dynamic> data) async {
    final r = await _dio.post('/vaccinations', data: data);
    return r.data;
  }
}
