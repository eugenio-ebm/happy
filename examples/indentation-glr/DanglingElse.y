{
module Parser where
}

%name parse
%tokentype { Char }
%indent { (Char, Int) } { fst } { snd }
%error { parseError }

%token
  'i' { 'i' }
  't' { 't' }
  'e' { 'e' }
  'x' { 'x' }
  'y' { 'y' }

%%

S :: {Tree ForestId S}
 : [E, >] { NodeS $1 }

E :: {Tree ForestId E}
 : ['i', =] [E, >] ['t', =] [E, >] ['e', =] [E, >] { NodeIfThenElse $2 $4 $6 }
 | ['i', =] [E, >] ['t', =] [E, >]                  { NodeIfThen $2 $4 }
 | ['x', =]                                         { NodeX }
 | ['y', =]                                         { NodeY }

{
data Tree a b
  = NodeS (Tree a E)
  | NodeIfThenElse (Tree a E) (Tree a E) (Tree a E)
  | NodeIfThen (Tree a E) (Tree a E)
  | NodeX
  | NodeY
  deriving Show

data S = S
data E = E

parseError :: [(Char, Int)] -> a
parseError []      = error "Parse error: unexpected end of input"
parseError (c : _) = error ("Parse error: unexpected character " ++ show c)

lexer :: String -> [[(Char, Int)]]
lexer = map (:[]) . lexWithIndent 1
  where
    lexWithIndent _ [] = []
    lexWithIndent _ ('\n':cs) = lexWithIndent 1 cs
    lexWithIndent i (' ':cs) = lexWithIndent (i + 1) cs
    lexWithIndent i ('\t':cs) = lexWithIndent (i + 1) cs
    lexWithIndent i input@(c:cs)
      | isAlpha c =
          let (word, rest) = span isAlpha input
          in (keyword word, i) : lexWithIndent (i + length word) rest
    lexWithIndent i (c:cs) = (c, i) : lexWithIndent (i + 1) cs

    keyword "if"   = 'i'
    keyword "then" = 't'
    keyword "else" = 'e'
    keyword "x"    = 'x'
    keyword "y"    = 'y'
    keyword (c:_)  = c

    isAlpha c = ('a' <= c && c <= 'z') || ('A' <= c && c <= 'Z')
}
