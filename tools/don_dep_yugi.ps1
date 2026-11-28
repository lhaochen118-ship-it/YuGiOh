param([switch]$ThucHien, [switch]$XoaGame)
# Don dep cac thay doi da lam de chay Yu-Gi-Oh! Legend Reborn (DxWnd, DirectPlay, Defender, AllCards...)
# Chay lan 1 (chi kiem tra, KHONG xoa):  powershell -ExecutionPolicy Bypass -File C:\don_dep_yugi.ps1
# Chay lan 2 (xoa that):                 powershell -ExecutionPolicy Bypass -File C:\don_dep_yugi.ps1 -ThucHien
# Them -XoaGame neu muon xoa ca game C:\Games\V2, save va registry cua game.

$ErrorActionPreference = 'SilentlyContinue'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Hay mo PowerShell bang quyen Administrator roi chay lai.' -ForegroundColor Red
    return
}

$L = New-Object System.Collections.ArrayList
function Add-Muc([string]$Kind, [string]$Target, [string]$Extra) {
    [void]$L.Add([pscustomobject]@{ Kind = $Kind; Target = $Target; Extra = $Extra })
}

# Thu muc chung: khong bao gio xoa ca thu muc nay
$Protect = @('C:\', $env:USERPROFILE, "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop",
    "$env:USERPROFILE\Documents", "$env:USERPROFILE\OneDrive", "$env:USERPROFILE\OneDrive\Desktop",
    'C:\Games', 'C:\Repo', 'C:\Program Files', 'C:\Program Files (x86)') |
    ForEach-Object { $_.TrimEnd('\').ToLower() }

Write-Host 'Dang tim (co the mat 1-2 phut)...' -ForegroundColor Cyan

# 1. DxWnd: thu muc chua dxwnd.exe, file nen tai ve, khoa registry
$roots = Get-ChildItem -LiteralPath 'C:\' -Directory -Force |
    Where-Object { @('Windows', '$Recycle.Bin', 'System Volume Information') -notcontains $_.Name }
foreach ($r in $roots) {
    Get-ChildItem -LiteralPath $r.FullName -Filter 'dxwnd.exe' -Recurse -Force -Depth 6 |
        ForEach-Object { Add-Muc 'Folder' $_.DirectoryName '' }
}
$dl = @("$env:USERPROFILE\Downloads", "$env:USERPROFILE\Desktop") | Where-Object { Test-Path -LiteralPath $_ }
if ($dl) {
    Get-ChildItem -LiteralPath $dl -Force |
        Where-Object { $_.Name -match 'dxwnd' -or $_.Name -match '^v\d+_\d+_\d+_build' } |
        ForEach-Object { Add-Muc 'Path' $_.FullName '' }
}
Get-ChildItem -LiteralPath 'HKCU:\Software' | Where-Object { $_.PSChildName -match 'dxwnd' } |
    ForEach-Object { Add-Muc 'Key' $_.PSPath '' }

# 2. Cai dat Compatibility cua file game / DxWnd
$compatKeys = @('HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers',
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers',
    'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Compatibility Assistant\Store')
foreach ($k in $compatKeys) {
    $it = Get-Item -LiteralPath $k
    if ($it) {
        foreach ($n in $it.GetValueNames()) {
            if ($n -match 'Yugi Reborn|dxwnd|LEGEND REBORN|AllCards') { Add-Muc 'Value' $k $n }
        }
    }
}

# 3. Exclusions cua Windows Defender
$mp = Get-MpPreference
foreach ($e in @($mp.ExclusionPath)) {
    if ($e -and $e -match 'dxwnd|_build|\\Games\\V2|\\Games$|Yu-Gi-Oh|\\Repo') { Add-Muc 'ExPath' $e '' }
}
foreach ($e in @($mp.ExclusionProcess)) {
    if ($e -and $e -match 'dxwnd|_build|Yugi Reborn') { Add-Muc 'ExProc' $e '' }
}

# 4. DirectPlay (va nhom Legacy Components bat kem)
foreach ($fn in @('DirectPlay', 'LegacyComponents')) {
    $f = Get-WindowsOptionalFeature -Online -FeatureName $fn
    if ($f -and $f.State -eq 'Enabled') { Add-Muc 'Feature' $fn '' }
}

# 5. Dau vet cua AllCards.exe (neu da tung chay)
$ac = @("${env:ProgramFiles(x86)}\Yu-Gi-Oh! Power Chaos common",
    "$env:windir\SysWOW64\Unlocker.inf", "$env:windir\System32\Unlocker.inf",
    "$env:TEMP\Run.cmd", "$env:TEMP\Unlocker.inf", "$env:TEMP\SYSTEM.DA_",
    "$env:LOCALAPPDATA\VirtualStore\Program Files (x86)\Yu-Gi-Oh! Power Chaos common")
foreach ($p in $ac) { if (Test-Path -LiteralPath $p) { Add-Muc 'Path' $p '' } }
foreach ($k in @('HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\(Street-Boy) All Cards Unlocker',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\(Street-Boy) All Cards Unlocker')) {
    if (Test-Path -LiteralPath $k) { Add-Muc 'Key' $k '' }
}
$sh = New-Object -ComObject WScript.Shell
foreach ($p in @("$env:PUBLIC\Desktop\Common.lnk", "$env:USERPROFILE\Desktop\Common.lnk", "$env:USERPROFILE\OneDrive\Desktop\Common.lnk")) {
    if (Test-Path -LiteralPath $p) {
        if ($sh.CreateShortcut($p).TargetPath -match 'Power Chaos common') { Add-Muc 'Path' $p '' }
    }
}

# 6. (Tuy chon) Game, save va registry cua game
if ($XoaGame) {
    foreach ($p in @('C:\Games\V2', 'C:\Repo\Reborn_git_backup', 'C:\Repo\YuGiOh')) {
        if (Test-Path -LiteralPath $p) { Add-Muc 'Path' $p '' }
    }
    foreach ($k in @('HKLM:\SOFTWARE\WOW6432Node\KONAMI\Yu-Gi-Oh! Power Of Chaos',
            'HKLM:\SOFTWARE\KONAMI\Yu-Gi-Oh! Power Of Chaos',
            'HKCU:\Software\Classes\VirtualStore\MACHINE\SOFTWARE\WOW6432Node\KONAMI\Yu-Gi-Oh! Power Of Chaos')) {
        if (Test-Path -LiteralPath $k) { Add-Muc 'Key' $k '' }
    }
}

# ---- In danh sach ----
Write-Host ''
if ($L.Count -eq 0) {
    Write-Host 'Khong tim thay gi can xoa.' -ForegroundColor Green
} else {
    Write-Host "Tim thay $($L.Count) muc:" -ForegroundColor Cyan
    foreach ($m in $L) { Write-Host ("  [{0}] {1} {2}" -f $m.Kind, $m.Target, $m.Extra) }
}

if (-not $ThucHien) {
    Write-Host ''
    Write-Host 'CHE DO KIEM TRA: chua xoa gi. Xem danh sach tren, neu dong y thi chay lai voi -ThucHien' -ForegroundColor Yellow
    return
}

# ---- Xoa that ----
Write-Host ''
Write-Host 'Dang xoa...' -ForegroundColor Cyan
foreach ($m in $L) {
    try {
        $skip = $false
        switch ($m.Kind) {
            'Folder' {
                if ($Protect -contains $m.Target.TrimEnd('\').ToLower()) { $skip = $true }
                elseif (Test-Path -LiteralPath $m.Target) { Remove-Item -LiteralPath $m.Target -Recurse -Force -ErrorAction Stop }
            }
            'Path'    { if (Test-Path -LiteralPath $m.Target) { Remove-Item -LiteralPath $m.Target -Recurse -Force -ErrorAction Stop } }
            'Key'     { if (Test-Path -LiteralPath $m.Target) { Remove-Item -LiteralPath $m.Target -Recurse -Force -ErrorAction Stop } }
            'Value'   { Remove-ItemProperty -LiteralPath $m.Target -Name $m.Extra -Force -ErrorAction Stop }
            'ExPath'  { Remove-MpPreference -ExclusionPath $m.Target -ErrorAction Stop }
            'ExProc'  { Remove-MpPreference -ExclusionProcess $m.Target -ErrorAction Stop }
            'Feature' { Disable-WindowsOptionalFeature -Online -FeatureName $m.Target -NoRestart -ErrorAction Stop | Out-Null }
        }
        if ($skip) {
            Write-Host "  BO QUA (thu muc chung, hay xoa tay cac file DxWnd trong do): $($m.Target)" -ForegroundColor Yellow
        } else {
            Write-Host "  DA XOA: [$($m.Kind)] $($m.Target) $($m.Extra)" -ForegroundColor Green
        }
    } catch {
        Write-Host "  LOI: [$($m.Kind)] $($m.Target) -> $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Xoa khoa/thu muc cha neu da rong
if ($XoaGame) {
    foreach ($k in @('HKLM:\SOFTWARE\WOW6432Node\KONAMI', 'HKLM:\SOFTWARE\KONAMI')) {
        if ((Test-Path -LiteralPath $k) -and -not (Get-ChildItem -LiteralPath $k) -and ((Get-Item -LiteralPath $k).ValueCount -eq 0)) {
            Remove-Item -LiteralPath $k -Force
            Write-Host "  DA XOA khoa rong: $k" -ForegroundColor Green
        }
    }
    foreach ($d in @('C:\Games', 'C:\Repo')) {
        if ((Test-Path -LiteralPath $d) -and -not (Get-ChildItem -LiteralPath $d -Force)) {
            Remove-Item -LiteralPath $d -Force
            Write-Host "  DA XOA thu muc rong: $d" -ForegroundColor Green
        }
    }
}

# Bat lai cac lop bao ve cua Defender
try {
    Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent SendSafeSamples -PUAProtection Enabled -ErrorAction Stop
    Write-Host '  DA BAT LAI: Cloud-delivered protection, Automatic sample submission, chan PUA' -ForegroundColor Green
} catch {
    Write-Host "  LOI khi bat lai Defender -> $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ''
Write-Host 'XONG. Viec con lai lam bang tay:' -ForegroundColor Cyan
Write-Host '  1. Windows Security > Virus & threat protection > Manage settings > bat Tamper protection'
Write-Host '  2. Khoi dong lai may (de tat han DirectPlay)'
Write-Host '  3. Chay lai script KHONG co -ThucHien de kiem tra: phai bao "Khong tim thay gi can xoa"'
