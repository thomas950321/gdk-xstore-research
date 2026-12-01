EXTERN orig_CloseDriver: QWORD
EXTERN orig_DefDriverProc: QWORD
EXTERN orig_DriverCallback: QWORD
EXTERN orig_DrvGetModuleHandle: QWORD
EXTERN orig_GetDriverModuleHandle: QWORD
EXTERN orig_OpenDriver: QWORD
EXTERN orig_PlaySound: QWORD
EXTERN orig_PlaySoundA: QWORD
EXTERN orig_PlaySoundW: QWORD
EXTERN orig_SendDriverMessage: QWORD
EXTERN orig_WOWAppExit: QWORD
EXTERN orig_auxGetDevCapsA: QWORD
EXTERN orig_auxGetDevCapsW: QWORD
EXTERN orig_auxGetNumDevs: QWORD
EXTERN orig_auxGetVolume: QWORD
EXTERN orig_auxOutMessage: QWORD
EXTERN orig_auxSetVolume: QWORD
EXTERN orig_joyConfigChanged: QWORD
EXTERN orig_joyGetDevCapsA: QWORD
EXTERN orig_joyGetDevCapsW: QWORD
EXTERN orig_joyGetNumDevs: QWORD
EXTERN orig_joyGetPos: QWORD
EXTERN orig_joyGetPosEx: QWORD
EXTERN orig_joyGetThreshold: QWORD
EXTERN orig_joyReleaseCapture: QWORD
EXTERN orig_joySetCapture: QWORD
EXTERN orig_joySetThreshold: QWORD
EXTERN orig_mciDriverNotify: QWORD
EXTERN orig_mciDriverYield: QWORD
EXTERN orig_mciExecute: QWORD
EXTERN orig_mciFreeCommandResource: QWORD
EXTERN orig_mciGetCreatorTask: QWORD
EXTERN orig_mciGetDeviceIDA: QWORD
EXTERN orig_mciGetDeviceIDFromElementIDA: QWORD
EXTERN orig_mciGetDeviceIDFromElementIDW: QWORD
EXTERN orig_mciGetDeviceIDW: QWORD
EXTERN orig_mciGetDriverData: QWORD
EXTERN orig_mciGetErrorStringA: QWORD
EXTERN orig_mciGetErrorStringW: QWORD
EXTERN orig_mciGetYieldProc: QWORD
EXTERN orig_mciLoadCommandResource: QWORD
EXTERN orig_mciSendCommandA: QWORD
EXTERN orig_mciSendCommandW: QWORD
EXTERN orig_mciSendStringA: QWORD
EXTERN orig_mciSendStringW: QWORD
EXTERN orig_mciSetDriverData: QWORD
EXTERN orig_mciSetYieldProc: QWORD
EXTERN orig_midiConnect: QWORD
EXTERN orig_midiDisconnect: QWORD
EXTERN orig_midiInAddBuffer: QWORD
EXTERN orig_midiInClose: QWORD
EXTERN orig_midiInGetDevCapsA: QWORD
EXTERN orig_midiInGetDevCapsW: QWORD
EXTERN orig_midiInGetErrorTextA: QWORD
EXTERN orig_midiInGetErrorTextW: QWORD
EXTERN orig_midiInGetID: QWORD
EXTERN orig_midiInGetNumDevs: QWORD
EXTERN orig_midiInMessage: QWORD
EXTERN orig_midiInOpen: QWORD
EXTERN orig_midiInPrepareHeader: QWORD
EXTERN orig_midiInReset: QWORD
EXTERN orig_midiInStart: QWORD
EXTERN orig_midiInStop: QWORD
EXTERN orig_midiInUnprepareHeader: QWORD
EXTERN orig_midiOutCacheDrumPatches: QWORD
EXTERN orig_midiOutCachePatches: QWORD
EXTERN orig_midiOutClose: QWORD
EXTERN orig_midiOutGetDevCapsA: QWORD
EXTERN orig_midiOutGetDevCapsW: QWORD
EXTERN orig_midiOutGetErrorTextA: QWORD
EXTERN orig_midiOutGetErrorTextW: QWORD
EXTERN orig_midiOutGetID: QWORD
EXTERN orig_midiOutGetNumDevs: QWORD
EXTERN orig_midiOutGetVolume: QWORD
EXTERN orig_midiOutLongMsg: QWORD
EXTERN orig_midiOutMessage: QWORD
EXTERN orig_midiOutOpen: QWORD
EXTERN orig_midiOutPrepareHeader: QWORD
EXTERN orig_midiOutReset: QWORD
EXTERN orig_midiOutSetVolume: QWORD
EXTERN orig_midiOutShortMsg: QWORD
EXTERN orig_midiOutUnprepareHeader: QWORD
EXTERN orig_midiStreamClose: QWORD
EXTERN orig_midiStreamOpen: QWORD
EXTERN orig_midiStreamOut: QWORD
EXTERN orig_midiStreamPause: QWORD
EXTERN orig_midiStreamPosition: QWORD
EXTERN orig_midiStreamProperty: QWORD
EXTERN orig_midiStreamRestart: QWORD
EXTERN orig_midiStreamStop: QWORD
EXTERN orig_mixerClose: QWORD
EXTERN orig_mixerGetControlDetailsA: QWORD
EXTERN orig_mixerGetControlDetailsW: QWORD
EXTERN orig_mixerGetDevCapsA: QWORD
EXTERN orig_mixerGetDevCapsW: QWORD
EXTERN orig_mixerGetID: QWORD
EXTERN orig_mixerGetLineControlsA: QWORD
EXTERN orig_mixerGetLineControlsW: QWORD
EXTERN orig_mixerGetLineInfoA: QWORD
EXTERN orig_mixerGetLineInfoW: QWORD
EXTERN orig_mixerGetNumDevs: QWORD
EXTERN orig_mixerMessage: QWORD
EXTERN orig_mixerOpen: QWORD
EXTERN orig_mixerSetControlDetails: QWORD
EXTERN orig_mmDrvInstall: QWORD
EXTERN orig_mmGetCurrentTask: QWORD
EXTERN orig_mmTaskBlock: QWORD
EXTERN orig_mmTaskCreate: QWORD
EXTERN orig_mmTaskSignal: QWORD
EXTERN orig_mmTaskYield: QWORD
EXTERN orig_mmioAdvance: QWORD
EXTERN orig_mmioAscend: QWORD
EXTERN orig_mmioClose: QWORD
EXTERN orig_mmioCreateChunk: QWORD
EXTERN orig_mmioDescend: QWORD
EXTERN orig_mmioFlush: QWORD
EXTERN orig_mmioGetInfo: QWORD
EXTERN orig_mmioInstallIOProcA: QWORD
EXTERN orig_mmioInstallIOProcW: QWORD
EXTERN orig_mmioOpenA: QWORD
EXTERN orig_mmioOpenW: QWORD
EXTERN orig_mmioRead: QWORD
EXTERN orig_mmioRenameA: QWORD
EXTERN orig_mmioRenameW: QWORD
EXTERN orig_mmioSeek: QWORD
EXTERN orig_mmioSendMessage: QWORD
EXTERN orig_mmioSetBuffer: QWORD
EXTERN orig_mmioSetInfo: QWORD
EXTERN orig_mmioStringToFOURCCA: QWORD
EXTERN orig_mmioStringToFOURCCW: QWORD
EXTERN orig_mmioWrite: QWORD
EXTERN orig_mmsystemGetVersion: QWORD
EXTERN orig_sndPlaySoundA: QWORD
EXTERN orig_sndPlaySoundW: QWORD
EXTERN orig_timeBeginPeriod: QWORD
EXTERN orig_timeEndPeriod: QWORD
EXTERN orig_timeGetDevCaps: QWORD
EXTERN orig_timeGetSystemTime: QWORD
EXTERN orig_timeGetTime: QWORD
EXTERN orig_timeKillEvent: QWORD
EXTERN orig_timeSetEvent: QWORD
EXTERN orig_waveInAddBuffer: QWORD
EXTERN orig_waveInClose: QWORD
EXTERN orig_waveInGetDevCapsA: QWORD
EXTERN orig_waveInGetDevCapsW: QWORD
EXTERN orig_waveInGetErrorTextA: QWORD
EXTERN orig_waveInGetErrorTextW: QWORD
EXTERN orig_waveInGetID: QWORD
EXTERN orig_waveInGetNumDevs: QWORD
EXTERN orig_waveInGetPosition: QWORD
EXTERN orig_waveInMessage: QWORD
EXTERN orig_waveInOpen: QWORD
EXTERN orig_waveInPrepareHeader: QWORD
EXTERN orig_waveInReset: QWORD
EXTERN orig_waveInStart: QWORD
EXTERN orig_waveInStop: QWORD
EXTERN orig_waveInUnprepareHeader: QWORD
EXTERN orig_waveOutBreakLoop: QWORD
EXTERN orig_waveOutClose: QWORD
EXTERN orig_waveOutGetDevCapsA: QWORD
EXTERN orig_waveOutGetDevCapsW: QWORD
EXTERN orig_waveOutGetErrorTextA: QWORD
EXTERN orig_waveOutGetErrorTextW: QWORD
EXTERN orig_waveOutGetID: QWORD
EXTERN orig_waveOutGetNumDevs: QWORD
EXTERN orig_waveOutGetPitch: QWORD
EXTERN orig_waveOutGetPlaybackRate: QWORD
EXTERN orig_waveOutGetPosition: QWORD
EXTERN orig_waveOutGetVolume: QWORD
EXTERN orig_waveOutMessage: QWORD
EXTERN orig_waveOutOpen: QWORD
EXTERN orig_waveOutPause: QWORD
EXTERN orig_waveOutPrepareHeader: QWORD
EXTERN orig_waveOutReset: QWORD
EXTERN orig_waveOutRestart: QWORD
EXTERN orig_waveOutSetPitch: QWORD
EXTERN orig_waveOutSetPlaybackRate: QWORD
EXTERN orig_waveOutSetVolume: QWORD
EXTERN orig_waveOutUnprepareHeader: QWORD
EXTERN orig_waveOutWrite: QWORD

