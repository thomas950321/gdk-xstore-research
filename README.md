# Minecraft Bedrock Unlocker (GDK)

針對 Windows 10/11 Xbox App 版 Minecraft for Windows（Bedrock 版）的開源 GDK 執行期解鎖與診斷工具套件。

版本：`3.3.3` | 授權：`GPLv3` | 原始英文說明：[README.en.md](README.en.md)

> 聲明：本專案僅供技術研究與學習用途。請支持正版軟體與遊戲開發者。

---

## 專案定位與邊界

Windows 上的「Minecraft for Windows」即為 Bedrock 版（基岩版），透過 `xgameruntime.dll` 的 `QueryApiImpl` 查詢本機商店授權狀態。本專案提供透明的 PowerShell 安裝診斷腳本與原生 C/C++ Hook 原始碼，在遊戲啟動時將授權查詢結果的試用旗標修正為完整版。

- **適用對象**：透過 **Xbox App** 安裝之 `Minecraft for Windows`（GDK / `Microsoft.MinecraftUWP`）。
- **不適用對象**：`Minecraft: Java Edition`（不使用 `xgameruntime.dll` 與 `winmm.dll` 代理機制），以及需要官方雲端訂閱的 `Realms` 服務。

### 核心技術取捨

相較於傳統整張替換 `XStore` / `XPackage` VTable 的作法，本專案已修正為**單點 Hook 模式**：

| 方案 | VTable 處理方式 | Control Flow Guard (CFG) 風險 | 跨版本維護成本 |
|---|---|---|---|
| 整張假 VTable 替換（舊版） | 自建固定長度假表並嘗試轉發 | 極高（易因 slot 越界或簽章不符觸發 `0xc0000409`） | 高（需隨介面擴充重寫全部 slot） |
| 單點 MinHook 攔截（現況） | 保留真實物件與原 VTable，僅 Hook `XSTORE_VT[29]`（`XStoreQueryGameLicenseResult`） | 低（其餘方法完全走系統原實作） | 低（僅需確認 `IID_XStore` 與結果讀取 slot） |

---

## 快速開始

### 方法 A：從 GitHub Releases 下載安裝

1. 確認已透過 **Xbox App** 安裝 `Minecraft for Windows`（試用版即可）。
2. 下載最新 Release 內的 `install.bat` 或透過 PowerShell 執行安裝腳本：
   ```powershell
   irm https://github.com/CoelhoFZ/MinecraftBedrockUnlocker/raw/main/i.ps1 | iex
   ```
3. 啟動 `Minecraft for Windows`，主畫面不再顯示「解除完整版遊戲鎖定」即代表生效。

### 方法 B：從原始碼自行建置

1. 使用 Visual Studio x64 建置原生 DLL：
   ```bat
   cd native\winmm-proxy && build.bat
   cd ..\onlinefix && build.bat
   ```
2. 將產出的 `winmm.dll`、`OnlineFix64.dll` 與設定檔（`dlllist.txt`、`OnlineFix.ini`）放入 `dist\` 或交由 `unlocker.ps1` 部署與校驗雜湊。
3. 若需重新封裝 `MinecraftBedrockUnlocker.exe`，可於含 Mono 的環境執行 `./build/build.sh`。

---

## 專案結構

| 路徑 | 用途說明 |
|---|---|
| `native/winmm-proxy/` | 系統 `winmm.dll` 代理與 `dlllist.txt` 載入器（已內建 UTF-8 BOM 過濾） |
| `native/onlinefix/` | `OnlineFix64.dll` 原始碼，使用 MinHook 攔截 `QueryApiImpl` 與 `XStoreQueryGameLicenseResult` |
| `runtime/` | 核心 PowerShell 安裝、雜湊校驗與還原邏輯（`unlocker-core.ps1`） |
| `build/` | Windows 啟動器外殼原始碼（`Launcher.cs`、`build.sh`、`app.manifest`） |
| `i.ps1`, `install.ps1`, `unlocker.ps1` | 安裝引導與主控腳本 |
| `diagnose.ps1` | 非破壞性環境診斷腳本 |

---

## 文件導覽

- 安裝指南：[INSTALL.md](INSTALL.md)
- 常見問題與排除：[TROUBLESHOOTING.md](TROUBLESHOOTING.md)
- GDK 位址定位與復刻紀錄：[REPRODUCTION_GUIDE.md](REPRODUCTION_GUIDE.md)
- 原始碼與建置對照：[SOURCE.md](SOURCE.md)
- 第三方元件聲明：[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
- 貢獻指南：[CONTRIBUTING.md](CONTRIBUTING.md)
- 安全政策：[SECURITY.md](SECURITY.md)

---

## 授權條款

本專案原始碼依據 [LICENSE](LICENSE)（GNU General Public License v3.0）開源釋出。
