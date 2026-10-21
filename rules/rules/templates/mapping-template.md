# Feature Mapping Template

Ban Claude cua `.cursor/rules/templates/mapping-template.mdc`, dieu chinh `ProgressHUD` theo `BaseScreen`.

## Header

```markdown
# Feature: <Ten Feature> Mapping

Feature: `<feature>`
Variant: `<variant neu co>`
Date: `<YYYY-MM-DD>`
Status: Draft -> Approved
```

## 1. INPUTS

### 1.1 SRS Reference

| Field | Value |
|---|---|
| SRS File | `<path>` |
| Export Folder | `<path neu co>` |
| Version | `<version>` |
| Owner | `<owner>` |

### 1.2 Figma Design

| Screen | Figma URL | Node ID |
|---|---|---|
| List Screen | `<url>` | `<node-id>` |
| Detail Screen | `<url>` | `<node-id>` |

### 1.3 User Stories

```markdown
- US-01: As a <user>, I want to <action> so that <goal>
- US-02: ...
```

## 2. DESIGN -> CODE MAPPING

### 2.1 Screen Mapping

| Figma Screen | Code File | Route |
|---|---|---|
| List Screen | `list_<feature>_screen.dart` | `/listFeature` |

### 2.2 Component Mapping

| Figma Component | Code Widget | Props |
|---|---|---|
| Header | `BaseScreen` app bar | `title` |
| Item Card | `item_<feature>_widget.dart` | `item`, `onTap` |
| Empty State | `EmptyListIndicator` | message |
| Loading | `BaseScreen` + provider status | - |
| Error | `ErrorIndicator` | message |

### 2.3 Style Mapping

| Figma Style | Code Token |
|---|---|
| Primary/500 | `ColorApp.brand` |
| Primary/700 | `ColorApp.brandDark` |
| Text/Heading | `OneUiText.heading` |
| Text/Body | `OneUiText.common` |
| Background | `ColorApp.backgroundDefault` |
| Card BG | `Colors.white` |
| Radius | `BorderRadius.circular(15~20)` |

## 3. DATA MODELS

### 3.1 Entity Mapping

| SRS/API Field | Model Field | Type | Required | Notes |
|---|---|---|---|---|
| ID | `id` | `int?` | no | from API |

### 3.2 Model Code Notes

```dart
class FeatureModel {
  final int? id;
  final String? title;
}

class FeatureResponse {
  final List<FeatureModel>? data;
  final int? status;
  final String? message;
}
```

## 4. API MAPPING

### 4.1 Endpoint Mapping

| Action | API Endpoint | Method | Service Method |
|---|---|---|---|
| Load List | `/events` | GET | `getItems()` |

### 4.2 Request/Response

```json
{
  "content": [],
  "totalElements": 0
}
```

## 5. STATE MANAGEMENT

```text
Screen (StatefulWidget + MultiProvider + BaseScreen)
  -> Body<Feature>Widget (SelectorBase)
      -> <Feature>Repositories extends BaseRepository<<Feature>Service>
          -> status: BaseRepository managed
          -> items: List<<Feature>Model>
          -> <Feature>Service extends BaseService
              -> Dio HTTP -> UrlEOffice.<endpoint>
```

## 6. VARIANT DIFFERENCES

| Aspect | Base | Variant |
|---|---|---|
| Title | `<title>` | `<variant title>` |
| API | `<endpoint>` | `<endpoint>` |
| Bottom Bar | `<yes/no>` | `<yes/no>` |

## 7. FILE STRUCTURE OUTPUT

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
└── widgets/
    └── body_<feature>_widget.dart
```

## 8. IMPLEMENTATION NOTES

- Khong dung `Scaffold` truc tiep neu `BaseScreen` dap ung du.
- Khong set `bottomNavigationBar` neu requirement khong co.
- Title qua `BaseScreen(title: LocaleKeys.xxx)`.
- Import utilities bang `package:vna_utilities/index.dart`.
- Style theo `ColorApp.*`, `OneUiText.*`, `LocaleKeys.*`.

## 9. REVIEW CHECKLIST

- Mapping du SRS requirements.
- Mapping du Figma screens/components hoac placeholder ro.
- API endpoints dung theo SRS/Postman.
- Models du fields tu API response.
- Variant differences ghi ro.
- Architecture dung Provider/Service/BaseScreen.
- Import paths dung convention.
