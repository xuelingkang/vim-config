" MacVim 配色 = Ghostty 实际渲染值（从截图逐组采集）
"
" 根因：终端里 dracula 用的是 256 色号（cterm），Ghostty 把色号渲染成具体 RGB；
"       GUI 里用的是 dracula 的十六进制值。两套数值本来就不同，例如背景：
"       色号 236 → 48,48,48   而 GUI #282A36 → 40,42,54。
" 本文件把每个色号在 Ghostty 里的实际渲染值写成 GUI 颜色，两边视觉一致。

set background=dark

" ---------- 字体（对齐 Ghostty：JetBrainsMono Nerd Font，字号按下表调）----------
let &guifont = "JetBrainsMono Nerd Font:h15"
let &guifontwide = "JetBrainsMono Nerd Font:h15"
set linespace=0
set antialias
" 实测：Ghostty 汉字宽 64px，MacVim h14 约 63.5px，尺寸一致。
" 注意：不要加 Medium/Bold 字重后缀，本机 Nerd Font 包没有这些变体，
" MacVim 会回退到替代字体，字形和字距都会变形。

" ---------- dracula 基础色（覆盖 link 源，语法组自动跟随）----------
hi DraculaFg            guifg=#DADADA
hi DraculaComment       guifg=#5F5FAA
hi DraculaGreen         guifg=#A6FFAE
hi DraculaPurple        guifg=#A989F8
hi DraculaPink          guifg=#EF8DD3
hi DraculaCyan          guifg=#8BE9FD
hi DraculaOrange        guifg=#F2CA44
hi DraculaRed           guifg=#EC6765
hi DraculaYellow        guifg=#FFFF97
hi DraculaSubtle        guifg=#444444 guibg=NONE
hi DraculaSelection     guibg=#4E4E4E
hi DraculaBgLight       guibg=#3A3A3A
hi DraculaBgLighter     guibg=#444444
hi DraculaBgDark        guibg=#262626
hi DraculaBgDarker      guibg=#1C1C1C
hi DraculaBoundary      guifg=#5F5FAA guibg=#262626
hi DraculaWinSeparator  guifg=#5F5FAA guibg=#262626
hi DraculaSearch        guifg=#A6FFAE guibg=#303030
hi DraculaTodo          guifg=#8BE9FD guibg=#303030
hi DraculaError         guifg=#EC6765 guibg=NONE

" ---------- 界面组（有些语法直接 hi，不靠 link）----------
hi Normal       guibg=#303030 guifg=#DADADA
hi NonText      guibg=#303030 guifg=#444444
hi EndOfBuffer  guibg=#303030 guifg=#444444
hi LineNr       guibg=#303030 guifg=#5F5FAA
hi CursorLineNr guibg=#444444 guifg=#FFFF97
hi CursorLine   guibg=#444444
hi CursorColumn guibg=#444444
hi Cursor       guibg=#DADADA guifg=#303030
hi Visual       guibg=#4E4E4E guifg=NONE
hi Yank         guibg=#4E4E4E guifg=NONE
hi Search       guibg=#A6FFAE guifg=#303030
hi IncSearch    guibg=#F2CA44 guifg=#303030
hi MatchParen   guibg=#444444 guifg=#A6FFAE
hi StatusLine   guibg=#444444 guifg=#DADADA
hi StatusLineNC guibg=#3A3A3A guifg=#5F5FAA
hi VertSplit    guibg=#303030 guifg=#444444
hi TabLine      guibg=#262626 guifg=#5F5FAA
hi TabLineSel   guibg=#303030 guifg=#DADADA
hi TabLineFill  guibg=#262626
hi Pmenu        guibg=#262626 guifg=#DADADA
hi PmenuSel     guibg=#4E4E4E guifg=#DADADA
hi PmenuSbar    guibg=#262626
hi PmenuThumb   guibg=#4E4E4E
hi Folded       guibg=#262626 guifg=#5F5FAA
hi FoldColumn   guibg=#303030 guifg=#5F5FAA
hi SignColumn   guibg=#303030 guifg=#5F5FAA
hi ColorColumn  guibg=#262626

" ---------- 语法组 ----------
hi Comment      guifg=#5F5FAA
hi Constant     guifg=#A989F8
hi Number       guifg=#A989F8
hi Boolean      guifg=#A989F8
hi String       guifg=#FFFF97
hi Character    guifg=#FFFF97
hi Function     guifg=#8EFC94
hi Statement    guifg=#EF8DD3
hi Keyword      guifg=#EF8DD3
hi Conditional  guifg=#EF8DD3
hi Repeat       guifg=#EF8DD3
hi Operator     guifg=#EF8DD3
hi Exception    guifg=#EF8DD3
hi Type         guifg=#8BE9FD
hi StorageClass guifg=#8BE9FD
hi Structure    guifg=#8BE9FD
hi Typedef      guifg=#8BE9FD
hi PreProc      guifg=#EF8DD3
hi Special      guifg=#F2CA44
hi Identifier   guifg=#DADADA
hi Error        guifg=#EC6765 guibg=#303030
hi Todo         guibg=#FFFF97 guifg=#303030
