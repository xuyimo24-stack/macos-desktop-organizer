<div align="center">

<img src="assets/Organizer.png" alt="Desktop Organizer icon" width="160">

# 桌面整理 · Desktop Organizer

**One click. A clearer Mac desktop.**

一键把桌面图标按位置与格式整理成两侧布局，不搬动任何真实文件。

</div>

## Features / 功能

- 左侧：真实文件夹按名称自然排序，顶部留出系统小组件区域。
- 右侧：按文件扩展名精确分组，同格式尽量集中在同一列；3D 模型、文档、图片、音视频、压缩包等依次归类。
- 中间保留留白；根据主屏幕可用空间计算行列数量。
- 空间不足时给出提示，不把图标挤到屏幕外，不删除或移动任何文件。
- 仅通过 Finder 调整桌面图标位置，不修改文件名或内容，不联网，不依赖 AI/API。
- 支持恢复上一次整理前的图标位置；位置记录仅保存在本机。

## Layout / 布局示意

```
┌────────────────────────────────────────────────────────────┐
│  [widgets]                                 [3DM] [PDF]     │
│  [widgets]                                 [3MF] [PDF]     │
│  [folder] [folder]    (clear workspace)    [BLEND] [MP4]   │
│  [folder] [folder]                         [BLEND] [MP4]   │
│  [folder]                                  [HTML] [APP]    │
└────────────────────────────────────────────────────────────┘
```

## Build / 安装

在 macOS 上克隆或下载仓库后，在终端进入目录：

```bash
./scripts/build.sh
```

在 `build/` 中会生成 `桌面整理.app`，拖到「应用程序」中即可运行。首次运行时如系统询问，请允许应用控制 Finder。然后可以右键程序坞图标 → 选项 → 在程序坞中保留。

构建需要 macOS 自带 AppleScript 编译工具和命令行工具；完整 Xcode 可额外编译原生图标资源，未安装时使用仓库附带的 ICNS。签名为本地 ad-hoc 签名，不是已公证的发行版。当前已在 macOS 26.5 验证，其他 macOS 版本和多显示器布局尚未逐一测试。

## Command line / 命令行

```bash
# 预览当前桌面的排布数量、分组和容量，不移动图标
osascript src/organizer.applescript --test

# 运行整理
osascript src/organizer.applescript

# 恢复上一次整理前的图标位置
osascript src/organizer.applescript --restore
```

Finder 的桌面应允许手动排列图标；若启用了叠放或自动排序，可先关闭以显示自定义位置。

## Project structure / 项目结构

- `src/organizer.applescript` — Finder 图标布局、分类、备份与恢复逻辑。
- `src/GenerateIcon.swift` — 用 AppKit/Core Graphics 生成玻璃质感图标。
- `assets/` — 图标 PNG 和 ICNS 资源。
- `scripts/build.sh` — 生成可本地安装的 macOS App。

## Privacy / 隐私

所有操作均在本地完成。桌面文件列表与图标坐标不会上传；仓库不包含任何实际桌面文件、运行日志、位置备份或用户账号信息。
