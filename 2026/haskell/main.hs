module Main (main) where

import qualified Day1.Solution as Day1

import System.Environment (getArgs)

main :: IO ()
main = do
    args <- getArgs
    case args of
        ["--day", day] -> case day of
            "1" -> Day1.run
            _   -> putStrLn $ "Unknown day " ++ day
        _ -> putStrLn "Usage: --day <day_number>"