.code

CloseDriver PROC
    jmp qword ptr [orig_CloseDriver]
CloseDriver ENDP

DefDriverProc PROC
    jmp qword ptr [orig_DefDriverProc]
DefDriverProc ENDP

DriverCallback PROC
    jmp qword ptr [orig_DriverCallback]
DriverCallback ENDP

DrvGetModuleHandle PROC
    jmp qword ptr [orig_DrvGetModuleHandle]
DrvGetModuleHandle ENDP

GetDriverModuleHandle PROC
    jmp qword ptr [orig_GetDriverModuleHandle]
GetDriverModuleHandle ENDP

OpenDriver PROC
    jmp qword ptr [orig_OpenDriver]
OpenDriver ENDP

PlaySound PROC
    jmp qword ptr [orig_PlaySound]
PlaySound ENDP

PlaySoundA PROC
    jmp qword ptr [orig_PlaySoundA]
PlaySoundA ENDP

PlaySoundW PROC
    jmp qword ptr [orig_PlaySoundW]
PlaySoundW ENDP

SendDriverMessage PROC
    jmp qword ptr [orig_SendDriverMessage]
SendDriverMessage ENDP

WOWAppExit PROC
    jmp qword ptr [orig_WOWAppExit]
WOWAppExit ENDP

auxGetDevCapsA PROC
    jmp qword ptr [orig_auxGetDevCapsA]
