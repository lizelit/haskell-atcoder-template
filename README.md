# AtCoder Haskell Template

AtCoder用のHaskellプロジェクトテンプレート（ライブラリ分離版）

## ディレクトリ構成

```
atcoder-haskell/
├── package.yaml          # プロジェクト設定
├── stack.yaml           
├── Makefile             
├── src/                  # 共通ライブラリ
│   └── AtCoder/
│       ├── IO.hs        # 入力処理関数
│       └── Util.hs      # ユーティリティ関数
├── problems/             # 問題ごとのソースコード
│   ├── template.hs      # テンプレート
│   ├── a.hs
│   ├── b.hs
│   └── ...
├── input/                # 入力ファイル
├── expected/             # 期待する出力
└── output/               # 実際の出力
```

## セットアップ

```bash
# 1. プロジェクト作成
stack new atcoder-haskell simple
cd atcoder-haskell

# 2. ディレクトリ構造作成
make init

# 3. 各ファイルを配置
#    - package.yaml
#    - stack.yaml
#    - Makefile
#    - src/AtCoder/IO.hs
#    - src/AtCoder/Util.hs
#    - problems/template.hs

# 4. 初回ビルド
stack build
```

## 使い方

### 問題を解く

```haskell
-- problems/a.hs
import Control.Monad
import AtCoder.IO      -- 入力処理関数
import AtCoder.Util    -- ユーティリティ関数

main :: IO ()
main = do
    n <- readLn :: IO Int
    xs <- readInts
    print $ solve n xs

solve :: Int -> [Int] -> Int
solve n xs = sum xs
```

### ビルドと実行

```bash
# ビルド
stack build

# A問題を実行
stack run a < input/a.txt
# または
make run-a

# テスト
make test-a
```

### 提出

```bash
# ライブラリと統合してクリップボードにコピー
make submit-a
```

`submit-a`コマンドは、`AtCoder.IO`と`AtCoder.Util`の内容を問題ファイルに統合し、
1つのファイルとして提出できる形にします。

## 利用可能な関数

### 入力処理 (AtCoder.IO)

- `readInt :: IO Int` - 1つの整数
- `readInts :: IO [Int]` - 整数のリスト
- `readInteger :: IO Integer` - 1つのInteger
- `readIntegers :: IO [Integer]` - Integerのリスト
- `readDouble :: IO Double`
- `readDoubles :: IO [Double]`
- `readWords :: IO [String]`
- `readString :: IO String`

### ユーティリティ (AtCoder.Util)

- `cumsum` - 累積和
- `factorial` - 階乗
- `comb` - 組み合わせ
- `gcdList`, `lcmList` - 複数のGCD/LCM
- `isPrime` - 素数判定
- `sieve` - エラトステネスの篩
- `divisors` - 約数列挙
- `powMod` - べき乗 (mod)
- `invMod` - 逆元
- `runLength` - ランレングス圧縮
- `binarySearchMin`, `binarySearchMax` - 二分探索

## Tips

### よく使う入力パターン

```haskell
-- 複数行の入力
xss <- replicateM n readInts

-- グリッド
grid <- replicateM h readWords

-- グラフ（辺のリスト）
edges <- replicateM m $ do
    [a, b] <- readInts
    return (a, b)
```

### ライブラリの追加

必要に応じて`src/AtCoder/`に新しいモジュールを追加できます。
例：`src/AtCoder/Graph.hs`など

## コマンド一覧

- `make build` - ビルド
- `make run-a` - A問題を実行
- `make test-a` - A問題をテスト（expected/と比較）
- `make new` - 新しい問題ファイルを作成
- `make submit-a` - A問題を提出用に統合してコピー
- `make clean` - クリーン
- `make init` - ディレクトリ構造を作成
