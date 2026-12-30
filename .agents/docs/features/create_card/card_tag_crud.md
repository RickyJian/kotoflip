# card_tag_crud

卡片標籤（CardTag）增刪改查、Toast UI 與存檔後清除輸入。承接 [page_ui.md](page_ui.md)「label（tag）輸入區塊」的 Dialog 呼叫與綁定、Dialog 行為待決定事項；並收納「存檔後清除輸入」「已知待修」「後續優化」。

前置：`page_ui`（標籤顯示元件）

執行前需參閱 `decision.md` 檔案才可開始執行。

## 現況盤點（依目前工作區程式碼）

已完成：
- `CardTag` model 有 `copyWith`；`FlipCard` model 的 `tags: List<CardTag>`；`CardSaved` event 只帶 `front`、`back`，標籤保存在 bloc 的 state
- `CardTagDialog`：10 字元上限、禁止 `#`、禁止 emoji、字數計數、空白停用「存檔」、Enter 送出；`_save()` 只呼叫 `onSaved`，不再 `pop()`（「取消」才自行 `pop()`）
- `FlipCard`：`tags`、`editMode`、`onTagAddPressed`、`onTagEditPressed`、`onTagSaved`、`onTagDeletePressed`；`Wrap` 顯示 chip + 虛線「#新增標籤」（上限 5 個）；已移除假 Dialog，改呼叫 `onTagEditPressed`
- `CreateCardBloc`：`CardTagSaved` 與 `_cardTagSaved`，新增 tag 以 `Ulid` 產生 id，同卡內文字重複則 emit `CardTagState.duplicated`；新增且已達上限（`CardTag.cardLimit` = 5）則 emit `CardTagState.limitReached`，兩者皆 emit 後重置並 `return`；成功則新增／取代並 emit `saved` 後重置；`CardTagDeleted` 與 `_cardTagDeleted`，以 `where` 產生不含該 id 的新清單並 emit（維持 `isFront`）
- 5 個上限常數集中於 `CardTag.cardLimit`（[card_tag.dart](../../../../lib/models/card_tag.dart)），`FlipCard` 與 Bloc 共用
- 頁面：開 Dialog 前取出 `bloc`，以 `BlocProvider.value` + `BlocListener` 包住 Dialog；`saved` 關閉 Dialog、`duplicated`、`limitReached` 以 `MsgToast` 提示且 Dialog 不關閉（新增與編輯共用 `_showTagDialog`）
- `notice` 欄位已移除；toast 改用自製 `MsgToast`（[msg_toast.dart](../../../../lib/core/widgets/msg_toast.dart)，底層仍以 `fluttertoast` 的 `FToast` 實作；頁面不直接使用 `fluttertoast`）

增刪改查進度：

| 操作 | 狀態 | 說明 |
|---|---|---|
| 查（顯示） | 完成 | `#` 目前仍由 `CardTagChip` 加（待修，見「編輯標籤」） |
| 新增 | 完成 | 重複驗證、5 個上限（Bloc 防呆 + toast）、Dialog 保持開啟、不誤翻面皆已運作 |
| 編輯 | 大致完成 | Dialog 預填、Bloc 取代、重複排除自己、文字沒變可關閉皆已實測；`CardTagChip` 的 `#` 待修 |
| 刪除 | 已實作，待實測 | chip 的 X、頁面、Bloc event 與 handler 已串接 |

## 新增標籤修正

驗證放 Bloc 的原則見 `decision.md`「標籤重複驗證放 Bloc，一次性事件沿用 enum」。

- [x] `_cardTagSaved` 成功時 emit 維持 `isFront`（已實測不再誤翻面）；`saved` 之後再 emit 一次重置，確保「文字沒變」的編輯也能關閉 Dialog
- [x] `_cardTagSaved` 新增時檢查上限（`id.isEmpty && length >= CardTag.cardLimit`）：emit `limitReached` 並重置後 `return`；頁面 Dialog 的 listener 以 toast 顯示「每張卡片最多 N 個標籤。」
- [x] 5 個上限抽成 `CardTag.cardLimit`，`FlipCard` 顯示條件與 Bloc、toast 文案共用
- [ ] 因按鈕在達上限時已被隱藏，`limitReached` 正常操作下不會觸發（僅作防呆）；決定是否改為達上限仍顯示按鈕、點擊時提示（見 decision.md「達上限也通知」）
- [x] `create_card_state.dart` 的 `props` 已補上 `cardState`
- [ ] 決定重複判斷是否忽略大小寫與前後空白（Dialog 已 `trim()`）
- [ ] 決定重複失敗後輸入框是否重新聚焦／全選文字
- [x] 全專案 `package:kotoflip/...` 轉為相對路徑（已加 `prefer_relative_imports` lint，analyzer 會標出）
- [x] 新增 Dialog 的開啟邏輯與編輯重複，抽成共用 helper（例如 `_showTagDialog(context, {CardTag? tag})`），避免兩段大量重複碼

