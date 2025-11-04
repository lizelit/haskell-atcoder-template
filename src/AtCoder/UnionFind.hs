{-# LANGUAGE BangPatterns #-}

module AtCoder.UnionFind (
    UnionFind,
    newUF,
    findUF,
    unionUF,
    sameUF,
    sizeUF,
    groupsUF,
) where

import Control.Monad
import Control.Monad.ST
import Data.Array.ST
import qualified Data.IntMap.Strict as IM

-- Union-Find (Disjoint Set Union)
type UnionFind s = STUArray s Int Int

-- 新しいUnion-Findを作成 (0-indexed, n要素)
newUF :: Int -> ST s (UnionFind s)
newUF n = newListArray (0, n - 1) [-1 | _ <- [0 .. n - 1]]

-- 根を見つける（経路圧縮あり）
findUF :: UnionFind s -> Int -> ST s Int
findUF uf x = do
    px <- readArray uf x
    if px < 0
        then return x
        else do
            root <- findUF uf px
            writeArray uf x root
            return root

-- 2つの要素を結合（サイズでマージ）
unionUF :: UnionFind s -> Int -> Int -> ST s Bool
unionUF uf x y = do
    rx <- findUF uf x
    ry <- findUF uf y
    if rx == ry
        then return False
        else do
            sx <- readArray uf rx
            sy <- readArray uf ry
            let (large, small) = if sx <= sy then (rx, ry) else (ry, rx)
            sLarge <- readArray uf large
            sSmall <- readArray uf small
            writeArray uf large (sLarge + sSmall)
            writeArray uf small large
            return True

-- 同じグループに属するか
sameUF :: UnionFind s -> Int -> Int -> ST s Bool
sameUF uf x y = do
    rx <- findUF uf x
    ry <- findUF uf y
    return (rx == ry)

-- グループのサイズ
sizeUF :: UnionFind s -> Int -> ST s Int
sizeUF uf x = do
    rx <- findUF uf x
    size <- readArray uf rx
    return (negate size)

-- すべてのグループを取得
groupsUF :: Int -> UnionFind s -> ST s [[Int]]
groupsUF n uf = do
    roots <- forM [0 .. n - 1] $ \i -> do
        r <- findUF uf i
        return (r, i)
    let groups = IM.fromListWith (++) [(r, [i]) | (r, i) <- roots]
    return $ IM.elems groups

-- 使用例をコメントで記載
{-
使い方:

import Control.Monad.ST
import Data.Array.ST

example :: [[Int]]
example = runST $ do
    uf <- newUF 5  -- 0-4の5要素

    -- 結合
    unionUF uf 0 1
    unionUF uf 1 2
    unionUF uf 3 4

    -- 同じグループか確認
    same01 <- sameUF uf 0 1  -- True
    same03 <- sameUF uf 0 3  -- False

    -- グループサイズ
    size0 <- sizeUF uf 0  -- 3
    size3 <- sizeUF uf 3  -- 2

    -- すべてのグループ
    groupsUF 5 uf  -- [[0,1,2], [3,4]]
-}
