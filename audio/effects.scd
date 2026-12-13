{ |defs, book|
defs.(SynthDef(\flyby, { |len=0.88, amp=0.58, seed=1|
    var phase, air, low, swipe, env, result;
    RandSeed.ir(1,seed);
    phase = Line.kr(0,1,len);
    air = BPF.ar(WhiteNoise.ar,EnvGen.kr(Env([410,6250,780],[len*0.66,len*0.34],\exp)),0.54);
    low = LPF.ar(PinkNoise.ar,390) + SinOsc.ar(XLine.ar(144,54,len),0,0.21);
    swipe = air + (low*0.88);
    env = EnvGen.ar(Env([0,1,0],[len*0.66,len*0.34],[3,-4]),doneAction:2);
    result = Pan2.ar(swipe,(phase*1.84)-0.92,env*amp);
    Out.ar(4,result); Out.ar(8,result*0.27);
}));
defs.(SynthDef(\button, { |freq=1220, amp=0.42, seed=1|
    var ping, tick, env, s;
    RandSeed.ir(1,seed);
    ping = SinOsc.ar(XLine.ar(freq*1.22,freq,0.022));
    tick = BPF.ar(WhiteNoise.ar,5600,0.7) * XLine.ar(1,0.0001,0.019);
    env = EnvGen.ar(Env.perc(0.001,0.091,1,-7),doneAction:2);
    s = Pan2.ar((ping*0.67+tick)*env*amp,0);
    Out.ar(4,s); Out.ar(8,s*0.09);
}));
defs.(SynthDef(\weight, { |amp=0.8, seed=1|
    var thud, crack, room, signal;
    RandSeed.ir(1,seed);
    thud = SinOsc.ar(EnvGen.ar(Env([210,65,41],[0.035,0.75],\exp)),0.2)
        * EnvGen.ar(Env.perc(0.002,1.32,1,-5));
    crack = HPF.ar(WhiteNoise.ar,1700) * EnvGen.ar(Env.perc(0.0005,0.13,0.49,-9));
    room = LPF.ar(BrownNoise.ar(2!2),XLine.kr(1300,120,1.4))
        * EnvGen.ar(Env.perc(0.014,2.1,0.43,-4),doneAction:2);
    signal = (thud+crack+room).tanh*amp;
    Out.ar(4,signal); Out.ar(8,HPF.ar(signal,170)*0.66);
}));
defs.(SynthDef(\splinter, { |freq=880, pan=0, amp=0.15, seed=1|
    var partials, ping, s;
    RandSeed.ir(1,seed);
    partials = SinOsc.ar(freq*[1,2.371,3.906,5.504],0,[1,0.44,0.27,0.14]);
    ping = Mix(partials * XLine.ar(1,0.0001,[1.7,0.43,0.32,0.18]));
    s = Pan2.ar(ping,pan,amp*EnvGen.ar(Env.perc(0.001,1.75,1,-3),doneAction:2));
    Out.ar(4,s); Out.ar(8,s*0.43); Out.ar(10,s*0.18);
}));
book[\whoosh] = [120,2,{ |play,beat| play.(\flyby,0,[\len,0.88]) }];
book[\click] = [120,1,{ |play,beat| play.(\button,0,[\freq,1220]) }];
book[\impact] = [120,4,{ |play,beat| play.(\weight,0,[\amp,0.78]) }];
book[\shimmer] = [120,4,{ |play,beat|
    [78,85,90,81,92,97].do { |n,i|
        play.(\splinter,[0,0.12,0.27,0.46,0.70,1.01][i],
            [\freq,n.midicps,\pan,[-0.32,0.64,-0.49,0.16,-0.22,0.31][i],\amp,0.22/(1+(i*0.17))]);
    };
}];
}
