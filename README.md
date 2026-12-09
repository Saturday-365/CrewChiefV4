# Crew Chief V4 简体中文版

这是 Crew Chief 的非官方 Windows 桌面界面汉化版。基于 Britton IT Ltd 发布的 **4.19.6.0**，保留原版主程序、游戏插件及作者署名。简体中文覆盖主窗口、控制器绑定、进站与油耗设置、观察员、拉力领航员、VR 及设置帮助。

## 下载与运行

1. 从[中文发行页](https://github.com/Saturday-365/CrewChiefV4/releases/tag/v4.19.6.0-zh.1)下载 `CrewChiefV4-4.19.6.0-zh-CN.zip`。
2. 右键选择「全部解压」，在解压目录内双击 `CrewChiefV4.exe`。正常启动后，窗口标题会显示「当前配置」。
3. 首次使用时，按主窗口提示下载语音包。选好游戏、播报设备和语音识别模式后，点击「启动 Crew Chief」。已有原版配置和语音包时，程序会沿用上游的用户目录。

如果界面沿用了旧配置的语言，打开 **Properties → UI language**，填入 `zh-CN`，保存并重启。需要英语时填入 `en-GB`。若已安装同版本的 Crew Chief，也可以仅复制 [zh-CN.txt](localization/zh-CN.txt) 到程序目录的 `ui_text` 子目录，再按同样方式切换语言。

本版翻译桌面界面文字。工程师和观察员的无线电、可识别的口令及在线帮助沿用原版语言，部分直接写在上游程序中的标签和日志仍显示英文。

## 构建 Windows 发行包

在仓库根目录使用 PowerShell 运行：

```powershell
.\Build-Chinese.ps1
```

脚本从维护者 GitLab 的固定提交获取官方 MSI，核对 SHA-256，再通过 Windows Installer 的管理解包模式生成 `build-zh\CrewChiefV4-4.19.6.0-zh-CN.zip`。也可传入本地安装包路径：

```powershell
.\Build-Chinese.ps1 -InstallerPath 'D:\Downloads\CrewChiefV4-4.19.6.0.msi'
```

构建只向解包目录添加语言资源、许可和说明，并将包内的默认界面语言设为简体中文。游戏过滤条件、设置类别、控制器动作标识及语音指令保持上游定义。官方程序更新后，建议使用与新版本匹配的汉化包。

## 原作者与版本来源

- [作者的 GitHub 仓库及迁移说明](https://github.com/mrbelowski/CrewChiefV4)
- [现行 GitLab 官方源码](https://gitlab.com/mr_belowski/CrewChiefV4/-/tree/f508fff3b43ecb5e001b6c739899c48d895a7229)
- [官方使用手册和支持的游戏](https://mr_belowski.gitlab.io/CrewChiefV4/)
- [上游 MIT 许可](LICENSE-CrewChief.txt)。发行包同时保留官方 MSI 附带的第三方许可文件。

GitHub fork 保留作者迁移前的工程历史。中文发行包使用 GitLab 发布的 4.19.6.0 程序，旧版解决方案仅用于查阅历史。
