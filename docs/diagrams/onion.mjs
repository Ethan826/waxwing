// Draws the compiler's five layers as concentric rings, with each
// layer's import list beside them, as an SVG for the README. Ported from
// the decision-core-architecture skill's diagram/onion.ts to plain
// JavaScript, so it runs on the repository's Node without a TypeScript
// loader. Regenerate with
//
//   node docs/diagrams/onion.mjs > docs/diagrams/onion.svg
//
// The output is a pure function of the spec. test/onion-diagram.test.mjs
// requires the committed SVG to equal renderOnion(waxwingSpec) byte for
// byte, and layerTable(waxwingSpec) to equal the layer order that
// scripts/structure.mjs enforces.
//
// The SVG has no background, uses plain CSS classes (no var(), which
// rsvg-convert ignores), and switches colors under
// @media (prefers-color-scheme: dark).

import { fileURLToPath } from 'node:url';

/**
 * One layer of the diagram.
 * @typedef {object} OnionLayer
 * @property {string} dir The layer's name as scripts/structure.mjs
 *   spells it (the first segment of its module names).
 * @property {string} name The name drawn in the ring and the legend.
 * @property {string} note A short subtitle under the name.
 * @property {boolean} planned Whether the layer holds no code yet; a
 *   planned layer is drawn dashed and marked "(planned)".
 * @property {ReadonlyArray<string>} imports The names of the layers this
 *   one may import.
 */

/**
 * The whole drawing.
 * @typedef {object} OnionSpec
 * @property {ReadonlyArray<ReadonlyArray<OnionLayer>>} rings Rings from
 *   the center outward; a ring with two layers is split in half.
 * @property {string} caption The caption under the legend, wrapped to fit.
 * @property {string} title The SVG's accessible title.
 */

/** @type {(dir: string, note: string, imports: string[]) => OnionLayer} */
const layer = (dir, note, imports) =>
  ({ dir, name: dir, note, planned: false, imports });

/**
 * The compiler's layers (docs/architecture.md, ADR 004). Each layer
 * imports only itself and the layers inside it.
 * @type {OnionSpec}
 */
export const waxwingSpec = {
  rings: [
    [layer('Domain', 'syntax, types, IRs', [])],
    [layer('Features', 'resolve, check, specialize', ['Domain'])],
    [layer('Format', 'lex, parse, Go, diagnostics',
      ['Domain', 'Features'])],
    [layer('Runtime', 'Node ports, the only FFI',
      ['Domain', 'Features', 'Format'])],
    [layer('Program', 'compile, commands, main',
      ['Domain', 'Features', 'Format', 'Runtime'])]
  ],
  caption: 'Every import points inward, to the same layer or one inside '
    + 'it; scripts/structure.mjs checks this on the compiler\'s module '
    + 'graph. Domain, Features and Format are pure: they use a short '
    + 'allowlist of core libraries and no Effect. Runtime holds the only '
    + 'foreign code. Program composes the phases and runs commands over '
    + 'the Domain.Host ports, so tests pass fake hosts.',
  title: 'Layers of the Waxwing compiler: Domain at the center, then '
    + 'Features, Format, Runtime and Program; imports point inward'
};

/**
 * Each layer's directory mapped to the directories it may import.
 * @param {OnionSpec} spec
 * @returns {Record<string, ReadonlyArray<string>>}
 */
export const layerTable = spec => {
  const layers = spec.rings.flat();
  const dirOf = name => {
    const found = layers.find(candidate => candidate.name === name);
    if (found === undefined)
      throw new Error(`onion: ${name} is imported but is not a layer`);
    return found.dir;
  };
  return Object.fromEntries(layers.map(each =>
    [each.dir, each.imports.map(dirOf)]));
};

const centerRadius = 70;
const splitWidth = 96;
const ringWidth = 50;
const margin = 20;
const legendGap = 60;
const legendWidth = 300;
const entryHeight = 52;
const lineHeight = 17;
const captionChars = 44;
const legendTop = 40;
const captionGap = 24;
const labelLift = 8;
const ringLabelLift = 6;
const noteDrop = 16;
const arrowInset = 8;
const arrowOutset = 6;
const colorCount = 5;

