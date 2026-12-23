param([ValidateSet('Install','Restore','Status')][string]$Mode='Status')
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$dll=Join-Path $root 'Engine/Binaries/ThirdParty/OpenVR/OpenVRv1_5_17/Win64/openvr_api.dll'
$backup="$dll.FatesXR-original"
$valve='6c5e18a3c12ddb9618c1edb36cd4834115735c1f3096bd4cb2022c3593af28b8'
$oc='827ad85f3606a4dc4a8f5561a8ca69e4c6c1b5d2b9cd3315a461b9270b08242c'
$url='https://znix.xyz/OpenComposite/download.php?arch=x64&branch=openxr'
function Replace-Dll($source,$expectedOld) {
    $rollback="$dll.FatesXR-rollback-$([guid]::NewGuid())"
    [IO.File]::Replace($source,$dll,$rollback)
    if ((Digest $rollback) -eq $expectedOld -and (Digest $dll) -in @($valve,$oc)) {
        [IO.File]::Delete($rollback)
    } else { throw "Unexpected file change. Previous file retained at $rollback" }
}
function Digest($path) {
    if ([IO.File]::Exists($path)) { return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }
    return 'missing'
}
if (!(Test-Path -LiteralPath (Join-Path $root 'Stride/Binaries/Win64/StrideStoryClient-Win64-Shipping.exe') -PathType Leaf)) {
    throw 'Extract the FatesXR folder directly into STRIDE Fates, beside StrideStoryClient.exe.'
}
$current=Digest $dll
$saved=Digest $backup
Write-Host "Game folder  $root"
Write-Host "OpenVR DLL   $current"
Write-Host "Backup       $saved"
if ($env:OS -eq 'Windows_NT') {
    $xr=(Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Khronos\OpenXR\1' -ErrorAction SilentlyContinue).ActiveRuntime
    Write-Host "OpenXR       $xr"
    if ($xr -notmatch 'steamxr_win64.json$') { Write-Warning 'Check that SteamVR is the active OpenXR runtime before launching.' }
}
if ($Mode -eq 'Status') {
    if ($current -eq $valve) { Write-Host 'Stock OpenVR' }
    elseif ($current -eq $oc) { Write-Host 'OpenComposite installed' }
    else { Write-Warning 'Missing or unfamiliar DLL' }
    return
}
if (Get-Process -Name 'StrideStoryClient*' -ErrorAction SilentlyContinue) { throw 'Close STRIDE Fates first.' }
if ($Mode -eq 'Restore') {
    if ($current -eq $valve) { Write-Host 'Already stock.'; return }
    if ($saved -ne $valve -or $current -notin @($oc,'missing')) { throw 'Unexpected DLL or backup. Use Steam Verify integrity of game files to restore stock.' }
    if ($current -eq 'missing') { [IO.File]::Move($backup,$dll) }
    else { Replace-Dll $backup $oc }
    if ((Digest $dll) -ne $valve) { throw 'Restore check failed. Verify files in Steam.' }
    Write-Host 'Stock OpenVR restored.'
    return
}
if ($current -eq $oc -and $saved -eq $valve) { Write-Host 'Already installed.'; return }
if ($current -ne $valve -or $saved -notin @($valve,'missing')) { throw 'Unexpected game DLL or backup. No changes made. Check for other mods or a different game build.' }
$tmp="$dll.FatesXR-$([guid]::NewGuid()).tmp"
try {
    Write-Host "Downloading OpenComposite x64 from $url"
    [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
    $ProgressPreference='SilentlyContinue'
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp -TimeoutSec 90
    if ((Digest $tmp) -ne $oc) { throw 'OpenComposite download differs from the tested file. It may have updated. Installation cancelled.' }
    if ((Digest $dll) -ne $valve) { throw 'Game DLL changed during download.' }
    if ($saved -eq 'missing') { [IO.File]::Copy($dll,$backup) }
    if ((Digest $backup) -ne $valve) { throw 'Backup verification failed.' }
    Replace-Dll $tmp $valve
    if ((Digest $dll) -ne $oc) { throw 'Install verification failed. Verify files in Steam.' }
    Write-Host 'Installed. Start SteamVR, check OpenXR, then launch STRIDE Fates in SteamVR mode.'
} finally {
    if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) }
}
