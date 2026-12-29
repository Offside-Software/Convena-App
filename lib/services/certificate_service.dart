import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/certificate.dart';
import 'api_config.dart';

class CertificateException implements Exception {
  final String message;

  const CertificateException(this.message);

  @override
  String toString() => message;
}

class CertificateService {
  static String get baseUrl => ApiConfig.baseUrl;

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Certificate?> verifyCertificate(String code) async {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) {
      throw const CertificateException('Masukkan nomor sertifikat terlebih dahulu');
    }

    try {
      final uri = Uri.parse(
        '$baseUrl/api/certificates/verify/${Uri.encodeComponent(cleanCode)}',
      );
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return Certificate.fromJson(decoded);
        }
        return null;
      }

      if (response.statusCode == 404) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      final msg = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : 'Gagal memverifikasi sertifikat (${response.statusCode})';
      throw CertificateException(msg);
    } on SocketException {
      throw CertificateException(
        'Tidak dapat terhubung ke server API di $baseUrl. Pastikan server aktif.',
      );
    } on http.ClientException catch (e) {
      throw CertificateException('Gagal terhubung ke API: ${e.message}');
    }
  }

  Future<List<Certificate>> fetchMyCertificates() async {
    try {
      final headers = await _authHeaders();
      if (!headers.containsKey('Authorization')) return [];

      final uri = Uri.parse('$baseUrl/api/certificates/my');
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(Certificate.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
