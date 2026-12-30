# DECISION

## 新增單字卡 UI/UX 流程

**討論**：新增單字卡的操作情境與畫面流程。
**決定**：
- Home 頁點擊「新增」按鈕 → 導向獨立的新增單字卡 Page。
- Page 中央顯示一張正方形卡片，可正反翻面：
  - 正面：左上角以淡色文字顯示 placeholder「原文」
  - 背面：左上角以淡色文字顯示 placeholder「譯文」
- 卡片下方（卡片範圍外）顯示 label 新增區塊，label 最多 10 組。
- 點擊「完成」→ 新增成功（存檔）。
- **流程 1（編輯剛新增的卡片）**：卡片右上角顯示編輯 icon，點擊後將 readonly 欄位切換為 edit mode。
- **流程 2（連續新增）**：點擊「新增」按鈕 → 前一張卡片 swipe 至左側、疊在新卡片下方，後續操作同上。
- **限制**：尚未存檔的卡片不可 swipe 到其他卡片；只有 read mode 才允許 swipe（edit mode 下鎖定 swipe）。
**理由**：讓使用者能連續、快速地新增多張單字卡，並保留即時編輯剛新增內容的彈性，同時避免未存檔資料因 swipe 手勢而遺失或混淆。
**時間**：2026-07-11

## 翻面手勢與範圍界定

**討論**：卡片翻面的觸發方式，以及「編輯剛新增卡片」（流程 1）是否納入本次規劃範圍。
**決定**：
- 正面（原文）輸入完成按送出 → 自動翻到背面（譯文）；背面輸入完成後停留在背面，不自動翻回正面。
- 流程 1（編輯功能）**不列入本次 plan 的實作範圍**，僅作為未來規格保留紀錄；編輯時需先翻到對應面才能編輯該面欄位。
**理由**：先聚焦「新增」流程本身，編輯功能留待後續獨立規劃（對應 SPECS.md 的「編輯單字卡」）。
**時間**：2026-07-11

## 完成後導向

**討論**：全部新增完成後如何離開新增 Page。
**決定**：點擊「完成」→ 導回 Home。
**理由**：與單張卡「完成」語意一致，且不需要額外的頁面內離開按鈕。
**時間**：2026-07-11

## 儲存方式

**討論**：本地儲存機制選型。
**決定**：採用 sqlite。
**理由**：結構化資料（單字卡 + label 關聯）較適合關聯式查詢，且第一階段之後有統計資訊、進階 shuffle 等需求，sqlite 較好擴充查詢條件。
**時間**：2026-07-11

## 欄位驗證規則

**討論**：原文、譯文、label 的必填與長度限制。
**決定**：
- 原文：必填，100 字元內
- 譯文：必填，100 字元內
- label：必填，20 字元內
  - 第一張卡片：label 預設為「預設群組」
  - 第二張卡片起：預設帶入「上一張卡片的 label」
**理由**：避免無意義的空白單字卡；label 預設延續上一張，減少連續新增時的重複輸入。
**時間**：2026-07-11

## label 輸入方式

**討論**：label 新增區塊的輸入方式。
**決定**：手動輸入為主，支援 autocomplete，從曾經輸入過的 label 歷史紀錄中自動帶出建議。
**理由**：兼顧靈活分類與輸入效率，避免同義但打字不同的 label 造成分類破碎。
**時間**：2026-07-11

## 疊卡視覺張數上限

**討論**：連續新增時，畫面上堆疊卡片的視覺呈現張數上限。
**決定**：視覺堆疊最多顯示 3 張（最上層為編輯中卡片，往下疊 2 張）；超過的卡片已存入 sqlite，僅不再增加視覺堆疊層數。
**理由**：常見卡片堆疊 UI（如 Tinder 卡片）慣例值，避免堆太高、且不必渲染所有已建立卡片。
**時間**：2026-07-11

## RWD 套件選型

