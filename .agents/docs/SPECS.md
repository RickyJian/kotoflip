# Specs

## 基本功能

**第一階段**

1. 新增單字卡
2. 編輯單字卡
3. 刪除單字卡
4. 單字卡列表
5. 單字卡群組（根據 label 群組自己 focus 的單字項目）

**後續階段**

1. 單字卡群組統計資訊
2. 匯入/匯出單字卡

## 單字卡功能

**第一階段**

1. label（最多 10 組；補充：代替群組功能，為了更靈活地將單字分群，而不是在各個群組都新增一樣的項目）

**後續階段**

1. 統計資訊
2. 發音

## 挑戰功能

**第一階段**

1. 全部
2. 單字卡群組

> shuffle 全部 or 單字卡群組

**後續階段**

1. 進階 shuffle 功能（根據統計將最少練習的排在最上方、最新的排序在最上方）

## 設定

**第一階段**

1. i18n：台灣繁體中文、日文、英文
2. theme：dark、light

## 不在範圍內

1. **視障使用者支援（螢幕閱讀器）**：本 App 為單字練習工具，使用者需要看得到單字才能使用，因此不針對螢幕閱讀器（VoiceOver、TalkBack）做無障礙適配。實作時不需要為此補 `Semantics`、`tooltip`（作為語意標籤）等屬性。
   - 範圍僅限「看不到畫面」的情境；其他項目（如文字色彩對比、點擊範圍大小）不在此決定內，另行評估。
   - 決定時間：2026-10-10
2. **橫向（landscape）使用**：本 App 僅支援直向（portrait）使用，不針對橫向調整版面（例如鍵盤彈出時 dialog 高度不足的處理）。
   - 後續待辦：鎖定螢幕方向為直向（`SystemChrome.setPreferredOrientations`，並同步調整 iOS `Info.plist` 與 Android `AndroidManifest.xml` 的方向設定）。
   - 決定時間：2026-10-11

---

## Project Structure

採用 feature-first 架構：

```
lib/
  core/           # 跨功能共用（常數、widgets/ 共用元件）
  models/         # 共用 domain model
  repositories/   # 共用資料存取層（跨功能重用，尚未建立）
  features/
    <feature>/    # 各功能自成一包（bloc、view、widgets）
```

## Core Widgets

`lib/core/widgets/` 為跨功能共用元件。

- **FlipCard**：單字卡翻卡元件。上方顯示 label（`RoundedLabel`）與翻面按鈕，中間為文字輸入框（`TextField`，目前最多 50
  字，規格為 100 字），其下為標籤區塊，edit 模式下方提供清除、存檔按鈕。
- **RoundedLabel**：圓角膠囊狀標籤，用於顯示單字卡的 label 文字。
- **CardTagChip**：單字卡標籤，edit 模式下可點擊編輯、按 X 刪除。
- **DashedRRectChip**：虛線外框按鈕（「#新增標籤」），外框由 `DashedRRectPainter` 繪製。
- **CardTagDialog**：新增／編輯標籤的對話框。
- **MsgToast**：提示訊息（info／success／error）。
- **NoEmojiInputFormatter**：禁止輸入 emoji 的 `TextInputFormatter`。
