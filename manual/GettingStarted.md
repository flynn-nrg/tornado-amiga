Getting Started
============

This framework works on macOS and GNU/Linux. It might work on Windows using the [Windows Subsystem for Linux](https://en.wikipedia.org/wiki/Windows_Subsystem_for_Linux), but this hasn't been tested.

**IMPORTANT**: Clone this repository. Do not download a ZIP file.

Before you can use Tornado there's a few things you need to setup:

* A working [clang](https://clang.llvm.org/) or [gcc](https://gcc.gnu.org/) compiler with [AddressSanitizer](https://en.wikipedia.org/wiki/AddressSanitizer) support. macOS uses clang by default and it's available in every GNU/Linux distribution as a package.
* [SDL2](https://www.libsdl.org/). This is used by the posix/SDL target and it's a dependency for ImGui.
* [SDL_Mixer](https://github.com/libsdl-org/SDL_mixer). Used for audio replay.
* A cross-compiler targeting the Amiga (see below).

Amiga cross-compiler
----------------------------

Tornado supports two cross-compilers for generating Amiga code:

* **m68k-amiga-elf-gcc (GCC 15)** — Recommended. Generates better code overall.
* **VBCC** — The original compiler used by Tornado. Still fully supported.

Both compilers use [vasm](http://sun.hasenbraten.de/vasm/) for assembly and [vlink](http://sun.hasenbraten.de/vlink/) for linking.

The host operating system is detected automatically via `uname`. You do not need to set `OSX_HOST` or `LINUX_HOST` variables.

### Installing the GCC 15 toolchain (recommended)


If you already use VSCode, the easiest way to get a working `m68k-amiga-elf-gcc` toolchain is to install [Bartman's Amiga Debugging VSCode extension](https://marketplace.visualstudio.com/items?itemName=BartmanAbyss.amiga-debug). The extension bundles a complete GCC 15 cross-compiler for m68k. Once installed, add the toolchain's `bin` directory to your `PATH` so that `m68k-amiga-elf-gcc` is accessible from the terminal.

macOS users can also install it via [Homebrew](https://brew.sh/):

```shell
brew install tditlu/amiga/bartman-amiga-gcc
```

If you prefer to supply your own toolchain, any `m68k-amiga-elf-gcc` build based on GCC 15 or later will work.

### Installing vasm, vlink and vbcc on macOS

On macOS, install vbcc, vasm and vlink via [Homebrew](https://brew.sh/):

```
brew tap tditlu/amiga
brew install tditlu/amiga/vbcc tditlu/amiga/vasm tditlu/amiga/vlink
```

These are required regardless of whether you use GCC or VBCC as your C compiler, since assembly files are always processed by vasm and linking is always done by vlink using VBCC's runtime libraries.

### Installing vasm, vlink and vbcc on GNU/Linux

On GNU/Linux, build vbcc, vasm and vlink from source and place them in a `toolchain` directory. Set the `TOOLCHAIN` environment variable to point to it. See the scripts in the `scripts/` directory for guidance.

Setting up the environment
----------------------------

To build with GCC 14 (recommended), set:

```
export GCC_ELF_HOST=true
export SHARED=.
```

To build with VBCC (default), only set:

```
export SHARED=.
```

The `SHARED` variable controls where the output binary is placed (`.` means the current directory).

You can either set these before you start working or permanently add them to your `.bashrc` or `.zshrc`.

Adding the external dependencies
----------------------------------------------

Tornado relies on two external source dependencies: [Rocket](https://github.com/rocket/rocket)
(the sync tracker library) and [Dear ImGui](https://github.com/ocornut/imgui)
(used by the debug overlay in the posix/SDL target). These used to be git
submodules, but they are now expected to be checked out separately.

Clone both repositories alongside `tornado-amiga`, i.e. in the same enclosing
directory:

```
mmendez$ cd ..            # move to the directory that contains tornado-amiga
mmendez$ git clone https://github.com/rocket/rocket
mmendez$ git clone https://github.com/ocornut/imgui
```

You should end up with something like this:

```
devel/
├── tornado-amiga/
├── rocket/
└── imgui/
```

The build looks for these dependencies via the `TORNADO_SOURCE_DEPENDENCIES`
variable, which defaults to the directory that encloses `tornado-amiga` (i.e.
`$(TORNADO_BASE)/..`). If you keep `rocket` and `imgui` somewhere else, point the
variable at their parent directory when invoking make, e.g.:

```
mmendez$ make TORNADO_SOURCE_DEPENDENCIES=/path/to/deps
```

To run your 68k assembler routines on the posix build you also need [Musashi](https://github.com/kstenerud/Musashi), cloned in the same place. It is optional: see [Running 68k assembler on the host](Emulated68k.md).

```
mmendez$ git clone https://github.com/kstenerud/Musashi
```

Adding the NDK
----------------------

Download the [Amiga NDK](http://aminet.net/dev/misc/NDK3.2.lha) and unpack it inside of the ```third_party/ndk``` directory. You should end up with a directory structure like this:

```
mmendez$ cd third_party/ndk
mmendez$ tree -d .
.
├── autodocs
│   └── ag
├── dacontrol+trackfile
│   ├── dacontrol
│   └── trackfile
│       └── goodies
├── developerdocumentation
│   └── memorypools
├── examples
│   ├── arexx
│   ├── backfill
│   └── bitmap
├── fd
[...]    
```

Local dependencies
----------------------

If you're on a macOS machine, use Homebrew to install SDL2, SDL_Mixer and pkg-config:

```
brew install pkg-config sdl2 sdl2_mixer
```

On GNU/Linux systems, use your package manager to do the same.

Testing that everything is setup correctly
-------------------------------------------

Let's do a quick test with GCC:

```
mmendez$ cd examples/simple_screen
mmendez$ make clean all
(CC) -> /tmp/build-amiga/amiga/startup.o
(AS) -> /tmp/build-amiga/amiga/cpu.o
(AS) -> /tmp/build-amiga/amiga/aga.o
[...]
(CC) -> /tmp/build-amiga/demo.o
(AS/CHIP) -> /tmp/build-amiga/amiga/paula_output.o
(LD) -> simple_screen.68k
mmendez$ ls -la simple_screen.68k
-rwxr-xr-x@ 1 mmendez  staff  263532  1 Apr 16:19 simple_screen.68k
```

And now let's build the posix version of the zoom effect:

```
mmendez$ cd ../zoom
mmendez$ make -f Makefile_sdl_posix clean all
rm -rf /tmp/build-posix ./zoom.elf
(CC) -> /tmp/build-posix/assets.o
(CC) -> /tmp/build-posix/sdl_posix/display.o
[...]
mmendez$ ls -la zoom.elf
-rwxr-xr-x@ 1 mmendez  staff  11864549  1 Apr 16:21 zoom.elf
```

We're ready to go!
