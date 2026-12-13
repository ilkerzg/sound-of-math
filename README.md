# Sound of Math

[Diffraction](media/preview.mp4) is a 40.5-second piece written in SuperCollider. The [score](audio/score.scd) sets the notes and timing. The [synths](audio/instruments.scd) generate every sound from oscillators and noise.

[![Diffraction, opening frame showing pitch and the nine audio traces](media/cover.jpg)](media/preview.mp4)

At 17.5 seconds, the lead starts to sound like a voice. Compare [glass](media/glass.mp3), [the blend](media/hybrid.mp3) and [the vowel](media/vowel.mp3). The notes stay the same. Only the `mouth` parameter changes.

[Full track](media/full.mp3) / [Equations by timestamp](docs/equations.md) / [How the animation works](docs/film.md)

## Sound library

[All 317 sounds by category](#all-sounds) / [20 new effects](https://soundofmath.vercel.app/?q=props) / [36 Foley effects](https://soundofmath.vercel.app/?q=foley) / [10 revised sounds](https://soundofmath.vercel.app/?q=revised)

[Play the library](https://soundofmath.vercel.app) or download the [WAV files](site/public/sounds). The [catalog](site/public/catalog.json) contains 236 sound effects, 64 instrument presets, 12 chromatic notes and 5 drum patterns. Each entry lists the synthesis parameters and source file.

To run the site locally, use Node.js 22 and npm.

```sh
cd site
npm ci
npm run dev -- --hostname 127.0.0.1 --port 3421
```

Visit [localhost:3421](http://127.0.0.1:3421). The [library guide](docs/library.md) covers individual renders, HTTP search and MCP.

For an offline player, open [index.html](index.html) from a local copy. It includes the film and a selection of sounds.

## Render the score

Open [Diffraction.scd](Diffraction.scd) in [SuperCollider](https://supercollider.github.io/downloads) and evaluate the file. It writes `build/full.wav` at 48 kHz, 24-bit stereo.

From the repository root, the same render takes one command with Python 3.9+.

```sh
python3 tools/render.py full
```

Set `SCLANG` to the executable path if Python cannot find it. Use `--force` to replace a render or `--mp3` to encode a copy with FFmpeg.

## Edit a drum pattern

The kick in [Broken](media/broken.mp3) comes from this row in [presets.scd](audio/presets.scd).

```supercollider
[9,0,0,0, 0,0,7,0, 0,0,0,8, 0,0,0,0]
```

Each position is a sixteenth note. Zero is a rest. Move the 8 one step to the right, then run `python3 tools/render.py broken --force` to hear it land on beat four.

## License

[CC0 1.0 Universal](LICENSE) covers the original code, patches, recordings, score, film, artwork and documentation in this repository. You can reuse the techniques, modify the files and release commercial work without asking permission or giving credit.

Third-party tools and dependencies retain their own licenses. [SuperCollider](https://doc.sccode.org/Other/Licensing.html) is installed separately under GPL-3.0-or-later.

## All sounds

Each name links to the 24-bit stereo WAV. [Browse by sound and equation](https://soundofmath.vercel.app).

<details>
<summary>Foley SFX (36)</summary>

**Bounces**

- [Ping Pong Bounce](site/public/sounds/foley-ping-pong.wav) (1.88 s)
- [Basketball Bounce](site/public/sounds/foley-basketball.wav) (3.04 s)

**Tabletop**

- [Rolling Dice](site/public/sounds/foley-dice.wav) (1.28 s)
- [Pool Break](site/public/sounds/foley-pool-break.wav) (2.21 s)
- [Spinning Coin](site/public/sounds/foley-coin-spin.wav) (2.44 s)

**Bells**

- [Desk Bell](site/public/sounds/foley-counter-bell.wav) (2.69 s)
- [Doorbell](site/public/sounds/foley-doorbell.wav) (3.15 s)

**Telephones**

- [Rotary Phone Ring](site/public/sounds/foley-telephone.wav) (3.51 s)
- [Busy Signal](site/public/sounds/foley-busy-line.wav) (2.74 s)
- [Telephone Keypad](site/public/sounds/foley-keypad.wav) (2.09 s)

**Clockwork**

- [Clock Tick Tock](site/public/sounds/foley-clock.wav) (3.27 s)
- [Typewriter Return](site/public/sounds/foley-typewriter.wav) (3.07 s)
- [Cuckoo Clock](site/public/sounds/foley-cuckoo-clock.wav) (2.32 s)

**Cameras**

- [SLR Shutter](site/public/sounds/foley-shutter.wav) (0.43 s)

**Outdoors**

- [Night Crickets](site/public/sounds/foley-crickets.wav) (4.15 s)
- [Campfire](site/public/sounds/foley-campfire.wav) (4.33 s)
- [Rolling Thunder](site/public/sounds/foley-thunder.wav) (4.42 s)

**Liquids**

- [Pour Into Glass](site/public/sounds/foley-glass-fill.wav) (3.09 s)

**Film gear**

- [Clapperboard](site/public/sounds/foley-clapperboard.wav) (0.83 s)
- [16 mm Projector](site/public/sounds/foley-film-projector.wav) (3.54 s)
- [Flash Recharge](site/public/sounds/foley-flash-recycle.wav) (1.69 s)
- [VHS Tape Eject](site/public/sounds/foley-vhs-eject.wav) (1.61 s)

**Kitchen**

- [Spoon Stirring Tea](site/public/sounds/foley-teacup-stir.wav) (2.94 s)
- [Kettle Whistle](site/public/sounds/foley-kettle-whistle.wav) (3.48 s)
- [Toaster Spring](site/public/sounds/foley-toaster-pop.wav) (0.64 s)
- [Microwave Done](site/public/sounds/foley-microwave-done.wav) (1.91 s)

**Street**

- [Bicycle Bell](site/public/sounds/foley-bicycle-bell.wav) (2.03 s)
- [Bicycle Freewheel](site/public/sounds/foley-freewheel.wav) (3.37 s)
- [Parking Sensor](site/public/sounds/foley-parking-sensor.wav) (3.26 s)
- [Passing Train Horn](site/public/sounds/foley-train-horn.wav) (4.35 s)

**Sports**

- [Referee Whistle](site/public/sounds/foley-referee-whistle.wav) (1.38 s)

**Toys**

- [Wind-up Toy](site/public/sounds/foley-windup-toy.wav) (3.66 s)

**Office**

- [Dot Matrix Printer](site/public/sounds/foley-dot-matrix.wav) (3.04 s)
- [Scissors Snipping](site/public/sounds/foley-scissors.wav) (1.43 s)
- [Tape Measure Retract](site/public/sounds/foley-tape-measure.wav) (1.11 s)
- [Stapler](site/public/sounds/foley-stapler.wav) (0.50 s)

</details>

<details>
<summary>Motion SFX (70)</summary>

**Air sweeps**

- [Paper Swipe](site/public/sounds/motion-paper-swipe.wav) (0.26 s)
- [Silk Unfurl](site/public/sounds/motion-silk-unfurl.wav) (1.22 s)
- [Subway Draft](site/public/sounds/motion-subway-draft.wav) (2.49 s)
- [Hollow Reed](site/public/sounds/motion-hollow-reed.wav) (0.98 s)
- [Quick Turn](site/public/sounds/motion-quick-turn.wav) (0.48 s)
- [Window Seal](site/public/sounds/motion-window-seal.wav) (0.81 s)
- [Night Fog](site/public/sounds/motion-night-fog.wav) (3.65 s)

**Passing tones**

- [Wire Flyby](site/public/sounds/motion-wire-flyby.wav) (0.61 s)
- [Blue Tram](site/public/sounds/motion-blue-tram.wav) (3.77 s)
- [Fast Ferry](site/public/sounds/motion-fast-ferry.wav) (2.69 s)
- [Chrome Wheel](site/public/sounds/motion-chrome-wheel.wav) (1.33 s)
- [Arc Light](site/public/sounds/motion-arc-light.wav) (0.86 s)
- [Cable Car](site/public/sounds/motion-cable-car.wav) (4.23 s)
- [Pinwheel](site/public/sounds/motion-pinwheel.wav) (1.72 s)

**Clock risers**

- [Trace Climb](site/public/sounds/motion-trace-climb.wav) (2.50 s)
- [Latch](site/public/sounds/motion-latch.wav) (0.58 s)
- [Balloon Lift](site/public/sounds/motion-balloon-lift.wav) (3.62 s)
- [Switchback](site/public/sounds/motion-switchback.wav) (1.49 s)
- [Rail Voltage](site/public/sounds/motion-rail-voltage.wav) (2.22 s)
- [Ice Ladder](site/public/sounds/motion-ice-ladder.wav) (1.82 s)
- [Long Ascent](site/public/sounds/motion-long-ascent.wav) (4.30 s)

**Reverse bells**

- [Bowed Glass](site/public/sounds/motion-bowed-glass.wav) (2.49 s)
- [Rim Rewind](site/public/sounds/motion-rim-rewind.wav) (0.51 s)
- [Cathedral Draw](site/public/sounds/motion-cathedral-draw.wav) (4.12 s)
- [Copper Tension](site/public/sounds/motion-copper-tension.wav) (1.60 s)
- [Silver Thread](site/public/sounds/motion-silver-thread.wav) (1.25 s)
- [Mirror Dust](site/public/sounds/motion-mirror-dust.wav) (3.06 s)
- [Piano Ghost](site/public/sounds/motion-piano-ghost.wav) (1.89 s)

**Liquid motion**

- [Waterline](site/public/sounds/motion-waterline.wav) (1.48 s)
- [Aquarium](site/public/sounds/motion-aquarium.wav) (3.62 s)
- [Sinkhole](site/public/sounds/motion-sinkhole.wav) (2.22 s)
- [Thaw](site/public/sounds/motion-thaw.wav) (1.03 s)
- [Geyser](site/public/sounds/motion-geyser.wav) (2.96 s)
- [Two Drops](site/public/sounds/motion-two-drops.wav) (0.63 s)

**Liquids**

- [Soda Pop](site/public/sounds/motion-soda-pop.wav) (2.13 s)

**Resonant trails**

- [Sea Glass](site/public/sounds/motion-sea-glass.wav) (3.54 s)
- [Keychain](site/public/sounds/motion-keychain.wav) (0.67 s)
- [Sleet](site/public/sounds/motion-sleet.wav) (1.98 s)
- [Porcelain Rain](site/public/sounds/motion-porcelain-rain.wav) (2.50 s)
- [Railings](site/public/sounds/motion-railings.wav) (1.41 s)
- [Icicle Harp](site/public/sounds/motion-icicle-harp.wav) (4.17 s)
- [Ghost Flute](site/public/sounds/motion-ghost-flute.wav) (3.00 s)

**Spin downs**

- [Tape Stop](site/public/sounds/motion-tape-stop.wav) (0.73 s)
- [Stairwell](site/public/sounds/motion-stairwell.wav) (3.76 s)
- [Zinc Slide](site/public/sounds/motion-zinc-slide.wav) (0.46 s)
- [Lost Signal](site/public/sounds/motion-lost-signal.wav) (2.85 s)
- [Rubber Release](site/public/sounds/motion-rubber-release.wav) (0.92 s)
- [Ocean Floor](site/public/sounds/motion-ocean-floor.wav) (4.21 s)
- [Turnstile](site/public/sounds/motion-turnstile.wav) (1.37 s)

**Gated sweeps**

- [Slatted Light](site/public/sounds/motion-slatted-light.wav) (1.91 s)
- [Frame Skips](site/public/sounds/motion-frame-skips.wav) (0.73 s)
- [Airlock](site/public/sounds/motion-airlock.wav) (2.24 s)
- [Rotor Surge](site/public/sounds/motion-rotor-surge.wav) (3.35 s)
- [Grid Wipe](site/public/sounds/motion-grid-wipe.wav) (1.26 s)
- [Fan Blades](site/public/sounds/motion-fan-blades.wav) (2.89 s)

**Fasteners**

- [Zip Pull](site/public/sounds/motion-zip-pull.wav) (0.74 s)

**Chord swells**

- [Open Sky](site/public/sounds/motion-open-sky.wav) (4.24 s)
- [Lens Focus](site/public/sounds/motion-lens-focus.wav) (1.36 s)
- [Underpass](site/public/sounds/motion-underpass.wav) (3.58 s)
- [Polar Light](site/public/sounds/motion-polar-light.wav) (2.81 s)
- [Harmonic Door](site/public/sounds/motion-harmonic-door.wav) (1.97 s)
- [Color Bleed](site/public/sounds/motion-color-bleed.wav) (3.88 s)
- [Iris Snap](site/public/sounds/motion-iris-snap.wav) (0.83 s)

**Double washes**

- [Shoreline](site/public/sounds/motion-shoreline.wav) (4.43 s)
- [Canvas Flip](site/public/sounds/motion-canvas-flip.wav) (0.71 s)
- [Deep Current](site/public/sounds/motion-deep-current.wav) (3.65 s)
- [Double Take](site/public/sounds/motion-double-take.wav) (1.06 s)
- [Sandstorm](site/public/sounds/motion-sandstorm.wav) (2.65 s)
- [Passing Cloud](site/public/sounds/motion-passing-cloud.wav) (2.12 s)
- [Wind Pocket](site/public/sounds/motion-wind-pocket.wav) (1.56 s)

</details>

<details>
<summary>Interface SFX (65)</summary>

**Key clicks**

- [Slate Key](site/public/sounds/ui-slate-key.wav) (0.17 s)
- [Camera Latch](site/public/sounds/ui-camera-latch.wav) (0.33 s)
- [Micro Switch](site/public/sounds/ui-micro-switch.wav) (0.09 s)
- [Ivory Button](site/public/sounds/ui-ivory-button.wav) (0.22 s)
- [Space Bar](site/public/sounds/ui-space-bar.wav) (0.26 s)
- [Pen Detent](site/public/sounds/ui-pen-detent.wav) (0.24 s)
- [Silent Cap](site/public/sounds/ui-silent-cap.wav) (0.11 s)

**Soft pops**

- [Bubble Open](site/public/sounds/ui-bubble-open.wav) (0.18 s)
- [Bubble Close](site/public/sounds/ui-bubble-close.wav) (0.24 s)
- [Rubber Band](site/public/sounds/ui-rubber-band.wav) (0.31 s)
- [Droplet](site/public/sounds/ui-droplet.wav) (0.15 s)
- [Thumb Press](site/public/sounds/ui-thumb-press.wav) (0.13 s)
- [Toast Up](site/public/sounds/ui-toast-up.wav) (0.38 s)
- [Dock Snap](site/public/sounds/ui-dock-snap.wav) (0.21 s)

**Detents**

- [Slow Scroll](site/public/sounds/ui-slow-scroll.wav) (1.07 s)
- [Fast Scroll](site/public/sounds/ui-fast-scroll.wav) (0.65 s)
- [Focus Ring](site/public/sounds/ui-focus-ring.wav) (0.49 s)
- [Step Dial](site/public/sounds/ui-step-dial.wav) (0.55 s)
- [Reel Wind](site/public/sounds/ui-reel-wind.wav) (1.12 s)
- [Steel Slider](site/public/sounds/ui-steel-slider.wav) (0.31 s)

**Surface gestures**

- [Page Over](site/public/sounds/ui-page-over.wav) (0.42 s)
- [Page Back](site/public/sounds/ui-page-back.wav) (0.48 s)
- [Tab Snap](site/public/sounds/ui-tab-snap.wav) (0.19 s)
- [Felt Drag](site/public/sounds/ui-felt-drag.wav) (0.73 s)
- [Pencil Flick](site/public/sounds/ui-pencil-flick.wav) (0.30 s)
- [Shade Pull](site/public/sounds/ui-shade-pull.wav) (0.91 s)

**Confirmation**

- [Saved](site/public/sounds/ui-saved.wav) (0.68 s)
- [Sent](site/public/sounds/ui-sent.wav) (0.46 s)
- [Cancel](site/public/sounds/ui-cancel.wav) (0.48 s)
- [Retry](site/public/sounds/ui-retry.wav) (0.72 s)
- [Bookmark](site/public/sounds/ui-bookmark.wav) (0.95 s)
- [Paired](site/public/sounds/ui-paired.wav) (1.05 s)
- [Badge](site/public/sounds/ui-badge.wav) (1.24 s)

**Wood tones**

- [Walnut](site/public/sounds/ui-walnut.wav) (0.69 s)
- [Bamboo](site/public/sounds/ui-bamboo.wav) (0.40 s)
- [Hollow Log](site/public/sounds/ui-hollow-log.wav) (0.94 s)
- [Pinboard](site/public/sounds/ui-pinboard.wav) (0.39 s)
- [Cork Stop](site/public/sounds/ui-cork-stop.wav) (0.33 s)

**Water**

- [Rain Drops](site/public/sounds/ui-rain-drops.wav) (1.29 s)

**Glass bells**

- [Clear Bell](site/public/sounds/ui-clear-bell.wav) (1.49 s)
- [Sun Dot](site/public/sounds/ui-sun-dot.wav) (0.56 s)
- [Temple Bowl](site/public/sounds/ui-temple-bowl.wav) (2.89 s)
- [Mercury](site/public/sounds/ui-mercury.wav) (1.76 s)
- [Glaze](site/public/sounds/ui-glaze.wav) (0.92 s)
- [Moon Dial](site/public/sounds/ui-moon-dial.wav) (2.21 s)

**Startup chords**

- [Dawn Boot](site/public/sounds/ui-dawn-boot.wav) (2.58 s)
- [Cloud Login](site/public/sounds/ui-cloud-login.wav) (1.79 s)
- [Deep Sleep](site/public/sounds/ui-deep-sleep.wav) (3.07 s)
- [Night Unlock](site/public/sounds/ui-night-unlock.wav) (3.27 s)
- [Quick Wake](site/public/sounds/ui-quick-wake.wav) (1.05 s)
- [Orbit Resume](site/public/sounds/ui-orbit-resume.wav) (2.84 s)
- [Home Screen](site/public/sounds/ui-home-screen.wav) (1.60 s)

**Data tones**

- [Packet In](site/public/sounds/ui-packet-in.wav) (0.59 s)
- [Packet Out](site/public/sounds/ui-packet-out.wav) (0.50 s)
- [Cache Pulse](site/public/sounds/ui-cache-pulse.wav) (0.36 s)
- [Checksum](site/public/sounds/ui-checksum.wav) (0.72 s)
- [Stream Open](site/public/sounds/ui-stream-open.wav) (1.21 s)
- [Beacon](site/public/sounds/ui-beacon.wav) (1.11 s)

**Digital glitches**

- [Buffer Skip](site/public/sounds/ui-buffer-skip.wav) (0.52 s)
- [Bit Shower](site/public/sounds/ui-bit-shower.wav) (0.72 s)
- [Failed Sync](site/public/sounds/ui-failed-sync.wav) (0.62 s)
- [Code Fold](site/public/sounds/ui-code-fold.wav) (0.35 s)
- [Scanline](site/public/sounds/ui-scanline.wav) (1.12 s)
- [Pixel Tear](site/public/sounds/ui-pixel-tear.wav) (0.25 s)
- [Link Fragment](site/public/sounds/ui-link-fragment.wav) (0.89 s)

</details>

<details>
<summary>Material SFX (65)</summary>

**Glass**

- [Wine Glass Rim](site/public/sounds/material-wine-rim.wav) (2.51 s)
- [Glass Bead](site/public/sounds/material-glass-bead.wav) (0.27 s)
- [Cut Crystal](site/public/sounds/material-cut-crystal.wav) (3.55 s)
- [Thick Windowpane](site/public/sounds/material-thick-pane.wav) (0.58 s)
- [Sugar Glass](site/public/sounds/material-sugar-glass.wav) (0.73 s)

**Metal**

- [Bronze Basin](site/public/sounds/material-bronze-basin.wav) (3.45 s)
- [Coin Flick](site/public/sounds/material-coin-flip.wav) (0.96 s)
- [Flexing Steel Sheet](site/public/sounds/material-steel-sheet.wav) (1.50 s)
- [Brass Pin](site/public/sounds/material-brass-pin.wav) (1.18 s)
- [Copper Lid](site/public/sounds/material-copper-lid.wav) (0.85 s)

**Wood**

- [Oak Door Knock](site/public/sounds/material-oak-door.wav) (1.27 s)
- [Balsa Snap](site/public/sounds/material-balsa-snap.wav) (0.37 s)
- [Bamboo Tap](site/public/sounds/material-bamboo-tap.wav) (0.40 s)
- [Walnut Block](site/public/sounds/material-walnut-block.wav) (0.38 s)
- [Loose Floorboard](site/public/sounds/material-loose-plank.wav) (1.45 s)

**Water**

- [Cave Drip](site/public/sounds/material-cave-drop.wav) (1.54 s)
- [Dew Bead](site/public/sounds/material-dew.wav) (0.24 s)
- [Submerged Bubbles](site/public/sounds/material-underwater.wav) (0.81 s)
- [Sink Drop](site/public/sounds/material-sink-drop.wav) (0.70 s)
- [Pool Plunk](site/public/sounds/material-pool-plunk.wav) (0.41 s)

**Wind**

- [Canyon Wind](site/public/sounds/material-canyon-wind.wav) (3.58 s)
- [Window Whistle](site/public/sounds/material-window-whistle.wav) (2.56 s)
- [Alpine Gust](site/public/sounds/material-alpine-gust.wav) (2.91 s)
- [Grass Breeze](site/public/sounds/material-breeze.wav) (1.76 s)
- [Bottle Breath](site/public/sounds/material-bottle-breath.wav) (0.91 s)

**Rain**

- [Rain on Canvas](site/public/sounds/material-tent-rain.wav) (3.79 s)
- [Tin Roof Drips](site/public/sounds/material-roof-drip.wav) (2.65 s)
- [Heavy Hail](site/public/sounds/material-heavy-hail.wav) (3.06 s)
- [Window Mist](site/public/sounds/material-window-mist.wav) (3.60 s)
- [Broad Leaf Shower](site/public/sounds/material-broad-leaf.wav) (1.76 s)

**Stone**

- [Granite Skip](site/public/sounds/material-granite.wav) (1.24 s)
- [Loose Scree](site/public/sounds/material-scree.wav) (0.36 s)
- [Paving Stone](site/public/sounds/material-paver.wav) (0.46 s)
- [Marble Chip](site/public/sounds/material-marble-chip.wav) (0.78 s)
- [Cobbles Downhill](site/public/sounds/material-cobble.wav) (2.35 s)

**Ice**

- [Ice Floe Split](site/public/sounds/material-ice-floe.wav) (3.32 s)
- [Falling Icicle](site/public/sounds/material-icicle.wav) (0.65 s)
- [Frost Creep](site/public/sounds/material-frost.wav) (1.55 s)
- [Frozen Lake Groan](site/public/sounds/material-frozen-lake.wav) (2.68 s)
- [Ice Cube Tick](site/public/sounds/material-ice-cube.wav) (0.20 s)

**Fabric**

- [Silk Flick](site/public/sounds/material-silk.wav) (0.43 s)
- [Linen Fold](site/public/sounds/material-linen.wav) (1.16 s)
- [Paper Crumple](site/public/sounds/material-paper.wav) (1.32 s)
- [Canvas Drag](site/public/sounds/material-canvas.wav) (1.79 s)
- [Felt Brush](site/public/sounds/material-felt.wav) (0.69 s)

**Soft Impact**

- [Velvet Thud](site/public/sounds/material-velvet-thud.wav) (0.66 s)
- [Distant Fall](site/public/sounds/material-far-fall.wav) (3.38 s)
- [Snow Landing](site/public/sounds/material-snow-land.wav) (1.34 s)
- [Cushion Bounce](site/public/sounds/material-cushion.wav) (0.29 s)
- [Floor Tremor](site/public/sounds/material-floor.wav) (2.18 s)

**Ceramic**

- [Clay Jug](site/public/sounds/material-clay.wav) (0.72 s)
- [Porcelain Saucer](site/public/sounds/material-porcelain.wav) (1.30 s)
- [Espresso Cup](site/public/sounds/material-espresso.wav) (0.44 s)
- [Stoneware Bowl](site/public/sounds/material-stoneware.wav) (1.10 s)
- [Empty Vase](site/public/sounds/material-vase.wav) (1.94 s)

**Granules**

- [Dry Sand Pour](site/public/sounds/material-sand.wav) (2.14 s)
- [Fine Gravel](site/public/sounds/material-gravel.wav) (1.37 s)
- [Salt Shaker](site/public/sounds/material-salt.wav) (0.92 s)
- [Rice Spill](site/public/sounds/material-rice.wav) (1.75 s)
- [Cooling Cinders](site/public/sounds/material-cinders.wav) (3.71 s)

**Rubber**

- [Shoe Sole](site/public/sounds/material-sole.wav) (0.28 s)
- [Wiper Blade](site/public/sounds/material-wiper.wav) (0.76 s)
- [Balloon Stretch](site/public/sounds/material-balloon.wav) (1.37 s)
- [Rubber Stopper](site/public/sounds/material-stopper.wav) (0.15 s)
- [Slow Tire Turn](site/public/sounds/material-tire.wav) (1.63 s)

</details>

<details>
<summary>Instrument presets (64)</summary>

**Electric keys**

- [Velvet Tines](site/public/sounds/inst-velvet.wav) (261.63 Hz)
- [Reed Keys](site/public/sounds/inst-reed-key.wav) (329.63 Hz)
- [Suitcase Piano](site/public/sounds/inst-suitcase.wav) (196 Hz)
- [Polished Ivory](site/public/sounds/inst-bright-key.wav) (523.25 Hz)

**Plucked strings**

- [Agave Nylon](site/public/sounds/inst-agave.wav) (220 Hz)
- [Brass Wire](site/public/sounds/inst-brass-wire.wav) (293.66 Hz)
- [Felt String](site/public/sounds/inst-felt-string.wav) (164.81 Hz)
- [Steel String](site/public/sounds/inst-steel.wav) (392 Hz)

**Bells**

- [Chapel Bell](site/public/sounds/inst-chapel.wav) (196 Hz)
- [Singing Bowl](site/public/sounds/inst-bowl.wav) (277.18 Hz)
- [Brass Bell](site/public/sounds/inst-brass-bell.wav) (440 Hz)
- [Crystal Bell](site/public/sounds/inst-crystal.wav) (783.99 Hz)

**Mallets**

- [Rosewood](site/public/sounds/inst-rosewood.wav) (174.61 Hz)
- [Cocoa Marimba](site/public/sounds/inst-cocoa.wav) (261.63 Hz)
- [Cedar Bar](site/public/sounds/inst-cedar.wav) (349.23 Hz)
- [Aluminum Vibes](site/public/sounds/inst-vibes.wav) (466.16 Hz)

**Bass**

- [Floor Sub](site/public/sounds/inst-floor.wav) (55 Hz)
- [Round Bass](site/public/sounds/inst-rounded.wav) (65.41 Hz)
- [Elastic Bass](site/public/sounds/inst-elastic.wav) (73.42 Hz)
- [Toffee Bass](site/public/sounds/inst-toffee.wav) (82.41 Hz)

**Pulse bass**

- [Track Pulse](site/public/sounds/inst-track.wav) (65.41 Hz)
- [Rubber Key](site/public/sounds/inst-rubber.wav) (87.31 Hz)
- [Zap Bass](site/public/sounds/inst-zap.wav) (49 Hz)
- [Dub Chord Root](site/public/sounds/inst-dub.wav) (58.27 Hz)

**Synth leads**

- [Dawn Lead](site/public/sounds/inst-dawn.wav) (261.63 Hz)
- [Neon Saw](site/public/sounds/inst-neon.wav) (440 Hz)
- [Warp Lead](site/public/sounds/inst-warp.wav) (349.23 Hz)
- [Edge Unison](site/public/sounds/inst-edge.wav) (196 Hz)

**Chip voices**

- [Token](site/public/sounds/inst-token.wav) (523.25 Hz)
- [Pixel Heart](site/public/sounds/inst-heart.wav) (392 Hz)
- [Pixel Lantern](site/public/sounds/inst-lantern.wav) (329.63 Hz)
- [Tiny Jump](site/public/sounds/inst-jump.wav) (659.26 Hz)

**Vocal colors**

- [Open Ah](site/public/sounds/inst-open.wav) (220 Hz)
- [Round Oh](site/public/sounds/inst-round.wav) (261.63 Hz)
- [Low Hum](site/public/sounds/inst-hum.wav) (146.83 Hz)
- [Silver Ee](site/public/sounds/inst-silver.wav) (293.66 Hz)

**Flutes**

- [Bamboo Flute](site/public/sounds/inst-bamboo.wav) (523.25 Hz)
- [Air Flute](site/public/sounds/inst-air.wav) (698.46 Hz)
- [Hollow Pipe](site/public/sounds/inst-hollow.wav) (220 Hz)
- [Pan Pipe](site/public/sounds/inst-pan.wav) (440 Hz)

**Reeds**

- [Birch Reed](site/public/sounds/inst-birch.wav) (233.08 Hz)
- [Snake Reed](site/public/sounds/inst-snake.wav) (349.23 Hz)
- [Cane Reed](site/public/sounds/inst-cane.wav) (277.18 Hz)
- [Sienna Reed](site/public/sounds/inst-sienna.wav) (174.61 Hz)

**Brass**

- [Hill Horn](site/public/sounds/inst-horn.wav) (130.81 Hz)
- [Muted Brass](site/public/sounds/inst-muted.wav) (233.08 Hz)
- [Fanfare](site/public/sounds/inst-fanfare.wav) (349.23 Hz)
- [Low Brass](site/public/sounds/inst-tuba.wav) (77.78 Hz)

**Organs**

- [Porch Organ](site/public/sounds/inst-porch.wav) (261.63 Hz)
- [Cathedral Pipe](site/public/sounds/inst-pipe.wav) (130.81 Hz)
- [Blues Drawbar](site/public/sounds/inst-blues.wav) (311.13 Hz)
- [Chamber Organ](site/public/sounds/inst-chamber.wav) (392 Hz)

**Bowed textures**

- [Maple Bow](site/public/sounds/inst-maple.wav) (196 Hz)
- [Amber Viola](site/public/sounds/inst-viola.wav) (293.66 Hz)
- [Silk Bow](site/public/sounds/inst-silk.wav) (440 Hz)
- [Bass Bow](site/public/sounds/inst-bass-bow.wav) (82.41 Hz)

**Pads**

- [Pearl Pad](site/public/sounds/inst-pearl.wav) (261.63 Hz)
- [Midnight Pad](site/public/sounds/inst-midnight.wav) (146.83 Hz)
- [Sea Glass Pad](site/public/sounds/inst-sea.wav) (392 Hz)
- [Halo Pad](site/public/sounds/inst-halo.wav) (196 Hz)

**Phase leads**

- [Orbit](site/public/sounds/inst-orbit.wav) (261.63 Hz)
- [Honey](site/public/sounds/inst-honey.wav) (311.13 Hz)
- [Mirror](site/public/sounds/inst-mirror.wav) (392 Hz)
- [Prism](site/public/sounds/inst-prism.wav) (523.25 Hz)

</details>

<details>
<summary>Chromatic notes (12)</summary>

- [C4](site/public/sounds/note-c4.wav) (261.63 Hz)
- [C#4](site/public/sounds/note-cs4.wav) (277.18 Hz)
- [D4](site/public/sounds/note-d4.wav) (293.66 Hz)
- [D#4](site/public/sounds/note-ds4.wav) (311.13 Hz)
- [E4](site/public/sounds/note-e4.wav) (329.63 Hz)
- [F4](site/public/sounds/note-f4.wav) (349.23 Hz)
- [F#4](site/public/sounds/note-fs4.wav) (369.99 Hz)
- [G4](site/public/sounds/note-g4.wav) (392 Hz)
- [G#4](site/public/sounds/note-gs4.wav) (415.3 Hz)
- [A4](site/public/sounds/note-a4.wav) (440 Hz)
- [A#4](site/public/sounds/note-as4.wav) (466.16 Hz)
- [B4](site/public/sounds/note-b4.wav) (493.88 Hz)

</details>

<details>
<summary>Drum patterns (5)</summary>

- [Straight](site/public/sounds/beat-straight.wav) (120 BPM)
- [Broken](site/public/sounds/beat-broken.wav) (110 BPM)
- [Half-time](site/public/sounds/beat-halftime.wav) (142 BPM)
- [Shuffle](site/public/sounds/beat-shuffle.wav) (96 BPM)
- [Tresillo](site/public/sounds/beat-tresillo.wav) (106 BPM)

</details>
