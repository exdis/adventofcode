module Day1.Solution (run) where

import qualified Data.List.NonEmpty as NE
import Data.List (group, sort, sortOn)
import Data.Ord (Down(..))

run :: IO ()
run = do
    input <- readFile "./day1/input.txt"
    let numbers = map read (lines input) :: [Int]
    let groupedNumbers = NE.group . sort $ numbers
    let mostFrequent = map NE.head (sortOn (Down . NE.length) groupedNumbers)
    let leastFrequent = map NE.head (sortOn NE.length groupedNumbers)
    putStrLn $ "Part 1: " ++ show (foldl (*) 1 (take 3 mostFrequent))
    putStrLn $ "Part 2: " ++ show (foldl (*) 1 (take 3 leastFrequent))