**討論**：專案目前僅支援 Android/iOS，新增單字卡 Page 含正方形卡片翻轉、堆疊視覺效果、label 輸入區塊，需要在不同機型螢幕尺寸下維持視覺比例一致。
**決定**：採用 `flutter_screenutil`（^5.9.3）做像素級適配(pixel-perfect adaptation)；`main.dart` 以 `ScreenUtilInit` 包住 App 並設定 `designSize`，「新增單字卡 Page UI」（[page_ui.md](page_ui.md)）內卡片尺寸、堆疊位移、label 區塊的尺寸/間距/字體皆改用 `.w`/`.h`/`.sp` 單位。
**理由**：新增單字卡 Page 的卡片尺寸、堆疊位移量需要精確還原設計稿比例，`flutter_screenutil` 依 designSize 換算最貼近此需求。
**時間**：2026-07-12

## designSize 基準值

**討論**：以 Google Pixel 10 Pro 作為開發參考機型，決定 `ScreenUtilInit` 的 `designSize`。
**決定**：`designSize` 暫定為 `Size(427, 952)`（邏輯像素 dp）。
**理由**：
- Pixel 10 Pro 官方公布的實體解析度(physical resolution)為 1280 × 2856 px，像素密度約 495ppi（來源：GSMArena）。
- Android 邏輯像素(dp) = 實體像素 px ÷ 密度縮放係數(density scale factor)；495ppi 最接近 xxhdpi 標準密度桶（3x, 480dpi 基準），故以 3x 換算：1280 ÷ 3 ≈ 427、2856 ÷ 3 ≈ 952。
**注意**：Google 官方規格未直接公布 Pixel 10 Pro 的 dp 邏輯解析度，實際系統密度桶由 Android 系統決定，可能與此估算值有些微落差；此為換算估算值，非官方直接公布數字。若後續在實機或模擬器上以 `MediaQuery.of(context).size` 量測到不同數值，應以實測值為準並回頭更新此決定。
**時間**：2026-07-12

## 卡片內容輸入區：edit / read 模式採用不同元件

**討論**：卡片內容輸入區（原文/譯文）原本嘗試用 `AutoSizeTextField`（自動縮放字體的輸入框）統一處理編輯與顯示，但實測遇到多個問題：`minFontSize` 需為 `stepGranularity` 倍數的 assertion 錯誤、`expands: true` 換行後內容溢位被裁切、`maxLength` 內建計數器與內容文字疊字。這些問題的根源是「編輯中」與「唯讀顯示」兩種情境的需求被迫塞進同一個 widget。
**決定**：依卡片目前是 edit 模式還是 read 模式，切換使用不同元件：
- **edit 模式**（使用者正在輸入）：使用一般 `TextField`（`expands: true` + `maxLines: null`，可捲動），不做自動縮放字體，保留正常的游標/鍵盤輸入體驗。
- **read 模式**（已存檔、唯讀顯示）：改用 `AutoSizeText`（純顯示用，非輸入框），自動縮放字體以美觀地塞進固定大小的卡片，不需要處理游標、鍵盤、計數器等輸入互動邏輯。
**理由**：
- edit 模式下自動縮放字體反而干擾輸入體驗（打字過程中字體不斷變動）；一般 `TextField` 的捲動行為更符合輸入直覺。
- read 模式不需要輸入互動，是單純把「已定案的內容」排版進固定卡片空間，`AutoSizeText` 最適合這個情境，且不會有輸入框相關的 assertion／裁切／疊字問題。
- 呼應 [page_ui.md](page_ui.md)「卡片翻轉元件」原本規劃的「readonly / edit 狀態切換的視覺呈現」項目，此決策將其具體化為元件層級的切換方式。
**時間**：2026-07-18

## label 輸入：autocomplete 延後到下一階段

**討論**：實作 label 輸入區塊時，嘗試過「chip 直接嵌入文字輸入流」的客製化做法（自訂 `TextEditingController` + `WidgetSpan`），過於複雜且維護成本高，改採「已選 label 用 `Wrap` + `InputChip` 唯讀顯示、另外一個獨立輸入框負責輸入下一個 label」的簡化設計（呼應「卡片內容輸入區：edit / read 模式採用不同元件」的 edit/read 分離精神）。在這個基礎上，autocomplete（依歷史紀錄帶出建議）本身不影響「輸入 → 變成 chip」的核心流程能不能動，屬於錦上添花的加值功能。
**決定**：label 輸入區塊**先只做手動輸入**（純 `TextField` + Enter 送出變成 `InputChip`），autocomplete 建議清單延後到下一階段開發，本次不實作。
**理由**：優先確保新增單字卡的核心流程（輸入、翻面、存檔）能完整跑通；autocomplete 屬於 better to have、not must to have，且需要額外設計「歷史 label 從哪裡查詢」（例如要不要先有 sqlite 查詢邏輯），會拖慢核心功能的完成時程。
**時間**：2026-07-25

