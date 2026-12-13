{ |defs, beat, dur, analysis|
defs.(SynthDef(\prism, { |freq=440, amp=0.2, pan=0, len=0.35, mouth=0, slide=0, seed=1|
    var f, index, tap, body, vowel, breath, tone, form, env, image;
    RandSeed.ir(1,seed);
    f = freq * XLine.kr(slide.midiratio, 1, 0.076);
    f = f * (1 + (SinOsc.kr(5.15, 0.5) * 0.0058 * mouth * Line.kr(0,1,0.31)));
    index = EnvGen.ar(Env([1.7,0.43,0.045], [0.034,0.38], -5));
    tap = SinOsc.ar(f*3.997, 0, 0.198) + SinOsc.ar(f*5.432, 0, 0.066);
    tap = (tap + (BPF.ar(WhiteNoise.ar, 4600, 0.8)*0.125)) * XLine.ar(1,0.0001,0.38);
    body = SinOsc.ar(f, SinOsc.ar(f*2.001,0,index),0.74)
        + SinOsc.ar(f*2.003,0,0.121) + SinOsc.ar(f*0.9982,0.3,0.15)
        + ((SinOsc.ar(f*3.011,0,0.117) + SinOsc.ar(f*6.027,0,0.048)) * XLine.kr(1,0.001,0.69));
    form = EnvGen.kr(Env([0,1,0.19], [len*0.60,len*0.85],[-1,0]));
    breath = BPF.ar(PinkNoise.ar,2700,0.85) * 0.42;
    vowel = Formant.ar(f, 340+(form*455), 250) * 0.59
        + (Formant.ar(f*1.002, 870+(form*415), 320)*0.29)
        + (Formant.ar(f, 2610, 515)*0.11) + breath + (SinOsc.ar(f)*0.23);
    tone = (body * (1-(mouth*0.73))) + (vowel * mouth * 0.92) + tap;
    env = EnvGen.ar(Env([0,1,0.70,0.49,0], [0.003+(mouth*0.024),0.082,len,0.36], [-1,-3,-2,-6]), doneAction:2);
    image = Pan2.ar(HPF.ar(tone,125),pan,env*amp);
    if(analysis) {
        Out.ar(20, [
            (body*(1-(mouth*0.73))+tap)*env*amp,
            vowel*mouth*0.92*env*amp
        ]);
    };
    Out.ar(6,image); Out.ar(8,image*(0.39+(mouth*0.12))); Out.ar(10,image*0.46);
}));

defs.(SynthDef(\vellum, { |freq=220, amp=0.08, len=1, pan=0, cutoff=1200, atk=0.07, seed=1|
    var f, oscis, env, mellow, result;
    RandSeed.ir(1,seed);
    f = freq * (1+(SinOsc.kr(Rand(0.18,0.33),Rand(0,6))*0.0015));
    oscis = (Saw.ar(f*[0.995,1.0055])*0.31) + (LFTri.ar(f*[1.002,0.9985])*0.4)
        + (SinOsc.ar(f, SinOsc.ar(f*2,0, XLine.kr(0.64,0.01,0.76)))*0.36);
    env = EnvGen.kr(Env([0,1,0.67,0], [atk,len,0.83], [-2,-2,-4]),doneAction:2);
    mellow = LPF.ar(oscis, (cutoff * env + 370).clip(460,4900));
    result = Balance2.ar(mellow[0],mellow[1],pan,env*amp);
    if(analysis) { Out.ar(28, Mix(result)*0.5) };
    Out.ar(6,result); Out.ar(8,result*0.43);
}));

defs.(SynthDef(\silkBass, { |freq=55, amp=0.42, len=0.35, slide=0, seed=1|
    var f, env, wave, edge;
    f = freq * XLine.kr(slide.midiratio,1,0.082);
    env = EnvGen.ar(Env([0,1,0.79,0],[0.006,len,0.096],[-3,-1,-5]),doneAction:2);
    edge = XLine.kr(0.75,0.053,0.31);
    wave = SinOsc.ar(f,SinOsc.ar(f,0,edge),0.94) + SinOsc.ar(f*2,0,0.21)
        + LPF.ar(Saw.ar(f,0.38), (freq*3)+(edge*820));
    if(analysis) { Out.ar(22,LeakDC.ar((wave*1.24).tanh)*amp*env) };
    Out.ar(6,Pan2.ar(LeakDC.ar((wave*1.24).tanh),0,amp*env));
}));

defs.(SynthDef(\heart, { |amp=0.72, seed=1|
    var pitch, kick, env, click;
    RandSeed.ir(1,seed);
    pitch = EnvGen.ar(Env([1660,163,70,49,46.25],[0.002,0.014,0.032,0.145],\exp));
    env = EnvGen.ar(Env([0,1,0.83,0],[0.00055,0.041,0.335],[-1,-2,-7]),doneAction:2);
    click = HPF.ar(WhiteNoise.ar,3700) * XLine.ar(0.15,0.00001,0.035);
    kick = ((SinOsc.ar(pitch,0.9)*1.33)+click).tanh;
    if(analysis) { Out.ar(23,kick*env*amp) };
    Out.ar(4,Pan2.ar(kick,0,env*amp));
    Out.ar(12,EnvGen.ar(Env([0,1,1,0],[0.002,0.041,0.237],[-1,0,-3])));
}));

defs.(SynthDef(\clay, { |amp=0.3, pan=0, seed=1|
    var grit, skin, clap, out;
    RandSeed.ir(1,seed);
    grit = WhiteNoise.ar;
    skin = SinOsc.ar(XLine.ar(330,188,0.043),0,0.77) + SinOsc.ar(365,0,0.29);
    skin = skin * EnvGen.ar(Env.perc(0.001,0.138,1,-6));
    clap = (BPF.ar(grit,1780,1.1)*1.24) + (HPF.ar(grit,6700)*0.33);
    clap = clap * EnvGen.ar(Env([0,1,0.1,0.86,0.15,0.79,0], [0.001,0.008,0.001,0.009,0.001,0.213],-4),doneAction:2);
    out = Pan2.ar((skin+clap).tanh,pan,amp);
    if(analysis) { Out.ar(24,Mix(out)*0.5) };
    Out.ar(4,out); Out.ar(8,out*0.28);
}));

defs.(SynthDef(\dust, { |amp=0.09, len=0.062, pan=0, seed=1|
    var raw, env, s;
    RandSeed.ir(1,seed);
    raw = HPF.ar(WhiteNoise.ar,7700) + BPF.ar(WhiteNoise.ar,9220,0.33);
    env = EnvGen.ar(Env.perc(0.0012,len,1,-6), doneAction:2);
    s = Pan2.ar(LPF.ar(raw,14500),pan,amp*env);
    if(analysis) { Out.ar(25,Mix(s)*0.5) };
    Out.ar(4,s); Out.ar(8,s*0.14);
}));

defs.(SynthDef(\reed, { |freq=700, pan=0.4, amp=0.11, seed=1|
    var env, wood, s;
    RandSeed.ir(1,seed);
    env = EnvGen.ar(Env.perc(0.001,0.117,1,-7),doneAction:2);
    wood = SinOsc.ar(freq, SinOsc.ar(freq*1.6,0,1.35)) + BPF.ar(WhiteNoise.ar,2350,0.9);
    s = Pan2.ar(wood,pan,amp*env);
    if(analysis) { Out.ar(26,Mix(s)*0.5) };
    Out.ar(4,s); Out.ar(10,s*0.62); Out.ar(8,s*0.28);
}));

defs.(SynthDef(\inward, { |freq=440, len=1, amp=0.15, seed=1|
    var wash, env, s;
    RandSeed.ir(1,seed);
    env = EnvGen.ar(Env([0,1,0],[len,0.08],[4,-6]),doneAction:2);
    wash = BPF.ar(PinkNoise.ar(2!2),XLine.ar(740,7100,len),0.82)
        + SinOsc.ar(freq*[0.997,1.003],0,0.24);
    s = wash*amp*env;
    if(analysis) { Out.ar(27,Mix(s)*0.5) };
    Out.ar(6,s); Out.ar(8,s*0.83);
}));

defs.(SynthDef(\room, { |seed=1, gain=1.50|
    var duck, drums, notes, pre, echo, repeat, tail, wet, sum, fade;
    RandSeed.ir(1,seed);
    duck = 1 - (In.ar(12,1).clip(0,1)*0.52);
    drums = In.ar(4,2);
    notes = In.ar(6,2) * duck;
    repeat = LocalIn.ar(2);
    pre = In.ar(10,2) + (repeat.reverse * 0.285);
    echo = DelayC.ar(pre,1.3,beat*[0.75,1.25]);
    echo = LPF.ar(HPF.ar(echo,310),4150);
    LocalOut.ar(echo);
    tail = In.ar(8,2) + (echo*0.5);
    tail = DelayC.ar(HPF.ar(tail,205),0.06, [0.023,0.032]);
    wet = FreeVerb2.ar(tail[0],tail[1],1,0.83,0.42);
    sum = drums + notes + (((wet*1.18)+(echo*0.49))*duck.sqrt);
    sum = HPF.ar(LeakDC.ar(sum),27);
    sum = BPeakEQ.ar(sum,320,0.8,-1.25);
    fade = EnvGen.kr(Env([1,1,0], [dur-1.66,1.43], [0,-3]));
    if(analysis) {
        var tracks = In.ar(20,9) ++ echo ++ [Mix(wet)*0.5, In.ar(12,1), duck];
        var master = Limiter.ar((sum*gain).tanh,0.878,0.008)*fade;
        ReplaceOut.ar(0, DelayN.ar(tracks,0.016,0.016) ++ master);
    } {
        Out.ar(0, Limiter.ar((sum*gain).tanh,0.878,0.008)*fade);
    };
}));
}
