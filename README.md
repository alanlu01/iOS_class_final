# 道草 Michikusa

從捷運站出發，沿途留一張照片、幾句話，回來翻一本自己的散步手帳。

<img src="Screenshots/Taipei.png" width="300" alt="台北散步首頁">

## 試走

用 Xcode 26 或更新版本開啟 Michikusa.xcodeproj，選擇 Michikusa 與 iOS 26 以上的 iPhone。首次建置需下載 ZIPFoundation 0.9.21。專案已附 Xcode 專案檔，改動檔案結構時可用 xcodegen generate 依照 project.yml 重建。

1. 直接用訪客模式進入。「我的」可以切換繁體中文、日本語、English。系統相簿、Apple 登入及外部地圖的介面依系統設定。
2. 首頁挑城市，右上角可隨機換城市。地圖分頁可先看三站。按「開始散步」逐站看觀察提示、選照片、記筆記。按左上角關閉後可續走。
3. 完成第三站後可從右上角修改或刪除手帳。匯出後再選「分享 ZIP」，內含 Journal.txt 和選取的縮圖 JPEG。匯出供閱讀，沒有匯入功能。
4. 支援裝置上的 Foundation Models 時，可更換觀察提示、將筆記整理成一段可編輯文字。模型只接收文字，不使用雲端生成服務。無模型時直接使用內建提示及原筆記。

## 首版路線

| 城市 | 出發站 | 沿途 | 參考 |
|---|---|---|---|
| 台北 | 北門 G13 | 永樂市場、霞海城隍廟、大稻埕碼頭 | [臺北旅遊網](https://www.travel.taipei/zh-tw/attraction/details/105) |
| 高雄 | 鹽埕埔 O2 | 大勇倉庫群、大港橋、大義倉庫群 | [高雄旅遊網](https://khh.travel/zh-tw/attractions/detail/1147/) |
| 東京 | 清澄白河 Z11 | 清澄公園、清澄庭園入口、深川江戶資料館前 | [GO TOKYO](https://www.gotokyo.org/en/spot/25/index.html) |
| 大阪 | 淀屋橋 M17 | 中之島圖書館、中央公會堂、玫瑰園 | [JNTO](https://business.jnto.go.jp/en/spot/1096/) |
| 名古屋 | 榮 H10 | 綠洲 21、MIRAI TOWER、久屋大通公園 | [Visit Nagoya](https://www.nagoya-info.jp/en/spot/detail/23/) |

路線為編輯範例，圖釘位置及含停留的時間為估計，未實地走訪。導航交由 Apple 地圖處理，需考慮網路、施工及當日開放狀況。沒有背景定位、GPS 軌跡、抵達驗證或即時交通資訊。

## 資料與測試

SwiftData 在本機按訪客或 Apple 使用者識別碼區分手帳，沒有跨裝置同步。實機登入需在 Signing & Capabilities 指定支援 Sign in with Apple 的團隊和 App ID。此版未處理憑證撤銷，請勿作為機密資料保管工具。

在專用 iPhone 模擬器執行 Product → Test。測試會切換語言和城市，以獨立使用者識別碼建立手帳，重新啟動後檢查內容和 ZIP 分享入口。

## 封面授權

照片來自 Wikimedia Commons。縮小、裁切顯示並調低飽和度，各照片衍生版本沿用下列各自授權。App 設定中也可查看來源。

- [city0.jpg · Supanut Arunoprayote](https://commons.wikimedia.org/wiki/File:Buildings_along_Dihua_Street_07.23_%286%29.jpg) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

- [city1.jpg · Anav Rin](https://commons.wikimedia.org/wiki/File:Pier-2_Art_Center.jpg) · [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/)

- [city2.jpg · Irina Gelbukh](https://commons.wikimedia.org/wiki/File:Kiyosumi-1.JPG) · [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)

- [city3.jpg · Mc681](https://commons.wikimedia.org/wiki/File:Osaka_Central_Public_Hall_in_201409.JPG) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)

- [city4.jpg · Bariston](https://commons.wikimedia.org/wiki/File:Nagoya_TV_Tower2.jpg) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)