## label 數量上限：由「1 個」改為「每張卡最多 5 個」

**討論**：規劃 label 輸入 UX 時，重新檢視原本「欄位驗證規則」決議的「每張卡片僅能歸屬 1 個 label」——這個限制會讓「輸入文字 → 確認變成 chip」的互動模式沒有意義（沒有多顆 chip 並存、沒有個別新增/刪除的操作）。開發人員確認這個 UX（文字輸入、確認後變成 chip，可個別刪除）比較符合 App 的操作習慣與設計方向，決定改為多選。
**決定**：**覆蓋**原本「欄位驗證規則」決議中「每張卡片僅能歸屬 1 個 label」的部分，改為**每張卡片最多可掛 5 個 label**。label 本身「必填、20 字元內」的限制不變；「總 label 數上限 10 組」（見「疊卡視覺張數上限」前的欄位驗證規則，指全域曾建立過的 label 種類數量）也不變，兩者是不同層級的限制（單張卡上限 5 個 vs 全域曾用過的 label 種類上限 10 種）。
**理由**：符合「輸入變 chip」的互動設計；5 個上限避免單張卡片的 label 區塊無限增長、影響卡片下方版面。
**時間**：2026-07-25

## 命名規則：widget 加上 UI 角色 suffix，model 維持原名

**討論**：`lib/models/card_tag.dart` 與 `lib/core/widgets/card_tag.dart` 的類別都叫 `CardTag`（`FlipCard` 的 model 與 widget 亦同），目前在 `flip_card.dart` 以 `import ... as cardTagModel` 區分，但該 prefix 為 lowerCamelCase，違反 Dart `library_prefixes` 慣例（import prefix 應為 `lowercase_with_underscores`），且每個使用處都得處理命名衝突。評估三個方向：(1) model 一律加 `Model` suffix；(2) model 用純名稱、widget 加表達 UI 角色的 suffix（如 `CardTagChip`）；(3) 維持同名並用 import prefix 區分。Effective Dart 與 Flutter 官方並未規定 suffix，屬於專案自行約定；Flutter 框架本身的 widget 亦以角色 suffix 區分同家族元件（`ActionChip`、`InputChip`、`FilterChip`）。
**決定**：採方向 (2)：
- **widget 類別加上表達 UI 角色的 suffix**（例如 `CardTagChip`、`FlipCardView`），放在 `lib/core/widgets/`。實際 suffix 依元件角色於重新命名時決定。
- **model 類別維持原名，不加 suffix**（`CardTag`、`FlipCard`），放在 `lib/models/`。
- 既有的 widget `CardTag`、`FlipCard` 待重新命名（待辦），完成後移除 `flip_card.dart` 內的 `as cardTagModel` prefix。
**理由**：同名衝突從 widget 端消除，不再需要 import prefix；model 代表領域概念，保持純名稱最直接，也符合 Flutter 官方 App 架構指南的 domain model 命名方式；widget 以角色 suffix 表達「它是什麼 UI」，與 Flutter 框架自身命名風格一致。
**待確認**：widget 檔名是否同步改為對應的 snake_case（如 `card_tag_chip.dart`），於實際重新命名時再決定。
**時間**：2026-10-10

## chip 元件原樣顯示文字：`#` 前綴由呼叫端負責

