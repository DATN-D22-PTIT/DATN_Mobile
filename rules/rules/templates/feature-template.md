# Feature Template

Ban Claude cua `.cursor/rules/templates/feature-template.mdc`, da sync voi hard rule moi.

## Bat Buoc Khi Tao Feature Moi

1. Tao scaffold/code theo template.
2. Tao/cap nhat `<feature>_mapping.md`.
3. Tao/cap nhat `DEVELOPMENT_STATUS.md`.
4. Auto-review + fix issue.
5. Cap nhat status dev/review/fix.

## Folder Structure

```text
<feature>/
├── <feature>_screen.dart
├── <feature>_mapping.md
├── repository/
│   └── <feature>_repositories.dart
├── service/
│   └── <feature>_service.dart
├── model/
│   └── <feature>_model.dart
├── widgets/
│   └── body_<feature>_widget.dart
└── DEVELOPMENT_STATUS.md
```

## Service Template

```dart
import 'package:vna_utilities/index.dart';
import '../model/feature_name_model.dart';

class FeatureNameService extends BaseService {
  FeatureNameService(Dio client) : super(client);

  Future<FeatureNameResponse> getItems() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<FeatureNameResponse>(
        Options(method: 'POST').compose(
          client.options,
          UrlEOffice.endpoint,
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

## Repository Template

```dart
import 'package:vna_utilities/index.dart';
import '../service/feature_name_service.dart';
import '../model/feature_name_model.dart';

class FeatureNameRepositories extends BaseRepository<FeatureNameService> {
  FeatureNameRepositories(FeatureNameService service) : super(service);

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

## Screen Template

```dart
import 'package:vna_utilities/index.dart';
import 'repository/feature_name_repositories.dart';
import 'service/feature_name_service.dart';
import 'widgets/body_feature_name_widget.dart';

class FeatureNameScreen extends StatefulWidget {
  const FeatureNameScreen({super.key});

  @override
  State<FeatureNameScreen> createState() => _FeatureNameScreenState();
}

class _FeatureNameScreenState extends State<FeatureNameScreen> {
  @override
  Widget build(BuildContext context) {
    final Dio dio = DioOption().createDio();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FeatureNameRepositories(FeatureNameService(dio)),
        ),
      ],
      child: BaseScreen(
        title: LocaleKeys.featureNameTitle,
        hideLeftIcon: true,
        backgroundColorBody: ColorApp.backgroundDefault,
        body: const BodyFeatureNameWidget(),
      ),
    );
  }
}
```

## Body Widget Template

```dart
import 'package:vna_utilities/index.dart';
import '../repository/feature_name_repositories.dart';

class BodyFeatureNameWidget extends StatefulWidget {
  const BodyFeatureNameWidget({super.key});

  @override
  State<BodyFeatureNameWidget> createState() => _BodyFeatureNameWidgetState();
}

class _BodyFeatureNameWidgetState extends State<BodyFeatureNameWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FeatureNameRepositories>().fetchItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SelectorBase<FeatureNameRepositories>(
      selector: (ctx, p) => p.status,
      contextParrent: context,
      onRepositorySuccess: (repo) {
        final p = repo as FeatureNameRepositories;
        return _buildContent(p);
      },
    );
  }

  Widget _buildContent(FeatureNameRepositories p) {
    if (p.items.isEmpty) {
      return Center(
        child: Text(LocaleKeys.noData, style: OneUiText.common),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: p.items.length,
      itemBuilder: (_, i) => _buildItem(p.items[i]),
    );
  }

  Widget _buildItem(FeatureNameModel item) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorApp.backgroundDefault),
      ),
      child: Text(item.title ?? '', style: OneUiText.common),
    );
  }
}
```

## Route Registration

Trong `vna_default/lib/resources/routes.dart` hoac route file hien co cua module:

```dart
static const String featureName = "/featureName";

case Routes.featureName:
  return MaterialPageRoute(
    builder: (_) => const FeatureNameScreen(),
    settings: const RouteSettings(name: Routes.featureName),
  );
```

## Checklist

- Screen dung `BaseScreen`, khong `Scaffold` truc tiep.
- Body khong co `Scaffold`, `AppBar`, `ProgressHUD`.
- Service extends `BaseService`, co `_setStreamType`, dung `UrlEOffice.*`.
- Repository `XxxRepositories` (folder `repository/`) extends `BaseRepository<XxxService>`, khong declare lai `Status status` neu base da co.
- Body dung `SelectorBase`.
- Colors `ColorApp.*`, text `OneUiText.*`, strings `LocaleKeys.*`, URLs `UrlEOffice.*`.
- Route dang ky dung convention.
- `DEVELOPMENT_STATUS.md` duoc tao/cap nhat.
