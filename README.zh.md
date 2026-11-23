# DSH for Linux

[English](README.md) | **中文**

**DeepSeek Harness（DSH）桌面端的 Linux 社区移植版。**

DSH 官方桌面端只发布了 Windows 和 macOS 构建，上游源码里的打包目标白名单也只有 `mac-arm64`、`mac-x64`、`win-x64`。
本项目在上游 Electron 桌面壳的基础上补齐 Linux 目标，并打了一个 `.deb` 和一个便携版。

> 非官方项目：与深度求索（DeepSeek）无隶属、合作或背书关系。核心代码来自
> [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)（MIT），本项目只做 Linux 适配与打包。

![预览](docs/preview.webp)

## 特性

- 原生 Electron 窗口（不是浏览器套壳），含托盘、单实例、关窗驻留
- 官方鲸鱼图标；黄色版本仅用于桌面快捷方式以区分非官方身份
- 界面文案「DSH for Linux」，中文/英文等 8 种语言跟随系统
- 右键菜单中文化（撤销/剪切/复制/粘贴/全选）
- 中文输入：启动参数走 XWayland（`--ozone-platform=x11`）+ 软件渲染（`--disable-gpu`），
  fcitx5 经 XIM 生效，同时避免 XWayland 下 Vulkan 导致的 GPU 进程崩溃
- 关机/注销不阻塞：收到 `SIGTERM` 直接退出，并检测 KDE 注销状态放行关闭请求
- 菜单栏默认隐藏（按 `Alt` 呼出）
- 内置 `aria2` 下载插件（`resources/plugins/dsh-aria2-download`），默认未启用，附使用说明

## 安装

### Debian / Ubuntu（deb）

```bash
sudo dpkg -i deepseek-harness-*.deb
sudo apt-get -f install
```

用户级安装（免 root，解包到 `~/Applications`，自动建菜单项与桌面图标）：

```bash
bash dsh-install.sh                  # 安装
bash dsh-install.sh --uninstall      # 卸载
```

### 便携版（免安装）

```bash
tar xzf deepseek-harness-portable-*.tar.gz
cd DSH-for-Linux-Portable
./start.sh                 # 启动
./install-shortcuts.sh     # 可选：建菜单项与桌面图标
./check-dependencies.sh    # 缺库时给出对应发行版的安装命令
```

## 兼容性

- **glibc ≥ 2.28**：Ubuntu 20.04+、Debian 10+、Arch、Fedora 30+、openSUSE 15.2+
- 需要 GTK3、NSS、libXScrnSaver、libXtst、at-spi2-core、libsecret、ALSA 等常规库
- 实测：Debian 13 (trixie) + KDE Plasma 6.3 Wayland，x86_64

## 从源码构建

```bash
git clone --depth 1 https://github.com/deepseek-ai/deepseek-harness.git
cd deepseek-harness
git apply /path/to/patches/linux-port.patch

pnpm install          # Node.js >= 24.9、pnpm 11.28.5
cd apps/desktop
pnpm package:linux:x64:unsigned
```

补丁内容与英文版 README 的表格一致（35 个文件，+423/−34）。

## 已知限制

- 未签名、无自动更新，升级需手动下载新包
- 仅 x86_64；ARM64 需另行构建
- 上游仍是 alpha（`0.2.3-alpha.1`），接口可能变化
- 内置插件需要系统已安装 `aria2c`

## 许可

上游与本地改动均以 MIT 发布，见 [LICENSE](LICENSE)。「DeepSeek Harness」是深度求索的商标，此处仅用于说明兼容性与来源。
