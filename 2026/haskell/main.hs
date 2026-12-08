module Main (main) where

import qualified Day1.Solution as Day1
import qualified Day2.Solution as Day2
import qualified Day3.Solution as Day3
import qualified Day4.Solution as Day4
import qualified Day5.Solution as Day5
import qualified Day6.Solution as Day6
import qualified Day7.Solution as Day7
import qualified Day8.Solution as Day8

import System.Environment (getArgs)

main :: IO ()
main = do
    args <- getArgs
    case args of
        ["--day", day] -> case day of
            "1" -> Day1.run
            "2" -> Day2.run
            "3" -> Day3.run
            "4" -> Day4.run
            "5" -> Day5.run
            "6" -> Day6.run
            "7" -> Day7.run
            "8" -> Day8.run
            _   -> putStrLn $ "Unknown day " ++ day
        _ -> putStrLn "Usage: --day <day_number>"
