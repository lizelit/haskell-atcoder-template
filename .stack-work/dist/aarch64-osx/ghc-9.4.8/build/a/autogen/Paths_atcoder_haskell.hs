{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
{-# OPTIONS_GHC -w #-}
module Paths_atcoder_haskell (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where


import qualified Control.Exception as Exception
import qualified Data.List as List
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude


#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,1,0,0] []

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir `joinFileName` name)

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath



bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath
bindir     = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/bin"
libdir     = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/lib/aarch64-osx-ghc-9.4.8/atcoder-haskell-0.1.0.0-I0VTqp9LXtwC62mk7o1QY3-a"
dynlibdir  = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/lib/aarch64-osx-ghc-9.4.8"
datadir    = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/share/aarch64-osx-ghc-9.4.8/atcoder-haskell-0.1.0.0"
libexecdir = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/libexec/aarch64-osx-ghc-9.4.8/atcoder-haskell-0.1.0.0"
sysconfdir = "/Users/lizelit/Documents/atcoder-haskell/.stack-work/install/aarch64-osx/8a3b8c8e8da9048e1e0f61a2c83f7c0e08675d7e456ad3c658cc4de80f865818/9.4.8/etc"

getBinDir     = catchIO (getEnv "atcoder_haskell_bindir")     (\_ -> return bindir)
getLibDir     = catchIO (getEnv "atcoder_haskell_libdir")     (\_ -> return libdir)
getDynLibDir  = catchIO (getEnv "atcoder_haskell_dynlibdir")  (\_ -> return dynlibdir)
getDataDir    = catchIO (getEnv "atcoder_haskell_datadir")    (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "atcoder_haskell_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "atcoder_haskell_sysconfdir") (\_ -> return sysconfdir)




joinFileName :: String -> String -> FilePath
joinFileName ""  fname = fname
joinFileName "." fname = fname
joinFileName dir ""    = dir
joinFileName dir fname
  | isPathSeparator (List.last dir) = dir ++ fname
  | otherwise                       = dir ++ pathSeparator : fname

pathSeparator :: Char
pathSeparator = '/'

isPathSeparator :: Char -> Bool
isPathSeparator c = c == '/'
