# 貢獻指南

感謝你對本專案的興趣。歡迎透過 Issue 或 Pull Request 回報問題、補充相容性資訊或改進程式。

## 開發環境需求

- **Windows 10 / 11 (x64)**
- **PowerShell 5.1+**
- **Visual Studio Build Tools (x64)**：用於建置 `native/winmm-proxy/` 與 `native/onlinefix/`
- **Mono (`mcs`) 與 `windres`**（選用）：用於建置 `build/Launcher.cs`

## 建置原生元件

```bat
cd native\onlinefix
build.bat
```

編譯完成後請將輸出的 `.dll` 放至 `dist/` 進行測試，並確認 `runtime/unlocker-core.ps1` 與 `SHA256SUMS.txt` 中的校驗值一致。

## 提交規範

1. 請勿提交任何編譯產物（`.dll`、`.exe`、`.obj`、`.lib`）、個人執行紀錄（`.log`）或本機絕對路徑。
2. 修改原生 Hook 或腳本後，請於實際環境驗證無 `0xc0000409` 等異常再提交 PR。
3. 本專案依據 GPLv3 授權條款發布，所有貢獻亦將適用相同授權。
