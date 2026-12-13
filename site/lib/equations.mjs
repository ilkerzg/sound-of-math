const T = String.raw;
const fmt = (n) => Number(n.toFixed(5));
const hz = (n) => fmt(n) + ' Hz';
const ms = (n) => fmt(1000 * n) + ' ms';
const sw = {
  straight: 0,
  broken: 0.031,
  halftime: 0,
  shuffle: 0.083,
  tresillo: 0,
};
const eq = (title, latex, detail, description) => ({
  title,
  latex,
  detail,
  description,
});
const ramp = (a, b) => T`${a}\left(\frac{${b}}{${a}}\right)^u`;
const over = (n) => T`u=\min\left(\frac{t}{${fmt(n)}},1\right)`;
const midiRatio = (base, index = 'n') =>
  T`f_{${index}}=${base}\cdot 2^{${index}/12}`;
const voices = {
  fxSlate: (p) =>
    eq(
      'Slate contact',
      T`t_1=0.012,\quad t_2=t_1+${p.gap}`,
      T`\Delta t=${fmt(1000 * p.gap)}\,\mathrm{ms}`,
      `The slate closes in two closely spaced impacts. Both excite five wooden modes around ${hz(p.wood)}.`,
    ),
  fxProjector: (p) =>
    eq(
      'Film transport',
      T`f_{\mathrm{pull}}=${p.fps}\,s(t)`,
      T`f_{\mathrm{shutter}}=${p.blades} f_{\mathrm{pull}}`,
      `At full speed the film advances ${p.fps} frames a second. The shutter has ${p.blades} blades, giving a nominal ${hz(p.fps * p.blades)} motor component.`,
    ),
  fxFlash: (p) =>
    eq(
      'Charging coil',
      T`f_0=${p.low}+${p.high - p.low}\frac{1-e^{-1.26u}}{1-e^{-1.26}}`,
      T`u=\min(t/${p.len},1)`,
      `The flash fires first. Its recharge tone climbs to ${hz(p.high)} with a slight random pitch fluctuation.`,
    ),
  fxVHS: (p) =>
    eq(
      'Cassette transport',
      T`t_{\mathrm{door}}=${p.travel}+0.18`,
      T`t_{\mathrm{stop}}=t_{\mathrm{door}}+0.37`,
      `A latch releases, the motor changes speed and the tray reaches its stop after ${ms(p.travel + 0.55)}.`,
    ),
  fxTeacup: (p) =>
    eq(
      'Spoon against china',
      T`t_i=${p.period}i+\epsilon_i`,
      T`7\leq 10^3\epsilon_i\leq 51`,
      `Six passes produce a strong rim strike and a weaker return. Two final clinks mark the spoon lifting out.`,
    ),
  fxKettle: (p) =>
    eq(
      'Steam pressure',
      T`f_0(t)=${p.start}+${p.top - p.start}\sqrt{P(t)}`,
      T`A_{\mathrm{tone}}(t)\propto P(t)^3`,
      `Steam noise starts before the whistle. Pressure P ranges from zero to one. Flutter varies the nominal pitch slightly.`,
    ),
  fxToast: (p) =>
    eq(
      'Carriage stop',
      T`t_{\mathrm{stop}}=${p.travel}\,\mathrm{s}`,
      T`t_{\mathrm{landing}}=t_{\mathrm{stop}}+0.21`,
      `The tray hits its stop after ${ms(p.travel)}. The spring rings while the toast drops back onto the tray.`,
    ),
  fxMicrowave: (p) =>
    eq(
      'Piezo pulses',
      T`t_i=0.415+${p.gap}i,\quad i=0,1,2`,
      T`f_n=n\cdot ${p.hz},\quad n=1,2,3`,
      `Three beeps last ${ms(p.beep)} each. Two weak harmonics accompany the main piezo tone as the fan winds down.`,
    ),
  fxBikeBell: (p) =>
    eq(
      'Bell beating',
      T`f_1=${p.hz},\quad f_2=${fmt(p.hz + p.beat)}`,
      T`f_{\mathrm{beat}}=|f_2-f_1|=${p.beat}\,\mathrm{Hz}`,
      `Two slightly different bowl frequencies make the ring pulse. A second flick follows the first release.`,
    ),
  fxHub: (p) =>
    eq(
      'Freewheel ratchet',
      T`r(t)=${p.start}\left(\frac{${p.finish}}{${p.start}}\right)^u`,
      T`f_{\mathrm{click}}=${p.teeth}\,r(t)`,
      `The hub slows from ${p.start} to ${p.finish} turns per second over 3.16 seconds. Each revolution passes ${p.teeth} teeth. The normalized time u runs from zero to one.`,
    ),
  fxParking: (p) =>
    eq(
      'Parking cadence',
      T`\Delta t_i=${p.gap}\cdot ${p.ratio}^i`,
      T`t_n=${p.gap}\frac{1-${p.ratio}^n}{1-${p.ratio}}`,
      `Eight short beeps get closer together. The last tone holds for 705 ms.`,
    ),
  fxRailHorn: (p) =>
    eq(
      'Passing horn',
      T`f'=f\frac{343}{343+v_r}`,
      T`v_r=\frac{${p.speed}^2\tau}{\sqrt{(${p.speed}\tau)^2+${p.range}^2}}`,
      `Each of five bells has eight partials. The sound travel time changes as the horn passes ${p.range} m away. Here τ is emission time relative to the closest point. Its sound reaches the listener at ${p.at} s.`,
    ),
  fxCoinSpin: (p) =>
    eq(
      'Rim contacts',
      T`r(t)=\frac{${p.rate}}{1-0.969u}`,
      T`u=\min(t/${p.span},1)`,
      `The coin wobbles faster as it falls flat. Two last impacts end the spin after ${p.span} seconds.`,
    ),
  fxCuckoo: (p) =>
    eq(
      'Two bellows',
      T`f_2=${p.hz}\cdot 2^{-${p.interval}/12}`,
      T`f_2\approx ${fmt(p.hz * 2 ** (-p.interval / 12))}\,\mathrm{Hz}`,
      `The second pipe is ${p.interval} semitones lower. Each pair repeats after ${ms(p.repeat)}. The wooden door closes after the second call.`,
    ),
  fxReferee: (p) =>
    eq(
      'Pea flutter',
      T`r(t)=${p.rate}\sqrt{B(t)}\,(1+\epsilon)`,
      T`f(t)\approx ${p.hz}\,(0.909+0.091B(t))`,
      `Air pressure B drives the whistle pitch and the flutter of the pea. Random variation ε reaches 24% in either direction.`,
    ),
  fxWindup: (p) =>
    eq(
      'Ratchet teeth',
      T`t_{ij}=\frac{0.308i}{${p.teeth}}+0.502j+\epsilon`,
      T`0\leq i<14,\quad j=0,1`,
      `Two turns of the key wind the spring. Each tooth has up to four milliseconds of timing variation. Footsteps slow as the spring unwinds.`,
    ),
  fxMatrix: (p) =>
    eq(
      'Print head',
      T`t_i=i\,(${p.scan}+0.245)`,
      T`f_{\mathrm{pins}}\approx ${p.rate}(1+0.125q)`,
      `Three passes alternate between two pin rates. The switch q changes between zero and one at each pass. Paper advances during the pause.`,
    ),
  fxScissors: (p) =>
    eq(
      'Blade contact',
      T`t_i\in\{0,${p.gap},${fmt(p.gap * 2.22)}\}`,
      T`t_{\mathrm{close}}=t_i+0.122`,
      `Each cut starts with a short scraping sound. The blades touch 122 ms later and open again after the click.`,
    ),
  fxMeasure: (p) =>
    eq(
      'Retracting strip',
      T`v(t)=\frac{2L}{T^2}t,\quad 0\leq t\leq T`,
      T`f_{\mathrm{ticks}}=\frac{v(t)}{0.008}`,
      `A ${p.length} m strip winds back over ${p.duration} s. The model gives each 8 mm of travel one tick before the hook hits the case.`,
    ),
  fxStapler: (p) =>
    eq(
      'Stapler linkage',
      T`t_{\mathrm{drive}}=${p.travel}`,
      T`t_{\mathrm{return}}=t_{\mathrm{drive}}+${p.rebound}`,
      `The staple bends against the base 12 ms after the drive. The lever rebounds ${ms(p.rebound)} after the drive.`,
    ),
  fxPong: (p) =>
    eq(
      'Bounce intervals',
      T`\Delta t_n=${p.gap}\cdot ${p.bounce}^n`,
      T`t_n=${p.gap}\,\frac{1-${p.bounce}^n}{1-${p.bounce}}+\epsilon_n`,
      `The first gap is about ${ms(p.gap)}. Each gap shrinks to ${fmt(100 * p.bounce)}% of the last. Each of the twelve hits gets up to 1.6 ms of timing variation ε.`,
    ),
  fxBall: (p) =>
    eq(
      'Rebound times',
      T`t_n=${p.gap}\,\frac{1-${p.bounce}^n}{1-${p.bounce}}`,
      T`A_n=${p.bounce}^{0.98n},\quad n=0,\ldots,7`,
      `Each bounce excites the hollow ball and the court. The impulse amplitude A falls with each hit. A shoe squeak comes in at ${ms(0.55 * p.gap)}.`,
    ),
  fxDice: (p) =>
    eq(
      'Two dice',
      T`\Delta t_{i,k}=${p.gap}(1+0.5k)\,${p.loss}^{i}`,
      T`k\in\{0,1\},\quad i=0,\ldots,10`,
      'These are the nominal gaps between impacts. The second die enters 39 ms later. Random offsets of up to 41 ms break the regular rhythm.',
    ),
  fxBreak: (p) =>
    eq(
      'Cue ball travel',
      T`t_0=\frac{d}{v}=\frac{${p.travel}}{${p.speed}}`,
      T`t_0\approx ${fmt(p.travel / p.speed)}\,\mathrm{s}`,
      'The cue ball crosses the gap before hitting the rack. Seventeen impacts then spread across the stereo field.',
    ),
  fxDesk: (p) =>
    eq(
      'Beating partials',
      T`f_2=f_1+${p.beat}`,
      T`f_1=${p.hz}\,\mathrm{Hz},\quad f_2=${fmt(p.hz + p.beat)}\,\mathrm{Hz}`,
      `The two lowest modes drift in and out of phase ${p.beat} times per second. Higher partials fade first.`,
    ),
  fxDoorbell: (p) =>
    eq(
      'Chime bars',
      T`f_1=${p.high}\,\mathrm{Hz},\quad f_2=${p.low}\,\mathrm{Hz}`,
      T`t_i=0.009+${p.gap}(i-1),\quad i=1,2`,
      `Each strike follows a small mechanical click by 9 ms. The second bar starts ${ms(p.gap)} after the first while the first one is still ringing.`,
    ),
  fxRing: (p) =>
    eq(
      'Alternating bells',
      T`\Delta t\approx\frac{1}{2\cdot ${p.rate}}`,
      T`f_i=${p.hz}\,r_i,\quad r_i\in\{1,1.217\}`,
      `Two clappers alternate about every ${ms(1 / (2 * p.rate))}. A small speed variation keeps the metal strikes uneven.`,
    ),
  fxBusy: (p) =>
    eq(
      'Busy tone',
      T`s(t)=g(t)[\sin(${2 * p.low}\pi t)+0.98\sin(${2 * p.high}\pi t)]`,
      T`g_0(t)=\mathbf{1}_{(t\,\bmod\,${p.period})<${p.period / 2}}`,
      'A square gate switches two phone tones on for half of each cycle. Smoothing the gate edges gives g(t) before the line filter.',
    ),
  fxDial: (p) =>
    eq(
      'Dual-tone dialing',
      T`s_i=\sin(2\pi r_i t)+${p.level}\sin(2\pi c_i t)`,
      T`r_1=697,\quad c_1=1336`,
      'Each key combines one row frequency with one column frequency in Hz. The first pair is the digit 2. A short envelope gates each tone.',
    ),
  fxClock: (p) =>
    eq(
      'Escapement',
      T`f_i=${p.hz}\,r_i`,
      T`r_i\in\{1,0.708\},\quad t_i=${p.period}i`,
      'The clock alternates between two pitches once per second. Each tick includes a quieter return click just after the initial impact.',
    ),
  fxType: (p) =>
    eq(
      'Carriage return',
      T`r(t)=${p.teeth}\,D(t)[1+0.12N(t)]`,
      T`T=${p.travel}\,\mathrm{s}`,
      `The carriage teeth pass at a rate set by the drive envelope D and smooth noise N. The ${hz(p.bell)} margin bell rings just before the return.`,
    ),
  fxSLR: (p) =>
    eq(
      'Shutter timing',
      T`t_2=t_1+${p.exposure}`,
      T`t_1=${p.mirror},\quad t_3=${fmt(p.mirror + p.exposure + 0.039)}\,\mathrm{s}`,
      `The shutter curtains move ${ms(p.exposure)} apart. The mirror settles 39 ms after the second curtain starts.`,
    ),
  fxCrickets: (p) =>
    eq(
      'Chirp pulses',
      T`t_{i,j}=${p.interval}i+\epsilon_i+\frac{j}{${p.rate}}`,
      T`j=0,1,2,3,\quad 0\le\epsilon_i\le0.028`,
      `The nearer cricket emits four short pulses per chirp around ${hz(p.hz)}. Each group starts up to 28 ms late. A second, quieter cricket has its own rhythm.`,
    ),
  fxFire: (p) =>
    eq(
      'Ember density',
      T`\lambda(t)=${p.embers}\,[0.71+0.29N(t)]`,
      T`\lambda_{\rm pops}=${p.pops}\,\mathrm{s}^{-1}`,
      'Slow noise N changes the expected number of tiny sparks per second in each channel. A separate random process triggers the louder cracks.',
    ),
  fxStorm: (p) =>
    eq(
      'Thunder reflection',
      T`\tau=\frac{${p.distance}}{343}\,\mathrm{s}`,
      T`y_L(t)=0.39\,x_R(t-\tau)`,
      `A filtered copy crosses the stereo field after a modeled extra path of ${p.distance} meters. Eighteen lower rumbles overlap beneath the initial crack.`,
    ),
  fxPour: (p) =>
    eq(
      'Rising resonance',
      T`f_c(t)=${p.hz}\cdot ${p.lift}^{u}`,
      over(p.len),
      `The stream excites a noise band that rises toward ${hz(p.hz * p.lift)} as the glass fills. Random short chirps add bubbles.`,
    ),
  fxSoda: (p) =>
    eq(
      'Fizz density',
      T`\lambda(t)=1738\,H(t)`,
      T`t_{\rm seal}=${p.open}\,\mathrm{s}`,
      'The tab clicks before the seal opens. Each of five bubble streams follows the hiss envelope H, so the fizz thins as pressure drops.',
    ),
  fxDrops: (p) =>
    eq(
      'Droplet pitches',
      T`f_i(t)=b_i[1+0.31(1-D_i(t))]`,
      T`b_1=${p.hz},\quad b_2=${fmt(p.hz * p.ratio)}`,
      `Each pitch rises as its decay signal D falls toward zero. The second drop lands ${ms(p.gap)} later.`,
    ),
  fxZip: (p) =>
    eq(
      'Zipper teeth',
      T`r(t)=v(t)[1+0.05N(t)]`,
      T`v:\;${p.slow}\to ${p.fast}\to ${fmt(p.fast * 0.84)}\to ${fmt(p.slow * 1.18)}`,
      `The slider travels for ${ms(p.travel)}. Its speed v is measured in teeth per second. Interpolated noise N changes the contact spacing.`,
    ),
  fxCatch: (p) =>
    eq(
      'Latch contacts',
      T`t_i\in\{0,0.017,${p.gap},${fmt(p.gap + 0.013)}\}`,
      T`A_i\in[0.29,1.36]`,
      'Four small impacts excite the camera body. A separate spring resonance starts at the third contact. Times are in seconds.',
    ),
  fxWindow: (p) =>
    eq(
      'Rain on a pane',
      T`f_i=${p.hz}\,R_i`,
      T`R_i\sim\mathcal{U}(0.57,1.62)`,
      'Each of nine drops excites three resonances. A different random multiplier sets the middle frequency for each drop.',
    ),
  fxFlick: (p) =>
    eq(
      'Spinning coin',
      T`f_2=f_1+${p.split}`,
      T`f_1=${p.hz}\,\mathrm{Hz},\quad f_2=${p.hz + p.split}\,\mathrm{Hz}`,
      'Two close metal modes beat against each other. The separate amplitude modulation slows from 42 to 14 Hz as the coin turns.',
    ),
  fxDoor: (p) =>
    eq(
      'Knock timing',
      T`t_i=${p.gap}\cdot [0,1,2.14]_i`,
      T`A_i=[1,${p.weight},1.08]_i`,
      'Three uneven knocks excite the same seven wood resonances. The second strike is softer, and the last gap is slightly longer.',
    ),
  fxSnap: (p) =>
    eq(
      'Fiber fracture',
      T`t_i=${p.gap}+U_i V_i`,
      T`-0.012\le U_i\le0.064,\quad 0.1\le V_i\le1`,
      'Fifteen small cracks cluster around the main break. The random delay U in seconds is scaled by V to bunch the cracks together.',
    ),
  fxCreak: (p) =>
    eq(
      'Plank flex',
      T`f(t)=${p.base}\cdot ${p.load}\,B(t)`,
      T`B:\;0.64\to1.18\to0.81\to1\to0.49`,
      'The bend envelope B shifts the resonance while irregular friction impulses excite the plank. Two low foot contacts frame the creak.',
    ),
  fxPaper: (p) =>
    eq(
      'Crease density',
      T`\lambda(t)=${p.rate}\,P(t)`,
      T`\lambda_{\rm total}(t)=5\lambda(t)`,
      'As hand pressure P increases, five independent streams of small cracks become denser. Each crack excites a different frequency.',
    ),

  mvVent: (p) =>
    eq(
      'Filter rise',
      T`f_c(t)=${ramp(p.lo, p.hi)}`,
      T`u=\frac{t}{${fmt(p.peak * p.len)}},\quad 0\le u\le1`,
      `The band-pass center rises from ${hz(p.lo)} to ${hz(p.hi)} in ${ms(p.peak * p.len)}. It then sweeps back down to ${hz(p.lo * 1.24)}.`,
    ),
  mvPass: (p) =>
    eq(
      'Doppler shift',
      T`f(t)=\frac{343\cdot ${p.hz}}{343+${p.speed}\,x/r}`,
      T`x=${p.speed}(t-${fmt(p.len / 2)}),\quad r=\sqrt{x^2+${p.distance}^2}`,
      `The source passes ${p.distance} m away at ${p.speed} m/s. Its pitch crosses ${hz(p.hz)} as it passes the listener.`,
    ),
  mvLift: (p) =>
    eq(
      'Pitch and pulse rate',
      T`f(t)=${p.hz}\cdot ${p.ratio}^{u}`,
      T`r(t)=${ramp(p.start, p.finish)},\quad u=t/${p.len}`,
      `Over the first ${p.len} s, the pitch reaches ${hz(p.hz * p.ratio)} while the pulse rate moves from ${p.start} to ${p.finish} beats per second.`,
    ),
  mvRecall: (p) =>
    eq(
      'Bell partials',
      T`f_n=nf(t)[1+${fmt(p.stretch * 0.17)}(n-1)]`,
      T`f(t)=${ramp(fmt(p.hz * p.bend), p.hz)},\quad n=1,\ldots,8`,
      `The eight tones spread apart as their index increases. Here u runs from 0 to 1 over ${ms(p.len - p.tail)} before the release.`,
    ),
  mvBubbles: (p) =>
    eq(
      'Drop pitch',
      T`f(t)=c(t)[1-0.56D(t)]`,
      T`c(t)=${p.lo}\cdot ${p.ratio}^{t/${p.len}}\cdot R`,
      `Each trigger picks a log-uniform multiplier R from 0.56 to 1.61. As the decay signal D falls over ${ms(0.54 * p.size)}, the pitch rises toward the center frequency.`,
    ),
  mvHalo: (p) =>
    eq(
      'Resonance series',
      T`f_i=${p.root}\cdot ${p.ratio}^{i}`,
      T`g_i=\max(0,1-3|i/7-t/${p.len}|)`,
      'Eight resonators, indexed 0 to 7, start with these base frequencies. The moving gate excites each in turn before a small pitch sweep.',
    ),
  mvBrake: (p) =>
    eq(
      'Spin-down',
      T`f(t)=${ramp(p.hz, p.end)}(1+w)`,
      T`w=${p.drift}\sin\phi(t),\quad u=t/${p.len}`,
      'The carrier slows exponentially. The phase of the wobble oscillator advances at a rate that drops from 16 Hz to 1.2 Hz.',
    ),
  mvChop: (p) =>
    eq(
      'Pulse gate',
      T`r(t)=${ramp(p.from, p.to)}`,
      T`f_c(t)=${ramp(p.lo, p.hi)},\quad u=t/${p.len}`,
      `The pulse rate and filter center move together. Each pulse stays high for ${fmt(p.width * 100)}% of its cycle.`,
    ),
  mvBloom: (p) =>
    eq(
      'Chord tuning',
      T`f_i=${p.hz}\,r_i`,
      T`r_i\in\{1,${p.second},${p.third}\}`,
      `The three voices glide into this chord over ${ms(p.open * p.len)}. A separate formant sweep shapes their tone.`,
    ),
  mvTide: (p) =>
    eq(
      'Stereo motion',
      T`p(t)=${p.width}\sin(2\pi\,${p.roll}\,t/${p.len}-1.57)`,
      T`\tau=0.047\cdot ${p.len}=${fmt(0.047 * p.len)}\,\mathrm{s}`,
      'A sine wave pans two noise bands. The delayed copy swaps the left and right channels.',
    ),
  uiContact: (p) =>
    eq(
      'Key resonances',
      T`f_i=${p.hz}\,r_i`,
      T`r_i\in\{1,1.76,3.08\}`,
      `The first click mixes three sine tones. A quieter pair at ${hz(p.hz * 1.17)} and ${hz(p.hz * 2.53)} follows after ${ms(p.gap)}.`,
    ),
  uiBubble: (p) =>
    eq(
      'Pitch rise',
      T`f(t)=${ramp(p.start, p.apex)}`,
      T`u=t/${fmt(p.len * p.bend)},\quad 0\le u\le1`,
      `The pitch reaches ${hz(p.apex)} in ${ms(p.len * p.bend)}, then falls to ${hz(p.end)}. A second oscillator modulates its phase.`,
    ),
  uiWheel: (p) =>
    eq(
      'Tick rate',
      T`r(t)=${ramp(p.from, p.to)}`,
      over(p.len),
      `The interval between clicks is approximately 1/r seconds. Each click gets a new pitch between ${hz(p.hz * 0.91)} and ${hz(p.hz * 1.1)}.`,
    ),
  uiFelt: (p) =>
    eq(
      'Brush filters',
      T`f_1(t)=${ramp(p.low, p.high)}`,
      T`f_2=1.47f_1,\quad u=t/${p.len}`,
      `Two filters follow the same sweep through pink noise. A 305 Hz tap arrives at ${ms(p.len * 0.81)}.`,
    ),
  uiCadence: (p) =>
    eq(
      'Chime pitches',
      midiRatio(p.root),
      T`n\in\{0,${p.middle},${p.last}\}`,
      `These semitone offsets form a three-note phrase. The second note starts at ${ms(p.gap)} and the last at ${ms(p.gap * (1 + p.swing))}.`,
    ),
  uiMallet: (p) =>
    eq(
      'Second strike',
      T`f_2=${p.hz}\cdot 2^{${p.step}/12}`,
      T`r_i\in\{1,${p.shell},${fmt(p.shell * 1.62)}\}`,
      `The second strike lands after ${ms(p.gap)}. Each strike excites three modes at its own pitch times the ratios shown.`,
    ),
  uiCrystal: (p) =>
    eq(
      'Stereo detuning',
      T`f_i^{\pm}=${p.hz}\,r_i\pm ${fmt(p.drift / 2)}`,
      T`r_i\in\{1,${p.ratio},${fmt(p.ratio + 1.42)},5.72\}`,
      'Each side gets four partials. Opposite frequency offsets make the two sides drift in and out of phase.',
    ),
  uiBloom: (p) =>
    eq(
      'Chord intervals',
      midiRatio(p.root),
      T`n\in\{0,${p.third},${p.fifth},${p.top}\}`,
      `Each pitch starts ${ms(p.gap)} after the previous one. The offsets are in semitones from ${hz(p.root)}.`,
    ),
  uiPacket: (p) =>
    eq(
      'Eight-step pitch sequence',
      T`f_i=${p.hz}\cdot 2^{${p.span}n_i/12}`,
      T`i=(N+${p.offset})\bmod 8`,
      'N counts clock pulses. Index i selects a semitone offset from [0, 7, 3, 12, 0, 14, 10, 5]. The span scales that offset.',
    ),
  uiFray: (p) =>
    eq(
      'Sample and hold',
      T`r(t)=${ramp(p.decim, p.end)}`,
      over(p.len),
      `The latch samples a changing tone at r Hz and holds the last value between pulses. A separate ${hz(p.clock)} clock sets the pitch changes.`,
    ),
  mtGlass: (p) =>
    eq(
      'Split resonance',
      T`f_2=f_1+${p.split}`,
      T`f_1=${p.hz}\,\mathrm{Hz},\quad f_2=${fmt(p.hz + p.split)}\,\mathrm{Hz}`,
      `The first two of five partials beat against each other ${p.split} times per second. The other three fade faster.`,
    ),
  mtPlate: (p) =>
    eq(
      'Modal decay',
      T`T_i=\frac{${p.life}}{1+0.19i}`,
      T`i=0,\ldots,7`,
      `Each metal mode decays faster than the one before. The first lasts ${ms(p.life)} and the eighth lasts about ${Math.round((1000 * p.life) / 2.33)} ms.`,
    ),
  mtWood: (p) =>
    eq(
      'Rebound pitch',
      T`f_i=${p.hz}(1+0.042i)`,
      T`i\in\{0,1\},\quad \tau=${p.gap}\,\mathrm{s}`,
      `A second knock lands ${ms(p.gap)} later and 4.2% higher. Each knock has three modes at 1, 2.68 and 4.64 times its base frequency.`,
    ),
  mtDroplet: (p) =>
    eq(
      'Returning droplets',
      T`A_i=${p.returnLevel}^{i}`,
      T`\tau_i=${p.gap}\cdot[0,1,2.44]_i`,
      'For drops 0, 1 and 2, the multiplier A sets the level and the delay sets the start time in seconds. Each pitch bends upward.',
    ),
  mtGust: (p) =>
    eq(
      'Moving wind filter',
      T`f_c=${p.hz}[1+(${p.sweep}-1)A]D`,
      T`f_2=2.17f_c`,
      'A is the gust envelope and D is a slow noise signal centered on 1. The two filter bands follow the same gust.',
    ),
  mtRain: (p) =>
    eq(
      'Rain resonators',
      T`f_k=${p.hz}\,r_kD(t)`,
      T`r_k\in\{1,1.32,1.91,2.77\}`,
      `Each of four bands rings for ${ms(p.ring)} per strike. D is stepped noise centered on 1 with amplitude 0.28.`,
    ),
  mtStone: (p) =>
    eq(
      'Rebound amplitude',
      T`A_i=${p.roll}^{i}`,
      T`i=0,\ldots,6`,
      `Each of seven bounces keeps ${fmt(100 * p.roll)}% of the previous envelope peak. The first gap is ${ms(p.gap)} and the gaps shorten.`,
    ),
  mtIce: (p) =>
    eq(
      'Ice partials',
      T`T_i=\frac{${p.life}}{1+0.45i}`,
      T`A_i=\frac{0.6}{1+0.5i}`,
      'The five partials start 7 ms apart. As the index increases from 0 to 4, each envelope has a shorter decay and a lower peak.',
    ),
  mtFiber: (p) =>
    eq(
      'Fabric noise bands',
      T`f_1=${p.hz}\,(1+0.4N)`,
      T`f_2=0.31f_1`,
      'N is a smoothly interpolated 8 Hz noise signal. The high band filters white noise and the lower band filters pink noise.',
    ),
  mtMass: (p) =>
    eq(
      'Impact pitch',
      T`f(t)=${ramp(fmt(2.73 * p.hz), p.hz)}`,
      T`u=t/${fmt(p.rise * 2.5)},\quad 0\le u\le1`,
      `The first pitch drop takes ${ms(p.rise * 2.5)}. The pitch then sinks toward ${hz(p.hz * 0.79)} under filtered brown noise.`,
    ),
  mtPot: (p) =>
    eq(
      'Ceramic modes',
      T`f_i=${p.hz}\,r_i`,
      T`r_i\in\{2.19,3.18,4.07,6.53\}`,
      `The cavity rings at ${hz(p.hz)}. The shell adds four higher modes, each with a different decay time.`,
    ),
  mtGrains: (p) =>
    eq(
      'Grain motion',
      T`f_c(t)=${p.hz}\,[1+M_i(t)]`,
      T`M_i=0.59+0.41\sin(2\pi\,${p.rate}\,t+0.11i)`,
      'The same oscillator moves the filter and changes the level of the grains. The channels use indices 0 and 1.',
    ),
  mtRubber: (p) =>
    eq(
      'Rubber slip',
      T`f(t)=A(t)[1+0.18N(t)]`,
      T`A:\quad ${p.hz}\to ${fmt(p.hz * p.bend)}\to ${fmt(p.hz * 0.75)}\;\mathrm{Hz}`,
      `A is the pitch envelope. Interpolated noise N at ${hz(p.skip)} makes the squeak slip around that curve.`,
    ),
  keyTine: (p) =>
    eq(
      'Phase modulation',
      T`s(t)=\sin\!\big(\theta+I(t)\sin(${p.motion}\theta)\big)`,
      T`I(t)=${p.color}\cdot 0.01^{\min(t/${fmt(p.life * 0.54)},1)}`,
      `The main oscillator runs at ${hz(p.freq)}. Its phase θ is 2πft. As the modulation depth I fades, the bright attack softens. A quieter tone at 2.001 times the pitch rings alongside it.`,
    ),
  keyString: (p) =>
    eq(
      'String delay',
      T`\tau=\frac{1}{f}\approx ${fmt(1000 / p.freq)}\,\mathrm{ms}`,
      T`T_{60}=1.4\cdot ${p.life}\,\mathrm{s}`,
      `A noise burst enters a feedback delay. The delay sets the pitch to ${hz(p.freq)} and the decay time sets how long the string rings.`,
    ),
  keyBell: (p) =>
    eq(
      'Bell frequencies',
      T`f_i=f\,r_i`,
      T`r_i\in\{1,${p.color},${p.motion}\}`,
      `Three oscillators ring at ${hz(p.freq)}, ${hz(p.freq * p.color)} and ${hz(p.freq * p.motion)}. The third has its own decay.`,
    ),
  keyBar: (p) =>
    eq(
      'Mallet overtone',
      T`s_2=0.61\,A(t)\sin(${p.color}\theta)`,
      T`A(t)=10^{-4\min(t/${p.motion},1)}`,
      `The overtone sits at ${hz(p.freq * p.color)}. Its level falls by 80 dB in ${ms(p.motion)}. Here θ is the phase of the fundamental, 2πft.`,
    ),
  keySub: (p) =>
    eq(
      'Bass saturation',
      T`s=\tanh\!\big(${p.color}\sin(\theta+I\sin\theta)\big)`,
      T`I=${ramp(p.motion, 0.09)},\quad u=\min(t/0.32,1)`,
      `The carrier and modulator share the same phase θ = 2πft at ${hz(p.freq)}. The tanh curve rounds the peaks before a second harmonic is added.`,
    ),
  keyPulse: (p) =>
    eq(
      'Low-pass cutoff',
      T`f_c(t)=f\,${ramp(p.motion, 1.5)}`,
      over(0.56 * p.life),
      `The cutoff falls from ${hz(p.freq * p.motion)} to ${hz(p.freq * 1.5)}. It filters a pulse and a detuned sawtooth.`,
    ),
  keySaw: (p) =>
    eq(
      'Unison detuning',
      T`f_{\pm}=f(1\pm ${p.color})`,
      T`f\approx ${fmt(p.freq)}\,\mathrm{Hz}`,
      `Two saws at ${hz(p.freq * (1 - p.color))} and ${hz(p.freq * (1 + p.color))} flank the center saw. Their phase differences make the tone pulse.`,
    ),
  keyChip: (p) =>
    eq(
      'Pulse width',
      T`T_{\mathrm{on}}=\frac{${p.color}}{f}`,
      T`f_{\triangle}=2f\approx ${fmt(p.freq * 2)}\,\mathrm{Hz}`,
      `The pulse stays high for ${fmt(100 * p.color)}% of each cycle. A triangle wave one octave above it adds the second voice.`,
    ),
  keyChoir: (p) =>
    eq(
      'Vocal vibrato',
      T`f(t)=f_0[1+0.0038\sin(2\pi\,5.2t)]`,
      T`F_1=${p.color}\,\mathrm{Hz},\quad F_2=${p.motion}\,\mathrm{Hz}`,
      `The pitch oscillates around ${hz(p.freq)}. Two fixed resonances shape the vowel as the pitch moves.`,
    ),
  keyPipe: (p) =>
    eq(
      'Flute vibrato',
      T`f(t)=f_0[1+0.004\sin(2\pi\,${p.motion}\,t)]`,
      T`f_0\approx ${fmt(p.freq)}\,\mathrm{Hz}`,
      `The pitch swings by 0.4% at ${hz(p.motion)}. A harmonic follows at twice the instantaneous frequency.`,
    ),
  keyReed: (p) =>
    eq(
      'Reed vibrato',
      T`f(t)=f_0[1+0.0031\sin(2\pi\,4.94t)]`,
      T`f_c=${p.motion}\,f_0`,
      `Both voices share a slight pitch oscillation. Only the pulse passes through the low-pass filter at ${hz(p.freq * p.motion)}.`,
    ),
  keyBrass: (p) =>
    eq(
      'Pitch attack',
      T`f(t)=f_0\cdot0.972^{1-u}`,
      over(0.082),
      `The saw and triangle waves start 2.8% flat and reach ${hz(p.freq)} after 82 ms.`,
    ),
  keyOrgan: (p) =>
    eq(
      'Organ harmonics',
      T`s(t)=\sum_{n=1}^{4}a_n\sin(n\theta)`,
      T`a=[1,${p.color},${p.motion},${fmt(p.color * p.motion)}]`,
      `With θ = 2πft and f = ${hz(p.freq)}, four sine tones form the organ voice. A 5.8 Hz tremolo modulates the sum.`,
    ),
  keyBowed: (p) =>
    eq(
      'Bowed vibrato',
      T`f(t)=f_0[1+0.0042\sin(2\pi\,${p.motion}\,t)]`,
      T`r_i\in\{1,1.0025,0.998\}`,
      `Three detuned saws follow the vibrato at ${hz(p.motion)}. Each frequency is f(t) times its ratio.`,
    ),
  keyCloud: (p) =>
    eq(
      'Pad cutoff',
      T`f_c=f[3+${p.color}\max(0,\sin\theta)]`,
      T`\theta=2\pi\cdot 0.44t/${p.life}`,
      `Four saws pass through the same filter. Its cutoff opens from ${hz(p.freq * 3)} to ${hz(p.freq * (3 + p.color))} during the note.`,
    ),
  keyOrbit: (p) =>
    eq(
      'Nested phase modulation',
      T`s=\sin[\theta+I(t)\sin(${p.color}\theta+\psi)]`,
      T`\psi=0.51\sin(\theta/2)`,
      `Here θ = 2πft. A half-frequency sine shifts the inner oscillator. The modulation depth I falls exponentially from ${p.motion} to ${fmt(0.07 * p.motion)} over ${p.life} s.`,
    ),
};

