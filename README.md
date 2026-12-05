# Neovim 配置与快捷键

这套配置基于 LazyVim。`<Space>` 是 Leader，`<C-…>` 是 Ctrl，`<M-…>` 和 `<A-…>` 是 Alt，`<S-…>` 是 Shift。`<CR>` 是 Enter，`<NL>` 对应 Ctrl+J。组合键里的字母沿用 Neovim 的大小写写法，`cs` 和 `cS` 这样的按键序列区分大小写。

`n` 普通模式，`x` 可视模式，`s` 选择模式，`o` 操作符等待模式，`i` 插入模式，`c` 命令行模式，`t` 终端模式。

- [安装与更新](#安装与更新)
- [功能分组](#功能分组)
- [常用和自定义](#常用和自定义)
- [全局映射](#全局映射)
- [文件类型和-lsp](#文件类型和-lsp)
- [插件窗口和补全](#插件窗口和补全)
- [查看当前实际生效的映射](#查看当前实际生效的映射)

## 安装与更新

- 使用带 LuaJIT 的 Neovim 0.12 或更新版本，以及 Git 2.23 或更新版本。首次安装需要能访问 GitHub。
- 文件搜索使用 `fd` 和 `rg`。安装 Tree-sitter 解析器需要 `tar`、`curl`、C 编译器和 `tree-sitter` CLI 0.26.1 或更新版本。
- 用 `:Mason` 查看各语言的 LSP、格式化和调试工具。按需安装对应的语言运行时。

下面的命令用独立的 `nvim-yanlien` 配置名启动，适合先在新机器上试用。

```sh
config_root="${XDG_CONFIG_HOME:-$HOME/.config}"
git clone https://github.com/YanLien/nvim.git "$config_root/nvim-yanlien"
NVIM_APPNAME=nvim-yanlien nvim
```

首次启动并完成插件安装后，运行 `:Lazy restore` 同步到仓库锁定的版本，重启后用 `:checkhealth` 检查本机依赖。要使用默认的 `nvim` 配置名，先备份现有的 `$config_root/nvim`，再克隆到该路径，之后直接运行 `nvim`。

AI 功能按需安装。使用 `Space a m` 打开 AI 会话前，在运行 Neovim 的机器上安装并登录对应 CLI，确保 `codex`、`claude` 或 `copilot` 在 `PATH` 中。Copilot 行内建议使用 Neovim 里的 `:Copilot auth` 登录。[Codex CLI](https://developers.openai.com/codex/cli/reference) · [Claude Code CLI](https://code.claude.com/docs/en/cli-reference) · [Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)

用 `:Lazy update` 更新插件后，在仓库目录运行下面的检查。检查使用临时配置和已安装的插件，覆盖启动、分屏缩放、跨仓库 Git 选择器和 AI 浮窗的打开、隐藏及恢复。AI 测试使用模拟 CLI。使用独立配置名安装时，在命令前加上 `NVIM_APPNAME=nvim-yanlien`。

```sh
sh scripts/check.sh
```

检查通过后，可以将 `lazy-lock.json` 的变更随配置一起提交。需要回到上次提交的插件版本时，先恢复对应的 `lazy-lock.json`，再运行 `:Lazy restore` 并重启。

## 功能分组

在普通模式按空格，停一下就会打开 WhichKey。接着按分组键，看这一类的操作，再按功能键。

| 前缀 | 功能 | 常用键 |
| --- | --- | --- |
| 空格 → `a` | AI | `am` 历史与新建对话，`ah` 暂时隐藏或恢复，`as` 添加上下文，`ai` 开关行内建议 |
| 空格 → `b` | 缓冲区 | `bs` 查找，`bd` 关闭，`b[` / `b]` 切换 |
| 空格 → `c` | 代码与 LSP | `cf` 格式化，`cs` 符号大纲 |
| 空格 → `d` | 调试 | `db` 断点，`dc` 启动或继续 |
| 空格 → `f` | 文件与项目 | `fe` 文件树，`ff` 找文件，`fs` Shell 浮窗，`ft` 底部终端 |
| 空格 → `g` | Git | `gd` 审阅改动，`ga` 暂存选中项，`gr` 丢弃未暂存改动 |
| 空格 → `m` | Markdown | `mp` 预览，打开 Markdown 文件后可用 |
| 空格 → `q` | 会话与退出 | `qs` 恢复会话，`qq` 退出 |
| 空格 → `s` | 搜索 | `sg` 搜项目文本，`sk` 查快捷键 |
| 空格 → `t` | 测试 | `tr` 运行光标附近的测试，`tt` 测试当前文件 |
| 空格 → `u` | 界面 | `ul` 切换行号，`uw` 切换自动折行 |
| 空格 → `w` | 窗口与标签页 | `ws` 上下分屏，`wv` 左右分屏，`wd` 关闭，`wtt` 新建标签 |
| 空格 → `x` | 诊断与列表 | `xd` 当前行诊断，`xx` 工作区诊断，`xq` Quickfix |
| 空格 → `y` | 复制路径 | `yp` 相对路径，`yP` 绝对路径 |

## 常用和自定义

缩进默认使用四列硬 Tab。文件类型和项目的 `.editorconfig` 可以覆盖默认值。`:ToggleAutoSave` 开关自动保存。自动保存只尝试写入有修改的普通文件，跳过只读缓冲区，写入失败时显示提示。

Rust 默认由 `rust-analyzer` 提供诊断。把 `vim.g.lazyvim_rust_diagnostics` 设为 `"bacon-ls"` 可切换诊断来源。[编辑器选项](lua/config/options.lua)

按 `<Space>fs` 打开项目根目录的 Shell 浮窗。输入时按 `Ctrl+/` 收起，再按 `<Space>fs` 回到原 Shell。输入 `exit` 结束 Shell 会话。

| 键位 | 操作 |
| --- | --- |
| `<Space>am` | 先选助手，再选「选择历史对话」或「新建对话」 |
| `:AISessions` | 按助手名称、编号和项目选择正在运行的会话 |
| AI 浮窗内 `Ctrl+[` / `Ctrl+]` | 切到上一个 / 下一个运行中的 AI 会话，普通模式和终端输入模式都可用 |
| `<Space>a[` / `<Space>a]` | 切到上一个 / 下一个运行中的 AI 会话 |
| `<Space>ah` | 普通模式依次按空格、`a`、`h`。在浮窗里隐藏，在编辑区恢复原会话或最近使用的运行中会话 |
| AI 浮窗内 `<C-Q>` | 暂时隐藏。终端输入模式也可用，回到编辑区后按 `<Space>ah` 恢复 |
| `<Space>as` | 给当前助手添加上下文。普通模式添加当前文件，可视模式添加选区，文件树里添加光标下的文件 |
| 终端模式 `<M-P>` | 在 Codex、Copilot CLI 或独立 Claude Code 窗口中粘贴待发送的上下文，按 Enter 提交 |
| `<Space>gd` | 查看当前编辑区或文件树所在仓库的 Git 改动 |
| `<Space>ge` | 在 Neo-tree 侧栏查看当前编辑区或文件树所在仓库的 Git 状态 |
| `<Space>gs` | 打开当前编辑区或文件树所在仓库的 Git 状态列表 |
| `<Space>aa` / `<Space>ad` | 接受 / 拒绝 Claude 的改动提案 |
| `<Space>ga` / `<Space>gr` | 在 Snacks Git Diff、Git Status 或 Neo-tree Git 状态列表中暂存 / 确认后丢弃未暂存改动 |
| `<Space>ai` | 开关 Copilot 行内补全 |
| 插入模式 `<C-L>` / `<C-J>` / `<M-L>` | 接受 Copilot 的整条建议 / 当前行 / 一个词 |
| 插入模式 `<M-[>` / `<M-]>` | 上一条 / 下一条 Copilot 建议 |
| 插入模式 `<C-E>` / `<C-K>` | 关闭行内建议和补全菜单 / 切换签名帮助 |
| `<Space>cs` / `<Space>ss` | 显示符号大纲 / 搜索当前文件的符号 |
| `<Space>cl` / `<Space>cS` | LSP 信息 / Trouble 的 LSP 定义和引用列表 |
| `<Space>dr` / `<Space>dR` | DAP REPL / Rust Debuggables，后者需挂载 Rust LSP |
| `<Space>ck` / `<Space>cR` | Rust 专用代码操作 / LSP 文件重命名，均在支持对应功能的缓冲区生效 |
| `<Space>yp` / `<Space>yP` | 复制相对路径 / 绝对路径 |
| `<Space>yt` / `<Space>yd` / `<Space>yw` | 复制文件名 / 文件所在目录 / 当前工作目录 |
| `<Space>yl` / `<Space>yL` | 复制相对路径及行号 / 再加列号 |
| `<Space>mp` | Markdown 预览，仅 Markdown 缓冲区 |
| `<C-Left>` / `<C-Right>` / `<C-Up>` / `<C-Down>` | 缩小宽度 / 扩大宽度 / 增加高度 / 减少高度 |
| `zh` / `zl` / `zj` / `zk` | Neovim 原生向左滚动 / 向右滚动 / 跳到下一处折叠 / 跳到上一处折叠 |
| `<Space>sk` | 搜索当前快捷键 |
| `<Space>fp` | 打开项目选择器。用 `Ctrl+E` 关闭，或用 `Alt+E` 切到选中的项目并打开文件浏览器 |

AI 终端使用 PATH 中的 CLI。切换会话时，当前浮窗隐藏，原进程继续运行。第一个 Claude Code 会话使用 IDE 集成，后续 Claude Code 会话以独立 CLI 运行，可用 `<Space>as` 准备上下文、`Alt+P` 粘贴。

`Ctrl+[` 需要终端把它与 `Esc` 区分开。终端发送旧式 Escape 字节时，可先按 `Ctrl+\` 再按 `Ctrl+N` 回到普通模式，然后用 `<Space>a[` 切到上一个会话，或用 `<Space>am` 打开对话菜单。使用本机的 Zellij 配置时，先确认状态栏是 `LOCKED`，非锁定模式下 `Ctrl+G` 可进入锁定模式并将 `Ctrl+N` 交给 Neovim。

「选择历史对话」打开对应 CLI 自带的历史选择器。「新建对话」直接打开一段新的聊天。Copilot 首次使用时可在浮窗中输入 `/login`，按提示在本机浏览器完成授权。[Codex CLI](https://developers.openai.com/codex/cli/reference) · [Claude Code CLI](https://code.claude.com/docs/en/cli-reference) · [Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)

AI 配置入口可以按用途查找。[会话与上下文](lua/config/ai.lua) · [插件配置](lua/plugins/ai.lua) · [命令与快捷键](plugin/ai-terminals.lua)

在 AI 提示符输入 `/exit` 并按 Enter，可正常退出 Codex、Claude Code 或 Copilot CLI。Copilot 有多个活跃会话时，`/exit` 关闭当前会话，`/exit print` 退出整个 CLI。[Codex](https://learn.chatgpt.com/docs/developer-commands?surface=cli#exit-the-cli-with-quit-or-exit) · [Claude Code](https://code.claude.com/docs/en/commands) · [Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)

暂时隐藏后，AI 进程继续运行。切换文件或项目后仍可用 `<Space>ah` 回到原会话。原会话已经结束时，这个键会找最近使用的运行中会话。已经退出的对话可以从 `<Space>am` 的「选择历史对话」找回。进程无响应时，可在它的浮窗依次按 `Ctrl+\` 和 `Ctrl+N`，再执行 `:bwipeout!` 强制关闭。

`<Space>gd` 同时显示已暂存和未暂存的改动。`<Space>ga` 暂存所选的未暂存文件或片段，保留已暂存的内容。用 `<Space>gr` 确认丢弃未暂存改动时，暂存区会保留。Snacks Git Status 会跳过未跟踪、已忽略和只有暂存改动的文件。在 Git Diff 中用 `Tab` 可以选择同一文件的多个片段，一次确认后一起丢弃。选择中包含已暂存片段时，需先取消选中这些片段。

### 跨插件通用键位

| 键位 | 操作 |
| --- | --- |
| `<C-N>` / `<C-P>` | 在补全、Snacks Picker、Telescope、Neo-tree、Aerial、Trouble、Lazy、Mason 和 Neotest 列表中选择下一项 / 上一项 |
| `<C-E>` | 取消补全或关闭上述插件窗口，也可关闭 DAP UI 浮窗 |
| `<CR>` | 打开或跳转到当前项 |
| `<Space>ws` / `<Space>wv` | 普通模式下水平 / 垂直分屏。在文件树、文件选择器和跳转列表中打开光标下的目标 |
| `<Space>wd` | 普通模式下关闭当前聚焦的分屏、侧栏或选择器。在 AI 浮窗里隐藏会话，保留进程 |
| `<C-S>` / `<C-V>` | 在 Snacks Picker、Telescope、Neo-tree、Aerial 或 Trouble 中，聚焦列表并选中一个文件或跳转目标后，水平 / 垂直分屏打开 |
| `<Space>wtt` / `<C-T>` | 在 Snacks Picker、Telescope 和 Neo-tree 中，在新标签打开选中文件。空格前缀用于普通模式 |
| `<M-P>` | 在 Snacks Picker、Telescope、Neo-tree 和 Trouble 中开关预览 |
| `<C-B>` / `<C-F>` | 在 Snacks Picker、Telescope 和 Neo-tree 中向上 / 向下滚动预览 |
| `<C-Q>` | 将 Snacks Picker 或 Telescope 的选中项送到 Trouble Quickfix。无选中项时送出全部结果 |
| `<Space>xq` / `<Space>xl` | 用 Trouble 开关 Quickfix / 位置列表 |
| `<Space>xx` / `<Space>xX` / `<Space>xt` | 工作区诊断 / 当前文件诊断 / TODO 列表 |
| `<Space>ff` / `<Space>sg` / `<Space>bs` | 找文件 / 搜文本 / 找缓冲区 |
| `<Space>fe` / `<Space>fE` | 打开项目 / 当前目录的文件树 |
| `[b` / `]b`、`[q` / `]q` | 上一个 / 下一个缓冲区、上一个 / 下一个 Quickfix 条目 |
| `gx` / `<Space>yP` | 用系统应用打开目标 / 复制绝对路径，在文件树里作用于光标下的条目 |

分屏快捷键要依次按。正在编辑或在选择器里输入时，先按 `Esc` 回到普通模式。在 Neovim 内置终端里，先按 `Ctrl+\` 再按 `Ctrl+N` 回到普通模式。关闭编辑分屏也可执行 `:close`，或按 `Ctrl+W` 再按 `c`。

普通编辑窗口里，`<Space>wtt` 新建标签，`<C-S>` 保存文件。

常用旧键位仍可使用。WhichKey 显示推荐的统一键位。

| 旧键位 | 统一入口 |
| --- | --- |
| 双空格、`<Space>/`、`<Space>,`、`<Space>:` | `<Space>ff` 找文件、`<Space>sg` 搜文本、`<Space>bs` 找缓冲区、`<Space>sc` 查命令历史 |
| `<Space>e` / `<Space>E`、`<Space>aD` | `<Space>fe` / `<Space>fE` 打开文件树、`<Space>gd` 审阅 Git 改动 |
| `<Space>fb` / `<Space>fB`、`<Space>cd` | `<Space>bs` / `<Space>bS` 查找缓冲区、`<Space>xd` 查看当前行诊断 |
| `<Space><Tab>` 下的标签操作 | `<Space>wt` 下的标签操作。双 Tab 对应 `<Space>wtt` |
| `<Space>-` / `<Space>\|` | `<Space>ws` / `<Space>wv` 上下 / 左右分屏 |
| `<Space>xQ` / `<Space>sq`、`<Space>xL` / `<Space>sl` | `<Space>xq` Quickfix、`<Space>xl` 位置列表 |
| `<Space>sd` / `<Space>sD`、`<Space>st` / `<Space>sT` | `<Space>xx` / `<Space>xX` 诊断、`<Space>xt` / `<Space>xT` TODO |
| `<Space>xS`、`<Space>uZ`、`H` / `L`、`<Space>cp` | `<Space>cs` 符号大纲、`<Space>wm` 放大窗口、`[b` / `]b` 切缓冲区、`<Space>mp` 预览 Markdown |

可以执行 `:Telescope` 直接打开 Telescope。


## 全局映射

清单来自当前配置加载后的全局映射及 Lazy 声明，包含按下时才加载的插件。保留插件原有的动作名，方便在帮助里查找。

<details open>
<summary>Leader 快捷入口</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>.` | n | Toggle Scratch Buffer | snacks.nvim |
| `<Space>?` | n | Buffer Keymaps (which-key) | which-key.nvim |
| `<Space>K` | n | Keywordprg |  |
| `<Space>L` | n | LazyVim Changelog |  |
| `<Space>S` | n | Select Scratch Buffer | snacks.nvim |
| `` <Space>` `` | n | Switch to Other Buffer |  |
| `<Space>l` | n | Lazy |  |
| `<Space>n` | n | Notification History | snacks.nvim |
| `<Space>p` | n, x | Open Yank History | yanky.nvim |
| `<Space>t` | n | +test | neotest |

</details>

<details open>
<summary>Leader a · AI</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>aa` | n | Accept diff | claudecode.nvim |
| `<Space>ad` | n | Deny diff | claudecode.nvim |
| `<Space>ah` | n | 暂时隐藏或恢复最近隐藏的 AI 会话 | |
| `<Space>ai` | n | 开关 Copilot 行内建议 | copilot |
| `<Space>am` | n | 打开 AI 对话菜单 | |
| `<Space>a[` / `<Space>a]` | n | 切换到上一个 / 下一个 AI 会话 | |
| `<Space>as` | n, x | 添加当前文件、文件树中的目标或选区 | 独立 CLI 会话用 `Alt+P` 粘贴待发送的上下文 |

</details>

<details open>
<summary>Leader b · 缓冲区</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>b[` / `<Space>b]` | n | 上一个 / 下一个缓冲区 | |
| `<Space>bS` | n | 搜索所有缓冲区 | snacks.nvim |
| `<Space>bD` | n | Delete Buffer and Window |  |
| `<Space>bP` | n | Delete Non-Pinned Buffers | bufferline.nvim |
| `<Space>bb` | n | Switch to Other Buffer |  |
| `<Space>bd` | n | Delete Buffer |  |
| `<Space>be` | n | Buffer Explorer | neo-tree.nvim |
| `<Space>bi` | n | Delete Invisible Buffers |  |
| `<Space>bj` | n | Pick Buffer | bufferline.nvim |
| `<Space>bl` | n | Delete Buffers to the Left | bufferline.nvim |
| `<Space>bo` | n | Delete Other Buffers |  |
| `<Space>bp` | n | Toggle Pin | bufferline.nvim |
| `<Space>br` | n | Delete Buffers to the Right | bufferline.nvim |
| `<Space>bs` | n | 搜索缓冲区 | snacks.nvim |

</details>

<details open>
<summary>Leader c · 代码和 LSP</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>cF` | n, x | Format Injected Langs | conform.nvim |
| `<Space>cS` | n | LSP 定义/引用 (Trouble) | trouble.nvim |
| `<Space>cf` | n, x | Format |  |
| `<Space>cm` | n | Mason | mason.nvim |
| `<Space>cs` | n | Aerial (Symbols) | aerial.nvim |

</details>

<details open>
<summary>Leader d · 调试</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>dB` | n | Breakpoint Condition | nvim-dap |
| `<Space>dC` | n | Run to Cursor | nvim-dap |
| `<Space>dO` | n | Step Over | nvim-dap |
| `<Space>dP` | n | Pause | nvim-dap |
| `<Space>da` | n | Run with Args | nvim-dap |
| `<Space>db` | n | Toggle Breakpoint | nvim-dap |
| `<Space>dc` | n | Run/Continue | nvim-dap |
| `<Space>de` | n, x | Eval | nvim-dap-ui |
| `<Space>dg` | n | Go to Line (No Execute) | nvim-dap |
| `<Space>di` | n | Step Into | nvim-dap |
| `<Space>dj` | n | Down | nvim-dap |
| `<Space>dk` | n | Up | nvim-dap |
| `<Space>dl` | n | Run Last | nvim-dap |
| `<Space>do` | n | Step Out | nvim-dap |
| `<Space>dph` | n | Toggle Profiler Highlights |  |
| `<Space>dpp` | n | Toggle Profiler |  |
| `<Space>dps` | n | Profiler Scratch Buffer | snacks.nvim |
| `<Space>dr` | n | Toggle REPL | nvim-dap |
| `<Space>ds` | n | Session | nvim-dap |
| `<Space>dt` | n | Terminate | nvim-dap |
| `<Space>du` | n | Dap UI | nvim-dap-ui |
| `<Space>dw` | n | Widgets | nvim-dap |

</details>

<details open>
<summary>Leader f · 文件、项目和终端</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>fE` | n | 当前目录文件树 | neo-tree.nvim |
| `<Space>fF` | n | Find Files (cwd) | snacks.nvim |
| `<Space>fR` | n | Recent (cwd) | snacks.nvim |
| `<Space>fT` | n | Terminal (cwd) |  |
| `<Space>fc` | n | Find Config File | snacks.nvim |
| `<Space>fe` | n | 项目文件树 | neo-tree.nvim |
| `<Space>ff` | n | Find Files (Root Dir) | snacks.nvim |
| `<Space>fg` | n | Find Files (git-files) | snacks.nvim |
| `<Space>fn` | n | New File |  |
| `<Space>fp` | n | Projects | snacks.nvim |
| `<Space>fr` | n | Recent | snacks.nvim |
| `<Space>fs` | n | 开关项目根目录的 Shell 浮窗 | snacks.nvim |
| `<Space>ft` | n | Terminal (Root Dir) |  |

</details>

<details open>
<summary>Leader g · Git</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>gB` | n, x | Git Browse (open) |  |
| `<Space>gD` | n | Git Diff (origin) | snacks.nvim |
| `<Space>gG` | n | GitUi (cwd) | mason.nvim |
| `<Space>gI` | n | GitHub Issues (all) | snacks.nvim |
| `<Space>gL` | n | Git Log (cwd) |  |
| `<Space>gP` | n | GitHub Pull Requests (all) | snacks.nvim |
| `<Space>gS` | n | Git Stash | snacks.nvim |
| `<Space>gY` | n, x | Git Browse (copy) |  |
| `<Space>ga` | n | 暂存选中改动 | Git Diff / Git Status |
| `<Space>gb` | n | Git Blame Line |  |
| `<Space>gd` | n | Review Git changes | snacks.nvim |
| `<Space>ge` | n | Git Explorer | neo-tree.nvim |
| `<Space>gg` | n | GitUi (Root Dir) | mason.nvim |
| `<Space>gi` | n | GitHub Issues (open) | snacks.nvim |
| `<Space>go` | n | Toggle mini.diff overlay | mini.diff |
| `<Space>gp` | n | GitHub Pull Requests (open) | snacks.nvim |
| `<Space>gr` | n | 确认后丢弃未暂存改动 | Git Diff / Git Status |
| `<Space>gs` | n | Git Status | snacks.nvim |

</details>

<details open>
<summary>Leader m · Markdown</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>mp` | n | 开关浏览器预览 | Markdown 缓冲区 |

</details>

<details open>
<summary>Leader q · 会话和退出</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>qS` | n | Select Session | persistence.nvim |
| `<Space>qd` | n | Don't Save Current Session | persistence.nvim |
| `<Space>ql` | n | Restore Last Session | persistence.nvim |
| `<Space>qq` | n | Quit All |  |
| `<Space>qs` | n | Restore Session | persistence.nvim |

</details>

<details open>
<summary>Leader s · 搜索</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>s"` | n | Registers | snacks.nvim |
| `<Space>s/` | n | Search History | snacks.nvim |
| `<Space>sB` | n | Grep Open Buffers | snacks.nvim |
| `<Space>sC` | n | Commands | snacks.nvim |
| `<Space>sG` | n | Grep (cwd) | snacks.nvim |
| `<Space>sH` | n | Highlights | snacks.nvim |
| `<Space>sM` | n | Man Pages | snacks.nvim |
| `<Space>sR` | n | Resume | snacks.nvim |
| `<Space>sW` | n, x | Visual selection or word (cwd) | snacks.nvim |
| `<Space>sa` | n | Autocmds | snacks.nvim |
| `<Space>sb` | n | Buffer Lines | snacks.nvim |
| `<Space>sc` | n | Command History | snacks.nvim |
| `<Space>sg` | n | Grep (Root Dir) | snacks.nvim |
| `<Space>sh` | n | Help Pages | snacks.nvim |
| `<Space>si` | n | Icons | snacks.nvim |
| `<Space>sj` | n | Jumps | snacks.nvim |
| `<Space>sk` | n | Keymaps | snacks.nvim |
| `<Space>sm` | n | Marks | snacks.nvim |
| `<Space>sn` | n | +noice | noice.nvim |
| `<Space>sna` | n | Noice All | noice.nvim |
| `<Space>snd` | n | Dismiss All | noice.nvim |
| `<Space>snh` | n | Noice History | noice.nvim |
| `<Space>snl` | n | Noice Last Message | noice.nvim |
| `<Space>snt` | n | Noice Picker (Telescope/FzfLua) | noice.nvim |
| `<Space>sp` | n | Search for Plugin Spec | snacks.nvim |
| `<Space>sr` | n, x | Search and Replace | grug-far.nvim |
| `<Space>ss` | n | Goto Symbol (Aerial) | telescope.nvim |
| `<Space>su` | n | Undotree | snacks.nvim |
| `<Space>sw` | n, x | Visual selection or word (Root Dir) | snacks.nvim |

</details>

<details open>
<summary>Leader t · 测试</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>tO` | n | Toggle Output Panel (Neotest) | neotest |
| `<Space>tS` | n | Stop (Neotest) | neotest |
| `<Space>tT` | n | Run All Test Files (Neotest) | neotest |
| `<Space>ta` | n | Attach to Test (Neotest) | neotest |
| `<Space>td` | n | Debug Nearest | nvim-dap |
| `<Space>tl` | n | Run Last (Neotest) | neotest |
| `<Space>to` | n | Show Output (Neotest) | neotest |
| `<Space>tr` | n | Run Nearest (Neotest) | neotest |
| `<Space>ts` | n | Toggle Summary (Neotest) | neotest |
| `<Space>tt` | n | Run File (Neotest) | neotest |
| `<Space>tw` | n | Toggle Watch (Neotest) | neotest |

</details>

<details open>
<summary>Leader u · 界面</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>uA` | n | Toggle Tabline |  |
| `<Space>uC` | n | Colorschemes | snacks.nvim |
| `<Space>uD` | n | Toggle Dimming |  |
| `<Space>uE` | n | Edgy Select Window | edgy.nvim |
| `<Space>uF` | n | Toggle Auto Format (Buffer) |  |
| `<Space>uG` | n | Toggle Mini Diff Signs |  |
| `<Space>uI` | n | Inspect Tree |  |
| `<Space>uL` | n | Toggle Relative Number |  |
| `<Space>uS` | n | Toggle Smooth Scroll |  |
| `<Space>uT` | n | Toggle Treesitter Highlight |  |
| `<Space>ua` | n | Toggle Animations |  |
| `<Space>ub` | n | Toggle Dark Background |  |
| `<Space>uc` | n | Toggle Conceal Level |  |
| `<Space>ud` | n | Toggle Diagnostics |  |
| `<Space>ue` | n | Edgy Toggle | edgy.nvim |
| `<Space>uf` | n | Toggle Auto Format (Global) |  |
| `<Space>ug` | n | Toggle Indent Guides |  |
| `<Space>uh` | n | Toggle Inlay Hints |  |
| `<Space>ui` | n | Inspect Pos |  |
| `<Space>ul` | n | Toggle Line Numbers |  |
| `<Space>un` | n | Dismiss All Notifications | snacks.nvim |
| `<Space>ur` | n | Redraw / Clear hlsearch / Diff Update |  |
| `<Space>us` | n | Toggle Spelling |  |
| `<Space>uw` | n | Toggle Wrap |  |
| `<Space>uz` | n | Toggle Zen Mode |  |

</details>

<details open>
<summary>Leader w · 窗口</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>wd` | n | 关闭当前窗口 |  |
| `<Space>wh` / `<Space>wj` / `<Space>wk` / `<Space>wl` | n | 聚焦左 / 下 / 上 / 右侧窗口 | |
| `<Space>wm` | n | Toggle Zoom Mode |  |
| `<Space>wo` | n | 关闭其他窗口 | |
| `<Space>ws` | n | 水平分屏 |  |
| `<Space>wv` | n | 垂直分屏 |  |
| `<Space>wtt` / `<Space>wtd` / `<Space>wto` | n | 新建 / 关闭当前 / 关闭其他标签页 | |
| `<Space>wt[` / `<Space>wt]` | n | 上一个 / 下一个标签页 | |
| `<Space>wtf` / `<Space>wtl` | n | 第一个 / 最后一个标签页 | |

</details>

<details open>
<summary>Leader x · 诊断和列表</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>xT` | n | Todo/Fix/Fixme (Trouble) | todo-comments.nvim |
| `<Space>xX` | n | 当前缓冲区诊断 (Trouble) | trouble.nvim |
| `<Space>xd` | n | 查看当前行诊断 | |
| `<Space>xl` | n | Location List (Trouble) |  |
| `<Space>xq` | n | Quickfix List (Trouble) |  |
| `<Space>xt` | n | Todo (Trouble) | todo-comments.nvim |
| `<Space>xx` | n | 诊断 (Trouble) | trouble.nvim |

</details>

<details open>
<summary>Leader y · 复制路径</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>yL` | n | Copy relative path with line and column |  |
| `<Space>yP` | n | Copy absolute file path |  |
| `<Space>yd` | n | Copy file directory |  |
| `<Space>yl` | n | Copy relative path with line |  |
| `<Space>yp` | n | Copy relative file path |  |
| `<Space>yt` | n | Copy file name |  |
| `<Space>yw` | n | Copy working directory |  |

</details>

<details open>
<summary>非 Leader 映射</summary>

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `#` | x | :help v_#-default |  |
| `%` | n | &lt;Plug&gt;(MatchitNormalForward) |  |
| `%` | o | &lt;Plug&gt;(MatchitOperationForward) |  |
| `%` | x | &lt;Plug&gt;(MatchitVisualForward) |  |
| `&` | n | :help &-default |  |
| `*` | x | :help v_star-default |  |
| `,` | i | ,&lt;C-G&gt;u |  |
| `.` | i | .&lt;C-G&gt;u |  |
| `;` | i | ;&lt;C-G&gt;u |  |
| `<C-/>` | n, t | Terminal (Root Dir) |  |
| `<C-A>` | n, x, s | Increment | dial.nvim |
| `<C-B>` | n, s, i | Scroll Backward | noice.nvim |
| `<C-Down>` | n | Decrease Window Height |  |
| `<C-F>` | n, s, i | Scroll Forward | noice.nvim |
| `<C-H>` | n | Go to Left Window |  |
| `<C-K>` | n | Go to Upper Window |  |
| `<C-L>` | n | Go to Right Window |  |
| `<C-Left>` | n | Decrease Window Width |  |
| `<C-Right>` | n | Increase Window Width |  |
| `<C-S>` | n, x, s, i | Save File |  |
| `<C-S>` | c | Toggle Flash Search | flash.nvim |
| `<C-Space>` | n, x, o | Treesitter Incremental Selection | flash.nvim |
| `<C-U>` | i | :help i_CTRL-U-default |  |
| `<C-Up>` | n | Increase Window Height |  |
| `<C-W>` | i | :help i_CTRL-W-default |  |
| `<C-W><C-D>` | n | Show diagnostics under the cursor |  |
| `<C-W><Space>` | n | Window Hydra Mode (which-key) | which-key.nvim |
| `<C-W>d` | n | Show diagnostics under the cursor |  |
| `<C-X>` | n, x, s | Decrement | dial.nvim |
| `<C-_>` | n, t | 界面提示中隐藏的别名 |  |
| `<Down>` | n, x | Down |  |
| `<Esc>` | n, s, i | Escape and Clear hlsearch |  |
| `<M-j>` | n, x, s, i | Move Down |  |
| `<M-k>` | n, x, s, i | Move Up |  |
| `<NL>` | n | Go to Lower Window |  |
| `<S-CR>` | c | Redirect Cmdline | noice.nvim |
| `<S-Tab>` | s, i | vim.snippet.jump if active, otherwise &lt;S-Tab&gt; |  |
| `<Tab>` | s, i | vim.snippet.jump if active, otherwise &lt;Tab&gt; |  |
| `<Up>` | n, x | Up |  |
| `<lt>` | x | &lt;lt&gt;gv |  |
| `<lt>P` | n | Put Before and Indent Left | yanky.nvim |
| `<lt>p` | n | Put and Indent Left | yanky.nvim |
| `=P` | n | Put Before Applying a Filter | yanky.nvim |
| `=p` | n | Put After Applying a Filter | yanky.nvim |
| `>` | x | &gt;gv |  |
| `>P` | n | Put Before and Indent Right | yanky.nvim |
| `>p` | n | Put and Indent Right | yanky.nvim |
| `@` | x | :help v_@-default |  |
| `N` | n, x, o | Prev Search Result |  |
| `P` | n, x | Put Text Before Cursor | yanky.nvim |
| `Q` | x | :help v_Q-default |  |
| `R` | x, o | Treesitter Search | flash.nvim |
| `S` | n, x, o | Flash Treesitter | flash.nvim |
| `Y` | n | :help Y-default |  |
| `[%` | n | &lt;Plug&gt;(MatchitNormalMultiBackward) |  |
| `[%` | o | &lt;Plug&gt;(MatchitOperationMultiBackward) |  |
| `[%` | x | &lt;Plug&gt;(MatchitVisualMultiBackward) |  |
| `[<C-L>` | n | :lpfile |  |
| `[<C-Q>` | n | :cpfile |  |
| `[<C-T>` | n | :ptprevious |  |
| `[<Space>` | n | Add empty line above cursor |  |
| `[A` | n | :rewind |  |
| `[B` | n | Move buffer prev | bufferline.nvim |
| `[D` | n | Jump to the first diagnostic in the current buffer |  |
| `[H` | n, x, o | First hunk |  |
| `[L` | n | :lrewind |  |
| `[N` | x | Select previous sibling node |  |
| `[P` | n | Put Indented Before Cursor (Linewise) | yanky.nvim |
| `[Q` | n | :crewind |  |
| `[T` | n | :trewind |  |
| `[a` | n | :previous |  |
| `[b` | n | Prev Buffer | bufferline.nvim |
| `[d` | n | Prev Diagnostic |  |
| `[e` | n | Prev Error |  |
| `[h` | n, x, o | Previous hunk |  |
| `[l` | n | :lprevious |  |
| `[n` | x | Select previous node |  |
| `[p` | n | Put Indented Before Cursor (Linewise) | yanky.nvim |
| `[q` | n | Previous Quickfix Item | trouble.nvim |
| `[t` | n | Previous Todo Comment | todo-comments.nvim |
| `[w` | n | Prev Warning |  |
| `[y` | n | Cycle Forward Through Yank History | yanky.nvim |
| `]%` | n | &lt;Plug&gt;(MatchitNormalMultiForward) |  |
| `]%` | o | &lt;Plug&gt;(MatchitOperationMultiForward) |  |
| `]%` | x | &lt;Plug&gt;(MatchitVisualMultiForward) |  |
| `]<C-L>` | n | :lnfile |  |
| `]<C-Q>` | n | :cnfile |  |
| `]<C-T>` | n | :ptnext |  |
| `]<Space>` | n | Add empty line below cursor |  |
| `]A` | n | :last |  |
| `]B` | n | Move buffer next | bufferline.nvim |
| `]D` | n | Jump to the last diagnostic in the current buffer |  |
| `]H` | n, x, o | Last hunk |  |
| `]L` | n | :llast |  |
| `]N` | x | Select next sibling node |  |
| `]P` | n | Put Indented After Cursor (Linewise) | yanky.nvim |
| `]Q` | n | :clast |  |
| `]T` | n | :tlast |  |
| `]a` | n | :next |  |
| `]b` | n | Next Buffer | bufferline.nvim |
| `]d` | n | Next Diagnostic |  |
| `]e` | n | Next Error |  |
| `]h` | n, x, o | Next hunk |  |
| `]l` | n | :lnext |  |
| `]n` | x | Select next node |  |
| `]p` | n | Put Indented After Cursor (Linewise) | yanky.nvim |
| `]q` | n | Next Quickfix Item | trouble.nvim |
| `]t` | n | Next Todo Comment | todo-comments.nvim |
| `]w` | n | Next Warning |  |
| `]y` | n | Cycle Backward Through Yank History | yanky.nvim |
| `a` | x, o | Around textobject |  |
| `a%` | x | &lt;Plug&gt;(MatchitVisualTextObject) |  |
| `al` | x, o | Around last textobject |  |
| `an` | x, o | Around next textobject |  |
| `g%` | n | &lt;Plug&gt;(MatchitNormalBackward) |  |
| `g%` | o | &lt;Plug&gt;(MatchitOperationBackward) |  |
| `g%` | x | &lt;Plug&gt;(MatchitVisualBackward) |  |
| `g<C-A>` | n, x | Increment | dial.nvim |
| `g<C-X>` | n, x | Decrement | dial.nvim |
| `gH` | n, x | Reset hunks |  |
| `gP` | n, x | Put Text Before Selection | yanky.nvim |
| `g[` | n, x, o | Move to left "around" |  |
| `g]` | n, x, o | Move to right "around" |  |
| `gc` | o | Comment textobject |  |
| `gc` | n, x | Toggle comment |  |
| `gcO` | n | Add Comment Above |  |
| `gcc` | n | Toggle comment line |  |
| `gco` | n | Add Comment Below |  |
| `gh` | n, x | Apply hunks |  |
| `gh` | o | Hunk range textobject |  |
| `gp` | n, x | Put Text After Selection | yanky.nvim |
| `grr` | n | vim.lsp.buf.references() |  |
| `gx` | n, x | Opens filepath or URI under cursor with the system handler (file explorer, web browser, …) |  |
| `i` | x, o | Inside textobject |  |
| `il` | x, o | Inside last textobject |  |
| `in` | x, o | Inside next textobject |  |
| `j` | n, x | Down |  |
| `k` | n, x | Up |  |
| `n` | n, x, o | Next Search Result |  |
| `p` | n, x | Put Text After Cursor | yanky.nvim |
| `r` | o | Remote Flash | flash.nvim |
| `s` | n, x, o | Flash | flash.nvim |
| `y` | n, x | Yank Text | yanky.nvim |

</details>

## 文件类型和 LSP

LSP 映射在客户端挂载后生效，带方法条件的映射还要求客户端支持对应能力。文件类型和 LSP 映射优先于全局映射。

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<Space>as` | n | Add file to selected AI assistant | Neo-tree |
| `<Space>ck` | n | Rust 专用代码操作 | rustaceanvim 挂载后 |
| `<Space>cv` | n | Select VirtualEnv | python · venv-selector.nvim |
| `<Space>dPc` | n | Debug Class | python · nvim-dap-python |
| `<Space>dPt` | n | Debug Method | python · nvim-dap-python |
| `<Space>dR` | n | Rust Debuggables | rustaceanvim 挂载后 |
| `<Space>mp` | n | Markdown Preview | markdown · markdown-preview.nvim |

| 键位 | 模式 | 操作 | 来源或条件 |
| --- | --- | --- | --- |
| `<C-K>` | i | Signature Help | 通用 LSP · signatureHelp |
| `<M-n>` | n | Next Reference | 通用 LSP · documentHighlight |
| `<M-p>` | n | Prev Reference | 通用 LSP · documentHighlight |
| `<Space>cA` | n | Source Action | 通用 LSP · codeAction |
| `<Space>cC` | n | Refresh & Display Codelens | 通用 LSP · codeLens |
| `<Space>cR` | n | Rename File | 通用 LSP · workspace/didRenameFiles, workspace/willRenameFiles |
| `<Space>ca` | n, x | Code Action | 通用 LSP · codeAction |
| `<Space>cc` | n, x | Run Codelens | 通用 LSP · codeLens |
| `<Space>ch` | n | Switch Source/Header (C/C++) | clangd |
| `<Space>cl` | n | Lsp Info | 通用 LSP |
| `<Space>co` | n | Organize Imports | 通用 LSP · codeAction |
| `<Space>cr` | n | Rename (inc-rename.nvim) | 通用 LSP · rename |
| `<Space>sS` | n | LSP Workspace Symbols | 通用 LSP · workspace/symbols |
| `<Space>ss` | n | LSP Symbols | 通用 LSP · documentSymbol |
| `K` | n | Hover | 通用 LSP |
| `[[` | n | Prev Reference | 通用 LSP · documentHighlight |
| `]]` | n | Next Reference | 通用 LSP · documentHighlight |
| `gD` | n | Goto Declaration | 通用 LSP |
| `gI` | n | Goto Implementation | 通用 LSP |
| `gK` | n | Signature Help | 通用 LSP · signatureHelp |
| `gai` | n | C[a]lls Incoming | 通用 LSP · callHierarchy/incomingCalls |
| `gao` | n | C[a]lls Outgoing | 通用 LSP · callHierarchy/outgoingCalls |
| `gd` | n | Goto Definition | 通用 LSP · definition |
| `grr` | n | References | 通用 LSP · references |
| `gy` | n | Goto T[y]pe Definition | 通用 LSP |

## 插件窗口和补全

下列窗口表列出相应缓冲区的局部映射。全局键位仍可用，窗口里同名的局部映射优先。搜索源和插件状态可以增加局部键位。

<details>
<summary>Neo-tree 文件</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `#` | n | fuzzy_sorter |
| `.` | n | set_root |
| `/` | n | fuzzy_finder |
| `<2-LeftMouse>` | n | open |
| `<BS>` | n | navigate_up |
| `<C-;>` | n | clear_selection |
| `<C-B>` | n | scroll_preview |
| `<C-E>` | n | close_window |
| `<C-F>` | n | scroll_preview |
| `<C-N>` | n | Next item |
| `<C-P>` | n | Previous item |
| `<C-R>` | n | clear_clipboard |
| `<C-S>` | n | open_split |
| `<C-T>` | n | open_tabnew |
| `<C-V>` | n | open_vsplit |
| `<C-X>` | n | clear_filter |
| `<CR>` | n | open |
| `<Esc>` | n | cancel |
| `<M-p>` | n | toggle_preview |
| `<M-s>` | n | quick_jump |
| `<S-Tab>` | n, x, s | invert_selection |
| `<Space>as` | n | Add file to selected AI assistant |
| `<Space>yP` | n | Copy Path to Clipboard |
| `<Tab>` | n, x, s | select |
| `<lt>` | n | prev_source |
| `>` | n | next_source |
| `?` | n | show_help |
| `A` | n | add_directory |
| `C` | n | close_node |
| `D` | n | fuzzy_finder_directory |
| `H` | n | toggle_hidden |
| `R` | n | refresh |
| `T` | n, x, s | trash |
| `U` | n, x, s | restore_from_trash |
| `[g` | n | prev_git_modified |
| `]g` | n | next_git_modified |
| `a` | n | add |
| `b` | n | rename_basename |
| `c` | n | copy |
| `d` | n, x, s | delete |
| `e` | n | toggle_auto_expand_width |
| `f` | n | filter_on_submit |
| `gx` | n | Open with System Application |
| `h` | n | close_node |
| `i` | n | show_file_details |
| `l` | n | open |
| `m` | n | move |
| `o` | n | show_help |
| `oc` | n | order_by_created |
| `od` | n | order_by_diagnostics |
| `og` | n | order_by_git_status |
| `om` | n | order_by_modified |
| `on` | n | order_by_name |
| `os` | n | order_by_size |
| `ot` | n | order_by_type |
| `p` | n | paste_from_clipboard |
| `q` | n | close_window |
| `r` | n | rename |
| `u` | n | undo |
| `w` | n | open_with_window_picker |
| `x` | n, x, s | cut_to_clipboard |
| `y` | n, x, s | copy_to_clipboard |
| `zM` | n | close_all_nodes |
| `zR` | n | expand_all_nodes |

</details>

<details>
<summary>Neo-tree 缓冲区</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `.` | n | set_root |
| `<2-LeftMouse>` | n | open |
| `<BS>` | n | navigate_up |
| `<C-;>` | n | clear_selection |
| `<C-B>` | n | scroll_preview |
| `<C-E>` | n | close_window |
| `<C-F>` | n | scroll_preview |
| `<C-N>` | n | Next item |
| `<C-P>` | n | Previous item |
| `<C-R>` | n | clear_clipboard |
| `<C-S>` | n | open_split |
| `<C-T>` | n | open_tabnew |
| `<C-V>` | n | open_vsplit |
| `<CR>` | n | open |
| `<Esc>` | n | cancel |
| `<M-p>` | n | toggle_preview |
| `<M-s>` | n | quick_jump |
| `<S-Tab>` | n, x, s | invert_selection |
| `<Space>as` | n | Add file to selected AI assistant |
| `<Space>yP` | n | Copy Path to Clipboard |
| `<Tab>` | n, x, s | select |
| `<lt>` | n | prev_source |
| `>` | n | next_source |
| `?` | n | show_help |
| `A` | n | add_directory |
| `C` | n | close_node |
| `R` | n | refresh |
| `T` | n, x, s | trash |
| `U` | n, x, s | restore_from_trash |
| `a` | n | add |
| `b` | n | rename_basename |
| `bd` | n | buffer_delete |
| `c` | n | copy |
| `d` | n | buffer_delete |
| `e` | n | toggle_auto_expand_width |
| `gx` | n | Open with System Application |
| `h` | n | close_node |
| `i` | n | show_file_details |
| `l` | n | open |
| `m` | n | move |
| `o` | n | show_help |
| `oc` | n | order_by_created |
| `od` | n | order_by_diagnostics |
| `om` | n | order_by_modified |
| `on` | n | order_by_name |
| `os` | n | order_by_size |
| `ot` | n | order_by_type |
| `p` | n | paste_from_clipboard |
| `q` | n | close_window |
| `r` | n | rename |
| `u` | n | undo |
| `w` | n | open_with_window_picker |
| `x` | n, x, s | cut_to_clipboard |
| `y` | n, x, s | copy_to_clipboard |
| `zM` | n | close_all_nodes |
| `zR` | n | expand_all_nodes |

</details>

<details>
<summary>Neo-tree Git 状态</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<2-LeftMouse>` | n | open |
| `<C-;>` | n | clear_selection |
| `<C-B>` | n | scroll_preview |
| `<C-E>` | n | close_window |
| `<C-F>` | n | scroll_preview |
| `<C-N>` | n | Next item |
| `<C-P>` | n | Previous item |
| `<C-R>` | n | clear_clipboard |
| `<C-S>` | n | open_split |
| `<C-T>` | n | open_tabnew |
| `<C-V>` | n | open_vsplit |
| `<CR>` | n | open |
| `<Esc>` | n | cancel |
| `<M-p>` | n | toggle_preview |
| `<M-s>` | n | quick_jump |
| `<S-Tab>` | n, x, s | invert_selection |
| `<Space>ga` | n | 暂存当前文件 |
| `<Space>gr` | n | 确认后丢弃未暂存改动 |
| `<Space>as` | n | Add file to selected AI assistant |
| `<Space>yP` | n | Copy Path to Clipboard |
| `<Tab>` | n, x, s | select |
| `<lt>` | n | prev_source |
| `>` | n | next_source |
| `?` | n | show_help |
| `A` | n | git_add_all |
| `C` | n | close_node |
| `R` | n | refresh |
| `T` | n, x, s | trash |
| `U` | n, x, s | restore_from_trash |
| `a` | n | add |
| `b` | n | rename_basename |
| `c` | n | copy |
| `d` | n, x, s | delete |
| `e` | n | toggle_auto_expand_width |
| `gU` | n | git_undo_last_commit |
| `gc` | n | git_commit |
| `gg` | n | git_commit_and_push |
| `gl` | n | git_pull |
| `gp` | n | git_push |
| `gt` | n | git_toggle_file_stage |
| `gu` | n | git_unstage_file |
| `gx` | n | Open with System Application |
| `h` | n | close_node |
| `i` | n | show_file_details |
| `l` | n | open |
| `m` | n | move |
| `o` | n | show_help |
| `oc` | n | order_by_created |
| `od` | n | order_by_diagnostics |
| `om` | n | order_by_modified |
| `on` | n | order_by_name |
| `os` | n | order_by_size |
| `ot` | n | order_by_type |
| `p` | n | paste_from_clipboard |
| `q` | n | close_window |
| `r` | n | rename |
| `u` | n | undo |
| `w` | n | open_with_window_picker |
| `x` | n, x, s | cut_to_clipboard |
| `y` | n, x, s | copy_to_clipboard |
| `zM` | n | close_all_nodes |
| `zR` | n | expand_all_nodes |

</details>

<details>
<summary>Aerial</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<2-LeftMouse>` | n, x, s, o | Jump to the symbol under the cursor |
| `<C-E>` | n, x, s, o | Close the aerial window |
| `<C-K>` | n, x, s, o | Go up one line and scroll to that symbol |
| `<C-N>` | n, x, s, o | Jump to the next symbol |
| `<C-P>` | n, x, s, o | Jump to the previous symbol |
| `<C-S>` | n, x, s, o | Jump to the symbol in a horizontal split |
| `<C-V>` | n, x, s, o | Jump to the symbol in a vertical split |
| `<CR>` | n, x, s, o | Jump to the symbol under the cursor |
| `<NL>` | n, x, s, o | Go down one line and scroll to that symbol |
| `?` | n, x, s, o | Show default keymaps |
| `H` | n, x, s, o | Recursively collapse the symbol under the cursor |
| `L` | n, x, s, o | Recursively expand the symbol under the cursor |
| `O` | n, x, s, o | Recursively toggle the symbol under the cursor open/closed |
| `[[` | n, x, s, o | Jump up the tree, moving backwards in the file |
| `]]` | n, x, s, o | Jump up the tree, moving forwards in the file |
| `h` | n, x, s, o | Collapse the symbol under the cursor |
| `l` | n, x, s, o | Expand the symbol under the cursor |
| `o` | n, x, s, o | Toggle the symbol under the cursor open/closed |
| `p` | n, x, s, o | Scroll to the symbol (stay in aerial buffer) |
| `q` | n, x, s, o | Close the aerial window |
| `zA` | n, x, s, o | Recursively toggle the symbol under the cursor open/closed |
| `zC` | n, x, s, o | Recursively collapse the symbol under the cursor |
| `zM` | n, x, s, o | Collapse all nodes in the tree |
| `zO` | n, x, s, o | Recursively expand the symbol under the cursor |
| `zR` | n, x, s, o | Expand all nodes in the tree |
| `za` | n, x, s, o | Toggle the symbol under the cursor open/closed |
| `zc` | n, x, s, o | Collapse the symbol under the cursor |
| `zm` | n, x, s, o | Decrease the fold level of the tree |
| `zo` | n, x, s, o | Expand the symbol under the cursor |
| `zr` | n, x, s, o | Increase the fold level of the tree |
| `{` | n, x, s, o | Jump to the previous symbol |
| `}` | n, x, s, o | Jump to the next symbol |

</details>

<details>
<summary>Trouble</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<2-LeftMouse>` | n | jump |
| `<C-E>` | n | close |
| `<C-N>` | n | next |
| `<C-P>` | n | prev |
| `<C-S>` | n | jump split |
| `<C-V>` | n | jump vsplit |
| `<CR>` | n | jump |
| `<Esc>` | n | cancel |
| `<LeftMouse>` | n | Lua callback |
| `<M-p>` | n | toggle preview |
| `?` | n | help |
| `R` | n | toggle refresh |
| `[[` | n | prev |
| `]]` | n | next |
| `d` | x, s | delete |
| `dd` | n | delete |
| `gb` | n | Toggle Current Buffer Filter |
| `i` | n | inspect |
| `o` | n | jump close |
| `p` | n | preview |
| `q` | n | close |
| `r` | n | refresh |
| `s` | n | Toggle Severity Filter |
| `zA` | n | Fold toggle recursive |
| `zC` | n | Fold close recursive |
| `zM` | n | fold close all |
| `zN` | n | fold enable |
| `zO` | n | Fold open recursive |
| `zR` | n | fold open all |
| `zX` | n | fold update all |
| `za` | n | Fold toggle  |
| `zc` | n | Fold close  |
| `zi` | n | fold toggle enable |
| `zm` | n | fold more |
| `zn` | n | fold disable |
| `zo` | n | Fold open  |
| `zr` | n | fold reduce |
| `zx` | n | fold update |
| `{` | n | prev |
| `}` | n | next |

</details>

<details>
<summary>Snacks Picker 输入</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `/` | n | toggle_focus |
| `<C-A>` | n, i | select_all |
| `<C-B>` | n, i | preview_scroll_up |
| `<C-C>` | i | cancel |
| `<C-D>` | n, i | list_scroll_down |
| `<C-Down>` | n, i | history_forward |
| `<C-E>` | n, i | cancel |
| `<C-F>` | n, i | preview_scroll_down |
| `<C-G>` | n, i | toggle_live |
| `<C-K>` | n, i | list_up |
| `<C-N>` | n, i | list_down |
| `<C-P>` | n, i | list_up |
| `<C-Q>` | n, i | qflist |
| `<C-R>#` | i | insert_alt |
| `<C-R>%` | i | insert_filename |
| `<C-R><C-A>` | i | insert_cWORD |
| `<C-R><C-F>` | i | insert_file |
| `<C-R><C-L>` | i | insert_line |
| `<C-R><C-P>` | i | insert_file_full |
| `<C-R><C-W>` | i | insert_cword |
| `<C-S>` | n, i | edit_split |
| `<C-T>` | n, i | tab |
| `<C-U>` | n, i | list_scroll_up |
| `<C-Up>` | n, i | history_back |
| `<C-V>` | n, i | edit_vsplit |
| `<C-W>` | i | delete word |
| `<C-W>H` | n | layout_left |
| `<C-W>J` | n | layout_bottom |
| `<C-W>K` | n | layout_top |
| `<C-W>L` | n | layout_right |
| `<CR>` | n, i | confirm |
| `<Down>` | n, i | list_down |
| `<Esc>` | n | cancel |
| `<M-c>` | n, i | toggle_cwd |
| `<M-d>` | n, i | inspect |
| `<M-f>` | n, i | toggle_follow |
| `<M-h>` | n, i | toggle_hidden |
| `<M-i>` | n, i | toggle_ignored |
| `<M-m>` | n, i | toggle_maximize |
| `<M-p>` | n, i | toggle_preview |
| `<M-r>` | n, i | toggle_regex |
| `<M-s>` | n, i | flash |
| `<M-t>` | n, i | trouble_open |
| `<M-w>` | n, i | cycle_win |
| `<NL>` | n, i | list_down |
| `<S-CR>` | n, i | pick_win, jump |
| `<S-Tab>` | n, i | select_and_prev |
| `<Tab>` | n, i | select_and_next |
| `<Up>` | n, i | list_up |
| `?` | n | toggle_help_input |
| `G` | n | list_bottom |
| `gg` | n | list_top |
| `j` | n | list_down |
| `k` | n | list_up |
| `q` | n | cancel |
| `s` | n | flash |

</details>

<details>
<summary>Snacks Picker 结果</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `/` | n | toggle_focus |
| `<2-LeftMouse>` | n | confirm |
| `<C-A>` | n | select_all |
| `<C-B>` | n | preview_scroll_up |
| `<C-D>` | n | list_scroll_down |
| `<C-E>` | n | cancel |
| `<C-F>` | n | preview_scroll_down |
| `<C-G>` | n | print_path |
| `<C-K>` | n | list_up |
| `<C-N>` | n | list_down |
| `<C-P>` | n | list_up |
| `<C-Q>` | n | qflist |
| `<C-S>` | n | edit_split |
| `<C-T>` | n | tab |
| `<C-U>` | n | list_scroll_up |
| `<C-V>` | n | edit_vsplit |
| `<C-W>H` | n | layout_left |
| `<C-W>J` | n | layout_bottom |
| `<C-W>K` | n | layout_top |
| `<C-W>L` | n | layout_right |
| `<CR>` | n | confirm |
| `<Down>` | n | list_down |
| `<Esc>` | n | cancel |
| `<M-d>` | n | inspect |
| `<M-f>` | n | toggle_follow |
| `<M-h>` | n | toggle_hidden |
| `<M-i>` | n | toggle_ignored |
| `<M-m>` | n | toggle_maximize |
| `<M-p>` | n | toggle_preview |
| `<M-w>` | n | cycle_win |
| `<NL>` | n | list_down |
| `<S-CR>` | n | pick_win, jump |
| `<S-Tab>` | n, x | select_and_prev |
| `<Tab>` | n, x | select_and_next |
| `<Up>` | n | list_up |
| `?` | n | toggle_help_list |
| `G` | n | list_bottom |
| `gg` | n | list_top |
| `i` | n | focus_input |
| `j` | n | list_down |
| `k` | n | list_up |
| `q` | n | cancel |
| `zb` | n | list_scroll_bottom |
| `zt` | n | list_scroll_top |
| `zz` | n | list_scroll_center |

</details>

<details>
<summary>Telescope 输入</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<2-LeftMouse>` | n, i | telescope\|double_mouse_click |
| `<C-/>` | i | telescope\|which_key |
| `<C-B>` | n, i | telescope\|preview_scrolling_up |
| `<C-C>` | i | telescope\|close |
| `<C-D>` | n, i | telescope\|results_scrolling_down |
| `<C-E>` | n, i | telescope\|close |
| `<C-F>` | n, i | telescope\|preview_scrolling_down |
| `<C-L>` | i | telescope\|complete_tag |
| `<C-N>` | n, i | telescope\|move_selection_next |
| `<C-P>` | n, i | telescope\|move_selection_previous |
| `<C-Q>` | n, i | telescope\|Send selected or all results to Quickfix |
| `<C-R><C-A>` | i | telescope\|insert_original_cWORD |
| `<C-R><C-F>` | i | telescope\|insert_original_cfile |
| `<C-R><C-L>` | i | telescope\|insert_original_cline |
| `<C-R><C-W>` | i | telescope\|insert_original_cword |
| `<C-S>` | n, i | telescope\|select_horizontal |
| `<C-T>` | n, i | telescope\|select_tab |
| `<C-U>` | n, i | telescope\|results_scrolling_up |
| `<C-V>` | n, i | telescope\|select_vertical |
| `<C-W>` | i | &lt;C-S-W&gt; |
| `<C-_>` | i | telescope\|which_key |
| `<CR>` | n, i | telescope\|select_default |
| `<Down>` | n, i | telescope\|move_selection_next |
| `<Esc>` | n | telescope\|close |
| `<LeftMouse>` | n, i | telescope\|mouse_click |
| `<M-f>` | n, i | telescope\|results_scrolling_left |
| `<M-k>` | n, i | telescope\|results_scrolling_right |
| `<M-p>` | n, i | telescope\|Toggle preview |
| `<NL>` | i | telescope\|nop |
| `<PageDown>` | n, i | telescope\|results_scrolling_down |
| `<PageUp>` | n, i | telescope\|results_scrolling_up |
| `<S-Tab>` | n, i | telescope\|toggle_selection + move_selection_better |
| `<Tab>` | n, i | telescope\|toggle_selection + move_selection_worse |
| `<Up>` | n, i | telescope\|move_selection_previous |
| `?` | n | telescope\|which_key |
| `G` | n | telescope\|move_to_bottom |
| `H` | n | telescope\|move_to_top |
| `L` | n | telescope\|move_to_bottom |
| `M` | n | telescope\|move_to_middle |
| `gg` | n | telescope\|move_to_top |
| `j` | n | telescope\|move_selection_next |
| `k` | n | telescope\|move_selection_previous |
| `q` | n | telescope\|close |

</details>

<details>
<summary>Snacks 终端</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<C-/>` | t | Hide Terminal |
| `<C-H>` | t | Go to Left Window |
| `<C-K>` | t | Go to Upper Window |
| `<C-L>` | t | Go to Right Window |
| `<C-_>` | t | 界面提示中隐藏的别名 |
| `<Esc>` | t | Double escape to normal mode |
| `<NL>` | t | Go to Lower Window |
| `[[` | n, x, o | Jump [count] shell prompts backward |
| `]]` | n, x, o | Jump [count] shell prompts forward |
| `gf` | n | Lua callback |
| `q` | n | hide |

</details>

<details>
<summary>Blink 插入补全</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<C-B>` | i | scroll_documentation_up → fallback |
| `<C-E>` | i | 忽略 Copilot 行内建议并取消 Blink 补全 → 原生行为 |
| `<C-F>` | i | scroll_documentation_down → fallback |
| `<C-K>` | i | show_signature → hide_signature → fallback |
| `<C-N>` | i | select_next → fallback_to_mappings |
| `<C-P>` | i | select_prev → fallback_to_mappings |
| `<C-Space>` | i | show → show_documentation → hide_documentation |
| `<C-Y>` | i | select_and_accept |
| `<CR>` | i | accept → fallback |
| `<Down>` | i | select_next → fallback |
| `<S-Tab>` | i | snippet_backward → fallback |
| `<Tab>` | i | Lua callback → fallback |
| `<Up>` | i | select_prev → fallback |

</details>

<details>
<summary>Blink 命令行补全</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `<C-E>` | c | cancel → fallback |
| `<C-N>` | c | select_next → fallback |
| `<C-P>` | c | select_prev → fallback |
| `<C-Space>` | c | show → fallback |
| `<C-Y>` | c | select_and_accept → fallback |
| `<End>` | c | hide → fallback |
| `<S-Tab>` | c | Lua callback → select_prev |
| `<Tab>` | c | show_and_insert_or_accept_single → select_next |

</details>

<details>
<summary>Mason</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `1` / `2` / `3` / `4` / `5` | n | 全部 / LSP / DAP / Linter / Formatter |
| `<C-F>` | n | 按语言过滤 |
| `<Esc>` | n | 清除搜索或过滤，也可关闭窗口 |
| `C` / `U` | n | 检查所有更新 / 更新已安装的包 |
| `<CR>` | n | 展开包信息或安装日志 |
| `i` / `u` / `c` / `X` | n | 安装 / 更新 / 检查当前包的版本 / 卸载 |
| `<C-C>` | n | 取消安装 |
| `g?` / `q` | n | 显示帮助 / 关闭界面 |

</details>

<details>
<summary>Lazy</summary>

| 键位 | 模式 | 操作 |
| --- | --- | --- |
| `H` / `I` / `U` / `S` / `X` | n | 回到列表 / 安装缺失插件 / 更新 / 同步 / 清理 |
| `C` / `L` / `R` | n | 检查更新 / 最近更新日志 / 从锁文件恢复 |
| `P` / `D` / `?` | n | 性能统计 / 调试信息 / 帮助 |
| `i` / `u` / `x` / `c` / `gl` / `r` | n | 对光标下的插件安装 / 更新 / 删除 / 检查 / 看日志 / 恢复 |
| `K` / `gx` / `d` / `<CR>` | n | 悬停信息 / 悬停别名 / 差异 / 详情 |
| `[[` / `]]` | n | 上一个 / 下一个条目 |
| `<C-S>` / `<C-F>` | n | 性能统计排序 / 过滤 |
| `<C-C>` / `q` | n | 中止任务 / 关闭界面 |

</details>

<details>
<summary>其他插件窗口与文本对象</summary>

| 使用场景 | 键位 |
| --- | --- |
| Snacks 启动画面 | `f` 找文件，`n` 新建，`t` 搜文本，`r` 最近文件，`c` 配置文件，`s` 恢复会话，`x` Lazy Extras，`l` Lazy，`q` 退出 |
| Codex、Claude Code 和 GitHub Copilot 浮窗 | `Ctrl+[` / `Ctrl+]` 切换会话。普通模式用 `<Space>am` 打开对话菜单、`<Space>ah` 暂时隐藏或恢复。终端模式用 `<C-Q>` 隐藏 |
| nvim-dap-ui | `<CR>` / 双击展开，`o` 打开，`d` 移除，`e` 编辑，`r` 发到 REPL，`t` 切换，`w` 监视。浮窗用 `<C-E>`、`q` 或 `<Esc>` 关闭 |
| Neotest Summary | `<C-N>` / `<C-P>` 下一行 / 上一行，`<C-E>` 关闭窗口，`<CR>` / 双击展开，`e` 全展开，`P` 父级，`<` / `>` 上一个 / 下一个同级，`o` / `O` 完整 / 简短输出，`a` 附加，`i` 跳到测试，`u` 停止，`r` 运行，`d` 调试，`m` 标记，`R` / `D` 运行 / 调试标记项，`M` 清除标记，`t` / `T` 设置 / 清除目标，`J` / `K` 下一个 / 上一个失败，`w` 监视，`?` 帮助 |
| Edgy 侧栏 | `<C-Right>` / `<C-Left>` 调宽 / 调窄，`<C-Up>` / `<C-Down>` 调高 / 调低 |
| mini.ai 文本对象 | 在可视或操作符等待模式按 `a` / `i`，再按对象键。配置增加 `o` 代码块，`f` 函数，`c` 类，`t` 标签，`d` 数字，`e` 按大小写划分的词，`g` 缓冲区，`u` / `U` 函数调用。在编辑器里按前缀可通过 WhichKey 浏览可用对象 |
| Neo-tree、Trouble、Aerial、Snacks Picker | 在对应窗口按 `?` 查看当前键位 |
| Telescope | 输入窗口普通模式按 `?`，插入模式按 `<C-/>` 查看当前 picker 的映射 |
| Lazy、Mason | 在对应界面按 `?` / `g?` 查看帮助 |

</details>

## 查看当前实际生效的映射

- 按 `<Space>sk` 搜索当前键位，按 `<Space>?` 看当前缓冲区的 WhichKey 列表。
- 用 `:verbose nmap <Space>cs` 查看普通模式下这个键由哪处定义。插入模式换成 `:verbose imap`，终端模式换成 `:verbose tmap`。
- 先进入插件窗口、打开目标文件类型或等待 LSP 挂载，再用 `:map <buffer>` 查看普通、可视和操作符模式的局部映射。其他模式用 `:imap <buffer>`、`:cmap <buffer>` 或 `:tmap <buffer>`。
- `:checkhealth which-key` 会列出前缀关系。Neovim 的 `gc`、`gcc`、`gco`、`gcO` 和 mini.ai 的 `a`、`i` 文本对象共享前缀，这是各自的默认操作方式。
- Neovim 原生命令可查 `:help index`，运行时配置可参考 [LazyVim 文档](https://lazyvim.github.io/installation)。
