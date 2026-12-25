import importlib.metadata as md

from packaging.version import Version

REQS = (
    ("numpy", "1.23", ("numpy",)),
    ("pyyaml", "6", ("PyYAML",)),
    ("opencv-python-headless", "4.8", ("opencv-python-headless",)),
    ("h5py", "3.8", ("h5py",)),
    ("websockets", "14.0", ("websockets",)),
    ("msgpack", "1.0.8", ("msgpack",)),
    ("msgpack-numpy", "0.4.8", ("msgpack-numpy",)),
    ("pydantic", "2.5", ("pydantic",)),
)

failed = []
for label, minimum, names in REQS:
    found = None
    version = None
    for name in names:
        try:
            version = md.version(name)
            found = name
            break
        except md.PackageNotFoundError:
            continue
    if found is None:
        failed.append(f"{label}>={minimum} missing")
        continue
    if Version(version.split("+")[0]) < Version(minimum):
        failed.append(f"{label}>={minimum} installed={version}")
        continue
    print(f"OK {label}>={minimum} installed={version}")

import cv2
import h5py
import msgpack
import msgpack_numpy
import numpy
import pydantic
import websockets
import yaml
from websockets.asyncio.server import serve

assert numpy.__version__ == "2.4.3", numpy.__version__
_ = (cv2, h5py, msgpack, msgpack_numpy, pydantic, websockets, yaml, serve)

if failed:
    raise SystemExit("xpolicylab deps failed: " + "; ".join(failed))
print("xpolicylab deps ok")
