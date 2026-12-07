module Day7.Solution (run) where

import qualified Data.Map as Map

type Coord = (Int, Int)

stripPlus :: String -> String
stripPlus ('+' : rest) = rest
stripPlus text = text

findDefinedCoords :: Map.Map String Coord -> String -> Map.Map String Coord
findDefinedCoords definedCoords line =
    case words line of
        [name, "is", "at", coords] ->
            let (xStr, ',' : yStr) = break (== ',') coords
                x = read xStr :: Int
                y = read yStr :: Int
            in Map.insert name (x, y) definedCoords
        _ -> definedCoords


findOffsetOrBetween :: Map.Map String Coord -> String -> Map.Map String Coord
findOffsetOrBetween definedCoords line =
    case words line of
        [name, "is", offset, "from", reference] ->
            if Map.member reference definedCoords then
                let (xStr, ',' : yStr) = break (== ',') offset
                    (refX, refY) = definedCoords Map.! reference
                    x = refX + (read . stripPlus $ xStr :: Int)
                    y = refY + (read . stripPlus $ yStr :: Int)
                in Map.insert name (x, y) definedCoords
            else definedCoords
        [name, "is", "between", first, "and", second] ->
            if Map.member first definedCoords && Map.member second definedCoords then
                let (firstX, firstY) = definedCoords Map.! first
                    (secondX, secondY) = definedCoords Map.! second
                    x = (firstX + secondX) `div` 2
                    y = (firstY + secondY) `div` 2
                in Map.insert name (x, y) definedCoords
            else definedCoords
        _ -> definedCoords

resolveCoords :: [String] -> Map.Map String Coord -> Maybe Coord
resolveCoords instructions known =
    case Map.lookup "SHOVEL" known of
        Just coord -> Just coord
        Nothing ->
            let updated = foldl findOffsetOrBetween known instructions
            in if updated == known
                then Nothing
                else resolveCoords instructions updated

run :: IO ()
run = do
    input <- readFile "Day7/input.txt"
    let instructions = lines input
    let definedCoords = foldl findDefinedCoords Map.empty instructions
    let part1 = case resolveCoords instructions definedCoords of
            Just coord -> coord
            Nothing -> (0, 0)
    putStrLn $ "Part 1: " ++ show part1
