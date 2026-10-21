# Naming Conventions

Ban Claude cua `.cursor/rules/standards/naming.mdc`.

## File Names

| Type | Pattern | Example |
|---|---|---|
| Screen | `*_screen.dart` | `home_office_screen.dart` |
| Repository (feature) | `*_repositories.dart` trong `repository/` | `home_office_repositories.dart` |
| Service | `*_service.dart` | `home_office_service.dart` |
| Provider (global) | `*_provider.dart` | `app_provider.dart` |
| Model | `*_model.dart` | `count_menu_model.dart` |
| Body widget | `body_*_widget.dart` | `body_home_office_widget.dart` |
| Item widget | `item_*.dart` | `item_document.dart` |
| Feature dirs | `model/`, `repository/`, `service/`, `widgets/` | `repository/` |

## Class Names

| Type | Pattern | Example |
|---|---|---|
| Screen | `XxxScreen` | `HomeOfficeScreen` |
| Repository (feature) | `XxxRepositories` | `HomeOfficeRepositories` |
| Provider (global) | `XxxProvider` | `AppProvider` |
| Service | `XxxService` | `HomeOfficeService` |
| Model | `XxxModel` | `CountMenuModel` |
| Body widget | `BodyXxxWidget` | `BodyHomeOfficeWidget` |
| Item widget | `ItemXxx` | `ItemDocument` |
| Core UI | `OneUi*` | `OneUiButton`, `OneUiText` |
| Route args | `XxxArgs` or `XxxArg` | `DetailClubArgs` |

## Variables And Methods

- Dung `camelCase`.
- Boolean: `isXxx`, `showXxx`, `hasXxx`.
- Async method: `Future<void>` + `async/await`.
- Status field: tranh declare `status` neu `BaseRepository` da co; neu nhieu operation thi dung `statusXxx`, `listStatus`, `detailStatus`, `submitStatus` theo pattern module.

## Routes

```dart
static const String featureName = "/featureName";

Navigator.pushNamed(
  context,
  Routes.featureName,
  arguments: {'key': value},
);
```

## Localization Keys

```dart
LocaleKeys.someKey;
LocaleKeys.KeyIOffice_xxx;
LocaleKeys.KeyVNAFamily_xxx;
```

## Module Import Prefix

| Module | Package |
|---|---|
| Shared UI/utils | `vna_utilities` |
| Office features | `vna_office` |
| HRM | `vna_hrm` |
| Family | `vna_family` |
| Chat | `vna_connect` |
| Auth/default | `vna_default` |
