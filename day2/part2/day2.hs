import Data.List (delete)

order :: String
order = "roygbv"

colorIndex :: Char -> Int
colorIndex c = length (takeWhile (/= c) order)

distance :: Int -> Int -> Int
distance pos target = mod (target - pos - 1) 6 + 1

candidates :: Int -> [Int]
candidates pos = [mod (pos - i) 6 | i <- [0..5]]

go :: Int -> [Int] -> Int
go _ [] = 0
go pos remaining = distance pos k + go k (delete k remaining)
  where
    k = head [c | c <- candidates pos, elem c remaining]

solve :: String -> Int
solve program = go 0 (map colorIndex (filter (\c -> elem c order) program))

main :: IO ()
main = do
  input <- getContents
  print (solve input)
