# Plan: 卡片動畫（翻面 + 滑動）

## 背景介紹

隸屬於 SPECS.md「單字卡功能」。使用者瀏覽/複習單字卡時，需要「翻面(flip)」查看卡片正反面（例如單字/釋義），以及「滑動(swipe)」切換到下一張卡片的互動操作。此 spec 記錄翻面與滑動兩種卡片動畫的技術方案選型與實作規劃。

## 目標

- 提供單字卡的翻面(flip) 互動，顯示卡片正反面
- 提供切換卡片的滑動(swipe) 互動
- 初版不追求華麗效果，先求功能正確、可用（後續階段再優化動畫細節）

## 現況

### 待執行

- [ ] 滑動(swipe) 功能導入 `flutter_card_swiper`（[swipe_and_flip.md](swipe_and_flip.md)）
- [ ] 翻面(flip) 功能自行實作（[swipe_and_flip.md](swipe_and_flip.md)）

### 已完成

（無）

## 總結

尚未開始實作，目前已完成套件與自製方案的評估與決策（詳見 [decision.md](decision.md)）。

### 影響範圍

- 新增依賴 `flutter_card_swiper`（`pubspec.yaml`）
- 單字卡功能相關頁面/widget（卡片瀏覽、挑戰流程中卡片呈現元件）
