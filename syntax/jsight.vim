" syntax/jsight.vim
" Vim syntax file
" Language: JSight API 0.3
" Maintainer: 39george
" Latest Revision: 2024-12-07

if exists("b:current_syntax")
  finish
endif

" JSight is case-sensitive
syntax case match

" --------------------------------------------------------
" COMMENTS & ANNOTATIONS
" --------------------------------------------------------

" TODO inside comments
syntax keyword jsightTodo TODO todo Todo contained

" Block COMMENT: ### ... ### (multiline)
syntax region jsightCommentBlock start="^\s*###" end="###" keepend contains=jsightTodo

" Single-line COMMENT: # ... (from start/indent)
syntax match jsightCommentLine "^\s*#.*$" contains=jsightTodo

" ANNOTATIONS (not user comments)
syntax match  jsightAnnotationLine  "//.*$" contains=jsightTodo
syntax region jsightAnnotationBlock start="/\*" end="\*/" contains=jsightTodo

" --------------------------------------------------------
" DESCRIPTION (Markdown) — without inner comments
" --------------------------------------------------------

" Opt 1: Description with implicit parentheses:
" Description
" (
"   markdown...
" )
syntax region jsightDescriptionParen matchgroup=jsightInnerDirective start="^\s*Description\_s*(" end="^\s*)\s*$" keepend contains=NONE

" Opt 2: Description without parentheses:
" Description
"   markdown...
" 200 [@cat]
syntax region jsightDescriptionBlock matchgroup=jsightInnerDirective start="^\s*Description\(\s*#.*\)\=$" end="^\s*\(JSIGHT\|INFO\|SERVER\|MACRO\|PASTE\|INCLUDE\|URL\|TYPE\|ENUM\|TAG\|Tags\|GET\|POST\|PUT\|PATCH\|DELETE\|BaseUrl\|Title\|Version\|Request\|Headers\|Query\|Path\|Body\|Protocol\|Method\|Params\|Result\|[0-9][0-9][0-9]\)\>" keepend contains=NONE

" --------------------------------------------------------
" ROOT-LEVEL DIRECTIVES & GENERAL KEYWORDS
" --------------------------------------------------------

" Root-level directives
syntax keyword jsightRootDirective JSIGHT INFO SERVER MACRO PASTE INCLUDE URL TYPE ENUM TAG Tags

" HTTP methods
syntax keyword jsightHttpMethod GET POST PUT PATCH DELETE

" Inner directives
syntax keyword jsightInnerDirective BaseUrl Title Version Request Headers Query Path Body Protocol Method Params Result

" Notations & query formats
syntax keyword jsightNotation jsight regex any empty htmlFormEncoded noFormat

" JSON-RPC protocol name
syntax match jsightProtocolName "json-rpc-2\.0"

" --------------------------------------------------------
" PATHS, URLS, METHODS, STATUS CODES
" --------------------------------------------------------

" Path parameters {id}
syntax region jsightPathParam start="{" end="}" contained

" Path segment /cats, /cats/{id}
syntax match jsightPath "/[^/\*\s]*" contained contains=jsightPathParam

" URL /cats/{id}
syntax match jsightUrlLine "^\s*URL\>\s\+\S\+" contains=jsightRootDirective,jsightPath,jsightPathParam,jsightAnnotationLine

" GET /cats, POST /dogs/{id}, ...
syntax match jsightMethodLine "^\s*\(GET\|POST\|PUT\|PATCH\|DELETE\)\>\s\+\S\+" contains=jsightHttpMethod,jsightPath,jsightPathParam,jsightAnnotationLine

" Inner method (inside URL): GET, POST, ...
syntax match jsightMethodInner "^\s*\(GET\|POST\|PUT\|PATCH\|DELETE\)\>" contains=jsightHttpMethod,jsightAnnotationLine

" HTTP status codes 200, 404 etc
syntax match jsightStatusCode "^\s*\d\d\d\>"

" --------------------------------------------------------
" USER NAMES / TYPES / MACROS / TAGS (@cat, @dog, @errorResponses)
" --------------------------------------------------------

