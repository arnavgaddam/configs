" Lightweight Flex syntax: C/C++ prologue and actions, regex rules, and
" Flex declarations. The C/C++ portions are highlighted by the C syntax.
if exists("b:current_syntax")
  finish
endif

runtime! syntax/cpp.vim
unlet! b:current_syntax

syntax case match
syntax sync fromstart

syntax region flexPrologue start="^%{" end="^%}" keepend contains=@cPreProc,cComment,cString,cCharacter,cNumber,cConstant,cTodo
syntax region flexAction start="{" end="}" contained keepend contains=@cTop,cComment,cString,cCharacter,cNumber,cConstant,cTodo
syntax region flexRule start="^\s*\S" end=";\|$" keepend contains=flexDirective,flexMacro,flexRulePattern,flexAction,cComment,cString
syntax match flexDirective "^\s*%\%(option\|xoption\|soption\|include\|define\|s\|x\|a\|c\|e\|k\|n\|p\|pointer\|array\|class\|header\|outfile\|prefix\)\>"
syntax match flexSection "^\s*%%\s*$"
syntax match flexMacro "{[A-Za-z_][A-Za-z0-9_]*}"
syntax match flexRulePattern "^\s*\zs\S\+\ze\s\+{" contained
syntax match flexSpecial "\\.\|\[\^\=\|\]\|{[0-9, ]\+}"
syntax match flexComment "^\s*//.*$\|^\s*/\*.*\*/$"

highlight default link flexDirective Statement
highlight default link flexSection PreProc
highlight default link flexMacro Identifier
highlight default link flexRulePattern String
highlight default link flexSpecial SpecialChar
highlight default link flexComment Comment

let b:current_syntax = "flex"
