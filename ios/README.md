# 翻譯｜iPad 原生 APP

此資料夾是原生 iPadOS SwiftUI 版本，與根目錄的網頁測試版分開。

## 第一階段功能
- 麥克風收音
- 日文（ja-JP）語音辨識
- 繁體中文（zh-TW）翻譯
- 開始與停止收音
- 針對 iPad 多工／窄視窗調整版面

## iPad 多工視窗
專案設定為不要求全螢幕（UIRequiresFullScreen=false），讓 iPadOS 系統依裝置與版本提供可用的多工視窗模式。使用者仍需透過 iPadOS 的多工介面開啟「滑動置前」或其他支援的視窗模式。APP 本身不能強制浮在其他 APP 上方，也不能自行建立系統級懸浮窗。

## 音訊限制
目前使用麥克風收音辨識日文。若影片在 iPad 喇叭播放，麥克風可嘗試收取外放聲音；iPadOS 不允許此 APP 直接讀取 Chrome 或其他 APP 的內部播放音訊。收音效果會受音量、環境噪音及裝置位置影響。

## 建置
使用 Mac 上的 Xcode，安裝 XcodeGen 後，在本資料夾執行：

```sh
xcodegen generate
open Translator.xcodeproj
```

接著選擇 iPad 模擬器或已連接的 iPad 建置。實機安裝及發佈需要 Apple 簽署設定。

## 限制
語音辨識可用性依 Apple Speech 服務、裝置及網路狀態而異。翻譯目前使用 MyMemory 公開 API，可能有流量限制，並非離線翻譯。