auxGetDevCapsA ENDP

auxGetDevCapsW PROC
    jmp qword ptr [orig_auxGetDevCapsW]
auxGetDevCapsW ENDP

auxGetNumDevs PROC
    jmp qword ptr [orig_auxGetNumDevs]
auxGetNumDevs ENDP

auxGetVolume PROC
    jmp qword ptr [orig_auxGetVolume]
auxGetVolume ENDP

auxOutMessage PROC
    jmp qword ptr [orig_auxOutMessage]
auxOutMessage ENDP

auxSetVolume PROC
    jmp qword ptr [orig_auxSetVolume]
auxSetVolume ENDP

joyConfigChanged PROC
    jmp qword ptr [orig_joyConfigChanged]
joyConfigChanged ENDP

joyGetDevCapsA PROC
    jmp qword ptr [orig_joyGetDevCapsA]
joyGetDevCapsA ENDP

joyGetDevCapsW PROC
    jmp qword ptr [orig_joyGetDevCapsW]
joyGetDevCapsW ENDP

joyGetNumDevs PROC
    jmp qword ptr [orig_joyGetNumDevs]
joyGetNumDevs ENDP

joyGetPos PROC
    jmp qword ptr [orig_joyGetPos]
joyGetPos ENDP

joyGetPosEx PROC
    jmp qword ptr [orig_joyGetPosEx]
