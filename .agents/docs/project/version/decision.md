# DECISION

## 遷移 Material 至 material_ui 套件

**討論**：Flutter 3.50 起 `package:flutter/material.dart` 已棄用，官方改由 `material_ui` 套件提供，初始 1.0.0 與 SDK 內凍結版本一致，之後以 semver 獨立發版（規劃每週）。專案目前使用 Flutter 3.50.1，需決定是否遷移與遷移方式。
**選項**：
- A. 使用官方自動遷移 `dart fix --apply --code=migrate_design_widgets` — 一次改寫所有 import，快速；需事後檢查 diff 與 `pubspec.yaml`
- B. 手動新增套件並逐檔替換 import — 完全可控；檔案多時較耗時
- C. 暫不遷移 — 目前仍可編譯，但會出現 `deprecated_member_use` 警告，且之後 SDK 內建版本不再更新
**決定**：採用 A，再以 B 的方式核對（`flutter pub add material_ui`，並確認 import 皆為 `package:material_ui/material_ui.dart`）
**理由**：專案僅 9 個檔案 import Material，且未使用 `flutter_localizations`，沒有 `ambiguous_import` 風險；官方指令即可涵蓋。
**被否決的原因**：C 會持續累積棄用警告，且內建版本已凍結，之後才遷移成本更高。
**時間**：2026-12-06

## 不新增 cupertino_ui

**討論**：官方同時提供 `cupertino_ui`，是否一併新增。
**決定**：不新增
**理由**：專案未 import `package:flutter/cupertino.dart`；`pubspec.yaml` 的 `cupertino_icons` 是獨立的圖示字型套件，與此次遷移無關，維持不動。
**時間**：2026-12-06

## 不處理的項目

**討論**：官方文件提到的 `flutter_localizations` 與 gen-l10n 注意事項、`MaterialUiCompatibilityBridge`（相容橋接）是否需要處理。
**決定**：目前不處理
**理由**：專案未使用 `flutter_localizations`、未啟用 gen-l10n；依賴套件（`flutter_screenutil`、`fluttertoast` 等）若有與 Material 型別耦合的 API，遷移後才會顯現，屆時再評估是否需要橋接。
**備註**：未來實作 i18n（SPECS：繁中、日文、英文）時，須改用 `GlobalMaterialLocalizations.delegates`（來自 `material_ui`），並留意官方記載的 gen-l10n 在 3.50 的已知問題（非英文語系於執行期失敗；官方 workaround 為手動組合 delegates 或於 `l10n.yaml` 加 `header: '// ignore_for_file: deprecated_member_use'`）。
**時間**：2026-12-06

## 資訊來源可信度

**討論**：以上遷移細節（指令、import 字串、版本時程）來自對官方頁面的擷取摘要，非逐字原文。
**決定**：實作前須以官方頁面與 [pub.dev/packages/material_ui](https://pub.dev/packages/material_ui) 再次核對指令與套件版本。
**時間**：2026-12-06