/** A number as the SVG writes it: two decimals, trailing zeros dropped. */
const num = n => n.toFixed(2).replace(/\.?0+$/, '');

/** Text with the five XML-special characters escaped. */
const escapeXml = text => text.replace(/&/g, '&amp;')
  .replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/** Words joined into lines of at most `width` characters. */
const wrap = (text, width) =>
  text.split(/\s+/).filter(word => word !== '').reduce((lines, word) => {
    const last = lines[lines.length - 1];
    return last !== undefined && last.length + 1 + word.length <= width
      ? [...lines.slice(0, -1), `${last} ${word}`]
      : [...lines, word];
  }, []);

const style = ['',
  '    text { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", '
    + 'Helvetica, Arial, sans-serif; fill: #1f2328; }',
  '    .name { font-size: 15px; font-weight: 600; }',
  '    .note, .small { font-size: 12px; fill: #59636e; }',
  '    .ring { stroke: #59636e; stroke-width: 1.5; }',
  '    .planned { stroke-dasharray: 6 5; }',
  '    .divider { stroke: #59636e; stroke-width: 1.5; }',
  '    .arrow { stroke: #1f2328; stroke-width: 2; fill: none; }',
  '    .arrowhead { fill: #1f2328; }',
  '    .f0 { fill: #ddf4ff; }',
  '    .f1 { fill: #dafbe1; }',
  '    .f2 { fill: #fff8c5; }',
  '    .f3 { fill: #ffeff7; }',
  '    .f4 { fill: #f6f8fa; }',
  '    @media (prefers-color-scheme: dark) {',
  '      text { fill: #f0f6fc; }',
  '      .note, .small { fill: #9198a1; }',
  '      .ring, .divider { stroke: #9198a1; }',
  '      .arrow { stroke: #f0f6fc; }',
  '      .arrowhead { fill: #f0f6fc; }',
  '      .f0 { fill: #0d2a4a; }',
  '      .f1 { fill: #12361f; }',
  '      .f2 { fill: #3a3210; }',
  '      .f3 { fill: #3b1d33; }',
  '      .f4 { fill: #1e2530; }',
  '    }'].join('\n');

/** Refuses a spec the drawing cannot show. */
const checkSpec = spec => {
  if (spec.rings.length === 0) throw new Error('onion: no rings');
  if (spec.rings.some(ring => ring.length < 1 || ring.length > 2))
    throw new Error('onion: each ring holds one or two layers');
  layerTable(spec);
};

/** Each ring's outer radius, center first; a split ring is wider. */
const radiiOf = rings => rings.reduce((acc, ring, i) => {
  const inner = i === 0 ? 0 : acc[i - 1];
  const width = i === 0 ? centerRadius
    : ring.length === 2 ? splitWidth : ringWidth;
  return [...acc, inner + width];
}, []);

/** The geometry every part of the drawing shares. */
const geometryOf = spec => {
  const radii = radiiOf(spec.rings);
  const outer = radii[radii.length - 1];
  const cx = margin + outer;
  return {
    rings: spec.rings, radii, outer, cx, cy: cx,
    radius: ring => radii[ring] ?? 0,
    inner: ring => (ring === 0 ? 0 : radii[ring - 1]),
    legendX: cx + outer + legendGap
  };
};

/** One ring's filled circle, dashed when any of its layers is planned. */
const circle = g => ring => {
  const planned = g.rings[ring].some(each => each.planned);
  return `<circle class="ring f${ring % colorCount}`
    + `${planned ? ' planned' : ''}" cx="${num(g.cx)}" cy="${num(g.cy)}" `
    + `r="${num(g.radius(ring))}"/>`;
};

/** A layer's name and note, centered at (x, y). */
const label = (x, y, each) =>
  `<text x="${num(x)}" y="${num(y)}" text-anchor="middle">`
  + `<tspan class="name" x="${num(x)}">${escapeXml(each.name)}</tspan>`
  + `<tspan class="note" x="${num(x)}" dy="${noteDrop}">`
  + `${escapeXml(each.note)}${each.planned ? ' (planned)' : ''}`
  + '</tspan></text>';

