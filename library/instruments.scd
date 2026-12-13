{ |defs, add|
var bank, notes;
bank = { |name, category, source, patches|
    defs.(SynthDef(name, { |freq=261.6256, seed=1, a=0.01, life=1.7, color=1, motion=1|
        var sig, env, stereo;
        RandSeed.ir(1, seed);
        env = EnvGen.ar(Env([0,1,0.68,0],[a,life*0.23,life*0.77],[-2,-3,-5]),doneAction:2);
        sig = source.value(freq, color, motion, life);
        stereo = [sig, (sig*0.76)+(DelayC.ar(sig,0.021,0.011)*0.24)];
        Out.ar(0,LeakDC.ar(stereo).tanh * env * 0.61);
    }));
    patches.do { |p|
        add.("inst-" ++ p[0], p[1], category, name, [
            \freq,p[2].midicps, \a,p[3], \life,p[4], \color,p[5], \motion,p[6]
        ]);
    };
};
bank.(\keyTine,"Electric keys",{ |f,c,m,l|
    SinOsc.ar(f, SinOsc.ar(f*m,0,c*XLine.kr(1,0.01,l*0.54))) + SinOsc.ar(f*2.001,0,0.12)
},[
    ["velvet","Velvet Tines",60,0.004,2.12,1.14,2],
    ["reed-key","Reed Keys",64,0.008,1.65,2.7,1],
    ["suitcase","Suitcase Piano",55,0.006,2.4,2.4,3],
    ["bright-key","Polished Ivory",72,0.002,1.8,1.3,4.003]
]);
bank.(\keyString,"Plucked strings",{ |f,c,m,l|
    var trigger=Impulse.ar(0);
    Pluck.ar(WhiteNoise.ar,trigger,0.06,f.reciprocal,l*1.4,c) + SinOsc.ar(f*m,0,0.13)
},[
    ["agave","Agave Nylon",57,0.001,1.72,0.63,1],
    ["brass-wire","Brass Wire",62,0.002,2.3,0.19,2],
    ["felt-string","Felt String",52,0.004,1.2,0.76,1],
    ["steel","Steel String",67,0.001,2.54,0.36,3]
]);
bank.(\keyBell,"Bells",{ |f,c,m,l|
    SinOsc.ar(f)+SinOsc.ar(f*c,0,0.48)*0.8+(SinOsc.ar(f*m,0,0.24)*XLine.kr(1,0.001,l*0.53))
},[
    ["chapel","Chapel Bell",55,0.007,3.6,2.71,4.1],
    ["bowl","Singing Bowl",61,0.079,3.25,2.01,2.73],
    ["brass-bell","Brass Bell",69,0.002,2.85,2.37,5.9],
    ["crystal","Crystal Bell",79,0.001,2.2,3.04,5.07]
]);
bank.(\keyBar,"Mallets",{ |f,c,m,l|
    SinOsc.ar(f) + (SinOsc.ar(f*c)*0.61*XLine.kr(1,0.0001,m)) + (BPF.ar(WhiteNoise.ar,3150,0.45)*XLine.kr(0.3,0.0001,0.05))
},[
    ["rosewood","Rosewood",53,0.002,1.28,4,0.16],
    ["cocoa","Cocoa Marimba",60,0.003,1.69,3.98,0.34],
    ["cedar","Cedar Bar",65,0.001,0.72,3.01,0.09],
    ["vibes","Aluminum Vibes",70,0.002,2.8,4.06,0.94]
]);
bank.(\keySub,"Bass",{ |f,c,m,l|
    (SinOsc.ar(f,SinOsc.ar(f,0,XLine.kr(m,0.09,0.32)))*c).tanh + SinOsc.ar(f*2,0,0.15)
},[
    ["floor","Floor Sub",33,0.006,1.64,0.85,0.31],
    ["rounded","Round Bass",36,0.012,1.3,1.47,0.92],
    ["elastic","Elastic Bass",38,0.003,1.26,1.76,2.14],
    ["toffee","Toffee Bass",40,0.004,0.91,3.09,1.5]
]);
bank.(\keyPulse,"Pulse bass",{ |f,c,m,l|
    RLPF.ar(Pulse.ar(f,c)+Saw.ar(f*0.999,0.5),XLine.kr(f*m,f*1.5,l*0.56),0.36)
},[
    ["track","Track Pulse",36,0.006,1.2,0.48,20],
    ["rubber","Rubber Key",41,0.015,1.8,0.21,11],
    ["zap","Zap Bass",31,0.002,0.82,0.12,52],
    ["dub","Dub Chord Root",34,0.019,2.1,0.37,6]
]);
bank.(\keySaw,"Synth leads",{ |f,c,m,l|
    Mix(Saw.ar(f*[1,1+c,1-c],0.31)) + LPF.ar(Pulse.ar(f,0.28),f*m,0.35)
},[
    ["dawn","Dawn Lead",60,0.043,2.48,0.003,3],
    ["neon","Neon Saw",69,0.023,1.48,0.005,8],
    ["warp","Warp Lead",65,0.008,1.52,0.011,17],
    ["edge","Edge Unison",55,0.012,2.2,0.022,6]
]);
bank.(\keyChip,"Chip voices",{ |f,c,m,l|
    LPF.ar(Pulse.ar(f,c),11500)*0.43+LFTri.ar(f*2,0,m)
},[
    ["token","Token",72,0.002,0.43,0.125,0.3],
    ["heart","Pixel Heart",67,0.002,0.85,0.25,0.14],
    ["lantern","Pixel Lantern",64,0.013,1.59,0.5,0.73],
    ["jump","Tiny Jump",76,0.004,0.68,0.065,0.57]
]);
bank.(\keyChoir,"Vocal colors",{ |f,c,m,l|
    var x=f*(1+SinOsc.kr(5.2,0,0.0038));
    Formant.ar(x,c,210)+Formant.ar(x,m,335,0.46)+SinOsc.ar(x,0,0.32)
},[
    ["open","Open Ah",57,0.18,2.7,755,1191],
    ["round","Round Oh",60,0.28,3.06,460,820],
    ["hum","Low Hum",50,0.31,3.01,310,890],
    ["silver","Silver Ee",62,0.14,2.32,350,2110]
]);
bank.(\keyPipe,"Flutes",{ |f,c,m,l|
    var x=f*(1+SinOsc.kr(m,0,0.004));
    SinOsc.ar(x)+SinOsc.ar(x*2,0,c)+(BPF.ar(PinkNoise.ar,f*3,0.38)*0.41)
},[
    ["bamboo","Bamboo Flute",72,0.092,2.31,0.22,4.6],
    ["air","Air Flute",77,0.16,1.91,0.065,5.3],
    ["hollow","Hollow Pipe",57,0.12,2.74,0.29,3.85],
    ["pan","Pan Pipe",69,0.025,1.27,0.44,6.2]
]);
bank.(\keyReed,"Reeds",{ |f,c,m,l|
    var x=f*(1+SinOsc.kr(4.94,0,0.0031));
    LPF.ar(Pulse.ar(x,c),f*m)+SinOsc.ar(x,0,0.55)
},[
    ["birch","Birch Reed",58,0.061,2.19,0.495,6],
    ["snake","Snake Reed",65,0.04,1.78,0.37,12],
    ["cane","Cane Reed",61,0.048,2.23,0.274,7],
    ["sienna","Sienna Reed",53,0.104,2.72,0.18,4.12]
]);
bank.(\keyBrass,"Brass",{ |f,c,m,l|
    var x=f*XLine.kr(0.972,1,0.082);
    RLPF.ar(Saw.ar(x,0.8),f*(2+SinOsc.kr(0.5/l,0,c).max(0)),0.7) + LFTri.ar(x,0,m)
},[
    ["horn","Hill Horn",48,0.19,3.1,4,0.61],
    ["muted","Muted Brass",58,0.037,1.93,9,0.15],
    ["fanfare","Fanfare",65,0.042,1.33,15,0.29],
    ["tuba","Low Brass",39,0.17,2.76,6,0.52]
]);
bank.(\keyOrgan,"Organs",{ |f,c,m,l|
    (SinOsc.ar(f)+SinOsc.ar(f*2,0,c)+SinOsc.ar(f*3,0,m)+SinOsc.ar(f*4,0,c*m))*(1+SinOsc.kr(5.8,0,0.09))
},[
    ["porch","Porch Organ",60,0.009,2.69,0.9,0.64],
    ["pipe","Cathedral Pipe",48,0.09,3.29,0.53,0.14],
    ["blues","Blues Drawbar",63,0.008,2.1,0.17,0.79],
    ["chamber","Chamber Organ",67,0.016,1.9,0.41,0.34]
]);
bank.(\keyBowed,"Bowed textures",{ |f,c,m,l|
    var x=f*(1+SinOsc.kr(m,0,0.0042));
    LPF.ar(Mix(VarSaw.ar(x*[1,1.0025,0.998],0,0.16,0.4)),c*f) + (BPF.ar(PinkNoise.ar,2500,0.5)*0.23)
},[
    ["maple","Maple Bow",55,0.16,2.99,7,4.1],
    ["viola","Amber Viola",62,0.32,3.45,10,5.1],
    ["silk","Silk Bow",69,0.41,3.24,4,5.45],
    ["bass-bow","Bass Bow",40,0.19,3.21,12,3.9]
]);
bank.(\keyCloud,"Pads",{ |f,c,m,l|
    LPF.ar(Mix(Saw.ar(f*[1,1.004,0.995,f.linlin(0,2000,2.001,2.003)],0.22)),f*(3+(c*SinOsc.kr(0.44/l).max(0))))+SinOsc.ar(f*m,0,0.27)
},[
    ["pearl","Pearl Pad",60,0.49,3.6,5,2],
    ["midnight","Midnight Pad",50,0.59,3.49,2,1.001],
    ["sea","Sea Glass Pad",67,0.34,3.7,7,3],
    ["halo","Halo Pad",55,0.66,3.6,11,2.004]
]);
bank.(\keyOrbit,"Phase leads",{ |f,c,m,l|
    SinOsc.ar(f,SinOsc.ar(f*c,SinOsc.ar(f*0.5,0,0.51),m*XLine.kr(1,0.07,l)))
},[
    ["orbit","Orbit",60,0.015,1.91,2.003,2.6],
    ["honey","Honey",63,0.095,2.45,1.005,1.13],
    ["mirror","Mirror",67,0.087,2.12,3.02,1.49],
    ["prism","Prism",72,0.007,1.76,4,2]
]);
notes=["C4","Cs4","D4","Ds4","E4","F4","Fs4","G4","Gs4","A4","As4","B4"];
notes.do { |n,i|
    add.("note-"++n.toLower, n.replace("s","#"), "Chromatic keys", \keyTine,
        [\freq,(60+i).midicps, \a,0.005, \life,1.64, \color,1.2, \motion,2]);
};
}