joyGetPosEx ENDP

joyGetThreshold PROC
    jmp qword ptr [orig_joyGetThreshold]
joyGetThreshold ENDP

joyReleaseCapture PROC
    jmp qword ptr [orig_joyReleaseCapture]
joyReleaseCapture ENDP

joySetCapture PROC
    jmp qword ptr [orig_joySetCapture]
joySetCapture ENDP

joySetThreshold PROC
    jmp qword ptr [orig_joySetThreshold]
joySetThreshold ENDP

mciDriverNotify PROC
    jmp qword ptr [orig_mciDriverNotify]
mciDriverNotify ENDP

mciDriverYield PROC
    jmp qword ptr [orig_mciDriverYield]
mciDriverYield ENDP

mciExecute PROC
    jmp qword ptr [orig_mciExecute]
mciExecute ENDP

mciFreeCommandResource PROC
    jmp qword ptr [orig_mciFreeCommandResource]
mciFreeCommandResource ENDP

mciGetCreatorTask PROC
    jmp qword ptr [orig_mciGetCreatorTask]
mciGetCreatorTask ENDP

mciGetDeviceIDA PROC
    jmp qword ptr [orig_mciGetDeviceIDA]
mciGetDeviceIDA ENDP

mciGetDeviceIDFromElementIDA PROC
    jmp qword ptr [orig_mciGetDeviceIDFromElementIDA]
mciGetDeviceIDFromElementIDA ENDP

mciGetDeviceIDFromElementIDW PROC
    jmp qword ptr [orig_mciGetDeviceIDFromElementIDW]
mciGetDeviceIDFromElementIDW ENDP

mciGetDeviceIDW PROC
    jmp qword ptr [orig_mciGetDeviceIDW]
mciGetDeviceIDW ENDP

mciGetDriverData PROC
    jmp qword ptr [orig_mciGetDriverData]
mciGetDriverData ENDP

mciGetErrorStringA PROC
    jmp qword ptr [orig_mciGetErrorStringA]
mciGetErrorStringA ENDP

mciGetErrorStringW PROC
    jmp qword ptr [orig_mciGetErrorStringW]
mciGetErrorStringW ENDP

mciGetYieldProc PROC
    jmp qword ptr [orig_mciGetYieldProc]
mciGetYieldProc ENDP

mciLoadCommandResource PROC
    jmp qword ptr [orig_mciLoadCommandResource]
mciLoadCommandResource ENDP

mciSendCommandA PROC
    jmp qword ptr [orig_mciSendCommandA]
mciSendCommandA ENDP

mciSendCommandW PROC
    jmp qword ptr [orig_mciSendCommandW]
mciSendCommandW ENDP

mciSendStringA PROC
    jmp qword ptr [orig_mciSendStringA]
mciSendStringA ENDP

mciSendStringW PROC
    jmp qword ptr [orig_mciSendStringW]
mciSendStringW ENDP

mciSetDriverData PROC
    jmp qword ptr [orig_mciSetDriverData]
mciSetDriverData ENDP

mciSetYieldProc PROC
    jmp qword ptr [orig_mciSetYieldProc]
mciSetYieldProc ENDP

midiConnect PROC
    jmp qword ptr [orig_midiConnect]
midiConnect ENDP

midiDisconnect PROC
    jmp qword ptr [orig_midiDisconnect]
midiDisconnect ENDP

