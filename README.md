# ghostty-config

我自用的 [Ghostty](https://ghostty.org) 配置：黑底半透明、居中标题栏、动态窗口标题，字体与配色统一为 Maple Mono NF CN + 深色主题。

## 特性

- **字体**：Maple Mono NF CN 18pt（含 Nerd Font 图标）
- **背景**：纯黑 + `background-opacity = 0.6` + `background-blur = 20`，壁纸透出但不糊成雾
- **标题栏**：macOS 26 上仍保持标题居中（`macos-titlebar-style = tabs`）
- **动态标题**：窗口标题跟随当前目录
- **交互**：鼠标移动时隐藏、选中即复制、块状光标、10000 行回滚

## 安装

### 一行安装

```bash
curl -fsSL https://raw.githubusercontent.com/MuShan-bit/ghostty-config/main/install.sh | bash
```

> 仓库目前是私有的，匿名访问 raw 链接会 404（把仓库改成 public 后上面这行即可公开使用）。私有状态下用已登录的 `gh`：
>
> ```bash
> gh api repos/MuShan-bit/ghostty-config/contents/install.sh -H "Accept: application/vnd.github.raw" | bash
> ```

脚本会备份已有配置为 `config.bak.<时间戳>`，写入新配置，并在 Ghostty 运行时自动热重载。

### 手动安装

```bash
git clone git@github.com:MuShan-bit/ghostty-config.git
mkdir -p ~/.config/ghostty
cp ghostty-config/config ~/.config/ghostty/config
```

或直接在仓库目录里执行 `./install.sh`，效果相同（会备份旧配置并尝试热重载）。

Ghostty 内按 `Cmd + Shift + ,` 重载配置。

## 依赖

字体 [Maple Mono NF CN](https://font.subf.dev/) 必须先装好，否则会回退到系统等宽字体：

```bash
brew install --cask font-maple-mono-nf-cn
```

## 配置说明

| 配置项 | 值 | 作用 |
|---|---|---|
| `font-family` / `font-size` | Maple Mono NF CN / 18 | 字体 |
| `theme` | datum (dark) | 主题调色板 |
| `background` | `#000000` | 显式覆盖主题背景，保持纯黑 |
| `background-opacity` | 0.6 | 透明度，越低越透 |
| `background-blur` | 20 | 模糊强度，柔化透进来的壁纸 |
| `macos-titlebar-style` | tabs | 自绘标题栏，使标题居中 |
| `window-padding-x/y` | 10 / 8 | 内容与窗口边缘的间距 |
| `shell-integration-features` | cursor,no-sudo,title,... | 动态标题与光标形状 |

### 为什么要 `macos-titlebar-style = tabs`

macOS 26 (Tahoe) 起，`native` / `transparent` 风格会把窗口标题左对齐到红绿灯旁，Ghostty 1.4 没有提供对齐选项（[讨论](https://github.com/ghostty-org/ghostty/discussions/9140)）。`tabs` 是 Ghostty 自绘的标题栏，能让标题重新居中，且标题栏与终端背景同色。该选项只对新窗口生效。

### 透明度调参

- 更透：`background-opacity = 0.5`，同时把 `background-blur` 调高到 30+
- 更实：`background-opacity = 0.85`
- 壁纸偏亮时不要低于 0.6，否则正文会明显发灰

## 回滚

```bash
ls ~/.config/ghostty/config.bak.*
cp ~/.config/ghostty/config.bak.<时间戳> ~/.config/ghostty/config
```
