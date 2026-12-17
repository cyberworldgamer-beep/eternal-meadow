"""Regenerate the original sound bank with numpy and scipy."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
rng=np.random.default_rng(5729)
rate=24000
t=np.arange(rate*15)/rate
def noise(lo,hi):
    return sosfilt(butter(3,[lo,hi],fs=rate,btype='bandpass',output='sos'),rng.normal(size=t.size))
def save(name,v):
    v*=np.clip(np.minimum(t,15-t)*4,0,1)
    write(Path(__file__).with_name(name+'.wav'),rate,(v/max(abs(v))*27000).astype('<i2'))
save('wind',(noise(100,480)+noise(530,1650)*0.12)*(1+0.38*np.sin(t)+0.23*np.sin(2.1*t)))
save('rustle',noise(1400,7800)*(0.08+abs(noise(3,26))*9))
buzz=0
for f in [3850,4210,4930]:
    buzz+=np.sin(6.283*f*t+np.sin(t*198))*np.maximum(0,np.sin(139*t))**2*np.maximum(0,np.cos(t*f/510))**3
save('insects',buzz)
for k in range(3):
    voice=np.zeros_like(t)
    for start in [1,6.8,11.3]:
        for j in range(3+k):
            u=(t-start-j*(0.25-k*0.03))/(0.19-k*0.03)
            freq=2100+400*k+450*np.sin(u*4+j)+rng.uniform(-220,220)+70*np.sin(u*37)
            voice+=np.sin(np.cumsum(freq)*2*np.pi/rate)*np.sin(np.pi*np.clip(u,0,1))**2
    save('finch'+str(k),voice)
