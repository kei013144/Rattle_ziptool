"""Checks rzip on the sample archives, and against Python's zipfile.

usage: python3 tests/check.py build/rzip
"""
import filecmp, subprocess, sys, tempfile, zipfile
from pathlib import Path

rzip = Path(sys.argv[1]).resolve()
here = Path(__file__).resolve().parent

with tempfile.TemporaryDirectory() as folder:
    folder = Path(folder)
    samples = folder / "samples"
    subprocess.run([sys.executable, here / "make_samples.py", samples], check=True)

    def extract(name):
        out = folder / name
        answer = subprocess.run([rzip, "x", samples / f"{name}.zip", out], capture_output=True, text=True)
        return answer.returncode, answer.stdout, out

    status, text, out = extract("good")
    assert status == 0, text
    expected = folder / "expected"
    with zipfile.ZipFile(samples / "good.zip") as archive:
        archive.extractall(expected)
        for name in archive.namelist():
            assert filecmp.cmp(out / name, expected / name, shallow=False), name

    assert extract("truncated")[0] == 1

    status, text, out = extract("crc")
    assert status == 2 and "CRC mismatch" in text and not (out / "a.txt").exists()

    status, text, out = extract("slip")
    assert status == 2 and "../evil.txt: refused" in text
    assert (out / "ok.txt").exists() and not (folder / "evil.txt").exists()

    status, text, out = extract("bomb")
    assert status == 2 and "too large" in text and not (out / "hello.txt").exists()

print("All checks passed")
