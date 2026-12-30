{
module Parser where
}

%name parse
%tokentype { Char }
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

parseError :: [Char] -> a
parseError []      = error "Parse error: unexpected end of input"
parseError (c : _) = error ("Parse error: unexpected character " ++ show c)

lexer :: String -> [[Char]]
lexer input = map (:[]) (go input)
  where
    go [] = []
    go (' ':cs) = go cs
    go ('\t':cs) = go cs
    go ('\n':cs) = go cs
    go (c:cs) = c : go cs
}
