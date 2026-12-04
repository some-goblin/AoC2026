module Main where
import Data.List (elemIndex, maximumBy, delete)
import Data.Ord (comparing)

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

furthestFirst :: Char -> [Char] -> [Char]
furthestFirst _ [] = []
furthestFirst x arr = furthest : furthestFirst furthest (delete furthest arr)
  where
    furthest = maximumBy (comparing (\e -> travel [x, e])) arr

main :: IO ()
main = do
  input <- getContents

  let distance = travel input
  print "part1"
  print distance

  let reorder = furthestFirst 'r' input
  let maximumDistance = travel reorder
  print "part2"
  print reorder
  print maximumDistance


