# Minecraft for Windows (`v26.65` / `1.26.6501.0`) 閫?????亙儔?餌???
?祆?隞嗉??? `MinecraftBedrockUnlocker` ??`winmm.dll` + `OnlineFix64.dll` 靽格迤銝行?? `Minecraft for Windows`嚗1.26.6501.0`嚗?閫??摰??摰????雿???嚗?蝘颯?撘Ⅳ靽格?批捆?儔?餅郊撽?
---

## 1. ?啣???獢楝敺?
- **?憟辣**嚗Microsoft.MinecraftUWP_1.26.6501.0_x64__8wekyb3d8bbwe`嚗??脣憿舐內 `v26.65`嚗?- **?摰??桅?**嚗<GAME_CONTENT_DIR>\`
  嚗??頂蝯?UWP 頝臬?嚗C:\Program Files\WindowsApps\Microsoft.MinecraftUWP_1.26.6501.0_x64__8wekyb3d8bbwe\`嚗?- **撠??桅?**嚗<PROJECT_ROOT>\`
- **蝟餌絞 GDK Runtime**嚗C:\Windows\System32\xgameruntime.dll`嚗?,671,944 bytes嚗?
---

## 2. ??????
### ?? A嚗winmm.dll` 瘝?頛 `OnlineFix64.dll`
- **?曇情**嚗<GAME_CONTENT_DIR>\winmm.debug.log` 憿舐內嚗?  ```text
  winmm DllMain attached
  trying LoadLibraryW: C:\Program Files\WindowsApps\Microsoft.MinecraftUWP_1.26.6501.0_x64__8wekyb3d8bbwe\\嚜燈nlineFix64.dll
  LoadLibraryW result: 0000000000000000 (err=183)
  ```
- **??**嚗?  1. `<GAME_CONTENT_DIR>\dlllist.txt` ?撣嗆? UTF-8 BOM嚗ex嚗EF BB BF 4F 6E ...`嚗?  2. ??桅?鋆∠? `winmm.dll` ?航??遣蝵殷?SHA256嚗1BC4BD73F4B711C1C0BF0F3A74E01DA759A18294F21239FF647285D66E4544EA`嚗?瘝?瞈暹? UTF-8 BOM嚗???`LoadLibraryW` ?岫頛 `\uFEFFOnlineFix64.dll` ?仃??- **閫??**嚗?撠??啁? `dist\winmm.dll`嚗HA256嚗C1BB6F35724E36D1AAB0545AC36C36A1892171962EA1F9367AF28837516CD607`嚗?憪Ⅳ [winmm_proxy.c](native/winmm-proxy/winmm_proxy.c#L203-L204) 撌脰???`0xEF 0xBB 0xBF`嚗?? `<GAME_CONTENT_DIR>\winmm.dll`??
### ?? B嚗?頛?`OnlineFix64.dll` 敺??脤??嚗隤斤Ⅳ `0xc0000409`嚗?- **?曇情**嚗indows 鈭辣瑼Ｚ??剁?Application Error, Event ID `1000`嚗?
  - `Minecraft.Windows.exe`嚗1.26.65.1`嚗 `C:\Windows\SYSTEM32\ntdll.dll` offset `0x000000000008cc4f` ?潛? `0xc0000409`??- **璈蝣潮?霅?*嚗炎閬?`ntdll.dll` `0x8cc40`?0x8cc51`嚗?  ```text
  b9 0a 00 00 00   mov ecx, 0Ah   ; 10 = FAST_FAIL_GUARD_ICALL_CHECK_FAILURE
  cd 29            int 29h        ; __fastfail (Control Flow Guard ??澆撽?憭望?)
  ```
- **??**嚗?  1. ? [OnlineFix64.cpp](native/onlinefix/OnlineFix64.cpp) 鋆?`IID_XStore` / `IID_XPackage` ?臬 `0` 雿?蝚佗?銋?隤文‵??`01ACD177-...` ??`073B7DCB-...`嚗??交 `gameapplication/gamesave` ??`asyncapi.cpp`嚗?  2. ??蝔?蝣潸撱箏??20 ??slot ?? vtable嚗CreateXStoreProxy` / `CreateXPackageProxy`嚗??芾??澆擗?slot 銝 `XPackage_RegisterCallback` ?湔?澆 `((Cb)r9)(r8)`嚗??渲孛??CFG `FAST_FAIL_GUARD_ICALL_CHECK_FAILURE`嚗0xc0000409`嚗?
---

## 3. 敺?`xgameruntime.dll` 摰??啁??雿???蝘?
??`C:\Windows\System32\xgameruntime.dll` 銝哨?
- **?臬?賢? `QueryApiImpl`**嚗VA `0x185B0`

### 3.1 `IID_XStore` ??`IID_XPackage` 撠???
??餈質馱 `QueryApiImpl` ?亥岷?啁? GUID 鈭文?撘?遣蝡撘???撖虫???蝣潸楝敺?銝莎?蝣箄?甇?Ⅱ GUID 憒?嚗?
| 隞 | GUID | GUID RVA | Factory RVA | ?澆??| 撠???蝣潸楝敺?銝?|
|---|---|---|---|---|---|
| **`IID_XStore`** | `0DD112AC-7C24-448C-B92B-3960FB5BD30C` | `0x33E650` | `0x310C60` | `0x148C0` ??`0x15E88` ??`0xD2304` | `gamecore\grts\runtime\shared\store\lib\storeimpl.cpp` |
| **`IID_XPackage`** | `AF406016-E850-4AA8-A88D-2F3DCB9DAC7E` | `0x33E670` | `0x310AA0` | `0x13EC0` ??`0x15AF8` ??`0xB2FC8` | `gamecore\grts\runtime\shared\package\lib\packageapi.cpp` |

> ?園???亥岷雿?*銝** Store/Package ??GUID嚗??亙??日??剁?嚗?> - `01ACD177-91F9-4763-A38E-CCBB55CE32E0`嚗gameapplication` / `gamesave`
> - `073B7DCB-1FCF-4030-94BE-E3C9EB623428`嚗asyncapi.cpp`嚗XAsync`嚗?> - `3E241977-6237-41E9-8559-102C2D9983F1`嚗gameaccessibility`
> - `7F0FE8B8-E075-49AB-9AA7-A1E065489A9E`嚗gameactivation`
> - `8CA467F7-22E8-4096-8456-BB8AA13F79D8`嚗gamesaveutils.cpp` / `asyncapi.cpp`
> - `B884675D-B738-4A9C-815D-9A9A1E0C6C9B`嚗analyticsinfo`

### 3.2 ?祕 VTable RVA ????Slot嚗撠 `xgameruntime.dll` ?箏?雿?嚗???`Detour_QueryApiImpl` ???拐辣 `*ppOut` 敺?霈?箏?祕 vtable嚗*(*ppOut)`嚗?
- **`XPACKAGE_VT`**嚗VA `0x31A2F0`
- **`XSTORE_VT`**嚗VA `0x31B098`嚗???45 ??slot嚗蒂????閮剔? 20 ??
  - `XSTORE_VT[15]` (`0xD7420`)嚗GetStoreProductsAsync`
  - `XSTORE_VT[21]` (`0xD5CC0`)嚗AcquireStoreLicenseForDLCAsync`
  - `XSTORE_VT[25]` (`0xD6540`) / `[27]` (`0xD6110`)嚗GetStorePreviewLicenseAsync`
  - **`XSTORE_VT[28]` (`0xD98D0`)**嚗GetTitleLicenseAsync`嚗 `XStoreQueryGameLicenseAsync`嚗?  - **`XSTORE_VT[29]` (`0xD9BA0`)**嚗GetTitleLicenseAsync` 蝯?霈????`XStoreQueryGameLicenseResult`嚗?  - `XSTORE_VT[32]` (`0xD8580`)嚗GetAddOnLicensesAsync`

### 3.3 `XStoreGameLicense` 蝯??宏嚗XSTORE_VT[29]` 蝚?3 ????`r8`嚗?```cpp
#pragma pack(push, 1)
struct XStoreGameLicense {
    char     skuStoreId[18];             // +0x00
    uint8_t  isActive;                   // +0x12
    uint8_t  isTrialOwnedByThisUser;     // +0x13
    uint8_t  isDiscLicense;              // +0x14
    uint8_t  isTrial;                    // +0x15
    uint8_t  _pad[2];                    // +0x16
    uint32_t trialTimeRemainingInSeconds;// +0x18
    char     trialUniqueId[64];          // +0x1C
    uint8_t  _pad2[4];                   // +0x5C
    int64_t  expirationDate;             // +0x60
};
#pragma pack(pop)
```

---

## 4. 撖阡?蝔?蝣潔耨?對?[OnlineFix64.cpp](native/onlinefix/OnlineFix64.cpp)嚗?
### 靽格??
1. **憛怠甇?Ⅱ GUID**嚗?   ```cpp
   static const GUID IID_XStore   = { 0x0dd112ac, 0x7c24, 0x448c, { 0xb9,0x2b,0x39,0x60,0xfb,0x5b,0xd3,0x0c } };
   static const GUID IID_XPackage = { 0xaf406016, 0xe850, 0x4aa8, { 0xa8,0x8d,0x2f,0x3d,0xcb,0x9d,0xac,0x7e } };
   ```
2. **銝??`*ppOut`嚗隞?`MinHook` ?桅? Hook `XSTORE_VT[29]`**嚗?   - ??`Detour_QueryApiImpl` 蝚砌?甈⊿???`IID_XStore` ??霈??`void** vt = *(void***)(*ppOut);`嚗? `vt[29]` ?澆 `MH_CreateHook` + `MH_EnableHook`??   - ?園????`XStore` ??`XPackage` ?寞?摰韏?`xgameruntime.dll` ?隞塚?銝撱箏? vtable嚗器摨??CFG `0xc0000409`??3. **??`Hook_QueryGameLicenseResult` ?孵神????**嚗?   - ??怠??賢? `g_OrigQueryGameLicenseResult(self, asyncBlock, license)`??   - ??`SUCCEEDED(hr) && license`嚗撖思???雿?? `hr`嚗?     ```cpp
     license->isActive = 1;
     license->isTrial = 0;
     license->isTrialOwnedByThisUser = 0;
     license->trialTimeRemainingInSeconds = 0;
     ```

---

## 5. 敺拙??甇仿?嚗遣蝵柴蝵脰?撽?嚗?
1. **???**嚗Ⅱ隤?`Minecraft.Windows.exe` 撌脩???2. **蝣箄? `winmm.dll` ??`dlllist.txt`**嚗?   - 撠?獢??`dist\winmm.dll` 銴ˊ??`<GAME_CONTENT_DIR>\winmm.dll`??   - `dlllist.txt` ?批捆??`OnlineFix64.dll`??3. **蝺刻陌 `OnlineFix64.dll`**嚗?   ```bat
   cd /d <PROJECT_ROOT>\native\onlinefix
   build.bat
   ```
   嚗蝙??Visual Studio x64 `cl.exe` + `MinHook`嚗撓??`<PROJECT_ROOT>\native\onlinefix\OnlineFix64.dll`嚗之撠?`159,232` bytes嚗?4. **?函蔡?圈??脩??*嚗?   ```powershell
   Copy-Item "<PROJECT_ROOT>\native\onlinefix\OnlineFix64.dll" "<GAME_CONTENT_DIR>\OnlineFix64.dll" -Force
   ```
5. **????炎?交隤?*嚗?   - ?? `Minecraft for Windows`嚗shell:AppsFolder\Microsoft.MinecraftUWP_8wekyb3d8bbwe!Game`嚗?   - 瑼Ｘ `<GAME_CONTENT_DIR>\winmm.debug.log` ???恬?
     - `LoadLibraryW result: <?雿?>`
     - `GetProcAddress OnlineFix: <?雿?>`
     - `OnlineFix() returned`
   - 瑼Ｘ `<GAME_CONTENT_DIR>\OnlineFix.debug.log` ???恬?
     - `FOUND_XSTORE iid=0DD112AC-7C24-448C-B92B-3960FB5BD30C`
     - `XSTORE_VT ... (rva=0x31B098)`
     - `QueryGameLicenseResult BEFORE: hr=0x00000000 sku=9NBLGGH2JHXJ/0011 active=1 trialOwned=0 disc=0 isTrial=1 remSec=4294967295`
   - ?銝餌?Ｖ??＊蝷箝圾?文??渡??????銝血??**Realms**??*蝷曆漱** ??**閮剖?瑼?*??
---

## 6. ?交靘??脫?蝟餌絞?湔撠憭望???敹恍??交撘?
?交敺?`xgameruntime.dll` ?湔撠 `IID_XStore` ??`XSTORE_VT[29]` ?宏?寡?嚗靘???摨??伐?
1. ??`Detour_QueryApiImpl` 閮????亦? GUID嚗? `C:\Windows\System32\xgameruntime.dll` ? GUID 鈭文?撘????`.cpp` 頝臬?摮葡嚗 `store\lib\storeimpl.cpp`嚗?2. ?? `LogVtable` ?啣閰?`XStore` ?拐辣?祕 vtable ????slot RVA嚗Ⅱ隤?`GetTitleLicenseAsync`嚗XStoreQueryGameLicenseResult`嚗??函? slot 蝺刻???3. ?湔 [OnlineFix64.cpp](native/onlinefix/OnlineFix64.cpp) ??`IID_XStore` ??`vt[slot]` 蝝Ｗ?敺??啣銵?`build.bat` ?函蔡?喳??