**討論**：`CardTagChip` 內部自行在文字前加 `#`（`'#$text'`），但 `DashedRRectChip` 的呼叫端是自己傳入 `'#新增標籤'`，兩個 chip 對「前綴由誰負責」的規則不一致，日後容易重複加（`##標籤`）或漏加。
**決定**：
- `CardTagChip`、`DashedRRectChip` 皆**原樣顯示收到的 `text`**，元件內部不補任何前綴。
- `#` 前綴由呼叫端（`FlipCard`）統一加上，例如 `'#${tag.text}'`、`'#新增標籤'`。
- model（`CardTag`）只存純文字，不含 `#`。
**理由**：兩個 chip 規則一致，不需要靠人記得哪個會自動補；`#` 屬於顯示格式而非資料，集中在負責排版的 `FlipCard` 較易調整；呼應「尺寸、縮放由呼叫端負責」的原則，元件越單純越好重用；後續 i18n 時文案由呼叫端決定，較有彈性。
**待處理**：使用者輸入的標籤開頭若本身帶 `#`，顯示會變成 `##`，需在輸入驗證或存檔前處理（不屬於 chip 元件的責任）；`CardTagChip` 內的 `'#$text'` 待改成 `text`。
**時間**：2026-10-10

## label 長度上限：由 20 字元改為 10 字元

**討論**：「欄位驗證規則」決議 label 為「必填、20 字元內」，但實作 `CardTagDialog` 時輸入框上限已設為 10（`_maxTagLength = 10`），與規格不一致，需決定以哪個為準。
**決定**：**覆蓋**「欄位驗證規則」中 label「20 字元內」的部分，改為 **10 字元內**。必填、每張卡最多 5 個、全域 label 種類上限 10 組等其他規則不變。
**理由**：開發人員判斷 10 個字元較為適當，並與已實作的 `_maxTagLength = 10` 對齊。
**時間**：2026-10-11

## 標籤重複驗證放 Bloc，一次性事件沿用 enum

**討論**：標籤重複驗證要放哪一層，以及驗證失敗時如何讓 Dialog 不關閉、成功才關閉。
**選項**：
- A. Dialog 的 `onSaved` 回傳 `bool`，由頁面端讀 `bloc.state` 驗證 — 驗證規則散在 view，不易測試
- B. Dialog 以 `pop(result)` 回傳 — 先關閉才回傳，失敗時無法保留 Dialog
- C. 驗證放 Bloc，結果交由 `BlocListener` 處理 — 規則集中，可測試、可重用
**決定**：採 C。開 Dialog 前取出 `bloc`，以 `BlocProvider.value` + `BlocListener` 包住 Dialog（`showDialog` 的 route 不在原 `BlocProvider` 子樹內）；`CardTagDialog._save()` 不再 `pop()`；`saved` 時關閉、`duplicated` 時以 `MsgToast` 提示。一次性事件**沿用 `CardTagState` enum + 「emit 後重置」**，不採先前評估的 `tagStatus` + 遞增 `tagRequestId`；`notice` 欄位移除；toast 改用自製 `MsgToast`，不再用 `fluttertoast`。
**理由**：驗證規則集中在 Bloc 才能被測試與重用（編輯、之後接 sqlite 皆可沿用）；現階段 effect 僅兩種，沿用 enum 改動最小，重構條件見 [card_tag_crud.md](card_tag_crud.md)「後續優化」。
**被否決的原因**：A 驗證散在 view；B 無法在失敗時保留 Dialog；`tagRequestId` 目前效益不足以引入。
**時間**：2026-11-11

## 標籤達上限也通知，上限常數集中於 model

**討論**：每張卡最多 5 個標籤。UI 在達上限時已隱藏「#新增標籤」，Bloc 層的上限檢查是否需要通知使用者；以及 `5` 這個數字散落在 `FlipCard` 與 Bloc 兩處。
**選項**：
- A. Bloc 超過上限時靜默 `return` — 正常操作碰不到，僅作防呆，但與 `duplicated` 的處理方式不一致
- B. 比照 `duplicated`，emit `CardTagState.limitReached` 並由 listener 以 toast 提示 — 驗證失敗一律通知，行為統一
**決定**：採 B。新增（`tag.id` 為空）且 `card.tags.length >= CardTag.cardLimit` 時 emit `limitReached` 後重置並 `return`，編輯不受上限限制；toast 文案為「每張卡片最多 N 個標籤。」，數字取自常數。上限常數放在 `CardTag.cardLimit`（`lib/models/card_tag.dart`），`FlipCard` 與 Bloc 共用。
**理由**：驗證失敗一律以同一套流程通知，規則一致；`CardTag` 已被 widget 與 Bloc 同時依賴，不需新增依賴。
**待觀察**：達上限時按鈕已隱藏，此通知正常操作下不會觸發；若要讓使用者知道原因，可改為達上限仍顯示按鈕、點擊時提示。
**時間**：2026-12-07

