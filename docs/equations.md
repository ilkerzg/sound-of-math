# Diffraction score

[score.scd](../audio/score.scd) specifies each note as a beat position, MIDI pitch, duration, accent and optional glide. The equations below follow the film. [instruments.scd](../audio/instruments.scd) contains the full signal paths.

## Pitch (0.00 s)

At 110 beats per minute, each beat lasts 60/110 seconds. Equal temperament gives the nominal frequency of MIDI note $n$.

```math
f_n=440\cdot 2^{(n-69)/12}
```

| Opening note | MIDI | Target frequency |
| --- | ---: | ---: |
| C♯5 | 73 | 554.37 Hz |
| A4 | 69 | 440.00 Hz |
| G♯4 | 68 | 415.30 Hz |
| F♯4 | 66 | 369.99 Hz |

The fourth note starts one semitone below F♯4 and slides up to it in 76 ms.

For a changing frequency, define the oscillator phase by integration. Each voice uses its own local time in seconds.

```math
\phi(t)=2\pi\int_0^t f(s)\,ds
```

## Kick (4.42 s)

The pitch envelope passes through 1660, 163, 70, 49 and 46.25 Hz over successive segments of 2, 14, 32 and 145 ms. The first few milliseconds supply the snap. The body settles near F♯1.

```math
k(t)=\tanh(1.33\sin(\phi_k(t)+0.9)+c(t))
```

Here $c(t)$ is a brief high-passed noise burst. A separate envelope and gain shape the final hit.

## Sidechain (8.78 s)

The kick sends a second signal to bus 12. Call that envelope $q$ after clamping to the interval from zero to one.

```math
d=1-0.52q,\qquad B_{out}=dB_{in}
```

At full ducking the dry bass retains 48% of its original linear amplitude. The pad and melody share this gain. The effect returns use its square root.

## Glass (13.15 s)

The main sine oscillator in **prism** has a second oscillator inside its phase.

```math
g_1(t)=0.74\sin(\phi(t)+I(t)\sin(2.001\phi(t)))
```

The modulation index falls from 1.7 to 0.43 in 34 ms and reaches 0.045 after another 380 ms. The sound loses brightness as the modulation diminishes. Other partials and a short strike layer complete the glass tone. Try the [isolated phrase](../media/glass.mp3).

## Formants (17.51 s)

The vowel component passes through three resonance centers, measured in Hz.

```math
F_1=340+455u,\quad F_2=870+415u,\quad F_3=2610
```

The envelope $u$ starts at 0, rises to 1, then settles at 0.19. Moving the first two resonances gives the oscillators and filtered noise a vowel sound.

## Vibrato (21.87 s)

```math
f=f_g(1+0.0058\,m\,r\sin(2\pi\cdot5.15t+0.5))
```

The base frequency after the glide is $f_g$. The ramp $r$ rises from 0 to 1 over 310 ms. The mouth control $m$ sets the depth of vibrato and changes the balance between timbres.

## Timbre blend (26.24 s)

```math
P=(1-0.73m)G+0.92mV+T
```

$G$ is the glass body, $V$ is the vowel signal and $T$ is the strike. The upper voice uses $m=0.30$. The lower voice starts an octave below it at $m=0.91$.

## Stereo delay (30.60 s)

```math
(\tau_L,\tau_R)=\frac{60}{110}(0.75,1.25)\approx(0.409,0.682)\,\mathrm{s}
```

The first left tap arrives about 273 ms before the first right tap. A filtered feedback path swaps the channels at a gain of 0.285.

## Mix (34.97 s)

```math
M=D+dN+\sqrt d\,(1.18R+0.49E)
```

$D$ is the drum bus, $N$ the pitched instruments, $R$ the stereo room and $E$ the filtered delay. DC removal, a 27 Hz high-pass and a cut at 320 Hz produce $X$.

## Output (37.15 s)

The `room` synth applies saturation, a limiter with a ceiling of 0.878 and the fade envelope $a(t)$.

```math
y(t)=a(t)\,\mathcal L_{0.878}[\tanh(1.5X(t))]
```
