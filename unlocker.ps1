<#
.SYNOPSIS
    Minecraft Bedrock Unlocker compatibility bootstrap.

.DESCRIPTION
    Loads the maintained unlocker core, applies runtime-state compatibility,
    and adds automatic official-install diagnostics before user actions.
#>

param(
    [string]$ResourceDir,
    [string]$MinecraftPath
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Get-MbuUtf8Text {
    param([Parameter(Mandatory = $true)][byte[]]$Bytes)

    $utf8 = New-Object System.Text.UTF8Encoding -ArgumentList $false, $true
    $text = $utf8.GetString($Bytes)
    return $text.TrimStart([char]0xFEFF, [char]0x200B, [char]0x200C, [char]0x200D)
}

function Get-MbuCoreContent {
    if ($ResourceDir) {
        $embeddedPath = Join-Path $ResourceDir 'unlocker.ps1'
        if (Test-Path -LiteralPath $embeddedPath) {
            try {
                $embedded = Get-Item -LiteralPath $embeddedPath -Force -ErrorAction Stop
                if ($embedded.Length -gt 100000) {
                    return Get-MbuUtf8Text -Bytes ([System.IO.File]::ReadAllBytes($embeddedPath))
                }
            } catch { }
        }
    }

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    try {
        [Net.ServicePointManager]::SecurityProtocol =
            [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls13
    } catch { }

    $headers = @{
        'Cache-Control' = 'no-cache, no-store, max-age=0'
        'Pragma'        = 'no-cache'
        'Expires'       = '0'
        'User-Agent'    = 'MinecraftBedrockUnlocker/compat'
    }

    $urls = @(
        'https://raw.githubusercontent.com/CoelhoFZ/MinecraftBedrockUnlocker/main/runtime/unlocker-core.ps1',
        'https://github.com/CoelhoFZ/MinecraftBedrockUnlocker/releases/latest/download/unlocker.ps1'
    )

    $errors = New-Object System.Collections.Generic.List[string]
    foreach ($url in $urls) {
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            $client = $null
            try {
                $client = New-Object System.Net.WebClient
                foreach ($header in $headers.GetEnumerator()) {
                    $client.Headers[$header.Key] = [string]$header.Value
                }

                $separator = if ($url.Contains('?')) { '&' } else { '?' }
                $downloadUrl = '{0}{1}cb={2}' -f $url, $separator, [guid]::NewGuid().ToString('N')
                $content = Get-MbuUtf8Text -Bytes ($client.DownloadData($downloadUrl))

                if ([string]::IsNullOrWhiteSpace($content) -or
                    $content -notmatch 'Minecraft Bedrock Unlocker' -or
                    $content -notmatch '(?m)^\s*function\s+Start-MainLoop\b') {
                    throw 'Downloaded content is not the expected unlocker core.'
                }

                return $content
            } catch {
                $errors.Add("$url attempt $attempt => $($_.Exception.Message)") | Out-Null
                Start-Sleep -Milliseconds (250 * $attempt)
            } finally {
                if ($client) { $client.Dispose() }
            }
        }
    }

    throw "Unable to load unlocker core. $($errors -join ' | ')"
}

function Set-MbuRuntimeStateCompatibility {
    param([Parameter(Mandatory = $true)][string]$Content)

    $text = $Content.Replace("`r`n", "`n")

    $oldProtectedFiles = '    $files = @("winmm.dll", (Get-DiskName -SourceName "OnlineFix64.dll"), "dlllist.txt", "OnlineFix.ini")'
    $newProtectedFiles = @'
    $files = @("winmm.dll", (Get-DiskName -SourceName "OnlineFix64.dll"), "dlllist.txt")

    # OnlineFix.ini stores runtime state. Keep it writable so first-run state
    # and other settings can be persisted normally.
    $iniPath = Join-Path $ContentPath "OnlineFix.ini"
    if (Test-Path $iniPath) {
        try {
            $iniFile = Get-Item $iniPath -Force -ErrorAction Stop
            $iniFile.Attributes = [System.IO.FileAttributes]::Normal
        } catch {
            try { $null = cmd /c "attrib -R -S -H `"$iniPath`"" 2>$null } catch { }
        }
    }
'@

    if ($text.Contains($oldProtectedFiles)) {
        $text = $text.Replace($oldProtectedFiles, $newProtectedFiles.TrimEnd())
    } elseif ($text -notmatch 'OnlineFix\.ini stores runtime state') {
        throw 'The expected installed-file protection block was not found.'
    }

    # Keep OnlineFix.ini writable and out of the encrypted persistence
    # manifest, so first-run state is not rolled back at logon. The core has
    # changed indentation over time, so use a narrow regex instead of an
    # indentation-sensitive literal replacement.
    if ($text -notmatch 'runtime state is never rolled back at logon') {
        $backupPattern = '(?ms)(?<indent>^[ \t]*)# Save encrypted copies of each file\r?\n(?<indent2>[ \t]*)\$manifest = @\(\)\r?\n(?<indent3>[ \t]*)foreach \(\$file in \$Script:OnlineFixFiles\) \{\r?\n(?<indent4>[ \t]*)\$diskName = Get-DiskName -SourceName \$file\.Name'
        $backupMatch = [regex]::Match($text, $backupPattern)
        if (-not $backupMatch.Success) {
            throw 'The expected persistence backup block was not found.'
        }
        $indent = $backupMatch.Groups['indent'].Value
        $indent2 = $backupMatch.Groups['indent2'].Value
        $indent3 = $backupMatch.Groups['indent3'].Value
        $indent4 = $backupMatch.Groups['indent4'].Value
        $replacement = @(
            "$indent# Save encrypted copies of static runtime files only. OnlineFix.ini is"
            "$indent# intentionally excluded so runtime state is never rolled back at logon."
            "${indent2}`$manifest = @()"
            "${indent3}foreach (`$file in `$Script:OnlineFixFiles) {"
            "${indent4}    if (`$file.Name -eq `"OnlineFix.ini`") { continue }"
            "${indent4}    `$diskName = Get-DiskName -SourceName `$file.Name"
        ) -join "`n"
        $text = $text.Substring(0, $backupMatch.Index) + $replacement + $text.Substring($backupMatch.Index + $backupMatch.Length)
    }

    return $text
}

function Set-MbuAutomaticDiagnostics {
    param([Parameter(Mandatory = $true)][string]$Content)

    $text = $Content.Replace("`r`n", "`n")

    # Some hosts (including redirected/non-interactive PowerShell) throw from
    # Clear-Host because the underlying console does not support cursor moves.
    # Guard the exact core calls so the installer can continue and show output.
    $text = [regex]::Replace($text, '(?m)^(\s*)Clear-Host\s*$', '$1try { Clear-Host -ErrorAction Stop } catch { }')

    $mainMarker = @'
# ============================================================================
# Main Loop
# ============================================================================
'@
    $mainMarker = $mainMarker.Replace("`r`n", "`n")

    $upgradeBlock = @'
function Get-MbuCompatText {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $false)][object[]]$Args
    )

    $translations = @{
        en = @{
            health_title = 'AUTOMATIC MINECRAFT CHECK'; healthy = 'The official Minecraft installation is ready.'
            reason = 'Reason: {0}'; checked = 'Checked file/location: {0}'; solution = 'Solution: {0}'
            guidance = 'Guidance: {0}'; warning = '{0}'; service_missing = 'The {0} service is not installed.'
            service_stopped = 'The {0} service is stopped.'; service_started = 'The {0} service was started automatically.'
            multi_install = 'More than one registered Minecraft installation was found.'
            multi_install_solution = 'Remove old installations through the Xbox app to avoid using the wrong version.'
            no_game = 'Minecraft for Windows was not found.'; no_game_solution = 'Install Minecraft for Windows through the Xbox app, then run the script again.'
            broken_path = 'Windows points to a Minecraft folder that no longer exists.'; broken_path_solution = 'Open the Xbox app, remove the broken installation entry, and install the game again.'
            uwp = 'The Microsoft Store/UWP version was found and is not compatible.'; uwp_solution = 'Uninstall this version and install Minecraft for Windows through the Xbox app.'
            exe_missing = 'The main Minecraft.Windows.exe file is missing.'; exe_missing_solution = 'Use Verify and repair in the Xbox app, or reinstall the game.'
            exe_empty = 'Minecraft.Windows.exe exists but is empty.'; exe_empty_solution = 'Use Verify and repair in the Xbox app or reinstall the game.'
            exe_inspect = 'The main Minecraft file could not be inspected by the script.'; exe_inspect_solution = 'This check does not block installation. Repair the game only if it actually fails to start.'
            manifest_missing = 'No main game manifest was found in the expected locations.'; manifest_missing_solution = 'Use Verify and repair in the Xbox app if the game does not open.'
            manifest_invalid = 'The main game manifest is empty, unreadable, or contains invalid XML.'; manifest_invalid_solution = 'Use Verify and repair in the Xbox app or reinstall the game.'
            no_write = 'The Minecraft folder is not writable.'; no_write_solution = 'Run the script as administrator, or repair the installation through the Xbox app.'
            service_solution = 'Open Windows Settings > Apps > Gaming Services > Advanced options and choose Repair, then restart the PC.'
            greeting_morning = 'Good morning'; greeting_afternoon = 'Good afternoon'; greeting_evening = 'Good evening'
            greeting_unlocked = 'Hello, {0}. Minecraft is already unlocked! To remove the bypass, press [1] and Enter.'
            greeting_locked = 'Hello, {0}! Minecraft is not unlocked yet. To unlock it, press [1] and Enter.'
            menu_restore = '[1] Restore original (return to Trial)'; menu_partial = 'An incomplete installation was detected.'
            menu_repair = '[1] Repair/reinstall automatically'; menu_cleanup = '[2] Restore original and remove incomplete files'; menu_install = '[1] Install'; menu_exit = '[0] Exit'
            final_title = 'AUTOMATIC FINAL CHECK'; final_valid = 'All files installed by the script are present and valid.'; final_trial = 'Open Minecraft and confirm that the Trial screen is gone.'
            final_incomplete = 'The installation is incomplete.'; missing_file = 'Missing file: {0}'; invalid_file = 'Invalid or corrupted file: {0}'; final_solution = 'Run the installation again. If a file disappears, check your antivirus history.'
            restore_title = 'RESTORE CHECK'; restore_success = 'Original state restored: no script files remain in the game folder.'; restore_failed = 'Restore could not remove every file.'; remaining_file = 'Remaining file: {0}'; restore_solution = 'Restart the PC and run Restore original again as administrator.'
            continue = 'Press ENTER to continue'; install_blocked = 'Installation was stopped to avoid modifying an incomplete or corrupted Minecraft installation.'; no_action = 'No action available for option 1.'; no_restore = 'No script installation was detected to restore.'
        }
        zh = @{
            health_title = 'Minecraft ?芸璉??; healthy = '摰 Minecraft 摰?撌脣?憭停蝏芥?; reason = '??嚗0}'; checked = '璉?亦?雿蔭嚗0}'; solution = '閫??寞?嚗0}'; guidance = '撱箄悅嚗0}'; warning = '{0}'; service_missing = '?芸?鋆?{0} ???; service_stopped = '{0} ?撌脣?甇Ｕ?; service_started = '{0} ?撌脰?典?具?; multi_install = '?憭葵撌脫釣?? Minecraft 摰???; multi_install_solution = '?? Xbox 摨??批?鋆??踹?雿輻?秤???; no_game = '?芣??Minecraft for Windows??; no_game_solution = '?? Xbox 摨摰? Minecraft for Windows嚗???啗?銵??研?; broken_path = 'Windows ????Minecraft ?辣憭孵歇銝??具?; broken_path_solution = '?? Xbox 摨嚗??斗???摰??∠撟園??啣?鋆虜??; uwp = '? Microsoft Store/UWP ?嚗砲?銝摰嫘?; uwp_solution = '?貉蝸甇斤??穿?撟園? Xbox 摨摰? Minecraft for Windows??; exe_missing = '蝻箏?銝餉???Minecraft.Windows.exe ?辣??; exe_missing_solution = '??Xbox 摨銝凋蝙?兩?霂?靽桀??????啣?鋆虜??; exe_empty = 'Minecraft.Windows.exe 摮雿蛹蝛箝?; exe_empty_solution = '??Xbox 摨銝凋蝙?兩?霂?靽桀????摰?皜豢???; exe_inspect = '???璉??Minecraft 銝餅?隞嗚?; exe_inspect_solution = '甇斗??乩?隡甇Ｗ?鋆??芣??冽虜??瘜?冽??閬耨憭?; manifest_missing = '?券???蝵格?曉皜豢?銝餅???; manifest_missing_solution = '憒?皜豢?????嚗窈??Xbox 摨銝凋蝙?兩?霂?靽桀???; manifest_invalid = '皜豢?銝餅??蛹蝛箝?瘜粉?? XML ????; manifest_invalid_solution = '??Xbox 摨銝凋蝙?兩?霂?靽桀????摰?皜豢???;             no_write = 'Minecraft ?辣憭嫣??臬???; no_write_solution = '隞亦恣??頨思遢餈??嚗??? Xbox 摨靽桀?摰???; service_solution = '?? Windows 霈曄蔭 > 摨 > Gaming Services > 擃漣?★嚗靽桀?嚗???舐??; greeting_morning = '?拐?憟?; greeting_afternoon = '銝?憟?; greeting_evening = '??憟?; greeting_unlocked = '雿末嚗0}?inecraft 撌脩?閫??嚗?蝘駁蝏?嚗窈??[1] ?嗅??膠??; greeting_locked = '雿末嚗0}嚗inecraft 撠閫????閫??嚗窈??[1] ?嗅??膠??; menu_restore = '[1] 餈????嗆??Ｗ?霂??'; menu_partial = '璉瘚銝??渡?摰???; menu_repair = '[1] ?芸靽桀?/?摰?'; menu_cleanup = '[2] 餈????嗆僎?銝??湔?隞?; menu_install = '[1] 摰?'; menu_exit = '[0] ???; final_title = '?芸?蝏???; final_valid = '?摰?????隞園摮銝???; final_trial = '?? Minecraft嚗＆霈方??函??撌脫?憭晞?; final_incomplete = '摰?銝??氬?; missing_file = '蝻箏??辣嚗0}'; invalid_file = '?辣???歇??嚗0}'; final_solution = '?餈?摰?????隞嗆?憭梧?霂瑟??交?瘥蔓隞嗅??脰扇敶?; restore_title = '餈?璉??; restore_success = '撌脫憭?憪??皜豢??辣憭嫣葉瘝⊥???辣??; restore_failed = '??????隞嗚?; remaining_file = '?拐??辣嚗0}'; restore_solution = '??菔?嚗?誑蝞∠??澈隞賢?甈∟?銵???憪??; continue = '??頧衣誧蝏?; install_blocked = '銝粹?耨?嫣?摰???? Minecraft嚗?鋆歇?迫??; no_action = '?★ 1 瘝⊥??舐????; no_restore = '?芣?瘚?摰?嚗?瘜???
        }
        hi = @{
            health_title = 'Minecraft 鄐詮?鄐菽?鄐擒仆鄐賴中 鄐冗鄐?'; healthy = '鄐之鄐賴?鄐擒什鄐賴? Minecraft 鄐詮?鄐丞冗鄐芹尹鄐?鄐戈?鄐能冗鄐?鄐嫩?鄍?; reason = '鄐冗鄐啤不: {0}'; checked = '鄐冗鄐?鄍 鄐? 鄐?鄐? {0}'; solution = '鄐詮亢鄐擒之鄐擒尹: {0}'; guidance = '鄐詮仆鄐擒允: {0}'; warning = '{0}'; service_missing = '{0} 鄐詮?鄐菽冗 鄐詮?鄐丞冗鄐芹凶鄐?鄐兒允鄍鄐?鄐嫩?鄍?; service_stopped = '{0} 鄐詮?鄐菽冗 鄐眇?鄐?鄐嫩?鄍?; service_started = '{0} 鄐詮?鄐菽冗 鄐云鄐兒?-鄐云 鄐嗣?鄐啤? 鄐? 鄐?鄍?; multi_install = 'Minecraft 鄐? 鄐? 鄐詮? 鄐之鄐賴? 鄐芹?鄐?鄐?鄐?鄐詮?鄐丞冗鄐芹尹鄐擒?鄐?鄐桌凶鄐耜?鄐奶'; multi_install_solution = '鄐仆鄐?鄐詮?鄐詮?鄐什鄐?鄐詮? 鄐眇?鄐兒? 鄐? 鄐耜凶鄐?Xbox 鄐云 鄐詮? 鄐芹?鄐啤冗鄐兒? 鄐詮?鄐丞冗鄐芹尹鄐擒?鄐?鄐嫩?鄐擒?鄐奶'; no_game = 'Minecraft for Windows 鄐兒允鄍鄐?鄐桌凶鄐耜冗鄍?; no_game_solution = 'Xbox 鄐云 鄐詮? Minecraft for Windows 鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍? 鄐什 鄐詮?鄐?鄐啤凶鄐芹?鄐?鄐徇凶鄐?鄐仆鄐擒?鄐奶'; broken_path = 'Windows 鄐凶鄐?Minecraft 鄐徇兮鄍仆鄍丑鄐?鄐? 鄐什 鄐詮?鄐?鄐?鄐什鄐戈冗 鄐嫩? 鄐菽允 鄐桌?鄐?鄐?鄐兒允鄍鄐?鄐嫩?鄍?; broken_path_solution = 'Xbox 鄐云 鄐?鄐耜?鄐? 鄐?鄐? 鄐嫩?鄐?鄐詮?鄐丞冗鄐芹尹鄐?鄐嫩?鄐擒?鄐?鄐什 鄐?鄐?鄐徇凶鄐?鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?鄍?; uwp = 'Microsoft Store/UWP 鄐詮?鄐詮?鄐什鄐?鄐桌凶鄐耜冗, 鄐? 鄐詮?鄐中 鄐兒允鄍鄐?鄐嫩?鄍?; uwp_solution = '鄐元 鄐詮?鄐詮?鄐什鄐?鄐? 鄐嫩?鄐擒?鄐?鄐什 Xbox 鄐云 鄐詮? Minecraft for Windows 鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?鄍?; exe_missing = '鄐桌?鄐?鄐?Minecraft.Windows.exe 鄐徇兮鄐擒?鄐?鄐兒允鄍鄐?鄐桌凶鄐耜?鄍?; exe_missing_solution = 'Xbox 鄐云 鄐桌?鄐?Verify and repair 鄐仆鄐擒?鄐?鄐能冗 鄐?鄐?鄐徇凶鄐?鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?鄍?; exe_empty = 'Minecraft.Windows.exe 鄐桌?鄐?鄐?鄐嫩? 鄐耜?鄐凶鄐?鄐冗鄐耜? 鄐嫩?鄍?; exe_empty_solution = 'Xbox 鄐云 鄐桌?鄐?Verify and repair 鄐仆鄐擒?鄐?鄐能冗 鄐?鄐?鄐徇凶鄐?鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?鄍?; exe_inspect = '鄐詮?鄐?鄐啤凶鄐芹?鄐?Minecraft 鄐? 鄐桌?鄐?鄐?鄐徇兮鄐擒?鄐?鄐? 鄐冗鄐? 鄐兒允鄍鄐?鄐什 鄐詮?鄍鄍?; exe_inspect_solution = '鄐能允 鄐冗鄐? 鄐詮?鄐丞冗鄐芹尹鄐?鄐? 鄐兒允鄍鄐?鄐啤?鄐中鄍; 鄐?鄐?鄐?鄐嗣?鄐啤? 鄐嫩?鄐兒? 鄐芹什 鄐嫩? 鄐桌什鄐桌?鄐桌中 鄐什鄍?鄍?; manifest_missing = '鄐云鄍?鄍仄鄐賴中 鄐詮?鄐丞冗鄐兒?鄐?鄐芹什 鄐?鄐?鄐冗 鄐桌?鄐?鄐?manifest 鄐兒允鄍鄐?鄐桌凶鄐耜冗鄍?; manifest_missing_solution = '鄐?鄐?鄐?鄐?鄐耜? 鄐戈? Xbox 鄐云 鄐桌?鄐?Verify and repair 鄐仆鄐擒?鄐奶'; manifest_invalid = '鄐桌?鄐?鄐?manifest 鄐冗鄐耜?, 鄐云鄐尹鄍鄐?鄐能冗 鄐亢鄐擒尹鄍仁 XML 鄐嫩?鄍?; manifest_invalid_solution = 'Xbox 鄐云 鄐桌?鄐?Verify and repair 鄐仆鄐擒?鄐?鄐能冗 鄐?鄐?鄐徇凶鄐?鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?鄍?;             no_write = 'Minecraft 鄐徇兮鄍仆鄍丑鄐?鄐桌?鄐?鄐耜凶鄐尹鄍?鄐? 鄐尹鄍亢鄐戈凶 鄐兒允鄍鄐?鄐嫩?鄍?; no_write_solution = '鄐詮?鄐?鄐啤凶鄐芹?鄐?鄐? 鄐菽?鄐能今鄐詮?鄐丞冗鄐芹? 鄐? 鄐啤?鄐?鄐桌?鄐?鄐仆鄐擒?鄐?鄐能冗 Xbox 鄐云 鄐詮? 鄐詮?鄐丞冗鄐芹尹鄐?鄐詮?鄐抉冗鄐啤?鄐奶'; service_solution = 'Windows Settings > Apps > Gaming Services > Advanced options 鄐?鄐耜?鄐? Repair 鄐?鄐兒?鄐?鄐什 PC 鄐芹?鄐兒什鄐擒什鄐五 鄐什鄍?鄍?; greeting_morning = '鄐詮?鄐芹?鄐啤五鄐擒中'; greeting_afternoon = '鄐兒亢鄐詮?鄐冗鄐?; greeting_evening = '鄐嗣?鄐?鄐詮?鄐抉?鄐能冗'; greeting_unlocked = '鄐兒亢鄐詮?鄐戈?, {0}鄍?Minecraft 鄐芹允鄐耜? 鄐詮? 鄐尹鄐耜?鄐?鄐嫩?! 鄐嫩?鄐擒尹鄍?鄐? 鄐耜凶鄐?[1] 鄐舟互鄐擒?鄐?鄐什 Enter 鄐什鄍?鄍?; greeting_locked = '鄐兒亢鄐詮?鄐戈?, {0}! Minecraft 鄐五鄍 鄐尹鄐耜?鄐?鄐兒允鄍鄐?鄐嫩?鄍?鄐尹鄐耜?鄐?鄐什鄐兒? 鄐? 鄐耜凶鄐?[1] 鄐舟互鄐擒?鄐?鄐什 Enter 鄐什鄍?鄍?; menu_restore = '[1] 鄐桌?鄐?鄐詮?鄐丞凶鄐戈凶 鄐芹?鄐兒什鄍元鄍丰鄐擒云鄐賴中 鄐什鄍? (鄐?鄐啤冗鄐能仆 鄐芹什 鄐耜?鄐?鄐?'; menu_partial = '鄐云鄍什鄍不 鄐詮?鄐丞冗鄐芹尹鄐?鄐桌凶鄐耜?鄍?; menu_repair = '[1] 鄐云鄐兒?-鄐云 鄐詮?鄐抉冗鄐啤?鄐?鄐徇凶鄐?鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?'; menu_cleanup = '[2] 鄐桌?鄐?鄐詮?鄐丞凶鄐戈凶 鄐芹?鄐兒什鄍元鄍丰鄐擒云鄐賴中 鄐什鄍? 鄐什 鄐之鄍什鄍 鄐徇兮鄐擒?鄐耜?鄐?鄐嫩?鄐擒?鄐?; menu_install = '[1] 鄐詮?鄐丞冗鄐芹凶鄐?鄐什鄍?'; menu_exit = '[0] 鄐眇冗鄐嫩什 鄐兒凶鄐仆鄍?'; final_title = '鄐詮?鄐菽?鄐擒仆鄐賴中 鄐?鄐戈凶鄐?鄐冗鄐?'; final_valid = '鄐詮?鄐?鄐啤凶鄐芹?鄐?鄐? 鄐詮五鄍 鄐詮?鄐丞冗鄐芹凶鄐?鄐徇兮鄐擒?鄐耜?鄐?鄐桌?鄐?鄐?鄐什 鄐桌冗鄐兒?鄐?鄐嫩?鄐奶'; final_trial = 'Minecraft 鄐?鄐耜?鄐?鄐芹?鄐獅?鄐凶 鄐什鄍? 鄐凶 Trial 鄐詮?鄐?鄐啤?鄐?鄐嫩? 鄐? 鄐嫩?鄍?; final_incomplete = '鄐詮?鄐丞冗鄐芹尹鄐?鄐之鄍什鄍 鄐嫩?鄍?; missing_file = '鄐?鄐?鄐徇兮鄐擒?鄐? {0}'; invalid_file = '鄐亢鄐擒尹鄍仁 鄐能冗 鄐舟?鄐獅凶鄐?鄐徇兮鄐擒?鄐? {0}'; final_solution = '鄐詮?鄐丞冗鄐芹尹鄐?鄐徇凶鄐?鄐仆鄐擒?鄐奶 鄐徇兮鄐擒?鄐?鄐冗鄐能互 鄐嫩? 鄐戈? 鄐?鄐?鄐菽冗鄐能什鄐?鄐中鄐賴允鄐擒元 鄐舟?鄐?鄐奶'; restore_title = '鄐芹?鄐兒什鄍元鄍丰鄐擒云鄐兒冗 鄐冗鄐?'; restore_success = '鄐桌?鄐?鄐詮?鄐丞凶鄐戈凶 鄐眇允鄐擒仆: 鄐?鄐?鄐徇兮鄍仆鄍丑鄐?鄐桌?鄐?鄐詮?鄐?鄐啤凶鄐芹?鄐?鄐? 鄐?鄐?鄐徇兮鄐擒?鄐?鄐兒允鄍鄐?鄐嫩?鄍?; restore_failed = '鄐詮五鄍 鄐徇兮鄐擒?鄐耜?鄐?鄐嫩?鄐擒? 鄐兒允鄍鄐?鄐冗 鄐詮?鄍鄐奶'; remaining_file = '鄐眇?鄍 鄐嫩?鄐?鄐徇兮鄐擒?鄐? {0}'; restore_solution = 'PC 鄐芹?鄐兒什鄐擒什鄐五 鄐什鄍? 鄐什 鄐菽?鄐能今鄐詮?鄐丞冗鄐芹? 鄐? 鄐啤?鄐?鄐桌?鄐?Restore original 鄐徇凶鄐?鄐仆鄐擒?鄐奶'; continue = '鄐冗鄐啤? 鄐啤?鄐兒? 鄐? 鄐耜凶鄐?ENTER 鄐舟互鄐擒?鄐?; install_blocked = '鄐云鄍什鄍不 鄐能冗 鄐舟?鄐獅凶鄐?Minecraft 鄐? 鄐眇丹鄐耜尹鄍?鄐詮? 鄐眇?鄐兒? 鄐? 鄐耜凶鄐?鄐詮?鄐丞冗鄐芹尹鄐?鄐啤?鄐?鄐舟? 鄐?鄍?; no_action = '鄐菽凶鄐仆鄍云 1 鄐? 鄐耜凶鄐?鄐?鄐?鄐冗鄐啤?鄐啤今鄐擒? 鄐云鄐耜互鄍之 鄐兒允鄍鄐?鄐嫩?鄍?; no_restore = '鄐芹?鄐兒什鄍元鄍丰鄐擒云鄐賴中 鄐什鄐兒? 鄐? 鄐耜凶鄐?鄐詮?鄐?鄐啤凶鄐芹?鄐?鄐? 鄐詮?鄐丞冗鄐芹尹鄐?鄐兒允鄍鄐?鄐桌凶鄐耜?鄍?
        }
        es = @{
            health_title = 'COMPROBACI?N AUTOM?TICA DE MINECRAFT'; healthy = 'La instalaci籀n oficial de Minecraft est獺 lista.'; reason = 'Motivo: {0}'; checked = 'Ubicaci籀n comprobada: {0}'; solution = 'Soluci籀n: {0}'; guidance = 'Orientaci籀n: {0}'; warning = '{0}'; service_missing = 'El servicio {0} no est獺 instalado.'; service_stopped = 'El servicio {0} est獺 detenido.'; service_started = 'El servicio {0} se inici籀 autom獺ticamente.'; multi_install = 'Se encontr籀 m獺s de una instalaci籀n registrada de Minecraft.'; multi_install_solution = 'Elimina instalaciones antiguas desde la aplicaci籀n Xbox para evitar usar la versi籀n incorrecta.'; no_game = 'No se encontr籀 Minecraft for Windows.'; no_game_solution = 'Instala Minecraft for Windows desde la aplicaci籀n Xbox y ejecuta el script de nuevo.'; broken_path = 'Windows apunta a una carpeta de Minecraft que ya no existe.'; broken_path_solution = 'Abre la aplicaci籀n Xbox, elimina la instalaci籀n da簽ada e instala el juego de nuevo.'; uwp = 'Se encontr籀 la versi籀n Microsoft Store/UWP, que no es compatible.'; uwp_solution = 'Desinstala esta versi籀n e instala Minecraft for Windows desde la aplicaci籀n Xbox.'; exe_missing = 'Falta el archivo principal Minecraft.Windows.exe.'; exe_missing_solution = 'Usa Verificar y reparar en la aplicaci籀n Xbox o reinstala el juego.'; exe_empty = 'Minecraft.Windows.exe existe pero est獺 vac穩o.'; exe_empty_solution = 'Usa Verificar y reparar en la aplicaci籀n Xbox o reinstala el juego.'; exe_inspect = 'El script no pudo inspeccionar el archivo principal de Minecraft.'; exe_inspect_solution = 'Esta comprobaci籀n no bloquea la instalaci籀n; rep獺ralo solo si el juego no inicia.'; manifest_missing = 'No se encontr籀 el manifiesto principal del juego en las ubicaciones esperadas.'; manifest_missing_solution = 'Si el juego no abre, usa Verificar y reparar en la aplicaci籀n Xbox.'; manifest_invalid = 'El manifiesto principal est獺 vac穩o, no se puede leer o contiene XML inv獺lido.'; manifest_invalid_solution = 'Usa Verificar y reparar en la aplicaci籀n Xbox o reinstala el juego.';             no_write = 'La carpeta de Minecraft no permite escritura.'; no_write_solution = 'Ejecuta el script como administrador o repara la instalaci籀n desde la aplicaci籀n Xbox.'; service_solution = 'Abre Configuraci籀n de Windows > Aplicaciones > Gaming Services > Opciones avanzadas, elige Reparar y reinicia el PC.'; greeting_morning = 'Buenos d穩as'; greeting_afternoon = 'Buenas tardes'; greeting_evening = 'Buenas noches'; greeting_unlocked = 'Hola, {0}. 癒Minecraft ya est獺 desbloqueado! Para quitar el bypass, pulsa [1] y Enter.'; greeting_locked = '癒Hola, {0}! Minecraft a繳n no est獺 desbloqueado. Para desbloquearlo, pulsa [1] y Enter.'; menu_restore = '[1] Restaurar original (volver a Trial)'; menu_partial = 'Se detect籀 una instalaci籀n incompleta.'; menu_repair = '[1] Reparar/reinstalar autom獺ticamente'; menu_cleanup = '[2] Restaurar original y eliminar archivos incompletos'; menu_install = '[1] Instalar'; menu_exit = '[0] Salir'; final_title = 'COMPROBACI?N FINAL AUTOM?TICA'; final_valid = 'Todos los archivos instalados por el script est獺n presentes y son v獺lidos.'; final_trial = 'Abre Minecraft y confirma que desapareci籀 la pantalla Trial.'; final_incomplete = 'La instalaci籀n est獺 incompleta.'; missing_file = 'Archivo faltante: {0}'; invalid_file = 'Archivo inv獺lido o da簽ado: {0}'; final_solution = 'Ejecuta de nuevo la instalaci籀n. Si desaparece un archivo, revisa el historial del antivirus.'; restore_title = 'COMPROBACI?N DE RESTAURACI?N'; restore_success = 'Estado original restaurado: no quedan archivos del script en la carpeta del juego.'; restore_failed = 'No se pudieron eliminar todos los archivos.'; remaining_file = 'Archivo restante: {0}'; restore_solution = 'Reinicia el PC y ejecuta Restaurar original como administrador.'; continue = 'Pulsa ENTER para continuar'; install_blocked = 'La instalaci籀n se detuvo para evitar modificar un Minecraft incompleto o da簽ado.'; no_action = 'No hay ninguna acci籀n disponible para la opci籀n 1.'; no_restore = 'No se detect籀 una instalaci籀n del script para restaurar.'
        }
        fr = @{
            health_title = 'V?RIFICATION AUTOMATIQUE DE MINECRAFT'; healthy = 'Linstallation officielle de Minecraft est pr礙te.'; reason = 'Motif : {0}'; checked = 'Emplacement v矇rifi矇 : {0}'; solution = 'Solution : {0}'; guidance = 'Conseil : {0}'; warning = '{0}'; service_missing = 'Le service {0} nest pas install矇.'; service_stopped = 'Le service {0} est arr礙t矇.'; service_started = 'Le service {0} a 矇t矇 d矇marr矇 automatiquement.'; multi_install = 'Plusieurs installations enregistr矇es de Minecraft ont 矇t矇 trouv矇es.'; multi_install_solution = 'Supprimez les anciennes installations via lapplication Xbox pour 矇viter la mauvaise version.'; no_game = 'Minecraft for Windows est introuvable.'; no_game_solution = 'Installez Minecraft for Windows via lapplication Xbox, puis relancez le script.'; broken_path = 'Windows pointe vers un dossier Minecraft qui nexiste plus.'; broken_path_solution = 'Ouvrez lapplication Xbox, supprimez linstallation endommag矇e et r矇installez le jeu.'; uwp = 'La version Microsoft Store/UWP a 矇t矇 trouv矇e et nest pas compatible.'; uwp_solution = 'D矇sinstallez cette version et installez Minecraft for Windows via lapplication Xbox.'; exe_missing = 'Le fichier principal Minecraft.Windows.exe est manquant.'; exe_missing_solution = 'Utilisez V矇rifier et r矇parer dans lapplication Xbox ou r矇installez le jeu.'; exe_empty = 'Minecraft.Windows.exe existe mais est vide.'; exe_empty_solution = 'Utilisez V矇rifier et r矇parer dans lapplication Xbox ou r矇installez le jeu.'; exe_inspect = 'Le script na pas pu inspecter le fichier principal de Minecraft.'; exe_inspect_solution = 'Cette v矇rification ne bloque pas linstallation ; r矇parez seulement si le jeu ne d矇marre pas.'; manifest_missing = 'Aucun manifeste principal du jeu na 矇t矇 trouv矇 aux emplacements attendus.'; manifest_missing_solution = 'Si le jeu ne souvre pas, utilisez V矇rifier et r矇parer dans lapplication Xbox.'; manifest_invalid = 'Le manifeste principal est vide, illisible ou contient un XML invalide.'; manifest_invalid_solution = 'Utilisez V矇rifier et r矇parer dans lapplication Xbox ou r矇installez le jeu.';             no_write = 'Le dossier Minecraft nest pas accessible en 矇criture.'; no_write_solution = 'Ex矇cutez le script en tant quadministrateur ou r矇parez linstallation via lapplication Xbox.'; service_solution = 'Ouvrez Param癡tres Windows > Applications > Gaming Services > Options avanc矇es, choisissez R矇parer puis red矇marrez le PC.'; greeting_morning = 'Bonjour'; greeting_afternoon = 'Bon apr癡s-midi'; greeting_evening = 'Bonsoir'; greeting_unlocked = 'Bonjour, {0}. Minecraft est d矇j? d矇verrouill矇 ! Pour supprimer le bypass, appuyez sur [1] puis Entr矇e.'; greeting_locked = 'Bonjour, {0} ! Minecraft nest pas encore d矇verrouill矇. Pour le d矇verrouiller, appuyez sur [1] puis Entr矇e.'; menu_restore = '[1] Restaurer loriginal (revenir ? Trial)'; menu_partial = 'Une installation incompl癡te a 矇t矇 d矇tect矇e.'; menu_repair = '[1] R矇parer/r矇installer automatiquement'; menu_cleanup = '[2] Restaurer loriginal et supprimer les fichiers incomplets'; menu_install = '[1] Installer'; menu_exit = '[0] Quitter'; final_title = 'V?RIFICATION FINALE AUTOMATIQUE'; final_valid = 'Tous les fichiers install矇s par le script sont pr矇sents et valides.'; final_trial = 'Ouvrez Minecraft et confirmez que l矇cran Trial a disparu.'; final_incomplete = 'Linstallation est incompl癡te.'; missing_file = 'Fichier manquant : {0}'; invalid_file = 'Fichier invalide ou corrompu : {0}'; final_solution = 'Relancez linstallation. Si un fichier dispara簾t, consultez lhistorique de lantivirus.'; restore_title = 'V?RIFICATION DE LA RESTAURATION'; restore_success = '?tat original restaur矇 : aucun fichier du script ne reste dans le dossier du jeu.'; restore_failed = 'Impossible de supprimer tous les fichiers.'; remaining_file = 'Fichier restant : {0}'; restore_solution = 'Red矇marrez le PC et relancez Restaurer loriginal en tant quadministrateur.'; continue = 'Appuyez sur ENTR?E pour continuer'; install_blocked = 'Linstallation a 矇t矇 arr礙t矇e pour 矇viter de modifier un Minecraft incomplet ou endommag矇.'; no_action = 'Aucune action nest disponible pour loption 1.'; no_restore = 'Aucune installation du script na 矇t矇 d矇tect矇e ? restaurer.'
        }
        ar = @{
            health_title = '?堶媯 Minecraft 塈?堛??塈埵?'; healthy = '堛堳堥?堛 Minecraft 塈?堭堻?? 堿塈?堬.'; reason = '塈?堻堥堥: {0}'; checked = '塈????媢 塈?堸? 堛? ?堶媯?: {0}'; solution = '塈?堶?: {0}'; guidance = '塈?堨堭奡塈堹: {0}'; warning = '{0}'; service_missing = '堮堹?堜 {0} 媞?堭 ?堳堥堛堜.'; service_stopped = '堮堹?堜 {0} ?堛???堜.'; service_started = '堛? 堛奡媞?? 堮堹?堜 {0} 堛??塈埵?塈?.'; multi_install = '堛? 塈?媢堳?堭 媢?? 堧?堳堭 ?? 堛堳堥?堛 ?堻堿? ?? Minecraft.'; multi_install_solution = '塈堶堸? 塈?堛堳堥?堛塈堛 塈??堹??堜 ?? 堛媟堥?? Xbox ?堛堿?堥 塈堻堛堮堹塈? 塈?堨媯堹塈堭 塈?堮塈媟埵.'; no_game = '?? ?堛? 塈?媢堳?堭 媢?? Minecraft for Windows.'; no_game_solution = '堳堥?堛 Minecraft for Windows ?? 堛媟堥?? Xbox 堳? 奡媞?? 塈?堥堭?塈?堿 ?堭堜 堧堮堭?.'; broken_path = '?奡?堭 Windows 堨?? ?堿?堹 Minecraft ?? ?媢堹 ??堿?堹塈?.'; broken_path_solution = '塈?堛堶 堛媟堥?? Xbox ?塈堶堸? 塈?堛堳堥?堛 塈?堛塈?? ?堳堥?堛 塈??媢堥堜 ?堭堜 堧堮堭?.'; uwp = '堛? 塈?媢堳?堭 媢?? 堨媯堹塈堭 Microsoft Store/UWP ??? 媞?堭 ?堛?塈??.'; uwp_solution = '堧堬? ?堸塈 塈?堨媯堹塈堭 ?堳堥?堛 Minecraft for Windows ?? 堛媟堥?? Xbox.'; exe_missing = '??? Minecraft.Windows.exe 塈?堭埵?堻? ????堹.'; exe_missing_solution = '塈堻堛堮堹? 塈?堛堶?? ?塈?堨媯?塈堶 ?? 堛媟堥?? Xbox 堧? 堧媢堹 堛堳堥?堛 塈??媢堥堜.'; exe_empty = '??? Minecraft.Windows.exe ??堿?堹 ???? ?塈堭媞.'; exe_empty_solution = '塈堻堛堮堹? 塈?堛堶?? ?塈?堨媯?塈堶 ?? 堛媟堥?? Xbox 堧? 堧媢堹 堛堳堥?堛 塈??媢堥堜.'; exe_inspect = '堛媢堸堭 媢?? 塈?堥堭?塈?堿 ?堶媯 ??? Minecraft 塈?堭埵?堻?.'; exe_inspect_solution = '?堸塈 塈??堶媯 ?塈 ???媢 塈?堛堳堥?堛? 堧媯?堶 塈??媢堥堜 ??媟 堨堸塈 ?? 堛堥堹堧 ?媢??塈?.'; manifest_missing = '?? ?堛? 塈?媢堳?堭 媢?? 堥?塈? 塈??媢堥堜 塈?堭埵?堻? ?? 塈???塈?媢 塈??堛??媢堜.'; manifest_missing_solution = '堨堸塈 ?? 堛?堛堶 塈??媢堥堜? 塈堻堛堮堹? 塈?堛堶?? ?塈?堨媯?塈堶 ?? 堛媟堥?? Xbox.'; manifest_invalid = '堥?塈? 塈??媢堥堜 塈?堭埵?堻? ?塈堭媞 堧? 媞?堭 ?塈堥? ???堭塈堙堜 堧? ?堶堛?? 媢?? XML 媞?堭 媯塈?堶.'; manifest_invalid_solution = '塈堻堛堮堹? 塈?堛堶?? ?塈?堨媯?塈堶 ?? 堛媟堥?? Xbox 堧? 堧媢堹 堛堳堥?堛 塈??媢堥堜.';             no_write = '?堿?堹 Minecraft 媞?堭 ?塈堥? ???堛塈堥堜.'; no_write_solution = '奡媞?? 塈?堥堭?塈?堿 ??堻堣?? 堧? 堧媯?堶 塈?堛堳堥?堛 ?? 堮?塈? 堛媟堥?? Xbox.'; service_solution = '塈?堛堶 堨媢堹塈堹塈堛 Windows > 塈?堛媟堥??塈堛 > Gaming Services > 塈?堮?塈堭塈堛 塈??堛?堹?堜? 塈堮堛堭 塈?堨媯?塈堶 堳? 堧媢堹 堛奡媞?? 塈???堥??堛堭.'; greeting_morning = '媯堥塈堶 塈?堮?堭'; greeting_afternoon = '?堻塈堙 塈?堮?堭'; greeting_evening = '?堻塈堙 塈?堮?堭'; greeting_unlocked = '?堭堶堥塈?? {0}. Minecraft ??堛?堶 堥塈??媢?! ?堨堬塈?堜 塈?堛堿塈?堬? 塈媔媞媟 [1] 堳? Enter.'; greeting_locked = '?堭堶堥塈?? {0}! Minecraft 媞?堭 ??堛?堶 堥媢堹. ??堛堶?? 塈媔媞媟 [1] 堳? Enter.'; menu_restore = '[1] 塈堻堛媢塈堹堜 塈?堶塈?堜 塈?堧媯??堜 (塈?媢?堹堜 堨?? Trial)'; menu_partial = '堛? 塈?堛奡塈? 堛堳堥?堛 媞?堭 ??堛??.'; menu_repair = '[1] 堨媯?塈堶/堨媢塈堹堜 塈?堛堳堥?堛 堛??塈埵?塈?'; menu_cleanup = '[2] 塈堻堛媢塈堹堜 塈?堶塈?堜 塈?堧媯??堜 ?堶堸? 塈????塈堛 媞?堭 塈???堛??堜'; menu_install = '[1] 堛堳堥?堛'; menu_exit = '[0] 堮堭?堿'; final_title = '塈??堶媯 塈???塈埵? 塈?堛??塈埵?'; final_valid = '堿??媢 塈????塈堛 塈?堛? 堳堥堛?塈 塈?堥堭?塈?堿 ??堿?堹堜 ?媯塈?堶堜.'; final_trial = '塈?堛堶 Minecraft ?堛堧?堹 ?? 塈堮堛?塈堙 奡塈奡堜 Trial.'; final_incomplete = '塈?堛堳堥?堛 媞?堭 ??堛??.'; missing_file = '??? ????堹: {0}'; invalid_file = '??? 媞?堭 媯塈?堶 堧? 堛塈??: {0}'; final_solution = '奡媞?? 塈?堛堳堥?堛 ?堭堜 堧堮堭?. 堨堸塈 塈堮堛?? ???? 堭塈堿媢 堻堿? 堥堭?塈?堿 ??塈?堶堜 塈???堭?堻塈堛.'; restore_title = '?堶媯 塈?塈堻堛媢塈堹堜'; restore_success = '堛?堛 塈堻堛媢塈堹堜 塈?堶塈?堜 塈?堧媯??堜: ?塈 堛?堿堹 ???塈堛 ??堥堭?塈?堿 ?? ?堿?堹 塈??媢堥堜.'; restore_failed = '堛媢堸堭 堶堸? 堿??媢 塈????塈堛.'; remaining_file = '塈???? 塈??堛堥??: {0}'; restore_solution = '堧媢堹 堛奡媞?? 塈???堥??堛堭 ?奡媞?? 塈堻堛媢塈堹堜 塈?堶塈?堜 塈?堧媯??堜 ??堻堣??.'; continue = '塈媔媞媟 ENTER ???堛塈堥媢堜'; install_blocked = '堛? 堨??塈? 塈?堛堳堥?堛 ?堛堿?堥 堛媢堹?? Minecraft 媞?堭 塈???堛?? 堧? 塈?堛塈??.'; no_action = '?塈 ??堿堹 堨堿堭塈堙 ?堛塈堶 ??堮?塈堭 1.'; no_restore = '?? ?堛? 塈?媢堳?堭 媢?? 堛堳堥?堛 ??堥堭?塈?堿 ?塈堻堛媢塈堹堛?.'
        }
        ru = @{
            health_title = '??苠???苠?虴?苤??觓 ???????? MINECRAFT'; healthy = '??邽?邽訄郅?郇訄? ???訄郇郋赲郕訄 Minecraft 迣郋?郋赲訄.'; reason = '??邽?邽郇訄: {0}'; checked = '??郋赲迮?迮郇郇郋迮 ?訄?郈郋郅郋迠迮郇邽迮: {0}'; solution = '?迮?迮郇邽迮: {0}'; guidance = '?迮郕郋邾迮郇迡訄?邽?: {0}'; warning = '{0}'; service_missing = '苤郅?迠訇訄 {0} 郇迮 ???訄郇郋赲郅迮郇訄.'; service_stopped = '苤郅?迠訇訄 {0} 郋??訄郇郋赲郅迮郇訄.'; service_started = '苤郅?迠訇訄 {0} 郱訄郈??迮郇訄 訄赲?郋邾訄?邽?迮?郕邽.'; multi_install = '?訄邿迡迮郇郋 郇迮?郕郋郅?郕郋 郱訄?迮迣邽???邽?郋赲訄郇郇?? ???訄郇郋赲郋郕 Minecraft.'; multi_install_solution = '苺迡訄郅邽?迮 ??訄??迮 ???訄郇郋赲郕邽 ?迮?迮郱 郈?邽郅郋迠迮郇邽迮 Xbox, ??郋訇? 郇迮 邽?郈郋郅?郱郋赲訄?? 郇迮郈?訄赲邽郅?郇?? 赲迮??邽?.'; no_game = 'Minecraft for Windows 郇迮 郇訄邿迡迮郇.'; no_game_solution = '苺??訄郇郋赲邽?迮 Minecraft for Windows ?迮?迮郱 郈?邽郅郋迠迮郇邽迮 Xbox 邽 ?郇郋赲訄 郱訄郈???邽?迮 ?郕?邽郈?.'; broken_path = 'Windows ?郕訄郱?赲訄迮? 郇訄 郇迮???迮??赲????? 郈訄郈郕? Minecraft.'; broken_path_solution = '??郕?郋邿?迮 郈?邽郅郋迠迮郇邽迮 Xbox, ?迡訄郅邽?迮 郈郋赲?迮迠迡?郇郇?? ???訄郇郋赲郕? 邽 ???訄郇郋赲邽?迮 邽迣?? 郱訄郇郋赲郋.'; uwp = '?訄邿迡迮郇訄 赲迮??邽? Microsoft Store/UWP, 郕郋?郋?訄? 郇迮?郋赲邾迮??邽邾訄.'; uwp_solution = '苺迡訄郅邽?迮 ??? 赲迮??邽? 邽 ???訄郇郋赲邽?迮 Minecraft for Windows ?迮?迮郱 郈?邽郅郋迠迮郇邽迮 Xbox.'; exe_missing = '???????赲?迮? 郋?郇郋赲郇郋邿 ?訄邿郅 Minecraft.Windows.exe.'; exe_missing_solution = '??郈郋郅?郱?邿?迮 郈?郋赲迮?郕? 邽 赲郋???訄郇郋赲郅迮郇邽迮 赲 郈?邽郅郋迠迮郇邽邽 Xbox 邽郅邽 郈迮?迮???訄郇郋赲邽?迮 邽迣??.'; exe_empty = 'Minecraft.Windows.exe ???迮??赲?迮?, 郇郋 郈???.'; exe_empty_solution = '??郈郋郅?郱?邿?迮 郈?郋赲迮?郕? 邽 赲郋???訄郇郋赲郅迮郇邽迮 赲 郈?邽郅郋迠迮郇邽邽 Xbox 邽郅邽 郈迮?迮???訄郇郋赲邽?迮 邽迣??.'; exe_inspect = '苤郕?邽郈? 郇迮 ?邾郋迣 郈?郋赲迮?邽?? 郋?郇郋赲郇郋邿 ?訄邿郅 Minecraft.'; exe_inspect_solution = '衪?訄 郈?郋赲迮?郕訄 郇迮 訇郅郋郕邽??迮? ???訄郇郋赲郕?; 邽?郈?訄赲郅?邿?迮 邽迣?? ?郋郅?郕郋 迮?郅邽 郋郇訄 迡迮邿??赲邽?迮郅?郇郋 郇迮 郱訄郈??郕訄迮???.'; manifest_missing = '??郇郋赲郇郋邿 邾訄郇邽?迮?? 邽迣?? 郇迮 郇訄邿迡迮郇 赲 郋迠邽迡訄迮邾?? 邾迮??訄?.'; manifest_missing_solution = '??郅邽 邽迣?訄 郇迮 郋?郕??赲訄迮???, 邽?郈郋郅?郱?邿?迮 郈?郋赲迮?郕? 邽 赲郋???訄郇郋赲郅迮郇邽迮 赲 郈?邽郅郋迠迮郇邽邽 Xbox.'; manifest_invalid = '??郇郋赲郇郋邿 邾訄郇邽?迮?? 郈???, 郇迮?邽?訄迮邾 邽郅邽 ?郋迡迮?迠邽? 郇迮迡郋郈???邽邾?邿 XML.'; manifest_invalid_solution = '??郈郋郅?郱?邿?迮 郈?郋赲迮?郕? 邽 赲郋???訄郇郋赲郅迮郇邽迮 赲 郈?邽郅郋迠迮郇邽邽 Xbox 邽郅邽 郈迮?迮???訄郇郋赲邽?迮 邽迣??.';             no_write = '?訄郈郕訄 Minecraft 郇迮迡郋???郈郇訄 迡郅? 郱訄郈邽?邽.'; no_write_solution = '?訄郈???邽?迮 ?郕?邽郈? 郋? 邽邾迮郇邽 訄迡邾邽郇邽???訄?郋?訄 邽郅邽 赲郋???訄郇郋赲邽?迮 ???訄郇郋赲郕? ?迮?迮郱 郈?邽郅郋迠迮郇邽迮 Xbox.'; service_solution = '??郕?郋邿?迮 ?訄?訄邾迮??? Windows > ??邽郅郋迠迮郇邽? > Gaming Services > ?郋郈郋郅郇邽?迮郅?郇?迮 郈訄?訄邾迮???, 赲?訇迮?邽?迮 ?郋???訄郇郋赲邽?? 邽 郈迮?迮郱訄迣??郱邽?迮 郕郋邾郈???迮?.'; greeting_morning = '?郋訇?郋迮 ???郋'; greeting_afternoon = '?郋訇??邿 迡迮郇?'; greeting_evening = '?郋訇??邿 赲迮?迮?'; greeting_unlocked = '?迡?訄赲??赲?邿?迮, {0}. Minecraft ?迠迮 ?訄郱訇郅郋郕邽?郋赲訄郇! 虴?郋訇? ?迡訄郅邽?? 郋訇?郋迡, 郇訄迠邾邽?迮 [1] 邽 Enter.'; greeting_locked = '?迡?訄赲??赲?邿?迮, {0}! Minecraft 迮?? 郇迮 ?訄郱訇郅郋郕邽?郋赲訄郇. ?郅? ?訄郱訇郅郋郕邽?郋赲郕邽 郇訄迠邾邽?迮 [1] 邽 Enter.'; menu_restore = '[1] ?郋???訄郇郋赲邽?? 郋?邽迣邽郇訄郅 (赲迮?郇????? 郕 Trial)'; menu_partial = '?訇郇訄??迠迮郇訄 郇迮郈郋郅郇訄? ???訄郇郋赲郕訄.'; menu_repair = '[1] ?赲?郋邾訄?邽?迮?郕邽 邽?郈?訄赲邽??/郈迮?迮???訄郇郋赲邽??'; menu_cleanup = '[2] ?郋???訄郇郋赲邽?? 郋?邽迣邽郇訄郅 邽 ?迡訄郅邽?? 郇迮郈郋郅郇?迮 ?訄邿郅?'; menu_install = '[1] 苺??訄郇郋赲邽??'; menu_exit = '[0] ???郋迡'; final_title = '??苠???苠?虴?苤??觓 苳????衧??觓 ????????'; final_valid = '??迮 ?訄邿郅?, ???訄郇郋赲郅迮郇郇?迮 ?郕?邽郈?郋邾, ???迮??赲??? 邽 邽?郈?訄赲郇?.'; final_trial = '??郕?郋邿?迮 Minecraft 邽 ?訇迮迡邽?迮??, ??郋 ?郕?訄郇 Trial 邽??迮郱.'; final_incomplete = '苺??訄郇郋赲郕訄 郇迮郈郋郅郇訄?.'; missing_file = '???????赲?迮? ?訄邿郅: {0}'; invalid_file = '?迮迡迮邿??赲邽?迮郅?郇?邿 邽郅邽 郈郋赲?迮迠迡?郇郇?邿 ?訄邿郅: {0}'; final_solution = '?訄郈???邽?迮 ???訄郇郋赲郕? ?郇郋赲訄. ??郅邽 ?訄邿郅 邽??迮郱訄迮?, 郈?郋赲迮???迮 邽??郋?邽? 訄郇?邽赲邽???訄.'; restore_title = '???????? ??苤苤苠????????觓'; restore_success = '??邽迣邽郇訄郅?郇郋迮 ?郋??郋?郇邽迮 赲郋???訄郇郋赲郅迮郇郋: 赲 郈訄郈郕迮 邽迣?? 郇迮 郋??訄郅郋?? ?訄邿郅郋赲 ?郕?邽郈?訄.'; restore_failed = '?迮 ?迡訄郅郋?? ?迡訄郅邽?? 赲?迮 ?訄邿郅?.'; remaining_file = '???訄赲?邽邿?? ?訄邿郅: {0}'; restore_solution = '?迮?迮郱訄迣??郱邽?迮 郕郋邾郈???迮? 邽 ?郇郋赲訄 郱訄郈???邽?迮 赲郋???訄郇郋赲郅迮郇邽迮 郋? 邽邾迮郇邽 訄迡邾邽郇邽???訄?郋?訄.'; continue = '?訄迠邾邽?迮 ENTER 迡郅? 郈?郋迡郋郅迠迮郇邽?'; install_blocked = '苺??訄郇郋赲郕訄 郋??訄郇郋赲郅迮郇訄, ??郋訇? 郇迮 邽郱邾迮郇??? 郇迮郈郋郅郇?邿 邽郅邽 郈郋赲?迮迠迡?郇郇?邿 Minecraft.'; no_action = '?郅? 赲訄?邽訄郇?訄 1 郇迮? 迡郋???郈郇郋迣郋 迡迮邿??赲邽?.'; no_restore = '苺??訄郇郋赲郕訄 ?郕?邽郈?訄 迡郅? 赲郋???訄郇郋赲郅迮郇邽? 郇迮 郇訄邿迡迮郇訄.'
        }
        pt = @{
            health_title = 'VERIFICACAO AUTOMATICA DO MINECRAFT'; healthy = 'A instalacao oficial do Minecraft esta pronta.'; reason = 'Motivo: {0}'; checked = 'Arquivo/local verificado: {0}'; solution = 'Solucao: {0}'; guidance = 'Orientacao: {0}'; warning = '{0}'; service_missing = 'O servico {0} nao esta instalado.'; service_stopped = 'O servico {0} esta parado.'; service_started = 'O servico {0} foi iniciado automaticamente.'; multi_install = 'Mais de uma instalacao registrada do Minecraft foi encontrada.'; multi_install_solution = 'Remova instalacoes antigas pelo aplicativo Xbox para evitar usar a versao errada.'; no_game = 'O Minecraft for Windows nao foi encontrado.'; no_game_solution = 'Instale o Minecraft for Windows pelo aplicativo Xbox e execute o script novamente.'; broken_path = 'O Windows aponta para uma pasta do Minecraft que nao existe mais.'; broken_path_solution = 'Abra o aplicativo Xbox, remova a instalacao quebrada e instale o jogo novamente.'; uwp = 'Foi encontrada a versao Microsoft Store/UWP, que nao e compativel.'; uwp_solution = 'Desinstale essa versao e instale o Minecraft for Windows pelo aplicativo Xbox.'; exe_missing = 'O arquivo principal Minecraft.Windows.exe esta faltando.'; exe_missing_solution = 'Use Verificar e reparar no aplicativo Xbox ou reinstale o jogo.'; exe_empty = 'Minecraft.Windows.exe existe, mas esta vazio.'; exe_empty_solution = 'Use Verificar e reparar no aplicativo Xbox ou reinstale o jogo.'; exe_inspect = 'O arquivo principal do Minecraft nao pode ser inspecionado pelo script.'; exe_inspect_solution = 'A checagem nao bloqueia a instalacao; repare o jogo apenas se ele realmente nao iniciar.'; manifest_missing = 'Nenhum manifesto principal do jogo foi encontrado nos locais esperados.'; manifest_missing_solution = 'Use Verificar e reparar no aplicativo Xbox se o jogo nao abrir.'; manifest_invalid = 'O manifesto principal esta vazio, ilegivel ou possui XML invalido.'; manifest_invalid_solution = 'Use Verificar e reparar no aplicativo Xbox ou reinstale o jogo.';             no_write = 'A pasta do Minecraft nao permite gravacao.'; no_write_solution = 'Execute o script como administrador ou repare a instalacao pelo aplicativo Xbox.'; service_solution = 'Abra Configuracoes do Windows > Aplicativos > Gaming Services > Opcoes avancadas, escolha Reparar e reinicie o PC.'; greeting_morning = 'Bom dia'; greeting_afternoon = 'Boa tarde'; greeting_evening = 'Boa noite'; greeting_unlocked = ' Ol獺, {0}. O Minecraft ja esta desbloqueado! Para remover o desbloqueio, pressione [1] e aperte Enter.'; greeting_locked = 'Ola, {0}! O Minecraft ainda nao esta desbloqueado. Para desbloquear, pressione [1] e aperte Enter.'; menu_restore = '[1] Restaurar original (voltar para Trial)'; menu_partial = 'Uma instalacao incompleta foi detectada.'; menu_repair = '[1] Reparar/reinstalar automaticamente'; menu_cleanup = '[2] Restaurar original e remover os arquivos incompletos'; menu_install = '[1] Instalar'; menu_exit = '[0] Sair'; final_title = 'VERIFICACAO FINAL AUTOMATICA'; final_valid = 'Todos os arquivos instalados pelo script estao presentes e validos.'; final_trial = 'Abra o Minecraft e confirme se a tela Trial desapareceu.'; final_incomplete = 'A instalacao esta incompleta.'; missing_file = 'Arquivo faltando: {0}'; invalid_file = 'Arquivo invalido ou corrompido: {0}'; final_solution = 'Execute a instalacao novamente. Se um arquivo desaparecer, verifique o historico do antivirus.'; restore_title = 'VERIFICACAO DA RESTAURACAO'; restore_success = 'Estado original restaurado: nenhum arquivo do script permaneceu na pasta do jogo.'; restore_failed = 'A restauracao nao conseguiu remover todos os arquivos.'; remaining_file = 'Arquivo restante: {0}'; restore_solution = 'Reinicie o PC e execute Restaurar original novamente como administrador.'; continue = 'Pressione ENTER para continuar'; install_blocked = 'A instalacao foi interrompida para evitar alterar um Minecraft incompleto ou corrompido.'; no_action = 'Nenhuma acao disponivel para a opcao 1.'; no_restore = 'Nenhuma instalacao do script foi detectada para restaurar.'
        }
    }

    $language = if ($translations.ContainsKey($Script:Lang)) { $Script:Lang } else { 'en' }
    $text = $translations[$language][$Key]
    if ($null -eq $text) { $text = $translations.en[$Key] }
    if ($Args -and $Args.Count -gt 0) { return ($text -f $Args) }
    return $text
}

function Get-MbuOfficialMinecraftHealth {
    param([switch]$AttemptRepair)

    $issues = @()
    $warnings = @()
    $repairs = @()
    $mcPath = Find-MinecraftPath
    $exePath = $null
    $pt = ($Script:Lang -eq 'pt')

    if (-not $mcPath) {
        $issues += [pscustomobject]@{
            Reason = Get-MbuCompatText 'no_game'
            Path = $null
            Solution = Get-MbuCompatText 'no_game_solution'
            OpenXbox = $true
        }
    } elseif (-not (Test-Path -LiteralPath $mcPath -PathType Container)) {
        $issues += [pscustomobject]@{
            Reason = Get-MbuCompatText 'broken_path'
            Path = $mcPath
            Solution = Get-MbuCompatText 'broken_path_solution'
            OpenXbox = $true
        }
    } elseif (Test-UwpMinecraftPath -Path $mcPath) {
        $issues += [pscustomobject]@{
            Reason = Get-MbuCompatText 'uwp'
            Path = $mcPath
            Solution = Get-MbuCompatText 'uwp_solution'
            OpenXbox = $true
        }
    }

    if ($mcPath -and (Test-Path -LiteralPath $mcPath -PathType Container)) {
        $candidateDirs = New-Object System.Collections.Generic.List[string]
        foreach ($candidateDir in @($mcPath, (Split-Path -Parent $mcPath), (Join-Path $mcPath 'Content'))) {
            if ($candidateDir -and $candidateDir -notin $candidateDirs) {
                $candidateDirs.Add($candidateDir) | Out-Null
            }
        }

        foreach ($candidateDir in $candidateDirs) {
            $candidateExe = Join-Path $candidateDir 'Minecraft.Windows.exe'
            if (Test-Path -LiteralPath $candidateExe -PathType Leaf) {
                $exePath = $candidateExe
                break
            }
        }

        if (-not $exePath) {
            $expected = Join-Path $mcPath 'Minecraft.Windows.exe'
            $issues += [pscustomobject]@{
                Reason = Get-MbuCompatText 'exe_missing'
                Path = $expected
                Solution = Get-MbuCompatText 'exe_missing_solution'
                OpenXbox = $true
            }
        } else {
            # The GDK executable is not a reliable install gate. Xbox packages
            # can use catalog signing, sparse/stub launchers, and file sharing
            # rules that make a PE/signature/read probe fail even while the game
            # opens normally. The bypass writes separate files in Content, so a
            # failed probe must not abort a supported XboxGames installation.
            try {
                $exeItem = Get-Item -LiteralPath $exePath -Force -ErrorAction Stop
                if ($exeItem.Length -le 0) {
                    $issues += [pscustomobject]@{
                        Reason = Get-MbuCompatText 'exe_empty'
                        Path = $exePath
                        Solution = Get-MbuCompatText 'exe_empty_solution'
                        OpenXbox = $false
                    }
                }
            } catch {
                $warnings += [pscustomobject]@{
                    Reason = Get-MbuCompatText 'exe_inspect'
                    Path = $exePath
                    Solution = Get-MbuCompatText 'exe_inspect_solution'
                }
            }
        }

        $manifestCandidates = @()
        foreach ($base in @($mcPath, (Split-Path -Parent $mcPath))) {
            if ($base) {
                $manifestCandidates += (Join-Path $base 'MicrosoftGame.config')
                $manifestCandidates += (Join-Path $base 'MicrosoftGame.Config')
                $manifestCandidates += (Join-Path $base 'AppxManifest.xml')
            }
        }
        $manifestPath = $manifestCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
        if (-not $manifestPath) {
            $warnings += [pscustomobject]@{
                Reason = Get-MbuCompatText 'manifest_missing'
                Path = ($manifestCandidates | Select-Object -Unique) -join '; '
                Solution = Get-MbuCompatText 'manifest_missing_solution'
            }
        } else {
            try {
                $manifestItem = Get-Item -LiteralPath $manifestPath -Force -ErrorAction Stop
                if ($manifestItem.Length -le 0) { throw 'The manifest is empty.' }
                $manifestText = [System.IO.File]::ReadAllText($manifestPath)
                $null = [xml]$manifestText
            } catch {
                $issues += [pscustomobject]@{
                    Reason = Get-MbuCompatText 'manifest_invalid'
                    Path = $manifestPath
                    Solution = Get-MbuCompatText 'manifest_invalid_solution'
                    OpenXbox = $true
                }
            }
        }

        try {
            $permissionProbe = Join-Path $mcPath ('.mbu-health-' + [guid]::NewGuid().ToString('N') + '.tmp')
            [System.IO.File]::WriteAllText($permissionProbe, 'test')
            Remove-Item -LiteralPath $permissionProbe -Force -ErrorAction Stop
        } catch {
            $issues += [pscustomobject]@{
                Reason = Get-MbuCompatText 'no_write'
                Path = $mcPath
                Solution = Get-MbuCompatText 'no_write_solution'
                OpenXbox = $false
            }
        }
    }

    $serviceProblems = @()
    foreach ($serviceName in @('GamingServices', 'GamingServicesNet')) {
        $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
        if (-not $service) {
            $serviceProblems += Get-MbuCompatText 'service_missing' @($serviceName)
            continue
        }
        if ($service.Status -ne 'Running' -and $AttemptRepair) {
            try {
                Start-Service -Name $serviceName -ErrorAction Stop
                Start-Sleep -Milliseconds 500
                $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
                if ($service -and $service.Status -eq 'Running') {
                    $repairs += Get-MbuCompatText 'service_started' @($serviceName)
                }
            } catch { }
        }
        if (-not $service -or $service.Status -ne 'Running') {
            $serviceProblems += Get-MbuCompatText 'service_stopped' @($serviceName)
        }
    }
    if ($serviceProblems.Count -gt 0) {
        $issues += [pscustomobject]@{
            Reason = ($serviceProblems -join ' ')
            Path = $null
            Solution = Get-MbuCompatText 'service_solution'
            OpenXbox = $false
        }
    }

    try {
        $registeredLocations = @(Get-AppxPackage -AllUsers -Name 'MICROSOFT.MINECRAFTUWP' -ErrorAction SilentlyContinue | Where-Object { $_.InstallLocation } | ForEach-Object { $_.InstallLocation.TrimEnd('\') } | Select-Object -Unique)
        if ($registeredLocations.Count -gt 1) {
            $warnings += [pscustomobject]@{
                Reason = Get-MbuCompatText 'multi_install'
                Path = ($registeredLocations -join '; ')
                Solution = Get-MbuCompatText 'multi_install_solution'
            }
        }
    } catch { }

    return [pscustomobject]@{
        Healthy = ($issues.Count -eq 0)
        MinecraftPath = $mcPath
        ExecutablePath = $exePath
        Issues = @($issues)
        Warnings = @($warnings)
        Repairs = @($repairs)
    }
}

function Show-MbuOfficialMinecraftHealth {
    param([switch]$AttemptRepair, [switch]$Compact)

    $report = Get-MbuOfficialMinecraftHealth -AttemptRepair:$AttemptRepair
    $pt = ($Script:Lang -eq 'pt')

    Write-C ''
    Write-Line
    Write-C (Get-MbuCompatText 'health_title') Cyan
    Write-Line
    Write-C ''

    foreach ($repair in $report.Repairs) { Write-OK $repair }

    if ($report.Healthy) {
        Write-OK (Get-MbuCompatText 'healthy')
    } else {
        foreach ($issue in $report.Issues) {
            Write-Err (Get-MbuCompatText 'reason' @($issue.Reason))
            if ($issue.Path) {
                Write-C (Get-MbuCompatText 'checked' @($issue.Path)) Yellow
            }
            Write-C (Get-MbuCompatText 'solution' @($issue.Solution)) White
            Write-C ''
        }
    }

    if (-not $Compact) {
        foreach ($warning in $report.Warnings) {
            Write-Warn (Get-MbuCompatText 'warning' @($warning.Reason))
            if ($warning.Path) {
                Write-C (Get-MbuCompatText 'checked' @($warning.Path)) DarkGray
            }
            Write-C (Get-MbuCompatText 'guidance' @($warning.Solution)) Yellow
        }
    }

    Write-C ''
    return $report
}

function Get-MbuActionState {
    $mcPath = Find-MinecraftPath
    if (-not $mcPath -or (Test-UwpMinecraftPath -Path $mcPath)) {
        return [pscustomobject]@{ Mode = 'install'; Path = $mcPath; Verification = $null }
    }

    Initialize-SafeDllNames -ContentPath $mcPath
    $verification = Verify-Installation -ContentPath $mcPath
    $legacy = Test-LegacyBypass -ContentPath $mcPath

    if ($verification.AllPresent) {
        return [pscustomobject]@{ Mode = 'restore'; Path = $mcPath; Verification = $verification }
    }
    if ($verification.Invalid.Count -gt 0 -or $verification.Missing.Count -lt $Script:OnlineFixFiles.Count -or $legacy.Count -gt 0) {
        return [pscustomobject]@{ Mode = 'partial'; Path = $mcPath; Verification = $verification }
    }
    return [pscustomobject]@{ Mode = 'install'; Path = $mcPath; Verification = $verification }
}

function Show-MbuDynamicMenu {
    $state = Get-MbuActionState
    $pt = ($Script:Lang -eq 'pt')

    Write-C ''

    switch ($state.Mode) {
        'restore' {
            Write-C (Get-MbuCompatText 'menu_restore') Green
        }
        'partial' {
            Write-Warn (Get-MbuCompatText 'menu_partial')
            Write-C (Get-MbuCompatText 'menu_repair') Green
            Write-C (Get-MbuCompatText 'menu_cleanup') Yellow
        }
        default {
            Write-C (Get-MbuCompatText 'menu_install') Green
        }
    }

    Write-C (Get-MbuCompatText 'menu_exit') DarkGray
    Write-C ''
    return $state
}

function Show-MbuPostInstallResult {
    $pt = ($Script:Lang -eq 'pt')
    $state = Get-MbuActionState
    Write-C ''
    Write-Line
    Write-C (Get-MbuCompatText 'final_title') Cyan
    Write-Line
    Write-C ''

    if ($state.Mode -eq 'restore') {
        Write-OK (Get-MbuCompatText 'final_valid')
        Write-Info (Get-MbuCompatText 'final_trial')
    } elseif ($state.Verification) {
        Write-Err (Get-MbuCompatText 'final_incomplete')
        foreach ($file in $state.Verification.Missing) {
            Write-C (Get-MbuCompatText 'missing_file' @($file)) Yellow
        }
        foreach ($file in $state.Verification.Invalid) {
            Write-C (Get-MbuCompatText 'invalid_file' @($file)) Yellow
        }
        Write-C (Get-MbuCompatText 'final_solution') White
    }
    Write-C ''
}

function Show-MbuRestoreResult {
    $pt = ($Script:Lang -eq 'pt')
    $mcPath = Find-MinecraftPath
    if (-not $mcPath) { return }

    $leftovers = @()
    foreach ($name in (Get-BypassFileNames -Path $mcPath)) {
        $filePath = Join-Path $mcPath $name
        if (Test-Path -LiteralPath $filePath) { $leftovers += $name }
    }

    Write-C ''
    Write-Line
    Write-C (Get-MbuCompatText 'restore_title') Cyan
    Write-Line
    Write-C ''

    if ($leftovers.Count -eq 0) {
        Write-OK (Get-MbuCompatText 'restore_success')
    } else {
        Write-Err (Get-MbuCompatText 'restore_failed')
        foreach ($file in $leftovers) {
            Write-C (Get-MbuCompatText 'remaining_file' @($file)) Yellow
        }
        Write-C (Get-MbuCompatText 'restore_solution') White
    }
    Write-C ''
}
'@

    if ($text -notmatch '(?m)^function Get-MbuOfficialMinecraftHealth\b') {
        if (-not $text.Contains($mainMarker.Trim())) {
            throw 'The main-loop marker was not found in the unlocker core.'
        }
        $text = $text.Replace($mainMarker.Trim(), $upgradeBlock.TrimEnd() + "`n`n" + $mainMarker.Trim())
    }

    $newMainLoop = @'
function Get-TimeGreeting {
    $hour = (Get-Date).Hour
    if ($hour -ge 6 -and $hour -lt 12) { return (Get-MbuCompatText 'greeting_morning') }
    elseif ($hour -ge 12 -and $hour -lt 18) { return (Get-MbuCompatText 'greeting_afternoon') }
    else { return (Get-MbuCompatText 'greeting_evening') }
}

function Start-MainLoop {
    Detect-Language
    Set-ConsoleAppearance
    Show-Banner

    if (-not (Test-Admin)) {
        Request-Elevation
        return
    }

    $greeting = Get-TimeGreeting
    $state = Get-MbuActionState
    $pt = ($Script:Lang -eq 'pt')
    $isUnlocked = ($state.Mode -eq 'restore')

    $greetingKey = if ($isUnlocked) { 'greeting_unlocked' } else { 'greeting_locked' }
    Write-C (Get-MbuCompatText $greetingKey @($greeting)) Green

    while ($true) {
        $menuState = Show-MbuDynamicMenu
        Write-C "  $(T 'choose'): " Cyan -NoNewline
        $choice = Read-Host
        Show-Banner

        switch ($choice.Trim()) {
            '1' {
                if ($menuState.Mode -eq 'restore') {
                    try {
                        Restore-Original
                        Show-MbuRestoreResult
                    } catch {
                        Write-C ''
                        Write-Err "$($_.Exception.Message)"
                        Write-C ''
                        Read-Host "  $(Get-MbuCompatText 'continue')"
                    }
                } elseif ($menuState.Mode -in @('install', 'partial')) {
                    try {
                        $health = Show-MbuOfficialMinecraftHealth -AttemptRepair
                        if (-not $health.Healthy) {
                            Write-Warn (Get-MbuCompatText 'install_blocked')
                            Wait-Enter
                            continue
                        }
                        Install-Bypass
                        Show-MbuPostInstallResult
                    } catch {
                        Write-C ''
                        Write-Err "$($_.Exception.Message)"
                        Write-C ''
                        Read-Host "  $(Get-MbuCompatText 'continue')"
                    }
                } else {
                    Write-Warn (Get-MbuCompatText 'no_action')
                }
            }
            '2' {
                if ($menuState.Mode -notin @('restore', 'partial')) {
                    Write-Warn (Get-MbuCompatText 'no_restore')
                    continue
                }

                try {
                    Restore-Original
                    Show-MbuRestoreResult
                } catch {
                    Write-C ''
                    Write-Err "$($_.Exception.Message)"
                    Write-C ''
                    Read-Host "  $(Get-MbuCompatText 'continue')"
                }
            }
            '0' {
                Write-C ''
                Write-Info (T 'exiting')
                Start-Sleep -Seconds 1
                return
            }
            default { Write-Warn (T 'invalid') }
        }
    }
}
'@

    $pattern = 'function Start-MainLoop\s*\{.*?(?=\n# ============================================================================\n# Entry Point)'
    $regex = New-Object System.Text.RegularExpressions.Regex($pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if ($regex.Matches($text).Count -ne 1) {
        throw 'The Start-MainLoop block could not be replaced safely.'
    }
    $replacementText = $newMainLoop.TrimEnd()
    $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($match) $replacementText }
    $text = $regex.Replace($text, $evaluator, 1)

    return $text
}

$coreContent = Get-MbuCoreContent
$patchedContent = Set-MbuRuntimeStateCompatibility -Content $coreContent
$patchedContent = Set-MbuAutomaticDiagnostics -Content $patchedContent

$tokens = $null
$parseErrors = $null
[System.Management.Automation.Language.Parser]::ParseInput($patchedContent, [ref]$tokens, [ref]$parseErrors) | Out-Null

if ($parseErrors -and $parseErrors.Count -gt 0) {
    $messages = ($parseErrors | ForEach-Object { $_.Message }) -join ' | '
    throw "Patched unlocker failed PowerShell syntax validation: $messages"
}

$Script:MBUContent = $patchedContent
$scriptBlock = [ScriptBlock]::Create($patchedContent)
$parameters = @{}
if ($ResourceDir) { $parameters['ResourceDir'] = $ResourceDir }
if ($MinecraftPath) { $parameters['MinecraftPath'] = $MinecraftPath }

& $scriptBlock @parameters


