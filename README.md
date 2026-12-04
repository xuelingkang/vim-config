# vim-config

个人 Vim 配置。终端 vim 与 MacVim 共用一套配置，IdeaVim 复用其中的公共部分。

## 安装

```sh
git clone --recursive git@github.com:xuelingkang/vim-config.git ~/.vim-config
mkdir -p ~/.vim
ln -s ~/.vim-config/pack ~/.vim/pack
ln -s ~/.vim-config/commonvimrc ~/.commonvimrc
ln -s ~/.vim-config/vimrc ~/.vimrc
ln -s ~/.vim-config/gvimrc ~/.gvimrc
ln -s ~/.vim-config/ideavimrc ~/.ideavimrc
mkdir -p ~/.vim/.backup ~/.vim/.swp ~/.vim/.undo
```

同步插件：

```sh
git submodule update --init --recursive
```

## 目录结构

| 路径 | 作用 |
|---|---|
| `commonvimrc` | 终端 vim、MacVim、IdeaVim 共用的基础配置：leader、缩进、外观、搜索、备份、NERDTree、startify 书签 |
| `vimrc` | vim 与 MacVim 共用：PATH、编码探测、格式化快捷键、输入法切换、WSL 剪贴板 |
| `gvimrc` | 仅 MacVim：字体与 GUI 颜色 |
| `ideavimrc` | 仅 IdeaVim：source 公共配置，映射 IntelliJ action |
| `pack/plugins/start` | 功能插件 |
| `pack/themes/start` | 配色与状态栏主题 |
| `bin/input-ascii` | 跨平台切英文输入法的包装脚本，tmux 与 IDEA External Tool 共用 |
| `mac-bin/` | macOS 输入法切换脚本（子模块） |
| `wsl-bin/` | WSL 输入法切换与剪贴板脚本（子模块） |

配置分层：`vimrc` 首行 `source ~/.commonvimrc`，公共项只维护一份；GUI 专属项（字体、窗口颜色）放 `gvimrc`，只在 MacVim 中加载。

## 依赖

```sh
brew install jq yq prettier sql-formatter
```

| 工具 | 用途 | 来源 |
|---|---|---|
| `jq` | JSON | brew |
| `xmllint` | XML | 系统自带 `/usr/bin/xmllint` |
| `yq` | YAML | brew |
| `sql-formatter` | SQL | brew（依赖 node） |
| `prettier` | HTML / CSS / SCSS / LESS / JS / TS / Vue / Markdown | brew |

`vimrc` 首行把 `/opt/homebrew/bin` 与 `/usr/local/bin` 补进 `$PATH`——从 Dock 启动的 MacVim 不继承 shell 的 PATH。

## 格式化

`<leader>rr`，leader 为空格（`commonvimrc` 中 `let mapleader=' '`）。

| filetype | 命令 |
|---|---|
| json / jsonc | `jq .` |
| xml | `xmllint --format -` |
| yaml | `yq e -P -` |
| sql | `sql-formatter -l sql` |
| html | `prettier --parser html` |
| css / scss / less | `prettier --parser <lang>` |
| javascript | `prettier --parser babel` |
| typescript | `prettier --parser typescript` |
| vue | `prettier --parser vue` |
| markdown | `prettier --parser markdown` |
| 其他 | 内置 `gg=G` |

普通模式处理整篇，可视模式只处理选中区。

保护机制：

- 工具不在 PATH → 退回 `gg=G` 并提示
- 文件超过 4 MB → 拒绝执行
- 工具报错或输出为空 → **缓冲区不做任何修改**，底部显示工具的错误输出

内容通过 stdin 传给工具，传的是 Vim 内部的 UTF-8 字符串，不读文件原始字节，因此 GBK 编码的文件也能正常格式化。

`ideavimrc` 中 `<leader>rr` 映射到 IntelliJ 的 `ReformatCode`，两端语义一致。

## 编码

```vim
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,gb18030,gbk,big5,latin1
```

打开文件按此顺序探测。GB18030 是 GBK 的超集；`latin1` 能解码任意字节，必须放在最后，否则所有文件都会被误判。

探测失败时手动指定：

```vim
:e ++enc=gbk
```

