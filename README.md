# Crew Chief V4 简体中文版

这是 Crew Chief 的非官方 Windows 桌面界面汉化版，基于 Britton IT Ltd 发布的 **4.19.6.0**。简体中文覆盖主窗口、控制器绑定、进站与油耗设置、观察员、拉力领航员、VR 及设置帮助。

## 下载与运行

1. 从[中文发行页](https://github.com/Saturday-365/CrewChiefV4/releases/tag/v4.19.6.0-zh.2)下载 `CrewChiefV4-4.19.6.0-zh-CN.zip`。
2. 右键选择「全部解压」，在解压目录内双击 `CrewChiefV4.exe`。正常启动后，窗口标题会显示「当前配置」。
3. 首次使用时，按主窗口提示下载语音包。选好游戏、播报设备和语音识别模式后，点击「启动 Crew Chief」。已有原版配置和语音包时，程序会沿用上游的用户目录。

如果界面沿用了旧配置的语言，打开 **Properties → UI language**，填入 `zh-CN`，保存并重启。需要英语时填入 `en-GB`。若已安装同版本的 Crew Chief，也可以仅复制 [zh-CN.txt](localization/zh-CN.txt) 到程序目录的 `ui_text` 子目录，再按同样方式切换语言。

本版翻译桌面界面文字。工程师和观察员的无线电、可识别的口令及在线帮助沿用原版语言，部分直接写在上游程序中的标签和日志仍显示英文。

## 构建 Windows 发行包

在安装了 Git 的 Windows 上，从仓库根目录使用 PowerShell 运行：

```powershell
.\Build-Chinese.ps1
```

脚本从维护者 GitLab 的固定提交获取官方 MSI，核对 SHA-256，再通过 Windows Installer 的管理解包模式生成 `build-zh\CrewChiefV4-4.19.6.0-zh-CN.zip`。也可传入本地安装包路径：

```powershell
.\Build-Chinese.ps1 -InstallerPath 'D:\Downloads\CrewChiefV4-4.19.6.0.msi'
```

构建会取出官方 4.19.6.0 标签对应的 C# 源码，应用[操作列表字体补丁](localization/action-list-spacing.patch)，再用固定版本的微软 C# 编译器和 .NET Framework 4.8 引用程序集重建主程序。主窗口的「已绑定的操作」列表使用 10.5 磅微软雅黑 UI，由 Windows 按字体计算行高。此修改包含在完整构建包中，单独复制语言文件只能更新文字。

构建脚本从官方 MSI 复用嵌入资源、游戏插件和运行库，将默认界面语言设为简体中文。首次构建需要联网，下载的源码与编译工具会缓存在 `build-zh`。

## 原作者与版本来源

- [作者的 GitHub 仓库及迁移说明](https://github.com/mrbelowski/CrewChiefV4)
- [现行 GitLab 官方源码](https://gitlab.com/mr_belowski/CrewChiefV4/-/tree/f508fff3b43ecb5e001b6c739899c48d895a7229)
- [官方使用手册和支持的游戏](https://mr_belowski.gitlab.io/CrewChiefV4/)
- [上游 MIT 许可](LICENSE-CrewChief.txt)。发行包同时保留官方 MSI 附带的第三方许可文件。

GitHub fork 保留作者迁移前的工程历史。中文发行包使用 GitLab 发布的 4.19.6.0 程序，旧版解决方案仅用于查阅历史。
