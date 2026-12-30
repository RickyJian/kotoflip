# Plan: Flutter 3.50 版本升級（material_ui 遷移）

## 背景介紹

Flutter 將 Material 與 Cupertino 函式庫拆成獨立的 pub.dev 套件（`material_ui`、`cupertino_ui`）。自 Flutter 3.50 起，SDK 內建的 `package:flutter/material.dart`、`package:flutter/cupertino.dart` 正式棄用(deprecated)。

- 本專案目前使用的 Flutter 為 3.50.1（stable），Dart SDK 限制為 `^3.12.2`。
- 專案內所有 widget 仍使用 `package:flutter/material.dart`；未使用 `cupertino.dart`，也未使用 `flutter_localizations` 與 gen-l10n（無 `l10n.yaml`）。
- 參考來源：[Flutter breaking changes：Material UI and Cupertino UI](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)（頁面更新日 2026-11-23）。

## 目標

- 將專案的 Material 依賴從 `package:flutter/material.dart` 遷移至 `package:material_ui/material_ui.dart`。
- 類別與符號名稱不變，只更換 import 來源與 `pubspec.yaml` 依賴，不調整任何 UI 行為。

## 總結

尚未開始實作，僅完成資訊整理與決策記錄。遷移項目見 `material_ui.md`。
