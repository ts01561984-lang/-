# 翻譯｜iPad 原生 APP

此資料夾是原生 iPadOS SwiftUI 版本，與根目錄的網頁測試版分開。

## 第一階段功能
- 麥克風收音
- 日文（ja-JP）語音辨識
- 繁體中文（zh-TW）翻譯
- 開始與停止收音

## 建置
使用 Mac 上的 Xcode，安裝 XcodeGen 後，在本資料夾執行：

```sh
xcodegen generate
open Translator.xcodeproj
```

接著選擇 iPad 模擬器或已連接的 iPad 建置。實機安裝及發佈需要 Apple 簽署設定。

## 浮動視窗說明
APP 不能自行強制覆蓋 Chrome。是否能以 Slide Over／視窗方式與影片並排，取決於 iPadOS 版本及系統多工設定；此專案先提供原生 APP 本體，後續再針對目標 iPad 驗證視窗行為。

## 限制
語音辨識可用性依 Apple Speech 服務、裝置及網路狀態而異。翻譯目前使用 MyMemory 公開 API，可能有流量限制，並非離線翻譯。
