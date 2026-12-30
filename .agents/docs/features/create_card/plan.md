# Plan: 新增單字卡

## 背景介紹
根據 [SPECS.md](../../SPECS.md)，「新增單字卡」是第一階段基本功能之一，也是單字卡相關功能（編輯、刪除、列表、群組）的前置基礎。單字卡本身在第一階段以標籤（CardTag，每張卡最多 5 個、每個 10 字元內）取代群組功能，讓使用者能更靈活地將單字分類。詳細 UI/UX 流程與規格決策見 [decision.md](decision.md)。

本次 plan **僅涵蓋「新增」流程**；剛新增卡片的「編輯」（decision.md 中的流程 1）不列入範圍，留待後續「編輯單字卡」spec 處理。

## 目標
在 Home 頁提供新增按鈕，導向獨立的新增單字卡 Page：使用者可依序輸入原文、譯文（正反卡片翻轉呈現），並標上標籤（必填，每張最多 5 個），可連續新增多張卡片（視覺堆疊最多 3 張），點擊完成後存入 sqlite 並導回 Home。標籤 autocomplete 延後到下一階段。

## 總結
- **sqlite 資料模型**（sqlite_schema）：尚未開始。
- **新增單字卡 Page UI**（page_ui）：Home 整備與 `flutter_screenutil` 設定已完成；卡片正反面內容切換與手動翻面可運作，翻轉動畫、edit/read 元件切換、送出後自動翻面、堆疊效果尚未實作。
- **儲存與驗證**（save_validation）：bloc 骨架與原文／譯文空白、重複檢查已有；sqlite 寫入、長度驗證、標籤預設規則、導回 Home 尚未完成。
- **標籤增刪改查、Toast、存檔後清除輸入**（card_tag_crud）：標籤顯示、新增、編輯已完成並實測（重複與達上限皆 toast 且 Dialog 不關閉，上限常數集中於 `CardTag.cardLimit`，toast 已改用自製 `MsgToast`）；刪除已實作、尚待實測；`CardTagChip` 的 `#` 尚待處理。存檔後清除輸入已實作（頁面持有 controller、存檔成功時清空，`FlipCard` 改為 `StatelessWidget`、controller 維持 nullable），尚待實測；頁面與 `FlipCard` 的 code review 調整項目分別列於 card_tag_crud、page_ui。
- 後續優化（一次性事件 effect 與 state 分離）與已知待修已併入 card_tag_crud。
- `flutter_screenutil` 的 `designSize` 為 Pixel 10 Pro 估算值 427×952，實作時建議以實機／模擬器實測值覆核。
