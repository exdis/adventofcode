module Day5.Solution (run) where

import Control.Monad (replicateM)
import Text.Read (readMaybe)
import Numeric (showOct)
import Data.List (nub)
import Data.Maybe (mapMaybe)
import qualified Data.Set as Set
import qualified Data.Sequence as Seq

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

pressButton :: Integer -> Button -> Integer
pressButton input button =
    case button of
        Append n -> read (show input ++ show n)
        Multiply n -> input * n
        Divide n -> input `div` n
        Replace x y -> read (map (\c -> if c == x then y else c) (show input))
        Oct -> read (showOct input "")
        Backspace -> input `div` 10

pressButtonOverflow :: Integer -> Button -> Integer
pressButtonOverflow input button =
    let result = pressButton input button
    in if result > 9999 then input else result

findAllNumbers :: [Button] -> Seq.Seq [Button] -> Set.Set Integer -> Set.Set Integer
findAllNumbers availableButtons queue visited =
    case Seq.viewl queue of
        Seq.EmptyL -> visited
        x Seq.:< xs ->
            let newNumbers = Set.singleton (foldl pressButtonOverflow 0 x)
                newVisited = Set.union visited newNumbers
                extensions = if length newVisited > length visited then
                    map (\b -> x ++ [b]) availableButtons
                else []
                newQueue = xs Seq.>< Seq.fromList extensions
            in
                findAllNumbers availableButtons newQueue newVisited

run :: IO ()
run = do
    input <- readFile "./Day5/input.txt"
    let buttons = words (filter (\c -> c /= '[' && c /= ']') input)
    let parsedButtons = mapMaybe parseButton buttons
    let combinations = concatMap (\n -> replicateM n parsedButtons) [1..3]
    let part1 = sum . nub . (map (foldl pressButton 0)) $ combinations
    let part2 = sum . nub . Set.toList $ findAllNumbers parsedButtons (Seq.singleton []) Set.empty
    putStrLn $ "Part 1: " ++ show part1
    putStrLn $ "Part 2: " ++ show part2
