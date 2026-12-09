import numpy as np, sys
from PIL import Image
from tflite_runtime.interpreter import Interpreter, load_delegate

MODEL = "/opt/coral/mobilenet_v2_1.0_224_inat_bird_quant_edgetpu.tflite"
IMG   = "/opt/coral/grace_hopper.bmp"

print("chargement du delegate Edge TPU...")
delegate = load_delegate("libedgetpu.so.1")
print("delegate charge:", delegate)

interp = Interpreter(model_path=MODEL, experimental_delegates=[delegate])
interp.allocate_tensors()
inp = interp.get_input_details()[0]
out = interp.get_output_details()[0]
print("input :", inp["shape"], inp["dtype"])
print("output:", out["shape"], out["dtype"])

img = Image.open(IMG).convert("RGB").resize((224, 224))
arr = np.expand_dims(np.asarray(img, dtype=np.uint8).astype(np.uint8), axis=0)
interp.set_tensor(inp["index"], arr)
interp.invoke()
res = interp.get_tensor(out["index"])[0]

labels = [l.strip() for l in open("/opt/coral/inat_bird_labels.txt")]
top = np.argsort(res)[-3:][::-1]
print("--- top 3 ---")
for i in top:
    print(f"  {labels[i][:60]:60s} {res[i]/255.0*100:5.1f}%")
print("INFERENCE OK")
