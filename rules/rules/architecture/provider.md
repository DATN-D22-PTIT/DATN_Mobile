# Provider Pattern

Ban Claude cua `.cursor/rules/architecture/provider.mdc`, uu tien rule moi: khong declare lai `Status status` neu `BaseRepository` da quan ly status.

## Provider Template

```dart
import 'package:vna_utilities/index.dart';
import 'feature_name_service.dart';
import '../model/feature_name_model.dart';

class FeatureNameProvider extends BaseRepository<FeatureNameService> {
  FeatureNameProvider(FeatureNameService service) : super(service);

  List<FeatureNameModel> items = const [];

  Future<void> fetchItems() async {
    startLoading();
    try {
      final res = await service.getItems();
      items = res.data ?? const <FeatureNameModel>[];
      items.isEmpty ? receivedNoData() : finishLoading();
    } on DioError catch (e) {
      receivedError();
      errorMessage = e.message ?? e.toString();
    } catch (e) {
      receivedError();
      errorMessage = e.toString();
    }
  }
}
```

## Status Rule

- Khong declare lai `Status status = Status.none` neu project `BaseRepository` da co status/getter.
- Neu provider co nhieu operation doc lap, chi tao status rieng khi pattern hien tai trong module da lam vay, vi du `listStatus`, `detailStatus`, `submitStatus`.
- Khong lam ca man hinh reload vi mot state nho cua button.

## Consume State

Uu tien `SelectorBase`:

```dart
SelectorBase<XxxProvider>(
  selector: (ctx, p) => p.status,
  contextParrent: context,
  onRepositorySuccess: (repo) {
    final p = repo as XxxProvider;
    return YourWidget(data: p.items);
  },
  onRepositoryError: (repo) => ErrorIndicator(),
  onRepositoryNoData: (repo) => EmptyListIndicator(),
)
```

Dung `ConsumerBase` khi widget that su can rebuild rong:

```dart
ConsumerBase<XxxProvider>(
  contextParrent: context,
  onRepositorySuccess: (repo) => YourWidget(),
)
```

Direct read/watch:

```dart
context.read<XxxProvider>().fetchItems();
final items = context.watch<XxxProvider>().items;
final count = context.select((XxxProvider p) => p.items.length);
```

- Dung `context.read()` trong callback.
- Khong dung `context.watch()` trong callback.

## Loading

`BaseScreen` da wrap loading layer chung. Khong them `ProgressHUD` trong body widget.

## Error Dialog

```dart
OneUiDialog.showDialogByType(
  context: context,
  type: DIALOG_ERROR,
  title: LocaleKeys.notification,
  content: LocaleKeys.common_error,
  buttonCallback: () {},
);
```

## Rules

- Luon dung `startLoading`, `finishLoading`, `receivedError`, `receivedNoData`.
- Khong dung `setState` trong provider.
- Khong luu `BuildContext` trong provider.
- Khong parse JSON trong provider neu model xu ly duoc.
- Khong expose raw Dio `Response` len UI.
