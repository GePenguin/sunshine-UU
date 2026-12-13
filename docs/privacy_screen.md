# Windows 隐私屏与远程锁屏（Privacy Screen & Remote Lock）

本分支为 Sunshine（Windows 10 2004+ / Windows 11）实现了物理屏幕隐私遮挡与断开自动锁屏功能：

- **物理屏幕隐私遮挡**：串流开始时，在所有物理显示器上创建全屏置顶分层窗口（`UpdateLayeredWindow`），并通过 `SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE)` 使 DWM 在 DXGI / BitBlt / WGC 捕获路径中自动排除该窗口——物理屏幕显示遮挡壁纸，Moonlight 远程画面仍正常显示桌面。
- **自定义壁纸解码**：内置动态加载的 GDI+ Flat API，支持 PNG / JPG / BMP / GIF，无额外运行库依赖。当配置路径缺失或加载失败时，自动兜底查找 `sunshine.exe` 同目录下的 `privacy_wallpaper.png`，若仍不存在则降级为纯色背景。
- **物理硬件光标隐藏**：通过 `MagShowSystemCursor(FALSE)` 隐藏宿主机物理屏幕上的鼠标光标，避免旁人通过鼠标轨迹窥视操作，同时 Moonlight 客户端正常渲染远程光标。
- **输入法候选窗防穿透**：通过 `SetWinEventHook` + 置顶守护定时器防止 IME 候选框浮到隐私遮挡层上方。
- **锁屏与 UAC 桌面穿透**：通过 `WTSRegisterSessionNotification` 感知锁屏/解锁事件；配合 Windows 系统服务（`SunshineService` / `NT AUTHORITY\SYSTEM`），可在锁屏登录界面与 UAC 提权弹窗下正常串流与控制。
- **断开自动锁屏**：支持关闭隐私屏或最后一个客户端断开时自动调用 `LockWorkStation()` 锁屏。

---

## 配置项说明（`config/sunshine.conf`）

| 配置项 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `privacy_screen_enabled` | `false`（便携包默认 `true`） | 隐私屏总开关 |
| `privacy_screen_image` | 空（便携包默认 `privacy_wallpaper.png`） | 遮挡壁纸路径（支持相对或绝对路径，支持 PNG/JPG/BMP/GIF） |
| `privacy_screen_fallback_rgb` | `0x000000` | 壁纸加载失败时的兜底纯色（`0x00RRGGBB`） |
| `privacy_hide_cursor` | `true` | 隐私屏开启期间隐藏宿主机物理光标 |
| `privacy_lock_on_disable` | `true` | 退出隐私屏时自动锁屏 |
| `privacy_lock_on_disconnect` | `false`（便携包默认 `true`） | 最后一个 Moonlight 客户端断开时自动锁屏 |
| `privacy_block_input` | `false` | 保留字段（已禁用：Win32 `BlockInput` 会拦截跨线程 `SendInput`，导致远程键鼠失效） |
| `privacy_settle_delay_ms` | `250` | 显示器拓扑切换后的绘制延迟（毫秒） |

---

## 便携版构建与打包

编译完成 `sunshine.exe` 与 `tools/sunshinesvc.exe` 后，在仓库根目录运行：

```powershell
# 生成精简便携包（自动剔除调试符号与私人配置/密钥/日志）
.\packaging\portable\build_portable_zip.ps1 -Strip
```

生成的压缩包位于 `dist\sunshine-privacy-portable-win64.zip`。

---

## 便携版推荐使用方式（系统服务模式）

为了在 Windows 锁屏登录界面与 UAC 弹窗下正常操作，推荐以系统服务方式运行：

1. 解压便携包到固定目录（如 `D:\Sunshine`）；
2. 右键以管理员身份运行 `install_sunshine_service.bat`；
3. 浏览器打开 `https://localhost:47990` 设置管理后台账号密码并配对 Moonlight；
4. 修改配置后运行 `restart_sunshine_service.bat` 生效；如需移动或删除目录，请先运行 `uninstall_sunshine_service.bat`。
