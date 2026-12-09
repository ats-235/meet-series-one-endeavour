import numpy as np, time
from PIL import Image
from tflite_runtime.interpreter import Interpreter, load_delegate
MODEL="/opt/coral/mobilenet_v2_1.0_224_inat_bird_quant_edgetpu.tflite"
IMG="/opt/coral/grace_hopper.bmp"
it = Interpreter(model_path=MODEL, experimental_delegates=[load_delegate("libedgetpu.so.1")])
it.allocate_tensors()
i = it.get_input_details()[0]
arr = np.expand_dims(np.asarray(Image.open(IMG).convert("RGB").resize((224,224)), dtype=np.uint8), 0)
it.set_tensor(i["index"], arr); it.invoke()
n = 100; t0 = time.perf_counter()
for _ in range(n):
    it.set_tensor(i["index"], arr); it.invoke()
dt = (time.perf_counter()-t0)/n*1000
print(f"EDGE TPU   : {dt:6.2f} ms par inference  ({1000/dt:6.1f} img/s)")
