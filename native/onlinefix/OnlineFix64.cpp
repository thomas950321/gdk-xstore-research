#include <windows.h>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "minhook/include/MinHook.h"

extern "C" IMAGE_DOS_HEADER __ImageBase;

// ---------------------------------------------------------------------------
// Verified IIDs from xgameruntime.dll:
//   XStore   : 0DD112AC-7C24-448C-B92B-3960FB5BD30C (storeimpl.cpp)
//   XPackage : AF406016-E850-4AA8-A88D-2F3DCB9DAC7E (packageapi.cpp)
// ---------------------------------------------------------------------------
static const GUID IID_XStore   = { 0x0dd112ac, 0x7c24, 0x448c, { 0xb9,0x2b,0x39,0x60,0xfb,0x5b,0xd3,0x0c } };
static const GUID IID_XPackage = { 0xaf406016, 0xe850, 0x4aa8, { 0xa8,0x8d,0x2f,0x3d,0xcb,0x9d,0xac,0x7e } };

typedef HRESULT (WINAPI *QueryApiImpl_t)(const GUID*, void*, void**);
static QueryApiImpl_t g_OrigQueryApiImpl = nullptr;

// ---------------------------------------------------------------------------
// Config
// ---------------------------------------------------------------------------
static wchar_t g_ProductId[64] = L"9NBLGGH2JHXJ";

static void LoadConfig() {
    wchar_t path[MAX_PATH];
    GetModuleFileNameW((HMODULE)&__ImageBase, path, MAX_PATH);
    wchar_t* p = wcsrchr(path, L'\\'); if (p) *p = 0;
    wcscat_s(path, MAX_PATH, L"\\OnlineFix.ini");
    GetPrivateProfileStringW(L"Main", L"ProductId", L"9NBLGGH2JHXJ", g_ProductId, 64, path);
}

// ---------------------------------------------------------------------------
// Logging helper
// ---------------------------------------------------------------------------
static void LogIid(const wchar_t* tag, const GUID* iid, void* ppOut) {
    wchar_t logpath[MAX_PATH];
    GetModuleFileNameW((HMODULE)&__ImageBase, logpath, MAX_PATH);
    wchar_t* p = wcsrchr(logpath, L'\\'); if (p) *p = 0;
    wcscat_s(logpath, MAX_PATH, L"\\OnlineFix.debug.log");
    FILE* lf = _wfopen(logpath, L"a");
    if (lf) {
        fwprintf(lf, L"%s iid=%08X-%04X-%04X-%02X%02X-%02X%02X%02X%02X%02X%02X ppOut=%p\n",
            tag,
            iid->Data1, iid->Data2, iid->Data3,
            iid->Data4[0], iid->Data4[1], iid->Data4[2], iid->Data4[3],
            iid->Data4[4], iid->Data4[5], iid->Data4[6], iid->Data4[7], ppOut);
        fflush(lf); fclose(lf);
    }
}

// ---------------------------------------------------------------------------
// XStoreProxy : +0x00 vtable, +0x08 reserved, +0x10 config, +0x18 orig_xstore
// ---------------------------------------------------------------------------
struct XStoreProxy {
    void** vtable;
    void*  reserved_08;
    void*  config;
    void*  orig_xstore;
};

// XStore slot 8 & 10 : AcquireLicense (forge)
static HRESULT __fastcall XStore_Slot8(void* self, void* asyncBlock, HANDLE* outHandle) {
    XStoreProxy* p = (XStoreProxy*)self;
    typedef HRESULT (__fastcall* Fn)(void*, void*, HANDLE*);
    Fn fn = (Fn)((*(void***)p->orig_xstore)[8]);
    HRESULT hr = fn ? fn(p->orig_xstore, asyncBlock, outHandle) : E_FAIL;
    if (hr != 0) {
        if (asyncBlock) *(unsigned int*)((unsigned char*)asyncBlock + 0x20) = 0;
        if (outHandle) *outHandle = (HANDLE)0x1337;
    }
    return 0; // S_OK
}
static HRESULT __fastcall XStore_Slot10(void* self, void* asyncBlock, HANDLE* outHandle) {
    return XStore_Slot8(self, asyncBlock, outHandle);
}
// XStore slot 16 : IsTrial -> false
static bool __fastcall XStore_IsTrial(void* self) { (void)self; return false; }
// XStore slot 19 : CloseLicenseHandle (guard 0x1337)
static void __fastcall XStore_CloseHandle(void* self, HANDLE handle) {
    if (handle == (HANDLE)0x1337) return;
    typedef void (__fastcall* Fn)(void*, HANDLE);
    XStoreProxy* p = (XStoreProxy*)self;
    Fn fn = (Fn)((*(void***)p->orig_xstore)[19]);
    if (fn) fn(p->orig_xstore, handle);
}
// passthrough placeholder
static HRESULT __fastcall XStore_Passthrough(void* self, ...) { (void)self; return 0; }