## 編輯標籤

- [x] **實測問題 1**：點擊已新增的 chip，Dialog 輸入框是空的，沒有帶入原本的標籤文字（`create_cards_page.dart` 的 `onTagEditPressed` 沒把 `tag` 傳給 `CardTagDialog`）。修正：頁面 `onTagEditPressed` 將 `tag` 傳給 `CardTagDialog(tag: tag)`，讓輸入框預填
- [x] Bloc：`CardTagSaved` 以 `tag.id` 是否已存在於 `card.tags` 區分新增與取代；重複判斷排除自己（`t.id != incoming.id && t.text == incoming.text`）
- [x] **實測問題 2**：編輯同一個 chip、內容不變就按存檔，會被誤判為重複並跳 toast（`_cardTagSaved` 以文字比對卻沒排除自己）。修正：重複判斷排除自己（上一項），且文字沒變時視為無變化、直接關閉 Dialog 不跳 toast
- `CardTagChip` 的 `#` 前綴與 `onEdited` 改名移至 [core/card_tag_chip.md](../../core/card_tag_chip.md)「元件既有待辦」追蹤
- [x] `CardTagChip` 修正 `onEdited!` 在 `editMode == false` 且 `onEdited` 為 null 時會 crash（[card_tag_chip.dart:38](../../../../lib/core/widgets/card_tag_chip.dart:38)）
- [x] 決定新增與編輯共用 `CardTagSaved`，以 `tag.id` 是否為空區分（已實作）

## 刪除標籤

依 page_ui 已決定：點 X 直接刪除，不加確認、不提供復原。

- [x] 新增 `CardTagDeleted(String id)` event 與 handler
- [x] 頁面傳入 `onTagDeletePressed`
- [ ] 實測：點 X 後標籤消失、卡片不翻面；刪除後低於 5 個上限時，「#新增標籤」按鈕重新出現

## Toast UI

- [x] 改用自製 `MsgToast`（底層仍使用 `fluttertoast`，`pubspec.yaml` 依賴需保留）
- [ ] 確認 `MsgToast` 在 Dialog 開啟時仍顯示在 Dialog 上方且可見（iOS／Android 皆需驗證）
- [x] 連續觸發：`removeQueuedCustomToasts()` 讓新的取代舊的
- [x] 樣式：背景／文字色取自 theme、圓角與間距使用 screenutil、位置隨鍵盤高度避開鍵盤
- [ ] 文字字體目前取自 `textTheme.bodyMedium`，尚未使用 `.sp`
- [ ] 重複訊息文案整理（目前新增／編輯皆為「無法重複新增標籤。」，建議改為中性的「標籤已存在。」）

## 存檔後清除輸入內容

實測現象：存檔成功後，原文、譯文輸入框的文字仍然保留，沒有被清空。

原因：
- `CreateCardPage` 在 `BlocBuilder` 的 builder 內 `new TextEditingController()`，每次 state 改變都傳入一組新的 controller
- `FlipCard` 只在 `initState` 讀取一次外部 controller（[flip_card.dart:64-67](../../../../lib/core/widgets/flip_card.dart:64)），之後傳入的新 controller 都不會被使用，輸入框一直沿用第一組，所以文字會留著
- 沒有任何地方能拿到 `FlipCard` 內部那組 controller 去 `clear()`；後續每次重建傳入的 controller 既沒被使用也沒被 dispose，會造成記憶體洩漏
- `FlipCard.dispose()` 無條件 dispose controller，外部傳入的也會被 dispose，擁有權不清楚

