# VNA Office Claude Rules Index

Ban do rule cho Claude Code, chuyen tu `.cursor/rules`.

## Tree

```text
.claude/rules/
├── README.md
├── vnpt-workflow.md
├── workflow/
│   ├── vnpt-workflow.md
│   └── feature-mapping-workflow.md
├── templates/
│   ├── feature-template.md
│   └── mapping-template.md
├── architecture/
│   ├── architecture.md
│   ├── provider.md
│   └── api.md
├── standards/
│   ├── ui.md
│   ├── naming.md
│   ├── performance.md
│   └── widgets.md
└── review/
    └── review-criteria.md
```

## When To Read

| Tinh huong | Doc file |
|---|---|
| Slash command workflow | `workflow/vnpt-workflow.md` |
| SRS/Figma/Postman mapping | `workflow/feature-mapping-workflow.md` + `templates/mapping-template.md` |
| Tao feature moi | `templates/feature-template.md` + `architecture/*` + `standards/*` |
| Viet provider/service | `architecture/provider.md` + `architecture/api.md` |
| Viet UI | `standards/ui.md` + `standards/widgets.md` + `standards/performance.md` |
| Naming/route | `standards/naming.md` |
| Review/fix | `review/review-criteria.md` |

## Hard Rule Summary

- Screen dung `BaseScreen`, khong `Scaffold` truc tiep.
- Body khong co `Scaffold`, `AppBar`, `ProgressHUD`.
- Import utilities bang `package:vna_utilities/index.dart`.
- Repository `XxxRepositories` (folder `repository/`) extends `BaseRepository<XxxService>`, khong duplicate status neu base da co.
- Service extends `BaseService`, dung `_setStreamType<T>()` va `client.fetch<Map<String, dynamic>>()`.
- UI dung `ColorApp.*`, `OneUiText.*`, `LocaleKeys.*`, `UrlEOffice.*`.
- Khong BLoC/Riverpod/GetX.
- Khong log data nhay cam.
- Ma `403` = access token het han (toan he thong): `AuthInterceptor` tu refresh + goi lai; feature khong tu xu ly token (xem `architecture/api.md`).
