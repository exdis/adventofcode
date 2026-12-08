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
            putStrLn $ "Part 1: " ++ part1
        _ -> putStrLn "Invalid input format"