修正方向見 `decision.md`「controller 由頁面持有，`FlipCard` 改為 `StatelessWidget`」與「`FlipCard` 的 controller 維持 nullable」：

- [x] `CreateCardPage` 改為 `StatefulWidget`，在 `State` 持有 `_frontController`／`_backController`，於 `dispose()` 釋放；傳給 `FlipCard` 的改用這兩個欄位，不在 builder 內建立
- [x] 頁面 `BlocListener` 的 `switch (state.cardState)` 加上 `case CardState.saved:`，呼叫兩個 controller 的 `clear()`（只有存檔成功才清除，驗證失敗保留輸入）；沿用既有 listener，不需要 `MultiBlocListener`
- [x] `FlipCard` 改為 `StatelessWidget`，刪除 `_FlipCardState`（含 `initState`、`dispose`），`widget.xxx` 改為直接使用欄位；`frontController`／`backController` 維持 nullable（未來 read 模式不需要 controller），edit 模式下 controller 必須有值的把關方式追蹤於 [page_ui.md](page_ui.md)「readonly / edit 狀態切換」
- [ ] 實測：存檔成功後兩面輸入框皆清空；驗證失敗（空白、重複）輸入保留；翻面、新增／編輯標籤時輸入不會遺失

## 頁面 Code Review 調整

依 2026-12-08 `flutter-dart-code-review` 檢查結果，調整 `create_cards_page.dart`。新增／編輯 Dialog 抽成共用 helper 已列於「新增標籤修正」，不重複列出；`FlipCard` 元件的項目列於 [page_ui.md](page_ui.md)「卡片翻轉元件」。

- [x] `listenWhen` 改為只在關心的欄位改變時觸發：頁面比較 `cardState`、Dialog 比較 `cardTagState`（`CreateCardState` 為 `sealed` 且只有 `CreateCardInitial`，目前永遠回傳 `true`）。實際做法改為直接移除 `listenWhen`（原本永遠回傳 `true`，行為相同），`none` 由 `switch` 內 `break` 略過
- [x] `createState` 回傳型別改為 `State<CreateCardPage>`，State 類別改名為 `_CreateCardPageState`
- [x] controller 改為欄位直接初始化（`final _frontController = TextEditingController();`），移除 `late` 與 `initState`

## 後續優化（暫不處理）

**一次性事件（effect）與 state 分離**

現況：`CreateCardInitial` 以 `CardState`、`CardTagState` 兩個 enum 承載一次性事件（toast、關閉 Dialog），bloc 需先 emit 事件值再 emit 一次 `none` 重置。決策為維持兩個 enum 分開（卡片儲存與標籤新增是不同流程，合併會產生非法組合）。

觸發重構的條件（任一成立）：
- effect 種類超過 3～4 種
- 因漏掉「重置」造成 toast 重複觸發等 bug

重構方向：
- 方案 A：改用 [`bloc_presentation`](https://pub.dev/packages/bloc_presentation)
- 方案 B：bloc 自建 `StreamController<CreateCardEffect>.broadcast()` 搭配 `sealed class`，view 訂閱並於 `dispose` 取消
- 另一做法（先前評估、尚未採用）：state 加遞增的 `tagRequestId`，使每次結果皆不同

## 總結

實測發現編輯有兩個問題（Dialog 未帶入原文字、內容未變被誤判重複），已記錄於「編輯標籤」。標籤「查」「新增」已完成，「編輯」的實測問題（預填、重複誤判、重複 key、誤翻面）皆已修正並實測通過，`props` 也已補上；Bloc 層 5 個上限防呆與 toast 已完成，常數集中於 `CardTag.cardLimit`；待處理剩 `CardTagChip` 的 `#` 前綴（相對路徑轉換、共用 Dialog helper 已完成）。「刪除」已串接到 Bloc 與頁面，尚待實測。Toast 已改用 `MsgToast`（取代舊 toast、樣式與避開鍵盤已完成），尚待驗證 Dialog 上方可見性與文案整理。「存檔後清除輸入」實測發現存檔後文字未清空，已查明原因是 `FlipCard` 只在 `initState` 讀取一次 controller。已改為由頁面持有 controller、存檔成功時清空，`FlipCard` 已改為 `StatelessWidget`（controller 維持 nullable），尚待實測。「頁面 Code Review 調整」3 項皆已完成。
