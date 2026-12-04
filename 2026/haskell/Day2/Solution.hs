module Day2.Solution (run) where

import Data.List (elemIndex, sortOn)
import qualified Data.List.NonEmpty as NE

colors :: String
colors =
    cycle "roygbv"

processInput1 :: String -> Int
processInput1 command =
    (foldl move 1 command) - 1

move :: Int -> Char -> Int
move acc step =
    case elemIndex step (drop acc colors) of
        Just idx -> acc + idx + 1
        Nothing  -> acc

processInput2 :: String -> Int
processInput2 command =
    processInput1 (rearrange command)

rearrange :: String -> String
rearrange command = sortOn (\c -> elemIndex c "rvbgyo") command

run :: IO ()
run = do
    input <- readFile "./Day2/input.txt"
    let command = NE.head <$> (NE.nonEmpty . lines $ input)
    let part1 = processInput1 <$> command
    let part2 = processInput2 <$> command
    case part1 of
        Just result -> putStrLn $ "Part 1: " ++ show result
        Nothing     -> putStrLn "No input provided"
    case part2 of
        Just result -> putStrLn $ "Part 2: " ++ show result
        Nothing     -> putStrLn "No input provided"
