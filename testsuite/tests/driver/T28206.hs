{-# LANGUAGE TemplateHaskell #-}
module T28206 where

import Language.Haskell.TH

-- The splice makes the external interpreter start.
x :: Int
x = $(litE (integerL 42))
