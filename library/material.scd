{ |defs, add|
var finish = { |pair, length, level, cutoff=32|
    var tail = EnvGen.ar(Env([0,1,1,0], [0.0006,length*0.82,length*0.18], [0,0,-4]), doneAction:2);
    var clean = HPF.ar(LeakDC.ar(pair),cutoff);
    Out.ar(0, (clean*level).tanh * tail * 0.77);
};

defs.(SynthDef(\mtGlass,{ |seed=1, hz=760, life=1, split=3, hard=0.3, spread=0.55|
    var ring, tip;
    RandSeed.ir(1,seed);
    ring = Mix.fill(5,{ |i|
        var f = (hz*[1,1,2.31,3.86,5.13][i]) + [0,split,0,0,0][i];
        var decay = life*[1,0.83,0.57,0.32,0.17][i];
        var amp = [0.64,0.42,0.4*hard,0.23*hard,0.14*hard][i];
        Pan2.ar(SinOsc.ar(f) * EnvGen.ar(Env.perc(0.0013,decay,amp,-6)),[-0.4,0.52,-0.6,0.7,0][i]*spread)
    });
    tip = BPF.ar(WhiteNoise.ar,hz*3,0.72) * EnvGen.ar(Env.perc(0.0005,0.023,hard));
    finish.(ring+tip,life+0.025,0.94);
}));
add.("material-wine-rim","Wine Glass Rim","Glass",\mtGlass,[\hz,837,\life,2.67,\split,2,\hard,0.26,\spread,0.48]);
add.("material-glass-bead","Glass Bead","Glass",\mtGlass,[\hz,1981,\life,0.24,\split,17,\hard,0.74,\spread,0.16]);
add.("material-cut-crystal","Cut Crystal","Glass",\mtGlass,[\hz,1311,\life,3.8,\split,5,\hard,0.82,\spread,0.95]);
add.("material-thick-pane","Thick Windowpane","Glass",\mtGlass,[\hz,294,\life,0.58,\split,10,\hard,0.94,\spread,0.32]);
add.("material-sugar-glass","Sugar Glass","Glass",\mtGlass,[\hz,1617,\life,0.74,\split,23,\hard,0.47,\spread,0.78]);

defs.(SynthDef(\mtPlate,{ |seed=1, hz=245, life=1.4, bend=0.05, bright=0.7|
    var plate, impact;
    RandSeed.ir(1,seed);
    plate=Mix.fill(8,{ |i|
        var ratio=[1,1.42,1.98,2.65,3.84,5.55,6.73,8.47][i];
        var motion = XLine.kr(1+ bend,1,life*0.34);
        var f=hz*ratio*motion*Rand(0.992,1.008);
        var amp=if(i==0,{0.64},{bright/(1+(0.35*i))});
        var env=EnvGen.ar(Env.perc(0.001,life/(1+(0.19*i)),amp,-5));
        Pan2.ar(SinOsc.ar(f,Rand(0,6))*env,Rand(-0.72,0.72))
    });
    impact=HPF.ar(PinkNoise.ar,1650) * EnvGen.ar(Env.perc(0.0006,0.064,bright));
    finish.(plate+impact,life+0.03,0.86);
}));
add.("material-bronze-basin","Bronze Basin","Metal",\mtPlate,[\hz,145,\life,3.64,\bend,-0.037,\bright,0.67]);

defs.(SynthDef(\fxFlick, { |seed=1, hz=3387, split=19, life=0.78|
    var pair, out, tail, impulse, at, shape;
    var tr, tap, edge, body;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr=at.(0.012);
    tap=Mix(Ringz.ar(impulse,[530,1782,3774],[0.025,0.016,0.018],[0.26,0.17,0.34]));
    edge=Mix(Ringz.ar(tr,[hz,hz+split,hz*1.59,hz*2.311,hz*3.61],[life,life*0.79,0.37,0.23,0.056],[0.41,0.37,0.23,0.072,0.041]));
    body=HPF.ar(WhiteNoise.ar,1400)*shape.(tr,0.00017,0.016)*0.67;
    pair=Pan2.ar(edge*SinOsc.ar(XLine.kr(42,14,0.56),0,0.29,0.71),Line.kr(-0.13,0.33,0.49))+Pan2.ar(tap+body,-0.17);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.098);
    out = HPF.ar(out,30) * 0.44;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.18,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("material-coin-flip","Coin Flick","Metal",\fxFlick,[\hz,3387, \split,19, \life,0.78]);

add.("material-steel-sheet","Flexing Steel Sheet","Metal",\mtPlate,[\hz,113,\life,1.55,\bend,0.68,\bright,1.18]);
add.("material-brass-pin","Brass Pin","Metal",\mtPlate,[\hz,956,\life,1.21,\bend,0.046,\bright,1]);
add.("material-copper-lid","Copper Lid","Metal",\mtPlate,[\hz,409,\life,0.85,\bend,-0.19,\bright,0.71]);

defs.(SynthDef(\mtWood,{ |seed=1, hz=211, life=0.22, gap=0.092, rebound=0.4, grit=0.6|
    var knocks;
    RandSeed.ir(1,seed);
    knocks=Mix.fill(2,{ |i|
        var f=hz*(1+(0.042*i));
        var tone=Mix(SinOsc.ar(f*[1,2.68,4.64],0,[0.83,0.42,0.19]));
        var env=EnvGen.ar(Env.perc(0.001,life,1,-9));
        var tick=BPF.ar(WhiteNoise.ar,f*4,1.4)*EnvGen.ar(Env.perc(0.0007,0.031,grit,-6));
        var knock=(tone*env)+tick;
        Pan2.ar(if(i==0,{knock},{DelayC.ar(knock,0.5,gap)*rebound}),[-0.18,0.23][i])
    });
    finish.(knocks,life+gap+0.04,1.02);
}));

defs.(SynthDef(\fxDoor, { |seed=1, hz=115, gap=0.214, weight=0.79|
    var pair, out, tail, impulse, at, shape;
    var tr, board, strike, hand, box, rattle;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr=impulse+(at.(gap)*weight)+(at.(gap*2.14)*1.08);
    board=Mix(Ringz.ar(tr,hz*[0.77,1,1.316,2.17,3.42,4.8,6.35],[0.26,0.17,0.138,0.11,0.092,0.072,0.032],[0.14,0.56,0.33,0.32,0.36,0.16,0.086]));
    hand=BPF.ar(WhiteNoise.ar,621,1.19)*shape.(tr,0.0007,0.081)*1.87;
    strike=BPF.ar(WhiteNoise.ar,1659,1.21)*shape.(tr,0.0003,0.023)*0.78;
    rattle=DelayN.ar(BPF.ar(WhiteNoise.ar,3190,0.91)*shape.(tr,0.0006,0.071),0.03,0.018)*0.091;
    box=Pan2.ar(board+hand+strike+rattle,-0.08);
    pair=box+FreeVerb2.ar(box[0],box[1],1,0.59,0.6,0.35);
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.23);
    out = HPF.ar(out,30) * 0.62;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.18,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("material-oak-door","Oak Door Knock","Wood",\fxDoor,[\hz,115, \gap,0.214, \weight,0.79]);

defs.(SynthDef(\fxSnap, { |seed=1, hz=835, gap=0.079, crack=0.029|
    var pair, out, tail, impulse, at, shape;
    var tr, body, fibers, bend;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    tr=Mix.fill(15,{ |i|
        var t=gap+(Rand(-0.012,0.064)*Rand(0.1,1));
        at.(t)*Rand(0.17,0.63)
    })+at.(gap);
    body=Mix(Ringz.ar(tr,hz*[0.57,1,2.6,4.31],[0.051,0.034,0.018,0.013],[0.17,0.26,0.21,0.13]));
    fibers=HPF.ar(WhiteNoise.ar(1!2),850)*shape.(tr,0.00016,crack)*0.99;
    bend=Ringz.ar(Dust.ar(137),TRand.ar(432,1270,Dust.ar(325)),0.015,0.18)*EnvGen.ar(Env([0,1,0],[gap,0.004],2));
    pair=Pan2.ar(body+bend,0.11)+fibers;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.13);
    out = HPF.ar(out,30) * 0.51;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[0.41,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("material-balsa-snap","Balsa Snap","Wood",\fxSnap,[\hz,835, \gap,0.079, \crack,0.029]);

add.("material-bamboo-tap","Bamboo Tap","Wood",\mtWood,[\hz,773,\life,0.27,\gap,0.137,\rebound,0.19,\grit,0.21]);
add.("material-walnut-block","Walnut Block","Wood",\mtWood,[\hz,336,\life,0.31,\gap,0.058,\rebound,0.6,\grit,0.45]);

defs.(SynthDef(\fxCreak, { |seed=1, base=474, rise=0.57, load=1.37|
    var pair, out, tail, impulse, at, shape;
    var pressure, rub, bend, grain, flex, toe, plank;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    pressure=EnvGen.ar(Env([0,0.44,0.81,0.39,1,0.21,0,0.79,0],[0.083,0.128,0.078,0.18,0.173,0.073,0.17,0.26],[-2,0,1,0,2,-2,2,-2]));
    bend=EnvGen.ar(Env([0.64,1.18,0.81,1,0.49],[rise*0.76,0.298,0.227,0.25],[1,-1,1,0]));
    grain=Dust.ar(28+(pressure*47))*0.97+Impulse.ar(34*LFNoise2.ar(37,0.4,1))*0.22;
    rub=Ringz.ar(grain,base*bend*load,0.046,0.57)+Ringz.ar(grain,base*bend*2.57,0.035,0.37);
    rub=rub+Ringz.ar(grain,base*0.68,0.041,0.19)+(BPF.ar(WhiteNoise.ar,1960,1.08)*shape.(grain,0.0005,0.022)*0.83);
    rub=rub+(SinOsc.ar(base*bend*1.94*LFNoise2.ar(43,0.021,1),0,0.058)*pressure.squared);
    flex=BPF.ar(PinkNoise.ar,base*bend*3.7,0.21)*LFNoise2.ar(31,0.27,0.65);
    toe=impulse+(at.(0.091)*0.53)+(at.(1.12)*0.65);
    plank=Mix(Ringz.ar(toe,[79,139,212,355],[0.29,0.17,0.089,0.042],[0.18,0.23,0.17,0.11]));
    pair=Pan2.ar(plank+((rub+flex)*pressure)+(BPF.ar(WhiteNoise.ar,523,1.03)*shape.(toe,0.003,0.097)*0.83),Line.kr(-0.26,0.2,1.21));
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.15);
    out = HPF.ar(out,30) * 0.67;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.69,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("material-loose-plank","Loose Floorboard","Wood",\fxCreak,[\base,474, \rise,0.57, \load,1.37]);

defs.(SynthDef(\mtDroplet,{ |seed=1, hz=520, lift=2, life=0.16, gap=0.13, returnLevel=0.4|
    var water;
    RandSeed.ir(1,seed);
    water=Mix.fill(3,{ |i|
        var base=hz*[1,1.56,1.96][i];
        var bend=EnvGen.kr(Env([1,lift,1.02*lift],[life*0.44,life*0.56],[-2,0]));
        var tone=SinOsc.ar(base*bend)*EnvGen.ar(Env.perc(0.004,life,0.92,-5));
        var splash=BPF.ar(WhiteNoise.ar,base*2,0.85)*EnvGen.ar(Env.perc(0.001,life*0.3,0.54));
        var one=tone+splash;
        var echo=if(i==0,{one},{DelayC.ar(one,1.5,gap*[0,1,2.44][i]) * returnLevel.pow(i)});
        Pan2.ar(echo,[-0.08,0.4,-0.47][i])
    });
    finish.(water,(gap*2.44)+life+0.02,1.09);
}));
add.("material-cave-drop","Cave Drip","Water",\mtDroplet,[\hz,368,\lift,1.85,\life,0.43,\gap,0.46,\returnLevel,0.57]);
add.("material-dew","Dew Bead","Water",\mtDroplet,[\hz,1475,\lift,1.27,\life,0.081,\gap,0.06,\returnLevel,0.07]);
add.("material-underwater","Submerged Bubbles","Water",\mtDroplet,[\hz,145,\lift,3.73,\life,0.38,\gap,0.17,\returnLevel,0.83]);
add.("material-sink-drop","Sink Drop","Water",\mtDroplet,[\hz,713,\lift,2.94,\life,0.103,\gap,0.238,\returnLevel,0.25]);
add.("material-pool-plunk","Pool Plunk","Water",\mtDroplet,[\hz,282,\lift,1.42,\life,0.18,\gap,0.081,\returnLevel,0.67]);

defs.(SynthDef(\mtGust,{ |seed=1, hz=280, life=2, rise=0.34, sweep=2, hiss=0.6|
    var arc, gust;
    RandSeed.ir(1,seed);
    arc = EnvGen.kr(Env([0,0.43,1,0.36,0],[0.04,life*rise,life*(0.63-rise),life*0.37],[-2,1,-1,-3]),doneAction:2);
    gust = Array.fill(2,{ |i|
        var wind=PinkNoise.ar;
        var drift=LFNoise2.kr(5+i,0.18,1);
        var f=hz*(1+(arc*(sweep-1)))*drift;
        var air=BPF.ar(wind,f,0.21)*3 + (BPF.ar(wind,f*2.17,1.32)*hiss);
        air*arc*(1+(LFNoise2.kr(9)*0.28))
    });
    finish.(gust,life+0.12,1.47);
}));
add.("material-canyon-wind","Canyon Wind","Wind",\mtGust,[\hz,142,\life,3.6,\rise,0.48,\sweep,1.95,\hiss,0.7]);
add.("material-window-whistle","Window Whistle","Wind",\mtGust,[\hz,1124,\life,2.55,\rise,0.26,\sweep,0.72,\hiss,0.28]);
add.("material-alpine-gust","Alpine Gust","Wind",\mtGust,[\hz,478,\life,2.9,\rise,0.5,\sweep,3.4,\hiss,1.15]);
add.("material-breeze","Grass Breeze","Wind",\mtGust,[\hz,1730,\life,1.71,\rise,0.16,\sweep,1.38,\hiss,1.24]);
add.("material-bottle-breath","Bottle Breath","Wind",\mtGust,[\hz,262,\life,0.84,\rise,0.39,\sweep,1.27,\hiss,0.11]);

defs.(SynthDef(\mtRain,{ |seed=1, hz=950, density=36, life=3, mist=0.3, ring=0.04|
    var rain, env;
    RandSeed.ir(1,seed);
    env=EnvGen.ar(Env([0,1,0.82,0],[0.029,life*0.61,life*0.39],[-3,0,-3]));
    rain=Array.fill(2,{ |i|
        var drops=Mix.fill(4,{ |k|
            var strike=Dust.ar(density);
            var freq=hz*[1,1.32,1.91,2.77][k]*LFNoise0.kr(28+i,0.28,1);
            Ringz.ar(strike,freq,ring,0.53)
        });
        (drops + (HPF.ar(PinkNoise.ar, hz*0.74)*mist))*env
    });
    finish.(rain,life+0.11,0.91);
}));
add.("material-tent-rain","Rain on Canvas","Rain",\mtRain,[\hz,466,\density,75,\life,3.8,\mist,0.74,\ring,0.017]);
add.("material-roof-drip","Tin Roof Drips","Rain",\mtRain,[\hz,1754,\density,9,\life,2.63,\mist,0.23,\ring,0.09]);
add.("material-heavy-hail","Heavy Hail","Rain",\mtRain,[\hz,292,\density,38,\life,3.04,\mist,0.53,\ring,0.073]);
add.("material-window-mist","Window Mist","Rain",\mtRain,[\hz,2890,\density,187,\life,3.58,\mist,0.99,\ring,0.006]);
add.("material-broad-leaf","Broad Leaf Shower","Rain",\mtRain,[\hz,868,\density,20,\life,1.72,\mist,0.39,\ring,0.025]);

defs.(SynthDef(\mtStone,{ |seed=1, hz=400, gap=0.15, roll=0.7, rasp=1|
    var stones;
    RandSeed.ir(1,seed);
    stones=Mix.fill(7,{ |i|
        var time=gap*[0,1,1.73,2.32,2.72,2.97,3.17][i];
        var f=hz*Rand(0.75,1.5);
        var body=SinOsc.ar(f,Rand(0,2))*0.57;
        var grit=BPF.ar(WhiteNoise.ar,f*2.9,1.18)*rasp;
        var strike=(body+grit)*EnvGen.ar(Env.perc(0.00065,0.089,roll.pow(i),-8));
        var pebble=if(i==0,{strike},{DelayC.ar(strike,3,time)});
        Pan2.ar(pebble,(i/6)-0.5)
    });
    finish.(stones,(gap*3.17)+0.14,1.75);
}));
add.("material-granite","Granite Skip","Stone",\mtStone,[\hz,282,\gap,0.36,\roll,0.81,\rasp,0.62]);
add.("material-scree","Loose Scree","Stone",\mtStone,[\hz,862,\gap,0.074,\roll,0.95,\rasp,1.68]);
add.("material-paver","Paving Stone","Stone",\mtStone,[\hz,118,\gap,0.121,\roll,0.34,\rasp,0.95]);
add.("material-marble-chip","Marble Chip","Stone",\mtStone,[\hz,1405,\gap,0.215,\roll,0.72,\rasp,0.38]);
add.("material-cobble","Cobbles Downhill","Stone",\mtStone,[\hz,440,\gap,0.71,\roll,0.91,\rasp,1]);

defs.(SynthDef(\mtIce,{ |seed=1, hz=792, life=1, stretch=0.5, rough=0.06|
    var ice;
    RandSeed.ir(1,seed);
    ice=Mix.fill(5,{ |i|
        var glide=XLine.kr(1,stretch+ (0.085*i),life*Rand(0.29,0.63));
        var f=hz*[1,1.35,1.92,2.21,3.15][i]*glide*LFNoise1.kr(92,rough,1);
        var env=EnvGen.ar(Env.perc(0.001+(i*0.007),life/(1+(i*0.45)),0.6/(1+(i*0.5)),-5));
        Pan2.ar(SinOsc.ar(f)*env, (i*0.39)-0.78)
    });
    finish.(ice,life+0.061,1.17);
}));
add.("material-ice-floe","Ice Floe Split","Ice",\mtIce,[\hz,287,\life,3.46,\stretch,0.28,\rough,0.12]);
add.("material-icicle","Falling Icicle","Ice",\mtIce,[\hz,1733,\life,0.62,\stretch,0.61,\rough,0.007]);
add.("material-frost","Frost Creep","Ice",\mtIce,[\hz,986,\life,1.58,\stretch,2.16,\rough,0.042]);
add.("material-frozen-lake","Frozen Lake Groan","Ice",\mtIce,[\hz,154,\life,2.77,\stretch,1.75,\rough,0.19]);
add.("material-ice-cube","Ice Cube Tick","Ice",\mtIce,[\hz,2182,\life,0.163,\stretch,0.92,\rough,0.02]);

defs.(SynthDef(\mtFiber,{ |seed=1, hz=2100, life=0.61, teeth=38, flutter=0.7|
    var fold, rustle;
    RandSeed.ir(1,seed);
    fold=EnvGen.ar(Env([0,0.74,0.31,1,0],[0.018,life*0.21,life*0.38,life*0.41],[-1,-2,1,-3]));
    rustle=Array.fill(2,{ |i|
        var caught=LFNoise2.kr(teeth+i).range(1-flutter,1).clip(0,1);
        var f=hz*LFNoise2.kr(8,0.4,1);
        var rub=BPF.ar(WhiteNoise.ar,f,1.1) + BPF.ar(PinkNoise.ar,f*0.31,0.6);
        (rub*caught + (Dust2.ar(teeth*2)*0.4*flutter))*fold
    });
    finish.(rustle,life+0.083,1.13,110);
}));
add.("material-silk","Silk Flick","Fabric",\mtFiber,[\hz,5740,\life,0.38,\teeth,26,\flutter,0.16]);
add.("material-linen","Linen Fold","Fabric",\mtFiber,[\hz,2490,\life,1.11,\teeth,79,\flutter,0.47]);

defs.(SynthDef(\fxPaper, { |seed=1, rate=81, fold=0.32, hz=2700|
    var pair, out, tail, impulse, at, shape;
    var hand, creases, rustle;
    RandSeed.ir(1,seed);
    impulse = Impulse.ar(0);
    at = { |t| DelayN.ar(impulse,4.5,t) };
    shape = { |tr,a,d| Decay2.ar(tr,a,d) };
    hand=EnvGen.ar(Env([0,0.84,0.18,1,0.32,0.87,0.14,0.6,0],
        [0.064,0.13,0.074,0.17,0.083,0.175,0.205,fold],[-2,0,2,-1,0,-1,0,-2]));
    creases=Mix.fill(5,{|i|
        var tr=Dust.ar(rate*hand);
        var f=TExpRand.ar(534,6110,tr);
        var env=shape.(tr,0.00017,TRand.ar(0.004,0.028,tr));
        var pop=BPF.ar(WhiteNoise.ar,f,1.4)*env + Ringz.ar(tr,f*1.19,0.011,0.26);
        Pan2.ar(pop,Rand(-0.65,0.65),0.61)
    });
    rustle=BPF.ar(WhiteNoise.ar(1!2),hz*(1+(0.21*LFNoise2.ar(24))),1.35)*hand*0.29;
    pair=creases+rustle;
    out = LeakDC.ar(pair);
    tail = LPF.ar(out.reverse,6700);
    out = out + ((DelayC.ar(tail,0.05,[0.0071,0.0127]) + DelayC.ar(tail.reverse,0.05,[0.0218,0.0173],0.61)
        + AllpassC.ar(tail,0.06,[0.0373,0.0431],0.23,0.57)) * 0.057);
    out = HPF.ar(out,30) * 0.65;
    Out.ar(0,out.tanh * EnvGen.ar(Env([1,1,0],[1.54,0.086],[0,-4]),doneAction:2) * 0.88);
}));
add.("material-paper","Paper Crumple","Fabric",\fxPaper,[\rate,81, \fold,0.32, \hz,2700]);

add.("material-canvas","Canvas Drag","Fabric",\mtFiber,[\hz,882,\life,1.76,\teeth,36,\flutter,0.71]);
add.("material-felt","Felt Brush","Fabric",\mtFiber,[\hz,576,\life,0.64,\teeth,15,\flutter,0.14]);

defs.(SynthDef(\mtMass,{ |seed=1, hz=62, life=1.6, rise=0.01, weight=0.4|
    var body, air, env;
    RandSeed.ir(1,seed);
    env=EnvGen.ar(Env.perc(rise,life,1,-5));
    body=SinOsc.ar(EnvGen.ar(Env([hz*2.73,hz,hz*0.79],[rise*2.5,life],\exp)),0,0.78);
    air=LPF.ar(BrownNoise.ar(2!2),XLine.kr(hz*12,hz*2,life*0.6))*weight;
    finish.((body+air)*env,life+rise+0.04,1.0,24);
}));
add.("material-velvet-thud","Velvet Thud","Soft Impact",\mtMass,[\hz,91,\life,0.63,\rise,0.008,\weight,0.36]);
add.("material-far-fall","Distant Fall","Soft Impact",\mtMass,[\hz,46,\life,3.41,\rise,0.053,\weight,1.02]);
add.("material-snow-land","Snow Landing","Soft Impact",\mtMass,[\hz,125,\life,1.31,\rise,0.023,\weight,1.51]);
add.("material-cushion","Cushion Bounce","Soft Impact",\mtMass,[\hz,158,\life,0.24,\rise,0.014,\weight,0.19]);
add.("material-floor","Floor Tremor","Soft Impact",\mtMass,[\hz,56,\life,2.23,\rise,0.005,\weight,0.62]);

defs.(SynthDef(\mtPot,{ |seed=1, hz=315, life=0.7, glaze=0.5, cavity=0.63|
    var air, shell;
    RandSeed.ir(1,seed);
    air=SinOsc.ar(hz)*EnvGen.ar(Env.perc(0.009,life,cavity,-6));
    shell=Mix.fill(4,{ |i|
        var f=hz*[2.19,3.18,4.07,6.53][i];
        var amp=if(i==0,{0.53},{glaze/(i+1)});
        var en=EnvGen.ar(Env.perc(0.001,life*(0.68-(i*0.11)),amp,-7));
        Pan2.ar(SinOsc.ar(f)*en,Rand(-0.5,0.5))
    });
    finish.(air+shell,life+0.034,0.97);
}));
add.("material-clay","Clay Jug","Ceramic",\mtPot,[\hz,164,\life,0.71,\glaze,0.24,\cavity,0.79]);
add.("material-porcelain","Porcelain Saucer","Ceramic",\mtPot,[\hz,872,\life,1.4,\glaze,1.06,\cavity,0.14]);
add.("material-espresso","Espresso Cup","Ceramic",\mtPot,[\hz,655,\life,0.42,\glaze,0.91,\cavity,0.44]);
add.("material-stoneware","Stoneware Bowl","Ceramic",\mtPot,[\hz,305,\life,1.13,\glaze,0.65,\cavity,0.74]);
add.("material-vase","Empty Vase","Ceramic",\mtPot,[\hz,231,\life,2.05,\glaze,0.52,\cavity,0.61]);

defs.(SynthDef(\mtGrains,{ |seed=1, hz=1630, life=1, density=1250, rate=3|
    var grains, tilt;
    RandSeed.ir(1,seed);
    tilt=EnvGen.kr(Env([0,1,0.78,0],[0.026,life*0.47,life*0.53],[-2,0,-3]));
    grains=Array.fill(2,{ |i|
        var stream=Dust2.ar(density*tilt);
        var motion=SinOsc.kr(rate,0.11*i).range(0.18,1);
        var sand=BPF.ar(stream,hz*(1+motion),1.1);
        (sand*motion*tilt) + (HPF.ar(PinkNoise.ar,hz)*0.36*tilt)
    });
    finish.(grains,life+0.09,1.81);
}));
add.("material-sand","Dry Sand Pour","Granules",\mtGrains,[\hz,3520,\life,2.17,\density,7200,\rate,0.73]);
add.("material-gravel","Fine Gravel","Granules",\mtGrains,[\hz,712,\life,1.34,\density,1030,\rate,2.43]);
add.("material-salt","Salt Shaker","Granules",\mtGrains,[\hz,4650,\life,0.88,\density,3800,\rate,5.23]);
add.("material-rice","Rice Spill","Granules",\mtGrains,[\hz,1480,\life,1.74,\density,2140,\rate,1.67]);
add.("material-cinders","Cooling Cinders","Granules",\mtGrains,[\hz,2710,\life,3.79,\density,130,\rate,0.31]);

defs.(SynthDef(\mtRubber,{ |seed=1, hz=584, life=0.25, bend=1.7, skip=26|
    var arc, slip, env, squeal;
    RandSeed.ir(1,seed);
    arc=EnvGen.kr(Env([hz,hz*bend,hz*0.75],[life*0.71,life*0.29],[1,-1]));
    slip=LFNoise1.kr(skip,0.18,1);
    env=EnvGen.ar(Env.perc(0.009,life,0.82,-2));
    squeal=SinOsc.ar(arc*slip,SinOsc.ar(arc*2.08,0,0.43))*env;
    finish.(Pan2.ar(squeal*LFNoise1.kr(skip,0.47,0.63),Line.kr(-0.4,0.48,life)),life+0.03,1.38);
}));
add.("material-sole","Shoe Sole","Rubber",\mtRubber,[\hz,790,\life,0.23,\bend,1.87,\skip,64]);
add.("material-wiper","Wiper Blade","Rubber",\mtRubber,[\hz,285,\life,0.72,\bend,0.54,\skip,38]);
add.("material-balloon","Balloon Stretch","Rubber",\mtRubber,[\hz,506,\life,1.34,\bend,2.29,\skip,23]);
add.("material-stopper","Rubber Stopper","Rubber",\mtRubber,[\hz,362,\life,0.104,\bend,1.48,\skip,12]);
add.("material-tire","Slow Tire Turn","Rubber",\mtRubber,[\hz,119,\life,1.61,\bend,1.26,\skip,82]);
}