export function equation(item) {
  const { patch, params, type, bpm } = item;
  if (type === 'rhythm' && Object.hasOwn(sw, patch)) {
    const swing = sw[patch];
    return eq(
      'Step timing',
      T`t_j=\frac{60}{${bpm}}\left(\frac{j}{4}${swing ? T`+${swing}(j\bmod 2)` : ''}\right)`,
      T`A_j=\frac{v_j}{9}\,g,\quad j=0,\ldots,15`,
      `Within a bar, each sixteenth lasts ${ms(15 / bpm)}. ${swing ? 'Odd steps start ' + ms((swing * 60) / bpm) + ' late.' : 'All steps are evenly spaced.'} Velocity v sets the level. The gain g is 0.8 for kick, 0.43 for snare and 0.19 for hats.`,
    );
  }
  const result = voices[patch]?.(params);
  if (!result) throw Error('Missing equation for ' + item.id);
  if (type === 'note') {
    return eq(
      'Equal temperament',
      T`f_n=440\cdot2^{(n-69)/12}`,
      T`f_{${item.midi}}\approx ${fmt(params.freq)}\,\mathrm{Hz}`,
      `MIDI note ${item.midi} sets the base pitch of ${item.name}. The modulator runs at ${hz(params.motion * params.freq)}. Raising the MIDI number by twelve doubles both frequencies.`,
    );
  }
  return result;
}

