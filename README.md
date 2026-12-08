# C 盘清理：用户须知

这份文档写给使用者本人看。技能本身的说明见 `c-drive-cleanup/SKILL.md`。

## 它能帮你做什么

- 查 C 盘的空间被谁占了，按能腾出的空间从大到小列出来；
- 告诉你哪些能清、怎么清，哪些千万别动；
- 评估把 WSL、虚拟内存、Android 模拟器等大块内容搬到 D 盘有什么影响。

## 你需要知道的

1. **它只扫描、只给建议，不会直接删东西**。要删的文件先挪到 `_待删除`，由你自己手动删。这个文件夹要建在 **D 盘**，放在 C 盘的话一点空间都腾不出来。
2. **Claude 桌面版的 `vm_bundles` 不要手动删**，要在 Claude 的设置 > This computer > System > Storage 里清。
3. **`.cache\modelscope` 不要删**，里面是你转写录音用的模型。
4. WSL 的 Ubuntu 搬到 D 盘后，**用法完全不变**，速度也一样（C 盘和 D 盘是同一块固态硬盘）。唯一要记住的是，D 盘以后不能换盘符。

## 附：第一次实际操作（2026-11-15）

- 当时 C 盘已用 289 GB，只剩 10.8 GB。
- 最大的几块：pagefile.sys 22.5 GB、WSL Ubuntu 19.8 GB、WSL ios-emu 14.2 GB、Codex 数据 13.4 GB、Claude 桌面版的 vm_bundles 9.1 GB、Android 模拟器 7.5 GB。
- 你自己删掉了 ios-emu，C 盘空间就够用了。
- Ubuntu 暂时不迁，因为桌面也放在 C 盘。以后想迁随时可以迁。
