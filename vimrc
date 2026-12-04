let $PATH = '/opt/homebrew/bin:/usr/local/bin:' . $PATH

source ~/.commonvimrc

" 编码：内部统一 utf-8；打开文件按此顺序探测。GB18030 是 GBK 超集，latin1 兜底必须放最后
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,gb18030,gbk,big5,latin1

" 保证 filetype 检测开启，否则 &filetype 为空，所有文件都会走内置缩进
if !exists("g:did_load_filetypes")
  filetype plugin indent on
endif
syntax enable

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
  call append(l:start - 1, l:lines)
endfunction

" 退出编辑模式自动切换为英文输入法
function! InputAscii()
    if has('mac')
        let l:a = system(expand("~/.vim-config/mac-bin/squirrel-mode ascii"))
    elseif has('linux')
        " WSL: 通过 weasel-mode 切换小狼毫到英文
        if join(readfile("/proc/version")) =~ "Microsoft"
            let s:weasel = expand("~/.vim-config/wsl-bin/weasel-mode")
            if executable(s:weasel)
                let l:a = system(s:weasel . " ascii")
            endif
        elseif executable('fcitx5-remote')
            let l:a = system("fcitx5-remote -c")
        endif
    endif
endfunction
set ttimeoutlen=100
autocmd InsertLeave * call InputAscii()

" WSL 剪贴板：直通 wsl-copy/wsl-paste，不走 X11（绕开 CRLF ^M 问题）
if has("unix") && filereadable("/proc/version")
  let s:wsl_check = readfile("/proc/version")
  if join(s:wsl_check) =~ "Microsoft"
    set clipboard=
    let s:wsl_regtype = ''
    autocmd TextYankPost * call system('~/.vim-config/wsl-bin/wsl-copy', join(v:event.regcontents, "\n")) | let s:wsl_regtype = v:event.regtype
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