static void** g_XStoreVTable = nullptr;
static void BuildXStoreVTable() {
    if (g_XStoreVTable) return;
    g_XStoreVTable = (void**)malloc(20 * sizeof(void*));
    for (int i = 0; i < 20; i++) g_XStoreVTable[i] = (void*)XStore_Passthrough;
    g_XStoreVTable[8]  = (void*)XStore_Slot8;
    g_XStoreVTable[10] = (void*)XStore_Slot10;
    g_XStoreVTable[16] = (void*)XStore_IsTrial;
    g_XStoreVTable[19] = (void*)XStore_CloseHandle;
}

static void* CreateXStoreProxy(void* orig) {
    BuildXStoreVTable();
    XStoreProxy* p = (XStoreProxy*)calloc(1, sizeof(XStoreProxy));
    p->vtable = g_XStoreVTable;
    p->reserved_08 = nullptr;
    p->config = g_ProductId;
    p->orig_xstore = orig;
    return p;
}

// ---------------------------------------------------------------------------
// XPackageProxy : +0x00 vtable, +0x08 context, +0x10 config, +0x18 orig, +0x38 lock, +0x40 0x4000
// ---------------------------------------------------------------------------
struct XPackageProxy {
    void** vtable;
    void*  context;
    void*  config;
    void*  orig_package;
    void*  reserved_20;
    void*  reserved_28;
    void*  reserved_30;
    void*  lock;
    size_t cap;
};

static bool __fastcall XPackage_Slot4(void* self) { (void)self; return false; }

static HRESULT __fastcall XPackage_Mount(void* self, void* r8, void* outHandle) {
    // if outHandle non-null -> write 0x539, return 0 ; else return 0x89245302
    if (outHandle) {
        *(size_t*)outHandle = 0x539;
        return 0;
    }
    return (HRESULT)0x89245302;
}
static void __fastcall XPackage_CloseMount(void* self) { (void)self; }

static void __fastcall XPackage_Progress(void* self, void* r8) {
    if (r8) {
        *(int*)r8 = 0x539;
        *(int*)((unsigned char*)r8 + 8) = 0x539;
        *(int*)((unsigned char*)r8 + 16) = 0x539;
        *(unsigned short*)((unsigned char*)r8 + 24) = 0x0101;
    }
}
static bool __fastcall XPackage_Slot8(void* self) { (void)self; return true; }
static bool __fastcall XPackage_Slot10(void* self) { (void)self; return true; }

static HRESULT __fastcall XPackage_RegisterCallback(void* self, void* r8, void* r9, void* outToken) {
    if (r9 && outToken) {
        *(size_t*)outToken = 0x539;
        typedef void (__fastcall* Cb)(void*);
        ((Cb)r9)(r8);
        return 0;
    }
    return (HRESULT)0x89245302;
}

static void** g_XPackageVTable = nullptr;
static void BuildXPackageVTable() {
    if (g_XPackageVTable) return;
    g_XPackageVTable = (void**)malloc(20 * sizeof(void*));
    for (int i = 0; i < 20; i++) g_XPackageVTable[i] = (void*)XPackage_Slot4;
    g_XPackageVTable[4] = (void*)XPackage_Slot4;
    g_XPackageVTable[5] = (void*)XPackage_Mount;
    g_XPackageVTable[6] = (void*)XPackage_CloseMount;
    g_XPackageVTable[7] = (void*)XPackage_Progress;
    g_XPackageVTable[8] = (void*)XPackage_Slot8;
    g_XPackageVTable[9] = (void*)XPackage_RegisterCallback;
    g_XPackageVTable[10]= (void*)XPackage_Slot10;
}

static void* CreateXPackageProxy(void* orig) {
    BuildXPackageVTable();
    XPackageProxy* p = (XPackageProxy*)calloc(1, sizeof(XPackageProxy));
    p->vtable = g_XPackageVTable;
    p->context = nullptr;
    p->config = g_ProductId;
    p->orig_package = orig;
    p->lock = nullptr;
    p->cap = 0x4000;
    return p;
}

// ---------------------------------------------------------------------------
// Detour_QueryApiImpl
// ---------------------------------------------------------------------------
static volatile LONG g_LoggedStore = 0;
static volatile LONG g_LoggedPkg = 0;

static void LogVtable(const wchar_t* tag, void* obj) {
    HMODULE hXgr = GetModuleHandleW(L"xgameruntime.dll");
    uintptr_t base = (uintptr_t)hXgr;
    void** vt = *(void***)obj;
    wchar_t logpath[MAX_PATH];
    GetModuleFileNameW((HMODULE)&__ImageBase, logpath, MAX_PATH);
    wchar_t* p = wcsrchr(logpath, L'\\'); if (p) *p = 0;
    wcscat_s(logpath, MAX_PATH, L"\\OnlineFix.debug.log");
    FILE* lf = _wfopen(logpath, L"a");
    if (lf) {
        fwprintf(lf, L"%s obj=%p vt=%p (rva=0x%llX) xgrBase=%p\n",
            tag, obj, (void*)vt, (unsigned long long)((uintptr_t)vt - base), (void*)hXgr);
        for (int i = 0; i < 40; i++) {
            uintptr_t fn = (uintptr_t)vt[i];
            if (fn < base || fn > base + 0x500000) break;
            fwprintf(lf, L"  [%2d] 0x%llX\n", i, (unsigned long long)(fn - base));
        }
        fflush(lf); fclose(lf);
    }
}