midiInAddBuffer PROC
    jmp qword ptr [orig_midiInAddBuffer]
midiInAddBuffer ENDP

midiInClose PROC
    jmp qword ptr [orig_midiInClose]
midiInClose ENDP

midiInGetDevCapsA PROC
    jmp qword ptr [orig_midiInGetDevCapsA]
midiInGetDevCapsA ENDP

midiInGetDevCapsW PROC
    jmp qword ptr [orig_midiInGetDevCapsW]
midiInGetDevCapsW ENDP

midiInGetErrorTextA PROC
    jmp qword ptr [orig_midiInGetErrorTextA]
midiInGetErrorTextA ENDP

midiInGetErrorTextW PROC
    jmp qword ptr [orig_midiInGetErrorTextW]
midiInGetErrorTextW ENDP

midiInGetID PROC
    jmp qword ptr [orig_midiInGetID]
midiInGetID ENDP

midiInGetNumDevs PROC
    jmp qword ptr [orig_midiInGetNumDevs]
midiInGetNumDevs ENDP

midiInMessage PROC
    jmp qword ptr [orig_midiInMessage]
midiInMessage ENDP

midiInOpen PROC
    jmp qword ptr [orig_midiInOpen]
midiInOpen ENDP

midiInPrepareHeader PROC
    jmp qword ptr [orig_midiInPrepareHeader]
midiInPrepareHeader ENDP

midiInReset PROC
    jmp qword ptr [orig_midiInReset]
midiInReset ENDP

midiInStart PROC
    jmp qword ptr [orig_midiInStart]
midiInStart ENDP

midiInStop PROC
    jmp qword ptr [orig_midiInStop]
midiInStop ENDP

midiInUnprepareHeader PROC
    jmp qword ptr [orig_midiInUnprepareHeader]
midiInUnprepareHeader ENDP

midiOutCacheDrumPatches PROC
    jmp qword ptr [orig_midiOutCacheDrumPatches]
midiOutCacheDrumPatches ENDP

midiOutCachePatches PROC
    jmp qword ptr [orig_midiOutCachePatches]
midiOutCachePatches ENDP

midiOutClose PROC
    jmp qword ptr [orig_midiOutClose]
midiOutClose ENDP

midiOutGetDevCapsA PROC
    jmp qword ptr [orig_midiOutGetDevCapsA]
midiOutGetDevCapsA ENDP

midiOutGetDevCapsW PROC
    jmp qword ptr [orig_midiOutGetDevCapsW]
midiOutGetDevCapsW ENDP

midiOutGetErrorTextA PROC
    jmp qword ptr [orig_midiOutGetErrorTextA]
midiOutGetErrorTextA ENDP

midiOutGetErrorTextW PROC
    jmp qword ptr [orig_midiOutGetErrorTextW]
midiOutGetErrorTextW ENDP

midiOutGetID PROC
    jmp qword ptr [orig_midiOutGetID]
midiOutGetID ENDP

midiOutGetNumDevs PROC
    jmp qword ptr [orig_midiOutGetNumDevs]
midiOutGetNumDevs ENDP

midiOutGetVolume PROC
    jmp qword ptr [orig_midiOutGetVolume]
midiOutGetVolume ENDP

midiOutLongMsg PROC
    jmp qword ptr [orig_midiOutLongMsg]
midiOutLongMsg ENDP

midiOutMessage PROC
    jmp qword ptr [orig_midiOutMessage]
midiOutMessage ENDP

midiOutOpen PROC
    jmp qword ptr [orig_midiOutOpen]
midiOutOpen ENDP

midiOutPrepareHeader PROC
    jmp qword ptr [orig_midiOutPrepareHeader]
midiOutPrepareHeader ENDP

midiOutReset PROC
    jmp qword ptr [orig_midiOutReset]
midiOutReset ENDP

midiOutSetVolume PROC
    jmp qword ptr [orig_midiOutSetVolume]
midiOutSetVolume ENDP

midiOutShortMsg PROC
    jmp qword ptr [orig_midiOutShortMsg]
midiOutShortMsg ENDP

midiOutUnprepareHeader PROC
    jmp qword ptr [orig_midiOutUnprepareHeader]
