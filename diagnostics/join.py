"""Reproduce the releases, then build local Studio controls. No upload step."""
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import project

RELEASES = {
    26: ("1f6f7250e5b42f1c81c6619cb81db6f9ca273bde", "dff11cf0b899dfcc76bf6088e63fc68999395fc029f35caa1324d45357dc3ca5"),
    27: ("2fa352f79025896856b29d560254584feec79860", "4f72b2a162d0f29ca6cca8352da9a80d2ab903db5bb90396e03a805a86296677"),
    28: ("c410b00ca4d9824314a8bb5ada00a0ad82a5013f", "cfa7b30b53e815b7a5bfbe1f717114d0532528a11b84c088c068b23fc52e1413"),
}


def main():
    lune = project.install_lune()
    env = {k: v for k, v in os.environ.items() if k not in project.FIELDS}
    output = Path(tempfile.mkdtemp(prefix="join-", dir=ROOT / ".tools"))
    print(f"Studio controls: {output}", flush=True)
    for version, (commit, expected) in RELEASES.items():
        with tempfile.TemporaryDirectory(dir=output) as temp:
            cwd = Path(temp)
            files = ["build", "Route", "Server", "Flight", "Client", "scenery"]
            if version >= 27:
                files.append("depot")
            for name in files:
                filename = name + ".luau"
                data = subprocess.check_output(["git", "show", f"{commit}:{filename}"], cwd=ROOT)
                (cwd / filename).write_bytes(data)
            subprocess.run([lune, "run", "build.luau"], cwd=cwd, env=env, check=True)
            place = cwd / "SkyExpress.rbxl"
            if hashlib.sha256(place.read_bytes()).hexdigest() != expected:
                raise ValueError(f"Local build does not match version {version}")
            place.rename(output / f"v{version}.rbxl")
    # Test the fix from the working tree separately from the byte-exact snapshots.
    with tempfile.TemporaryDirectory(dir=output) as temp:
        cwd = Path(temp)
        for src in ROOT.glob("*.luau"):
            (cwd / src.name).write_bytes(src.read_bytes())
        subprocess.run([lune, "run", "build.luau"], cwd=cwd, env=env, check=True)
        (cwd / "SkyExpress.rbxl").rename(output / "candidate.rbxl")
    for script in ("controls", "startup"):
        subprocess.run([lune, "run", ROOT / "diagnostics" / (script + ".luau")],
                       cwd=output, env=env, check=True)


if __name__ == "__main__":
    main()
