# Code Review Criteria

Ban Claude cua `.cursor/rules/review/review-criteria.mdc`, uu tien hard rule moi.

## Findings Order

Khi user yeu cau review, tra findings truoc, theo thu tu:

1. Hard-rule violation blocking.
2. Architecture bug.
3. Logic/security bug.
4. Performance/style issue.
5. Test/verification gap.

Neu khong co issue, noi ro review clean va neu con test gap thi neu.

## Hard Rules

### Screen Phai Dung BaseScreen

Fail neu `*_screen.dart` return truc tiep `Scaffold`.

```dart
return BaseScreen(
  title: LocaleKeys.title,
  backgroundColorBody: ColorApp.backgroundDefault,
  body: SelectorBase<XxxRepositories>(...),
);
```

### Body Chi Chua Content

Fail neu body widget co:

- `Scaffold`
- `AppBar`
- `ProgressHUD`

Body dung:

```dart
SelectorBase<XxxRepositories>(
  selector: (ctx, p) => p.status,
  contextParrent: context,
  onRepositorySuccess: (repo) => _buildContent(repo as XxxRepositories),
)
```

### Import Utilities

Dung:

```dart
import 'package:vna_utilities/index.dart';
```

Khong import truc tiep cac file con trong `vna_utilities` neu index da export.

## Auto Detect

```bash
if grep -q "return Scaffold(" *_screen.dart; then
  echo "FAIL: screen uses Scaffold directly"
fi

if grep -q "appBar: AppBar\|return ProgressHUD(" widgets/body_*.dart; then
  echo "FAIL: body widget has AppBar/ProgressHUD"
fi
```

Neu co script:

```bash
./.git_hooks/auto_review.sh <feature_dir> <feature_name>
```

## Issue Can Fix Ngay

- Hardcoded colors -> `ColorApp.*`.
- Hardcoded strings -> `LocaleKeys.*`.
- Hardcoded `TextStyle` -> `OneUiText.*`.
- Hardcoded URLs -> `UrlEOffice.*`.
- `print()` / unnecessary `debugPrint()` -> xoa.
- TODO/FIXME thuoc pham vi feature -> implement hoac xoa.
- `setState` trong Provider -> dung provider state + `notifyListeners()`.
- Luu `BuildContext` -> bo.
- Thieu mounted check sau await/post-frame -> them `if (!mounted) return;`.
- Provider declare lai `Status status` khi `BaseRepository` da co -> xoa/tranh duplicate.

## Architecture Violations

- Widget goi API truc tiep.
- Provider parse JSON thay vi model.
- Service expose raw Dio `Response`.
- Feature provider register global khong can thiet.
- Them BLoC/Riverpod/GetX.

## Performance Issues

- Dung `ConsumerBase` trong khi `SelectorBase` la du.
- Thieu `const`.
- Tinh toan nang trong `build()`.
- Network image dung `Image.network` thay vi `AppNetworkImage`.
- `ListView.builder` item co height co dinh nhung khong co `itemExtent`.

## Logic Bugs

- Null assertion `!` khong an toan.
- `void async` thay vi `Future<void>`.
- Empty catch block.
- DateTime parse khong `.toLocal()` khi can timezone local.
- Floating point compare bang `==`.
- Tao list tu `map/toList` nhung khong dung.

## Memory Leaks

Check dispose/cancel cho:

- `AnimationController`
- `StreamSubscription`
- `Timer`
- `FocusNode`
- `TextEditingController`

## Security

- Khong log password, token, secret.
- Khong hardcode API key/credential.
- Khong expose request/response nhay cam trong log.

## Verification

Uu tien chay:

```bash
dart format <files>
flutter analyze <files-or-project>
flutter test
```

Neu khong chay duoc, ghi ro ly do.
