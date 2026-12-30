// The differential's units: which function runs on which table, with
// which fixed parameter. A unit's cases are its table (unary) or the
// table's pairs, left outer (binary), in that order on both sides.
// The counts below were written down before any verdict was read, and
// are checked here.
//
// Amendments to D5 (each a narrowing, measured on kernel `decide` over
// synthetic tables before running; about 0.35 ms a pair and 2 ms a
// written row of three labels, Lean 4.35, this machine):
// - N1, binary row functions (rowEqual, consumed, framed): D5's rows
//   of ≤3 labels give 3770² ≈ 14.2 million pairs a reading, about 80
//   minutes each. They run on P1 (every label of the 27, alone, 3136
//   pairs), P2 (≤2 labels over six shapes, 7396) and P3 (≤3 labels
//   over three, 6400) instead.
// - N2, consumed: all 13 sites run on P1; P2 and P3 run at one site
//   per distinct reading (five), since a site enters `consumed` only
//   through its reading.
// - N3, framed: the frame and own mark range over all nine pairs of
//   D5 marks on P1 with C unowned; owned C on P1 with (f, own) = (M, N)
//   and (N, N); P2 and P3 with own N, f N or J{a}, C unowned.
// - N4, samePTy: T1 (heads, arguments and marks, 44 types) and T2 (R
//   and C over Q, 72 types) instead of every ground handler type.
// - N5, every function: user-effect labels in rows (effect 0 and
//   Console) take no arguments, except in P1, which also holds
//   `E0(Int)` and `E0(Bool)` at every D5 mark (owner ruling,
//   2026-12-11), so the arguments readings of rowEqual, consumed and
//   framed meet a user effect whose one key carries two payloads.
//   Console never takes an argument, and U, P2 and P3 hold no
//   `E0(Int)`. T1's handler types, whose own labels take up to two
//   arguments, are outside N5. D5 fixes no arity; elsewhere the
//   arguments readings are exercised through `Fail`'s payloads
//   (extension D). Reason: each argument choice multiplies the label
//   alphabet (with ≤1 argument over Int and Bool on both effects, 12
//   labels become 24 and D5's rows 3770 become 28,850).
// - N6, framed: the installed handler is fixed to effect 0 with no
//   arguments, and an owned C always has R = ⟨⟩. `framed` reads only the
//   handler's mark and its clause row (Sites.purs `installCheck`), so
//   these parts never reach it; varying them would multiply the framed
//   units without reaching a new line of `framed`.
// - N7, handlerLitCheck: the record's R, C and its one clause row are
//   the same effect variable, bound to the row under test. The check
//   reads only the clause rows and the literal's own mark (Sites.purs
//   `handlerLitCheck`: R and C are judged by the clause rows'
//   consumptions), and over several clause rows its verdict is the
//   conjunction of one check per row, so one row per case reaches all
//   of it; HandlerLitOK is that one row's check.
// - N8, records: implements records statement N7 (docs/plans/
//   2026-12-12-effects-statements-records.md, Part 1.4), replacing X22's
//   records differential. It reaches the `tyEqB` record arm, `typeHead`'s
//   record arms and `keyW` on record payloads against the compiled code;
//   `wkTy` is not reached, since no transcribed function calls it (it enters
//   only through Keyed.lean's well-keyedness of obligations; N8a adds it).
//   Two tables (grammar.mjs): R, 29 record types (empty, closed, open,
//   duplicate labels, fields and tails out of order, nested to three levels,
//   arrow fields with a closed or labeled row, hole tails, and Int), and PR,
//   the 86 rows of at most two of six `Fail` labels with a record payload
//   (closed, open, empty; one key with two payloads; equal payloads written
//   in two orders). Units: samePTy on R (841 cases); rowEqual's three
//   readings on PR (7396 each); consumed at the five representative sites on
//   PR (7396 each, N2's reason): 9 units, 60,009 cases. Labels are numbered
//   in String order and tails in `Ord Var` order (X25, X26; lean.mjs).
//   Kernel `decide` measured on synthetic counts over the same tables before
//   any verdict was read: R pairs 0.7 s and 0.5 GB with Lean's start; one PR
//   rowEqual reading 3.9 s and 1.5 GB; one PR consume site 3.0 s and 1.1 GB.
//   Eight labels (146 rows) cost 11.5 s and 3.5 GB a reading, so the
//   alphabet keeps six.
// - N8a, added after N8's verdicts were read (review of N8, owner
//   approval 2026-12-13): (i) R gains three record types with a type
//   hole inside an arrow field, as its parameter (holes 0 and 1) or
//   its result (29 to 32 types, 1024 cases). An effect-row hole inside
//   the arrow cannot be reached: `tyEqB` compares `Ty`, whose rows end
//   in `Tail` (closed or rigid), so the code's `PTailHole` has no Lean
//   counterpart on this path; it exists only in the hole-bearing types
//   of Built.lean, which reach `tyEqB` only after settling. (ii) A new
//   family, wellKeyed, compares Types.lean `wkTy` with the code's I3 (j)
//   check, no keyless `Fail` in MalformedTerms.purs `keyedParts` (lines
//   65-70) by `keylessFail` (lines 89-93), on W, 8 hole-free types
//   (grammar.mjs), one unit, 8 cases. Hole encoding: hole tails and
//   holes are Hole.purs `holeVar`, checked by test/effects-differential-
//   records.test.mjs; the N8 verdicts did not move under that change.
//   Order of work, stated plainly: W's eight verdicts were printed once
//   while wiring the runner, before this note was written; W was not
//   changed after. Cost is from the build: the new data are small
//   (1024 + 8 cases) beside N8's.
// - N9, data types and recorded types (BACKLOG FX037): stated, with
//   its units and what it leaves out, at the head of
//   grammar-recorded.mjs, committed before any verdict was read.
// The unary functions (grouped, deferCheck, entryCheck,
// handlerLitCheck) run on every D5 row under N5, plus extension rows.
import { headTypes, marks, oneLabel, recordRows, recordTypes,
  representativeSites, rowTypes, sites, sixTerms, threeLabels, twoLabels,
  unaryRows, wellKeyedTypes } from './grammar.mjs'
