import sys

import accelerate
import diffusers
import numpy
import open_wam
import torch
import transformers

assert sys.version_info[:2] == (3, 12), sys.version
assert torch.__version__ == "2.11.0+cu130", torch.__version__
assert torch.version.cuda == "13.0", torch.version.cuda
assert transformers.__version__ == "5.10.4", transformers.__version__
assert diffusers.__version__ == "0.37.1", diffusers.__version__
assert accelerate.__version__ == "1.13.0", accelerate.__version__
assert numpy.__version__ == "2.4.3", numpy.__version__
assert open_wam.__file__.startswith("/workspace/openwam/"), open_wam.__file__
print(
    f"openwam ok python={sys.version.split()[0]} torch={torch.__version__} "
    f"cuda={torch.version.cuda} transformers={transformers.__version__} "
    f"diffusers={diffusers.__version__} open_wam={open_wam.__file__}"
)
