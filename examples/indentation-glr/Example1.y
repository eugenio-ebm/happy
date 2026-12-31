{
module Parser where
}

%name parse
%tokentype { Char }
%indent { (Char, Int) } { fst } { snd }
%error { parseError }

%token
  'a' { 'a' }
  'b' { 'b' }

%%

S :: {Tree ForestId S}
 : [A, >] [A, >]     { NodeS $1 $2 }

A :: {Tree ForestId A}
 : ['a', =] [A, >]   { NodeAa $2 }
 | ['b', >=]         { NodeAb }

{
data Tree a b = NodeS (Tree a A) (Tree a A) | NodeAa (Tree a A) | NodeAb
  deriving Show

data S = S
data A = A

parseError :: [(Char, Int)] -> a
parseError []      = error "Parse error: unexpected end of input"
parseError (c : _) = error ("Parse error: unexpected character " ++ show c)

lexer :: String -> [[(Char, Int)]]
lexer = map (\(c, i) -> [(c, i)]) . lexWithIndent 0
  where
    lexWithIndent _ [] = []
    lexWithIndent i ('\n':cs) = lexWithIndent 0 cs
    lexWithIndent i (' ':cs) = lexWithIndent (i + 1) cs
    lexWithIndent i ('\t':cs) = lexWithIndent (i + 8) cs
    lexWithIndent i (c:cs) = (c, i) : lexWithIndent i cs
}
