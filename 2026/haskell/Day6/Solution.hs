module Day6.Solution (run) where

import qualified Data.Map as Map
import qualified Data.Set as Set
import qualified Data.Sequence as Seq
import Data.List (maximumBy)
import Data.Ord (comparing)

type Connections = Map.Map Int (Set.Set Int)

parseConnections :: Connections -> String -> Connections
parseConnections connections line =
    case break (== '-') line of
        (light, '-' : adjustments) ->
            let lightId = read light :: Int
                adjustmentIds =
                    map read
                        (words (map (\c -> if c == ',' then ' ' else c) adjustments))
                        :: [Int]
            in foldl
                (\acc adjustmentId -> connectLight acc lightId adjustmentId)
                connections
                adjustmentIds
        _ -> connections

connectLight :: Connections -> Int -> Int -> Connections
connectLight connections lightId adjustmentId =
    Map.insertWith Set.union lightId (Set.singleton adjustmentId)
        (Map.insertWith Set.union adjustmentId (Set.singleton lightId) connections)

distance :: (Int, Int) -> (Int, Int) -> Int
distance (x1, y1) (x2, y2) =
    abs (x1 - x2) + abs (y1 - y2)

findDistances :: Seq.Seq (Int, Int) -> Connections -> Map.Map Int Int -> Map.Map Int Int
findDistances queue connections distances =
    case Seq.viewl queue of
        Seq.EmptyL -> distances
        (lightId, distance) Seq.:< xs ->
            if Map.member lightId distances
                then findDistances xs connections distances
                else
                    let newDistances = Map.insert lightId distance distances
                        neighbors = Map.findWithDefault Set.empty lightId connections
                        neighborsWithDistance =
                            map (\n -> (n, distance + 1)) (Set.toList neighbors)
                        newQueue = xs Seq.>< Seq.fromList neighborsWithDistance
                    in findDistances newQueue connections newDistances

edgeDistance :: Int -> (Int, Int) -> (Int, Int) -> Int
edgeDistance width (left, top) (x, y) =
    minimum [ x - left , left + width - x , y - top , top + width - y ]

run :: IO ()
run = do
    input <- readFile "Day6/input.txt"
    let connections = foldl parseConnections Map.empty (lines input)
    let edgeLights = Map.filter (\neighbors -> Set.size neighbors < 4) connections
    let cornerLights = Map.filter (\neighbors -> Set.size neighbors < 3) connections
    let distancesFromEdges = findDistances (Seq.fromList (map (\i -> (i, 0)) (Map.keys edgeLights))) connections Map.empty
    let (part1, center) = maximumBy (comparing snd) (Map.toList distancesFromEdges)
    let distancesFrom2026 = findDistances (Seq.singleton (2026, 0)) connections Map.empty
    let distanceToID1 = Map.findWithDefault (-1) 1 distancesFrom2026
    let possibleCoords1 = [(x, y) | x <- [47 - distanceToID1 .. 47 + distanceToID1], y <- [30 - distanceToID1 .. 30 + distanceToID1]]
    let distanceToID2 = Map.findWithDefault (-1) 2 distancesFrom2026
    let possibleCoords2 = [(x, y) | x <- [29 - distanceToID2 .. 29 + distanceToID2], y <- [59 - distanceToID2 .. 59 + distanceToID2]]
    let distanceToID3 = Map.findWithDefault (-1) 3 distancesFrom2026
    let possibleCoords3 = [(x, y) | x <- [56 - distanceToID3 .. 56 + distanceToID3], y <- [35 - distanceToID3 .. 35 + distanceToID3]]
    let matchingCoords1 = filter (\coord -> distance coord (47, 30) == distanceToID1) possibleCoords1
    let matchingCoords2 = filter (\coord -> distance coord (29, 59) == distanceToID2) possibleCoords2
    let matchingCoords3 = filter (\coord -> distance coord (56, 35) == distanceToID3) possibleCoords3
    let commonCoords = Set.intersection (Set.intersection (Set.fromList matchingCoords1) (Set.fromList matchingCoords2)) (Set.fromList matchingCoords3)
    let edgeDistance1 = Map.lookup 1 distancesFromEdges
    let edgeDistance2 = Map.lookup 2 distancesFromEdges
    let edgeDistance3 = Map.lookup 3 distancesFromEdges
    let sideLength = round (sqrt (fromIntegral (Map.size connections) :: Double))
    let width = sideLength - 1
    let possibleLeftEdges = [56 - width .. 29]
    let possibleTopEdges = [59 - width .. 30]
    let possibleOrigins = [ (left, top) | left <- possibleLeftEdges , top <- possibleTopEdges ]
    let originsMatching1 = filter (\origin -> Just (edgeDistance width origin (47, 30)) == edgeDistance1) possibleOrigins
    let originsMatching2 = filter (\origin -> Just (edgeDistance width origin (29, 59)) == edgeDistance2) originsMatching1
    let originsMatching3 = filter (\origin -> Just (edgeDistance width origin (56, 35)) == edgeDistance3) originsMatching2
    let targetEdgeDistance = Map.lookup 2026 distancesFromEdges
    let part2 = [ coord | origin <- originsMatching3 , coord <- Set.toList commonCoords , Just (edgeDistance width origin coord) == targetEdgeDistance ]
    putStrLn $ "Part 1: " ++ show part1
    putStrLn $ "Part 2: " ++ show part2

