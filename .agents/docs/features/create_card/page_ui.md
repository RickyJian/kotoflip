# page_ui

新增單字卡 Page UI。

> 對應 [plan.md](plan.md) 「待執行」項目：新增單字卡 Page UI（卡片正反翻轉、堆疊視覺效果、label 輸入含 autocomplete）

執行前需參閱 `decision.md` 檔案才可開始執行。

## Home 頁面整備（新增進入點）

檔案：[lib/main.dart](../../../../lib/main.dart)。目前是預設 counter 範例程式碼，先清理成只保留新增進入點，實際導頁邏輯留待串接階段處理。

- [x] 移除 `_counter` 狀態與 `_incrementCounter()` 邏輯，`body` 內的 `Center`/`Column`/文字顯示全部移除
- [x] `MyHomePage` 由 `StatefulWidget` 改為 `StatelessWidget`（無殘留狀態）
- [x] 保留 `AppBar`；保留 `floatingActionButton`（icon 維持 `Icons.add`，`onPressed` 已導向 `CreateCardPage.route()`，導頁已串接）

## RWD 基礎設定（screenutil）

參閱 `decision.md`「RWD 套件選型」。`flutter_screenutil` 套件已加入 [pubspec.yaml](../../../../pubspec.yaml)。

- [x] `main.dart` 以 `ScreenUtilInit` 包住 App，設定 `designSize`
- [x] 確認 `designSize` 基準（依設計稿或以常見手機解析度為基準）

## 卡片翻轉元件

正方形卡片，正面顯示「原文」輸入區、背面顯示「譯文」輸入區，皆以左上角淡色文字作為 placeholder。

- [ ] 建立正方形卡片元件，支援正/背面翻轉動畫（另：`FlipCard` 輸入框 `maxLength` 目前為 50，decision.md 規定原文／譯文為 100，需對齊）
  - [x] 正/背面**內容**切換已完成：`FlipCard` 新增 `isFront`（外部傳入）、`frontController`/`backController` 兩個 controller，依 `isFront` 切換顯示的 label/controller/hint
  - [ ] 翻轉**動畫**尚未實作，目前是直接切換內容（無視覺翻轉效果）
  - [x] 手動翻面已可運作：`onFlip` callback 由外部（`CreateCardPage`）接上 `CreateCardBloc` 的 `CardFlipped` event
- [ ] 正面輸入完成送出 → 自動翻至背面（尚未實作，目前僅能透過右上角圖示手動翻面）
- [ ] 背面輸入完成 → 停留在背面（不自動翻回正面）
- [ ] 點擊「存檔」後重置原文、譯文輸入內容（存檔成功才清除，驗證失敗須保留輸入）；實作細節（`CreateCardPage` 改 `StatefulWidget` 持有 controller、bloc emit `CardState.saved` 後 `clear()`、`FlipCard` 改為 `StatelessWidget`、controller 由頁面管理）追蹤於 [card_tag_crud.md](card_tag_crud.md)「存檔後清除輸入內容」
- [ ] readonly / edit 狀態切換的視覺呈現（本次僅涵蓋新增流程下的 read-only 完成態，不含編輯功能）
  - [ ] 依 `decision.md`「卡片內容輸入區：edit / read 模式採用不同元件」：edit 模式用 `TextField`（`expands: true` + `maxLines: null`），read 模式用 `AutoSizeText`（純顯示）
  - [ ] `FlipCard` 新增 `isReadOnly`（或同義）旗標，由外部傳入，決定 content 區塊要 render `TextField` 還是 `AutoSizeText`
  - 現況：`FlipCard` 目前只有 edit 模式（`TextField`），尚未加上 `isReadOnly` 參數與對應的 read 模式渲染
  - 補充（2026-12-08 code review）：`FlipCard` 已有 `editMode` 欄位，且 `editMode == false` 時已隱藏「清除」「存檔」，可直接以 `editMode` 切換 content 元件，不必另加 `isReadOnly`；目前 `editMode == false` 時內容區仍是可輸入的 `TextField`
  - [ ] read 模式需要傳入顯示文字（例如 `frontText`／`backText`），目前沒有對應欄位
  - [ ] edit 模式下 controller 必須有值：目前 controller 為 nullable，「存檔」使用 `frontController!.text`（[flip_card.dart:184](../../../../lib/core/widgets/flip_card.dart:184)），`editMode: true` 卻未傳 controller 時會 crash，「清除」則用 `?.` 靜默不作用；實作時決定以具名建構式（`FlipCard.edit`／`FlipCard.read`）或 `assert` 把關
- [x] 卡片尺寸、內距、字體改用 `flutter_screenutil` 單位（`.w`/`.h`/`.sp`）

### Code Review 調整（`flip_card.dart`）

依 2026-12-08 `flutter-dart-code-review` 檢查結果整理，read／edit 模式相關項目見上方「readonly / edit 狀態切換」。

