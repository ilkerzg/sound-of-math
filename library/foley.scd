{ |defs, add|

defs.(SynthDef(\fxPong, { |seed=1, gap=0.388, bounce=0.782, hz=849|
    var pair, out, tail, impulse, at, shape;
    var impacts, ball, table, air, pan;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    impacts = Mix.fill(12,{ |i|
        var t=gap*(1-bounce.pow(i))/(1-bounce);
        at.(t+Rand(0,0.0016))*bounce.pow(i*0.91)
    });
    ball = Mix(Ringz.ar(impacts,hz*[1,1.39,2.81,4.63],[0.057,0.039,0.014,0.011],[0.58,0.36,0.44,0.21]));
    table = Mix(Ringz.ar(impacts,[197,361,477],[0.084,0.049,0.042],[0.16,0.15,0.21]));
    air = BPF.ar(WhiteNoise.ar,3400,1.14) * shape.(impacts,0.00014,0.014)*1.96;
    pan = Line.kr(-0.39,0.42,1.76);
    pair = Pan2.ar(ball+table+air,pan);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.22);
    out = HPF.ar(out,30) * 0.81;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.25,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-ping-pong","Ping Pong Bounce","Bounces",\fxPong,[\gap,0.388, \bounce,0.782, \hz,849]);

defs.(SynthDef(\fxBall, { |seed=1, hz=164, gap=0.638, bounce=0.714|
    var pair, out, tail, impulse, at, shape;
    var tr, air, thump, board, pulse, room, echo, skin, sole, slide;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr = Mix.fill(8,{|i| at.(gap*(1-bounce.pow(i))/(1-bounce))*bounce.pow(i*0.98)});
    pulse = shape.(tr,0.0007,0.114);
    air = SinOsc.ar(hz*(1+(pulse*0.08)),0,pulse)*0.32;
    thump = Mix(Ringz.ar(tr,hz*[0.985,1.014,1.93,3.14],[0.195,0.146,0.096,0.05],[0.29,0.21,0.12,0.11]));
    board = Mix(Ringz.ar(tr,[64,86,122,326],[0.166,0.153,0.149,0.068],[0.22,0.23,0.15,0.12]));
    room = BPF.ar(WhiteNoise.ar,714,1.4)*shape.(tr,0.00083,0.096)*3.42;
    skin=BPF.ar(WhiteNoise.ar,1620,1.04)*shape.(tr,0.00026,0.037)*2.11;
    pair = Pan2.ar(air+thump+board+room+skin,Line.kr(-0.41,0.16,2.4));
    echo=FreeVerb2.ar(pair[0],pair[1],1,0.79,0.52);
    slide=EnvGen.ar(Env([0,0.48,0,0.72,0.19,0],[0.007,0.039,0.012,0.054,0.06]),at.(gap*0.55));
    sole=SinOsc.ar(1435*(1+(slide*0.31))*LFNoise2.ar(54,0.043,1))*slide;
    sole=sole+(BPF.ar(WhiteNoise.ar,2581,0.84)*slide);
    pair=pair+(echo*0.29)+Pan2.ar(sole,0.37,0.32);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.16);
    out = HPF.ar(out,30) * 0.45;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.96,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-basketball","Basketball Bounce","Bounces",\fxBall,[\hz,164, \gap,0.638, \bounce,0.714]);

defs.(SynthDef(\fxDice, { |seed=1, gap=0.161, loss=0.775, hz=1810|
    var pair, out, tail, impulse, at, shape;
    var dice;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    dice = Array.fill(2,{|k|
        var tr=Mix.fill(12,{|i|
            var dt=gap*(1+(k*0.5))*(1-loss.pow(i))/(1-loss);
            at.(dt+(k*0.039)+Rand(0,0.041)) * Rand(0.53,1.13)*loss.pow(i*0.68)
        });
        var wood=Mix(Ringz.ar(tr,[216,337,613,814],[0.095,0.054,0.046,0.017],[0.18,0.23,0.25,0.11]));
        var plastic=Mix(Ringz.ar(tr,hz*[1,1.47,2.81]*TRand.ar(0.67,1.26,tr),[0.011,0.008,0.006],[0.24,0.2,0.13]));
        var grit=BPF.ar(WhiteNoise.ar,3540,1.14)*shape.(tr,0.00012,0.008)*2.61;
        Pan2.ar(wood+plastic+grit,Line.kr(-0.28,[-0.12,0.51][k],0.6));
    });
    pair = Mix(dice);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.16);
    out = HPF.ar(out,30) * 0.58;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.32,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-dice","Rolling Dice","Tabletop",\fxDice,[\gap,0.161, \loss,0.775, \hz,1810]);

defs.(SynthDef(\fxBreak, { |seed=1, speed=3.9, travel=1.36, hz=2150|
    var pair, out, tail, impulse, at, shape;
    var hit, last, cue;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    hit = { |tr,f,pan|
        var click = Mix(Ringz.ar(tr,f*[1,1.79,3.44],[0.017,0.01,0.008],[0.71,0.6,0.19]));
        var body = Mix(Ringz.ar(tr,[561,845],[0.023,0.037],[0.42,0.59]));
        var rough = HPF.ar(WhiteNoise.ar,720)*shape.(tr,0.00013,0.007);
        Pan2.ar(body+click+rough,pan)
    };
    cue = hit.(impulse,1291,-0.55);
    last = Mix.fill(17,{|i|
        var tr = at.((travel/speed)+[0,0.003,0.009,0.014,0.024,0.048,0.071,0.086,0.145,0.176,0.318,0.464,0.521,0.799,0.944,1.237,1.638][i]);
        hit.(tr*Rand(0.71,1.15)/(1+(i*0.102)),hz*Rand(0.72,1.12),Rand(-0.74,0.74))
    });
    pair = cue + last + Pan2.ar(BPF.ar(BrownNoise.ar,119,0.62)*EnvGen.ar(Env([0,0.07,0.16,0],[0.03,travel/speed,1.52])),0);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.14);
    out = HPF.ar(out,30) * 0.52;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.45,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-pool-break","Pool Break","Tabletop",\fxBreak,[\speed,3.9, \travel,1.36, \hz,2150]);

defs.(SynthDef(\fxDesk, { |seed=1, hz=1548, beat=4.2, ring=2.31|
    var pair, out, tail, impulse, at, shape;
    var tr, chime, key;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr = at.(0.013);
    chime = Mix(Ringz.ar(tr,[hz,hz+beat,hz*2.728,hz*4.909,hz*6.121],[ring,ring*0.81,0.84,0.38,0.19],[0.51,0.36,0.61,0.34,0.12]));
    key = Mix(Ringz.ar(impulse+(at.(0.161)*0.56),[393,812,2650],[0.041,0.02,0.01],[0.19,0.12,0.13]));
    pair = Pan2.ar(chime+key,-0.09);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.114);
    out = HPF.ar(out,30) * 0.51;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.64,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-counter-bell","Desk Bell","Bells",\fxDesk,[\hz,1548, \beat,4.2, \ring,2.31]);

defs.(SynthDef(\fxDoorbell, { |seed=1, high=784, low=622.25, gap=0.438|
    var pair, out, tail, impulse, at, shape;
    var bar, clack;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    bar = { |tr,f|
        Mix(Ringz.ar(tr,[f,f+1.63,f*2.71,f*5.14],[2.04,1.41,0.49,0.24],[0.67,0.23,0.131,0.09]))
    };
    clack = BPF.ar(WhiteNoise.ar,590,1.21)*shape.(impulse+at.(gap),0.0007,0.049)*0.42;
    pair = Pan2.ar(bar.(at.(0.009),high),-0.17) + Pan2.ar(bar.(at.(gap+0.009),low)*0.91,0.17) + clack;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.18);
    out = HPF.ar(out,30) * 0.52;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.23,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-doorbell","Doorbell","Bells",\fxDoorbell,[\high,784, \low,622.25, \gap,0.438]);

defs.(SynthDef(\fxRing, { |seed=1, rate=17.9, hz=1001, gap=1.93|
    var pair, out, tail, impulse, at, shape;
    var bells, spring, gate;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    gate = EnvGen.ar(Env([1,1,0,0,1,1,0],[1.06,0.008,gap-1.078,0.01,1.06,0.008]));
    bells = Mix.fill(2,{ |i|
        var trig=Impulse.ar(rate+LFNoise2.ar(9,0.51),i*0.5)*gate;
        var f=hz*[1,1.217][i];
        var tr=trig*TRand.ar(0.58,1,trig);
        var bell=Mix(Ringz.ar(tr,f*[1,1.015,2.614,3.831,4.21],[0.46,0.35,0.27,0.18,0.09],[0.41,0.28,0.48,0.16,0.28]));
        var tap=BPF.ar(WhiteNoise.ar,f*1.2,1.26)*shape.(tr,0.00027,0.018);
        Pan2.ar(bell+tap,(i-0.5)*0.39)
    });
    spring = BPF.ar(PinkNoise.ar,335,0.8,0.24)*gate;
    pair = bells+spring;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.094);
    out = HPF.ar(out,30) * 0.37;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.76,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-telephone","Rotary Phone Ring","Telephones",\fxRing,[\rate,17.9, \hz,1001, \gap,1.93]);

defs.(SynthDef(\fxBusy, { |seed=1, low=480, high=620, period=1|
    var pair, out, tail, impulse, at, shape;
    var gate, line;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    gate = LagUD.ar(LFPulse.ar(1/period,0,0.5),0.006,0.004);
    line = (SinOsc.ar(low)+SinOsc.ar(high,0,0.98))*gate;
    pair = Pan2.ar(BPF.ar(line,560,1.33)+HPF.ar(PinkNoise.ar(0.004),340),0);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.014);
    out = HPF.ar(out,30) * 0.44;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.67,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-busy-line","Busy Signal","Telephones",\fxBusy,[\low,480, \high,620, \period,1]);

defs.(SynthDef(\fxDial, { |seed=1, hold=0.112, level=0.82|
    var pair, out, tail, impulse, at, shape;
    var digits;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    digits = Mix.fill(7,{|i|
        var trig=at.([0,0.201,0.405,0.781,1.034,1.22,1.496][i]);
        var row=[697,770,852,770,941,852,697][i];
        var col=[1336,1336,1477,1209,1336,1336,1477][i];
        var gate=EnvGen.ar(Env([0,1,1,0],[0.003,hold*Rand(0.72,1.26),0.004]),trig);
        var key=(SinOsc.ar(row)+SinOsc.ar(col,0,level))*gate;
        var button=Ringz.ar(trig,382,0.039,0.15);
        key + button
    });
    pair = Pan2.ar(digits,0);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.029);
    out = HPF.ar(out,30) * 0.3;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.97,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-keypad","Telephone Keypad","Telephones",\fxDial,[\hold,0.112, \level,0.82]);

defs.(SynthDef(\fxClock, { |seed=1, period=1, hz=1260|
    var pair, out, tail, impulse, at, shape;
    var ticks;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    ticks = Mix.fill(4,{|i|
        var ratio=[1,0.708][i%2];
        var lock=at.(period*i);
        var tr=lock+(at.((period*i)+[0.0104,0.014][i%2])*0.66);
        var case=Mix(Ringz.ar(tr,[321,417,853,2801],[0.098,0.061,0.036,0.016],[0.14,0.089,0.15,0.21]));
        var escape=Mix(Ringz.ar(tr,hz*ratio*[1,1.77,4.13],[0.031,0.018,0.012],[0.44,0.29,0.18]));
        var metal=HPF.ar(WhiteNoise.ar,2070)*shape.(tr,0.00016,0.012)*0.89;
        Pan2.ar(case+escape+metal,[-0.13,0.13][i%2])
    });
    pair = ticks;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.142);
    out = HPF.ar(out,30) * 0.65;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.32,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-clock","Clock Tick Tock","Clockwork",\fxClock,[\period,1, \hz,1260]);

defs.(SynthDef(\fxType, { |seed=1, bell=2246, travel=0.414, teeth=68|
    var pair, out, tail, impulse, at, shape;
    var onset, strokes, shell, keys, bellHit, chime, drive, lever, zip, stop;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    onset = [0,0.082,0.215,0.39,0.584,0.669,0.881,1.151,1.249,1.406];
    strokes = Mix(onset.collect{|t|
        var lag=Rand(0.021,0.039);
        (at.(t)*0.54)+(at.(t+lag)*Rand(0.63,1.11))+(at.(t+lag+Rand(0.012,0.036))*0.53)
    });
    shell = Mix(Ringz.ar(strokes,[211,412,678,1143,2471,4726],[0.14,0.091,0.079,0.037,0.022,0.012],[0.18,0.18,0.19,0.25,0.26,0.17]));
    keys = HPF.ar(WhiteNoise.ar,720)*shape.(strokes,0.00024,0.042)*1.71;
    bellHit=at.(1.264);
    chime=Mix(Ringz.ar(bellHit,bell*[1,1.004,2.61],[1.58,1.13,0.54],[0.65,0.47,0.3]));
    lever=at.(1.776)+(at.(1.829)*0.68);
    drive=EnvGen.ar(Env([0,1,0.78,0],[0.046,travel-0.071,0.025]),at.(1.837));
    zip=Ringz.ar(Impulse.ar(teeth*drive*LFNoise2.ar(29,0.12,1))*drive,2093,0.012,0.47)+(BPF.ar(WhiteNoise.ar,1800,1.3)*drive*0.31);
    stop=at.(1.837+travel);
    pair=Pan2.ar(shell+keys+(HPF.ar(WhiteNoise.ar,870)*shape.(lever+stop,0.0002,0.041)*1.96),0)+Pan2.ar(chime,0.32)+Pan2.ar(zip,Line.ar(0.36,-0.39,travel))*0.92
        + Pan2.ar(Mix(Ringz.ar(lever+stop,[219,411,618,1144,3902],[0.16,0.19,0.14,0.091,0.03],[0.34,0.29,0.32,0.34,0.29])),-0.21);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.147);
    out = HPF.ar(out,30) * 0.45;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.02,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-typewriter","Typewriter Return","Clockwork",\fxType,[\bell,2246, \travel,0.414, \teeth,68]);

defs.(SynthDef(\fxSLR, { |seed=1, exposure=0.052, mirror=0.044, hz=584|
    var pair, out, tail, impulse, at, shape;
    var up, down, curtain, stops, slap, frame, clutch, cloth, whirr;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    up=at.(mirror);
    down=at.(mirror+exposure+0.039);
    curtain=up+at.(mirror+exposure);
    stops=impulse+(at.(0.011)*0.39)+up+(at.(mirror+0.009)*0.57)+(down*1.17)+(at.(mirror+exposure+0.053)*0.43);
    slap=Mix(Ringz.ar(stops,[229,338,hz,891,1900,3240],[0.065,0.078,0.046,0.026,0.016,0.021],[0.19,0.29,0.41,0.39,0.19,0.085]));
    frame=Mix(Ringz.ar(down,[188,454,1184],[0.11,0.062,0.033],[0.43,0.37,0.23]));
    clutch=HPF.ar(WhiteNoise.ar,910)*shape.(stops,0.00021,0.018);
    cloth=BPF.ar(WhiteNoise.ar,3850,1.12)*shape.(curtain,0.003,0.039)*1.59;
    whirr=BPF.ar(PinkNoise.ar,XLine.ar(2400,770,0.19),0.52)*shape.(impulse+down,0.021,0.148)*2.26;
    pair=Pan2.ar(slap+frame+clutch,0.06) + Pan2.ar(cloth+whirr,-0.18);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.124);
    out = HPF.ar(out,30) * 0.56;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.47,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-shutter","SLR Shutter","Cameras",\fxSLR,[\exposure,0.052, \mirror,0.044, \hz,584]);

defs.(SynthDef(\fxCrickets, { |seed=1, hz=4540, rate=27.4, interval=0.48|
    var pair, out, tail, impulse, at, shape;
    var insect, background;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    insect = { |freq,step,period,pan,amp|
        var cluster=Mix.fill(8,{|i| at.((i*period)+Rand(0,0.028))});
        var pulse=Mix.fill(4,{ |j| DelayN.ar(cluster,0.19,j/step) });
        var env=EnvGen.ar(Env([0,0.83,1,0],[0.003,0.0045,0.013],[-2,0,-2]),pulse);
        var pitch=freq*(1+(env*0.033)+LFNoise2.ar(29,0.0032));
        var voice=SinOsc.ar(pitch,0,env)+(SinOsc.ar(pitch*2.01,0,env*0.057));
        Pan2.ar(voice*LFNoise2.kr(4,0.12,0.87),pan,amp)
    };
    background=BPF.ar(PinkNoise.ar(1!2),6100,0.88,0.056)+BPF.ar(BrownNoise.ar(1!2),347,0.95,0.05);
    pair=insect.(hz,rate,interval,-0.38,0.6)+insect.(hz*0.91,rate*1.21,interval*1.18,0.63,0.18)+background;
    pair=pair*EnvGen.ar(Env([0,1,1,0],[0.034,3.61,0.44],0));
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.017);
    out = HPF.ar(out,30) * 0.66;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[4.11,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-crickets","Night Crickets","Outdoors",\fxCrickets,[\hz,4540, \rate,27.4, \interval,0.48]);

defs.(SynthDef(\fxFire, { |seed=1, pops=5.8, embers=49, roar=102|
    var pair, out, tail, impulse, at, shape;
    var bed, flakes, cracks, flame;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    flame=LFNoise2.kr(3.7,0.29,0.71);
    bed=LPF.ar(BrownNoise.ar(1!2),roar*2.29)*0.32+(BPF.ar(PinkNoise.ar(1!2),1170,1.7)*0.11);
    flakes=Array.fill(2,{
        var tr=Dust.ar(embers*flame);
        var fizz=Decay.ar(tr,0.018)*HPF.ar(WhiteNoise.ar,3600);
        fizz*0.22
    });
    cracks=Mix.fill(3,{|i|
        var tr=Dust.ar(pops/3);
        var f=TRand.ar(310,1850,tr);
        var snap=tr + (DelayN.ar(tr,0.07,0.021+(i*0.011))*0.33);
        var env=shape.(snap,0.0002,0.048);
        var crack=Ringz.ar(snap,f,0.026,0.32)+(BPF.ar(WhiteNoise.ar,f*2.5,1.43)*env);
        var spit=BPF.ar(WhiteNoise.ar,5800,0.91)*Decay.ar(snap,0.19)*0.19;
        Pan2.ar(crack+spit,TRand.ar(-0.82,0.82,tr))
    });
    pair=((bed*flame)+flakes+cracks)*EnvGen.ar(Env([0,1,1,0],[0.083,3.91,0.266]));
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.019);
    out = HPF.ar(out,30) * 0.88;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[4.3,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-campfire","Campfire","Outdoors",\fxFire,[\pops,5.8, \embers,49, \roar,102]);

defs.(SynthDef(\fxStorm, { |seed=1, distance=319, rumble=56, roll=3.42|
    var pair, out, tail, impulse, at, shape;
    var cloud, crack, low, ridge, mask;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    mask=EnvGen.ar(Env([0,1,0.48,0.8,0.32,0.41,0],[0.012,0.23,0.36,0.6,0.54,2.68],[-1,-3,0,-2,0,-4]));
    crack=Mix.fill(10,{|i|
        var tr=at.([0,0.008,0.021,0.038,0.047,0.084,0.112,0.15,0.235,0.248][i]);
        var env=shape.(tr,0.0015,0.41);
        var body=LPF.ar(BrownNoise.ar,1050)*env;
        var snap=LPF.ar(WhiteNoise.ar,3100)*shape.(tr,0.00091,0.095)*0.34;
        Pan2.ar(body+snap,Rand(-0.44,0.13),1.7)
    });
    cloud=Mix.fill(18,{ |i|
        var delay=Rand(0.02,1)*roll;
        var env=shape.(at.(delay),Rand(0.011,0.084),Rand(0.94,2.47));
        var texture=BPF.ar(BrownNoise.ar,Rand(69,274),1.31);
        Pan2.ar(texture*env,Rand(-0.89,0.89),1.71)
    });
    low=Mix(BPF.ar(BrownNoise.ar,rumble*[1,1.39,2.14],0.76))*mask*2.6;
    ridge=DelayC.ar(LPF.ar(crack.reverse,346),1.6,distance/343,0.39);
    pair=(crack+cloud+low+ridge)*EnvGen.ar(Env([1,1,0],[3.55,0.92],-2));
    out = LeakDC.ar(pair);
    out = HPF.ar(out,30) * 0.47;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[4.53,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-thunder","Rolling Thunder","Outdoors",\fxStorm,[\distance,319, \rumble,56, \roll,3.42]);

defs.(SynthDef(\fxPour, { |seed=1, hz=426, len=2.46, lift=1.83|
    var pair, out, tail, impulse, at, shape;
    var stream, tone, liquid, edges, flow, fizz;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    stream = EnvGen.ar(Env([0,1,0.77,0.94,0],[0.13,len*0.44,len*0.4,len*0.16],[-2,-1,0,-4]));
    tone=XLine.kr(hz,hz*lift,len);
    flow=Mix.fill(9,{|i|
        var tr=Dust.ar(stream*116);
        var pitch=TRand.ar(0.76,6.71,tr)*tone;
        var bubble=SinOsc.ar(pitch*(1+(Decay.ar(tr,0.017)*0.142)),0,shape.(tr,0.00051,0.013));
        Pan2.ar(bubble*0.24,TRand.ar(-0.4,0.4,tr))
    });
    liquid=BPF.ar(PinkNoise.ar(1!2),tone,0.31)*0.86;
    fizz=BPF.ar(WhiteNoise.ar(1!2),3460,1.16)*0.121;
    edges=Mix(Ringz.ar(at.(0.017),[1751,2886,5420],[0.28,0.22,0.16],[0.12,0.071,0.034]));
    pair=flow+((liquid+fizz)*stream)+edges;
    pair=pair+Pan2.ar(SinOsc.ar(1480+(Decay.ar(at.(len+0.42),0.027)*235),0,shape.(at.(len+0.42),0.00041,0.028)*0.13),0.13);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.062);
    out = HPF.ar(out,30) * 0.62;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.31,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-glass-fill","Pour Into Glass","Liquids",\fxPour,[\hz,426, \len,2.46, \lift,1.83]);

defs.(SynthDef(\fxSlate, { |seed=1, gap=0.0042, wood=351|
    var pair, out, tail, hit, tap, bell;
    var slap, hinge, timber, edge, room;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    slap = hit.(0.012) + hit.(0.012+gap)*0.78;
    hinge = hit.(0.002)*0.13 + (hit.(0.049)*0.067);
    timber = bell.(slap,wood*[0.63,1,1.64,2.91,5.37],[0.084,0.1,0.062,0.035,0.017],[0.18,0.27,0.23,0.21,0.13]);
    edge = HPF.ar(WhiteNoise.ar,1120)*tap.(slap,0.00012,0.024)*2.73;
    edge = edge + bell.(hinge,[2150,3970,7301],[0.12,0.11,0.04],[0.69,0.52,0.32]);
    edge = edge + (BPF.ar(WhiteNoise.ar,1170,1.5)*tap.(slap,0.0003,0.042)*1.77);
    room = FreeVerb.ar(timber+edge,1,0.43,0.67);
    pair = Pan2.ar(timber+edge,0.02)+(DelayC.ar(room,0.1,[0.016,0.032])*0.66);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.39);
    out = HPF.ar(out,32) * 0.54;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.76,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-clapperboard","Clapperboard","Film gear",\fxSlate,[\gap,0.0042, \wood,351]);

defs.(SynthDef(\fxProjector, { |seed=1, fps=24, blades=3|
    var pair, out, tail, hit, tap, bell, env;
    var speed, pull, second, motor, whir, frame, rollers, snap, run;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    speed = env.([0.32,1.014,1,1,0.07],[0.243,0.091,2.63,0.51],[-2,-1,0,2])*LFNoise2.ar(8,0.006,1);
    run = env.([0,1,1,0],[0.13,2.92,0.43],[0,0,-1]);
    snap = hit.(0.003) + (hit.(3.033)*0.7);
    pull = Impulse.ar(fps*speed);
    second = DelayC.ar(pull,0.045,0.44/(fps*speed.max(0.36)));
    frame = ((pull + (second*0.58))*LFNoise2.ar(29,0.19,1)*run)+(snap*1.55);
    rollers = bell.(frame,[247,512,873,1767,3910],[0.063,0.042,0.031,0.02,0.011],[0.06,0.13,0.24,0.18,0.12]);
    whir = BPF.ar(WhiteNoise.ar,2914,1.29)*(tap.(frame,0.0002,0.009)+0.026)*1.25;
    motor = SinOsc.ar(fps*blades*speed,0,0.09)+Saw.ar(fps*6*speed,0.031);
    pair = Pan2.ar(rollers+whir,-0.09) + Pan2.ar((motor+LPF.ar(PinkNoise.ar,1450)*0.27)*run,0.18);
    pair = pair*env.([1,1,0],[3.32,0.19],[0,-4]);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.16);
    out = HPF.ar(out,32) * 0.76;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.75,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-film-projector","16 mm Projector","Film gear",\fxProjector,[\fps,24, \blades,3]);

defs.(SynthDef(\fxFlash, { |seed=1, low=3650, high=9160, len=1.45|
    var pair, out, tail, hit, tap, bell, env;
    var pop, circuit, gate, hz, coil, stop;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    pop = hit.(0.002);
    stop = hit.(len+0.079);
    circuit = bell.(pop+(stop*0.13),[397,882,2140,4738],[0.067,0.058,0.039,0.025],[0.5,0.46,0.31,0.15]);
    circuit = circuit + (HPF.ar(WhiteNoise.ar,1770)*tap.(pop,0.0001,0.054)*1.68);
    hz = env.([low,high],[len],[-1.26])*LFNoise2.ar(114,0.0018,1);
    gate = env.([0,0,1,0.37,0],[0.038,0.053,len-0.082,0.023],[0,0,-1,-4]);
    coil = SinOsc.ar(hz,SinOsc.ar(hz*0.5,0,0.26),0.062)*gate;
    coil = coil + (BPF.ar(WhiteNoise.ar,hz,0.44)*gate*0.049);
    pair = Pan2.ar(circuit,-0.07)+Pan2.ar(coil,0.14);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.074);
    out = HPF.ar(out,32) * 0.64;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.03,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-flash-recycle","Flash Recharge","Film gear",\fxFlash,[\low,3650, \high,9160, \len,1.45]);

defs.(SynthDef(\fxVHS, { |seed=1, motor=132, travel=0.74|
    var pair, out, tail, hit, tap, bell, env;
    var latch, turn, door, stop, spin, gear, body, teeth, rattle;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    latch = hit.(0.008)+(hit.(0.071)*0.48);
    turn = travel+0.18;
    door = hit.(turn)+(hit.(turn+0.044)*0.66);
    stop = hit.(turn+0.37)+(hit.(turn+0.403)*0.44)+(hit.(turn+0.49)*0.23);
    spin = env.([0,0,1,0.88,0.48,1.18,1.06,0],[0.07,0.04,0.098,travel-0.18,0.146,0.065,0.263,0.087],[0,0,-3,1,-2,-1,0,3]);
    gear = motor*spin*LFNoise2.ar(27,0.02,1);
    teeth = Impulse.ar(gear*0.43)*spin;
    body = bell.(latch+door+(stop*1.2)+(teeth*0.33),[118,272,570,833,1920],[0.137,0.09,0.043,0.057,0.018],[0.28,0.47,0.36,0.21,0.22]);
    rattle = BPF.ar(WhiteNoise.ar,2720,1.23)*(tap.(latch+door+stop,0.001,0.06)+(spin*0.32))*0.71;
    pair = Pan2.ar(body+(rattle*env.([1,1,0],[1.38,0.095],[0,-2])),0.08) + Pan2.ar(BPF.ar(PinkNoise.ar,710,1.31)*spin*0.83,0.28);
    pair = pair+Pan2.ar((LPF.ar(VarSaw.ar(gear+15,0,0.24),903)*0.155+SinOsc.ar(gear*4,0,0.039))*spin,-0.21);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.12);
    out = HPF.ar(out,32) * 0.77;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.92,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-vhs-eject","VHS Tape Eject","Film gear",\fxVHS,[\motor,132, \travel,0.74]);

defs.(SynthDef(\fxTeacup, { |seed=1, rim=1694, period=0.37|
    var pair, out, tail, hit, tap, bell, env;
    var tr, cup, spoon, splash, scrape, whorl, lift, glint;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    tr = Mix.fill(6,{ |i|
        hit.(period*i+Rand(0.007,0.051))*Rand(0.41,0.77) + (hit.(period*(i+0.475)+Rand(0.002,0.058))*Rand(0.045,0.49))
    });
    lift = hit.(period*6.15)+(hit.(period*6.67)*0.71);
    whorl = SinOsc.ar(period.reciprocal,0,0.5,0.5);
    scrape = Dust.ar(172)*env.([0,1,1,0],[0.01,1.99,0.25],[0,0,-3])*(whorl+0.23)*0.049;
    cup = bell.(tr+lift+scrape,rim*[1,1.008,1.92,2.984],[0.38,0.3,0.161,0.108],[0.21,0.21,0.15,0.085]);
    spoon = bell.(tr+lift,[3780,6250,8565],[0.12,0.06,0.029],[0.18,0.1,0.064]);
    glint = BPF.ar(WhiteNoise.ar,4530,1.1)*tap.(tr+lift,0.00019,0.018)*0.41;
    splash = BPF.ar(PinkNoise.ar,530+(whorl*680),0.71)*(whorl+0.52)*0.68;
    splash = splash*env.([0,1,0.8,0],[0.13,1.85,0.38],[-2,0,-2]);
    pair = Pan2.ar(cup,-0.07)+Pan2.ar(spoon+glint+splash,(whorl-0.5)*0.44);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.113);
    out = HPF.ar(out,32) * 0.71;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.42,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-teacup-stir","Spoon Stirring Tea","Kitchen",\fxTeacup,[\rim,1694, \period,0.37]);

defs.(SynthDef(\fxKettle, { |seed=1, start=1180, top=2070, rise=1.82|
    var pair, out, tail, hit, bell, env;
    var pressure, steam, pitch, trill, tone, breath, lid;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    pressure = env.([0,0.27,0.94,1,0.82,0],[0.18,rise,0.7,0.26,0.39],[-2,1,0,0,-3]);
    trill = SinOsc.ar(7.8+LFNoise2.ar(13,1.72),0,0.006,1)*LFNoise2.ar(52,0.004,1);
    pitch = (start+((top-start)*pressure.sqrt))*trill;
    tone = SinOsc.ar(pitch,SinOsc.ar(pitch*0.998,0,0.15))*0.23;
    tone = tone + SinOsc.ar(pitch*2.011,0,0.033) + SinOsc.ar(pitch*0.501,0,0.033);
    steam = BPF.ar(WhiteNoise.ar,pitch,0.1)*0.57 + (HPF.ar(PinkNoise.ar,2870)*0.52);
    breath = BPF.ar(WhiteNoise.ar,4480,1)*0.153 + (LPF.ar(PinkNoise.ar,480)*0.46);
    lid = bell.(hit.(rise+1.102),[752,2160,4930],[0.105,0.125,0.03],[0.036,0.04,0.03]);
    pair = Pan2.ar((tone*pressure.pow(3))+(steam*pressure),-0.04);
    pair = pair+Pan2.ar((breath*pressure.sqrt)+lid,0.26);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.172);
    out = HPF.ar(out,32) * 0.91;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.66,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-kettle-whistle","Kettle Whistle","Kitchen",\fxKettle,[\start,1180, \top,2070, \rise,1.82]);

defs.(SynthDef(\fxToast, { |seed=1, travel=0.113, spring=284|
    var pair, out, tail, hit, tap, bell;
    var latch, stop, toast, tray, ping, tension, push;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    latch = hit.(0.005)+(hit.(0.027)*0.36);
    stop = hit.(travel)+(hit.(travel+0.019)*0.72)+(hit.(travel+0.056)*0.3);
    toast = hit.(travel+0.21)+(hit.(travel+0.263)*0.46);
    tray = bell.(latch+stop,[147,282,691,1512,4032],[0.149,0.117,0.095,0.06,0.027],[0.13,0.24,0.18,0.22,0.19]);
    ping = bell.(stop,spring*[1.03,2.27,3.14,4.83],[0.48,0.47,0.36,0.3],[0.031,0.062,0.057,0.085]);
    tension = SinOsc.ar(spring*(1+(tap.(latch,0.005,0.42)*1.34)),0,tap.(latch,0.003,0.23)*0.036);
    push = BPF.ar(WhiteNoise.ar,1119,1.52)*tap.(latch,0.03,0.18)*0.96;
    push = push+(BPF.ar(WhiteNoise.ar,2790,1.31)*tap.(stop+toast,0.001,0.073)*1.26);
    tray = tray+bell.(Dust.ar(184)*tap.(stop+latch,0.004,0.24),[717,1964,2711,4614],[0.134,0.119,0.08,0.05],[0.27,0.29,0.26,0.19]);
    pair = Pan2.ar(tray+push,0.08)+Pan2.ar(ping+tension,-0.16);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.143);
    out = HPF.ar(out,32) * 0.71;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.26,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-toaster-pop","Toaster Spring","Kitchen",\fxToast,[\travel,0.113, \spring,284]);

defs.(SynthDef(\fxMicrowave, { |seed=1, hz=2460, gap=0.49, beep=0.26|
    var pair, out, tail, hit, bell, env;
    var cutoffTime, fan, latch, alarm, gate, piezo;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    cutoffTime = 0.415;
    fan = LPF.ar(PinkNoise.ar,771)*0.74 + SinOsc.ar([60,120],0,[0.09,0.16]).sum;
    fan = fan * env.([0,1,1,0],[0.051,0.218,0.37],[0,0,-3]);
    latch = bell.(hit.(0.277),[218,705,1628],[0.097,0.074,0.032],[0.27,0.18,0.13]);
    alarm = Mix.fill(3,{ |i| hit.(cutoffTime+(i*gap)) });
    gate = LagUD.ar(Trig1.ar(alarm,beep),0.012,0.061);
    piezo = (SinOsc.ar(hz,0,0.29)+SinOsc.ar(hz*2,0,0.031)+SinOsc.ar(hz*3,0,0.017))*gate;
    pair = Pan2.ar(fan+latch,0.03)+Pan2.ar(piezo,-0.08);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.16);
    out = HPF.ar(out,32) * 0.75;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.25,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-microwave-done","Microwave Done","Kitchen",\fxMicrowave,[\hz,2460, \gap,0.49, \beep,0.26]);

defs.(SynthDef(\fxBikeBell, { |seed=1, hz=1357, gap=0.183, beat=9|
    var pair, out, tail, hit, tap, bell;
    var press, release, striker, bowl, edge, lever;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    press = hit.(0.014)+(hit.(0.041)*0.47);
    release = hit.(gap)+(hit.(gap+0.021)*0.58);
    striker = press+(release*0.89)+(hit.(gap*2.57)*0.76)+(hit.(gap*3.49)*0.53);
    bowl = bell.(striker,[hz,hz+beat,hz*1.982,hz*2.69,hz*2.705,hz*4.116],[1.46,1.28,0.82,0.97,0.78,0.44],[0.18,0.13,0.07,0.16,0.157,0.076]);
    edge = BPF.ar(WhiteNoise.ar,5360,1.02)*tap.(striker,0.0001,0.019)*0.49;
    lever = bell.(hit.(0.001)+hit.(gap+0.052),[399,761,2146],[0.053,0.031,0.019],[0.12,0.092,0.086]);
    pair = Pan2.ar(bowl+edge,-0.065)+Pan2.ar(lever,0.23);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.144);
    out = HPF.ar(out,32) * 0.74;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.24,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-bicycle-bell","Bicycle Bell","Street",\fxBikeBell,[\hz,1357, \gap,0.183, \beat,9]);

defs.(SynthDef(\fxHub, { |seed=1, teeth=36, start=1.68, finish=0.21|
    var pair, out, tail, hit, tap, bell, env;
    var speed, click, rim, pawl, road, wheel, stop;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    speed = XLine.ar(start,finish,3.16);
    wheel = SinOsc.ar(speed,0,0.23,0.77);
    stop = hit.(3.143);
    click = Impulse.ar(speed*teeth)*wheel*LFNoise0.ar(132,0.17,1);
    click = click*env.([0.44,1,1,0],[0.021,3.04,0.076],[0,0,-3]);
    pawl = click+(DelayN.ar(click,0.01,0.00168)*0.63)+(stop*1.18);
    rim = bell.(pawl,[677,1720,2501,4377,7560],[0.028,0.025,0.016,0.014,0.007],[0.12,0.22,0.171,0.076,0.064]);
    road = BPF.ar(PinkNoise.ar,615,1.13)*speed*0.12*env.([0,1,1,0],[0.07,2.73,0.35],[0,0,-2]);
    pair = Pan2.ar(HPF.ar(WhiteNoise.ar,2650)*tap.(pawl,0.0001,0.006)*0.51+rim,-0.1)+Pan2.ar(road,0.3);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.096);
    out = HPF.ar(out,32) * 0.92;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.52,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-freewheel","Bicycle Freewheel","Street",\fxHub,[\teeth,36, \start,1.68, \finish,0.21]);

defs.(SynthDef(\fxParking, { |seed=1, hz=1216, gap=0.594, ratio=0.776|
    var pair, out, tail, hit, env;
    var pulses, hold, gate, beep, hum;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    pulses = Mix.fill(8,{|i| hit.(gap*(1-ratio.pow(i))/(1-ratio)) });
    hold = hit.(gap*(1-ratio.pow(8))/(1-ratio));
    gate = LagUD.ar(Trig1.ar(pulses,0.078)+Trig1.ar(hold,0.705),0.011,0.052);
    beep = SinOsc.ar(hz,0,0.26)+SinOsc.ar(hz*2,0,0.068)+SinOsc.ar(hz*3,0,0.025);
    hum = LPF.ar(PinkNoise.ar,263)*0.26*env.([0,1,1,0],[0.078,2.53,0.34],[0,0,-4]);
    pair = Pan2.ar(beep*gate,0.13)+Pan2.ar(hum,-0.24);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.084);
    out = HPF.ar(out,32) * 0.8;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.3,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-parking-sensor","Parking Sensor","Street",\fxParking,[\hz,1216, \gap,0.594, \ratio,0.776]);

defs.(SynthDef(\fxRailHorn, { |seed=1, speed=29, range=12, at=2.11|
    var time, beta, q, lag, x, d, close, side, gain, fwd, delay, env, pressure, turbulence;
    var bells, breath, horn, direct, earth, echo, field, rail, engine, under, pass, axles, joints;
    var hiss, roar, whine, wheels, pair, bus, endGate;
    RandSeed.ir(1,seed);
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    speed = speed.clip(12,60);
    range = range.clip(4,40);
    at = at.clip(1.5,2.7);
    time = Line.ar(0,4.7,4.7);
    beta = speed/343;
    q = time-at+(range/343);
    lag = (((q*beta).squared+((1-beta.squared)*(range/343).squared)).sqrt-(q*beta.squared))/(1-beta.squared);
    delay = lag.clip(0.001,0.64);
    x = (q-lag)*speed;
    d = (x.squared+range.squared).sqrt;
    side = x/d;
    close = range/d;
    gain = close.sqrt;
    fwd = (0.83-(0.21*side));
    pressure = env.([0,0,0.73,0.87,0.89,0,0,0.54,0.989,1,0.93,0],[0.028,0.021,0.075,0.427,0.058,0.276,0.021,0.077,0.97,0.367,0.077],[0,-1,-3,0,1,0,0,-3,0,-1,2]);
    turbulence = LFNoise2.ar(51,0.0037,1) + LFNoise2.ar(7,0.0034);
    bells = Mix.fill(5,{ |i|
        var tune, weight, partials, p, flutter, f, puffs, tone, valve;
        tune = [309.7,375.2,415.1,495.3,625.7][i];
        weight = [0.84,1,0.91,0.85,0.67][i];
        partials = [
            [1.14,0.98,0.81,0.51,0.47,0.13,0.18,0.09],
            [1.23,1,0.95,0.51,0.23,0.17,0.18,0.09],
            [0.95,1,0.66,0.35,0.25,0.16,0.11,0.05],
            [0.87,0.91,0.82,0.24,0.19,0.16,0.11,0.08],
            [0.69,0.74,0.34,0.17,0.13,0.09,0.06,0.05]
        ][i];
        p = DelayN.ar(pressure,0.072,[0.011,0.003,0.044,0.024,0.061][i]);
        flutter = LFNoise2.ar(16,0.004,1)*LFNoise2.ar(118,0.0051,1);
        f = tune*turbulence*flutter*(1-((1-p).squared*0.071));
        puffs = LFNoise2.ar(25,0.19,1)*LFNoise2.ar(81,0.049,1);
        valve = SinOsc.ar(f,0,0.118) + LFNoise2.ar(490,0.068);
        tone = Mix.fill(8,{|h|
            var n=h+1;
            SinOsc.ar(f*n,(valve*n)+Rand(0,6.283),partials[h]*LFNoise2.ar(10,0.126,1))
        });
        (tone*0.161).tanh*p.pow(1.24)*weight*puffs
    });
    breath = (BPF.ar(WhiteNoise.ar,1570,1.6)*0.142)+(BPF.ar(PinkNoise.ar,743,0.7)*0.31);
    horn = HPF.ar((bells+(breath*pressure.sqrt)).softclip,174);
    direct = DelayC.ar(horn,0.65,delay);
    earth = DelayC.ar(horn,0.65,delay+(0.0014*close));
    direct = LPF.ar(direct+(earth*0.41),1130+(close*5690))*gain*fwd;
    echo = DelayC.ar(horn,0.65,(delay*0.64)+[0.149,0.174])*0.111;
    field = FreeVerb2.ar(direct+echo[1],direct+echo[0],1,0.7,0.48);
    bus = Pan2.ar(direct,side*0.73)+(LPF.ar(echo,2060)*gain)+(field*0.48);
    pass = env.([0,0.212,0.31,0.78,1,0.76,0],[0.195,1.22,0.75,0.473,1.24,0.62],[-2,2,-1,1,-1,-4]);
    under = (x-6)/((x-6).squared+range.squared).sqrt;
    engine = (SinOsc.ar(102*(1-(under*beta)),0,0.065)+Saw.ar(50*(1-(under*beta)),0.043));
    engine = engine*LFNoise2.ar(19,0.157,1);
    rail = Mix.fill(2,{|i|BPF.ar(BrownNoise.ar,92+(51*i),0.76,0.217)});
    roar = BPF.ar(PinkNoise.ar(1!2),342,1.32)*0.659 + (HPF.ar(PinkNoise.ar(1!2),1769)*0.154);
    hiss = BPF.ar(WhiteNoise.ar(1!2),1420+(2380*close),1.26)*0.106;
    whine = BPF.ar(WhiteNoise.ar,792*LFNoise2.ar(4,0.027,1),0.028)*0.53;
    axles = Mix.fill(6,{ |i|
        var tr, pos, gap, third;
        pos = [0,12.9,22.8,34.7,41.1,53][i];
        gap = [1.87,1.87,2.46,2.46,2.46,2.46][i]/speed;
        tr = DelayN.ar(Impulse.ar(0),4.65,(at+0.045+(pos/speed)+Rand(0.001,0.008)).min(4.64));
        third = if(i<2,{DelayN.ar(tr,0.4,gap*2,0.83)},{DC.ar(0)});
        (tr+DelayN.ar(tr,0.22,gap,Rand(0.71,1))+third)*[0.34,0.63,0.9,0.71,0.85,0.58][i]
    });
    joints = Mix(Ringz.ar(axles,[85,154,294,423,811,1903],[0.226,0.17,0.12,0.076,0.049,0.036],[0.076,0.113,0.089,0.123,0.086,0.035]));
    joints = joints+(BPF.ar(WhiteNoise.ar,1750,1.57)*Decay2.ar(axles,0.0026,0.113)*0.304);
    joints = joints+(DelayC.ar(joints,0.08,0.029)*0.229);
    wheels = Pan2.ar(engine+rail+whine,under*0.69)+(roar*0.78)+(hiss*(0.36+(0.78*close)))+Pan2.ar(joints,0.18,0.8);
    wheels = wheels+(BPF.ar(WhiteNoise.ar(1!2),2670*LFNoise2.ar(6,0.031,1),0.012)*0.89*env.([0,0,1,0.43,0.91,0],[2.48,0.27,0.16,0.38,0.73],[0,0,1,1,-2]));
    pair = bus+(wheels*pass*0.97);
    endGate = env.([0,1,1,0],[0.03,3.85,0.69],[-1,0,-4]);
    Out.ar(0,HPF.ar(LeakDC.ar(pair),34).tanh*endGate*0.82);
    Line.kr(0,1,4.66,doneAction:2);
}));
add.("foley-train-horn","Passing Train Horn","Street",\fxRailHorn,[\speed,29, \range,12, \at,2.11]);

defs.(SynthDef(\fxCoinSpin, { |seed=1, rate=5.35, span=2.19, rim=5119|
    var pair, out, tail, hit, tap, bell, env;
    var drop, settle, speed, phase, wobble, rimHits, brass, desk, scrape;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    drop = hit.(0.007)+(hit.(0.077)*0.28);
    settle = hit.(span)+(hit.(span+0.029)*0.44);
    phase = Line.ar(0,1,span);
    speed = rate/(1-(phase*0.969));
    wobble = Impulse.ar(speed)*env.([0,0.28,0.43,0],[0.12,span-0.221,0.101],[0,0,-1])*LFNoise2.ar(41,0.13,1);
    rimHits = drop+wobble+(settle*0.65);
    brass = bell.(rimHits,rim*[0.706,1,1.49,2.2],[0.052,0.071,0.032,0.026],[0.11,0.2,0.135,0.08]);
    desk = bell.(rimHits,[304,573,1200],[0.061,0.038,0.029],[0.12,0.119,0.083]);
    scrape = BPF.ar(WhiteNoise.ar,4020,1.42)*(tap.(rimHits,0.00013,0.021)+(phase*(1-phase)*0.233));
    pair = Pan2.ar(brass+desk+(scrape*1.13),SinOsc.ar(speed,0,0.12));
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.135);
    out = HPF.ar(out,32) * 0.66;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.96,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-coin-spin","Spinning Coin","Tabletop",\fxCoinSpin,[\rate,5.35, \span,2.19, \rim,5119]);

defs.(SynthDef(\fxCuckoo, { |seed=1, hz=836, interval=3, repeat=0.954|
    var pair, out, tail, hit, bell;
    var open, close, strike, first, second, call, air, click;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    open = hit.(0.005)+(hit.(0.08)*0.51);
    close = hit.((repeat*2)+0.12)+(hit.((repeat*2)+0.15)*0.48);
    strike = hit.(0.168)+hit.(0.168+repeat);
    first = LagUD.ar(Trig1.ar(strike,0.151),0.074,0.132);
    second = LagUD.ar(Trig1.ar(DelayN.ar(strike,0.45,0.231),0.282),0.088,0.16);
    call = SinOsc.ar(hz*(0.965+(first*0.035)),0,first);
    call = call+SinOsc.ar(hz*interval.neg.midiratio*(0.972+(second*0.028)),0,second);
    air = BPF.ar(WhiteNoise.ar,1650,0.66)*(first+second)*0.17;
    click = bell.(open+close+(strike*0.26),[321,575,1857],[0.118,0.06,0.038],[0.41,0.2,0.14]);
    pair = Pan2.ar(click+air,-0.11)+Pan2.ar((call*0.47)+(call.cubed*0.053),0.13);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.24);
    out = HPF.ar(out,32) * 0.83;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.92,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-cuckoo-clock","Cuckoo Clock","Clockwork",\fxCuckoo,[\hz,836, \interval,3, \repeat,0.954]);

defs.(SynthDef(\fxReferee, { |seed=1, hz=3040, rate=48, gap=0.367|
    var pair, out, tail, env;
    var blow, flutter, air, pitch, pea, tone;
    RandSeed.ir(1,seed);
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    blow = env.([0,1,0.82,0,0,1,0.94,0.83,0],[0.028,0.087,0.073,gap-0.188,0.036,0.23,0.465,0.102],[-1,0,-2,0,-1,0,0,-2]);
    pea = rate*LFNoise2.ar(34,0.24,1)*blow.sqrt;
    flutter = SinOsc.ar(pea,0,0.49,0.51).sqrt;
    pitch = hz*(0.909+(0.091*blow))*LFNoise2.ar(110,0.009,1);
    tone = SinOsc.ar(pitch,0,0.41)+SinOsc.ar(pitch*1.067,0,0.123)+SinOsc.ar(pitch*2,0,0.042);
    air = BPF.ar(WhiteNoise.ar,pitch,0.33)*0.65 + (HPF.ar(PinkNoise.ar,1706)*0.34);
    pair = Pan2.ar(((tone*flutter*blow)+air)*blow,0.03);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.24);
    out = HPF.ar(out,32) * 0.56;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.76,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-referee-whistle","Referee Whistle","Sports",\fxReferee,[\hz,3040, \rate,48, \gap,0.367]);

defs.(SynthDef(\fxWindup, { |seed=1, teeth=14, pace=9.6|
    var pair, out, tail, hit, tap, bell, env;
    var winding, speed, step, feet, ratchet, spring, stop, motor, body;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    winding = Mix.fill(2,{|j| Mix.fill(14,{|i|
        hit.((i/teeth*0.308)+(j*0.502)+Rand(0,0.004))*Rand(0.34,0.89)
    }) });
    speed = XLine.ar(pace,3.1,2.4)*LFNoise2.ar(14,0.121,1);
    feet = Impulse.ar(speed)*env.([1,1,0],[2.12,0.28],[0,-2]);
    step = DelayN.ar(feet,1.2,1.094);
    stop = hit.(3.446);
    ratchet = winding+(DelayN.ar(winding,0.01,0.005)*0.43)+(step*1.12);
    spring = bell.(ratchet,[890,1703,3109,4811],[0.043,0.026,0.025,0.012],[0.095,0.13,0.14,0.09]);
    body = bell.(step+stop,[251,492,1364],[0.066,0.04,0.027],[0.15,0.092,0.08]);
    motor = BPF.ar(WhiteNoise.ar,1840,0.87)*tap.(ratchet,0.0004,0.039)*0.82;
    motor = motor+DelayN.ar((BPF.ar(PinkNoise.ar,speed*147,1.4)*0.61+Saw.ar(51*speed,0.012))*env.([0,1,0.68,0],[0.024,1.86,0.52],[0,0,-3]),1.2,1.094);
    motor = motor+(BPF.ar(WhiteNoise.ar,3748,0.8)*tap.(DelayN.ar(step,0.1,0.053),0.0007,0.03)*0.37);
    pair = Pan2.ar(spring+motor,Line.kr(-0.27,0.23,3.44))+Pan2.ar(body,ToggleFF.ar(step)*0.41-0.205);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.11);
    out = HPF.ar(out,32) * 0.88;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.87,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-windup-toy","Wind-up Toy","Toys",\fxWindup,[\teeth,14, \pace,9.6]);

defs.(SynthDef(\fxMatrix, { |seed=1, rate=563, scan=0.758|
    var pair, out, tail, hit, tap, bell;
    var head, dots, block, comb, paper, pins, gear, index, feed;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    index = Mix.fill(3,{|i| hit.((scan+0.245)*i) });
    head = LagUD.ar(Trig1.ar(index,scan),0.05,0.036);
    block = (LFNoise0.ar(27).range(0.21,0.72)*LFPulse.ar(8.4,0,0.81,0.93,0.07))*LFNoise0.ar(1300,0.53,0.78);
    pins = Impulse.ar(rate*LFNoise2.ar(17,0.012,1)*(1+(ToggleFF.ar(index)*0.125)))*head*block;
    dots = pins+(DelayN.ar(pins,0.01,0.00079)*0.62);
    comb = bell.(dots,[617,1450,3624,6014],[0.012,0.014,0.008,0.004],[0.16,0.173,0.157,0.121]);
    feed = DelayN.ar(index,1.3,scan);
    paper = BPF.ar(WhiteNoise.ar,2640,1.2)*(tap.(feed,0.021,0.179)*0.67+(head*0.094));
    gear = VarSaw.ar(183+(head*52),0,0.26,0.062)*head;
    gear = gear+(VarSaw.ar(347+(tap.(feed,0.02,0.22)*273),0,0.43,0.209)*tap.(feed,0.019,0.191));
    gear = gear+bell.(feed+(index*0.59),[163,409,764],[0.111,0.079,0.05],[0.18,0.19,0.16]);
    pair = Pan2.ar(comb+paper,LFTri.ar(0.5/(scan+0.245),3,0.41))+Pan2.ar(gear,0.06);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.113);
    out = HPF.ar(out,32) * 0.65;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[3.24,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-dot-matrix","Dot Matrix Printer","Office",\fxMatrix,[\rate,563, \scan,0.758]);

defs.(SynthDef(\fxScissors, { |seed=1, gap=0.421, blade=3261|
    var pair, out, tail, hit, tap, bell, env;
    var tr, slice, ends, pivot, edge, shears, stop;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    tr = hit.(0.001)+hit.(gap)+(hit.(gap*2.22)*0.89);
    slice = env.([0,1,0.47,0,0,0.93,0.59,0,0,1,0.48,0],[0.075,0.048,0.013,gap-0.136,0.062,0.069,0.018,(gap*1.22)-0.149,0.064,0.051,0.017],[-1,0,-3,0,-1,0,-2,0,-1,0,-1]);
    stop = DelayN.ar(tr,0.25,0.122);
    ends = stop+(DelayN.ar(stop,0.05,0.006)*0.37);
    pivot = bell.(ends,[421,1130,2420],[0.043,0.048,0.016],[0.058,0.05,0.07]);
    edge = bell.(ends,[blade,blade*1.77,blade*2.6],[0.116,0.121,0.05],[0.058,0.042,0.036]);
    shears = BPF.ar(WhiteNoise.ar,1760+(slice*4260),1.06)*slice*0.264;
    shears = shears+(HPF.ar(WhiteNoise.ar,3860)*tap.(ends,0.0002,0.017)*0.57);
    shears = shears+(BPF.ar(WhiteNoise.ar,3226,1.4)*tap.(DelayN.ar(tr,0.4,0.239),0.037,0.175)*0.39);
    pair = Pan2.ar(shears+edge,Line.kr(-0.31,0.24,1.21))+Pan2.ar(pivot,0.015);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.1);
    out = HPF.ar(out,32) * 0.68;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.65,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-scissors","Scissors Snipping","Office",\fxScissors,[\gap,0.421, \blade,3261]);

defs.(SynthDef(\fxMeasure, { |seed=1, length=1.83, duration=0.758|
    var pair, out, tail, hit, tap, bell, env;
    var tr, speed, lock, endHit, ticks, slide, stop, rattle;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    env = { |v,t,c| EnvGen.ar(Env(v,t,c)) };
    lock = hit.(0.004);
    tr = hit.(duration);
    endHit = tr+(hit.(duration+0.037)*0.63)+(hit.(duration+0.063)*0.37);
    speed = Line.ar(0,2*length/duration,duration);
    ticks = Impulse.ar(speed/0.008)*LFNoise0.ar(927,0.39,0.57);
    slide = BPF.ar(WhiteNoise.ar,1765+(speed*653),1.14)*0.256;
    slide = slide + bell.(ticks,[791,1765,4286],[0.028,0.017,0.012],[0.081,0.093,0.048]);
    slide = slide * env.([0,0.231,0.73,1,0],[0.042,duration*0.51,(duration*0.49)-0.044,0.012],[-3,1,1,-1]);
    stop = bell.(endHit+(lock*0.56),[174,483,757,1847,3441],[0.133,0.079,0.047,0.051,0.034],[0.23,0.39,0.26,0.19,0.12]);
    rattle = bell.(endHit,[1332,2329,7331],[0.294,0.239,0.072],[0.081,0.069,0.047]);
    rattle = rattle+(BPF.ar(WhiteNoise.ar,3211,1.61)*tap.(endHit+lock,0.0004,0.03)*1.07);
    pair = Pan2.ar(slide,Line.kr(-0.48,0.16,duration))+Pan2.ar(stop+rattle,0.16);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.1);
    out = HPF.ar(out,32) * 0.62;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.53,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-tape-measure","Tape Measure Retract","Office",\fxMeasure,[\length,1.83, \duration,0.758]);

defs.(SynthDef(\fxStapler, { |seed=1, travel=0.064, rebound=0.188|
    var pair, out, tail, hit, tap, bell;
    var press, drive, fold, arm, body, teeth, page, spring;
    RandSeed.ir(1,seed);
    hit = { |t| DelayN.ar(Impulse.ar(0),4.5,t) };
    tap = { |tr,a,d| Decay2.ar(tr,a,d) };
    bell = { |tr,hz,len,weights| Mix(Ringz.ar(tr,hz,len,weights)) };
    press = hit.(0.006);
    drive = hit.(travel);
    fold = hit.(travel+0.012)+(hit.(travel+0.017)*0.45);
    arm = hit.(travel+rebound)+(hit.(travel+rebound+0.027)*0.52)+(hit.(travel+rebound+0.046)*0.2);
    body = bell.((press*0.21)+drive+(arm*0.39),[117,248,511,876],[0.117,0.085,0.054,0.026],[0.27,0.225,0.148,0.117]);
    teeth = bell.(fold+(arm*0.39),[1540,2286,4143,7740],[0.051,0.073,0.029,0.012],[0.24,0.16,0.11,0.082]);
    spring = bell.(arm,[749,1107,2670],[0.198,0.163,0.111],[0.079,0.067,0.07]);
    page = BPF.ar(WhiteNoise.ar,1382,1.33)*tap.(press,0.016,0.116)*0.29;
    page = page+(BPF.ar(WhiteNoise.ar,3900,1.15)*tap.(drive+fold+(arm*0.61),0.0001,0.047)*1.24);
    pair = Pan2.ar(body+teeth,-0.035)+Pan2.ar(spring+page,0.11);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6600);
    out = out + ((DelayC.ar(tail,0.05,[0.0083,0.0131]) + DelayC.ar(tail.reverse,0.05,[0.0231,0.0187],0.62)
        + AllpassC.ar(tail,0.06,[0.0313,0.0421],0.21,0.52)) * 0.12);
    out = HPF.ar(out,32) * 0.73;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.81,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("foley-stapler","Stapler","Office",\fxStapler,[\travel,0.064, \rebound,0.188]);
}
