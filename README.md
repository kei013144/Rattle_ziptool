# Rattle_ziptool

![Language](https://img.shields.io/badge/Language-Rattle-orange)
![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20WSL2-blue?logo=linux&logoColor=white)
![CPU](https://img.shields.io/badge/CPU-x86--64%20(AVX2)-lightgrey)
![Proofs](https://img.shields.io/badge/Proofs-memory%20safety-yellow)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

![rzip extracts a valid archive and refuses an unsafe name and a damaged file](docs/usage.gif)

A small unzip tool, `rzip`, written in [Rattle](https://github.com/anthropics/rattle), Anthropic's research language for formally verified programs.
It reads the ZIP container itself and hands the compressed data to the `inflate` from Rattle's zlib example.

> [!WARNING]
> `build.sh` checks **no proofs**. It uses a shortcut that compiles the program without Rattle's prover. To check them, use [`prove.sh`](#checking-the-proofs), and read there what they don't cover.

- Lists and extracts ZIP files that use the stored and deflate methods
- Checks the length before every read of the ZIP container, so a damaged file ends in an error message
- Refuses names that could escape the output folder (Zip Slip), such as `../evil.txt`
- Refuses a file that claims to unpack to more than 256 MiB, as a guard against zip bombs
- Checks the CRC-32 of each file before writing it
- Supports UTF-8 file names
- Adds an optional right-click menu on Windows that runs the tool in WSL2

## Contents

- [Requirements](#requirements)
- [Getting started](#getting-started)
- [Usage](#usage)
- [Checking the proofs](#checking-the-proofs)
- [Tests](#tests)
- [Right-click menu on Windows](#right-click-menu-on-windows)
- [Limitations](#limitations)
- [Folder structure](#folder-structure)
- [License](#license)

## Requirements

Rattle only targets x86-64 Linux. **On Windows, use WSL2.** Otherwise, use a Linux machine.

| Item | Details |
| --- | --- |
| OS | Linux, or Windows 11 with WSL2 |
| CPU | x86-64 with AVX2 |
| Memory | About 24 GB for Linux or WSL2. Resolving the standard library's names alone takes 17 GB. |
| Tools | `git`, `curl`, Bash and [rustup](https://rustup.rs) |
| Tested on | Ubuntu 24.04 on WSL2 |

WSL2 gets half of the PC's memory by default. To raise that, put this in `C:\Users\<you>\.wslconfig`, and then run `wsl --shutdown`.

```ini
[wsl2]
memory=26GB
swap=16GB
```

## Getting started

Run these in Linux or in a WSL2 terminal.

```sh
git clone https://github.com/kei013144/Rattle_ziptool
cd Rattle_ziptool
./build.sh
```

`build.sh` downloads a fixed commit of Rattle, builds its proof assistant AnTT, and compiles `rzip` with it. On 28 threads and 26 GB of memory, that took about 10 minutes for AnTT and 11 for `rzip`. Everything stays in `build/`. Set `JOBS` to change how many processes run at once. Each takes about 4 GB.

## Usage

```sh
build/rzip list archive.zip
build/rzip x archive.zip output-folder
```

Extracting overwrites files of the same name in the output folder.

| Exit status | Meaning |
| --- | --- |
| 0 | Every file was extracted |
| 1 | The archive couldn't be read, or the arguments were wrong |
| 2 | Some files were refused or damaged |

## Checking the proofs

`prove.sh` needs [Bazelisk](https://bazel.build/install/bazelisk) installed as `bazel`, gcc, and rustup.

```sh
./prove.sh
```

The first run builds Rattle's own compiler from source. Rattle's authors estimate four to six hours on 12 cores, and it took 2 hours 13 minutes here. After that, checking `rzip` and the libraries under it took about 2 and a half minutes. The result is `build/rzip-proved`.

While you edit, `bazel run //:rzip.dev` rechecks only what changed, and lists the goals that are still open.

| Claim | Proved |
| --- | --- |
| No read out of bounds and no arithmetic overflow, for any input | Yes, given [what Rattle trusts](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md) |
| The files come out with the right contents | No |
| No file is written outside the output folder | No |
| It always ends, and never panics | No |

The third row matters. The contract of `is_safe_name` only says that an accepted name isn't empty. If you delete the lines that refuse `../`, the proofs still pass, and only `tests/check.py` notices.

## Tests

```sh
python3 tests/check.py build/rzip   # good, damaged and hostile archives, compared with Python's zipfile
python3 tests/fuzz.py build/rzip    # 3,000 archives with random damage
```

Passing tests isn't a proof. They only cover the archives that they try.

## Right-click menu on Windows

1. In WSL2, copy the tool to where the menu looks for it.

   ```sh
   install -D build/rzip ~/.local/bin/rzip
   ```

2. In PowerShell, from a copy of this repository on a Windows drive, add the menu item for your user.

   ```powershell
   powershell -ExecutionPolicy Bypass -File windows\install.ps1
   ```

3. Right-click a `.zip` file and choose **Show more options > Extract with rzip (Rattle)**. The files go to a new folder beside it.

`windows\uninstall.ps1` removes the menu item.

## Limitations

- `build.sh` checks no proofs and no borrows, so Rattle makes no promises about `build/rzip`.
- The proofs cover memory safety, and not what the tool is meant to do.
- Encrypted archives, ZIP64 and compression methods other than deflate aren't supported.
- File times and permissions aren't restored.

## Folder structure

| Path | Contents |
| --- | --- |
| `src/main.rt` | The command line, and extracting to files |
| `src/zip.rt` | The parser of the ZIP container, and the check of file names |
| `src/crc.rt` | CRC-32 |
| `proofs/` | Loop invariants, and two lemmas on joining bytes |
| `tests/` | The tests, and a script that writes sample archives |
| `patches/` | A one-word change to Rattle's stage 0, which doesn't know `mkdir` |
| `windows/` | The right-click menu |
| `build.sh` | The quick build, without proofs |
| `prove.sh`, `*.bazel` | The build that checks the proofs |

## License

The source code in this repository is open source under the [MIT License](LICENSE).
Rattle and its zlib example are downloaded when you build. They are copyright Anthropic PBC, under the [Apache License 2.0](https://github.com/anthropics/rattle/blob/main/LICENSE).