export function excerpt(item, file) {
  const name = '\\' + item.patch;
  let from, to;
  if (item.type === 'rhythm') {
    from = file.indexOf('rhythm.(' + name + ',');
    to = file.indexOf(']);', from) + 3;
    return (
      file.slice(file.indexOf('rhythm ='), file.indexOf('rhythm.(')).trim() +
      '\n\n' +
      file.slice(from, to)
    );
  }
  if (item.type === 'instrument' || item.type === 'note') {
    from = file.indexOf('bank.(' + name + ',');
    to = file.indexOf('},[', from);
    const fn = file.slice(file.indexOf('{', from), to + 1);
    const values = ['freq', 'color', 'motion', 'life']
      .map((k) => item.params[k])
      .join(', ');
    return fn + '.value(' + values + ');';
  }
  from = file.indexOf('defs.(SynthDef(' + name + ',');
  to = file.indexOf('}));', from) + 4;
  if (from < 0 || to <= from) throw Error('Missing definition ' + name);
  const helper =
    item.group === 'Materials' && !item.patch.startsWith('fx')
      ? file.slice(file.indexOf('var finish'), file.indexOf('defs.(')).trim() +
        '\n\n'
      : '';
  const preset = file
    .split('\n')
    .find((line) => line.includes('"' + item.id + '"'));
  return helper + file.slice(from, to) + '\n\n' + preset;
}
