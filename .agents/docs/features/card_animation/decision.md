# DECISION

## 滑動套件選型：flutter_card_swiper vs appinio_swiper

**討論**：單字卡切換需要類 Tinder 的滑動(swipe) 互動，評估是否採用第三方套件，以及該選哪一套。
**選項**：
- A. `flutter_card_swiper`（ricardodalarme 維護）— 社群維護版本，原始碼源自 Appinio GmbH，後轉交社群維護；API 與 appinio_swiper 高度相似
- B. `appinio_swiper`（Appinio GmbH 官方維護）— 官方 monorepo 內延續版本，issue 回應與版本釋出較穩定
**決定**：採用 A（`flutter_card_swiper`）
**理由**：開發人員指定使用此套件（https://github.com/ricardodalarme/flutter_card_swiper）。功能面兩者幾乎等價（多方向滑動、undo、controller 觸發、動畫角度/padding 可調），差異主要在維護方（社群 vs 官方 org），不影響功能可行性。
**被否決的原因**：`appinio_swiper` 並非被否決，只是開發人員明確指定採用 A。
**時間**：2026-07-15

## 是否採用 card_stack_swiper

**討論**：評估另一套滑動套件 `card_stack_swiper`（Politanskyi）是否具備翻面(flip) 功能，可否讓滑動+翻面用同一套件解決。
**選項**：
- A. 採用 `card_stack_swiper`
- B. 不採用，另尋方案
**決定**：採用 B（不採用）
**理由**：確認該套件 README 中無任何翻面相關 API 或範例，功能僅涵蓋滑動機制（左右上下滑、undo、controller、loop），無法滿足翻面需求，需另外處理翻面部分。
**被否決的原因**：不具備翻面功能，且滑動功能與 `flutter_card_swiper` / `appinio_swiper` 高度重疊，無額外優勢。
**時間**：2026-07-15

## 翻面與滑動是否完全自行實作（不依賴任何第三方套件）

**討論**：評估翻面(flip) 與滑動(swipe) 是否都自己刻，不依賴任何第三方套件的可行性。
**選項**：
- A. 兩者皆自製 — 翻面用 `AnimationController` + `Transform`（3D 透視翻轉）即可，難度低；滑動需自行處理 `GestureDetector` 拖曳追蹤、速度閾值判斷、多方向旋轉動畫與邊界判斷，複雜度較高、較容易出 bug
- B. 滑動交給套件、翻面自製 — 折衷方案
**決定**：採用 B
**理由**：滑動的手勢判斷（拖曳跟手、速度閾值、多方向旋轉動畫）複雜度明顯高於翻面，且是最容易埋 bug 的部分，交給維護中的套件可省下大量除錯時間；翻面邏輯相對單純，自己實作能完全掌控正反面切換時機與呈現細節。初版不用華麗，翻面可先用簡化版（縮放+淡入淡出）或 3D 透視翻轉，之後再視需求優化。
**被否決的原因**：完全自製（選項 A）在滑動部分的開發與除錯成本過高，不符合「初版不用很華麗、快速可用」的目標。
**時間**：2026-07-15

## 風險提醒：套件卡片 widget rebuild 導致翻面狀態被重置

**討論**：翻面功能是包在 `flutter_card_swiper` 提供的卡片 widget 內部實作，需注意套件在滑動動畫過程中是否會重建(rebuild) 卡片 widget，導致自製的翻面狀態（正面/反面）被重置。
**決定**：無最終定案，列為實作階段需實測確認的風險項目。
**理由**：目前僅為推測風險，尚未實際串接測試，需在 [swipe_and_flip.md](swipe_and_flip.md) 實作翻面功能導入套件時一併驗證，並視情況調整狀態管理方式（例如將翻面狀態提升到卡片資料層，而非 widget 內部 local state）。
**時間**：2026-07-15
