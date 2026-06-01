import numpy as np 
import matplotlib.pyplot as plt 
import math 

fs = 1e6
Ts = 1/fs
ADC_BITS = 12
DC_BITS = 12
MAX = 2**(ADC_BITS-1) - 1   # 2047
N = 2100                    # check the same size in verilog testbench! 
print(f"POINT {N}")
fs = 1e6
f = 1000
n = np.arange(N)
A_dig = 512     # <<<<<< elegí un número ENTERO # approx +-1V RAIL TO RAIL 
x_adc = np.round(
    A_dig * np.sin(2*np.pi*f*n/fs)
).astype(np.int16)

y_adc = np.round(
    A_dig * np.sin(2*np.pi*f*n/fs - np.deg2rad(63))
).astype(np.int16)



x64 = x_adc.astype(np.int64)
y64 = y_adc.astype(np.int64)
Sxxt = np.sum(x64 * x64)
Syyt = np.sum(y64 * y64)
Sxyt = np.sum(x64 * y64)

Sxx_2048 = np.sum(x64[0:2048] * x64[0:2048])
Syy_2048 = np.sum(y64[0:2048] * y64[0:2048])
Sxy_2048 = np.sum(x64[0:2048] * y64[0:2048])



print(f"total points sum{N}")
print(f"sxxt: {Sxxt}") 
print(f"sxyt: {Sxyt}")  #VALUE TEST! 
print(f"syyt: {Syyt}") 


print("total points sum 2048")
print(f"sxxt: {Sxx_2048}") 
print(f"sxyt: {Sxy_2048}")  #VALUE TEST! 
print(f"syyt: {Syy_2048}") 

Q = Sxx_2048*Syy_2048-Sxy_2048*Sxy_2048 ; 
sqrt = math.sqrt(Q)
print("input sqrt Hex:", format(Q, '024x'))
print (f"sqrt_compute {sqrt}")
# print("input sqrt :", format(sqrt, '012x'))

val = int("092cbc40", 16)
print(val)

val1 = int("092cbc40", 16)

real = val1 / (2**8)
print(real)


with open("x_input.txt", "w") as fx, open("y_input.txt", "w") as fy:
    for val_x, val_y in zip(x_adc, y_adc):
        # El & 0xFFF asegura que los números negativos se guarden correctamente en 12 bits
        fx.write(format(val_x & 0xFFF, '03x') + "\n")
        fy.write(format(val_y & 0xFFF, '03x') + "\n")
print("\nArchivos 'x_input.txt' y 'y_input.txt' generados correctamente.")
