import AtCoder.IO
import AtCoder.Util
import Control.Monad
import Data.Array
import qualified Data.IntMap.Strict as IM
import qualified Data.IntSet as IS
import Data.List
import Data.Set as Set

import AtCoder.DP
import AtCoder.Graph
import AtCoder.UnionFind

main :: IO ()
main = do
    xs <- readInts
    print $ length $ removeDup xs

removeDup = Set.toList . Set.fromList
