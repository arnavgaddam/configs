" Filetype detection for lexer/parser source files.
if did_filetype()
  finish
endif

augroup filetypedetect
  autocmd BufNewFile,BufRead *.flex,*.l,*.lex setfiletype flex
  autocmd BufNewFile,BufRead *.y,*.yy,*.yacc,*.bison setfiletype yacc
augroup END
