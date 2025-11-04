{-# LANGUAGE TypeApplications #-}

module AtCoder.IO (
    -- * 基本的な入力
    readInt,
    readInts,
    readInteger,
    readIntegers,
    readDouble,
    readDoubles,
    readString,
    readWords,

    -- * 行列・グリッド入力
    readIntMatrix,
    readIntegerMatrix,
    readGrid,

    -- * グラフ入力
    readEdges,
    readEdgesW,
    readTree,

    -- * よく使う入力パターン
    readPairs,
) where

import Control.Monad (replicateM)
import qualified Data.ByteString.Char8 as BS
import Data.Char (isSpace)
import Data.Maybe

-- ========================================
-- 基本的な入力
-- ========================================

-- 1つの整数を読み込む
readInt :: IO Int
readInt = fst . fromJust . BS.readInt <$> BS.getLine

-- 1行の整数リストを読み込む
readInts :: IO [Int]
readInts = map (fst . fromJust . BS.readInt) . BS.words <$> BS.getLine

-- 1つのIntegerを読み込む
readInteger :: IO Integer
readInteger = fst . fromJust . BS.readInteger <$> BS.getLine

-- 1行のIntegerリストを読み込む
readIntegers :: IO [Integer]
readIntegers = map (fst . fromJust . BS.readInteger) . BS.words <$> BS.getLine

-- 1つのDoubleを読み込む
readDouble :: IO Double
readDouble = read <$> getLine

-- 1行のDoubleリストを読み込む
readDoubles :: IO [Double]
readDoubles = map read . words <$> getLine

-- 文字列を読み込む（空白除去）
readString :: IO String
readString = filter (not . isSpace) <$> getLine

-- 1行の文字列リストを読み込む
readWords :: IO [String]
readWords = words <$> getLine

-- ========================================
-- 行列・グリッド入力
-- ========================================

-- n行の整数行列を読み込む
readIntMatrix :: Int -> IO [[Int]]
readIntMatrix n = replicateM n readInts

-- n行のInteger行列を読み込む
readIntegerMatrix :: Int -> IO [[Integer]]
readIntegerMatrix n = replicateM n readIntegers

-- n行のグリッドを読み込む（迷路、盤面など）
readGrid :: Int -> IO [String]
readGrid n = replicateM n getLine

-- ========================================
-- グラフ入力
-- ========================================

-- m本の辺を読み込む（無向グラフ）
-- 各辺は "u v" 形式
readEdges :: Int -> IO [(Int, Int)]
readEdges m = replicateM m $ do
    [u, v] <- readInts
    return (u, v)

-- m本の重み付き辺を読み込む
-- 各辺は "u v w" 形式
readEdgesW :: Int -> IO [(Int, Int, Int)]
readEdgesW m = replicateM m $ do
    [u, v, w] <- readInts
    return (u, v, w)

-- n-1本の辺を読み込む（木構造）
readTree :: Int -> IO [(Int, Int)]
readTree n = readEdges (n - 1)

-- ========================================
-- よく使う入力パターン
-- ========================================

-- n行のペアを読み込む
readPairs :: Int -> IO [(Int, Int)]
readPairs n = replicateM n $ do
    [a, b] <- readInts
    return (a, b)
