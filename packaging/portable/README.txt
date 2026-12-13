Sunshine - Portable Privacy-Screen Build (Windows x64)
=========================================================

No installation required. Extract anywhere and run either as a Windows Service
(recommended for lock screen / UAC support) or directly as a portable app.

Recommended: Install as Windows Service (Lock Screen & UAC Support)
------------------------------------------------------------------
1. Right-click `install_sunshine_service.bat` -> "Run as administrator"
   (or double-click and accept the UAC prompt).
   This registers `SunshineService` running as `NT AUTHORITY\SYSTEM`, enabling
   remote capture and input on the Windows lock screen and UAC prompts.
2. Open https://localhost:47990 in a browser to set your Web UI username/password
   and pair Moonlight clients.
3. Use `restart_sunshine_service.bat` after changing config, or
   `uninstall_sunshine_service.bat` before moving/deleting the folder.

Alternative: Portable User Mode (No Service)
--------------------------------------------
- Double-click `run-sunshine.bat` to launch silently in the background, or
  `run-console.bat` to view real-time console logs.
- Note: Do NOT run `run-sunshine.bat` while `SunshineService` is active, as
  both instances will compete for the same ports.
- If Moonlight cannot discover/connect to the host, run
  `scripts\firewall\add-firewall-rule.bat` as Administrator.

Privacy-Screen Options (config\sunshine.conf)
---------------------------------------------
  privacy_screen_enabled          true/false
  privacy_screen_image            path to wallpaper (PNG/JPG/BMP/GIF); defaults to
                                  privacy_wallpaper.png next to sunshine.exe
  privacy_screen_fallback_rgb     0x00RRGGBB used when no image loads
  privacy_lock_on_disable         lock workstation when privacy turns off
  privacy_lock_on_disconnect      lock workstation when last client disconnects
  privacy_hide_cursor             hide host physical cursor (MagShowSystemCursor)
  privacy_block_input             keep false so remote SendInput works properly
  privacy_settle_delay_ms         delay before painting after topology changes

Notes
-----
- Dependencies: `libpcre2-16-0.dll` and `zlib1.dll` must remain alongside
  `sunshine.exe`. All other libraries are statically linked or Windows system DLLs.
- Clean Release: No credentials, pairing state, TLS keys, or logs are included.
  Credentials and TLS certificates are generated on first startup in `config/`.
- Virtual gamepad support requires ViGEmBus driver if not already installed.

Repository: https://github.com/GePenguin/sunshine-UU (branch: feature/privacy-screen)
