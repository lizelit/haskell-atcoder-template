{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE TypeApplications #-}

module AtCoder.Util (
    -- * 累積和・いもす法
    cumsum,
    imos,

    -- * 数論
    factorial,
    comb,
    permutation,
    modPow,
    modInv,
    modComb,

    -- * GCD/LCM
    gcdList,
    lcmList,
    extGcd,

    -- * 素数
    isPrime,
    primes,
    primeFactors,
    divisors,

    -- * リスト操作
    runLength,
    groupCount,
    allSubsets,

    -- * 二分探索
    binarySearch,
    lowerBound,
    upperBound,

    -- * その他
    sqrtInt,
    digitSum,
    toBase,
    fromBase,
) where

import Data.Array
import Data.Bits (shiftR, (.&.))
import qualified Data.IntMap.Strict as IM
import Data.List

-- ========================================
-- 累積和・いもす法
-- ========================================

-- 累積和
cumsum :: (Num a) => [a] -> [a]
cumsum = scanl' (+) 0

-- いもす法（区間加算を高速に処理）
-- imos n [(l, r, x)] で区間 [l, r) に x を加算
imos :: Int -> [(Int, Int, Int)] -> [Int]
imos n ops = tail $ scanl' (+) 0 arr
  where
    arr = elems $ accumArray (+) 0 (0, n) updates
    updates = [(l, x) | (l, r, x) <- ops] ++ [(r, -x) | (l, r, x) <- ops]

-- ========================================
-- 数論
-- ========================================

-- 階乗
factorial :: Int -> Integer
factorial n = product [1 .. fromIntegral n]

-- 組み合わせ nCr
comb :: Int -> Int -> Integer
comb n r
    | r > n = 0
    | r == 0 = 1
    | r > n - r = comb n (n - r)
    | otherwise = product [fromIntegral (n - r + 1) .. fromIntegral n] `div` factorial r

-- 順列 nPr
permutation :: Int -> Int -> Integer
permutation n r
    | r > n = 0
    | otherwise = product [fromIntegral (n - r + 1) .. fromIntegral n]

-- べき乗 mod
modPow :: Integer -> Integer -> Integer -> Integer
modPow base expo modulo = go base expo 1
  where
    go _ 0 !acc = acc
    go !b !e !acc
        | odd e = go (b * b `mod` modulo) (e `div` 2) (acc * b `mod` modulo)
        | otherwise = go (b * b `mod` modulo) (e `div` 2) acc

-- 逆元 (フェルマーの小定理, p は素数)
modInv :: Integer -> Integer -> Integer
modInv a p = modPow a (p - 2) p

-- 組み合わせ mod (前計算なし版、小さい r に最適)
modComb :: Integer -> Integer -> Integer -> Integer
modComb n r p
    | r > n = 0
    | r == 0 = 1
    | otherwise = (numerator * modInv denominator p) `mod` p
  where
    numerator = product [n - fromIntegral i | i <- [0 .. fromIntegral r - 1]] `mod` p
    denominator = product [1 .. r] `mod` p

-- ========================================
-- GCD/LCM
-- ========================================

-- 最大公約数（複数）
gcdList :: (Integral a) => [a] -> a
gcdList = foldl1' gcd

-- 最小公倍数（複数）
lcmList :: (Integral a) => [a] -> a
lcmList = foldl1' lcm

-- 拡張ユークリッドの互除法
-- ax + by = gcd(a, b) を満たす (x, y, gcd(a,b)) を返す
extGcd :: Integer -> Integer -> (Integer, Integer, Integer)
extGcd a 0 = (1, 0, a)
extGcd a b = (y, x - (a `div` b) * y, g)
  where
    (x, y, g) = extGcd b (a `mod` b)

-- ========================================
-- 素数
-- ========================================

sqrtInt :: Int -> Int
sqrtInt = floor . sqrt . fromIntegral @Int @Double

-- 素数判定
isPrime :: Int -> Bool
isPrime n
    | n < 2 = False
    | n == 2 = True
    | even n = False
    | otherwise = all (\x -> n `mod` x /= 0) [3, 5 .. sqrtInt n]

-- エラトステネスの篩（n以下の素数列挙）
primes :: Int -> [Int]
primes n = sieve [2 .. n]
  where
    sieve [] = []
    sieve (p : xs) = p : sieve [x | x <- xs, x `mod` p /= 0]

-- 素因数分解
primeFactors :: Int -> [(Int, Int)]
primeFactors n = map (\xs -> (head xs, length xs)) $ group $ factors n
  where
    factors 1 = []
    factors m = let p = findFactor m in p : factors (m `div` p)
    findFactor m = case [x | x <- 2 : [3, 5 .. sqrtInt m], m `mod` x == 0] of
        [] -> m
        (x : _) -> x

-- 約数列挙
divisors :: Int -> [Int]
divisors n = sort $ small ++ large
  where
    small = [x | x <- [1 .. sqrtInt n], n `mod` x == 0]
    large = [n `div` x | x <- small, x * x /= n]

-- ========================================
-- リスト操作
-- ========================================

-- ランレングス圧縮
runLength :: (Eq a) => [a] -> [(a, Int)]
runLength = map (\xs -> (head xs, length xs)) . group

-- 要素の出現回数をカウント
groupCount :: [Int] -> IM.IntMap Int
groupCount = foldl' (\m x -> IM.insertWith (+) x 1 m) IM.empty

-- すべての部分集合（2^n通り）
allSubsets :: [a] -> [[a]]
allSubsets [] = [[]]
allSubsets (x : xs) = allSubsets xs ++ map (x :) (allSubsets xs)

-- ========================================
-- 二分探索
-- ========================================

-- 二分探索（条件を満たす最小値）
binarySearch :: (Int -> Bool) -> Int -> Int -> Int
binarySearch f low high
    | low >= high = low
    | f mid = binarySearch f low mid
    | otherwise = binarySearch f (mid + 1) high
  where
    mid = (low + high) `div` 2

-- lower_bound（x以上の最小インデックス）
lowerBound :: (Ord a) => a -> [a] -> Int
lowerBound x xs = go 0 (length xs)
  where
    go l r
        | l >= r = l
        | xs !! mid >= x = go l mid
        | otherwise = go (mid + 1) r
      where
        mid = (l + r) `div` 2

-- upper_bound（xより大きい最小インデックス）
upperBound :: (Ord a) => a -> [a] -> Int
upperBound x xs = go 0 (length xs)
  where
    go l r
        | l >= r = l
        | xs !! mid > x = go l mid
        | otherwise = go (mid + 1) r
      where
        mid = (l + r) `div` 2

-- ========================================
-- その他
-- ========================================

-- 数字の和
digitSum :: Int -> Int
digitSum 0 = 0
digitSum n = n `mod` 10 + digitSum (n `div` 10)

-- n を base 進数に変換
toBase :: Int -> Int -> [Int]
toBase _ 0 = [0]
toBase base n = reverse $ go n
  where
    go 0 = []
    go m = (m `mod` base) : go (m `div` base)

-- base 進数を10進数に変換
fromBase :: Int -> [Int] -> Int
fromBase base digits = foldl' (\acc d -> acc * base + d) 0 digits
