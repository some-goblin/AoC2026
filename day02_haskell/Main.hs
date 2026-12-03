module Main where
import Data.List (elemIndex)

order :: String
order = "roygbv"

waypoints :: String
waypoints = cycle order

findFrom :: Show a => Eq a => Int -> a -> [a] -> Int
findFrom pos element arr =
  case elemIndex element (drop (pos + 1) arr) of
    Just i -> (pos + i + 1)
    Nothing -> error ("not found:" ++ show element)

travel :: [Char] -> Int
travel arr = foldl (\pos element -> findFrom pos element waypoints) 0 arr

main :: IO ()
main = do
  input <- getContents
  let inputs = lines input

  let distances = map travel inputs
  print distances

