module Day6.Solution (run) where

import qualified Data.Map as Map
import qualified Data.Set as Set
import qualified Data.Sequence as Seq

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

findDeepestNode :: Seq.Seq (Int, Int) -> Connections -> Set.Set Int -> (Int, Int) -> Int
findDeepestNode queue connections visited (deepestLightId, maxDistance) =
    case Seq.viewl queue of
        Seq.EmptyL -> deepestLightId
        (lightId, distance) Seq.:< xs ->
            if Set.member lightId visited
                then findDeepestNode xs connections visited (deepestLightId, maxDistance)
                else
                    let newVisited = Set.insert lightId visited
                        neighbors = Map.findWithDefault Set.empty lightId connections
                        neighborsWithDistance = map (\n -> (n, distance + 1)) (Set.toList neighbors)
                        newQueue = xs Seq.>< Seq.fromList neighborsWithDistance
                        newMaxDistance = max maxDistance distance
                    in findDeepestNode newQueue connections newVisited (lightId, newMaxDistance)

run :: IO ()
run = do
    input <- readFile "Day6/input.txt"
    let connections = foldl parseConnections Map.empty (lines input)
    let edgeLights = Map.filter (\neighbors -> Set.size neighbors < 4) connections
    let part1 = findDeepestNode (Seq.fromList (map (\i -> (i, 0)) (Map.keys edgeLights))) connections Set.empty (0, 0)
    putStrLn $ "Part 1: " ++ show part1