midiOutUnprepareHeader ENDP

midiStreamClose PROC
    jmp qword ptr [orig_midiStreamClose]
midiStreamClose ENDP

midiStreamOpen PROC
    jmp qword ptr [orig_midiStreamOpen]
midiStreamOpen ENDP

midiStreamOut PROC
    jmp qword ptr [orig_midiStreamOut]
midiStreamOut ENDP

midiStreamPause PROC
    jmp qword ptr [orig_midiStreamPause]
midiStreamPause ENDP

midiStreamPosition PROC
    jmp qword ptr [orig_midiStreamPosition]
midiStreamPosition ENDP

midiStreamProperty PROC
    jmp qword ptr [orig_midiStreamProperty]
midiStreamProperty ENDP

midiStreamRestart PROC
    jmp qword ptr [orig_midiStreamRestart]
midiStreamRestart ENDP

midiStreamStop PROC
    jmp qword ptr [orig_midiStreamStop]
midiStreamStop ENDP

mixerClose PROC
    jmp qword ptr [orig_mixerClose]
mixerClose ENDP

mixerGetControlDetailsA PROC
    jmp qword ptr [orig_mixerGetControlDetailsA]
mixerGetControlDetailsA ENDP

mixerGetControlDetailsW PROC
    jmp qword ptr [orig_mixerGetControlDetailsW]
mixerGetControlDetailsW ENDP

mixerGetDevCapsA PROC
    jmp qword ptr [orig_mixerGetDevCapsA]
mixerGetDevCapsA ENDP

mixerGetDevCapsW PROC
    jmp qword ptr [orig_mixerGetDevCapsW]
mixerGetDevCapsW ENDP

mixerGetID PROC
    jmp qword ptr [orig_mixerGetID]
mixerGetID ENDP

mixerGetLineControlsA PROC
    jmp qword ptr [orig_mixerGetLineControlsA]
mixerGetLineControlsA ENDP

mixerGetLineControlsW PROC
    jmp qword ptr [orig_mixerGetLineControlsW]
mixerGetLineControlsW ENDP

mixerGetLineInfoA PROC
    jmp qword ptr [orig_mixerGetLineInfoA]
mixerGetLineInfoA ENDP

mixerGetLineInfoW PROC
    jmp qword ptr [orig_mixerGetLineInfoW]
mixerGetLineInfoW ENDP

mixerGetNumDevs PROC
    jmp qword ptr [orig_mixerGetNumDevs]
mixerGetNumDevs ENDP

mixerMessage PROC
    jmp qword ptr [orig_mixerMessage]
mixerMessage ENDP

mixerOpen PROC
    jmp qword ptr [orig_mixerOpen]
mixerOpen ENDP

mixerSetControlDetails PROC
    jmp qword ptr [orig_mixerSetControlDetails]
mixerSetControlDetails ENDP

mmDrvInstall PROC
    jmp qword ptr [orig_mmDrvInstall]
mmDrvInstall ENDP

mmGetCurrentTask PROC
    jmp qword ptr [orig_mmGetCurrentTask]
mmGetCurrentTask ENDP

mmTaskBlock PROC
    jmp qword ptr [orig_mmTaskBlock]
mmTaskBlock ENDP

mmTaskCreate PROC
    jmp qword ptr [orig_mmTaskCreate]
mmTaskCreate ENDP

mmTaskSignal PROC
    jmp qword ptr [orig_mmTaskSignal]
mmTaskSignal ENDP

mmTaskYield PROC
    jmp qword ptr [orig_mmTaskYield]
mmTaskYield ENDP

mmioAdvance PROC
    jmp qword ptr [orig_mmioAdvance]
mmioAdvance ENDP

mmioAscend PROC
    jmp qword ptr [orig_mmioAscend]
mmioAscend ENDP

mmioClose PROC
    jmp qword ptr [orig_mmioClose]
mmioClose ENDP

mmioCreateChunk PROC
    jmp qword ptr [orig_mmioCreateChunk]
mmioCreateChunk ENDP

mmioDescend PROC
    jmp qword ptr [orig_mmioDescend]
