{-# OPTIONS_GHC -fno-full-laziness #-}
-- #26763: -fsplit-sections on Windows AArch64.
--
-- With -fsplit-sections every local function is in a section of its own.
--
-- * A case with many alternatives is compiled to a jump table, which on
--   Windows AArch64 holds the differences of block labels and the table's
--   label. They crossed sections, and only came out right when the section of
--   the function ended up behind the table's.
-- * With tables next to code, a call from one local function to another goes
--   to its info label, which is behind the info table in its section. That
--   was a branch that the assembler could not relocate.
--
-- Both are tested by many local functions: where the linker puts the sections
-- depends on their names.
module Main (main) where

sel1 :: Int -> Int
sel1 n = case n `rem` 12 of
  0 -> n * 2 + 0
  1 -> n * 3 + 1
  2 -> n * 4 + 2
  3 -> n * 5 + 3
  4 -> n * 6 + 4
  5 -> n * 7 + 5
  6 -> n * 8 + 6
  7 -> n * 9 + 7
  8 -> n * 10 + 8
  9 -> n * 11 + 9
  10 -> n * 12 + 10
  11 -> n * 13 + 11
  _ -> n
{-# NOINLINE sel1 #-}

sel2 :: Int -> Int
sel2 n = case n `rem` 12 of
  0 -> n * 3 + 0
  1 -> n * 4 + 2
  2 -> n * 5 + 4
  3 -> n * 6 + 6
  4 -> n * 7 + 8
  5 -> n * 8 + 10
  6 -> n * 9 + 12
  7 -> n * 10 + 14
  8 -> n * 11 + 16
  9 -> n * 12 + 18
  10 -> n * 13 + 20
  11 -> n * 14 + 22
  _ -> n
{-# NOINLINE sel2 #-}

sel3 :: Int -> Int
sel3 n = case n `rem` 12 of
  0 -> n * 4 + 0
  1 -> n * 5 + 3
  2 -> n * 6 + 6
  3 -> n * 7 + 9
  4 -> n * 8 + 12
  5 -> n * 9 + 15
  6 -> n * 10 + 18
  7 -> n * 11 + 21
  8 -> n * 12 + 24
  9 -> n * 13 + 27
  10 -> n * 14 + 30
  11 -> n * 15 + 33
  _ -> n
{-# NOINLINE sel3 #-}

sel4 :: Int -> Int
sel4 n = case n `rem` 12 of
  0 -> n * 5 + 0
  1 -> n * 6 + 4
  2 -> n * 7 + 8
  3 -> n * 8 + 12
  4 -> n * 9 + 16
  5 -> n * 10 + 20
  6 -> n * 11 + 24
  7 -> n * 12 + 28
  8 -> n * 13 + 32
  9 -> n * 14 + 36
  10 -> n * 15 + 40
  11 -> n * 16 + 44
  _ -> n
{-# NOINLINE sel4 #-}

sel5 :: Int -> Int
sel5 n = case n `rem` 12 of
  0 -> n * 6 + 0
  1 -> n * 7 + 5
  2 -> n * 8 + 10
  3 -> n * 9 + 15
  4 -> n * 10 + 20
  5 -> n * 11 + 25
  6 -> n * 12 + 30
  7 -> n * 13 + 35
  8 -> n * 14 + 40
  9 -> n * 15 + 45
  10 -> n * 16 + 50
  11 -> n * 17 + 55
  _ -> n
{-# NOINLINE sel5 #-}

sel6 :: Int -> Int
sel6 n = case n `rem` 12 of
  0 -> n * 7 + 0
  1 -> n * 8 + 6
  2 -> n * 9 + 12
  3 -> n * 10 + 18
  4 -> n * 11 + 24
  5 -> n * 12 + 30
  6 -> n * 13 + 36
  7 -> n * 14 + 42
  8 -> n * 15 + 48
  9 -> n * 16 + 54
  10 -> n * 17 + 60
  11 -> n * 18 + 66
  _ -> n
{-# NOINLINE sel6 #-}

sel7 :: Int -> Int
sel7 n = case n `rem` 12 of
  0 -> n * 8 + 0
  1 -> n * 9 + 7
  2 -> n * 10 + 14
  3 -> n * 11 + 21
  4 -> n * 12 + 28
  5 -> n * 13 + 35
  6 -> n * 14 + 42
  7 -> n * 15 + 49
  8 -> n * 16 + 56
  9 -> n * 17 + 63
  10 -> n * 18 + 70
  11 -> n * 19 + 77
  _ -> n
{-# NOINLINE sel7 #-}

sel8 :: Int -> Int
sel8 n = case n `rem` 12 of
  0 -> n * 9 + 0
  1 -> n * 10 + 8
  2 -> n * 11 + 16
  3 -> n * 12 + 24
  4 -> n * 13 + 32
  5 -> n * 14 + 40
  6 -> n * 15 + 48
  7 -> n * 16 + 56
  8 -> n * 17 + 64
  9 -> n * 18 + 72
  10 -> n * 19 + 80
  11 -> n * 20 + 88
  _ -> n
{-# NOINLINE sel8 #-}

sel9 :: Int -> Int
sel9 n = case n `rem` 12 of
  0 -> n * 10 + 0
  1 -> n * 11 + 9
  2 -> n * 12 + 18
  3 -> n * 13 + 27
  4 -> n * 14 + 36
  5 -> n * 15 + 45
  6 -> n * 16 + 54
  7 -> n * 17 + 63
  8 -> n * 18 + 72
  9 -> n * 19 + 81
  10 -> n * 20 + 90
  11 -> n * 21 + 99
  _ -> n
{-# NOINLINE sel9 #-}

sel10 :: Int -> Int
sel10 n = case n `rem` 12 of
  0 -> n * 11 + 0
  1 -> n * 12 + 10
  2 -> n * 13 + 20
  3 -> n * 14 + 30
  4 -> n * 15 + 40
  5 -> n * 16 + 50
  6 -> n * 17 + 60
  7 -> n * 18 + 70
  8 -> n * 19 + 80
  9 -> n * 20 + 90
  10 -> n * 21 + 100
  11 -> n * 22 + 110
  _ -> n
{-# NOINLINE sel10 #-}

sel11 :: Int -> Int
sel11 n = case n `rem` 12 of
  0 -> n * 12 + 0
  1 -> n * 13 + 11
  2 -> n * 14 + 22
  3 -> n * 15 + 33
  4 -> n * 16 + 44
  5 -> n * 17 + 55
  6 -> n * 18 + 66
  7 -> n * 19 + 77
  8 -> n * 20 + 88
  9 -> n * 21 + 99
  10 -> n * 22 + 110
  11 -> n * 23 + 121
  _ -> n
{-# NOINLINE sel11 #-}

sel12 :: Int -> Int
sel12 n = case n `rem` 12 of
  0 -> n * 13 + 0
  1 -> n * 14 + 12
  2 -> n * 15 + 24
  3 -> n * 16 + 36
  4 -> n * 17 + 48
  5 -> n * 18 + 60
  6 -> n * 19 + 72
  7 -> n * 20 + 84
  8 -> n * 21 + 96
  9 -> n * 22 + 108
  10 -> n * 23 + 120
  11 -> n * 24 + 132
  _ -> n
{-# NOINLINE sel12 #-}

sel13 :: Int -> Int
sel13 n = case n `rem` 12 of
  0 -> n * 14 + 0
  1 -> n * 15 + 13
  2 -> n * 16 + 26
  3 -> n * 17 + 39
  4 -> n * 18 + 52
  5 -> n * 19 + 65
  6 -> n * 20 + 78
  7 -> n * 21 + 91
  8 -> n * 22 + 104
  9 -> n * 23 + 117
  10 -> n * 24 + 130
  11 -> n * 25 + 143
  _ -> n
{-# NOINLINE sel13 #-}

sel14 :: Int -> Int
sel14 n = case n `rem` 12 of
  0 -> n * 15 + 0
  1 -> n * 16 + 14
  2 -> n * 17 + 28
  3 -> n * 18 + 42
  4 -> n * 19 + 56
  5 -> n * 20 + 70
  6 -> n * 21 + 84
  7 -> n * 22 + 98
  8 -> n * 23 + 112
  9 -> n * 24 + 126
  10 -> n * 25 + 140
  11 -> n * 26 + 154
  _ -> n
{-# NOINLINE sel14 #-}

sel15 :: Int -> Int
sel15 n = case n `rem` 12 of
  0 -> n * 16 + 0
  1 -> n * 17 + 15
  2 -> n * 18 + 30
  3 -> n * 19 + 45
  4 -> n * 20 + 60
  5 -> n * 21 + 75
  6 -> n * 22 + 90
  7 -> n * 23 + 105
  8 -> n * 24 + 120
  9 -> n * 25 + 135
  10 -> n * 26 + 150
  11 -> n * 27 + 165
  _ -> n
{-# NOINLINE sel15 #-}

sel16 :: Int -> Int
sel16 n = case n `rem` 12 of
  0 -> n * 17 + 0
  1 -> n * 18 + 16
  2 -> n * 19 + 32
  3 -> n * 20 + 48
  4 -> n * 21 + 64
  5 -> n * 22 + 80
  6 -> n * 23 + 96
  7 -> n * 24 + 112
  8 -> n * 25 + 128
  9 -> n * 26 + 144
  10 -> n * 27 + 160
  11 -> n * 28 + 176
  _ -> n
{-# NOINLINE sel16 #-}

-- Local functions that call each other in tail position, and through the jump tables.
loop1 :: Int -> Int -> Int
loop1 0 acc = acc + sel1 acc
loop1 n acc = loop2 (n - 1) (acc `rem` 1000003 + sel1 n)
{-# NOINLINE loop1 #-}

loop2 :: Int -> Int -> Int
loop2 0 acc = acc + sel2 acc
loop2 n acc = loop3 (n - 1) (acc `rem` 1000003 + sel2 n)
{-# NOINLINE loop2 #-}

loop3 :: Int -> Int -> Int
loop3 0 acc = acc + sel3 acc
loop3 n acc = loop4 (n - 1) (acc `rem` 1000003 + sel3 n)
{-# NOINLINE loop3 #-}

loop4 :: Int -> Int -> Int
loop4 0 acc = acc + sel4 acc
loop4 n acc = loop5 (n - 1) (acc `rem` 1000003 + sel4 n)
{-# NOINLINE loop4 #-}

loop5 :: Int -> Int -> Int
loop5 0 acc = acc + sel5 acc
loop5 n acc = loop6 (n - 1) (acc `rem` 1000003 + sel5 n)
{-# NOINLINE loop5 #-}

loop6 :: Int -> Int -> Int
loop6 0 acc = acc + sel6 acc
loop6 n acc = loop7 (n - 1) (acc `rem` 1000003 + sel6 n)
{-# NOINLINE loop6 #-}

loop7 :: Int -> Int -> Int
loop7 0 acc = acc + sel7 acc
loop7 n acc = loop8 (n - 1) (acc `rem` 1000003 + sel7 n)
{-# NOINLINE loop7 #-}

loop8 :: Int -> Int -> Int
loop8 0 acc = acc + sel8 acc
loop8 n acc = loop9 (n - 1) (acc `rem` 1000003 + sel8 n)
{-# NOINLINE loop8 #-}

loop9 :: Int -> Int -> Int
loop9 0 acc = acc + sel9 acc
loop9 n acc = loop10 (n - 1) (acc `rem` 1000003 + sel9 n)
{-# NOINLINE loop9 #-}

loop10 :: Int -> Int -> Int
loop10 0 acc = acc + sel10 acc
loop10 n acc = loop11 (n - 1) (acc `rem` 1000003 + sel10 n)
{-# NOINLINE loop10 #-}

loop11 :: Int -> Int -> Int
loop11 0 acc = acc + sel11 acc
loop11 n acc = loop12 (n - 1) (acc `rem` 1000003 + sel11 n)
{-# NOINLINE loop11 #-}

loop12 :: Int -> Int -> Int
loop12 0 acc = acc + sel12 acc
loop12 n acc = loop13 (n - 1) (acc `rem` 1000003 + sel12 n)
{-# NOINLINE loop12 #-}

loop13 :: Int -> Int -> Int
loop13 0 acc = acc + sel13 acc
loop13 n acc = loop14 (n - 1) (acc `rem` 1000003 + sel13 n)
{-# NOINLINE loop13 #-}

loop14 :: Int -> Int -> Int
loop14 0 acc = acc + sel14 acc
loop14 n acc = loop15 (n - 1) (acc `rem` 1000003 + sel14 n)
{-# NOINLINE loop14 #-}

loop15 :: Int -> Int -> Int
loop15 0 acc = acc + sel15 acc
loop15 n acc = loop16 (n - 1) (acc `rem` 1000003 + sel15 n)
{-# NOINLINE loop15 #-}

loop16 :: Int -> Int -> Int
loop16 0 acc = acc + sel16 acc
loop16 n acc = loop1 (n - 1) (acc `rem` 1000003 + sel16 n)
{-# NOINLINE loop16 #-}

main :: IO ()
main = do
  print (loop1 100 1)
  print (loop2 100 2)
  print (loop3 100 3)
  print (loop4 100 4)
  print (loop5 100 5)
  print (loop6 100 6)
  print (loop7 100 7)
  print (loop8 100 8)
  print (loop9 100 9)
  print (loop10 100 10)
  print (loop11 100 11)
  print (loop12 100 12)
  print (loop13 100 13)
  print (loop14 100 14)
  print (loop15 100 15)
  print (loop16 100 16)
  print (sum [sel1 n + sel2 n + sel3 n + sel4 n + sel5 n + sel6 n + sel7 n + sel8 n | n <- [0 .. 99]])
  print (sum [sel9 n + sel10 n + sel11 n + sel12 n + sel13 n + sel14 n + sel15 n + sel16 n | n <- [0 .. 99]])
