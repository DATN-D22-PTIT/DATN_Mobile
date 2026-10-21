# Reusable Widgets

Ban Claude cua `.cursor/rules/standards/widgets.mdc`.

Import mac dinh:

```dart
import 'package:vna_utilities/index.dart';
```

## Buttons

```dart
OneUiButton(
  text: LocaleKeys.save,
  onPress: () {},
  backgroundColor: ColorApp.brand,
  textColor: Colors.white,
  width: double.infinity,
)
```

## Dialogs

```dart
OneUiDialog.showDialogByType(
  context: context,
  type: DIALOG_SUCCESS,
  title: LocaleKeys.notification,
  content: LocaleKeys.someMessage,
  buttonCallback: () {},
);
```

```dart
OneUiDialog.showLoading(context);
```

## State Consumers

```dart
SelectorBase<XxxRepositories>(
  selector: (ctx, p) => p.status,
  contextParrent: context,
  onRepositorySuccess: (repo) => YourWidget(),
)
```

```dart
ConsumerBase<XxxRepositories>(
  contextParrent: context,
  onRepositorySuccess: (repo) => YourWidget(),
)
```

## Empty / Error States

| Widget | Dung cho |
|---|---|
| `EmptyListIndicator()` | Danh sach rong |
| `ErrorIndicator()` | Trang thai loi |
| `NoConnectionIndicator()` | Mat mang |
| `ExceptionIndicator()` | Exception chung |

## Forms And Input

| Widget | Dung cho |
|---|---|
| `CoreForm` | Form wrapper |
| `CoreSuffixIcon` | Suffix icon text field |
| `AutocompleteLabelWidget` | Autocomplete input |
| `OTPWidget` | OTP input |

## File Handling

| Widget | Dung cho |
|---|---|
| `FileAttachmentField` | File picker |
| `FileCollection` | Hien thi danh sach file |
| `ViewFileScreen` | Viewer full-screen |
| `ViewFileEditScreen` | Viewer co edit action |

## Pickers / Selectors

| Widget | Dung cho |
|---|---|
| `CalendarBottomSheet` | Date picker bottom sheet |
| `CatalogSelector` | Dropdown/catalog selector |
| `HorizontalDatePicker` | Date scroll ngang |
| `ReminderDateBottomSheet` | Chon ngay nhac |
| `TextAreaBottomSheet` | Nhap text bottom sheet |
| `ColorSelector` | Chon mau |

## Misc

| Widget | Dung cho |
|---|---|
| `AvatarWithInfo` | Avatar + thong tin |
| `CheckboxItem` | Checkbox styled |
| `RecipientTableComponent` | Bang nguoi nhan |
| `DocumentDetailExpandWidget` | Detail expandable |
| `OverlayDialog` | Popup overlay |
| `ToastWidget` | Toast |
| `AppNetworkImage` | Cached network image |
