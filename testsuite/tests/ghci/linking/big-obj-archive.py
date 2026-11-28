#!/usr/bin/env python3
# More sections than plain COFF allows (65279), so the assembler writes a bigobj file.
for i in range(70000):
    print(f'int __attribute__((section("text.test{i}"))) test{i}(void) {{ return {i}; }}')
