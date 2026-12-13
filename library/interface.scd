{ |defs, add|

defs.(SynthDef(\uiContact, { |seed=1, hz=540, gap=0.048, tail=0.077, snap=0.5, rebound=0.54|
    var pulse, key, air, press, lift;
    RandSeed.ir(1,seed);
    pulse = EnvGen.ar(Env.perc(0.0006,tail,1,-7));
    key = SinOsc.ar(hz * [1, 1.76, 3.08],0,[0.62,0.25,0.13]).sum * pulse;
    air = BPF.ar(WhiteNoise.ar, (hz*3.6)+600,0.89) * EnvGen.ar(Env.perc(0.0005,tail*0.29,1,-6));
    press = (key + (air*snap)) * 0.54;
    lift = SinOsc.ar(hz * [1.17,2.53],0,[0.37,0.14]).sum * pulse;
    lift = DelayC.ar((lift + (air*0.32))*rebound,0.26,gap);
    Line.kr(0,1,gap+tail+0.01,doneAction:2);
    Out.ar(0,Pan2.ar(press,-0.12)+Pan2.ar(lift,0.13));
}));
add.("ui-slate-key", "Slate Key", "Key clicks", \uiContact,[\hz,443,\gap,0.047,\tail,0.086,\snap,0.34,\rebound,0.41]);

defs.(SynthDef(\fxCatch, { |seed=1, gap=0.073, hz=852, spring=0.17|
    var pair, out, tail, impulse, at, shape;
    var tr, latch, wire, snap, rub;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr=impulse+(at.(0.017)*0.29)+(at.(gap)*1.36)+(at.(gap+0.013)*0.53);
    latch=Mix(Ringz.ar(tr,hz*[0.42,0.7,1.24,3.56,5.37],[0.053,0.026,0.045,0.021,0.013],[0.19,0.39,0.34,0.28,0.17]));
    wire=Ringz.ar(at.(gap),2491,spring,0.12);
    snap=HPF.ar(WhiteNoise.ar,800)*shape.(tr,0.00009,0.013)*0.96;
    rub=BPF.ar(WhiteNoise.ar,1300,1.17)*shape.(impulse,0.012,gap*1.5)*0.22;
    pair=Pan2.ar(latch+wire+snap+rub,0.11);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.063);
    out = HPF.ar(out,30) * 0.53;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.31,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("ui-camera-latch","Camera Latch","Key clicks",\fxCatch,[\gap,0.073, \hz,852, \spring,0.17]);

add.("ui-micro-switch", "Micro Switch", "Key clicks", \uiContact,[\hz,972,\gap,0.017,\tail,0.032,\snap,0.74,\rebound,0.67]);
add.("ui-ivory-button", "Ivory Button", "Key clicks", \uiContact,[\hz,676,\gap,0.063,\tail,0.121,\snap,0.21,\rebound,0.31]);
add.("ui-space-bar", "Space Bar", "Key clicks", \uiContact,[\hz,225,\gap,0.080,\tail,0.148,\snap,0.65,\rebound,0.62]);
add.("ui-pen-detent", "Pen Detent", "Key clicks", \uiContact,[\hz,800,\gap,0.153,\tail,0.055,\snap,0.95,\rebound,0.83]);
add.("ui-silent-cap", "Silent Cap", "Key clicks", \uiContact,[\hz,381,\gap,0.030,\tail,0.047,\snap,0.11,\rebound,0.16]);

defs.(SynthDef(\uiBubble, { |seed=1, start=340, apex=775, end=605, len=0.19, bend=0.37, rubber=0.33|
    var pitch, env, pm, pop;
    RandSeed.ir(1,seed);
    pitch = EnvGen.ar(Env([start,apex,end],[len*bend,len*(1-bend)],\exp));
    env = EnvGen.ar(Env([0,1,0.57,0],[0.003,len*0.23,len*0.75],[-1,-3,-4]),doneAction:2);
    pm = SinOsc.ar(pitch*1.51,0,rubber*env);
    pop = SinOsc.ar(pitch,pm) + (SinOsc.ar(pitch*2.01)*0.13);
    Out.ar(0,Pan2.ar(pop,Line.kr(-0.15,0.15,len),env*0.59));
}));
add.("ui-bubble-open", "Bubble Open", "Soft pops", \uiBubble,[\start,290,\apex,821,\end,702,\len,0.146,\bend,0.27,\rubber,0.15]);
add.("ui-bubble-close", "Bubble Close", "Soft pops", \uiBubble,[\start,811,\apex,395,\end,244,\len,0.203,\bend,0.32,\rubber,0.29]);
add.("ui-rubber-band", "Rubber Band", "Soft pops", \uiBubble,[\start,140,\apex,565,\end,193,\len,0.28,\bend,0.52,\rubber,1.45]);
add.("ui-droplet", "Droplet", "Soft pops", \uiBubble,[\start,738,\apex,1530,\end,1250,\len,0.111,\bend,0.33,\rubber,0.07]);
add.("ui-thumb-press", "Thumb Press", "Soft pops", \uiBubble,[\start,365,\apex,127,\end,185,\len,0.096,\bend,0.39,\rubber,0.81]);
add.("ui-toast-up", "Toast Up", "Soft pops", \uiBubble,[\start,185,\apex,332,\end,776,\len,0.347,\bend,0.19,\rubber,0.48]);
add.("ui-dock-snap", "Dock Snap", "Soft pops", \uiBubble,[\start,967,\apex,440,\end,527,\len,0.175,\bend,0.23,\rubber,0.89]);

defs.(SynthDef(\uiWheel, { |seed=1, from=32, to=7, len=0.66, hz=765, wear=0.28, spread=0.56|
    var trig, env, tick, pitch, gate;
    RandSeed.ir(1,seed);
    trig = Impulse.ar(XLine.ar(from,to,len));
    env = Decay2.ar(trig,0.0007,0.024);
    pitch = TRand.ar(hz*0.91,hz*1.1,trig);
    tick = SinOsc.ar(pitch,SinOsc.ar(pitch*2.1)*0.77);
    tick = (tick*0.62) + (BPF.ar(PinkNoise.ar,hz*3.3,1.2)*wear*3);
    gate = EnvGen.kr(Env([1,0.8,0],[len*0.87,len*0.13],[0,-2]),doneAction:2);
    Out.ar(0,Pan2.ar(tick,Line.kr(spread.neg,spread,len),env*gate*0.79));
}));
add.("ui-slow-scroll", "Slow Scroll", "Detents", \uiWheel,[\from,16,\to,5,\len,1.13,\hz,446,\wear,0.62,\spread,0.20]);
add.("ui-fast-scroll", "Fast Scroll", "Detents", \uiWheel,[\from,57,\to,11,\len,0.61,\hz,968,\wear,0.17,\spread,-0.49]);
add.("ui-focus-ring", "Focus Ring", "Detents", \uiWheel,[\from,18,\to,29,\len,0.45,\hz,620,\wear,0.51,\spread,-0.32]);
add.("ui-step-dial", "Step Dial", "Detents", \uiWheel,[\from,8,\to,8,\len,0.51,\hz,1046,\wear,0.10,\spread,0.77]);
add.("ui-reel-wind", "Reel Wind", "Detents", \uiWheel,[\from,6,\to,56,\len,1.08,\hz,364,\wear,0.44,\spread,0.61]);
add.("ui-steel-slider", "Steel Slider", "Detents", \uiWheel,[\from,42,\to,23,\len,0.275,\hz,1202,\wear,0.83,\spread,0.26]);

defs.(SynthDef(\uiFelt, { |seed=1, low=800, high=4200, len=0.35, width=0.6, seam=0.12, pan=0.6|
    var sweep, brush, env, stop, cloth;
    RandSeed.ir(1,seed);
    sweep = XLine.ar(low,high,len);
    brush = BPF.ar(PinkNoise.ar, [sweep,sweep*1.47],width).sum;
    env = EnvGen.ar(Env([0,1,0.36,0],[0.018,len*0.58,len*0.42],[1,-1,-5]));
    stop = DelayC.ar(SinOsc.ar(305,0,seam)*EnvGen.ar(Env.perc(0.001,0.055)),1.0,len*0.81);
    cloth = (brush*env*1.46).tanh + stop;
    Line.kr(0,1,len+0.1,doneAction:2);
    Out.ar(0,Pan2.ar(cloth,Line.kr(pan.neg,pan,len),0.78));
}));
add.("ui-page-over", "Page Over", "Surface gestures", \uiFelt,[\low,940,\high,4260,\len,0.37,\width,0.95,\seam,0.24,\pan,0.60]);
add.("ui-page-back", "Page Back", "Surface gestures", \uiFelt,[\low,3920,\high,630,\len,0.426,\width,0.79,\seam,0.18,\pan,-0.66]);
add.("ui-tab-snap", "Tab Snap", "Surface gestures", \uiFelt,[\low,1300,\high,2650,\len,0.123,\width,1.2,\seam,0.46,\pan,0.22]);
add.("ui-felt-drag", "Felt Drag", "Surface gestures", \uiFelt,[\low,405,\high,1089,\len,0.68,\width,0.73,\seam,0.13,\pan,-0.23]);
add.("ui-pencil-flick", "Pencil Flick", "Surface gestures", \uiFelt,[\low,3120,\high,4980,\len,0.251,\width,0.44,\seam,0.07,\pan,-0.72]);
add.("ui-shade-pull", "Shade Pull", "Surface gestures", \uiFelt,[\low,2280,\high,263,\len,0.859,\width,0.50,\seam,0.31,\pan,0.39]);

defs.(SynthDef(\uiCadence, { |seed=1, root=440, middle=4, last=7, gap=0.085, swing=1, hold=0.42, color=0.27|
    var tones, finish;
    RandSeed.ir(1,seed);
    finish = gap*(1+swing);
    tones = [0,middle,last].collect { |n,i|
        var f, env, note;
        f = root*n.midiratio;
        env = EnvGen.ar(Env.perc(0.005,hold*[0.55,0.64,1][i],1,-4));
        note = SinOsc.ar(f,SinOsc.ar(f*2,0,color*env))*env;
        note = DelayC.ar(note,0.61,[0,gap,finish][i]);
        Pan2.ar(note,[-0.31,0.29,0][i],[0.48,0.42,0.54][i]);
    };
    Line.kr(0,1,finish+hold+0.03,doneAction:2);
    Out.ar(0,Mix(tones));
}));
add.("ui-saved", "Saved", "Confirmation", \uiCadence,[\root,523.25,\middle,4,\last,7,\gap,0.072,\swing,1.12,\hold,0.49,\color,0.17]);
add.("ui-sent", "Sent", "Confirmation", \uiCadence,[\root,392,\middle,7,\last,14,\gap,0.052,\swing,0.91,\hold,0.32,\color,0.42]);
add.("ui-cancel", "Cancel", "Confirmation", \uiCadence,[\root,740,\middle,-3,\last,-7,\gap,0.108,\swing,0.62,\hold,0.26,\color,0.24]);
add.("ui-retry", "Retry", "Confirmation", \uiCadence,[\root,369.99,\middle,2,\last,0,\gap,0.139,\swing,1.36,\hold,0.35,\color,0.65]);
add.("ui-bookmark", "Bookmark", "Confirmation", \uiCadence,[\root,659.25,\middle,-5,\last,4,\gap,0.082,\swing,1.69,\hold,0.69,\color,0.32]);
add.("ui-paired", "Paired", "Confirmation", \uiCadence,[\root,329.63,\middle,12,\last,7,\gap,0.125,\swing,0.89,\hold,0.77,\color,0.22]);
add.("ui-badge", "Badge", "Confirmation", \uiCadence,[\root,587.33,\middle,5,\last,12,\gap,0.115,\swing,1.53,\hold,0.91,\color,0.53]);

defs.(SynthDef(\uiMallet, { |seed=1, hz=440, step=5, gap=0.12, ring=0.41, shell=3.81, strike=0.33|
    var pair;
    RandSeed.ir(1,seed);
    pair = [hz,hz*step.midiratio].collect { |f,i|
        var size, modes, knuckle, hit;
        size = ring*(0.81+(0.19*i));
        modes = SinOsc.ar(f*[1,shell,shell*1.62],0,[0.61,0.19,0.07]);
        modes = Mix(modes * EnvGen.ar(Env.perc(0.002,size*[1,0.27,0.17],1,-5)));
        knuckle = BPF.ar(WhiteNoise.ar,f*3.1,0.73)*EnvGen.ar(Env.perc(0.001,0.032,strike,-6));
        hit = DelayC.ar(modes+knuckle,0.42,gap*i);
        Pan2.ar(hit,[-0.24,0.25][i],[0.69,0.78][i]);
    };
    Line.kr(0,1,gap+ring+0.046,doneAction:2);
    Out.ar(0,Mix(pair));
}));
add.("ui-walnut", "Walnut", "Wood tones", \uiMallet,[\hz,293.66,\step,7,\gap,0.147,\ring,0.51,\shell,3.77,\strike,0.44]);
add.("ui-bamboo", "Bamboo", "Wood tones", \uiMallet,[\hz,587.33,\step,-3,\gap,0.097,\ring,0.27,\shell,2.89,\strike,0.58]);
add.("ui-hollow-log", "Hollow Log", "Wood tones", \uiMallet,[\hz,174.61,\step,-5,\gap,0.228,\ring,0.68,\shell,2.82,\strike,0.67]);

defs.(SynthDef(\fxWindow, { |seed=1, hz=1850, gap=0.244, life=0.035|
    var pair, out, tail, impulse, at, shape;
    var ticks, fine;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    ticks=Mix.fill(9,{|i|
        var tr=at.(gap*[0,0.37,0.48,1,1.67,2.21,2.28,3.03,4.18][i]);
        var p=hz*Rand(0.57,1.62);
        var ring=Mix(Ringz.ar(tr,p*[0.31,1,2.06],[0.054,life,0.019],[0.079,0.17,0.09]));
        var spray=BPF.ar(WhiteNoise.ar,3700,1.2)*shape.(tr,0.0004,0.028)*1.32;
        Pan2.ar(ring+spray,Rand(-0.59,0.59),Rand(0.35,1.13))
    });
    fine=HPF.ar(PinkNoise.ar(1!2),2600)*EnvGen.ar(Env([0,1,0.8,0],[0.017,0.62,0.61]))*0.26;
    pair=ticks+fine;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.09);
    out = HPF.ar(out,30) * 0.56;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.41,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("ui-rain-drops","Rain Drops","Water",\fxWindow,[\hz,1850, \gap,0.244, \life,0.035]);

add.("ui-pinboard", "Pinboard", "Wood tones", \uiMallet,[\hz,329.63,\step,12,\gap,0.065,\ring,0.29,\shell,4.11,\strike,0.28]);
add.("ui-cork-stop", "Cork Stop", "Wood tones", \uiMallet,[\hz,246.94,\step,2,\gap,0.081,\ring,0.21,\shell,1.9,\strike,0.8]);

defs.(SynthDef(\uiCrystal, { |seed=1, hz=784, ratio=2.73, life=1.31, drift=2.2, sheen=0.44|
    var partials, rings, pair;
    RandSeed.ir(1,seed);
    partials = hz * [1,ratio,ratio+1.42,5.72];
    rings = EnvGen.ar(Env.perc(0.003,life*[1,0.61,0.36,0.16],1,-5));
    pair = [-0.5,0.5].collect { |sign|
        var wave;
        wave = SinOsc.ar(partials+(drift*sign),0,[0.43,sheen*0.26,sheen*0.12,0.036]);
        Mix(wave*rings);
    };
    Line.kr(0,1,life+0.03,doneAction:2);
    Out.ar(0,pair);
}));
add.("ui-clear-bell", "Clear Bell", "Glass bells", \uiCrystal,[\hz,830.61,\ratio,2.67,\life,1.46,\drift,1.37,\sheen,0.55]);
add.("ui-sun-dot", "Sun Dot", "Glass bells", \uiCrystal,[\hz,1174.66,\ratio,1.98,\life,0.52,\drift,6.0,\sheen,0.27]);
add.("ui-temple-bowl", "Temple Bowl", "Glass bells", \uiCrystal,[\hz,261.63,\ratio,2.84,\life,2.86,\drift,0.73,\sheen,0.84]);
add.("ui-mercury", "Mercury", "Glass bells", \uiCrystal,[\hz,493.88,\ratio,1.57,\life,1.73,\drift,4.8,\sheen,0.77]);
add.("ui-glaze", "Glaze", "Glass bells", \uiCrystal,[\hz,987.77,\ratio,2.33,\life,0.88,\drift,1.1,\sheen,0.14]);
add.("ui-moon-dial", "Moon Dial", "Glass bells", \uiCrystal,[\hz,349.23,\ratio,3.91,\life,2.18,\drift,1.69,\sheen,0.63]);

defs.(SynthDef(\uiBloom, { |seed=1, root=220, third=4, fifth=7, top=14, gap=0.09, life=1.9, glow=0.43, attack=0.042|
    var notes, breath;
    RandSeed.ir(1,seed);
    notes = [0,third,fifth,top].collect { |n,i|
        var f, env, tone;
        f = root * n.midiratio;
        env = EnvGen.ar(Env([0,1,0.63,0],[attack,life*0.23,life*0.77],[1,-2,-5]));
        tone = SinOsc.ar(f,SinOsc.ar(f*2.001,0,glow*env)) + SinOsc.ar(f*1.005,0,0.27);
        tone = DelayC.ar(tone*env,0.77,i*gap);
        Pan2.ar(tone,[0,-0.52,0.56,0.08][i],[0.26,0.185,0.174,0.15][i]);
    };
    breath = BPF.ar(PinkNoise.ar(2!2),XLine.kr(650,2850,life),0.91)
       * EnvGen.ar(Env.perc(0.06,life*0.7,0.11));
    Line.kr(0,1,(3*gap)+life+attack+0.04,doneAction:2);
    Out.ar(0,Mix(notes)+breath);
}));
add.("ui-dawn-boot", "Dawn Boot", "Startup chords", \uiBloom,[\root,196,\third,4,\fifth,7,\top,14,\gap,0.102,\life,2.2,\glow,0.38,\attack,0.064]);
add.("ui-cloud-login", "Cloud Login", "Startup chords", \uiBloom,[\root,261.63,\third,7,\fifth,12,\top,16,\gap,0.071,\life,1.53,\glow,0.17,\attack,0.026]);
add.("ui-deep-sleep", "Deep Sleep", "Startup chords", \uiBloom,[\root,392,\third,-5,\fifth,-9,\top,-12,\gap,0.185,\life,2.41,\glow,0.24,\attack,0.102]);
add.("ui-night-unlock", "Night Unlock", "Startup chords", \uiBloom,[\root,146.83,\third,3,\fifth,10,\top,17,\gap,0.134,\life,2.83,\glow,0.51,\attack,0.053]);
add.("ui-quick-wake", "Quick Wake", "Startup chords", \uiBloom,[\root,329.63,\third,5,\fifth,9,\top,12,\gap,0.041,\life,0.89,\glow,0.75,\attack,0.013]);
add.("ui-orbit-resume", "Orbit Resume", "Startup chords", \uiBloom,[\root,233.08,\third,7,\fifth,14,\top,21,\gap,0.201,\life,2.11,\glow,0.42,\attack,0.116]);
add.("ui-home-screen", "Home Screen", "Startup chords", \uiBloom,[\root,293.66,\third,4,\fifth,9,\top,11,\gap,0.062,\life,1.36,\glow,0.32,\attack,0.033]);

defs.(SynthDef(\uiPacket, { |seed=1, hz=440, from=12, to=23, span=1, offset=0, len=0.55, width=0.061|
    var clock, slot, note, pitch, env, wave, pan, gate;
    RandSeed.ir(1,seed);
    clock = Impulse.ar(XLine.ar(from,to,len));
    slot = (PulseCount.ar(clock)+offset)%8;
    note = Select.ar(slot,[0,7,3,12,0,14,10,5].collect { |n| DC.ar(n) });
    pitch = hz * (note*span).midiratio;
    env = Decay2.ar(clock,0.002,width);
    wave = SinOsc.ar(pitch,SinOsc.ar(pitch*1.5)*0.28);
    pan = TRand.ar(-0.57,0.57,clock);
    gate = EnvGen.ar(Env([1,1,0],[len*0.83,len*0.17],[0,-3]),doneAction:2);
    Out.ar(0,Pan2.ar(wave,pan,env*gate*0.52));
}));
add.("ui-packet-in", "Packet In", "Data tones", \uiPacket,[\hz,440,\from,12,\to,28,\span,1,\offset,2,\len,0.55,\width,0.064]);
add.("ui-packet-out", "Packet Out", "Data tones", \uiPacket,[\hz,1046.5,\from,25,\to,9,\span,-1,\offset,5,\len,0.47,\width,0.064]);
add.("ui-cache-pulse", "Cache Pulse", "Data tones", \uiPacket,[\hz,311.13,\from,36,\to,36,\span,0.5,\offset,0,\len,0.32,\width,0.029]);
add.("ui-checksum", "Checksum", "Data tones", \uiPacket,[\hz,740,\from,11,\to,11,\span,1,\offset,6,\len,0.69,\width,0.081]);
add.("ui-stream-open", "Stream Open", "Data tones", \uiPacket,[\hz,196,\from,7,\to,42,\span,1.5,\offset,7,\len,1.18,\width,0.046]);
add.("ui-beacon", "Beacon", "Data tones", \uiPacket,[\hz,587.33,\from,4,\to,4,\span,0.5,\offset,7,\len,1.08,\width,0.123]);

defs.(SynthDef(\uiFray, { |seed=1, hz=520, clock=21, decim=2600, end=8750, len=0.71, depth=0.63|
    var pulse, carrier, bits, hold, filter, gate, env, pan, pitch;
    RandSeed.ir(1,seed);
    pulse = Impulse.ar(clock);
    pitch = hz * TRand.ar(0.67,1.68,pulse);
    carrier = SinOsc.ar(pitch,SinOsc.ar(pitch*1.98)*depth*2);
    hold = Impulse.ar(XLine.ar(decim,end,len));
    bits = Latch.ar(carrier,hold);
    filter = HPF.ar(LPF.ar(bits,3800),95);
    gate = Decay2.ar(pulse,0.001,(1/clock)*1.4) * TRand.ar(0.44,1,pulse);
    env = EnvGen.ar(Env([0,1,0.87,0],[0.003,len*0.79,len*0.21],[0,-1,-3]),doneAction:2);
    pan = Lag.ar(TRand.ar(-0.57,0.57,pulse),0.01);
    Out.ar(0,Pan2.ar(filter.tanh,pan,env*gate*0.78));
}));
add.("ui-buffer-skip", "Buffer Skip", "Digital glitches", \uiFray,[\hz,466,\clock,21,\decim,4900,\end,1230,\len,0.48,\depth,0.45]);
add.("ui-bit-shower", "Bit Shower", "Digital glitches", \uiFray,[\hz,820,\clock,64,\decim,1450,\end,9110,\len,0.68,\depth,0.83]);
add.("ui-failed-sync", "Failed Sync", "Digital glitches", \uiFray,[\hz,269,\clock,9,\decim,3170,\end,690,\len,0.58,\depth,0.39]);
add.("ui-code-fold", "Code Fold", "Digital glitches", \uiFray,[\hz,350,\clock,38,\decim,8290,\end,1830,\len,0.31,\depth,1.05]);
add.("ui-scanline", "Scanline", "Digital glitches", \uiFray,[\hz,626,\clock,14,\decim,2230,\end,3170,\len,1.08,\depth,0.26]);
add.("ui-pixel-tear", "Pixel Tear", "Digital glitches", \uiFray,[\hz,1109,\clock,32,\decim,5340,\end,820,\len,0.21,\depth,0.73]);
add.("ui-link-fragment", "Link Fragment", "Digital glitches", \uiFray,[\hz,164,\clock,27,\decim,710,\end,5820,\len,0.85,\depth,0.97]);
}