## import 一律使用相對路徑

**討論**：專案內 `package:kotoflip/...` 與相對路徑混用（8 處 vs 3 處）。
**決定**：`lib/` 內引用同套件檔案一律使用相對路徑（Effective Dart 建議），並於 `analysis_options.yaml` 加入 `prefer_relative_imports: true` 由 lint 把關。
**理由**：避免混用造成同一檔案被視為不同函式庫，搬移資料夾或更名套件時也較不易壞。
**時間**：2026-12-07

## controller 由頁面持有，`FlipCard` 改為 `StatelessWidget`

**討論**：存檔成功後輸入框文字沒有清空。原因是 `CreateCardPage` 在 `BlocBuilder` 的 builder 內建立 `TextEditingController`，而 `FlipCard` 只在 `initState` 讀取一次外部 controller，之後傳入的新 controller 都不會被使用，頁面也拿不到實際在用的那組去 `clear()`。另外 `FlipCard.dispose()` 會無條件 dispose 外部傳入的 controller，擁有權不清楚。
**選項**：
- A. 頁面改為 `StatefulWidget` 持有 controller，存檔成功時由 `BlocListener` 呼叫 `clear()`；`FlipCard` 改為 `StatelessWidget`，controller 改為 `required` — 清除時機由 bloc 的 state 決定，擁有權單一
- B. 同 A，但 `FlipCard` 維持 `StatefulWidget`，沒傳 controller 時自己建立，且只 dispose 自己建立的 — 呼叫端可以不傳 controller，但要處理擁有權判斷與 `didUpdateWidget`
- C. 存檔後更換 `FlipCard` 的 `key`，強迫重建 `State` — 改動最少，但是靠重建來清狀態，意圖不明顯，也會一起重置其他內部狀態
**決定**：採 A。
**理由**：`_FlipCardState` 唯一的狀態就是兩個 controller，外層持有後 `FlipCard` 已沒有自己的狀態；「誰建立、誰 dispose」的擁有權單一，不必判斷該不該 dispose；只有 bloc emit `CardState.saved` 才清除，驗證失敗時保留輸入。清除邏輯加在既有 `BlocListener` 的 `switch` 即可，不需要 `MultiBlocListener`。
**被否決的原因**：B 目前 `FlipCard` 只有新增頁一個使用處，不需要「不傳 controller」的彈性，若之後複習模式等畫面有需要再評估；C 用重建的副作用達成清除，不易理解與維護。
**時間**：2026-12-07

## `FlipCard` 的 controller 維持 nullable

**討論**：「controller 由頁面持有，`FlipCard` 改為 `StatelessWidget`」原本決定 controller 改為 `required`。但之後會有複習等唯讀畫面使用 `FlipCard`，那些畫面只顯示文字、不需要 controller，`required` 會讓唯讀情境也被迫傳入 controller。
**決定**：**覆蓋**前一則決策中「controller 改為 `required`」的部分：`frontController`／`backController` 維持 nullable。`FlipCard` 改為 `StatelessWidget`、controller 由頁面持有並 dispose 等其他內容不變。
**理由**：controller 只有 edit 模式需要，read 模式改以傳入文字搭配 `AutoSizeText` 顯示（見「卡片內容輸入區：edit / read 模式採用不同元件」）。
**待處理**：controller 為 nullable 後，edit 模式下未傳 controller 時「存檔」的 `!` 會 crash、「清除」靜默不作用；把關方式（具名建構式 `FlipCard.edit`／`FlipCard.read`，或 `assert`）於實作 read／edit 切換時決定，追蹤於 [page_ui.md](page_ui.md)。
**時間**：2026-12-08

## 原文與譯文不可相同

**討論**：「欄位驗證規則」未涵蓋原文與譯文相同的情況。
**決定**：補充驗證規則：原文與譯文（`trim()` 後）相同時不可存檔，以 toast 提示「原文、譯文不可重複。」。
**理由**：依現有實作（`CreateCardBloc._cardSaved`）補記，當時的考量未記錄。
**時間**：2026-12-30（補記）
