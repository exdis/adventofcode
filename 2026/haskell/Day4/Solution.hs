module Day4.Solution (run) where

-- import Debug.Trace (trace)

import Data.List (transpose)

allSame :: Eq a => [a] -> Bool
allSame [] = True
allSame (x : xs) = all (== x) xs

chunksOf :: Int -> String -> [String]
chunksOf _ [] = []
chunksOf n xs =
    let (chunk, rest) = splitAt n xs
    in
        chunk : chunksOf n rest

columnMatches :: String -> Bool
columnMatches chars = allSame (filter (/= '?') chars)

calculatePattern :: Int -> String -> Int
calculatePattern 0 _ = 0
calculatePattern _ "" = 0
calculatePattern num str =
    let
        chunked = chunksOf num str
        match = all columnMatches (transpose chunked)
    in
        if num > length str then
            0
        else if match then
            num
        else
            calculatePattern (num + 1) str


run :: IO ()
run = do
    input <- readFile "./Day4/input.txt"
    let merged = concat (lines input)
    let part1 =
            sum (map
                (calculatePattern 1)
                (lines input))
    let part2 = calculatePattern 1 merged
    putStrLn $ "Part 1: " ++ show part1
    putStrLn $ "Part 2: " ++ show part2
