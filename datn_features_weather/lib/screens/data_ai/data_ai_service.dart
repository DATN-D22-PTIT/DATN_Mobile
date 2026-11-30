import 'dart:io';

import 'package:flutter/material.dart' show DateTimeRange;

import 'package:datn_utilities/index.dart';
import 'package:path_provider/path_provider.dart';

class DataAiService {
  DataAiService(this._dio);

  final Dio _dio;

  void dispose() => _dio.close();

  Future<dynamic> _data(Future<Response<dynamic>> request) async {
    final Response<dynamic> response = await request;
    final Object? body = response.data;
    return body is Map ? body['data'] : null;
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<Map<String, dynamic>> _list(dynamic value) => value is List
      ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : <Map<String, dynamic>>[];

  static Map<String, String> rangeParams(DateTimeRange? range) {
    if (range == null) return {};
    final DateTime from =
        DateTime(range.start.year, range.start.month, range.start.day);
    final DateTime to = DateTime(
        range.end.year, range.end.month, range.end.day, 23, 59, 59, 999);
    return {
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
    };
  }

  // Dữ liệu đầu vào

  Future<Map<String, dynamic>> ingestions(Map<String, dynamic> query) async =>
      _map(await _data(_dio.get('/data/ingestions', queryParameters: query)));

  Future<Map<String, dynamic>> ingestionSummary(
          Map<String, dynamic> query) async =>
      _map(await _data(
          _dio.get('/data/ingestions/summary', queryParameters: query)));

  //Dữ liệu thực đo

  Future<Map<String, dynamic>> observations(Map<String, dynamic> query) async =>
      _map(await _data(_dio.get('/data/observations', queryParameters: query)));

  Future<List<Map<String, dynamic>>> observationSeries(
      Map<String, dynamic> query,
      {int maxPoints = 800}) async {
    final List<Map<String, dynamic>> items = [];
    for (int page = 0;; page++) {
      final Map<String, dynamic> res =
          await observations({...query, 'page': page, 'size': 100});
      final List<Map<String, dynamic>> batch = _list(res['items']);
      items.addAll(batch);
      final int total = (res['total'] as num?)?.toInt() ?? items.length;
      if (batch.isEmpty || items.length >= total || items.length >= maxPoints) {
        break;
      }
    }
    return items.take(maxPoints).toList();
  }

  //Xuất dữ liệu

  Future<Map<String, dynamic>> createExport(Map<String, dynamic> payload) async =>
      _map(await _data(_dio.post('/data/exports', data: payload)));

  Future<Map<String, dynamic>> exports(Map<String, dynamic> query) async =>
      _map(await _data(_dio.get('/data/exports', queryParameters: query)));

  Future<File> downloadExport(String id, {String? dataset}) async {
    final Response<List<int>> res = await _dio.get<List<int>>(
      '/data/exports/${Uri.encodeComponent(id)}/download',
      options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 2)),
    );
    final String name = _fileName(res.headers.value('content-disposition')) ??
        'weathertwin-${(dataset ?? 'data').toLowerCase()}-$id.xlsx';
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/${name.replaceAll(RegExp(r'[\\/]'), '_')}');
    return file.writeAsBytes(res.data ?? const []);
  }

  static String? _fileName(String? disposition) {
    if (disposition == null) return null;
    final RegExpMatch? star = RegExp(r"filename\*\s*=\s*(?:UTF-8'')?([^;]+)",
            caseSensitive: false)
        .firstMatch(disposition);
    if (star != null) {
      try {
        return Uri.decodeComponent(
            star.group(1)!.trim().replaceAll(RegExp(r'^"|"$'), ''));
      } catch (_) {}
    }
    final RegExpMatch? plain =
        RegExp(r'filename\s*=\s*"?([^";]+)"?', caseSensitive: false)
            .firstMatch(disposition);
    return plain?.group(1)?.trim();
  }

  //Nguồn dữ liệu

  Future<List<Map<String, dynamic>>> sources() async =>
      _list(await _data(_dio.get('/data/sources')));

  Future<Map<String, dynamic>> getSource(String code) async => _map(
      await _data(_dio.get('/data/sources/${Uri.encodeComponent(code)}')));

  Future<void> createSource(Map<String, dynamic> payload) =>
      _dio.post('/data/sources', data: payload);

  Future<void> updateSource(String code, Map<String, dynamic> payload) =>
      _dio.put('/data/sources/${Uri.encodeComponent(code)}', data: payload);

  Future<void> updateSourceStatus(String code, String status) =>
      _dio.put('/data/sources/${Uri.encodeComponent(code)}/status',
          data: {'status': status});

  Future<bool> syncSource(String code) async {
    final Map<String, dynamic> res = _map(await _data(
        _dio.post('/data/sources/${Uri.encodeComponent(code)}/sync')));
    return res['started'] != false;
  }

  Future<void> deleteSource(String code) =>
      _dio.delete('/data/sources/${Uri.encodeComponent(code)}');

  //Model AI

  Future<List<Map<String, dynamic>>> models({String? status}) async =>
      _list(await _data(_dio.get('/data/models',
          queryParameters: {if (status != null) 'status': status})));

  Future<Map<String, dynamic>> engine() async =>
      _map(await _data(_dio.get('/data/models/engine')));

  Future<void> createModel(Map<String, dynamic> payload) =>
      _dio.post('/data/models', data: payload);

  Future<void> updateModel(String id, Map<String, dynamic> payload) =>
      _dio.put('/data/models/${Uri.encodeComponent(id)}', data: payload);

  Future<void> updateModelStatus(String id, String status) =>
      _dio.put('/data/models/${Uri.encodeComponent(id)}/status',
          data: {'status': status});

  Future<void> deleteModel(String id) =>
      _dio.delete('/data/models/${Uri.encodeComponent(id)}');
}
