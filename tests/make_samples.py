"""Writes sample archives, including damaged and hostile ones."""
import struct, sys, zipfile
from pathlib import Path

out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)

with zipfile.ZipFile(out / "good.zip", "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("hello.txt", "Hello from Rattle!\n")
    z.writestr("docs/日本語.txt", "こんにちは、Rattle。\n" * 200)
    z.writestr("docs/big.csv", "".join(f"{i},{i * i}\n" for i in range(20000)))
    z.writestr(zipfile.ZipInfo("stored.bin"), bytes(range(256)))

good = (out / "good.zip").read_bytes()
(out / "truncated.zip").write_bytes(good[: len(good) // 2])

with zipfile.ZipFile(out / "crc.zip", "w") as z:
    z.writestr("a.txt", "important data")
raw = bytearray((out / "crc.zip").read_bytes())
raw[raw.index(b"important")] ^= 1
(out / "crc.zip").write_bytes(raw)

with zipfile.ZipFile(out / "slip.zip", "w") as z:
    z.writestr("ok.txt", "fine\n")
    z.writestr("../evil.txt", "escaped!\n")

# Claims that the first file unpacks to about 4 GB.
bomb = bytearray(good)
at = bomb.index(b"PK\x01\x02")
struct.pack_into("<I", bomb, at + 24, 0xFFFFFFF0)
(out / "bomb.zip").write_bytes(bomb)
