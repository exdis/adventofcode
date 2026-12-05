module Day5.Solution (run) where

import Control.Monad (replicateM)
import Text.Read (readMaybe)
import Numeric (showOct)
import Data.List (nub)

-- import Debug.Trace (trace)

data Button
    = Append Integer
    | Multiply Integer
    | Divide Integer
    | Replace Char Char
    | Oct
    | Backspace
    deriving (Show)

parseButton :: String -> Maybe Button
parseButton "oct" = Just Oct
parseButton "bksp" = Just Backspace
parseButton ('*' : x) = Multiply <$> readMaybe x
parseButton ('/' : x) = Divide <$> readMaybe x
parseButton [x, '-', '>', y] = Just (Replace x y)
parseButton x = Append <$> readMaybe x

pressButton :: Integer -> String -> Integer
pressButton input button =
    case parseButton button of
        Just (Append n) -> read (show input ++ show n)
        Just (Multiply n) -> input * n
        Just (Divide n) -> input `div` n
        Just (Replace x y) -> read (map (\c -> if c == x then y else c) (show input))
        Just Oct -> read (showOct input "")
        Just Backspace -> input `div` 10
        _ -> input

run :: IO ()
run = do
    input <- readFile "./Day5/input.txt"
    let buttons = words (filter (\c -> c /= '[' && c /= ']') input)
    let combinations = concatMap (\n -> replicateM n buttons) [1..3]
    let part1 = sum . nub . (map (foldl pressButton 0)) $ combinations
    putStrLn $ "Part 1: " ++ show part1
    -- putStrLn $ "Part 1: " ++ show part1
    -- putStrLn $ "Part 2: " ++ show part2
