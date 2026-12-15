let $PATH = '/opt/local/bin:' . $PATH

source ~/.commonvimrc

" 以下仅 Vim / MacVim 生效，IdeaVim 没有对应概念
" 编码：内部统一 utf-8；打开文件按此顺序探测。GB18030 是 GBK 超集，latin1 兜底必须放最后
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,gb18030,gbk,big5,latin1
set t_Co=256
syntax enable
" 终端也用 24 位色：GUI 与终端都吃 dracula 的 #hex 值，不再有 cterm 色号近似
set termguicolors
filetype plugin indent on

" 备份与撤销历史：写文件时仍由 writebackup 兜底，成功后即删，不留累积文件
set nobackup
set swapfile
set undofile
set backupdir=~/.vim/.backup//
set directory=~/.vim/.swp//
set undodir=~/.vim/.undo//

" 外观
colorscheme dracula
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#show_buffers = 1
let g:airline#extensions#tabline#show_tabs = 0
let g:airline#extensions#tabline#buffer_min_count = 2
let g:airline#extensions#tabline#formatter = 'default'
" Vim 处理终端应答（TermResponse）时会重设高亮，把 airline 建好的组清空；应答后检查并重应用一次配色
function! VimrcFixAirlineColors(...) abort
  if !exists('g:airline#themes#dracula#palette.tabline')
    return
  endif
  if !empty(synIDattr(synIDtrans(hlID('airline_a')), 'bg', 'gui'))
    return
  endif
  silent! colorscheme dracula
  silent! redrawtabline
  silent! redrawstatus
endfunction
augroup vimrcTermResponseReapply
  autocmd!
  autocmd TermResponse * ++nested call timer_start(20, 'VimrcFixAirlineColors')
augroup END

" startify 书签
let g:startify_bookmarks = [
        \ '~/.commonvimrc',
        \ '~/.vimrc',
        \ '~/.ideavimrc',
        \ '~/.gvimrc',
        \ '~/.zshrc',
        \ '~/.oh-my-zsh/custom/',
        \ '~/.oh-my-zsh/custom/lazy/',
        \]

" 复制当前文件绝对路径
nnoremap <silent> <F5> :let @+ = expand('%:p')<CR>

set timeoutlen=500

nnoremap <silent> <leader>rr :call <SID>FormatBuffer()<CR>
xnoremap <silent> <leader>rr :<C-u>call <SID>FormatRange()<CR>

let s:max_bytes = 4 * 1024 * 1024

function! s:FmtCmd(ft) abort
  let l:map = {
        \ 'json':       'jq .',
        \ 'jsonc':      'jq .',
        \ 'xml':        'xmllint --format -',
        \ 'yaml':       'yq e -P -',
        \ 'sql':        'sql-formatter -l sql',
        \ 'html':       'prettier --parser html',
        \ 'css':        'prettier --parser css',
        \ 'scss':       'prettier --parser scss',
        \ 'less':       'prettier --parser less',
        \ 'javascript': 'prettier --parser babel',
        \ 'typescript': 'prettier --parser typescript',
        \ 'vue':        'prettier --parser vue',
        \ 'markdown':   'prettier --parser markdown',
        \ }
  return get(l:map, a:ft, '')
endfunction

function! s:Report(msg) abort
  echohl WarningMsg | echo a:msg | echohl None
endfunction

function! s:FormatBuffer() abort
  let l:cmd = s:FmtCmd(&filetype)
  if empty(l:cmd)
    silent normal! gg=G
    echo '无外部格式化器，已用内置缩进'
    return
  endif

  let l:exe = split(l:cmd)[0]
  if !executable(l:exe)
    call s:Report(l:exe . ' 未找到，改用内置缩进')
    silent normal! gg=G
    return
  endif

  let l:bytes = line2byte(line('$') + 1)
  if l:bytes > s:max_bytes
    call s:Report(printf('文件 %.1f MB 超过 4 MB，跳过格式化', l:bytes / 1048576.0))
    return
  endif

  let l:input = join(getline(1, '$'), "\n") . "\n"
  let l:out = system(l:cmd, l:input)
  if v:shell_error || empty(l:out)
    let l:err = system(l:cmd . ' 2>&1 >/dev/null', l:input)
    call s:Report('格式化失败：' . strpart(substitute(l:err, '\n', ' ', 'g'), 0, 160))
    return
  endif

  let l:lines = split(l:out, "\n", 1)
  if len(l:lines) > 0 && l:lines[-1] ==# ''
    call remove(l:lines, -1)
  endif

  let l:view = winsaveview()
  silent %delete _
  silent! undojoin
  call setline(1, l:lines)
  call winrestview(l:view)
  echo printf('已格式化 %d 行', len(l:lines))
endfunction

function! s:FormatRange() abort
  let l:cmd = s:FmtCmd(&filetype)
  if empty(l:cmd)
    silent execute "normal! gv="
    return
  endif
  let l:exe = split(l:cmd)[0]
  if !executable(l:exe)
    silent execute "normal! gv="
    return
  endif

  let l:start = line("'<")
  let l:end = line("'>")
  let l:input = join(getline(l:start, l:end), "\n") . "\n"
  let l:out = system(l:cmd, l:input)
  if v:shell_error || empty(l:out)
    let l:err = system(l:cmd . ' 2>&1 >/dev/null', l:input)
    call s:Report('格式化失败：' . strpart(substitute(l:err, '\n', ' ', 'g'), 0, 160))
    return
  endif

  let l:lines = split(l:out, "\n", 1)
  if len(l:lines) > 0 && l:lines[-1] ==# ''
    call remove(l:lines, -1)
  endif
  silent execute l:start . ',' . l:end . 'delete _'
  silent! undojoin
  call append(l:start - 1, l:lines)
endfunction

" 退出编辑模式自动切换为英文输入法（平台判断统一放在 bin/input-ascii）
function! InputAscii() abort
  " <D-v>/<D-a> 等菜单动作在插入态走 i_CTRL-O（mode(1) 为 ni*），随即回到插入态，不切换
  if mode(1) =~# '^ni'
    return
  endif
  let l:script = expand('~/.vim-config/bin/input-ascii')
  if executable(l:script)
    call system(l:script)
  endif
endfunction
set ttimeoutlen=100
augroup vimrcInputAscii
  autocmd!
  autocmd InsertLeave * call InputAscii()
augroup END

" WSL 剪贴板：直通 wsl-copy/wsl-paste，不走 X11（绕开 CRLF ^M 问题）
if has("unix") && filereadable("/proc/version")
  let s:wsl_check = readfile("/proc/version")
  if join(s:wsl_check) =~ "Microsoft"
    set clipboard=
    let s:wsl_regtype = ''
    augroup vimrcWslClipboard
      autocmd!
      autocmd TextYankPost * call system('~/.vim-config/wsl-bin/wsl-copy', join(v:event.regcontents, "\n")) | let s:wsl_regtype = v:event.regtype
    augroup END
    function! WslPaste(mode) abort
      let @" = substitute(system('~/.vim-config/wsl-bin/wsl-paste'), "\r", '', 'g')
      if s:wsl_regtype ==# 'V' && @" !~ '\n$'
        let @" = @" . "\n"
      endif
      return a:mode
    endfunction
    nnoremap <expr> p WslPaste('p')
    nnoremap <expr> P WslPaste('P')
  endif
endif
