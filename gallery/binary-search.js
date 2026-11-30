// The gallery's live figure: binary search on the document's array, one probe per click, with the
// lines of the algorithm that each probe runs lit up in the pseudocode above. It shows how a page
// supplies a widget for a `live` figure: register it under the figure's name with the runtime in
// web/live.js, which a standalone document exposes as `globalThis.epiphany`.

const { register, lightLines } = globalThis.epiphany;

/** The pseudocode lines (as numbered in the gallery's algorithm) each kind of step runs. */
const LINES = { start: [1], probe: [2, 3, 4], right: [5], left: [6], found: [4], missing: [7] };

register('search', {
  /**
   * Draws the array as buttons (choosing a target restarts the search) under a status line, with
   * Step and Restart controls. `props` holds `values`, sorted, and the first `target`.
   */
  mount(stage, { values, target }) {
    let state;
    stage.innerHTML = `
      <p class="bs-status" aria-live="polite"></p>
      <div class="bs-cells" role="group" aria-label="Choose a target"></div>
      <p class="bs-controls"><button type="button" class="ep-button" data-act="step">Step</button>
        <button type="button" class="ep-button" data-act="reset">Restart</button></p>`;
    const status = stage.querySelector('.bs-status');
    const cells = stage.querySelector('.bs-cells');
    const buttons = values.map((v, i) => {
      const b = document.createElement('button');
      b.type = 'button';
      b.textContent = v;
      b.title = `Search for ${v}`;
      b.addEventListener('click', () => { target = v; reset(); });
      cells.append(b);
      return { b, i };
    });

    function reset() {
      state = { lo: 0, hi: values.length - 1, mid: null, done: false, probes: 0, kind: 'start' };
      draw(`Looking for ${target}: the whole array is in range.`);
    }

    function step() {
      if (state.done) return reset();
      const s = state;
      if (s.mid !== null && values[s.mid] !== target) {
        // The previous probe's answer moves one end past it.
        if (values[s.mid] < target) { s.lo = s.mid + 1; s.kind = 'right'; } else { s.hi = s.mid - 1; s.kind = 'left'; }
        s.mid = null;
        if (s.lo > s.hi) { s.done = true; s.kind = 'missing'; return draw(`The range is empty: ${target} is not in the array (${s.probes} probes).`); }
        return draw(`${s.kind === 'right' ? 'Too small: keep the right half' : 'Too large: keep the left half'}, [${s.lo}, ${s.hi}].`);
      }
      s.mid = Math.floor((s.lo + s.hi) / 2);
      s.probes += 1;
      if (values[s.mid] === target) {
        s.done = true; s.kind = 'found';
        return draw(`a${sub(s.mid)} = ${target}: found on probe ${s.probes}.`);
      }
      s.kind = 'probe';
      draw(`Probe ${s.probes}: the middle of [${s.lo}, ${s.hi}] is a${sub(s.mid)} = ${values[s.mid]}.`);
    }

    function draw(message) {
      status.textContent = message;
      for (const { b, i } of buttons) {
        b.dataset.state = i === state.mid ? (state.kind === 'found' ? 'found' : 'probe') : i >= state.lo && i <= state.hi ? 'in' : 'out';
        b.toggleAttribute('data-target', values[i] === target);
      }
      stage.querySelector('[data-act="step"]').textContent = state.done ? 'Again' : 'Step';
      lightLines('alg:search', LINES[state.kind]);
    }

    stage.querySelector('[data-act="step"]').addEventListener('click', step);
    stage.querySelector('[data-act="reset"]').addEventListener('click', reset);
    reset();
  },
});

/** A number as Unicode subscript digits, for indices in the status line. */
function sub(n) {
  return String(n).replace(/\d/g, (d) => '₀₁₂₃₄₅₆₇₈₉'[d]);
}

// The widget's styles, scoped to its stage, using the document's colours.
document.head.append(Object.assign(document.createElement('style'), { textContent: `
  .bs-status { min-height: 1.6em; margin: 0 0 0.6rem; font-variant-numeric: tabular-nums; }
  .bs-cells { display: grid; grid-template-columns: repeat(10, minmax(0, 1fr)); gap: 4px; width: min(100%, 30rem); margin: 0 auto; }
  .bs-cells button { aspect-ratio: 1; min-width: 0; padding: 0; border: 1px solid var(--ep-line);
    border-radius: 8px; background: var(--ep-panel); color: var(--ep-ink); font: inherit;
    font-size: 0.9rem; font-variant-numeric: tabular-nums; cursor: pointer;
    transition: background 0.2s, color 0.2s, transform 0.2s; }
  .bs-cells button[data-state="out"] { opacity: 0.35; }
  .bs-cells button[data-state="probe"] { background: color-mix(in srgb, var(--ep-focus-rule) 35%, var(--ep-panel)); transform: translateY(-3px); }
  .bs-cells button[data-state="found"] { background: color-mix(in srgb, var(--ep-result) 40%, var(--ep-panel)); transform: translateY(-3px); }
  .bs-cells button[data-target] { outline: 2px solid var(--ep-accent); outline-offset: 1px; }
  .bs-controls { display: flex; gap: 0.5rem; margin: 0.8rem 0 0; }
` }));
