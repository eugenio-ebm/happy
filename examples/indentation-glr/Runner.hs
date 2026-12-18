module Main where

import Parser (parse)
import ParserData (lexer)

main :: IO ()
main = getLine >>= \input -> parse (lexer input) `seq` pure ()
