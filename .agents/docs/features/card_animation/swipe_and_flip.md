# swipe_and_flip

卡片動畫（滑動導入套件 + 翻面自行實作）。

> 對應 [plan.md](plan.md) 「待執行」項目：滑動(swipe) 功能導入 `flutter_card_swiper`、翻面(flip) 功能自行實作

執行前需參閱 `decision.md` 檔案才可開始執行。

## 滑動功能導入 flutter_card_swiper

在 `pubspec.yaml` 新增 `flutter_card_swiper` 依賴，並在單字卡功能相關頁面（卡片瀏覽/挑戰流程）串接套件提供的卡片堆疊 widget，先以基本設定跑通滑動流程（不追求動畫細節）。

- [ ] `pubspec.yaml` 新增 `flutter_card_swiper` 依賴
- [ ] 建立單字卡資料對應的卡片堆疊 widget，串接套件基本 API（顯示卡片、滑動切換）
- [ ] 確認左右滑動的基本互動可運作（初版可不含 undo、方向鎖定等進階設定）

## 翻面功能自行實作

自行實作翻面(flip) widget，初版採簡化方案（縮放+淡入淡出 或 3D 透視翻轉擇一，以開發成本較低者優先），並確認與滑動套件卡片 widget 整合時，翻面狀態不會因套件 rebuild 卡片而被重置。

- [ ] 實作 `FlipCard` widget（`AnimationController` + `Transform`）
- [ ] 將 `FlipCard` 包入 `flutter_card_swiper` 提供的卡片 widget 內
- [ ] 實測確認滑動動畫過程中翻面狀態是否被套件 rebuild 重置，若有問題調整狀態管理方式（例如狀態提升至卡片資料層）

## 總結

尚未開始執行，待開發人員審閱本規劃後開始逐項實作。
