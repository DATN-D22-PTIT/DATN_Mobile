# API / Network Rules

Ban Claude cua `.cursor/rules/architecture/api.mdc`.

## Service Template

```dart
import 'package:vna_utilities/index.dart';
import '../model/feature_name_model.dart';

class FeatureNameService extends BaseService {
  FeatureNameService(Dio client) : super(client);

  Future<FeatureNameResponse> getItems(FeatureNameRequest request) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<FeatureNameResponse>(
        Options(method: 'POST').compose(
          client.options,
          UrlEOffice.featureEndpoint,
          data: request.toJson(),
        ),
      ),
    );
    return FeatureNameResponse.fromJson(result.data!);
  }

  RequestOptions _setStreamType<T>(RequestOptions r) {
    if (T != dynamic &&
        !(r.responseType == ResponseType.bytes || r.responseType == ResponseType.stream)) {
      r.responseType = T == String ? ResponseType.plain : ResponseType.json;
    }
    return r;
  }
}
```

## Dio Initialization

```dart
DioOption().createDio();
DioOption().createDio(xFormUrl: true);
HandleDio().initDio();
HandleDio().initDio(true, false);
```

## URL Constants

- URL luon la static getter trong `UrlEOffice`.
- Base URL lay tu `FlavorConfig.instance.values.*`.
- Khong hardcode URL trong service.

## Request / Response Rules

- Moi service method co `_setStreamType<T>()`.
- Goi `client.fetch<Map<String, dynamic>>()`, khong goi raw `client.get/post`.
- Return typed response model parse bang `fromJson`.
- Khong expose raw `Response` cho provider/UI.
- Khong parse JSON trong provider/widget.
- Dung request object typed khi request phuc tap.

## Error Handling

Catch loi o provider, khong catch trong widget:

```dart
try {
  final res = await service.getItems(request);
} on DioError catch (e) {
  receivedError();
  errorMessage = e.message ?? e.toString();
} catch (e) {
  receivedError();
  errorMessage = e.toString();
}
```
