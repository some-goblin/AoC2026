module Main where

main :: IO ()
main = do
  input <- getContents
  let ls = lines input
  print (length ls)
