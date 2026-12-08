module Day8.Solution (run) where

import Data.List (stripPrefix)

generateString :: String -> String
generateString initial = initial ++ grow initial 0
    where
        grow current step =
            let chunk = reverse (take (step + 1) (drop step current))
            in if null chunk
                then []
                else chunk ++ grow (current ++ chunk) (step + 1)

findChunk :: Integer -> Integer -> (Integer, Integer)
findChunk seedLength position = go 1 (seedLength + 1)
    where
        go chunkLength chunkEnd
            | position <= chunkEnd = (chunkLength, chunkEnd - chunkLength + 1)
            | otherwise = let nextLength = chunkLength + 1 in go nextLength (chunkEnd + nextLength)

findPositionInInitial :: Integer -> Integer -> Integer
findPositionInInitial len position
    | position <= len = position
    | otherwise =
        let (chunkLength, chunkStart) = findChunk len position
            offset = position - chunkStart
            sourcePosition = (2 * chunkLength - 1) - offset
        in findPositionInInitial len sourcePosition

run :: IO ()
run = do
    input <- readFile "Day8/input.txt"
    case lines input of
        firstLine : secondLine : thirdLine : _ -> do
            let initial = case stripPrefix "Seed: " firstLine of
                    Just str -> str
                    Nothing -> ""
            let start = case stripPrefix "Password start: " secondLine of
                    Just str -> read str :: Int
                    Nothing -> 0
            let len = case stripPrefix "Password length: " thirdLine of
                    Just str -> read str :: Int
                    Nothing -> 0
            let part1 = take len (drop (start - 1) (generateString initial))
            let seedLength = toInteger (length initial)
            let firstPosition = 100000000000000 + toInteger start
            let part2 =
                    [ initial !! fromInteger
                        (findPositionInInitial seedLength position - 1)
                    | position <- [firstPosition .. firstPosition + toInteger len - 1]
                    ]
            putStrLn $ "Part 1: " ++ part1
            putStrLn $ "Part 2: " ++ part2
        _ -> putStrLn "Invalid input format"
