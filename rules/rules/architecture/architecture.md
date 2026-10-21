# Architecture Rules

Ban Claude cua `.cursor/rules/architecture/architecture.mdc`, da dieu chinh theo hard rule moi trong workflow.

## Pattern

```text
UI Widget
  -> SelectorBase<T> / ConsumerBase<T> / context.read|watch|select
      -> XxxRepositories extends BaseRepository<XxxService>
          -> XxxService extends BaseService
              -> Dio HTTP call -> UrlEOffice.*
```

## Layers

- `repository/<feature>_repositories.dart`: `XxxRepositories extends BaseRepository<XxxService>`; goi service,
  xu ly du lieu va giu state/status cua man (startLoading/finishLoading/receivedError/receivedNoData).
- `service/<feature>_service.dart`: `XxxService extends BaseService`; chi goi Dio + `fromJson`.
- Provider (`XxxProvider`) chi dung cho state chung toan app (provider global), khong nam trong luong goi API cua man.

## Module Map

| Package | Role |
|---|---|
| `vna_utilities` | Base classes, shared UI, utils, network |
| `vna_default` | Auth, splash, routes, global providers |
| `vna_office` | Core eOffice features |
| `vna_hrm` | HRM features |
| `vna_family` | VNA Family features |
| `vna_connect` | Chat |
| `vna_chat_ai` | AI chat |

## Feature Folder Structure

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

## Screen-Level Provider Registration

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

## BaseScreen Rule

- `*_screen.dart` phai return `BaseScreen` ben trong provider tree.
- Khong return truc tiep `Scaffold`.
- AppBar config qua `BaseScreen`: `title`, `hideLeftIcon`, `onLeftTap`, `leftIcon`, `rightIcon`, `rightIconWidget`, `showAppBar`, `appBarContent`, `backgroundColorBody`.
- Body widget chi chua content, khong co `Scaffold`, `AppBar`, `ProgressHUD`.

## HTTP

- JSON: `DioOption().createDio()`.
- Form: `DioOption().createDio(xFormUrl: true)`.
- Auth/custom interceptor: `HandleDio().initDio()`.
- URL: static getter trong `UrlEOffice`.

## Global Providers

Khong duplicate cac provider global:

- `AppProvider`
- `RouterProvider`
- `SettingsDefaultProvider`
- `NotificationRepositories`

## Hard Rules

- Khong dung BLoC, Riverpod, GetX.
- Widget khong goi API truc tiep.
- Khong register feature provider global neu chi dung trong feature.
- Provider khong luu `BuildContext`.
- Provider/widget khong expose raw Dio `Response`.