import { dataRows, dataTypes, recordedTypes }
  from './grammar-recorded.mjs'

/** The tables, by their Lean names, with their stated sizes. */
export const tables = {
  terms: { items: sixTerms, size: 6, sort: 'Term' },
  unaryRows: { items: unaryRows, size: 4382, sort: 'ERow' },
  oneLabel: { items: oneLabel, size: 56, sort: 'ERow' },
  twoLabels: { items: twoLabels, size: 86, sort: 'ERow' },
  threeLabels: { items: threeLabels, size: 80, sort: 'ERow' },
  headTypes: { items: headTypes, size: 44, sort: 'Ty' },
  rowTypes: { items: rowTypes, size: 72, sort: 'Ty' },
  recordTypes: { items: recordTypes, size: 32, sort: 'Ty' },
  wellKeyedTypes: { items: wellKeyedTypes, size: 8, sort: 'Ty' },
  recordRows: { items: recordRows, size: 86, sort: 'ERow' },
  dataTypes: { items: dataTypes, size: 22, sort: 'Ty' },
  dataRows: { items: dataRows, size: 62, sort: 'ERow' },
  recordedTypes: { items: recordedTypes, size: 94, sort: 'MTy' }
}

for (const [name, table] of Object.entries(tables))
  if (table.items.length !== table.size)
    throw new Error(`table ${name}: ${table.items.length} items, `
      + `stated ${table.size}`)

const markName = mark => typeof mark === 'string' ? mark.toLowerCase()
  : 'j'
const pairTables = ['oneLabel', 'twoLabels', 'threeLabels']
const short = { oneLabel: 'p1', twoLabels: 'p2', threeLabels: 'p3',
  recordRows: 'pr', dataRows: 'dr' }

const unaryUnits = [
  { name: 'grouped', family: 'grouped', table: 'unaryRows' },
  { name: 'defer', family: 'defer', table: 'unaryRows' },
  { name: 'entry', family: 'entry', table: 'unaryRows' },
  ...marks.map(own => ({ name: `handlerLit_${markName(own)}`,
    family: 'handlerLit', table: 'unaryRows', own }))
]

const rowEqualUnits = ['withMarks', 'marksIgnored', 'bare'].flatMap(
  reading => [...pairTables, 'recordRows', 'dataRows'].map(table => ({
    name: `rowEqual_${reading}_${short[table]}`, family: 'rowEqual',
    table, pairs: true, reading })))

const consumeUnit = (site, table) => ({
  name: `consume_${site}_${short[table]}`, family: 'consume', table,
  pairs: true, site })
const consumeUnits = [
  ...sites.map(site => consumeUnit(site, 'oneLabel')),
  ...representativeSites.flatMap(site => ['twoLabels', 'threeLabels']
    .map(table => consumeUnit(site, table))),
  ...representativeSites.map(site => consumeUnit(site, 'recordRows'))
]

const framedUnit = (frame, own, ownership, table) => ({
  name: `framed_${markName(frame)}_${markName(own)}_${ownership}_`
    + short[table], family: 'framed', table, pairs: true, frame, own,
  ownership })
const framedUnits = [
  ...marks.flatMap(frame => marks.map(own =>
    framedUnit(frame, own, 'unowned', 'oneLabel'))),
  framedUnit('M', 'N', 'owned', 'oneLabel'),
  framedUnit('N', 'N', 'owned', 'oneLabel'),
  ...['N', { join: [0] }].flatMap(frame => ['twoLabels', 'threeLabels']
    .map(table => framedUnit(frame, 'N', 'unowned', table)))
]

/** Every unit, grouped by the Lean data file that holds it. */
export const files = {
  Marks: [{ name: 'holds', family: 'holds', table: 'terms', pairs: true },
    { name: 'sameTerm', family: 'sameTerm', table: 'terms',
      pairs: true }],
  Unary: unaryUnits,
  RowEqual: rowEqualUnits,
  Types: [
    { name: 'samePTy_t1', family: 'samePTy', table: 'headTypes',
      pairs: true },
    { name: 'samePTy_t2', family: 'samePTy', table: 'rowTypes',
      pairs: true },
    { name: 'samePTy_rec', family: 'samePTy', table: 'recordTypes',
      pairs: true },
    { name: 'samePTy_data', family: 'samePTy', table: 'dataTypes',
      pairs: true }],
  Consume: consumeUnits,
  Framed: framedUnits,
  WellKeyed: [{ name: 'wellKeyed_w', family: 'wellKeyed',
    table: 'wellKeyedTypes' },
  { name: 'wellKeyed_data', family: 'wellKeyed', table: 'dataTypes' }],
  Recorded: [{ name: 'equal', family: 'equal', table: 'recordedTypes',
    pairs: true },
  { name: 'failConcrete_settled', family: 'failConcrete',
    table: 'recordedTypes', settled: true },
  { name: 'failConcrete_written', family: 'failConcrete',
    table: 'recordedTypes', settled: false }]
}

/** A unit's cases, in the order both sides use. */
export const casesOf = unit => {
  const items = tables[unit.table].items
  return unit.pairs ? items.flatMap(left => items.map(right =>
    [left, right])) : items
}
