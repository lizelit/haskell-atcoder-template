{-# LANGUAGE BangPatterns #-}

module AtCoder.DP (
    -- * 基本的なDP
    knapsack01,
    knapsackUnbounded,
    longestIncreasingSubsequence,
    longestCommonSubsequence,
    editDistance,

    -- * メモ化用ヘルパー
    memo1D,
    memo2D,

    -- * 累積最小値/最大値
    cumulativeMin,
    cumulativeMax,
) where

import Data.Array
import qualified Data.IntMap.Strict as IM
import Data.List (foldl', scanl')

-- 0-1ナップサック問題
-- knapsack01 capacity [(weight, value)] -> 最大価値
knapsack01 :: Int -> [(Int, Int)] -> Int
knapsack01 cap items = dp ! (n, cap)
  where
    n = length items
    itemArr = listArray (1, n) items
    dp =
        array
            ((0, 0), (n, cap))
            [((i, w), calc i w) | i <- [0 .. n], w <- [0 .. cap]]
    calc 0 _ = 0
    calc i w
        | wi > w = dp ! (i - 1, w)
        | otherwise = max (dp ! (i - 1, w)) (dp ! (i - 1, w - wi) + vi)
      where
        (wi, vi) = itemArr ! i

-- 個数制限なしナップサック
knapsackUnbounded :: Int -> [(Int, Int)] -> Int
knapsackUnbounded cap items = dp ! cap
  where
    dp = listArray (0, cap) [calc w | w <- [0 .. cap]]
    calc 0 = 0
    calc w = maximum $ 0 : [dp ! (w - wi) + vi | (wi, vi) <- items, wi <= w]

-- 最長増加部分列 (LIS)
-- O(n^2)版（制約が小さい場合）
longestIncreasingSubsequence :: [Int] -> Int
longestIncreasingSubsequence xs = maximum (0 : elems dp)
  where
    n = length xs
    arr = listArray (0, n - 1) xs
    dp = listArray (0, n - 1) [calc i | i <- [0 .. n - 1]]
    calc i = maximum $ 1 : [dp ! j + 1 | j <- [0 .. i - 1], arr ! j < arr ! i]

-- 最長共通部分列 (LCS)
longestCommonSubsequence :: String -> String -> Int
longestCommonSubsequence s1 s2 = dp ! (n1, n2)
  where
    n1 = length s1
    n2 = length s2
    arr1 = listArray (1, n1) s1
    arr2 = listArray (1, n2) s2
    dp =
        array
            ((0, 0), (n1, n2))
            [((i, j), calc i j) | i <- [0 .. n1], j <- [0 .. n2]]
    calc 0 _ = 0
    calc _ 0 = 0
    calc i j
        | arr1 ! i == arr2 ! j = dp ! (i - 1, j - 1) + 1
        | otherwise = max (dp ! (i - 1, j)) (dp ! (i, j - 1))

-- 編集距離（レーベンシュタイン距離）
editDistance :: String -> String -> Int
editDistance s1 s2 = dp ! (n1, n2)
  where
    n1 = length s1
    n2 = length s2
    arr1 = listArray (1, n1) s1
    arr2 = listArray (1, n2) s2
    dp =
        array
            ((0, 0), (n1, n2))
            [((i, j), calc i j) | i <- [0 .. n1], j <- [0 .. n2]]
    calc i 0 = i
    calc 0 j = j
    calc i j
        | arr1 ! i == arr2 ! j = dp ! (i - 1, j - 1)
        | otherwise =
            1
                + minimum
                    [ dp ! (i - 1, j) -- 削除
                    , dp ! (i, j - 1) -- 挿入
                    , dp ! (i - 1, j - 1) -- 置換
                    ]

-- 1次元メモ化用ヘルパー
memo1D :: (Int, Int) -> (Int -> a) -> (Int -> a)
memo1D (lo, hi) f = (arr !)
  where
    arr = listArray (lo, hi) [f i | i <- [lo .. hi]]

-- 2次元メモ化用ヘルパー
memo2D :: ((Int, Int), (Int, Int)) -> ((Int, Int) -> a) -> ((Int, Int) -> a)
memo2D ((loX, loY), (hiX, hiY)) f = (arr !)
  where
    arr =
        array
            ((loX, loY), (hiX, hiY))
            [((i, j), f (i, j)) | i <- [loX .. hiX], j <- [loY .. hiY]]

-- 累積最小値（左から）
cumulativeMin :: (Ord a) => [a] -> [a]
cumulativeMin [] = []
cumulativeMin (x : xs) = scanl' min x xs

-- 累積最大値（左から）
cumulativeMax :: (Ord a) => [a] -> [a]
cumulativeMax [] = []
cumulativeMax (x : xs) = scanl' max x xs

{-
使用例:

-- ナップサック
let items = [(2, 3), (1, 2), (3, 4), (2, 2)]  -- (重さ, 価値)
let maxValue = knapsack01 5 items

-- LIS
let lis = longestIncreasingSubsequence [10, 9, 2, 5, 3, 7, 101, 18]

-- LCS
let lcs = longestCommonSubsequence "abcde" "ace"

-- メモ化再帰
let fib = memo1D (0, 100) f
      where f 0 = 0
            f 1 = 1
            f n = fib (n-1) + fib (n-2)

-- 2次元DP（例：グリッド上の経路数）
let paths = memo2D ((0,0), (h-1,w-1)) f
      where
        f (0, 0) = 1
        f (i, j)
          | i < 0 || j < 0 = 0
          | otherwise = paths (i-1, j) + paths (i, j-1)
-}
