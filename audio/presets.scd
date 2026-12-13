(
var book = IdentityDictionary.new, voice, rhythm;
voice = { |key, name, data, amp, params|
    book[key] = [110, 8, { |play, beat|
        data.do { |row, i|
            play.(name, row[0], [
                \freq,row[1].midicps, \len,row[2]*beat, \amp,amp*(row[3] ? 1)
            ] ++ params);
        };
    }];
};
[ [\glass,0], [\hybrid,0.5], [\vowel,1] ].do { |pair|
    voice.(pair[0], \prism, [
        [0,61,0.39], [0.77,57,0.26,0.77], [1.52,56,0.27,0.86], [2.02,54,0.83],
        [3.52,49,0.23,0.7], [4,52,0.31,0.88], [4.76,54,0.39], [5.52,57,1.35]
    ], 0.31, [\mouth,pair[1]]);
};

voice.(\bass, \silkBass, [[0,30,1.25],[1.55,30,0.64],[2.77,42,0.41],
    [3.48,37,0.35],[4,38,0.92],[5.53,38,1.12],[7.30,33,0.49]],0.46,[\slide,0]);
voice.(\wood, \reed, [[0,78,0.1],[0.76,73,0.1],[1.5,76,0.1],[2.28,73,0.1],
    [3.54,78,0.1],[4,73,0.1],[4.76,76,0.1],[5.5,78,0.1],[6.27,73,0.1]],0.24,[]);
voice.(\swell, \inward, [[0,69,2],[2.25,73,1.5],[4,66,3.05]],0.39,[]);
book[\pad] = [110,8,{ |play,beat|
    [[45,52,56,61,66],[50,54,57,61,64]].do { |chord,i|
        chord.do { |n,j|
            play.(\vellum,(i*4)+(j*0.018),[\freq,n.midicps,\len,beat*3.14,
                \pan,(j-2)*0.22,\amp,0.18,\cutoff,1640,\atk,0.08]);
        };
    };
}];
book[\kick] = [110, 8, { |play,beat|
    [0,1.54,2.75,4,6.03,7.52].do { |b| play.(\heart,b,[\amp,0.8]) };
}];
book[\snare] = [110, 8, { |play,beat|
    [[0,0.43],[1.75,0.15],[2,0.48],[4,0.43],[5.78,0.13],[6,0.47]].do { |e|
        play.(\clay,e[0],[\amp,e[1]]);
    };
}];
book[\hats] = [110, 8, { |play,beat|
    32.do { |i|
        var level = [0.61,0.21,1,0.33,0,0.28,0.85,0][i%8];
        if(level>0) { play.(\dust,(i*0.25)+((i%2)*0.031),[
            \amp,level*0.28,\len,if((i%8)==6,{0.21},{0.09})]) };
    };
}];

rhythm = { |key, bpm, swing, rows|
    book[key] = [bpm,16,{ |play,beat|
        4.do { |bar|
            rows.do { |row,voiceIndex|
                if(row.size != 16) { Error("Each rhythm row needs 16 steps").throw };
                row.do { |value,step|
                    var when = (bar*4)+(step*0.25)+((step%2)*swing);
                    var level = (value/9)*[0.80,0.43,0.19][voiceIndex];
                    if(value>0) {
                        if(voiceIndex==2) {
                            play.(\dust,when,[\amp,level,\len,if(value>7,{0.19},{0.078}),\pan,((step%4)-1)*0.15]);
                        } {
                            play.([\heart,\clay][voiceIndex],when,[\amp,level]);
                        };
                    };
                };
            };
        };
    }];
};
rhythm.(\straight, 120, 0, [
    [9,0,0,0, 9,0,0,0, 9,0,0,0, 9,0,0,0],
    [0,0,0,0, 8,0,0,0, 0,0,0,0, 9,0,0,0],
    [2,0,9,0, 2,0,8,0, 3,0,9,0, 2,0,8,0]
]);
rhythm.(\broken, 110, 0.031, [
    [9,0,0,0, 0,0,7,0, 0,0,0,8, 0,0,0,0],
    [0,0,0,0, 8,0,0,0, 0,0,0,2, 9,0,0,0],
    [4,0,9,3, 0,2,7,0, 4,0,9,2, 0,3,8,0]
]);
rhythm.(\halftime, 142, 0.00, [
    [9,0,0,0, 0,7,0,0, 0,0,0,0, 0,0,7,0],
    [0,0,0,0, 0,0,0,1, 9,0,0,0, 0,0,0,2],
    [7,0,4,0, 7,3,4,0, 6,0,4,0, 7,3,4,2]
]);
rhythm.(\shuffle, 96, 0.083, [
    [9,0,0,6, 0,0,0,0, 7,0,8,0, 0,0,0,0],
    [0,0,0,0, 9,0,0,2, 0,0,0,2, 8,0,0,0],
    [8,3,6,3, 8,3,6,3, 8,3,6,3, 8,3,6,3]
]);
rhythm.(\tresillo, 106, 0, [
    [9,0,0,0, 0,0,8,0, 0,0,8,0, 0,0,0,0],
    [0,0,0,0, 7,0,0,0, 0,0,0,0, 9,0,0,0],
    [8,0,3,0, 5,0,8,0, 3,0,8,0, 5,0,4,0]
]);
book
)
