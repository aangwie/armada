import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/app_update.dart';
import '../models/kendaraan.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Dilempar saat server menolak klien karena versi aplikasi sudah tidak didukung (HTTP 426).
class UpdateRequiredException extends ApiException {
  UpdateRequiredException(super.message, {required this.info}) : super(statusCode: 426);

  final AppUpdateInfo info;
}

class ApiClient {
  ApiClient({this.baseUrl = kBaseUrl, this.token});

  /// Alamat backend Armada yang tetap (tidak dapat diubah pengguna).
  final String baseUrl;
  final String? token;

  Map<String, String> get headers => {
        'Accept': 'application/json',
        'X-App-Version': kAppVersion,
        'X-App-Version-Code': '$kAppVersionCode',
        'X-App-Platform': kAppPlatform,
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Map<String, String> get _headers => headers;

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException(
        'Koneksi ke server habis waktu. Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on http.ClientException {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }
  }

  String _errorMessage(int statusCode, Map<String, dynamic> body) {
    if (statusCode == 401) {
      return 'Sesi berakhir atau tidak terautentikasi. Silakan masuk kembali.';
    }
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        return first.first.toString();
      }
    }
    final message = body['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }
    return 'Terjadi kesalahan pada server (HTTP $statusCode).';
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body = {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        body = decoded is Map<String, dynamic> ? decoded : {'data': decoded};
      } catch (_) {
        body = {'message': response.body};
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    if (response.statusCode == 426) {
      throw UpdateRequiredException(
        _errorMessage(response.statusCode, body),
        info: AppUpdateInfo.fromJson(body),
      );
    }
    throw ApiException(
      _errorMessage(response.statusCode, body),
      statusCode: response.statusCode,
    );
  }

  /// Memastikan server dapat dijangkau.
  Future<void> ping() async {
    final uri = Uri.parse('$baseUrl/up');
    final response = await _send(
      () => http.get(uri, headers: const {'Accept': 'application/json'}),
    );
    if (response.statusCode < 200 || response.statusCode >= 400) {
      throw ApiException(
        'Server merespons dengan status HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final response = await _send(() => http.get(uri, headers: _headers));
    return _decode(response);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _send(
      () => http.post(
        uri,
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> multipart(
    String method,
    String path,
    Map<String, String> fields, {
    File? foto,
    String fotoField = 'foto',
  }) async {
    final response = await _send(() async {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
      request.headers.addAll(_headers);
      if (method.toUpperCase() != 'POST') {
        request.fields['_method'] = method.toUpperCase();
      }
      request.fields.addAll(fields);
      if (foto != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            fotoField,
            foto.path,
            filename: foto.uri.pathSegments.isNotEmpty
                ? foto.uri.pathSegments.last
                : 'foto.jpg',
          ),
        );
      }
      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    });
    return _decode(response);
  }

  Future<void> delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _send(() => http.delete(uri, headers: _headers));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    _decode(response);
  }

  Future<List<Kendaraan>> fetchAllKendaraan() async {
    final items = <Kendaraan>[];
    var page = 1;
    while (page <= 100) {
      final json = await get('/api/kendaraan', query: {'page': '$page'});
      final data = (json['data'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Kendaraan.fromJson)
          .toList();
      items.addAll(data);
      final lastPage = (json['last_page'] as num?)?.toInt() ?? page;
      if (page >= lastPage || data.isEmpty) break;
      page++;
    }
    return items;
  }
}
