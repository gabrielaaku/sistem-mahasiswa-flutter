import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mahasiswa.dart';

// ─── Custom Exceptions ───────────────────────────────────────────────────────

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
  @override
  String toString() => message;
}

class NetworkException implements Exception {
  @override
  String toString() => 'Gagal terhubung ke server. Periksa koneksi Anda.';
}

class UnauthorizedException implements Exception {
  @override
  String toString() => 'Sesi habis. Silakan login kembali.';
}

// ─── ApiService ──────────────────────────────────────────────────────────────

class ApiService {
  // Ganti dengan IP lokal kamu:
  //   Emulator Android  → http://10.0.2.2:8000/api
  //   Physical device   → http://192.168.x.x:8000/api
  static const String _baseUrl = 'http://10.0.2.2:8000/api';
  static const Duration _timeout = Duration(seconds: 15);

  // ── Token helpers ─────────────────────────────────────────────────────────

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ── Header builder ────────────────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Error handlers ────────────────────────────────────────────────────────

  Never _handleError(dynamic e) {
    if (e is SocketException || e is TimeoutException) {
      throw NetworkException();
    }
    if (e is UnauthorizedException ||
        e is ServerException ||
        e is NetworkException) {
      throw e;
    }
    throw ServerException('Terjadi kesalahan tidak terduga.');
  }

  void _checkStatus(http.Response response) {
    if (response.statusCode == 401) throw UnauthorizedException();
    if (response.statusCode >= 500) {
      throw ServerException(
          'Server error (${response.statusCode}). Coba lagi nanti.');
    }
  }

  // ── AUTH ──────────────────────────────────────────────────────────────────

  /// Login: returns null jika sukses, pesan error jika gagal.
  Future<String> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Sanctum bisa mengembalikan 'token' atau 'access_token'
        final token =
            data['token'] ?? data['access_token'] as String?;
        if (token == null) {
          throw ServerException('Token tidak ditemukan dalam respons.');
        }
        await saveToken(token);
        return token;
      } else if (response.statusCode == 401 ||
          response.statusCode == 422) {
        throw ServerException('Email atau password salah.');
      } else {
        _checkStatus(response);
        throw ServerException('Login gagal (${response.statusCode}).');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      _handleError(e);
    }
  }

  /// Logout: hapus token lokal + invalidate di server
  Future<void> logout() async {
    try {
      final headers = await _authHeaders();
      await http
          .post(Uri.parse('$_baseUrl/logout'), headers: headers)
          .timeout(_timeout);
    } catch (_) {
      // Tetap hapus token lokal meski request gagal
    } finally {
      await clearToken();
    }
  }

  // ── MAHASISWA CRUD ────────────────────────────────────────────────────────

  /// GET semua mahasiswa
  Future<List<Mahasiswa>> getMahasiswa() async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .get(Uri.parse('$_baseUrl/mahasiswa'), headers: headers)
          .timeout(_timeout);

      _checkStatus(response);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // Support respons langsung array atau wrapped dalam 'data'
        final List<dynamic> body =
            decoded is List ? decoded : decoded['data'] as List<dynamic>;
        return body.map((item) => Mahasiswa.fromJson(item)).toList();
      }
      throw ServerException('Gagal mengambil data.');
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) rethrow;
      _handleError(e);
    }
  }

  /// GET mahasiswa berdasarkan pencarian
  Future<List<Mahasiswa>> searchMahasiswa(String query) async {
    try {
      final headers = await _authHeaders();
      final uri = Uri.parse('$_baseUrl/mahasiswa/search')
          .replace(queryParameters: {'nama': query});
      final response =
          await http.get(uri, headers: headers).timeout(_timeout);

      _checkStatus(response);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> body =
            decoded is List ? decoded : decoded['data'] as List<dynamic>;
        return body.map((item) => Mahasiswa.fromJson(item)).toList();
      }
      throw ServerException('Gagal mencari data.');
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) rethrow;
      _handleError(e);
    }
  }

  /// POST: tambah mahasiswa baru
  Future<void> createMahasiswa(Mahasiswa mahasiswa) async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl/mahasiswa'),
            headers: headers,
            body: jsonEncode(mahasiswa.toJson()),
          )
          .timeout(_timeout);

      _checkStatus(response);
      if (response.statusCode != 201 && response.statusCode != 200) {
        throw ServerException(
            'Gagal menambah data (${response.statusCode}).');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) rethrow;
      _handleError(e);
    }
  }

  /// PUT: update mahasiswa
  Future<void> updateMahasiswa(int id, Mahasiswa mahasiswa) async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .put(
            Uri.parse('$_baseUrl/mahasiswa/$id'),
            headers: headers,
            body: jsonEncode(mahasiswa.toJson()),
          )
          .timeout(_timeout);

      _checkStatus(response);
      if (response.statusCode != 200) {
        throw ServerException(
            'Gagal memperbarui data (${response.statusCode}).');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) rethrow;
      _handleError(e);
    }
  }

  /// DELETE: hapus mahasiswa
  Future<void> deleteMahasiswa(int id) async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .delete(Uri.parse('$_baseUrl/mahasiswa/$id'), headers: headers)
          .timeout(_timeout);

      _checkStatus(response);
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
            'Gagal menghapus data (${response.statusCode}).');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) rethrow;
      _handleError(e);
    }
  }
}
