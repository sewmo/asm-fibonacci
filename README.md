# asm-fibonacci

Prints the Fibonacci sequence up to a limit, in x86-64 assembly.

**Created:** 17 August 2026  
**Last changed:** 17 August 2026

## About

Prints every Fibonacci number up to the limit you give it. String-to-integer and integer-to-string conversion are written by hand.

## Tools and libraries

- [NASM](https://www.nasm.us) (assembler)
- `ld`, from GNU binutils (linker)
- No libraries: it talks to the Linux kernel directly through system calls

## Building

```
nasm -felf64 fib.asm && ld fib.o -o fib
```

## Usage

```
$ ./fib 10
0
1
1
2
3
5
8
```

Exits with code 2 unless it gets exactly one argument.

## To do

- Check that the argument is a number.
- Show a usage message when the argument count is wrong.

## Known bugs

- Limits close to the 64-bit maximum overflow, so the loop doesn't stop where it should.
- The newline is written one byte past the end of the 32-byte output buffer.

## License

MIT, see [LICENSE](LICENSE).
