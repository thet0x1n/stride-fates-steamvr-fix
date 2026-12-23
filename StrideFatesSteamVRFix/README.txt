FatesXR 0.1 | Experimental STRIDE: Fates compatibility mod for current SteamVR

The goal is to keep SteamVR running for the Bigscreen Beyond 2 or Valve Index.
The game's UE4 SteamVR plugin calls OpenVR. This mod substitutes OpenComposite
for the game's openvr_api.dll so those calls go through OpenXR to SteamVR.
SteamVR can still load vrclient_x64.dll internally. The test is whether using
a different input initialization path avoids the crash. No headset test yet.

INSTALL
1. Close STRIDE. Leave SteamVR on its current public release. In SteamVR
   Settings > OpenXR check that SteamVR is the active OpenXR runtime.
   If you change this selection it affects other OpenXR apps too. Record
   your previous setting so you can switch it back later.
2. Review the scripts. If Windows marks the ZIP as downloaded, right-click
   it > Properties > Unblock > Apply if you trust the contents. Extract it.
3. In Steam, right-click STRIDE: Fates > Manage > Browse local files.
   Put the whole FatesXR folder here. Check the layout below.

   STRIDE Fates\StrideStoryClient.exe
   STRIDE Fates\FatesXR\Install.cmd

4. Double-click Install.cmd. Internet access is needed. No admin rights or
   system-wide OpenComposite installation should be necessary. Wait for
   "Installed". If PowerShell blocks the script, see step 2 and extract again.
5. Start SteamVR with controllers on. Launch the game's SteamVR mode as usual.
   Keep -hmd=SteamVR if you were using it. Test head tracking, both hands,
   grab/release, jumping, turning, movement and the pause menu before playing.
   Stop if tracking, stereo rendering or controls are wrong.

UNDO
Close STRIDE and run Restore.cmd. Status.cmd shows the current DLL and backup
hashes. If necessary, Steam > Properties > Installed Files > Verify integrity
of game files restores stock files and may overwrite other game mods.
The scripts never edit SteamVR, Paks, saves or controller JSON files.
Steam game updates or verification may undo the swap.

IF IT FAILS
Save the Status.cmd output, exact error dialog, and newest opencomposite.log
under %LOCALAPPDATA%\OpenComposite\logs or next to the shipping executable.
Look for a new CrashContext.runtime-xml and UE4Minidump.dmp under
%LOCALAPPDATA%\Stride\Saved\Crashes. Note whether you reached the menu
and whether controllers worked. Logs and dumps may include private data.
If the hash check fails, keep the check intact and report the output.

TECHNICAL NOTES
The supplied report shows a null read at vrclient_x64+0x17d4bc, followed
by vrclient_x64+0x18062b and the shipping game+0x9ac8b6. The game thread
stack contains a SetActionManifest message pointing to steamvr_manifest.json.
This does not establish a malformed manifest or the first affected version.
The OpenVR DLL image size and timestamp match Valve's v1.5.17 win64 binary.
The script verifies its full SHA-256 locally before making any changes.
Target relative to the game folder
Engine\Binaries\ThirdParty\OpenVR\OpenVRv1_5_17\Win64\openvr_api.dll
Backup in the same folder with suffix .FatesXR-original

Third-party code runs inside the game. The installer downloads the x64
OpenComposite OpenXR build from the project link and checks the pinned
SHA-256 in FatesXR.ps1. A different download stops the install. The hash
checks file identity only. No third-party binaries are bundled.
https://gitlab.com/znixian/OpenOVR/-/tree/openxr
https://znix.xyz/OpenComposite/download.php?arch=x64&branch=openxr
https://github.com/ValveSoftware/openvr/tree/v1.5.17/bin/win64

Tested with PowerShell 7 on Linux in a mock installation with real DLLs.
Windows PowerShell, the game and the headset remain untested.
