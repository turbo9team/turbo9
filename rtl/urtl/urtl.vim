" Vim syntax file
" Language: Turbo9 uRTL microcode assembler (turbo9_urtl.asm, turbo9_urtl.mac)

if exists("b:current_syntax")
  finish
endif

syn case match

" //////////////////////////////////////// Operands
" All-caps words: register selects, conditions, EQU values, label references
syn match   urtlOperand     "\<\u[A-Z0-9_]*\>"
syn match   urtlOperand     "\<OP_[oX]\{8}\>"
syn match   urtlCtrlVec     "\<cv_\w\+\>"
syn match   urtlTable       "\<pg[123]_\(JTA\|JTB\|R1\|R2\|AR\)\>"
syn match   urtlNumber      "\$\x\+\>"
syn match   urtlNumber      "\<\d\+\>"

" //////////////////////////////////////// Statements
" First word on a line is a macro (micro-op field setter)
syn match   urtlMacro       "^\s*\zs\u[A-Z0-9_]*\>"
" EQU definitions in ctrl_vec blocks
syn match   urtlEquName     "^\s*\zs\w\+\ze\s\+EQU\>"
" Labels
syn match   urtlLabel       "^\s*\zs\w\+:"
" Macro name after macro_begin
syn match   urtlMacroName   "\(\<macro_begin\s\+\)\@<=\w\+"

syn keyword urtlDirective   ORG EQU INIT
syn keyword urtlDirective   macro_begin macro_end
syn keyword urtlDirective   ctrl_vec_begin ctrl_vec_end
syn keyword urtlDirective   ctrl_vec_addr_begin ctrl_vec_addr_end
syn keyword urtlDirective   microprogram_word_begin microprogram_word_end
syn keyword urtlDirective   microprogram_addr_width
syn keyword urtlDecode      decode decode_init
syn keyword urtlMacroArg    set arg
syn keyword urtlOpEnd       micro_op_end

" //////////////////////////////////////// Comments
syn keyword urtlTodo        contained TODO FIXME XXX INFO NOTE
syn match   urtlComment     ";.*$" contains=urtlTodo

" //////////////////////////////////////// Highlight links
hi def link urtlComment     Comment
hi def link urtlTodo        Todo
hi def link urtlLabel       Normal
hi def link urtlDirective   PreProc
hi def link urtlDecode      Include
hi def link urtlMacro       Statement
hi def link urtlMacroName   Function
hi def link urtlMacroArg    Keyword
hi def link urtlOpEnd       Special
hi def link urtlEquName     Identifier
hi def link urtlCtrlVec     Type
hi def link urtlTable       Type
hi def link urtlOperand     Constant
hi def link urtlNumber      Number

let b:current_syntax = "urtl"
