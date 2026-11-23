import 'package:datn_utilities/index.dart';

class AccountSettingsService extends BaseService {
  AccountSettingsService(super.client);
  Future<Map<String, dynamic>> request(String path,
      {String method = 'GET',
      Object? data,
      Map<String, dynamic>? query}) async {
    final response = await client.request<Map<String, dynamic>>(path,
        data: data, queryParameters: query, options: Options(method: method));
    return Map<String, dynamic>.from(response.data?['data'] as Map? ?? {});
  }
}