`:e ++enc=` 只改变解码方式，保存时仍按该编码写回。乱码状态下不要编辑保存，否则中文会被按错误编码写入。

## 配色与字体

终端里 dracula 使用 256 色号（`ctermfg` / `ctermbg`），由终端调色板渲染成具体 RGB；GUI 里使用 dracula 的十六进制值。两套数值不同——例如背景，色号 236 渲染为 `48,48,48`，而 GUI 的 `#282A36` 是 `40,42,54`。

`gvimrc` 按终端实际渲染值逐组设置 GUI 颜色（`Normal`、`CursorLine`、`Visual`、`LineNr`、`Pmenu`、`TabLine` 及主要语法组），使 MacVim 与终端观感一致。

字体：

```vim
let &guifont = "JetBrainsMono Nerd Font:h15"
let &guifontwide = "JetBrainsMono Nerd Font:h15"
```

本机的 JetBrainsMono Nerd Font 只有常规与粗体，没有 Medium 等中间字重。`guifont` 带不存在的字重后缀时 MacVim 会静默回退到替代字体，字形与字距都会变形。

## 输入法自动切换

离开插入模式时切换到英文输入法，按平台选择命令：

| 平台 | 机制 | 命令 |
|---|---|---|
| macOS | `squirrel-mode`（`mac-bin` 子模块） | `mac-bin/squirrel-mode ascii` |
| WSL | `weasel-mode`（`wsl-bin` 子模块） | `wsl-bin/weasel-mode ascii` |
| Linux | `fcitx5-remote` | `fcitx5-remote -c` |

### Vim

`vimrc` 定义 `InputAscii()`，由 `autocmd InsertLeave *` 调用。

### Tmux

`pane-focus-in` 钩子直接调用 `bin/input-ascii`。

### IdeaVim

`ideavimrc` 使用 `autocmd InsertLeave * :action Tool_External Tools_InputAscii` 触发 IntelliJ 外部工具，避免 shell 输出干扰界面。

IntelliJ → Settings → Tools → External Tools 中新建：

| 字段 | 值 |
|---|---|
| Name | `InputAscii` |
| Program | `$USER_HOME$/.vim-config/bin/input-ascii` |
| Arguments | 空 |
| Open console | 不勾选 |

## WSL 剪贴板

绕过 X11，直接读写 Windows 剪贴板：`wsl-bin/wsl-copy` / `wsl-bin/wsl-paste`，避免 CRLF `^M` 污染。`vimrc` 中仅当 `/proc/version` 含 `Microsoft` 时启用。

## 快捷键

公共配置（`commonvimrc`）：

| 键 | 作用 |
|---|---|
| `空格 r r` | 格式化当前文件 / 选区 |
| `空格 n t` | NERDTree 开关 |
| `//`（可视模式） | 搜索选中文本 |
| `Ctrl-L` | 清除搜索高亮 |
| `F5` | 复制当前文件绝对路径到系统剪贴板 |

IdeaVim（`ideavimrc`）：

| 键 | 作用 |
|---|---|
| `空格 r r` | Reformat Code |
| `空格 r m` | Extract Method |
| `空格 r f` / `空格 r e` | Rename File / Rename Element |
| `空格 b` / `空格 f` | Back / Forward |
| `[ [` / `] ]` | 上一个 / 下一个方法 |
| `g i` / `g d` / `g s` / `g p` | Goto Implementation / Declaration / Super Method / Select In Project View |
| `空格 v a` / `空格 v h` | Annotate / File History |

## 插件

`pack/plugins/start`：easymotion、nerdcommenter、nerdtree、startify、surround、highlightedyank、vim-tmux。

`pack/themes/start`：airline（状态栏）、dracula（配色）。

全部以 git submodule 管理，见 `.gitmodules`。

## 已知限制

- 格式化器只识别标准 SQL。ProxySQL 的 `LOAD MYSQL QUERY RULES TO RUNTIME` 这类专用语句会让 `sql-formatter` 解析失败，此时文件保持不变并显示错误，需要先注释掉那几行。
- MacVim 的状态栏由 airline 绘制，不受 `gvimrc` 中 `StatusLine` 高亮组控制。
- 超过 4 MB 的文件不做格式化，大文件在命令行处理。
