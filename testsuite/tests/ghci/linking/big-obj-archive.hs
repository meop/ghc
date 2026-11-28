foreign import ccall "test69999" c_test :: IO Int

main = c_test >>= print
