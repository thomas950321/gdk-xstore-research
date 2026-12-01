# GDK XStore Runtime Research

針對 Windows 10/11 GDK（`xgameruntime.dll`）執行期介面查詢機制、Control Flow Guard（CFG）相容性與單點 Hook 實驗的開源技術研究專案。

版本：`3.3.3` | 授權：`GPLv3`

> 研究聲明：本專案僅供 Windows 系統程式設計、GDK ABI 介面分析、Control Flow Guard（CFG）行為研究與本機除錯教學用途。嚴禁將本專案用於任何違反軟體授權條款、商業服務條款或未經授權存取之行為。

---

## 研究背景與核心問題

在現代 Microsoft GDK 應用程式中，執行檔並不直接靜態連結各項 Store／Package API，而是於執行期透過 `xgameruntime.dll` 匯出的 `QueryApiImpl` 依 GUID 動態取得內部介面指標與 VTable。

本研究主要針對以下兩個底層技術問題進行實驗與驗證：

1. **代理 DLL 載入器對 UTF-8 BOM 的解析問題**
   - 當外部載入清單（`dlllist.txt`）含有 UTF-8 BOM（`EF BB BF`）時，未經前處理的 `LoadLibraryW` 會將 `U+FEFF` 併入檔名而導致載入失敗。
2. **全表 Proxy 替換在 CFG 保護下觸發 `0xc0000409` 的機制分析**
   - 啟用 Control Flow Guard（CFG）的受測程式若透過自建固定長度的偽造 VTable 進行間接呼叫，一旦遭遇 slot 越界、未轉發方法或錯誤介面 GUID，將在 `ntdll.dll` 觸發 `FAST_FAIL_GUARD_ICALL_CHECK_FAILURE`（`int 29h` / `0xc0000409`）。

### 兩種 Hook 架構實驗對比

| 實驗方案 | VTable 處理方式 | Control Flow Guard (CFG) 表現 | ABI 維護成本 |
|---|---|---|---|
| 全表 Proxy 替換 | 自建固定長度 VTable 並手動轉發 | 易因 slot 越界或回呼簽章不符觸發 `0xc0000409` | 高（需完整覆蓋所有介面方法） |
| 單點 MinHook 攔截 | 保留原物件與真實 VTable，僅針對目標 slot（如 `XSTORE_VT[29]`）掛載 Detour | 穩定（其餘所有方法維持系統原實作與合法 CFG 目標） | 低（僅需確認目標介面 GUID 與目標 slot） |

---

## 本機建置與實驗重現

### 前置需求

- Windows 10 / 11 (x64)
- Visual Studio Build Tools（含 x64 C/C++ 工具鏈與 `vswhere.exe`）
- PowerShell 5.1+（用於本機診斷與環境檢查腳本）

### 建置步驟

1. 建置 `winmm.dll` 代理載入器（含 `EF BB BF` BOM 過濾）：
   ```bat
   cd native\winmm-proxy
   build.bat
   ```
2. 建置 `OnlineFix64.dll`（`QueryApiImpl` 介面記錄與單點 `MinHook` 實驗模組）：
   ```bat
   cd ..\onlinefix
   build.bat
   ```
3. 執行本機診斷或於隔離測試環境驗證日誌輸出（`winmm.debug.log`、`OnlineFix.debug.log`），詳細位址與偏移定位流程請參閱 [REPRODUCTION_GUIDE.md](REPRODUCTION_GUIDE.md)。

---

## 專案結構

| 路徑 | 用途說明 |
|---|---|
| `native/winmm-proxy/` | `winmm.dll` 系統代理與 `dlllist.txt` 載入器原始碼 |
| `native/onlinefix/` | `QueryApiImpl` GUID 記錄與 `MinHook` 單點 Hook 實驗模組 |
| `runtime/` | 本機環境檢測、雜湊校驗與狀態還原腳本（`unlocker-core.ps1`） |
| `build/` | 啟動器外殼原始碼（`Launcher.cs`、`build.sh`、`app.manifest`） |
| `diagnose.ps1` | 非破壞性本機環境與套件診斷腳本 |
| `REPRODUCTION_GUIDE.md` | `xgameruntime.dll` GUID 交叉引用追蹤與 CFG 除錯紀錄 |

---

## 文件導覽

- 技術研究與復刻紀錄：[REPRODUCTION_GUIDE.md](REPRODUCTION_GUIDE.md)
- 原始碼與建置對照：[SOURCE.md](SOURCE.md)
- 第三方元件聲明：[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
- 貢獻指南：[CONTRIBUTING.md](CONTRIBUTING.md)
- 安全政策：[SECURITY.md](SECURITY.md)

---

## 授權條款

本專案原始碼依據 [LICENSE](LICENSE)（GNU General Public License v3.0）開源釋出。
