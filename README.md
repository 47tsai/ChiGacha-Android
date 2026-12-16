# ChiGacha Android

ChiGacha 抽卡紀錄的 Android App：紀錄查看（WebView 開 https://gacha.chi.qzz.io）＋抽卡連結抓取，抓到崩壞：星穹鐵道／鳴潮等連結後自動送進網站匯入頁讀取並同步。

- 底部導覽：紀錄（網站）／抓連結／配對／資訊
- 抓連結支援三種方式：無線偵錯配對、Root 直連、Shizuku 直連
- 抓到的連結依 `game_biz`（鳴潮看主機名）判斷遊戲，自動開啟對應匯入頁填入並讀取；判斷不出來時退回複製對話框
- 連結含 authkey，只在記憶體傳遞，不寫 log、不存檔
- 原神與絕區零紀錄已由伺服器自動同步，App 主要補崩鐵（與鳴潮）的抓連結

## 來源與授權

本專案 fork 自 [4o3F/Ascent](https://github.com/4o3F/Ascent)（Flutter＋Rust，模擬 ADB 無線偵錯協定撈遊戲 WebView log 中的抽卡連結），保留其抓連結核心與 AGPL-3.0 授權（見 [LICENSE](LICENSE)）。

與上游的差異：

- 移除 Mixpanel 分析（不留任何追蹤）
- 改名 ChiGacha，applicationId `io.qzz.chi.gacha`
- 新增 WebView 紀錄頁與抓連結後自動匯入
- 新增繁體中文（zh-TW）語言包並設為預設
- 移除上游的更新檢查、Discord／贊助連結與 Discord 發版通知

公開散布本 App 時，依 AGPL-3.0 必須同時公開完整原始碼。

## 建置

需要 Flutter 與 Rust 工具鏈（或用 GitHub Actions 的 build workflow 產 unsigned APK）：

```sh
flutter pub get
flutter build apk --release
```

簽名發版走 release workflow，需要在 repo secrets 設定 `ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD`；keystore 遺失將無法更新同一個 App，請離線備份，不要 commit 進 repo。
