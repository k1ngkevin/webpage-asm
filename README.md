# webpage-asm

A static webpage served entirely from x86-64 assembly.

This is a tiny Linux HTTP server written in NASM. It opens a TCP socket on port
3000, accepts incoming connections, and responds with a hard-coded HTML page.
There is no C runtime, framework, or web server involved.

## Requirements

- Linux on x86-64
- NASM
- `ld` from GNU binutils

## Install Dependencies

Debian or Ubuntu:

```sh
sudo apt update
sudo apt install nasm binutils
```

Fedora:

```sh
sudo dnf install nasm binutils
```

Arch Linux (btw):

```sh
sudo pacman -S nasm binutils
```

## Build

```sh
nasm -f elf64 main.asm -o main.o
ld main.o -o server
```

## Run

```sh
./server
```

Then open:

```text
http://localhost:3000
```

Or test it from the terminal:

```sh
curl http://localhost:3000
```

## Files

- `main.asm` - socket setup, request loop, and HTTP response
- `constants.inc` - Linux syscall numbers, socket constants, and structs
- `syscalls.inc` - NASM macros for Linux x86-64 syscalls
