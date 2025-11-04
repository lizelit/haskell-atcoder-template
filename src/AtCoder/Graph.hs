{-# LANGUAGE BangPatterns #-}
module AtCoder.Graph
    ( -- * グラフの構築
      buildGraph
    , buildGraphW
    , buildTree
      -- * 幅優先探索 (BFS)
    , bfs
    , bfsDistance
      -- * 深さ優先探索 (DFS)
    , dfs
    , dfsAll
      -- * 最短経路
    , dijkstra
      -- * トポロジカルソート
    , topologicalSort
    ) where

import Data.Array
import Data.List (foldl')
import qualified Data.IntMap.Strict as IM
import qualified Data.IntSet as IS
import qualified Data.Sequence as Seq
import Data.Sequence (Seq(..), (|>))
import qualified Data.Set as Set

-- ========================================
-- グラフの構築
-- ========================================

-- 隣接リストを構築（無向グラフ）
buildGraph :: Int -> [(Int, Int)] -> Array Int [Int]
buildGraph n edges = accumArray (flip (:)) [] (0, n-1) allEdges
  where
    allEdges = [(u, v) | (u, v) <- edges] ++ [(v, u) | (u, v) <- edges]

-- 隣接リストを構築（有向グラフ）
buildGraphDirected :: Int -> [(Int, Int)] -> Array Int [Int]
buildGraphDirected n edges = accumArray (flip (:)) [] (0, n-1) edges

-- 重み付き隣接リストを構築（無向グラフ）
buildGraphW :: Int -> [(Int, Int, Int)] -> Array Int [(Int, Int)]
buildGraphW n edges = accumArray (flip (:)) [] (0, n-1) $
    [(u, (v, w)) | (u, v, w) <- edges] ++ [(v, (u, w)) | (u, v, w) <- edges]

-- 木の隣接リストを構築
buildTree :: Int -> [(Int, Int)] -> Array Int [Int]
buildTree = buildGraph

-- ========================================
-- 幅優先探索 (BFS)
-- ========================================

-- BFSで訪問順を返す
bfs :: Array Int [Int] -> Int -> [Int]
bfs graph start = go (Seq.singleton start) IS.empty []
  where
    go Empty _ acc = reverse acc
    go (s :<| queue) visited acc
        | IS.member s visited = go queue visited acc
        | otherwise = go queue' visited' (s : acc)
      where
        visited' = IS.insert s visited
        neighbors = [v | v <- graph ! s, not (IS.member v visited')]
        queue' = foldl' (|>) queue neighbors

-- BFSで始点からの距離を計算
bfsDistance :: Array Int [Int] -> Int -> Array Int (Maybe Int)
bfsDistance graph start = dist
  where
    (lo, hi) = bounds graph
    dist = array (lo, hi) [(i, getDist i) | i <- [lo..hi]]
    
    getDist i = IM.lookup i distMap
    
    distMap = go (Seq.singleton (start, 0)) IM.empty
    
    go Empty acc = acc
    go ((u, d) :<| queue) acc
        | IM.member u acc = go queue acc
        | otherwise = go queue' acc'
      where
        acc' = IM.insert u d acc
        neighbors = [(v, d+1) | v <- graph ! u, not (IM.member v acc)]
        queue' = foldl' (|>) queue neighbors

-- ========================================
-- 深さ優先探索 (DFS)
-- ========================================

-- DFSで訪問順を返す
dfs :: Array Int [Int] -> Int -> [Int]
dfs graph start = go [start] IS.empty []
  where
    go [] _ acc = reverse acc
    go (s:stack) visited acc
        | IS.member s visited = go stack visited acc
        | otherwise = go (graph ! s ++ stack) (IS.insert s visited) (s : acc)

-- すべての連結成分をDFSで探索
dfsAll :: Array Int [Int] -> [[Int]]
dfsAll graph = go [lo..hi] IS.empty []
  where
    (lo, hi) = bounds graph
    
    go [] _ acc = reverse acc
    go (v:vs) visited acc
        | IS.member v visited = go vs visited acc
        | otherwise = go vs visited' (component : acc)
      where
        component = dfs graph v
        visited' = IS.union visited (IS.fromList component)

-- ========================================
-- 最短経路 (ダイクストラ法)
-- ========================================

-- ダイクストラ法で始点からの最短距離を計算
dijkstra :: Array Int [(Int, Int)] -> Int -> Array Int (Maybe Int)
dijkstra graph start = dist
  where
    (lo, hi) = bounds graph
    dist = array (lo, hi) [(i, getDist i) | i <- [lo..hi]]
    
    getDist i = IM.lookup i distMap
    
    distMap = go (Set.singleton (0, start)) IM.empty
    
    go pq acc
        | Set.null pq = acc
        | IM.member u acc = go pq' acc
        | otherwise = go pq'' acc'
      where
        ((d, u), pq') = Set.deleteFindMin pq
        acc' = IM.insert u d acc
        neighbors = [(d + w, v) | (v, w) <- graph ! u, not (IM.member v acc)]
        pq'' = foldl' (flip Set.insert) pq' neighbors

-- ========================================
-- トポロジカルソート
-- ========================================

-- トポロジカルソート（Kahn's algorithm）
topologicalSort :: Int -> [(Int, Int)] -> Maybe [Int]
topologicalSort n edges = go queue indeg []
  where
    graph = buildGraphDirected n edges
    
    -- 入次数を計算
    indeg = accumArray (+) 0 (0, n-1) [(v, 1) | (_, v) <- edges]
    
    -- 入次数0のノードから開始
    queue = Seq.fromList [v | v <- [0..n-1], indeg ! v == 0]
    
    go Empty ind acc
        | length acc == n = Just (reverse acc)
        | otherwise = Nothing  -- サイクルがある
    go (u :<| q) ind acc = go q' ind' (u : acc)
      where
        neighbors = graph ! u
        ind' = foldl' (\arr v -> arr // [(v, arr ! v - 1)]) ind neighbors
        newZeros = [v | v <- neighbors, ind' ! v == 0]
        q' = foldl' (|>) q newZeros
