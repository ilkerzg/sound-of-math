'use client';
import { useState, useEffect, useRef, useMemo } from 'react';
import {
  Pause,
  Play,
  Search,
  ArrowDownToLine,
  X,
  ChevronDown,
  Heart,
  Shuffle,
  ArrowUpRight,
  Copy,
  Check,
  Code2,
  SlidersHorizontal,
  SquareTerminal,
  SkipForward,
  SkipBack,
  ArrowLeft,
  CirclePlay,
  ArrowRight,
} from 'lucide-react';
import Scope from './Scope';
import { Detail, Formula } from './Formula';
import { equation } from '../lib/equations.mjs';
import bank from '../public/catalog.json';
import { match } from '../lib/browse.mjs';
const tabs = [
  ['', 'All sounds'],
  ['sfx', 'SFX'],
  ['instrument', 'Instruments'],
  ['note', 'Notes'],
  ['rhythm', 'Rhythms'],
];
const picks = [
  'inst-velvet',
  'foley-coin-spin',
  'foley-train-horn',
  'foley-ping-pong',
  'foley-telephone',
  'motion-silk-unfurl',
  'foley-film-projector',
  'foley-teacup-stir',
  'foley-typewriter',
  'foley-thunder',
  'motion-soda-pop',
  'foley-glass-fill',
  'material-cut-crystal',
  'ui-dawn-boot',
  'beat-broken',
  'motion-ocean-floor',
  'inst-pearl',
  'material-canyon-wind',
  'ui-rain-drops',
  'motion-fast-ferry',
  'note-a4',
  'inst-agave',
  'motion-lost-signal',
  'ui-cache-pulse',
];
const sounds = [
  ...picks.map((id) => bank.find((r) => r.id === id)).filter(Boolean),
  ...bank.filter((s) => !picks.includes(s.id)),
];
const previewTrimDb = {
  fxMicrowave: -9,
  fxCuckoo: -10,
  fxReferee: -9,
  fxKettle: -7,
  fxParking: -12,
  fxRailHorn: -4,
  fxMatrix: -4,
  fxBikeBell: -4,
  fxDesk: -2,
  fxDoorbell: -6,
  fxRing: -4,
  fxBusy: -13,
  fxDial: -11,
  fxType: -2,
  fxCrickets: -7,
  fxStorm: -4,
  fxPour: -6,
  fxZip: -2,
  fxSoda: -3,
  fxPaper: -3,
};
const colors = {
  Foley: '#f6bc72',
  Motion: '#98b4df',
  Interface: '#c6aafc',
  Materials: '#d6d4a4',
  Instruments: '#ff8754',
  Rhythms: '#fd9582',
  Notes: '#e6d28f',
};
const time = (s) => s.toFixed(s < 1 ? 3 : 2) + ' s';
function Mark() {
  return (
    <svg viewBox="0 0 44 44" aria-hidden="true">
      {Array.from({ length: 9 }, (_, i) => (
        <ellipse
          key={i}
          cx="22"
          cy="22"
          rx="8"
          ry="20"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.25"
          transform={'rotate(' + i * 20 + ' 22 22)'}
        />
      ))}
    </svg>
  );
}
function Wave({ item, progress = 0, onSeek }) {
  const id = 'w-' + item.id;
  return (
    <div
      className="wave"
      onClick={(e) => {
        const b = e.currentTarget.getBoundingClientRect();
        onSeek((e.clientX - b.x) / b.width);
      }}
    >
      <svg viewBox="0 0 432 52" preserveAspectRatio="none" aria-hidden="true">
        <defs>
          <linearGradient id={id}>
            <stop offset={progress} stopColor="#fff" />
            <stop offset={progress} stopColor="currentColor" />
          </linearGradient>
        </defs>
        <path
          fill="none"
          stroke={'url(#' + id + ')'}
          strokeLinecap="round"
          strokeWidth="1.95"
          d={item.wave
            .map((y, i) => {
              const v = 0.55 + Math.pow(y / 100, 0.74) * 24;
              return 'M' + (i * 3 + 1) + ' ' + (26 - v) + 'v' + v * 2;
            })
            .join('')}
        />
      </svg>
    </div>
  );
}
function Clip({ value, title = 'Copy' }) {
  const [ok, set] = useState(false);
  async function copy() {
    try {
      await navigator.clipboard.writeText(value);
      set(true);
      setTimeout(() => set(false), 1600);
    } catch {
      window.prompt('Copy this text', value);
    }
  }
  return (
    <button className="copy" onClick={copy}>
      {ok ? <Check /> : <Copy />}
      {ok ? 'Copied' : title}
    </button>
  );
}
function Modal({ close, children, wide = false, title }) {
  const el = useRef();
  useEffect(() => {
    const box = el.current;
    box.showModal();
    document.body.style.overflow = 'hidden';
    return () => {
      box.close();
      document.body.style.overflow = '';
    };
  }, []);
  return (
    <dialog
      aria-label={title}
      ref={el}
      className={wide ? 'wide' : ''}
      onCancel={close}
      onClick={(e) => {
        if (e.target === el.current) close();
      }}
    >
      <div className="inside">
        <button className="close icon" aria-label="Close" onClick={close}>
          <X />
        </button>
        {children}
      </div>
    </dialog>
  );
}
function Docs() {
  const [origin, setOrigin] = useState('');
  useEffect(() => setOrigin(location.origin), []);
  const query = '/api/sounds?type=sfx&q=click&maxDuration=0.5';
  const config = JSON.stringify(
    {
      mcpServers: {
        'sound-of-math': {
          command: 'node',
          args: ['/absolute/path/to/sound-of-math/site/mcp.mjs'],
        },
      },
    },
    null,
    2,
  );
  return (
    <>
      <span className="eyebrow">Agent access</span>
      <h2>Search the catalog</h2>
      <p>
        This request finds clicks up to half a second long. Each result includes
        the WAV path, peak time, source and SHA-256 hash.
      </p>
      <h3>HTTP search</h3>
      <div className="snippet">
        <code>{origin + query}</code>
        <Clip value={origin + query} />
      </div>
      <div className="links">
        <a href={query} target="_blank">
          Try request <ArrowUpRight />
        </a>
        <a href="/openapi.json" target="_blank">
          OpenAPI <ArrowUpRight />
        </a>
        <a href="/llms.txt" target="_blank">
          llms.txt <ArrowUpRight />
        </a>
      </div>
      <h3>Local MCP server</h3>
      <p>
        Run <code>npm ci</code> in the site directory. Replace the path below
        with the absolute path to your local copy. The read-only tools work
        without the website running.
      </p>
      <div className="snippet">
        <pre>{config}</pre>
        <Clip value={config} />
      </div>
      <p className="hint">search_sounds · get_sound · get_patch</p>
    </>
  );
}
export default function Home() {
  const [q, setQ] = useState(''),
    [type, setType] = useState(''),
    [family, setFamily] = useState(''),
    [length, setLength] = useState(''),
    [sort, setSort] = useState('curated'),
    [filter, setFilter] = useState(false);
  const [saved, setSaved] = useState([]),
    [favorites, setFavorites] = useState(false),
    [amount, setAmount] = useState(18),
    [modal, setModal] = useState(''),
    [hero, setHero] = useState(true);
  const [now, setNow] = useState(null),
    [playing, setPlaying] = useState(false),
    [pos, setPos] = useState(0),
    [err, setErr] = useState('');
  const ref = useRef(),
    field = useRef();
  useEffect(() => {
    try {
      setSaved(
        JSON.parse(
          localStorage.getItem('sound-of-math-saves') ||
            localStorage.getItem('diffraction-saves') ||
            '[]',
        ),
      );
    } catch {}
    const query = new URLSearchParams(location.search).get('q')?.trim();
    if (query) {
      const results = sounds.filter((sound) => match(sound, { q: query }));
      if (results.length) {
        setQ(query);
        setFocus(results[0]);
      }
    }
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduced) setHero(false);
    function keys(e) {
      if (
        document.querySelector('dialog[open]') ||
        e.target.matches('input,select,textarea,button')
      )
        return;
      if (e.key === '/') {
        e.preventDefault();
        field.current?.focus();
      }
      if (e.code === 'Space' && ref.current?.hasAttribute('src')) {
        e.preventDefault();
        const el = ref.current;
        el.paused ? el.play().catch(() => {}) : el.pause();
      }
    }
    addEventListener('keydown', keys);
    return () => removeEventListener('keydown', keys);
  }, []);
  const selected = useMemo(() => {
    let ar = sounds.filter(
      (x) =>
        match(x, { q, type, family, maxDuration: length || null }) &&
        (!favorites || saved.includes(x.id)),
    );
    if (sort === 'short') ar.sort((a, b) => a.duration - b.duration);
    if (sort === 'long') ar.sort((a, b) => b.duration - a.duration);
    if (sort === 'name') ar.sort((a, b) => a.name.localeCompare(b.name));
    if (type === 'note' && sort === 'curated')
      ar.sort((a, b) => a.midi - b.midi);
    return ar;
  }, [q, type, family, length, sort, saved, favorites]);
  function toggleSave(r) {
    let n = saved.includes(r.id)
      ? saved.filter((k) => k !== r.id)
      : [...saved, r.id];
    setSaved(n);
    try {
      localStorage.setItem('sound-of-math-saves', JSON.stringify(n));
    } catch {}
  }
  const [focus, setFocus] = useState(sounds[0]);
  const order = sounds.indexOf(focus);
  const model = equation(focus);
  const words = focus.name.split(' ');
  const titleEnd = words.pop();
  const titleStart = words.length ? words.join(' ') + ' ' : '';
  const isPlaying = playing && now === focus;
  function inspect(item) {
    setFocus(item);
    setModal(item);
  }
  function step(d) {
    const pool = selected.length ? selected : sounds;
    const i = pool.indexOf(focus);
    const item = pool[i < 0 ? 0 : (i + d + pool.length) % pool.length];
    setFocus(item);
    if (playing) play(item, 0);
  }
  function play(r, at = null) {
    if (!r) return;
    setFocus(r);
    const a = ref.current;
    setErr('');
    if (now?.id === r.id && at === null && !a.paused) {
      a.pause();
      return;
    }
    if (now?.id !== r.id) {
      a.src = r.url;
      a.volume = 0.68 * 10 ** ((previewTrimDb[r.patch] || 0) / 20);
      setNow(r);
      setPos(0);
    }
    if (at !== null)
      a.currentTime = Math.max(0, Math.min(0.999, at)) * r.duration;
    a.play().catch((e) => {
      if (e.name !== 'AbortError')
        setErr('Could not play this file. Download its WAV to listen.');
    });
  }
  function next(d) {
    const i = selected.indexOf(now);
    play(selected[i === -1 ? 0 : (i + d + selected.length) % selected.length]);
  }
  function random() {
    const pool = selected.filter((x) => x !== now);
    play(pool[Math.floor(Math.random() * pool.length)] || selected[0], 0);
  }
  function clear() {
    setFavorites(false);
    setQ('');
    setType('');
    setLength('');
    setFamily('');
    setSort('curated');
    setAmount(18);
  }
  function openFilm() {
    ref.current.pause();
    setModal('film');
  }
  const families = Array.from(
    new Set(bank.filter((s) => !type || type === s.type).map((s) => s.family)),
  ).sort();
  return (
    <>
      <header>
        <div className="wrap top">
          <a href="/" className="mark" aria-label="Sound of Math home">
            <Mark />
            <span>Sound of Math</span>
          </a>
          <nav>
            <button onClick={openFilm} className="film">
              <CirclePlay /> <span className="longFilm">Watch</span> Film
            </button>
            <button
              className={'saved ' + (favorites ? 'active' : '')}
              aria-pressed={favorites}
              onClick={() => {
                setFavorites(!favorites);
                document.getElementById('library').scrollIntoView();
              }}
            >
              <Heart fill={favorites ? 'currentColor' : 'none'} />
              <span>Saved</span>
              {saved.length > 0 && <sup>{saved.length}</sup>}
            </button>
            <button className="connect" onClick={() => setModal('agents')}>
              <SquareTerminal />
              <span>Agent access</span>
            </button>
            <a
              href="https://github.com/ilkerzg/sound-of-math"
              target="_blank"
              rel="noopener noreferrer"
              className="repository"
              aria-label="GitHub repository"
            >
              GitHub <ArrowUpRight />
            </a>
          </nav>
        </div>
      </header>
      <main className="wrap">
        <section className="hero" aria-label="Sound explorer">
          <div className="heroCopy">
            <div className="catalogue">
              <button onClick={() => step(-1)} aria-label="Previous selection">
                <ArrowLeft />
              </button>
              <span>
                {String(order + 1).padStart(3, '0')} <b>/ {sounds.length}</b>
              </span>
              <button onClick={() => step(1)} aria-label="Next selection">
                <ArrowRight />
              </button>
              <i />
              {focus.family}
            </div>
            <h1
              className={
                focus.name.length > 14
                  ? 'longName'
                  : focus.name.length > 12
                    ? 'mediumName'
                    : ''
              }
            >
              {titleStart}
              <em>{titleEnd}</em>
            </h1>
            <button
              className="mathButton"
              aria-label={'See equation for ' + focus.name}
              onClick={() => inspect(focus)}
            >
              <Formula value={model.latex} />
            </button>
            <div className="line">
              <button className="bright" onClick={() => play(focus)}>
                {isPlaying ? (
                  <Pause fill="currentColor" />
                ) : (
                  <Play fill="currentColor" />
                )}
                {isPlaying ? 'Pause' : 'Play sound'}
              </button>
              <button
                className="viewCode outline"
                onClick={() => inspect(focus)}
              >
                <Code2 /> Equation &amp; code
              </button>
              <button
                onClick={random}
                className="shuffle icon"
                aria-label="Random sound"
                title="Random sound"
                disabled={!selected.length}
              >
                <Shuffle />
              </button>
            </div>
          </div>
          <div className="scope">
            <div className="plate">
              <div className="cross c1" />
              <div className="cross c2" />
              <div className="cross c3" />
              <div className="cross c4" />
            </div>
            <Scope
              sound={focus}
              audio={ref}
              animate={hero && !modal}
              order={order}
            />
            <div className="fig">
              <span>{focus.patch}</span>
              <b>/</b>
              {time(focus.duration)}
            </div>
            <button
              className="motion icon"
              aria-label={hero ? 'Pause animation' : 'Play animation'}
              onClick={() => setHero(!hero)}
            >
              {hero ? (
                <Pause fill="currentColor" />
              ) : (
                <Play fill="currentColor" />
              )}
            </button>
          </div>
        </section>
        <section id="library">
          <div className="toolbar">
            <div className="tabs">
              {tabs.map(([v, label]) => (
                <button
                  key={v}
                  className={type === v ? 'picked' : ''}
                  aria-pressed={v === type}
                  onClick={() => {
                    setType(v);
                    setFamily('');
                    setAmount(18);
                  }}
                >
                  {label}
                  <span>{bank.filter((s) => !v || s.type === v).length}</span>
                </button>
              ))}
            </div>
            <div className="tools">
              <label className="search">
                <Search />
                <input
                  ref={field}
                  value={q}
                  aria-label="Search sounds"
                  placeholder="Search sounds"
                  onChange={(e) => {
                    setQ(e.target.value);
                    setAmount(18);
                  }}
                />
                {q ? (
                  <button
                    className="icon"
                    aria-label="Clear search"
                    onClick={() => setQ('')}
                  >
                    <X />
                  </button>
                ) : (
                  <kbd>/</kbd>
                )}
              </label>
              <button
                className={
                  'outline options ' +
                  (filter || family || length || sort !== 'curated'
                    ? 'active'
                    : '')
                }
                aria-expanded={filter}
                onClick={() => setFilter(!filter)}
              >
                <SlidersHorizontal />
                Filters
              </button>
            </div>
          </div>
          {(filter || favorites) && (
            <div className="filterbar">
              {favorites && (
                <button
                  className="savedpill"
                  onClick={() => setFavorites(false)}
                >
                  Saved <X />
                </button>
              )}
              {filter && (
                <>
                  <select
                    aria-label="Family"
                    value={family}
                    onChange={(e) => setFamily(e.target.value)}
                  >
                    <option value="">All families</option>
                    {families.map((v) => (
                      <option key={v}>{v}</option>
                    ))}
                  </select>
                  <select
                    aria-label="Duration"
                    value={length}
                    onChange={(e) => setLength(e.target.value)}
                  >
                    <option value="">Any length</option>
                    {[0.25, 0.5, 1, 2, 4].map((v) => (
                      <option key={v} value={v}>
                        Up to {v} s
                      </option>
                    ))}
                  </select>
                  <select
                    aria-label="Sort"
                    value={sort}
                    onChange={(e) => setSort(e.target.value)}
                  >
                    <option value="curated">Featured</option>
                    <option value="name">Name A–Z</option>
                    <option value="short">Shortest first</option>
                    <option value="long">Longest first</option>
                  </select>
                </>
              )}
              <button onClick={clear}>Reset</button>
            </div>
          )}
          <div className="grid labels">
            <span>Sound</span>
            <span>Waveform</span>
            <span>Family</span>
            <span>Length</span>
            <span>{selected.length} files</span>
          </div>
          {selected.slice(0, amount).map((r) => {
            const current = r.id === now?.id,
              on = playing && current;
            return (
              <div
                key={r.id}
                className={'grid row ' + (current ? 'selected' : '')}
                style={{ '--tone': colors[r.group] }}
              >
                <div className="identity">
                  <button
                    aria-label={(on ? 'Pause ' : 'Play ') + r.name}
                    onClick={() => play(r)}
                    className="round"
                  >
                    {on ? (
                      <Pause fill="currentColor" />
                    ) : (
                      <Play fill="currentColor" />
                    )}
                  </button>
                  <button className="title" onClick={() => inspect(r)}>
                    {r.name}
                    <small>
                      {r.group}
                      {r.bpm ? ' · ' + r.bpm + ' BPM' : ''}
                    </small>
                  </button>
                </div>
                <Wave
                  item={r}
                  onSeek={(at) => play(r, at)}
                  progress={current ? pos : 0}
                />
                <span className="family">{r.family}</span>
                <span className="time">{time(r.duration)}</span>
                <div className="actions">
                  <button
                    className="icon code"
                    aria-label={'Parameters for ' + r.name}
                    title="Equation and SuperCollider code"
                    onClick={() => inspect(r)}
                  >
                    <Code2 />
                  </button>
                  <button
                    className="icon heart"
                    aria-pressed={saved.includes(r.id)}
                    aria-label={'Save ' + r.name}
                    onClick={() => toggleSave(r)}
                  >
                    <Heart
                      fill={saved.includes(r.id) ? 'currentColor' : 'none'}
                    />
                  </button>
                  <a
                    className="icon"
                    title="Download WAV"
                    aria-label={'Download ' + r.name}
                    href={r.url}
                    download
                  >
                    <ArrowDownToLine />
                  </a>
                </div>
              </div>
            );
          })}
          {!selected.length && (
            <div className="empty">
              <h3>
                {favorites && saved.length === 0
                  ? 'Save sounds with the heart button.'
                  : 'No sounds match this search.'}
              </h3>
              <button className="outline" onClick={clear}>
                Show all sounds
              </button>
            </div>
          )}
          {selected.length > amount && (
            <button
              className="outline more"
              onClick={() => setAmount(amount + 24)}
            >
              Load more <ChevronDown />
            </button>
          )}
        </section>
        <footer>
          <span>48 kHz / 24-bit stereo</span>
          <a href="https://github.com/ilkerzg/sound-of-math/blob/main/LICENSE">
            CC0 1.0
          </a>
          <a href="/catalog.json">Catalog JSON</a>
          <button onClick={() => setModal('agents')}>Agent access</button>
        </footer>
      </main>
      <audio
        ref={ref}
        onTimeUpdate={(e) =>
          setPos(e.target.currentTime / (e.target.duration || 1))
        }
        onPlay={() => setPlaying(true)}
        onPause={() => setPlaying(false)}
        onEnded={() => setPlaying(false)}
      />
      {now && (
        <aside>
          <div className="wrap player">
            <div className="transport">
              <button
                className="icon"
                disabled={!selected.length}
                aria-label="Previous sound"
                onClick={() => next(-1)}
              >
                <SkipBack />
              </button>
              <button
                aria-label={playing ? 'Pause' : 'Play'}
                className="round"
                onClick={() => play(now)}
              >
                {playing ? (
                  <Pause fill="currentColor" />
                ) : (
                  <Play fill="currentColor" />
                )}
              </button>
              <button
                className="icon"
                disabled={!selected.length}
                aria-label="Next sound"
                onClick={() => next(1)}
              >
                <SkipForward />
              </button>
            </div>
            <span className="playing">{err || now.name}</span>
            <input
              aria-label="Playback position"
              type="range"
              min="0"
              max="1"
              step=".001"
              value={pos}
              onChange={(e) => {
                ref.current.currentTime = Number(e.target.value) * now.duration;
                setPos(+e.target.value);
              }}
            />
            <span className="time">
              {time(now.duration * pos)} / {time(now.duration)}
            </span>
            <a
              href={now.url}
              download
              className="icon"
              aria-label="Download active sound"
            >
              <ArrowDownToLine />
            </a>
            <button
              className="icon"
              aria-label="Close player"
              onClick={() => {
                ref.current.pause();
                setNow(null);
              }}
            >
              <X />
            </button>
          </div>
        </aside>
      )}
      {modal && (
        <Modal
          close={() => setModal('')}
          wide={modal === 'film'}
          title={modal.name || modal}
        >
          {modal === 'agents' ? (
            <Docs />
          ) : modal === 'film' ? (
            <>
              <div className="eyebrow">Diffraction</div>
              <video
                controls
                autoPlay
                playsInline
                src="/film.mp4"
                poster="/cover.jpg"
                aria-label="Diffraction audiovisual score"
              />
              <a
                className="film-source"
                href="https://github.com/ilkerzg/sound-of-math"
                target="_blank"
                rel="noopener noreferrer"
              >
                github.com/ilkerzg/sound-of-math
              </a>
            </>
          ) : (
            <Detail
              Clip={Clip}
              r={modal}
              play={() => play(modal)}
              playing={playing && now?.id === modal.id}
            />
          )}
        </Modal>
      )}
    </>
  );
}
