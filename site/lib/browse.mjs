const extra = {
  Motion: 'transition whoosh sweep swoosh flyby',
  Interface: 'interface ui digital button feedback',
  Materials: 'physical material',
  Foley: 'foley everyday',
  Instruments: 'pitched playable tone synth',
  Notes: 'pitch chromatic note',
  Rhythms: 'music groove beat drums',
};
const cues = {
  'Key clicks': 'clicks type typing mechanical mouse tap',
  'Soft pops': 'cute tap bubble',
  'Air sweeps': 'air wind swipe',
  'Clock risers': 'rise build tension',
  'Reverse bells': 'reversed swell',
  Confirmation: 'success confirm positive notify notification',
  'Startup chords': 'boot chime startup',
  'Soft Impact': 'thump punch knock hit impact',
  Glass: 'bright fragile ring ding',
  'Digital glitches': 'digital glitch error computer',
  Water: 'drip drop splash liquid',
  Metal: 'metallic clang strike',
  Wood: 'knock wood wooden hit',
};
const synonyms = {
  fxSlate: 'props clap slate clapboard film take movie cinema sync',
  fxProjector: 'props movie cinema reel analog 16mm sprocket',
  fxFlash: 'props camera photo whine capacitor charging recycle',
  fxVHS: 'props video cassette vcr tape deck mechanical eject',
  fxTeacup: 'props tea coffee stirring spoon porcelain ceramic cup clink mug',
  fxKettle: 'props tea boiling steam water whistle kitchen',
  fxToast: 'props bread pop release spring kitchen appliance',
  fxMicrowave: 'props kitchen timer beep ready oven appliance cooking',
  fxBikeBell: 'props bike cycle handlebar ring ding ding',
  fxHub: 'props bike hub bicycle ratchet cog cycling coasting',
  fxParking: 'props car reverse reversing proximity beep distance alert',
  fxRailHorn: 'props railway locomotive doppler train crossing flyby rail whistle freight air horn passby',
  fxCoinSpin: 'props money coin metal spin wobble falling change dropping',
  fxCuckoo: 'props bird call chime clock wooden clockwork',
  fxReferee: 'props sports football soccer game foul whistle stadium',
  fxWindup: 'props wind up clockwork toy robot mechanical winding key',
  fxMatrix: 'props printer printing computer dot matrix office receipt',
  fxScissors: 'props shears snip cut cutting paper scissors',
  fxMeasure: 'props ruler tool measuring tape retract reel zip',
  fxStapler: 'props office desk staple stationery spring click paper',
  fxPong: 'table tennis plastic ball bouncing',
  fxBall: 'basketball ball bounce gym court sneaker',
  fxBreak: 'billiards billiard cue snooker',
  fxSLR: 'camera shutter photo mirror click',
  fxDesk: 'hotel reception service counter ding',
  fxDoorbell: 'door bell ding dong chime',
  fxRing: 'telephone phone old ringer landline',
  fxDial: 'phone dialing digits dtmf dial pad',
  fxBusy: 'telephone phone line engaged',
  fxType: 'typewriter typing carriage return mechanical keys',
  fxFire: 'fire flames crackle wood sparks',
  fxStorm: 'thunderstorm thunder rumble storm',
  fxPour: 'liquid water pouring filling glass',
  fxSoda: 'soda can opening fizz pop tab',
  fxZip: 'zipper bag zip jacket',
  fxCreak: 'wood step creak floor floorboard',
  fxCrickets: 'insect cricket chirp field night',
};
export const types = ['sfx', 'instrument', 'note', 'rhythm'];
export function match(item, filters) {
  const { q = '', type = '', family = '', group = '', maxDuration } = filters;
  if (
    (type && item.type !== type) ||
    (group && group !== item.group) ||
    (family && item.family !== family) ||
    (maxDuration != null && item.duration > +maxDuration)
  )
    return false;
  const haystack = [
    item.name,
    item.id,
    item.family,
    item.type,
    item.group,
    item.patch,
    item.bpm,
    extra[item.group],
    cues[item.family],
    item.patch.startsWith('fx') && item.group !== 'Foley' ? 'revised' : '',
    synonyms[item.patch],
  ]
    .join(' ')
    .toLowerCase();
  return q
    .toLowerCase()
    .trim()
    .split(/\s+/)
    .every((word) => haystack.includes(word));
}
export function details(item) {
  const { wave, ...rest } = item;
  return {
    ...rest,
    format: 'wav',
    sampleRate: 48000,
    bitDepth: 24,
    channels: 2,
    sourceUrl: '/patches/' + item.source,
  };
}
export function search(items, filters) {
  const { limit = 20, offset = 0 } = filters;
  const matches = items.filter((row) => match(row, filters));
  return {
    total: matches.length,
    offset: +offset,
    results: matches.slice(+offset, +offset + +limit).map(details),
  };
}