- [ ] 寫死的顏色（`Colors.white`、`Colors.black26`、`Colors.green`）改取自 `Theme.of(context).colorScheme`，避免深色模式不協調
- [ ] 內容區與 hint 的行內 `TextStyle(fontSize: 40.sp)` 改以 `textTheme` 為基底再 `copyWith`
- [ ] `build()` 約 140 行，依 header／content／label／footer 拆成私有 widget class（不用 `_buildXxx()` 方法）
- [ ] 移除重複的 `import '../../models/card_tag.dart'`（`models.dart` 已 export）；widget 與 model 同名 `FlipCard` 的問題依 `decision.md`「命名規則」於 widget 改名時一併解決
- [ ] `EdgeInsetsGeometry.symmetric` 與 `EdgeInsets.symmetric` 混用，統一為 `EdgeInsets`

## 堆疊視覺效果

- [ ] 點擊「新增」按鈕時，目前卡片 swipe 至左側、疊在新卡片下方
- [ ] 視覺堆疊最多顯示 3 張（最上層為編輯中卡片 + 往下疊 2 張），超過部分不再增加堆疊層
- [ ] swipe 手勢限制：僅 read mode（已存檔）卡片可被 swipe；尚未存檔的卡片不可 swipe
- [ ] 堆疊位移量（swipe 位移、疊卡間距）改用 `flutter_screenutil` 單位（`.w`/`.h`）

## label（tag）輸入區塊

卡片下方顯示，每個標籤 10 字元內，**每張卡最多 5 個**（見 [decision.md](decision.md)「label 數量上限：由「1 個」改為「每張卡最多 5 個」」）。依 [decision.md](decision.md)「label 輸入：autocomplete 延後到下一階段」，本次只做手動輸入，不含 autocomplete。

**UX 設計（現況，取代舊版「內嵌 chip／獨立輸入框」描述）**：
- 已選 tag 用 `Wrap` + `CardTagChip` 顯示；`editMode` 時 chip 帶刪除 X，清單最後一顆是虛線「#新增標籤」按鈕（`DashedRRectChip`，達 5 個上限即不顯示）。
- **新增／編輯**：點「#新增標籤」或點既有 chip → 由**呼叫端**開啟 Dialog（`FlipCard` 只發 callback，不自己 `showDialog`）。
- **刪除**：點 X 直接刪除，不加確認、不提供復原（已決定，之後視需要再評估）。
- 命名與顯示規則見 [decision.md](decision.md)「命名規則」「chip 元件原樣顯示文字」。

**Dialog 結構**（新增／編輯共用同一個 Dialog）：

| 區塊 | 內容 |
|---|---|
| header | 「新增標籤」／「編輯標籤」 |
| content | 輸入框；新增時為空，編輯時預填該 tag 文字 |
| footer | 左：`取消`，右：`存檔` |

- 實作：`CardTagDialog({title, tag, onSaved})`，由頁面的 `_showTagDialog` 開啟；結果經 `onSaved` 交給 bloc，不以回傳值傳遞。點外面不會關閉（`barrierDismissible: false`）。

**已完成**：
- [x] `CardTagChip`、`CardTag` model（commit `db19691`，取代 `CardLabel`）
- [x] `DashedRRectChip` 與 `DashedRRectPainter`
- [x] `FlipCard` 以 `Wrap` + 垂直 `SingleChildScrollView` 顯示 chip
- [ ] `#` 前綴改由 `FlipCard` 加、chip 原樣顯示（目前仍由 `CardTagChip` 加，追蹤於 [core/card_tag_chip.md](../../core/card_tag_chip.md)「元件既有待辦」）
- [x] chip 尺寸以 `FlipCard._tag*` 常數統一，縮放（`.w`/`.h`/`.r`/`.sp`）由呼叫端負責，`CardTagChip`/`DashedRRectChip`/`RoundedLabel` 內部不做縮放

**Dialog 呼叫與綁定、標籤增刪改查、Toast**：已移至 [card_tag_crud.md](card_tag_crud.md)，此處不再重複追蹤。仍保留於本檔的項目：

- [ ] 預設值規則：第一張卡片預設「預設群組」；第二張起預設帶入「上一張卡片的 label」（暫緩）

**Dialog 行為待決定事項**：與 `CardTagDialog` 實際行為相關的項目（重複判斷、聚焦等）已併入 [card_tag_crud.md](card_tag_crud.md)；字數上限 10 字元、禁止 `#`、空白停用「存檔」、Enter 送出已實作。

**下一階段（不在本次範圍）**：
- [ ] autocomplete：依已輸入過的 label 歷史紀錄提供建議清單

## 總結

「Home 頁面整備」「RWD 基礎設定（screenutil）」已完成待審閱。「卡片翻轉元件」進行中：正/背面內容切換、手動翻面已可運作；翻轉動畫、readonly/edit 元件切換、送出後自動翻面尚未實作。「堆疊視覺效果」尚未開始。「label（tag）輸入區塊」的顯示元件（`CardTagChip`、`DashedRRectChip`、`FlipCard` 內 tag 顯示）已完成；Dialog 綁定與增刪改查改於 [card_tag_crud.md](card_tag_crud.md) 追蹤。

另外，開發過程中已提前動工部分 [save_validation.md](save_validation.md)（bloc/model/存檔邏輯）範圍的工作，詳見該檔案現況。
