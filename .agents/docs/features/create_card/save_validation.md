# save_validation

儲存與驗證邏輯整合。

> 對應 [plan.md](plan.md) 「待執行」項目：儲存與驗證邏輯整合（必填/長度檢查、label 預設規則、完成後導回 Home）

執行前需參閱 `decision.md` 檔案才可開始執行。

## 表單驗證邏輯

- [ ] 原文：必填（空白檢查已在 bloc 實作），100 字元內（UI 目前 `maxLength` 為 50，需對齊）
- [ ] 譯文：必填（空白檢查已在 bloc 實作），100 字元內（UI 目前 `maxLength` 為 50，需對齊）
- [ ] label：必填（至少 1 個），每個 10 字元內（Dialog 已限制 10 字元），每張卡最多 5 個（Bloc 防呆與 toast 已於 card_tag_crud 完成）
- [ ] 總 label 種類已達 10 組時，禁止新建全新 label（僅能從既有 label 中選取）

## 存檔流程

- [ ] 點擊「完成」→ 驗證通過後寫入 sqlite（`word_cards` + `word_card_labels` 關聯，見 sqlite_schema）
- [ ] label 為新輸入值時，先寫入 `labels` 表再取得 `label_id`
- [ ] 存檔成功後卡片轉為 read mode（顯示編輯 icon，但編輯行為不在本次範圍）

現況（提前於 `page_ui.md` 動工期間一併完成的部分）：
- [x] `CreateCardBloc`／`CardSaved` event／`CreateCardInitial` state 骨架已建立，`FlipCard.onSaved` 已能把使用者輸入的 `front`/`back` 傳給 bloc（標籤保存在 bloc 的 state）
- [x] `model.FlipCard` 已加上 `copyWith`，欄位為 `tags: List<CardTag>`
- [x] 存檔後清空輸入內容為預期行為（非 bug）：`CreateCardBloc._cardSaved` 用 `card.copyWith(...)` 算出 `updated`，先 emit `CardState.saved`（頁面清空輸入框），再 `emit(const CreateCardInitial())` 重設回空白，符合「存檔後接著輸入下一張新卡片」的設計
- [ ] 待補：目前重設會連 labels 一起清空，尚未實作 `decision.md`「欄位驗證規則」中「第二張卡片起：預設帶入上一張卡片的 label」的規則；此項目暫緩，先不做
- [x] 原文／譯文空白與兩者相同的檢查已在 `_cardSaved` 實作（emit `CardState.frontIsEmpty`／`backIsEmpty`／`duplicated`，頁面以 `MsgToast` 提示）
- [ ] 長度上限（100 字元）與 label 必填檢查尚未串接
- [ ] sqlite 寫入（`// TODO: save in sqlite`）尚未實作

## 完成後導頁

- [ ] 釐清「完成」按鈕的行為範圍：是否每次點擊「完成」都會導回 Home，或僅在使用者不再點擊「新增」繼續下一張時才導回 Home（目前 decision.md 兩則決策看似分別描述「單張存檔」與「離開頁面」，實作前需與開發人員再次確認觸發時機是否為同一顆按鈕）
- [ ] 依確認結果實作導頁邏輯（Navigator 導回 Home）

## 總結

雖然 `page_ui.md` 尚未全部完成，但「存檔流程」的 bloc 骨架已提前建立（`CreateCardBloc`、`CardSaved`、`copyWith`）。存檔後清空輸入內容是預期行為（非 bug），但 label 延續上一張卡片的規則尚未實作，暫緩處理。空白／重複檢查已完成，長度與 label 必填、sqlite 寫入、「完成後導頁」尚未完成。存檔後清除輸入框內容改由 [card_tag_crud.md](card_tag_crud.md) 追蹤。「完成後導頁」章節仍有一項待釐清的行為細節，需要在開始實作前先確認。
