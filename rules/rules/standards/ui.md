# UI Rules

Ban Claude cua `.cursor/rules/standards/ui.mdc`, co dieu chinh AppBar theo `BaseScreen`.

## Never

- Khong hardcode hex color; dung `ColorApp.*`.
- Khong dung `psWidth()` / `psHeight()` cho layout sizing.
- Khong hardcode inline `TextStyle`; dung `OneUiText.*`.
- Khong hardcode string hien thi; dung `LocaleKeys.*`.
- Khong tu them text scaling rieng.

## Colors

| Token | Hex | Dung cho |
|---|---|---|
| `ColorApp.brand` | `#006885` | Primary |
| `ColorApp.brand2` / `colorDBA410` | `#DBA410` | Gold/secondary |
| `ColorApp.textDefault` | `#00313E` | Body text |
| `ColorApp.textGrey` | `#928E85` | Secondary text |
| `ColorApp.backgroundDefault` | `#F8FCFF` | Screen background |
| `ColorApp.line` | `#C9D4E4` | Divider |
| `ColorApp.statusSuccess` | `#0CBA71` | Success |
| `ColorApp.statusWarning` | `#DE842F` | Warning |
| `ColorApp.statusFail` | `#FF0000` | Error |

## Sizing

Dung so co dinh cho padding, margin, width, height, radius, icon size:

```dart
const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
const SizedBox(height: 12)
BorderRadius.circular(16)
```

Uu tien `const` khi value khong doi.

## Text Styles

| Style | Size | Weight |
|---|---:|---|
| `OneUiText.common` | 14 | w400 |
| `OneUiText.labelTextStyle` | 12 | w400 |
| `OneUiText.textFieldStyle` | 14 | w600 |
| `OneUiText.hintTextStyle` | 14 | w600 |
| `OneUiText.focusTextStyle` | 14 | w400 brand |
| `OneUiText.disableTextStyle` | 14 | w400 grey |

## Card / Container Pattern

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: ColorApp.backgroundDefault),
  ),
)
```

## BaseScreen AppBar

Khong tao `AppBar` truc tiep trong feature screen/body neu `BaseScreen` dap ung du:

```dart
BaseScreen(
  title: LocaleKeys.title,
  hideLeftIcon: true,
  backgroundColorBody: ColorApp.backgroundDefault,
  body: const BodyXxxWidget(),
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

## Theme Notes

- `useMaterial3: false`.
- Font: OpenSans tu `vna_utilities`.
- Scaffold background default: `Colors.white`.
