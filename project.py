"""One-command build and deployment. Python 3.10+ and the standard library."""
import argparse
import hashlib
import io
import json
import os
import platform
import re
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PLACE = ROOT / "SkyExpress.rbxl"
VERSION = "0.11.2"
ARCHIVES = {
    "linux-x86_64": "319d7ffaca3a0c18ce3bea918f05a9c4d92baec66b9dde4b497d528bdead6b7e",
    "linux-aarch64": "54cddb21812ef229769036b63ddd69ab1fecdc66f72ee1559f5c7874bf2ec33a",
    "macos-aarch64": "36f4fddf552d1f18d33dfde431085a57a849f4f76b400dcaeca4d81a95557593",
    "macos-x86_64": "6cc504d9910ec77f0c5b06bfe3d0a3bbf0d68220115eb8a84418ec0d0f71988a",
    "windows-aarch64": "bf152ed4070405864abc5a92f36655ef6a2d4d92e36f32151869ec55fdb4553e",
    "windows-x86_64": "6d57c0becb358e5865abc60a5b8c442f4a48e3882439c6e7c39f24216b623790",
}
FIELDS = ("ROBLOX_UNIVERSE_ID", "ROBLOX_PLACE_ID", "ROBLOX_API_KEY")
API = "https://apis.roblox.com/"


def install_lune():
    system = {"Darwin": "macos"}.get(platform.system(), platform.system().lower())
    arch = platform.machine().lower()
    target = system + "-" + {"amd64": "x86_64", "arm64": "aarch64"}.get(arch, arch)
    if target not in ARCHIVES:
        raise ValueError(f"No bundled Lune installer for {target}.")
    tools = ROOT / ".tools"
    tools.mkdir(exist_ok=True)
    name = "lune.exe" if system == "windows" else "lune"
    archive = tools / f"lune-{VERSION}-{target}.zip"
    if not archive.exists():
        url = f"https://github.com/lune-org/lune/releases/download/v{VERSION}/{archive.name}"
        print(f"Downloading Lune {VERSION} for {target}…", flush=True)
        with urllib.request.urlopen(url, timeout=90) as response:
            data = response.read()
    else:
        data = archive.read_bytes()
    if hashlib.sha256(data).hexdigest() != ARCHIVES[target]:
        raise ValueError("Lune checksum mismatch. Check or remove the cached .tools ZIP.")
    if not archive.exists():
        archive.write_bytes(data)
    binary = tools / name
    with zipfile.ZipFile(io.BytesIO(data)) as package:
        binary.write_bytes(package.read(name))
    binary.chmod(0o755)
    return binary


def build():
    binary = install_lune()
    env = {k: v for k, v in os.environ.items() if k not in FIELDS}
    for script in ("build", "verify", "test", "pilotTest", "flightTest", "hudTest", "landscapeTest"):
        subprocess.run([str(binary), "run", script + ".luau"], cwd=ROOT, env=env, check=True)
    data = PLACE.read_bytes()
    if not data.startswith(b"<roblox!"):
        raise ValueError("Invalid binary place.")
    print(f"OK • {PLACE.name} • SHA256 {hashlib.sha256(data).hexdigest()}", flush=True)
    return data


def config():
    values = {}
    file = ROOT / ".env"
    if file.exists():
        for number, line in enumerate(file.read_text(encoding="utf-8-sig").splitlines(), 1):
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            key, sep, value = line.partition("=")
            key = key.strip()
            if key not in FIELDS or not sep or key in values:
                raise ValueError(f"Invalid .env entry on line {number}.")
            values[key] = value.strip()
    for key in FIELDS:
        if os.getenv(key) is not None:
            values[key] = os.environ[key].strip()
        if not values.get(key):
            raise ValueError(f"Missing {key}. Copy .env.example to .env or set environment variables.")
    for key in FIELDS[:2]:
        if not re.fullmatch(r"[1-9][0-9]{0,18}", values[key]):
            raise ValueError(f"Expected a positive numeric ID in {key}.")
    if not re.fullmatch(r"[!-~]+", values[FIELDS[2]]):
        raise ValueError("Invalid API key format.")
    return tuple(values[k] for k in FIELDS)


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def publish(data, values, opener=None):
    universe, place, key = values
    if opener is None:
        opener = urllib.request.build_opener(NoRedirect)
    with opener.open(API + f"universes/v1/places/{place}/universe", timeout=20) as response:
        if str(json.load(response).get("universeId")) != universe:
            raise ValueError("Place ID does not belong to this Universe ID. Upload cancelled.")
    path = f"universes/v1/{universe}/places/{place}/versions?versionType=Published"
    request = urllib.request.Request(
        API + path, data=data, method="POST",
        headers={"x-api-key": key, "Content-Type": "application/octet-stream"},
    )
    print(f"Publishing place {place} in universe {universe}…", flush=True)
    with opener.open(request, timeout=90) as response:
        version = json.load(response).get("versionNumber")
    if type(version) is not int or version < 1:
        raise ValueError("Missing version number. Check Roblox history before retrying.")
    print(f"Published version {version} • https://www.roblox.com/games/{place}/")
    return version


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", nargs="?", choices=("build", "publish"), default="build")
    action = parser.parse_args().command
    values = config() if action == "publish" else None
    data = build()
    if values:
        publish(data, values)


if __name__ == "__main__":
    try:
        main()
    except urllib.error.HTTPError as error:
        sys.exit(f"HTTP {error.code} from {urllib.parse.urlsplit(error.url).hostname}. See README.md.")
    except (ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
    except OSError as error:
        sys.exit(f"{type(error).__name__}. Check connectivity, file access and version history before retrying.")
