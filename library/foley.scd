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
}
