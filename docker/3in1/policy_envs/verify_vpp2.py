import deepspeed
import torch
import torchvision
import transformers

assert torch.__version__ == "2.11.0+cu130", torch.__version__
assert torchvision.__version__ == "0.26.0+cu130", torchvision.__version__
assert transformers.__version__ == "4.49.0", transformers.__version__
print(
    f"vpp2 ok torch={torch.__version__} torchvision={torchvision.__version__} "
    f"transformers={transformers.__version__} deepspeed={deepspeed.__version__}"
)
