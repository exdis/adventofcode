module Day3.Solution (run) where

import qualified Data.Map.Strict as Map

type Coord = (Int, Int)
type Grid = Map.Map Coord Char

hasTree :: Grid -> Coord -> Bool
hasTree grid coord = Map.lookup coord grid == Just '#'

hasSquare :: Grid -> Coord -> Coord -> Bool
hasSquare grid (x1, y1) (x2, y2) =
    let corner1 = (x1, y1 + (x2 - x1))
        corner2 = (x2, y2 + (x2 - x1))
    in
    hasTree grid corner1 && hasTree grid corner2

hasRotatedSquare :: Grid -> Coord -> Coord -> Bool
hasRotatedSquare grid (x1, y1) (x2, y2) =
    let dx = x2 - x1
        dy = y2 - y1
        corner1 = (x1 - dy, y1 + dx)
        corner2 = (x2 - dy, y2 + dx)
    in
    hasTree grid corner1 && hasTree grid corner2

part1 :: String -> Grid -> Int
part1 input grid =
    foldl (\acc (ii, line) ->
        foldl (\acc (jj, _) ->
            if hasTree grid (jj, ii) then
                foldl (\acc (kk, _) ->
                    if hasTree grid (kk, ii) && hasSquare grid (jj, ii) (kk, ii) then
                        acc + 1
                    else acc
                ) acc (zip [jj+1..] (drop (jj + 1) line))
            else acc
        ) acc (zip [0..] line)
    ) 0 (zip [0..] (lines input))

part2 :: String -> Grid -> Int
part2 input grid =
    foldl (\acc (ii, line) ->
        foldl (\acc (jj, _) ->
            if hasTree grid (jj, ii) then
                foldl (\acc (kk, line) ->
                    foldl (\acc (ll, _) ->
                        if hasTree grid (ll, kk) && hasRotatedSquare grid (jj, ii) (ll, kk) then
                            acc + 1
                        else acc
                    ) acc (zip [jj+1..]  (drop (jj + 1) line))
                ) acc (zip [ii+1..] (drop (ii + 1) (lines input)))
            else acc
        ) acc (zip [0..] line)
    ) 0 (zip [0..] (lines input))

run :: IO ()
run = do
    input <- readFile "./day3/input.txt"
    let grid = Map.fromList [((x, y), c) | (y, line) <- zip [0..] (lines input), (x, c) <- zip [0..] line]
    let squares = part1 input grid
    let rotatedSquares = part2 input grid
    putStrLn $ "Part 1: " ++ show squares
    putStrLn $ "Part 2: " ++ show (squares + rotatedSquares)
