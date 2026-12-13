# Sound library

[Catalog](../site/public/catalog.json) and [WAV files](../site/public/sounds/). All recordings are 48 kHz, 24-bit stereo.

| Collection | Files | Source |
| --- | ---: | --- |
| Synthesized Foley | 36 | [Film gear, kitchen, street, clocks, office and more](../library/foley.scd) |
| Motion effects | 70 | [Sweeps, risers, passing tones and washes](../library/motion.scd) |
| Interface effects | 65 | [Clicks, pops, cues and digital textures](../library/interface.scd) |
| Material effects | 65 | [Glass, metal, fabric, water and other physical textures](../library/material.scd) |
| Instrument presets | 64 | [Sixteen synthesis designs with four parameter sets each](../library/instruments.scd) |
| Chromatic notes | 12 | [C4 through B4 on one electric-key patch](../library/instruments.scd) |
| Rhythm studies | 5 | [Four bars each, including the effect tail](../audio/presets.scd) |

The [offline player](../index.html) uses a separate set of examples. The film uses the synths from [audio/instruments.scd](../audio/instruments.scd).

## Foley

[Listen to the Foley set](https://soundofmath.vercel.app/?q=foley) or [compare the revised sounds](https://soundofmath.vercel.app/?q=revised). These effects use oscillators, filtered noise and impulse responses synthesized in SuperCollider. They contain no field recordings.

In Ping Pong Bounce, the first gap is 388 ms. Each rebound reduces the gap to 78.2% of the previous one. To hear a longer rally, raise `bounce` slightly in the preset at the end of `fxPong` and run `python tools/bank.py --patch foley-ping-pong`. Keep the last bounce within the envelope.

Passing Train Horn combines five horn bells, each with eight partials. The bells start a few milliseconds apart as pressure rises. A variable delay models the travel time of the direct sound. A second path adds a ground reflection. Two sets of three axles pass first, followed by pairs of wagon axles.

The preset travels at 29 m/s and passes 12 m from the listener. In the `foley-train-horn` preset at the end of `fxRailHorn`, set `speed` to 20 for a slower pass or increase `range` for a more distant one. Run `python tools/bank.py --patch foley-train-horn` to hear the result.

[Browse the 20 new effects](https://soundofmath.vercel.app/?q=props) or request `/api/sounds?q=props&limit=20`. Use `/api/sounds?group=Foley&limit=36` for all 36 Foley sounds. Use `node tools/catalog.mjs` after rendering to refresh the README list.

## Run the site

For development, follow the [README](../README.md#sound-library). For a production build, run these commands with Node.js 22.

```sh
cd site
npm ci
npm run build
npm run start -- --hostname 127.0.0.1 --port 3421
```

Open [the local site](http://127.0.0.1:3421). Favorites stay in the current browser.

## Generate a sound

Use SuperCollider 3.14.1, FFmpeg and a Python environment with NumPy. Set SCLANG if the executable is outside PATH and the standard macOS location. Run these commands in the repository root.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install numpy
python tools/bank.py --patch motion-silk-unfurl
python tools/bank.py --patch inst-velvet --midi 62
```

A single render goes into build/. MIDI numbers 24 to 84 are accepted for instrument and note patches. Try 60 and 72 to compare octaves. Each SynthDef sets its own units for color and motion.

To rebuild the entire library, first render the five rhythm WAVs with `python tools/render.py all --force`, then run `python tools/bank.py`. This replaces generated catalog files. Allow roughly 1.2 GB for temporary floating-point audio.

The renderer assigns each event its own five-second slot. The exporter checks for non-finite values, silence, late starts and tail overlap, trims unused space, and normalizes the instrument, effect and note files to a sample peak of −3 dBFS. Rhythm WAVs retain the score mixer levels. The browser turns down sustained tones such as the busy signal during playback. Downloaded WAVs retain their rendered levels.

## HTTP for agents

Once the app is running, query the read-only API. Each duration and peak time is in seconds. Resolve returned URLs against the same origin.

```sh
curl 'http://127.0.0.1:3421/api/sounds?q=click&type=sfx&maxDuration=0.5&limit=3'
curl 'http://127.0.0.1:3421/api/sounds/inst-velvet'
curl 'http://127.0.0.1:3421/sounds/inst-velvet.wav' -o velvet.wav
```

The response includes a WAV path, a source path, SHA-256, the preset's parameters, and peakTime. To place a transient at a cut, subtract peakTime from the desired cut time. The peak can occur after the initial attack.

See [OpenAPI](../site/public/openapi.json) and [llms.txt](../site/public/llms.txt). Search supports q, type, group, family, maxDuration, limit and offset. Type is one of sfx, instrument, note or rhythm. Family and group are exact filters. The maximum HTTP page size is 100.

## Local MCP

Run `npm ci` in `site/`. Set the absolute path to `mcp.mjs` in your MCP client. The server uses stdio and runs independently of Next.js.

```json
{
  "mcpServers": {
    "sound-of-math": {
      "command": "node",
      "args": ["/absolute/path/to/sound-of-math/site/mcp.mjs"]
    }
  }
}
```

- **search_sounds** finds candidates by keyword, family, group, type and duration.
- **get_sound** returns local paths, timing, audio format, synthesis controls and hash.
- **get_patch** reads the corresponding SuperCollider module without executing it.

## Checks

Run `npm run check` in `site/` to verify WAV hashes and the three MCP tools. With the site running, `BASE_URL=http://127.0.0.1:3421 npm run check` also tests the HTTP routes.

From the repository root, `python3 tools/check.py` checks the files and `python3 tools/render.py all --force --mp3` regenerates the offline examples.
