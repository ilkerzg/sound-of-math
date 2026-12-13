(
var here = thisProcess.nowExecutingPath.dirname, output = here.dirname +/+ "build";
var events = List.new, index = 0, ordinal = 0, register, add, manifest, options, osc, selection, pitch;
selection = "BANK_PATCH".getenv;
pitch = "BANK_MIDI".getenv;
if(pitch.notNil) {pitch = pitch.asInteger.clip(24,84)};
thisThread.randSeed = 638;
output.mkdir;
manifest = File(output +/+ "bank.tsv", "w");
register = { |def| events.add([0.0,[\d_recv,def.asBytes]]) };
add = { |slug, label, family, name, params|
    var t = (5*index)+0.04, note, event, id = ordinal;
    ordinal = ordinal + 1;
    if(selection.isNil or: { slug==selection }) {
        if(slug.beginsWith("inst-") or: { slug.beginsWith("note-") }) {
            if(pitch.notNil) { params = params.copy; params[1] = pitch.midicps };
            note = params[1].cpsmidi.round.asInteger;
        };
        event = [\s_new,name,2000+id,0,1,\seed,6363+id] ++ params;
        events.add([t,event]);
        manifest.write([slug,label,family,name.asString,note ? "-",params.clump(2).collect({ |pair|
            pair[0].asString ++ "=" ++ pair[1].asString
        }).join(" ")].join(Char.tab.asString) ++ Char.nl.asString);
        index = index+1;
    };
};
["motion","interface","material","instruments","foley"].do { |file|
    (here +/+ (file ++ ".scd")).load.value(register,add);
};
manifest.close;
osc = output +/+ "bank.osc";
if(index<1) { "No matching sound".postln; 1.exit } {
    options = ServerOptions.new.numOutputBusChannels_(2).numInputBusChannels_(0).memSize_(65536);
    Score.new(events.asArray).recordNRT(oscFilePath:osc,outputFilePath:output +/+ "bank.wav",
        sampleRate:48000,headerFormat:"WAV",sampleFormat:"float",options:options,
        duration:index*5,action:{ |code| File.delete(osc); code.exit });
};
)
