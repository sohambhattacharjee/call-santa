"""Render four instrumental carols from note scores. Requires NumPy."""
import math
import wave
from pathlib import Path

import numpy as np

RATE = 32000
MEDIA = Path(__file__).resolve().parents[1] / "App" / "Media"
# Each token is a pitch and its duration in quarter-note beats. R is a rest.
SCORES = {
    "bells": (100, 4, "C C C C F C D G", """
E5:1 E5:1 E5:2 E5:1 E5:1 E5:2 E5:1 G5:1 C5:1.5 D5:.5 E5:4
F5:1 F5:1 F5:1.5 F5:.5 F5:1 E5:1 E5:1 E5:.5 E5:.5 D5:1 D5:1 E5:1 D5:1 G5:4
E5:1 E5:1 E5:2 E5:1 E5:1 E5:2 E5:1 G5:1 C5:1.5 D5:.5 E5:4
F5:1 F5:1 F5:1.5 F5:.5 F5:1 E5:1 E5:1 E5:.5 E5:.5 G5:1 G5:1 F5:1 D5:1 C5:4"""),
    "halls": (136, 4, "C G C G C F G C", """
G5:1.5 F5:.5 E5:1 D5:1 C5:1 D5:1 E5:1 C5:1 D5:.5 E5:.5 F5:.5 D5:.5 E5:1.5 D5:.5 C5:2 B4:1 G4:1
G5:1.5 F5:.5 E5:1 D5:1 C5:1 D5:1 E5:1 C5:1 D5:.5 E5:.5 F5:.5 D5:.5 E5:1.5 D5:.5 C5:2 B4:1 C5:1"""),
    "noel": (96, 3, "D G D A D G D A D", """
F#4:.5 E4:.5 D4:1.5 E4:.5 F#4:.5 G4:.5 A4:2 B4:.5 C#5:.5 D5:1 C#5:1 B4:1 A4:2 B4:.5 C#5:.5
D5:1 C#5:1 B4:1 A4:1 B4:1 G4:1 F#4:2 E4:1 D4:3"""),
    "tree": (116, 3, "F F C F F F C F", """
C4:1 F4:1 F4:.67 F4:.33 G4:1 A4:1 A4:1 A4:1 A4:.67 G4:.33 A4:1 Bb4:1 E4:1 G4:1 F4:2
C4:1 F4:1 F4:.67 F4:.33 G4:1 A4:1 A4:1 A4:1 A4:.67 G4:.33 A4:1 Bb4:1 E4:1 G4:1 F4:3""")
}
PITCH = {"C":0,"C#":1,"D":2,"E":4,"F":5,"F#":6,"G":7,"A":9,"Bb":10,"B":11}
def hz(pitch):
    return 440 * 2 ** ((12 * (int(pitch[-1]) + 1) + PITCH[pitch[:-1]] - 69) / 12)

def render(key, bpm, meter, harmony, melody):
    beat = 60 / bpm
    notes = [(p, float(d)) for p,d in (token.split(":") for token in melody.split())]
    total = sum(d for _,d in notes)
    mix = np.zeros(int((total * beat + 1.4) * RATE))
    rng = np.random.default_rng(1225)
    def add(start, signal):
        i = round(start * beat * RATE)
        n = min(len(signal), len(mix)-i)
        if n > 0:
            mix[i:i+n] += signal[:n]
    def tone(start, duration, freq, kind, amp):
        t = np.arange(int(duration*beat*RATE)) / RATE
        phi = 2*np.pi*freq*t
        if kind == "chime":
            s = np.sin(phi) + .46*np.sin(phi*2.01)*np.exp(-5*t) + .16*np.sin(phi*4.1)
        elif kind == "reed":
            s = np.sin(phi) + .34*np.sin(2*phi) + .22*np.sin(3*phi)
        elif kind == "pluck":
            s = np.sin(phi + 1.2*np.exp(-9*t)*np.sin(2*phi)) + .3*np.sin(3*phi)
        else:
            s = np.sin(phi) + .19*np.sin(2*phi)
        env = np.minimum(1,t/.009)*np.minimum(1,(len(t)/RATE-t)/.025)
        decay = 2.6 if kind in ("chime","pluck") else .85
        add(start, amp*env*np.exp(-decay*t)*s)
    pos = 0
    lead = {"bells":"chime","halls":"reed","noel":"pluck","tree":"reed"}[key]
    for pitch,duration in notes:
        tone(pos, duration*.94, hz(pitch),lead,.38)
        pos += duration
    chords = harmony.split()
    for b in range(math.ceil(total)):
        chord = chords[b//meter % len(chords)]
        root = hz(chord+"2")
        pos_in_bar = b % meter
        tone(b, .8, root*(1.5 if pos_in_bar==2 else 1),"bass",.24)
        for ratio in (1, 2**(4/12), 1.5):
            tone(b + (.5 if key=="halls" else .05), .35, root*2*ratio,"pluck",.074)
        if key=="noel":
            tone(b+.5,.48,root*(3 if b%2 else 4),"pluck",.13)
        t = np.arange(int(.14*RATE))/RATE
        if key=="halls" or pos_in_bar==0 or (key=="bells" and pos_in_bar==2):
            add(b,.38*np.sin(2*np.pi*(45*t+1.6*(1-np.exp(-34*t))))*np.exp(-24*t))
        if key=="bells" and pos_in_bar in (1,3):
            add(b,.2*rng.normal(size=len(t))*np.exp(-26*t))
        hat = rng.normal(size=len(t))
        add(b + (2/3 if key=="tree" else .5), .07*np.diff(hat,prepend=0)*np.exp(-55*t))
    delay = int(.095*RATE)
    mix[delay:] += .10*mix[:-delay].copy()
    mix *= .86/max(abs(mix))
    wav = MEDIA / ("song-" + key + ".wav")
    with wave.open(str(wav),"wb") as out:
        out.setparams((1,2,RATE,0,"NONE","uncompressed"))
        out.writeframes((mix*32767).astype("<i2").tobytes())


if __name__ == "__main__":
    for key, score in SCORES.items():
        render(key,*score)
