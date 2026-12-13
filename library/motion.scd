{ |defs, add|

defs.(SynthDef(\mvVent, { |seed=1, len=0.8, lo=320, hi=5100, peak=0.58, width=0.4, pan=0.85|
    var u, f, core, layer, air, env;
    RandSeed.ir(1,seed);
    u = Line.kr(0,1,len);
    f = EnvGen.kr(Env([lo,hi,lo*1.24],[len*peak,len*(1-peak)],\exp));
    core = BPF.ar(WhiteNoise.ar,f,width) * (2800/f).sqrt;
    layer = BPF.ar(PinkNoise.ar(2!2),Lag.kr(f,0.045)*0.61,0.82);
    air = Pan2.ar(core,pan*((u*2)-1),1.3) + layer;
    env = EnvGen.ar(Env([0,0.18,1,0],[len*0.065,len*(peak-0.065),len*(1-peak)],[0,2,-4]), doneAction:2);
    Out.ar(0, (HPF.ar(air,90)*env*1.85).tanh*0.68);
}));
add.("motion-paper-swipe","Paper Swipe","Air sweeps",\mvVent,[\len,0.22,\lo,980,\hi,8200,\peak,0.34,\width,0.88,\pan,0.92]);
add.("motion-silk-unfurl","Silk Unfurl","Air sweeps",\mvVent,[\len,1.18,\lo,480,\hi,6300,\peak,0.71,\width,0.67,\pan,-0.51]);
add.("motion-subway-draft","Subway Draft","Air sweeps",\mvVent,[\len,2.46,\lo,135,\hi,1450,\peak,0.48,\width,0.81,\pan,-0.95]);
add.("motion-hollow-reed","Hollow Reed","Air sweeps",\mvVent,[\len,0.95,\lo,410,\hi,2200,\peak,0.62,\width,0.072,\pan,0.63]);
add.("motion-quick-turn","Quick Turn","Air sweeps",\mvVent,[\len,0.44,\lo,180,\hi,3600,\peak,0.42,\width,0.54,\pan,-0.89]);
add.("motion-window-seal","Window Seal","Air sweeps",\mvVent,[\len,0.77,\lo,820,\hi,9100,\peak,0.89,\width,0.16,\pan,0.22]);
add.("motion-night-fog","Night Fog","Air sweeps",\mvVent,[\len,3.62,\lo,170,\hi,720,\peak,0.63,\width,0.31,\pan,0.48]);

defs.(SynthDef(\mvPass, { |seed=1, len=1.8, hz=164, speed=54, distance=8, amount=1, side=1|
    var x, radius, radial, gain, tone, f, noise, env, pair;
    RandSeed.ir(1,seed);
    x = Line.ar(-0.5,0.5,len) * speed * len;
    radius = ((x*x)+distance.squared).sqrt;
    radial = x / radius;
    gain = distance / radius;
    f = (hz*343)/(343+(speed*radial));
    tone = SinOsc.ar(f, SinOsc.ar(f*1.996,0,amount*gain)) + (LFTri.ar(f*0.5)*0.45);
    noise = BPF.ar(PinkNoise.ar(2), 280+(gain*2640),0.61);
    pair = Pan2.ar((tone*0.73)+noise,radial*side*0.93,gain.sqrt);
    env = EnvGen.ar(Env([0,1,1,0],[len*0.09,len*0.69,len*0.22],[0,0,-2]),doneAction:2);
    Out.ar(0,(HPF.ar(pair,31)*env*1.4).tanh*0.65);
}));
add.("motion-wire-flyby","Wire Flyby","Passing tones",\mvPass,[\len,0.57,\hz,1460,\speed,101,\distance,2.7,\amount,0.28,\side,1]);
add.("motion-blue-tram","Blue Tram","Passing tones",\mvPass,[\len,3.73,\hz,171,\speed,40,\distance,19,\amount,2.8,\side,-1]);
add.("motion-fast-ferry","Fast Ferry","Passing tones",\mvPass,[\len,2.65,\hz,89,\speed,30,\distance,5.6,\amount,0.75,\side,1]);
add.("motion-chrome-wheel","Chrome Wheel","Passing tones",\mvPass,[\len,1.29,\hz,247,\speed,84,\distance,7,\amount,4.6,\side,-1]);
add.("motion-arc-light","Arc Light","Passing tones",\mvPass,[\len,0.82,\hz,767,\speed,139,\distance,11,\amount,1.2,\side,-0.81]);
add.("motion-cable-car","Cable Car","Passing tones",\mvPass,[\len,4.19,\hz,396,\speed,21,\distance,13,\amount,0.38,\side,0.9]);
add.("motion-pinwheel","Pinwheel","Passing tones",\mvPass,[\len,1.68,\hz,573,\speed,64,\distance,4.8,\amount,3.15,\side,1]);

defs.(SynthDef(\mvLift, { |seed=1, len=2, hz=100, ratio=5, start=3, finish=28, cut=1800|
    var f, u, rate, hit, sound, edge, env;
    RandSeed.ir(1,seed);
    f = XLine.kr(hz,hz*ratio,len);
    rate = XLine.kr(start,finish,len);
    u = Line.kr(0,1,len);
    hit = Decay2.ar(Impulse.ar(rate),0.004,(1.5/finish)+0.04);
    sound = Saw.ar(f*[0.994,1.006],0.52) + SinOsc.ar(f*0.5,0,0.56);
    edge = LPF.ar(sound, (cut*(u+0.16)*(hit+0.38)).clip(230,14500));
    env = EnvGen.ar(Env([0,0.21,1,0],[0.033,len-0.083,0.05],[0,1,-5]),doneAction:2);
    Out.ar(0, (edge*(0.17+hit)*env*1.87).tanh*0.59);
}));
add.("motion-trace-climb","Trace Climb","Clock risers",\mvLift,[\len,2.46,\hz,92.5,\ratio,8,\start,2.3,\finish,49,\cut,4400]);
add.("motion-latch","Latch","Clock risers",\mvLift,[\len,0.54,\hz,321,\ratio,3.2,\start,12,\finish,28,\cut,5200]);
add.("motion-balloon-lift","Balloon Lift","Clock risers",\mvLift,[\len,3.58,\hz,73,\ratio,2,\start,1.5,\finish,12,\cut,840]);
add.("motion-switchback","Switchback","Clock risers",\mvLift,[\len,1.45,\hz,159,\ratio,7.5,\start,30,\finish,4.5,\cut,2100]);
add.("motion-rail-voltage","Rail Voltage","Clock risers",\mvLift,[\len,2.18,\hz,55,\ratio,3.98,\start,7.33,\finish,7.33,\cut,6350]);
add.("motion-ice-ladder","Ice Ladder","Clock risers",\mvLift,[\len,1.78,\hz,451,\ratio,3.45,\start,5,\finish,70,\cut,7800]);
add.("motion-long-ascent","Long Ascent","Clock risers",\mvLift,[\len,4.26,\hz,48,\ratio,19,\start,1.85,\finish,60,\cut,3300]);

defs.(SynthDef(\mvRecall, { |seed=1, len=1.5, hz=261, stretch=0.25, bend=1, tail=0.07, brightness=1|
    var u, f, partials, env, shimmer;
    RandSeed.ir(1,seed);
    u = Line.kr(0,1,len-tail);
    f = XLine.kr(hz*bend,hz,len-tail);
    partials = Array.fill(8,{ |i|
        var n = i+1, mult, factor;
        mult = n * (1+(i*stretch*0.17));
        factor = (0.08+u).pow(0.55+(i*0.34)) / n.pow(brightness);
        Pan2.ar(SinOsc.ar(f*mult,Rand(0,6.28))*factor, Rand(-0.88,0.88));
    });
    shimmer = Mix(partials);
    env = EnvGen.ar(Env([0,0.23,1,0],[0.046,len-tail-0.046,tail],[0,1.6,-6]),doneAction:2);
    Out.ar(0,(shimmer*env*0.99).tanh*0.63);
}));
add.("motion-bowed-glass","Bowed Glass","Reverse bells",\mvRecall,[\len,2.45,\hz,415.3,\stretch,0.26,\bend,0.994,\tail,0.27,\brightness,1.33]);
add.("motion-rim-rewind","Rim Rewind","Reverse bells",\mvRecall,[\len,0.47,\hz,710,\stretch,0.58,\bend,1.38,\tail,0.025,\brightness,0.84]);
add.("motion-cathedral-draw","Cathedral Draw","Reverse bells",\mvRecall,[\len,4.09,\hz,131,\stretch,0.13,\bend,0.986,\tail,0.64,\brightness,1.09]);
add.("motion-copper-tension","Copper Tension","Reverse bells",\mvRecall,[\len,1.56,\hz,194,\stretch,0.86,\bend,0.59,\tail,0.056,\brightness,0.68]);
add.("motion-silver-thread","Silver Thread","Reverse bells",\mvRecall,[\len,1.21,\hz,1184,\stretch,0.12,\bend,1.16,\tail,0.073,\brightness,1.59]);
add.("motion-mirror-dust","Mirror Dust","Reverse bells",\mvRecall,[\len,3.03,\hz,316,\stretch,0.33,\bend,1.98,\tail,0.4,\brightness,0.72]);
add.("motion-piano-ghost","Piano Ghost","Reverse bells",\mvRecall,[\len,1.85,\hz,220,\stretch,0.007,\bend,1.003,\tail,0.12,\brightness,1.63]);

defs.(SynthDef(\mvBubbles, { |seed=1, len=1.1, lo=320, ratio=2, count=8, spread=0.87, size=0.06|
    var stream, env;
    RandSeed.ir(1,seed);
    stream = Mix(Array.fill(4,{ |i|
        var trigger, contour, center, pitch, drop;
        trigger = Impulse.ar(count/(len*4),[0,0.73,0.44,0.18][i]);
        center = XLine.kr(lo,lo*ratio,len)*TExpRand.ar(0.56,1.61,trigger);
        contour = Decay2.ar(trigger,0.0015,size);
        pitch = center*(1+(Decay.ar(trigger,size*0.54)*(-0.56)));
        drop = SinOsc.ar(pitch,SinOsc.ar(pitch*2,0,0.16))*contour;
        Pan2.ar(drop, TRand.ar(spread.neg,spread,trigger));
    }));
    env = EnvGen.ar(Env([0,1,1,0],[0.001,len*0.74,len*0.26],-2),doneAction:2);
    Out.ar(0,(stream*env*0.96).tanh*0.68);
}));
add.("motion-waterline","Waterline","Liquid motion",\mvBubbles,[\len,1.45,\lo,560,\ratio,3.2,\count,17,\spread,0.65,\size,0.11]);
add.("motion-aquarium","Aquarium","Liquid motion",\mvBubbles,[\len,3.59,\lo,318,\ratio,1.16,\count,26,\spread,0.86,\size,0.24]);

defs.(SynthDef(\fxSoda, { |seed=1, open=0.144, pressure=0.57, hz=1930|
    var pair, out, tail, impulse, at, shape;
    var tab, seal, crack, can, gas, air, bubbles, hiss;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    seal=at.(open);
    tab=impulse+(at.(0.019)*0.45)+(seal*1.28)+(at.(open+0.036)*0.98)+(at.(open+0.141)*0.67);
    can=Mix(Ringz.ar(tab,hz*[0.38,0.79,1.47,2.8,4.83],[0.092,0.044,0.057,0.061,0.033],[0.11,0.13,0.18,0.098,0.061]));
    crack=(BPF.ar(WhiteNoise.ar,3280,1.17)*shape.(tab,0.00021,0.015)*1.37)+Ringz.ar(seal,395,0.064,0.31);
    gas=EnvGen.ar(Env([0,1,0.51,0],[0.002,0.083,pressure],[-2,-2,-3]),seal);
    air=HPF.ar(WhiteNoise.ar(1!2),1570+(gas*1109))*gas*0.72;
    hiss=EnvGen.ar(Env([0,1,0],[0.055,1.87],[-3,-3]),seal);
    bubbles=Mix.fill(5,{
        var tr=Dust.ar(1738*hiss);
        var f=TExpRand.ar(2000,11200,tr);
        Pan2.ar(BPF.ar(WhiteNoise.ar,f,0.72)*shape.(tr,0.00008,0.004)*0.153,TRand.ar(-0.68,0.68,tr))
    });
    pair=Pan2.ar(can+crack,0.06)+air+bubbles+(HPF.ar(WhiteNoise.ar(1!2),5100)*hiss*0.067);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.077);
    out = HPF.ar(out,30) * 0.59;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[2.18,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("motion-soda-pop","Soda Pop","Liquids",\fxSoda,[\open,0.144, \pressure,0.57, \hz,1930]);

add.("motion-sinkhole","Sinkhole","Liquid motion",\mvBubbles,[\len,2.19,\lo,910,\ratio,0.14,\count,18,\spread,0.54,\size,0.19]);
add.("motion-thaw","Thaw","Liquid motion",\mvBubbles,[\len,1.04,\lo,1992,\ratio,0.36,\count,7,\spread,0.72,\size,0.072]);
add.("motion-geyser","Geyser","Liquid motion",\mvBubbles,[\len,2.92,\lo,135,\ratio,15,\count,86,\spread,0.95,\size,0.095]);

defs.(SynthDef(\fxDrops, { |seed=1, hz=1285, gap=0.364, ratio=1.29|
    var pair, out, tail, impulse, at, shape;
    var drop;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    drop={|tr,base,pan|
        var f=base*(1+(0.31*(1-Decay.ar(tr,0.088))));
        var cavity=SinOsc.ar(f,0,shape.(tr,0.0025,0.064));
        var splat=BPF.ar(WhiteNoise.ar,3100,1.22)*shape.(tr,0.00027,0.021)*0.78;
        var basin=Mix(Ringz.ar(tr,[520,719,2201],[0.034,0.059,0.042],[0.16,0.14,0.063]));
        Pan2.ar(cavity+splat+basin,pan)
    };
    pair=drop.(impulse,hz,-0.14)+(drop.(at.(gap),hz*ratio,0.26)*0.76);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.168);
    out = HPF.ar(out,30) * 0.74;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.91,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("motion-two-drops","Two Drops","Liquid motion",\fxDrops,[\hz,1285, \gap,0.364, \ratio,1.29]);

defs.(SynthDef(\mvHalo, { |seed=1, len=2, root=310, ratio=1.2, ring=0.15, rate=6, sweep=1|
    var cloud, dust, env, pos;
    RandSeed.ir(1,seed);
    pos = Line.kr(0,1,len);
    dust = PinkNoise.ar(0.14);
    cloud = Mix(Array.fill(8,{ |i|
        var num = i/7, f = root*ratio.pow(i), gate, gust, reson;
        gate = (1-((num-pos).abs*3)).max(0);
        gust = Dust2.ar(rate*(gate+0.13))+(dust*gate);
        reson = Ringz.ar(gust,f*(1+((pos-0.5)*sweep*0.08)),ring);
        Pan2.ar(reson,((i%2)*2-1)*Rand(0.21,0.92),0.32);
    }));
    env = EnvGen.ar(Env([0,0.75,1,0],[0.02,len*0.68,len*0.32],-1),doneAction:2);
    Out.ar(0,(HPF.ar(cloud,90)*env).tanh*0.59);
}));
add.("motion-sea-glass","Sea Glass","Resonant trails",\mvHalo,[\len,3.48,\root,508,\ratio,1.171,\ring,0.59,\rate,12,\sweep,0.06]);
add.("motion-keychain","Keychain","Resonant trails",\mvHalo,[\len,0.61,\root,1520,\ratio,1.18,\ring,0.095,\rate,41,\sweep,1.5]);
add.("motion-sleet","Sleet","Resonant trails",\mvHalo,[\len,1.92,\root,5180,\ratio,0.87,\ring,0.077,\rate,88,\sweep,-1.1]);
add.("motion-porcelain-rain","Porcelain Rain","Resonant trails",\mvHalo,[\len,2.44,\root,712,\ratio,1.054,\ring,0.32,\rate,24,\sweep,0.41]);
add.("motion-railings","Railings","Resonant trails",\mvHalo,[\len,1.35,\root,162,\ratio,1.371,\ring,0.15,\rate,58,\sweep,-0.82]);
add.("motion-icicle-harp","Icicle Harp","Resonant trails",\mvHalo,[\len,4.11,\root,2430,\ratio,0.7937,\ring,0.88,\rate,7,\sweep,0.027]);
add.("motion-ghost-flute","Ghost Flute","Resonant trails",\mvHalo,[\len,2.94,\root,318,\ratio,1.1225,\ring,0.71,\rate,2,\sweep,1.62]);

defs.(SynthDef(\mvBrake, { |seed=1, len=1, hz=360, end=47, rough=0.2, partial=2, drift=0.02|
    var f, wow, head, belt, env, u, sound;
    RandSeed.ir(1,seed);
    u = Line.kr(0,1,len);
    wow = SinOsc.kr(XLine.kr(16,1.2,len),0,drift);
    f = XLine.kr(hz,end,len)*(1+wow);
    head = SinOsc.ar(f,SinOsc.ar(f*partial,0,(1-u)*rough*4));
    belt = LFTri.ar(f*[0.996,1.004],0,0.37) + BPF.ar(PinkNoise.ar(2!2),f*3.5,0.56,rough);
    env = EnvGen.ar(Env([0,1,0.66,0],[0.009,len*0.64,len*0.36],[-3,-2,-3]),doneAction:2);
    sound = LPF.ar((head*0.74)+belt,(f*7).clip(260,14000));
    Out.ar(0,(HPF.ar(sound,25)*env).tanh*0.65);
}));
add.("motion-tape-stop","Tape Stop","Spin downs",\mvBrake,[\len,0.68,\hz,338,\end,36,\rough,0.34,\partial,1.498,\drift,0.064]);
add.("motion-stairwell","Stairwell","Spin downs",\mvBrake,[\len,3.72,\hz,183,\end,43,\rough,0.72,\partial,3.02,\drift,0.012]);
add.("motion-zinc-slide","Zinc Slide","Spin downs",\mvBrake,[\len,0.41,\hz,1520,\end,298,\rough,0.52,\partial,2.35,\drift,0.02]);
add.("motion-lost-signal","Lost Signal","Spin downs",\mvBrake,[\len,2.81,\hz,653,\end,247,\rough,0.13,\partial,1.004,\drift,0.185]);
add.("motion-rubber-release","Rubber Release","Spin downs",\mvBrake,[\len,0.87,\hz,493,\end,78,\rough,0.76,\partial,0.51,\drift,0.162]);
add.("motion-ocean-floor","Ocean Floor","Spin downs",\mvBrake,[\len,4.17,\hz,102,\end,31,\rough,0.09,\partial,1.89,\drift,0.024]);
add.("motion-turnstile","Turnstile","Spin downs",\mvBrake,[\len,1.32,\hz,786,\end,110,\rough,0.89,\partial,0.96,\drift,0.094]);

defs.(SynthDef(\mvChop, { |seed=1, len=1.8, lo=270, hi=5800, from=8, to=23, width=0.3, turn=0.65|
    var f, ticks, filter, chop, env, sound;
    RandSeed.ir(1,seed);
    f = XLine.kr(lo,hi,len);
    ticks = LFPulse.ar(XLine.kr(from,to,len),0,width);
    chop = LagUD.ar(ticks,0.003,0.018);
    filter = BPF.ar(WhiteNoise.ar,f,0.46)*(2700/f).sqrt;
    sound = filter+(LFTri.ar(f/4)*0.27);
    env = EnvGen.ar(Env([0,0.63,1,0],[0.006,len*0.76,len*0.24],[0,1,-2]),doneAction:2);
    Out.ar(0,Pan2.ar((sound*chop*env*1.83).tanh,SinOsc.kr(turn,0,0.91),0.64));
}));
add.("motion-slatted-light","Slatted Light","Gated sweeps",\mvChop,[\len,1.88,\lo,358,\hi,3670,\from,4,\to,22,\width,0.38,\turn,1.25]);
add.("motion-frame-skips","Frame Skips","Gated sweeps",\mvChop,[\len,0.69,\lo,5610,\hi,1330,\from,32,\to,12,\width,0.23,\turn,6.7]);
add.("motion-airlock","Airlock","Gated sweeps",\mvChop,[\len,2.23,\lo,1170,\hi,168,\from,9,\to,2.8,\width,0.74,\turn,0.44]);
add.("motion-rotor-surge","Rotor Surge","Gated sweeps",\mvChop,[\len,3.31,\lo,215,\hi,1200,\from,6,\to,41,\width,0.5,\turn,0.83]);
add.("motion-grid-wipe","Grid Wipe","Gated sweeps",\mvChop,[\len,1.22,\lo,437,\hi,7450,\from,15,\to,15,\width,0.19,\turn,0.66]);
add.("motion-fan-blades","Fan Blades","Gated sweeps",\mvChop,[\len,2.85,\lo,330,\hi,184,\from,21,\to,7,\width,0.49,\turn,2.56]);

defs.(SynthDef(\fxZip, { |seed=1, slow=43, fast=245, travel=0.46|
    var pair, out, tail, impulse, at, shape;
    var start, stop, clasp, open, speed, teeth, rasp, slide, friction;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    start=impulse+(at.(0.022)*0.8);
    stop=at.(travel+0.054)+(at.(travel+0.081)*0.49);
    clasp=Mix(Ringz.ar(start+stop,[660,1590,2780,4700,6700],[0.028,0.042,0.059,0.036,0.018],[0.15,0.09,0.16,0.12,0.085]));
    open=EnvGen.ar(Env([0,0,0.61,1,0.72,0],[0.049,travel*0.07,travel*0.59,travel*0.29,travel*0.05]));
    speed=EnvGen.ar(Env([slow,slow,fast,fast*0.84,slow*1.18],[0.049,travel*0.54,travel*0.33,travel*0.13],\exp));
    teeth=Impulse.ar(speed*LFNoise2.ar(151,0.05,1))*open;
    rasp=Mix(Ringz.ar(teeth,[1741,2912,3767,5817],[0.007,0.006,0.005,0.004],[0.119,0.085,0.142,0.092]));
    slide=HPF.ar(WhiteNoise.ar,2940)*shape.(teeth,0.00016,0.007)*0.56;
    slide=slide+Ringz.ar(teeth,3491,0.004,0.3)+(BPF.ar(teeth,2110,1.09)*1.07);
    friction=BPF.ar(PinkNoise.ar,2140+(speed*9),1.46)*open*0.74;
    pair=Pan2.ar(rasp+slide+friction+clasp,Line.kr(-0.49,0.41,travel));
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.075);
    out = HPF.ar(out,30) * 0.72;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.81,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("motion-zip-pull","Zip Pull","Fasteners",\fxZip,[\slow,43, \fast,245, \travel,0.46]);

defs.(SynthDef(\mvBloom, { |seed=1, len=3, hz=165, second=1.5, third=2, drift=0.15, air=1, open=0.67|
    var parts, env, cloud;
    RandSeed.ir(1,seed);
    parts = [1,second,third].collect({ |ratio,i|
        var target = hz*ratio, f, osc, vowel;
        f = XLine.kr(target*(1+(drift*[-0.69,0.82,-0.4][i])),target,len*open);
        osc = SinOsc.ar(f,SinOsc.ar(f*1.997,0,0.22));
        vowel = Formant.ar(f, XLine.kr(340,1210,len*open)*air,445);
        Pan2.ar((osc*0.29)+(vowel*0.27),[-0.19,0.69,-0.72][i]);
    });
    cloud = Mix(parts) + (BPF.ar(PinkNoise.ar(2!2),1800*air,0.78)*0.39);
    env = EnvGen.ar(Env([0,0.16,1,0],[0.076,(len*open)-0.076,len*(1-open)],[0,1,-3]),doneAction:2);
    Out.ar(0,(HPF.ar(cloud,52)*env*1.54).tanh*0.64);
}));
add.("motion-open-sky","Open Sky","Chord swells",\mvBloom,[\len,4.21,\hz,146.83,\second,1.4983,\third,2.52,\drift,0.14,\air,0.88,\open,0.61]);
add.("motion-lens-focus","Lens Focus","Chord swells",\mvBloom,[\len,1.32,\hz,311.13,\second,1.005,\third,1.994,\drift,0.46,\air,1.59,\open,0.72]);
add.("motion-underpass","Underpass","Chord swells",\mvBloom,[\len,3.55,\hz,92.5,\second,1.189,\third,1.498,\drift,0.08,\air,0.56,\open,0.42]);
add.("motion-polar-light","Polar Light","Chord swells",\mvBloom,[\len,2.77,\hz,369.99,\second,1.26,\third,1.888,\drift,-0.21,\air,1.32,\open,0.83]);
add.("motion-harmonic-door","Harmonic Door","Chord swells",\mvBloom,[\len,1.93,\hz,130.81,\second,2,\third,3,\drift,0.65,\air,0.97,\open,0.79]);
add.("motion-color-bleed","Color Bleed","Chord swells",\mvBloom,[\len,3.84,\hz,220,\second,1.3348,\third,1.7818,\drift,-0.64,\air,1.86,\open,0.69]);
add.("motion-iris-snap","Iris Snap","Chord swells",\mvBloom,[\len,0.79,\hz,246.94,\second,1.5,\third,2.245,\drift,0.33,\air,1.22,\open,0.47]);

defs.(SynthDef(\mvTide, { |seed=1, len=2, hz=440, foam=3700, crest=0.44, width=0.8, roll=1|
    var base, fizz, pan, moving, after, env;
    RandSeed.ir(1,seed);
    env = EnvGen.ar(Env([0,0.21,1,0.14,0.7,0],
        [0.05,(len*crest)-0.05,len*0.13,len*0.13,len*(0.74-crest)],
        [0,1,-2,1,-4]),doneAction:2);
    pan = SinOsc.kr(roll/len,-1.57,width);
    base = LPF.ar(BrownNoise.ar,hz*(env+0.77));
    fizz = BPF.ar(PinkNoise.ar,foam*(0.51+env),0.69);
    moving = Pan2.ar((base*0.93)+(fizz*2.12),pan);
    after = DelayC.ar(moving.reverse,0.25,len*0.047);
    Out.ar(0,(HPF.ar(moving+(after*0.62),43)*env*1.61).tanh*0.71);
}));
add.("motion-shoreline","Shoreline","Double washes",\mvTide,[\len,4.4,\hz,499,\foam,2450,\crest,0.29,\width,0.83,\roll,0.7]);
add.("motion-canvas-flip","Canvas Flip","Double washes",\mvTide,[\len,0.67,\hz,670,\foam,5130,\crest,0.46,\width,-0.92,\roll,1.8]);
add.("motion-deep-current","Deep Current","Double washes",\mvTide,[\len,3.61,\hz,144,\foam,530,\crest,0.54,\width,0.44,\roll,1.22]);
add.("motion-double-take","Double Take","Double washes",\mvTide,[\len,1.03,\hz,1260,\foam,3900,\crest,0.26,\width,0.98,\roll,2.1]);
add.("motion-sandstorm","Sandstorm","Double washes",\mvTide,[\len,2.62,\hz,1930,\foam,8200,\crest,0.52,\width,-0.9,\roll,3.5]);
add.("motion-passing-cloud","Passing Cloud","Double washes",\mvTide,[\len,2.09,\hz,277,\foam,1250,\crest,0.33,\width,0.63,\roll,0.48]);
add.("motion-wind-pocket","Wind Pocket","Double washes",\mvTide,[\len,1.52,\hz,303,\foam,6860,\crest,0.58,\width,-0.81,\roll,1.65]);
}
