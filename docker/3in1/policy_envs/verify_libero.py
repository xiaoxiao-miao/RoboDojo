import os

import libero
import mujoco
import open_wam
import robosuite
import torch
import transformers
import diffusers
import accelerate

assert torch.__version__ == "2.11.0+cu130", torch.__version__
assert transformers.__version__ == "5.10.4", transformers.__version__
assert diffusers.__version__ == "0.37.1", diffusers.__version__
assert accelerate.__version__ == "1.13.0", accelerate.__version__
assert mujoco.__version__ == "3.6.0", mujoco.__version__
assert os.environ.get("MUJOCO_GL") == "egl", os.environ.get("MUJOCO_GL")
assert open_wam.__file__.startswith("/workspace/openwam/"), open_wam.__file__
assert libero.__file__.startswith("/opt/LIBERO/"), libero.__file__
print(
    f"libero ok torch={torch.__version__} mujoco={mujoco.__version__} "
    f"robosuite={robosuite.__version__} libero={libero.__file__} "
    f"open_wam={open_wam.__file__}"
)
