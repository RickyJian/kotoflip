# card_tag_chip

`CardTagChip`（[card_tag_chip.dart](../../../lib/core/widgets/card_tag_chip.dart)）的 UI Design 與後續調整。

執行前需參閱 `decision.md` 檔案才可開始執行。

## UI Design：外框與配色

移除 `BoxDecoration` 的 `border`，改設 `color`。顏色參數由 `borderColor`／`textColor` 改為 `backgroundColor`／`textColor`，預設值不再寫死 `Colors.green`。刪除按鈕的 `Icon` 使用 `textColor`（目前未指定，吃的是主題預設色）。

注意事項：
- `borderWidth` 參數移除後，呼叫端 `FlipCard` 需一併調整。
- 「#新增標籤」（`DashedRRectChip`）高度含 `2 * _tagBorderWidth`，移除 chip 外框後兩者高度會差 2，需對齊。

- [ ] 討論背景色與文字色（暫緩，後續討論；候選：主題的 `colorScheme.secondaryContainer` / `onSecondaryContainer`，支援 dark／light）
- [ ] 移除外框邊線與 `borderColor`、`borderWidth` 參數
- [ ] 加上背景色並調整文字顏色
- [ ] 刪除按鈕顏色與文字同步
- [ ] 對齊「#新增標籤」按鈕高度

## UI Design：刪除按鈕與中文字對齊

現象：刪除按鈕與中文字看起來沒有對齊。

推測原因（尚未實測驗證）：`Row` 置中的是兩邊的外框。`Icon` 的圖形在框內置中，但中文字使用系統 fallback 字型，ascent／descent 不對稱，字形在行框內會偏上或偏下。

研究方向，依序嘗試：
1. `TextStyle(height: 1.0, leadingDistribution: TextLeadingDistribution.even)`
2. `StrutStyle(forceStrutHeight: true)` 固定行高
3. 以上無效才用 `Transform.translate` 微調（各平台字型不同，偏移量不保證通用）

- [ ] 重現：比對中文、英文、日文標籤（iOS／Android），確認偏移方向；一併確認是垂直對齊還是左右間距的問題
- [ ] 依研究結果修正

## 元件既有待辦

自 [card_tag_crud.md](../features/create_card/card_tag_crud.md) 移入。

- [ ] `'#${tag.text}'` 改為 `tag.text`，`#` 由 `FlipCard` 加（見 create_card 的 decision.md「chip 元件原樣顯示文字」）
- [ ] 決定 `onEdited` 是否改名為 `onPressed`

## 總結

尚未開始。背景色與文字色暫緩決定，後續討論。