// ---------------------------------------------------------------------------
// XStoreGameLicense (GDK XStore.h)
// ---------------------------------------------------------------------------
#pragma pack(push, 1)
struct XStoreGameLicense {
    char     skuStoreId[18];            // +0x00
    uint8_t  isActive;                  // +0x12
    uint8_t  isTrialOwnedByThisUser;    // +0x13
    uint8_t  isDiscLicense;             // +0x14
    uint8_t  isTrial;                   // +0x15
    uint8_t  _pad[2];                   // +0x16
    uint32_t trialTimeRemainingInSeconds;// +0x18
    char     trialUniqueId[64];         // +0x1C
    uint8_t  _pad2[4];                  // +0x5C
    int64_t  expirationDate;            // +0x60
};
#pragma pack(pop)

typedef HRESULT (__fastcall *QueryGameLicenseResult_t)(void* self, void* asyncBlock, XStoreGameLicense* license);
static QueryGameLicenseResult_t g_OrigQueryGameLicenseResult = nullptr;
static volatile LONG g_HookedStore = 0;

static HRESULT __fastcall Hook_QueryGameLicenseResult(void* self, void* asyncBlock, XStoreGameLicense* license) {
    HRESULT hr = g_OrigQueryGameLicenseResult ? g_OrigQueryGameLicenseResult(self, asyncBlock, license) : E_FAIL;
    if (SUCCEEDED(hr) && license) {
        wchar_t logpath[MAX_PATH];
        GetModuleFileNameW((HMODULE)&__ImageBase, logpath, MAX_PATH);
        wchar_t* p = wcsrchr(logpath, L'\\'); if (p) *p = 0;
        wcscat_s(logpath, MAX_PATH, L"\\OnlineFix.debug.log");
        FILE* lf = _wfopen(logpath, L"a");
        if (lf) {
            fprintf(lf, "QueryGameLicenseResult BEFORE: hr=0x%08X sku=%.18s active=%u trialOwned=%u disc=%u isTrial=%u remSec=%u\n",
                (unsigned)hr, license->skuStoreId, license->isActive, license->isTrialOwnedByThisUser,
                license->isDiscLicense, license->isTrial, license->trialTimeRemainingInSeconds);
            fflush(lf); fclose(lf);
        }
        license->isActive = 1;
        license->isTrial = 0;
        license->isTrialOwnedByThisUser = 0;
        license->trialTimeRemainingInSeconds = 0;
    }
    return hr;
}

static HRESULT __fastcall Detour_QueryApiImpl(const GUID* iid, void* arg2, void** ppOut) {
    HRESULT hr = g_OrigQueryApiImpl ? g_OrigQueryApiImpl(iid, arg2, ppOut) : E_FAIL;
    if (!ppOut || !*ppOut) return hr;

    if (IsEqualGUID(*iid, IID_XPackage)) {
        if (InterlockedExchange(&g_LoggedPkg, 1) == 0) {
            LogIid(L"FOUND_XPACKAGE", iid, *ppOut);
            LogVtable(L"XPACKAGE_VT", *ppOut);
        }
    } else if (IsEqualGUID(*iid, IID_XStore)) {
        if (InterlockedExchange(&g_LoggedStore, 1) == 0) {
            LogIid(L"FOUND_XSTORE", iid, *ppOut);
            LogVtable(L"XSTORE_VT", *ppOut);
        }
        if (InterlockedExchange(&g_HookedStore, 1) == 0) {
            void** vt = *(void***)(*ppOut);
            if (vt && vt[29]) {
                if (MH_CreateHook(vt[29], (void*)Hook_QueryGameLicenseResult, (void**)&g_OrigQueryGameLicenseResult) == MH_OK) {
                    MH_EnableHook(vt[29]);
                }
            }
        }
    }
    return hr;
}

// ---------------------------------------------------------------------------
// OnlineFix entry
// ---------------------------------------------------------------------------
extern "C" __declspec(dllexport) void OnlineFix() {
    LoadConfig();
    HMODULE hXgr = LoadLibraryExW(L"xgameruntime.dll", nullptr, 0x800);
    if (!hXgr) {
        MessageBoxW(nullptr, L"Failed to load xgameruntime.dll.\nError code: 126", L"Error", MB_ICONERROR);
        return;
    }
    void* p = GetProcAddress(hXgr, "QueryApiImpl");
    if (p) {
        MH_Initialize();
        MH_CreateHook(p, (void*)Detour_QueryApiImpl, (void**)&g_OrigQueryApiImpl);
        MH_EnableHook(MH_ALL_HOOKS);
    }
}

BOOL APIENTRY DllMain(HMODULE hModule, DWORD reason, LPVOID reserved) {
    (void)hModule; (void)reserved;
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(hModule);
    }
    return TRUE;
}