/** The labels of one ring: one at its top, or one in each half. */
const ringLabels = g => ring => {
  const layers = g.rings[ring];
  const mid = (g.radius(ring) + g.inner(ring)) / 2;
  if (layers.length === 2)
    return layers.map((each, i) =>
      label(g.cx + (i === 0 ? -mid : mid), g.cy - labelLift, each));
  return layers.map(each => label(g.cx,
    ring === 0 ? g.cy - labelLift : g.cy - mid - ringLabelLift, each));
};

/** The vertical line that splits a two-layer ring. */
const divider = g => ring => {
  const line = (from, to) => `<line class="divider" x1="${num(g.cx)}" `
    + `y1="${num(from)}" x2="${num(g.cx)}" y2="${num(to)}"/>`;
  return line(g.cy - g.radius(ring), g.cy - g.inner(ring))
    + line(g.cy + g.inner(ring), g.cy + g.radius(ring));
};

/** The arrow from the outer ring toward the center: imports point in. */
const arrow = g => {
  const d = Math.SQRT1_2;
  const from = g.outer - arrowInset;
  const to = g.inner(Math.min(1, g.rings.length - 1)) + arrowOutset;
  return `<line class="arrow" x1="${num(g.cx + from * d)}" `
    + `y1="${num(g.cy + from * d)}" x2="${num(g.cx + to * d)}" `
    + `y2="${num(g.cy + to * d)}" marker-end="url(#head)"/>`;
};

/** The legend, outermost layer first: each name and what it imports. */
const legend = (g, flat) => flat.flatMap((each, i) => {
  const y = legendTop + i * entryHeight;
  const imports = each.imports.length === 0
    ? 'nothing' : each.imports.join(', ');
  return [
    `<text class="name" x="${num(g.legendX)}" y="${num(y)}">`
      + `${escapeXml(each.name)}</text>`,
    `<text class="small" x="${num(g.legendX)}" y="${num(y + lineHeight)}">`
      + `imports ${escapeXml(imports)}</text>`
  ];
});

/** The caption lines under the legend. */
const captionText = (g, lines, top) => lines.map((line, i) =>
  `<text class="small" x="${num(g.legendX)}" `
  + `y="${num(top + i * lineHeight)}">${escapeXml(line)}</text>`);

/** The opening tags: the SVG element, title, style and arrowhead. */
const header = (spec, width, height) => [
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${num(width)} `
    + `${num(height)}" width="${num(width)}" height="${num(height)}" `
    + 'role="img" aria-labelledby="t">',
  `<title id="t">${escapeXml(spec.title)}</title>`,
  `<style>${style}\n  </style>`,
  '<defs><marker id="head" viewBox="0 0 10 10" refX="9" refY="5" '
    + 'markerWidth="8" markerHeight="8" orient="auto"><path '
    + 'class="arrowhead" d="M 0 0 L 10 5 L 0 10 z"/></marker></defs>'
];

/**
 * The SVG for a spec, as text ending in a newline.
 * @param {OnionSpec} [spec]
 * @returns {string}
 */
export const renderOnion = (spec = waxwingSpec) => {
  checkSpec(spec);
  const g = geometryOf(spec);
  const flat = [...spec.rings].reverse().flat();
  const lines = wrap(spec.caption, captionChars);
  const captionTop = legendTop + flat.length * entryHeight + captionGap;
  const width = g.legendX + legendWidth;
  const height = Math.max(2 * (g.outer + margin),
    captionTop + lines.length * lineHeight + margin);
  const indices = spec.rings.map((_, i) => i);
  return [
    ...header(spec, width, height),
    ...[...indices].reverse().map(circle(g)),
    ...indices.filter(i => i > 0 && spec.rings[i].length === 2)
      .map(divider(g)),
    ...indices.flatMap(ringLabels(g)),
    ...(spec.rings.length > 1 ? [arrow(g)] : []),
    ...legend(g, flat),
    ...captionText(g, lines, captionTop),
    '</svg>',
    ''
  ].join('\n');
};

if (process.argv[1] === fileURLToPath(import.meta.url))
  process.stdout.write(renderOnion());
