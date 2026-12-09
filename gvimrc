" MacVim 专属设置：字体与窗口。配色由 dracula 统一提供，终端与 GUI 共用同一套 #hex 值。

set background=dark

" ---------- 字体（对齐 Ghostty：JetBrainsMono Nerd Font，字号按下表调）----------
let &guifont = "JetBrainsMono Nerd Font:h15"
let &guifontwide = "JetBrainsMono Nerd Font:h15"
set linespace=0
set antialias
" 实测：Ghostty 汉字宽 64px，MacVim h14 约 63.5px，尺寸一致。
" 注意：不要加 Medium/Bold 字重后缀，本机 Nerd Font 包没有这些变体，
" MacVim 会回退到替代字体，字形和字距都会变形。