mmioDescend ENDP

mmioFlush PROC
    jmp qword ptr [orig_mmioFlush]
mmioFlush ENDP

mmioGetInfo PROC
    jmp qword ptr [orig_mmioGetInfo]
mmioGetInfo ENDP

mmioInstallIOProcA PROC
    jmp qword ptr [orig_mmioInstallIOProcA]
mmioInstallIOProcA ENDP

mmioInstallIOProcW PROC
    jmp qword ptr [orig_mmioInstallIOProcW]
mmioInstallIOProcW ENDP

mmioOpenA PROC
    jmp qword ptr [orig_mmioOpenA]
mmioOpenA ENDP

mmioOpenW PROC
    jmp qword ptr [orig_mmioOpenW]
mmioOpenW ENDP

mmioRead PROC
    jmp qword ptr [orig_mmioRead]
mmioRead ENDP

mmioRenameA PROC
    jmp qword ptr [orig_mmioRenameA]
mmioRenameA ENDP

mmioRenameW PROC
    jmp qword ptr [orig_mmioRenameW]
mmioRenameW ENDP

mmioSeek PROC
    jmp qword ptr [orig_mmioSeek]
mmioSeek ENDP

mmioSendMessage PROC
    jmp qword ptr [orig_mmioSendMessage]
mmioSendMessage ENDP

mmioSetBuffer PROC
    jmp qword ptr [orig_mmioSetBuffer]
mmioSetBuffer ENDP

mmioSetInfo PROC
    jmp qword ptr [orig_mmioSetInfo]
mmioSetInfo ENDP

mmioStringToFOURCCA PROC
    jmp qword ptr [orig_mmioStringToFOURCCA]
mmioStringToFOURCCA ENDP

mmioStringToFOURCCW PROC
    jmp qword ptr [orig_mmioStringToFOURCCW]
mmioStringToFOURCCW ENDP

mmioWrite PROC
    jmp qword ptr [orig_mmioWrite]
mmioWrite ENDP

mmsystemGetVersion PROC
    jmp qword ptr [orig_mmsystemGetVersion]
mmsystemGetVersion ENDP

sndPlaySoundA PROC
    jmp qword ptr [orig_sndPlaySoundA]
sndPlaySoundA ENDP

sndPlaySoundW PROC
    jmp qword ptr [orig_sndPlaySoundW]
sndPlaySoundW ENDP

timeBeginPeriod PROC
    jmp qword ptr [orig_timeBeginPeriod]
timeBeginPeriod ENDP

timeEndPeriod PROC
    jmp qword ptr [orig_timeEndPeriod]
timeEndPeriod ENDP

timeGetDevCaps PROC
    jmp qword ptr [orig_timeGetDevCaps]
timeGetDevCaps ENDP

timeGetSystemTime PROC
    jmp qword ptr [orig_timeGetSystemTime]
timeGetSystemTime ENDP

timeGetTime PROC
    jmp qword ptr [orig_timeGetTime]
timeGetTime ENDP

timeKillEvent PROC
    jmp qword ptr [orig_timeKillEvent]
timeKillEvent ENDP

timeSetEvent PROC
    jmp qword ptr [orig_timeSetEvent]
timeSetEvent ENDP

waveInAddBuffer PROC
    jmp qword ptr [orig_waveInAddBuffer]
waveInAddBuffer ENDP

waveInClose PROC
    jmp qword ptr [orig_waveInClose]
waveInClose ENDP

waveInGetDevCapsA PROC
    jmp qword ptr [orig_waveInGetDevCapsA]
waveInGetDevCapsA ENDP

waveInGetDevCapsW PROC
    jmp qword ptr [orig_waveInGetDevCapsW]
waveInGetDevCapsW ENDP

waveInGetErrorTextA PROC
    jmp qword ptr [orig_waveInGetErrorTextA]
waveInGetErrorTextA ENDP

waveInGetErrorTextW PROC
    jmp qword ptr [orig_waveInGetErrorTextW]
waveInGetErrorTextW ENDP

waveInGetID PROC
    jmp qword ptr [orig_waveInGetID]
