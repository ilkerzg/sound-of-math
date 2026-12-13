'use client';
import { useRef, useEffect, useMemo, useState } from 'react';
import katex from 'katex';
import { equation, excerpt } from '../lib/equations.mjs';
import { Pause, Play, ArrowDownToLine, ArrowUpRight } from 'lucide-react';

export function Formula({ value }) {
  const outer = useRef(null);
  const inner = useRef(null);
  const markup = useMemo(
    () => ({
      __html: katex.renderToString(value, {
        displayMode: true,
        throwOnError: true,
        trust: false,
      }),
    }),
    [value],
  );
  useEffect(() => {
    let alive = true;
    const fit = () => {
      if (!alive) return;
      const el = inner.current;
      const scale = Math.min(
        1,
        outer.current.clientWidth / Math.max(1, el.offsetWidth),
      );
      el.style.transform = 'scale(' + scale + ')';
      outer.current.style.height = el.offsetHeight * scale + 'px';
    };
    const resize = new ResizeObserver(fit);
    resize.observe(outer.current);
    resize.observe(inner.current);
    document.fonts.ready.then(fit);
    fit();
    return () => {
      alive = false;
      resize.disconnect();
    };
  }, [value]);
  return (
    <div ref={outer} className="formula">
      <div ref={inner} dangerouslySetInnerHTML={markup} />
    </div>
  );
}

function Code({ source }) {
  return (
    <pre className="synth">
      <code>
        {source
          .split(
            /("[^"]*"|\\[A-Za-z_]+|[A-Z][a-zA-Z0-9]*\b|\b\d+(?:\.\d+)?\b|\b(?:var|ar|kr|ir|if|do)\b)/g,
          )
          .map((chunk, i) => {
            if (i % 2 === 0) return chunk;
            const type = /^["\\]/.test(chunk)
              ? 'symbol'
              : /^[A-Z]/.test(chunk)
                ? 'object'
                : /^\d/.test(chunk)
                  ? 'number'
                  : 'keyword';
            return (
              <span key={i} className={type}>
                {chunk}
              </span>
            );
          })}
      </code>
    </pre>
  );
}

export function Detail({ r, play, playing, Clip }) {
  const [source, setSource] = useState('');
  const [failed, setFailed] = useState(false);
  const patchUrl = '/patches/' + r.source;
  const model = equation(r);
  useEffect(() => {
    const cancel = new AbortController();
    fetch(patchUrl, { signal: cancel.signal })
      .then((res) => {
        if (!res.ok) throw Error('Source unavailable');
        return res.text();
      })
      .then((file) => setSource(excerpt(r, file)))
      .catch((err) => {
        if (err.name !== 'AbortError') setFailed(true);
      });
    return () => cancel.abort();
  }, [r, patchUrl]);
  return (
    <div className="inspector">
      <span className="eyebrow">
        {r.group} / {r.family}
      </span>
      <div className="entryName">
        <button
          className="round"
          onClick={play}
          aria-label={playing ? 'Pause preview' : 'Play preview'}
        >
          {playing ? (
            <Pause fill="currentColor" />
          ) : (
            <Play fill="currentColor" />
          )}
        </button>
        <h2>{r.name}</h2>
        <a href={r.url} download aria-label="Download WAV">
          <ArrowDownToLine /> WAV
        </a>
      </div>
      <div className="readout">
        <div className="entryLabel">
          <h3>{model.title}</h3>
          <Clip title="Copy LaTeX" value={model.latex + '\n' + model.detail} />
        </div>
        <Formula value={model.latex} />
        <Formula value={model.detail} />
        <p>{model.description}</p>
      </div>
      <div className="entryLabel">
        <h3>SuperCollider</h3>
        {source && <Clip title="Copy code" value={source} />}
      </div>
      {source ? (
        <Code source={source} />
      ) : (
        <p role="status">
          {failed
            ? 'Source unavailable. Download the module below.'
            : 'Loading source…'}
        </p>
      )}
      <div className="sourceLine">
        <span>{r.patch}</span>
        <a href={patchUrl} download>
          Full source <ArrowDownToLine />
        </a>
      </div>
      <div className="params">
        {Object.entries(r.params).map(([k, v]) => (
          <div key={k}>
            <span>{k}</span>
            {+v.toFixed(5)}
          </div>
        ))}
      </div>
      <div className="sourceLine">
        <span>
          {r.duration.toFixed(3)} s / Peak {r.peakTime.toFixed(3)} s / 48 kHz
        </span>
        <a
          href={'/api/sounds/' + r.id}
          target="_blank"
          rel="noopener noreferrer"
        >
          JSON <ArrowUpRight />
        </a>
        <Clip value={r.id} title="Copy ID" />
      </div>
    </div>
  );
}
