import causal_conv1d
import flash_attn
import fla
import torch
import torchvision
import transformers
import triton

assert torch.__version__.startswith("2.6.0"), torch.__version__
assert torch.version.cuda == "12.4", torch.version.cuda
assert torchvision.__version__.startswith("0.21.0"), torchvision.__version__
assert triton.__version__ == "3.2.0", triton.__version__
assert transformers.__version__ == "5.3.0", transformers.__version__
print(
    f"starVLA ok torch={torch.__version__} cuda={torch.version.cuda} "
    f"flash-attn={flash_attn.__version__} fla={fla.__version__} "
    f"causal_conv1d={causal_conv1d.__version__ if hasattr(causal_conv1d, '__version__') else 'imported'}"
)
