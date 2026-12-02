import Data.List (elemIndex, foldl')
import Data.Maybe (fromJust)

order :: String
order = "roygbv"

colorIndex :: Char -> Int
colorIndex c = fromJust (elemIndex c order)

stepCost :: Int -> Int -> Int
stepCost pos target = mod (target - pos - 1) 6 + 1

solve :: String -> Int
solve program = snd (foldl' step (0, 0) (filter (\c -> elem c order) program))
  where
    step :: (Int, Int) -> Char -> (Int, Int)
    step (pos, total) ch = 
      let target = colorIndex ch
      in (target, total + stepCost pos target)

main :: IO ()
main = do
  input <- getContents
  print (solve input)
