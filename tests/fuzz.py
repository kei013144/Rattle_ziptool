"""Damages a small archive at random, and checks that rzip always ends with one of its own exit statuses.

usage: python3 tests/fuzz.py build/rzip [COUNT]
"""
import collections, io, random, subprocess, sys, tempfile, zipfile
from pathlib import Path

rzip = Path(sys.argv[1]).resolve()
count = int(sys.argv[2]) if len(sys.argv) > 2 else 3000
random.seed(1)

buffer = io.BytesIO()
with zipfile.ZipFile(buffer, "w", zipfile.ZIP_DEFLATED) as archive:
    archive.writestr("a.txt", "hello " * 50)
    archive.writestr("d/b.txt", bytes(range(256)) * 4)
good = buffer.getvalue()

statuses = collections.Counter()
with tempfile.TemporaryDirectory() as folder:
    path = Path(folder) / "damaged.zip"
    for _ in range(count):
        damaged = bytearray(good)
        for _ in range(random.randint(1, 4)):
            damaged[random.randrange(len(damaged))] = random.randrange(256)
        if random.random() < 0.2:
            del damaged[random.randrange(len(damaged)):]
        path.write_bytes(damaged)
        answer = subprocess.run([rzip, "x", path, Path(folder) / "out"], capture_output=True, timeout=20)
        statuses[answer.returncode] += 1

print(dict(sorted(statuses.items())))
assert set(statuses) <= {0, 1, 2}, "rzip crashed"