waveInGetID ENDP

waveInGetNumDevs PROC
    jmp qword ptr [orig_waveInGetNumDevs]
waveInGetNumDevs ENDP

waveInGetPosition PROC
    jmp qword ptr [orig_waveInGetPosition]
waveInGetPosition ENDP

waveInMessage PROC
    jmp qword ptr [orig_waveInMessage]
waveInMessage ENDP

waveInOpen PROC
    jmp qword ptr [orig_waveInOpen]
waveInOpen ENDP

waveInPrepareHeader PROC
    jmp qword ptr [orig_waveInPrepareHeader]
waveInPrepareHeader ENDP

waveInReset PROC
    jmp qword ptr [orig_waveInReset]
waveInReset ENDP

waveInStart PROC
    jmp qword ptr [orig_waveInStart]
waveInStart ENDP

waveInStop PROC
    jmp qword ptr [orig_waveInStop]
waveInStop ENDP

waveInUnprepareHeader PROC
    jmp qword ptr [orig_waveInUnprepareHeader]
waveInUnprepareHeader ENDP

waveOutBreakLoop PROC
    jmp qword ptr [orig_waveOutBreakLoop]
waveOutBreakLoop ENDP

waveOutClose PROC
    jmp qword ptr [orig_waveOutClose]
waveOutClose ENDP

waveOutGetDevCapsA PROC
    jmp qword ptr [orig_waveOutGetDevCapsA]
waveOutGetDevCapsA ENDP

waveOutGetDevCapsW PROC
    jmp qword ptr [orig_waveOutGetDevCapsW]
waveOutGetDevCapsW ENDP

waveOutGetErrorTextA PROC
    jmp qword ptr [orig_waveOutGetErrorTextA]
waveOutGetErrorTextA ENDP

waveOutGetErrorTextW PROC
    jmp qword ptr [orig_waveOutGetErrorTextW]
waveOutGetErrorTextW ENDP

waveOutGetID PROC
    jmp qword ptr [orig_waveOutGetID]
waveOutGetID ENDP

waveOutGetNumDevs PROC
    jmp qword ptr [orig_waveOutGetNumDevs]
waveOutGetNumDevs ENDP

waveOutGetPitch PROC
    jmp qword ptr [orig_waveOutGetPitch]
waveOutGetPitch ENDP

waveOutGetPlaybackRate PROC
    jmp qword ptr [orig_waveOutGetPlaybackRate]
waveOutGetPlaybackRate ENDP

waveOutGetPosition PROC
    jmp qword ptr [orig_waveOutGetPosition]
waveOutGetPosition ENDP

waveOutGetVolume PROC
    jmp qword ptr [orig_waveOutGetVolume]
waveOutGetVolume ENDP

waveOutMessage PROC
    jmp qword ptr [orig_waveOutMessage]
waveOutMessage ENDP

waveOutOpen PROC
    jmp qword ptr [orig_waveOutOpen]
waveOutOpen ENDP

waveOutPause PROC
    jmp qword ptr [orig_waveOutPause]
waveOutPause ENDP

waveOutPrepareHeader PROC
    jmp qword ptr [orig_waveOutPrepareHeader]
waveOutPrepareHeader ENDP

waveOutReset PROC
    jmp qword ptr [orig_waveOutReset]
waveOutReset ENDP

waveOutRestart PROC
    jmp qword ptr [orig_waveOutRestart]
waveOutRestart ENDP

waveOutSetPitch PROC
    jmp qword ptr [orig_waveOutSetPitch]
waveOutSetPitch ENDP

waveOutSetPlaybackRate PROC
    jmp qword ptr [orig_waveOutSetPlaybackRate]
waveOutSetPlaybackRate ENDP

waveOutSetVolume PROC
    jmp qword ptr [orig_waveOutSetVolume]
waveOutSetVolume ENDP

waveOutUnprepareHeader PROC
    jmp qword ptr [orig_waveOutUnprepareHeader]
waveOutUnprepareHeader ENDP

waveOutWrite PROC
    jmp qword ptr [orig_waveOutWrite]
waveOutWrite ENDP


END

