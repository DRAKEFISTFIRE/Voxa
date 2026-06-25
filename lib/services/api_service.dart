// lib/services/api_service.dart
//
// Servicio singleton que gestiona todas las peticiones al backend.
// Patrón: una clase con métodos estáticos o una instancia compartida.
// Aquí usamos el patrón singleton con factory constructor.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // ── Singleton ────────────────────────────────────────────────────────────────
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // ── Config ───────────────────────────────────────────────────────────────────
  // En desarrollo apunta a tu máquina local.
  // En Android emulator: 10.0.2.2 (no localhost)
  // En iOS simulator: localhost funciona
  // En dispositivo físico: IP de tu PC en la red local (ej: 192.168.1.X)
  static const String _baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator
  // static const String _baseUrl = 'http://localhost:3000/api'; // iOS simulator
  // static const String _baseUrl = 'http://192.168.1.50:3000/api'; // Dispositivo físico

  String? _token; // JWT almacenado en memoria

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;
  bool get isAuthenticated => _token != null;

  // ── Headers ──────────────────────────────────────────────────────────────────
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ── Helper: parsear respuesta ────────────────────────────────────────────────
  Map<String, dynamic> _parseResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw ApiException(
        message: body['message'] ?? 'Error desconocido',
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  // ── AUTH ─────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String germanLevel,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({ 'name': name, 'email': email, 'password': password, 'germanLevel': germanLevel }),
    );
    final data = _parseResponse(response);
    setToken(data['token']);
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({ 'email': email, 'password': password }),
    );
    final data = _parseResponse(response);
    setToken(data['token']);
    return data;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(Uri.parse('$_baseUrl/auth/me'), headers: _headers);
    return _parseResponse(response);
  }

  // ── LEVELS ───────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getLevels() async {
    final response = await http.get(Uri.parse('$_baseUrl/levels'), headers: _headers);
    final data = _parseResponse(response);
    return data['levels'] as List<dynamic>;
  }

  // ── LESSONS ──────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getLessons({ String? levelCode }) async {
    final uri = Uri.parse('$_baseUrl/lessons').replace(
      queryParameters: levelCode != null ? { 'levelCode': levelCode } : null,
    );
    final response = await http.get(uri, headers: _headers);
    final data = _parseResponse(response);
    return data['lessons'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> getLessonById(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/lessons/$id'), headers: _headers);
    return (_parseResponse(response))['lesson'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> completeLesson({
    required String lessonId,
    required int score,
    int timeSpentSeconds = 0,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/lessons/$lessonId/complete'),
      headers: _headers,
      body: jsonEncode({ 'score': score, 'timeSpentSeconds': timeSpentSeconds }),
    );
    return (_parseResponse(response))['result'] as Map<String, dynamic>;
  }

  // ── GAMIFICATION ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getLeaderboard({ String type = 'weekly' }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/game/leaderboard?type=$type'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  Future<List<dynamic>> getAchievements() async {
    final response = await http.get(Uri.parse('$_baseUrl/game/achievements'), headers: _headers);
    return (_parseResponse(response))['achievements'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(Uri.parse('$_baseUrl/game/stats'), headers: _headers);
    return (_parseResponse(response))['stats'] as Map<String, dynamic>;
  }
}

// ── Excepción personalizada ───────────────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException({ required this.message, required this.statusCode });

  @override
  String toString() => 'ApiException($statusCode): $message';
}