syntax match jsightUserName "@[A-Za-z_][A-Za-z0-9_]*"

" TYPE @cat ...
syntax match jsightTypeDef "^\s*TYPE\s\+@[A-Za-z_][A-Za-z0-9_]*" contains=jsightRootDirective,jsightUserName

" MACRO @name
syntax match jsightMacroDef "^\s*MACRO\s\+@[A-Za-z_][A-Za-z0-9_]*" contains=jsightRootDirective,jsightUserName

" PASTE @name
syntax match jsightPasteUse "^\s*PASTE\s\+@[A-Za-z_][A-Za-z0-9_]*" contains=jsightRootDirective,jsightUserName

" SERVER @name
syntax match jsightServerDef "^\s*SERVER\s\+@[A-Za-z_][A-Za-z0-9_]*" contains=jsightRootDirective,jsightUserName

" TAG @tag
syntax match jsightTagDef "^\s*TAG\s\+@[A-Za-z_][A-Za-z0-9_]*" contains=jsightRootDirective,jsightUserName

" Tags @tag1 @tag2 ...
syntax match jsightTagsUse "^\s*Tags\>\s\+@[A-Za-z_][A-Za-z0-9_ \t]*" contains=jsightRootDirective,jsightUserName

" --------------------------------------------------------
" STRINGS, REGEX, NUMBERS, LITERALS
" --------------------------------------------------------

" Strings "..."
syntax region jsightString start=+"+ skip=+\\."+ end=+"+

" Regex lines (Body regex / ... )
syntax match jsightRegex "^\s*/.*/"

" Numbers / booleans / null
syntax match   jsightNumber  "\<\d\+\>"
syntax keyword jsightBoolean true false
syntax keyword jsightNull    null

" --------------------------------------------------------
" SIMPLE JSON / JSight Schema HIGHLIGHT (approximate)
" --------------------------------------------------------

" JSON object { ... }
syntax region jsightJsonObject start="{" end="}" fold transparent contains=jsightJsonKey,jsightString,jsightNumber,jsightBoolean,jsightNull,jsightUserName,jsightAnnotationLine,jsightAnnotationBlock

" JSON array [ ... ]
syntax region jsightJsonArray start="\[" end="\]" fold transparent contains=jsightJsonKey,jsightString,jsightNumber,jsightBoolean,jsightNull,jsightUserName,jsightAnnotationLine,jsightAnnotationBlock

" "key":
syntax match jsightJsonKey "\"[^\"]*\"\s*:" contained contains=jsightString

" --------------------------------------------------------
" HIGHLIGHT LINKS
" --------------------------------------------------------

hi def link jsightCommentLine       Comment
hi def link jsightCommentBlock      Comment
hi def link jsightAnnotationLine    Comment
hi def link jsightAnnotationBlock   Comment
hi def link jsightTodo              Todo

hi def link jsightRootDirective     Statement
hi def link jsightHttpMethod        Function
hi def link jsightInnerDirective    PreProc
hi def link jsightStatusCode        Constant
hi def link jsightNotation          Type
hi def link jsightProtocolName      Type

hi def link jsightPath              Underlined
hi def link jsightPathParam         Special
hi def link jsightUrlLine           Statement
hi def link jsightMethodLine        Statement
hi def link jsightMethodInner       Statement

hi def link jsightUserName          Type
hi def link jsightTypeDef           Type
hi def link jsightMacroDef          Identifier
hi def link jsightPasteUse          Identifier
hi def link jsightServerDef         Identifier
hi def link jsightTagDef            Identifier
hi def link jsightTagsUse           Identifier

hi def link jsightString            String
hi def link jsightRegex             String
hi def link jsightNumber            Number
hi def link jsightBoolean           Boolean
hi def link jsightNull              Constant

hi def link jsightJsonKey           Label
hi def link jsightJsonObject        NONE
hi def link jsightJsonArray         NONE

hi def link jsightDescriptionBlock  String
hi def link jsightDescriptionParen  String

let b:current_syntax = "jsight"
