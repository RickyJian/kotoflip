# material_ui

將專案由 `package:flutter/material.dart` 遷移至 `package:material_ui/material_ui.dart`。類別名稱不變，只換 import 來源與依賴。

執行前需參閱 `decision.md` 檔案才可開始執行。

## 加入依賴並執行自動遷移

執行方式：

```sh
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

遷移後檢查 `pubspec.yaml`、`pubspec.lock` 與 diff，確認只有 import 與依賴被改動。

- [ ] 核對官方頁面與 pub.dev 上 `material_ui` 的最新版本與指令
- [ ] `pubspec.yaml` 新增 `material_ui`
- [ ] 執行 `dart fix --apply --code=migrate_design_widgets`

## 核對 import 範圍

目前使用 `package:flutter/material.dart` 的檔案（共 9 個）：

- `lib/main.dart`
- `lib/core/widgets/msg_toast.dart`
- `lib/core/widgets/flip_card.dart`
- `lib/core/widgets/dashed_rrect_chip.dart`
- `lib/core/widgets/card_tag_chip.dart`
- `lib/core/widgets/dashed_rrect_painter.dart`
- `lib/core/widgets/rounded_label.dart`
- `lib/core/widgets/card_tag_dialog.dart`
- `lib/features/create_card/view/create_cards_page.dart`

注意事項：`test/widget_test.dart` 也需確認；`cupertino_icons` 不需異動。

- [ ] 上述檔案 import 皆改為 `package:material_ui/material_ui.dart`
- [ ] `test/` 下的 import 一併檢查
- [ ] 專案內不再有 `package:flutter/material.dart`

## 驗證

- [ ] `flutter analyze` 無 `deprecated_member_use` 與 `ambiguous_import`
- [ ] `flutter test` 通過（前置：`test/widget_test.dart` 仍是預設的計數器測試，需先改寫）
- [ ] App 可正常啟動，畫面與遷移前一致

## 總結

尚未開始。目前專案使用 Flutter 3.50.1，所有 widget 仍使用 `package:flutter/material.dart`。
