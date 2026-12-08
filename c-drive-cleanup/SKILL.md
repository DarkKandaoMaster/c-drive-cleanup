---
name: c-drive-cleanup
description: 在 Windows 上排查 C 盘空间被谁占了、哪些能清理、哪些不能动，并评估把大块内容（WSL 发行版的 ext4.vhdx、pagefile、休眠文件、Android 模拟器 avd、各种缓存）搬到 D 盘的利弊。附只读扫描脚本，和 2026-11-15 在本机实际扫出来的大头清单。凡是用户说 C 盘满了/变红了/空间不够、问 C 盘有什么能清理、问某个大文件夹能不能删、问 WSL/Ubuntu 能不能搬到 D 盘以及搬了有什么影响，都应使用本技能——即使用户只说了"C 盘又快满了"。
---

# C 盘清理（Windows）

## 先说结论

- **只扫描、只建议，不直接删**。要删的东西按用户的规矩挪到 `_待删除/`，而且 **`_待删除` 必须建在 D 盘**，放在 C 盘的话一点空间都腾不出来。
- **先跑 [scripts/scan.ps1](scripts/scan.ps1)**（只读）拿到当前数字，再对照下面的清单。清单是 2026-11-15 的快照，大小会变。
- **最大的几块都是"搬"而不是"删"**：WSL 磁盘、pagefile、avd。搬到 D 盘不丢数据。
- 本机的 C 盘和 D 盘是**同一块 NVMe 固态硬盘（UMIS）的两个分区**，所以搬过去速度不会变。

## 1. 扫描

```powershell
powershell -ExecutionPolicy Bypass -File <skill目录>\scripts\scan.ps1
```

脚本会输出：C/D 盘剩余空间和所在的物理盘、每个 WSL 发行版对应的 vhdx 和大小、pagefile/hiberfil 的大小，以及 `C:\`、用户目录、`AppData\Local`、`AppData\Roaming` 下最大的几项。某一项很大时，再对它单独往下钻一层。

## 2. 可以处理的（按腾出空间从大到小）

| 项目 | 2026-11-15 大小 | 做法 |
|---|---|---|
| WSL Ubuntu `%LOCALAPPDATA%\wsl\{1716fb16-...}\ext4.vhdx` | 19.8 GB | `wsl --manage Ubuntu --move D:\WSL\Ubuntu`（见第 4 节） |
| `C:\pagefile.sys` | 22.5 GB（2026-11-26 一度涨到 37 GB） | 系统设置里改到 D 盘，或者改成固定 8–16 GB。它是系统自动管理的，内存吃紧时会自己变大，C 盘空间随之忽高忽低 |
| `C:\hiberfil.sys` | 6.3 GB | `powercfg /h off`（休眠和快速启动会一起关掉） |
| `.android\avd` | 7.5 GB | 搬到 D 盘，再设环境变量 `ANDROID_AVD_HOME` |
| `%LOCALAPPDATA%\Claude-Data\...\vm_bundles` | 9.1 GB | **不要手动删**，它的 README 写明了。在 Claude 桌面版的 Settings > This computer > System > Storage 里清；没有这个选项就用 Help > Troubleshooting > Clear Cache and Restart |
| `.codex\sessions` | 6.6 GB | Codex 的会话记录。旧会话用 agent-session-archive 技能搬到 `E:\Kandao`（2026-11-26 已搬走 5.1 GB） |
| `.claude\projects` | 6.5 GB | Claude Code 的对话记录。用户把 `cleanupPeriodDays` 设成了 99999，意思是永久保留，所以不要靠自动清理。旧会话用 agent-session-archive 技能搬到 `E:\Kandao`（2026-11-26 已搬走 3.2 GB） |
| VS Code 扩展的旧版本（`.vscode\extensions`） | 约 3 GB | 同一个扩展出现两个版本号的目录，旧的那个是残留。当时是 openai.chatgpt 和 anthropic.claude-code |
| `%APPDATA%\Code\CachedExtensionVSIXs` | 1.4 GB | 扩展安装包缓存 |
| `%APPDATA%\Code\WebStorage` | 2.7 GB | 网页存储 |
| `.cache\codex-runtimes`、`huggingface`、`torch` | 3.4 GB | 用到时会重新下载 |
| pnpm / npm 缓存 | 约 2.8 GB | `pnpm store prune`、`npm cache clean --force` |
| `%LOCALAPPDATA%\Temp`、`CrashDumps` | 约 2.2 GB | 临时文件和崩溃转储 |
| `C:\Windows\WinSxS` | 9.5 GB | 管理员运行 `DISM /Online /Cleanup-Image /StartComponentCleanup`，一般能腾出 1–3 GB |

ios-emu 这个 WSL 发行版（当时 14.2 GB）用户已经自己删掉了。docker-desktop 发行版本来就在 `D:\Programs\DevEnvironments\Docker\DockerDesktopWSL`。

## 3. 不要动

- **`.cache\modelscope`**：里面有用户转写录音用的 MOSS-Transcribe-Diarize 本地模型，删了会重新下载。
- **`C:\Windows\Installer`**：删了以后很多软件就卸载不掉、也修复不了。
- **`.codex\thread_history_1.sqlite`**：Codex 正在使用。
- RoxyBrowser、钉钉、Edge 等软件的用户数据：只能在各自的设置里清。

## 4. WSL 发行版搬到 D 盘

- **命令**：`wsl --manage <发行版> --move <D盘目录>`，WSL 2.x 起支持（本机是 2.6.3）。稳妥的做法是先 `wsl --export <发行版> D:\xxx-backup.tar` 备份一份，再执行 move。
- **用法完全不变**：开始菜单图标、Windows Terminal 标签页、`wsl` 命令、`\\wsl$\Ubuntu`、`/mnt/c`、VS Code Remote-WSL、Docker、`localhost` 端口转发、Linux 里的用户和软件都照旧。迁移只改了注册表 `HKCU\...\Lxss\{GUID}\BasePath` 里登记的一个路径。
- **只有这几处会有区别**：
  1. 迁移时要先 `wsl --shutdown`，WSL 里正在跑的东西（包括 Docker）会被中断；
  2. 直接引用了 vhdx 路径的工具要改路径，比如 `Optimize-VHD`、备份软件；
  3. 重装系统时反而更好：磁盘文件在 D 盘不会被清掉，用 `wsl --import-in-place <名字> <vhdx路径>` 就能找回；
  4. D 盘不可用时（盘符变了、被 BitLocker 锁住）发行版打不开。
- **用户的决定（2026-11-15）**：暂时不迁 Ubuntu。理由是桌面也放在 C 盘，删掉 ios-emu 后空间已经够用。以后要迁的话，直接按上面的步骤做。
