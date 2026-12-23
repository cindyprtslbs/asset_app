import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/asset_model.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AssetService {
  static const _baseUrl = 'https://6b2b6708087af5a3abca0c4f.mockapi.io/api';
  static const _timeout = Duration(seconds: 20); // digunakan untuk mengatur batas waktu permintaan HTTP
  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final http.Client _client;

  AssetService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri([String? id]) => Uri.parse(
    id == null || id.isEmpty
        ? '$_baseUrl/assets'
        : '$_baseUrl/assets/${Uri.encodeComponent(id)}',
  );

  Future<http.Response> _send(
    String method,
    Uri uri,
    String networkError, {
    Object? body,
  }) async {
    try {
      final req = http.Request(method, uri)..headers.addAll(_headers);
      if (body != null) req.body = jsonEncode(body);
      final res = await _client.send(req).timeout(_timeout);
      return http.Response.fromStream(res);
    } on TimeoutException {
      throw const ApiException('Permintaan melebihi batas waktu. Coba lagi.');
    } catch (_) {
      throw ApiException(networkError);
    }
  }

  void _checkStatus(
    http.Response res,
    List<int> allowed,
    String failPrefix,
  ) {
    if (!allowed.contains(res.statusCode)) {
      throw ApiException(
        '$failPrefix (${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }
  }

  Future<List<Asset>> getAssets() async {
    const netErr = 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
    final res = await _send('GET', _uri(), netErr);
    _checkStatus(res, const [200], 'Gagal mengambil daftar aset');

    try {
      final decoded = jsonDecode(res.body);
      if (decoded is! List) {
        throw const ApiException('Format daftar aset dari server tidak valid.');
      }
      return decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const ApiException('Format item aset tidak valid.');
        }
        return Asset.fromJson(item);
      }).toList();
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('Data dari server tidak dapat dibaca.');
    }
  }

  Future<Asset> getAssetById(String id) async {
    const netErr = 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
    final res = await _send('GET', _uri(id), netErr);
    _checkStatus(res, const [200], 'Gagal mengambil detail aset');

    try {
      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Format detail aset tidak valid.');
      }
      return Asset.fromJson(decoded);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('Data detail aset tidak valid.');
    }
  }

  Future<void> createAsset({
    required String assetName,
    required int stockQuantity,
    required String category,
  }) async {
    final res = await _send(
      'POST',
      _uri(),
      'Tidak dapat mengirim data. Periksa koneksi internet.',
      body: {
        'asset_name': assetName,
        'stock_quantity': stockQuantity,
        'category': category,
      },
    );
    _checkStatus(res, const [200, 201], 'Gagal menambahkan aset');
  }

  Future<void> updateAsset({
    required String id,
    required String assetName,
    required int stockQuantity,
    required String category,
  }) async {
    final res = await _send(
      'PUT',
      _uri(id),
      'Tidak dapat mengirim perubahan. Periksa koneksi internet.',
      body: {
        'asset_name': assetName,
        'stock_quantity': stockQuantity,
        'category': category,
      },
    );
    _checkStatus(res, const [200, 201], 'Gagal mengubah aset');
  }

  Future<void> deleteAsset(String id) async {
    final res = await _send(
      'DELETE',
      _uri(id),
      'Tidak dapat menghapus data. Periksa koneksi internet.',
    );
    _checkStatus(res, const [200, 204], 'Gagal menghapus aset');
  }

  void close() => _client.close(); 
}