(
var bpm = 110, beat = 60 / bpm, dur = (64 * beat) + 5.6;
var events = List.new, node = 1100, defs, play;
var path, base, osc, opt, seq, root, analysis, selection, presets, recipe;
var seed = 20261213, done, next = 1;
root = thisProcess.nowExecutingPath.dirname;
selection = ("DIFFRACTION_PART".getenv ? "full").asSymbol;
analysis = selection == \analysis;
presets = (root +/+ "audio/presets.scd").load;
defs = { |x| events.add([0.0, [\d_recv, x.asBytes]]) };
if([\whoosh, \click, \impact, \shimmer].includes(selection)) {
    (root +/+ "audio/effects.scd").load.value(defs, presets);
};
if((selection != \full) and: { analysis.not }) {
    recipe = presets[selection];
    if(recipe.isNil) { Error("Unknown preset " ++ selection).throw };
    bpm = recipe[0];
    beat = 60 / bpm;
    dur = (recipe[1] * beat) + 2.75;
};
thisThread.randSeed = seed;
(root +/+ "build").mkdir;
base = root +/+ "build" +/+ selection.asString;
path = "DIFFRACTION_WAV".getenv ? (base ++ ".wav");
while { File.exists(path) } {
    path = base ++ "-" ++ next ++ ".wav";
    next = next + 1;
};
osc = PathName.tmp +/+ ("Diffraction-" ++ UniqueID.next ++ ".osc");
play = { |name, position, args|
    node = node + 1;
    events.add([0.040 + (position * beat), [\s_new, name, node, 0, 1, \seed, node] ++ args]);
};

(root +/+ "audio/instruments.scd").load.value(defs, beat, dur, analysis);
events.add([0.009,[\s_new,\room,1001,1,1,\seed,seed]]);

if((selection == \full) or: { analysis }) {
    (root +/+ "audio/score.scd").load.value(play, beat);
} {
    recipe[2].value(play, beat);
};

opt = ServerOptions.new.numOutputBusChannels_(if(analysis,{16},{2})).numInputBusChannels_(0).memSize_(65536);
seq = Score.new(events.asArray);
done = { |code|
    if(File.exists(osc)) { File.delete(osc) };
    if(code==0) { ("Wrote " ++ path).postln } { ("Render failed, exit " ++ code).warn };
    if("DIFFRACTION_CLI".getenv=="1") { code.exit };
};
seq.recordNRT(oscFilePath:osc, outputFilePath:path, sampleRate:48000,
    headerFormat:"WAV", sampleFormat:if(analysis,{"float"},{"int24"}), options:opt, duration:dur, action:done);
)
