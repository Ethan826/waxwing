# Engineering guidance and actual enforcement

AGENTS.md is normative. CLAUDE.md is a pointer, so rules are not duplicated.
The verification command is npm run verify. scripts/build.mjs removes the
output of every workspace module before building, so each build recompiles
them and a promoted strict warning fails every build (F004 fixed; dependency
output stays cached). Via scripts/build-prune.mjs it also removes output of
workspace-prefixed modules whose source was deleted (F006;
test/build-prune.test.mjs). scripts/strict-rebuild.mjs, run by verify,
proves the recompile.
Never obtain green results by suppressing a gate, weakening an assertion, or
adding a bypass allowlist.

## Automated now

- pinned PureScript/Spago, purs-tidy formatting, strict warnings, pedantic
  packages, dependency lock, Unicode PureScript punctuation and 80 columns;
- 80 columns in every .md, .mjs, .js and .wxw file (code points), tracked
  or untracked and not ignored (a new file counts before it is committed;
  the user's own untracked docs/writing/ is left out), enforced by
  scripts/width.mjs, which verify runs after the structure gate;
  test/width.test.mjs pins the rules. Exempt: Markdown table rows; ATX
  headings (a heading is one line); outside code fences, a line that is one
  token or one whole `[text](target)` link; inside a fence, a bare URL line;
  and skipped files: .agents/, .claude/skills/, docs/patches/, bootstrap/
  snapshots, editors/vscode/snapshots/ (generated) and lock files. Wrap
  with continuation lines; never reword. Generated JSON is not scanned;
- 250 physical lines for maintained PureScript/JS source, tests, and tools;
  final newlines, textual escape/suppression checks (conservative, includes
  text inside comments/strings; checker fixture strings are assembled);
- clock gate (scripts/structure-clocks.mjs, clock-scan.mjs, in
  checkStructure; policy in "Verification contract" below). Decided on
  acorn's parsed tree (`parse` only; docs/dependencies.md): `performance.now`,
  `.timeOrigin`, `.mark`, `.measure`, `globalThis.performance`, imports of
  `node:perf_hooks`/`perf_hooks`, `Date.now`, every zero-argument
  `new Date()` (stored values included; a labeled amendment; `new Date(x)`
  with arguments reads no clock and is outside the rule),
  `process.hrtime`(`.bigint`), `process.uptime`, `process.cpuUsage`,
  `process.resourceUsage`, `Temporal.Now`, `Date()` without `new`,
  `os.uptime` (named or via an imported `os`),
  `console.time`/`timeEnd`/`timeLog`, imports
  of test/go-timed.mjs, test/growth.mjs or test/timing.mjs, and aliases by
  destructuring, assignment of the object or `.bind` followed in source
  order. `global.` reads as `globalThis.`. Bindings are tracked by lexical
  scope (Program, function and parameters, block, catch clause, loop head;
  `var` hoists to its function), so a local `console` hides that root only
  in its own scope. Every read must match a use in
  test/fixtures/timing-inventory.json (file, form, exact source line,
  count) whose category the file's scope allows, and each entry is checked
  against its own file whether or not a scope reaches it, so a stale or
  widened one fails. Floors on the files scanned stop an empty scan from
  passing; test/clock-gate.test.mjs, test/clock-scope.test.mjs and
  test/clock-inventory.test.mjs hold the must-fail, must-pass and near-miss
  fixtures. Blind spots are listed under the policy below. verify also
  prints one conditions line (commit from `git describe --always --dirty`,
  time, 1-minute load, power source, and untracked non-ignored files when
  there are any; `unavailable (reason)` for any value the host cannot give)
  before each test phase (scripts/verify-conditions.mjs); `npm run perf`
  prints the same line first. Beside it verify prints one schedule line
  (scripts/verify-schedule.mjs): test files at once, regression jobs and
  free memory. WAXWING_VERIFY_TEST_CONCURRENCY=<n> bounds the parallel
  phase's test files (unset keeps Node's default); it is validated before
  the build and changes scheduling only, never which files run. On this
  shared machine run verify with it at 2 and WAXWING_REGRESSION_JOBS=1;
- trace gate (scripts/structure-trace.mjs, in checkStructure; tranche 2
  Task 7, dossier §18.155 (4)): inference never reads the live-value
  trace. Decided on each src module's CST (tools/style/src/Style/Trace.purs,
  language-cst-parser, as the style gate): a use of the record label
  `trace` (accessor, update, literal field or pun, record pattern) only
  in Scheme `start`, DeclarationUse `traced`, Apply `appliedAt` and
  `pipedAt`, Clauses `file`, Defer `checkDefer`, Install `install` and
  Function `checkFunction`, in pinned counts; Check/Trace exports `Trace`
  without its constructor; no instance of any class on `Trace`; `finish`
  imported by Check/Function alone, not re-exported; Check/Trace/Types
  imported by Check/Trace alone; Check/Trace's export list exactly the
  reviewed one (`traceExports`: the type, `emptyTrace`, the six recorders,
  `finish`, `module Features.Check.Trace.Types`), so a new function taking
  a `Trace` fails until reviewed. An unparsed module fails, and a floor on
  modules read stops an empty scan. test/structure-trace.test.mjs holds the
  must-fail and near-miss probes. Blind spots: the gate keys on the label,
  not the type, so an unrelated record's `trace` outside the allowlist is
  a false positive and a same-count swap inside an allowlisted declaration
  a false negative; the allowlist will also list readers of the finished
  `Traced` as the read-back adds them (reviewed entries); a label reached
  through a type-level string, or code outside src/, is not seen;
  Check/Function's exports are not pinned, so a wrapper of `finish`
  exported from it would pass. Inertness and coverage
  (test/r0-t2-trace-inert.serial.test.mjs): per corpus declaration,
  `recheck` less its trace equals the no-collection baseline's digest
  (test/fixtures/r0/t2-trace-inert.json, built from the fixture's commit
  with scripts/r0-t2-trace-removal.mjs, whose edits must each match once),
  and the finished and raw traces' entry counts per kind are pinned. A
  corpus re-pin moves both the digests' key set and the counts: the
  fixture records the corpus manifest's SHA-256 and the test fails naming
  the re-pin, `node scripts/r0-t2-trace-inert-pin.mjs <scratch dir outside
  the worktree>` (src committed; the baseline must collect nothing), a
  reviewed change whose digest diff must be explained; a new recorder
  needs its removal edit first;
- body-row gate (scripts/structure-rows.mjs, in checkStructure;
  docs/plans/2026-12-27-e10-body-rows.md): the declarations that write the row
  a body is checked in (the record label `current`) or that generation records
  it in (`ambient`, and uses of `enter`, `ambientAt` and the constructor
  `AmbientAt`) are a fixed list with counts, read from each src module's CST
  (tools/style/src/Style/Rows.purs). A new writer fails until it has a
  must-fail program and a planted fault of its own (test/e10-probes.mjs,
  scripts/regression-r0-e10.mjs). Blind spots: a row passed under another name,
  and a listed writer that writes a wrong row, which the planted faults cover.
  test/structure-rows.test.mjs holds the probes;
- purs graph parses imports; the five-layer gate (Domain, Features, Format,
  Runtime, Program; docs/plans/2026-10-07-five-layers-design.md) rejects
  unlayered modules and imports of a later layer, restricts Domain, Features
  and Format to the core library allowlist (no Effect, Unsafe or Partial),
  and gives each internal IR its own importer allowlist (since P001
  Task 1): only Features.Check* and Features.Specialize* import
  Domain.Checked.Internal, and only Features.Specialize* and Format.Go*
  import Domain.IR.Internal, as does Domain.IR.Parts, its split-off
  helpers (scripts/structure-modules.mjs `internalModules`;
  test/structure.test.mjs pins both directions). Since R0 Task 1.1 two
  token modules follow the same pattern. Domain.Verdict.Internal (the
  constructors of `Valid`, `Refuted`, `NonForced`,
  `ForcednessEvidence`) is imported only by Domain.Verdict and the
  trusted checkers Features.Check.Strategy.Substitution,
  Features.Check.Refute.Rules and Features.Check.Admit.Forcedness.Check
  (exact names; `Decide`, `Strategy.Online`, `Strategy.ReadBack` and
  `Refute.Counter` are refused). Domain.Recorded.Internal (the
  constructor of `RecordedProblem`) is imported only by
  Domain.Recorded and modules matching
  `^Features\.Check\.Generate(\.|$)`. Since R0 Task 5.1 two more
  token modules follow it: Domain.Verdict.Theorem.Internal (the
  constructor of `TheoremRef`) is imported only by Domain.Verdict and
  Features.Check.Refute.Theorems, the hidden registry, and
  Features.Check.Refute.Rules.Internal (the constructor of `SoundRule`)
  only by Features.Check.Refute.Rules. Refute.Theorems is itself
  importable only by Refute.Rules (a graph rule), and Rules' import of
  it must name `TheoremRef` without constructors: an explicit list, no
  `hiding`, nothing in parentheses after `TheoremRef`
  (`theoremImportFindings`, a source scan of every src module's import
  of Theorems, since purs graph sees modules only;
  test/structure.test.mjs). The scan is defence in depth with the
  compiled re-export check, not a guarantee: it reads source text only.
  Tests mint either token through the
  Internal module's compiled JS (test/r0-stubs.mjs). A public module
  re-exports its Internal module's types alone (`import X.Internal (T,
  …) as Exports` with `module Exports`), and no module re-exports a
  constructor from any of them. Domain.Recorded also exports `fields ∷
  RecordedProblem → Fields`, the record a constructor-less view
  returns (R0 Task 3.1, ruling R4): every module reads the problem,
  only generation builds it. purs graph sees neither re-exports nor
  inlined constructors, and source forms vary (comments, layout,
  aliases, line endings), so two checks read the compiler's output
  after the build (scripts/structure.mjs). `reexportFindings`: purs
  0.15.16 emits a re-exported value as `export { … } from
  "../M/index.js"` and a type as nothing, so any such statement from a token
  Internal module is a finding. `importFindings`: purs inlines a constructor
  into its client, so a module that uses one through an operator alias
  (`infix 4 Valid as <!>`) or a re-export imports the Internal
  module's JS though its source does not; only the allowed importers
  above may import that JS (the public re-exporters are among them).
  So no module outside the allowed importers imports a token Internal
  module's compiled JS, and no module re-exports from it. purs itself
  accepts both routes, so the checks are needed (docs/findings.md,
  "The verdict token boundary"); test/structure-r0.test.mjs pins each
  direction. Since R0 Task 7.1a, D1's rules E1-E6
  (docs/plans/r0-generation-continuation.md §3.1) are in the same
  tables (scripts/structure-modules.mjs): E1 Domain.Elaborating.Build,
  E2 Domain.Elaborating.Internal, E3 every Features.Check.Generate.*
  module by pattern, E4 Features.Check.Generate.Elab.Internal, E5
  Domain.Verdict.Judged.Internal, and S10 (no Runtime module imports
  Domain.Elaborating* or Features.Check.Generate*). Elaborating's and
  Judged's Internal modules are token modules; Generate.Elab.Internal is
  not, since every client of `Elab` or `Gen` imports its instance
  dictionaries' JS. E6 is read from the source (scripts/structure-elab.mjs):
  a `module X` export that reaches a restricted module must bind only
  `import P (T₁, …) as X` of bare types from the paired Internal module
  (or a stated exception), and the export lists of the D1 modules are
  pinned; test/r0-elab-rules.test.mjs has a case per rule and T10's
  import-closure check. Automated: all of these. Review convention: a
  change to a pin. Threat model: the allowed importers are trusted and other
  modules are not. A module outside them cannot reach a token
  constructor through source imports, compiled imports or re-exports,
  or FFI JS that names a token Internal module (`foreignFindings` scans
  src/**/*.js and output/<M>/foreign.js; a path built at run time
  evades this textual scan, so FFI stays in Runtime and is reviewed).
  A compiled token is plain JS (a newtype is erased), so any value of
  an arbitrary type forges one without its constructor, whichever way
  the module reaches the token types (a re-export, a synonym, a
  polymorphic helper). Threat model: these rules stop accidental
  construction of a trusted verdict outside the trusted modules.
  Deliberate use of library partiality (a function that returns
  `undefined` at any type without throwing, such as `Data.Array`'s
  `unsafeIndex` out of bounds) is out of scope and left to review. The
  rules are on the primitives (scripts/forgery.mjs).
  `coercionFindings`: no src module outside a reviewed allowlist
  (empty) depends on a module in `forgingModules`: Unsafe.Coerce and
  Record.Unsafe, which coerce, and the library `*.Internal` modules
  whose exported constructors bypass an invariant
  (Data.Array.NonEmpty.Internal, where `foldl1` on an empty array
  returns `undefined`; Data.String.NonEmpty.Internal;
  Data.Map.Internal). The set is surveyed over the installed packages;
  a new or upgraded package fails test/structure-forgery.test.mjs until
  the survey is redone. `foreignSurfaceFindings`: a src module may have
  a foreign module (src/<path>.js or output/<M>/foreign.js) or a
  `foreign import` only if scripts/foreign-surface.json pins it
  (Runtime.Node today) with its signatures and the SHA-256 of its whole
  .purs and .js, so neither a synonym a signature names nor the JS body
  can change unnoticed. A new FFI module, a changed signature or file,
  a stale pin, or a `foreign` the reader cannot delimit (not at column
  0, or a comment inside the declaration) fails; `node
  scripts/foreign-surface-pin.mjs` re-pins as a reviewed change.
  An allowed importer can build tokens, so everything it exports is
  trusted surface: scripts/trusted-surface.json pins its source export
  list (operator aliases, value wrappers) and its compiled `export { … }`
  names (instance dictionaries, which no export list shows). Any
  difference, an allowed importer with no entry, or a header outside
  the small form the parser reads (no comments or CR in the header)
  fails the check; `node scripts/trusted-surface-pin.mjs` re-pins, and
  a re-pin is a reviewed change (test/structure-surface.test.mjs). The
  pin catches new surface only: a pinned name whose body, type or
  instance class changes (a repurposed value, a swapped instance under
  the same dictionary name) passes it. So every diff to an allowed
  importer needs token review, whether or not the pin moves.
  scripts/structure-modules.mjs `pinnedSurfaces` adds modules pinned the
  same way that import no token module; the comment above the list
  gives each one's reason. They are A2's
  `Domain.Verdict.EffectPackage.Types` (whose only importers are the
  facade and its Internal), `Features.Check.Decide.Reading` and
  `.Reason`, the A2 lane modules under
  `Features.Check.Strategy.Effects` that `complete` and `validate`
  compose (Consume, Dependency, Equal, Forced, Handler, Judged,
  Malformed, MalformedTerms, Package, Record, RecordCompanions,
  RecordDuplicates, RecordEntries, RecordRefs, Rows, Sites, Term,
  Validate), and
  `Features.Check.Strategy.Witness`. Record shapes there are type
  synonyms, which neither export list shows, so a changed field moves
  no pin.
  Review-required trusted surface, since `Valid`'s soundness rests on
  all of these (test/structure-trusted.test.mjs pins this list and the
  header marker in each module). Since Scope A (dossier §18.200) `Valid`
  carries one payload, the outside kinds its candidate exposes, which
  rule 1 reads; it carried none before:
  - `Features.Check.Strategy.Substitution`: mints `Valid` and
    `Certified`; G0's check; `substitutionOnly`, the non-minting
    comparator (§18.174); `validate`, A2's runner, returns a `Valid`
    without a `Certified` (dossier §18.145 (b)); and `certifyPackage`,
    the only code that constructs `Certified`, the online strategy's
    check since §18.170 (test/r0-minting-boundary.test.mjs).
  - `Features.Check.Strategy.Candidate`: `generic` and `under` define the
    candidate every judgement is taken under.
  - `Features.Check.Strategy.Atoms`: judges each `B` atom against `D`; an
    error here accepts a bad candidate.
  - `Features.Check.Strategy.Asked`: judges each `BQ` atom by the ground
    rule.
  - `Features.Check.Strategy.Exposed`: the outside kinds a candidate's
    substituted terms expose (Scope A's defensive check); an error here
    lets an out-of-scope application reach Solved.
  - `Features.Check.GroundRule`: the three-valued ground requirement rule
    `Asked` applies.
  - `Features.Check.Mentions`: decides which variables a type mentions, so
    which atoms are ground.
  - `Features.Check.Spine`: the arrow spine every atom judgement reads.
  - `Features.Check.Decide.Open`: `openAtom` picks the atoms the check
    skips; a wrong pick skips a real obligation.
  - `Features.Check.Entailed`: reduces a `BQ` atom through the entailed
    equalities.
  - `Features.Check.Entailed.Mgu`: the unifier that reduction uses.
  - `Features.Check.Entailed.Triangular`: the unifier's substitution
    in triangular form, read and back-substituted (BACKLOG R021).
  - `Features.Check.Entailed.Merge`: applies the unifier's substitution to a
    recorded type.
  - `Features.Check.Decide`: rule 1 blocks `Solved` while an atom is open.
  - `Features.Check.Decide.Shadow`: assembles the one detector `decide`
    uses.
  - `Features.Check.Decide.Reason`: `blocks` puts A2's record defect
    first (spec §6); a dropped block lets a defective problem be Solved.
  - `Features.Check.Decide.Reading`: reads each refusal as a decline or
    a refused candidate (spec §6); a wrong reading misroutes a refusal.
  - `Features.Check.Strategy`: `checked` takes the verdict's `Valid` and
    compilation from the check's `Certified` alone; a spec has no
    separate witness adapter (BACKLOG R026).
  - `Features.Check.Strategy.Online`: `certified` hands the certificate's
    effect package to `certifyPackage`, which validates it and builds the
    witness from the completed package; no other certificate field
    reaches the verdict or the witness. A read fault declines as
    `EffectsUnread`, and Online takes only `certifyPackage` and
    `certifyPackageSound` from Substitution (scripts/structure-online.mjs;
    docs/plans/r0-certify-package-argument.md).
  - `Features.Check.Strategy.Witness`: G0's adapter and Cov; the
    witness is built here (`witnessOf` for the package path), so a wrong
    binding is a wrong compilation.
    Its solved form is also A2's I3 check (i) over packages,
    `unsolvedKey`, through the one `outside` predicate (spec D9).
  - `Features.Check.Strategy.HoleContract`: decides which holes may stay
    to be defaulted; a wrong judgement admits a default that breaks an
    atom.
  - `Features.Check.Strategy.ReadBack.Type`: `settled` gives the hole
    defaults the check judges and `holesIn` the holes; they must be the
    defaults lowering applies.
  - `Domain.Verdict.Certified` and `Domain.Verdict.Certified.Internal`:
    the token that pairs `Valid` with its witness (BACKLOG R026).
  - `Domain.Verdict.EffectPackage`, `Domain.Verdict.EffectPackage.Internal`
    and `Domain.Verdict.EffectPackage.Types`: A2's effect package (spec
    §2.2) and the `Completed` token only `complete` builds (spec §2.4);
    the types are split from the facade because `Completed` wraps them.
  - `Features.Check.Strategy.Effects.Arity`: the declared arities as
    I3's check (k) and record check 5 read them (dossier §18.148 (1)):
    which applications conform, the bare spelling of a clause row's
    labels, and which recorded arities are valid; a wrong reading lets
    an undeclared effect or a malformed application in an unconstrained
    row through, or refuses the record's own bare C rows.
  - `Features.Check.Strategy.Effects.Complete`: `complete`, the one
    builder of `Completed`, gives the completed package whose hole
    numbers the witness and the hole contract share, and `settledOf` the
    package every obligation reads (spec §2.4).
  - `Features.Check.Strategy.Effects.Dependency`: Dep, the nodes connected
    to the forced tails by the recorded obligations, and `classify`, which
    turns a failed check into `RigidExact`, `ForcedTail` or an ordinary
    failure; a missed edge reports a dependent failure as ordinary, an
    extra edge an unrelated one as `ForcedTail` (spec §5.1).
  - `Features.Check.Strategy.Effects.Consume`: `consumeCheck` decides
    E2, `Consume` obligations, with Definition 4.2's exact counts last
    and alone marked as a limitation; a wrong reading lets an effect
    reach a handler or row that does not allow it (statements §4).
  - `Features.Check.Strategy.Effects.Equal`: `equalCheck` and `samePTy`
    decide E1, `Equal` obligations, by structural equality on the settled
    package, and report the failing check's place in spec §9's order.
  - `Features.Check.Strategy.Effects.Forced`: the forced ResultC tails F
    and their sources, which completion copies (spec §2.3, §2.4).
  - `Features.Check.Strategy.Effects.Handler`: `handlerEqual` is
    Definition 4.1 with rule J and `rowEqual` R-A's row equality; a wrong
    reading lets a handler value reach an installation with C or marks
    other than its type's (statements §4).
  - `Features.Check.Strategy.Effects.Judged`: the result types every A2
    obligation check returns. Every later Features.Check.Strategy.Effects
    module joins this list as it lands.
  - `Features.Check.Strategy.Effects.Malformed` and
    `Features.Check.Strategy.Effects.MalformedTerms`: I3 (spec §5 item
    3), the input package's domain and forms in the order (a)-(j), then
    (k), arity (§18.148 (1)); a check they miss lets a package outside
    the domain, an unknown or non-N mark, a two-sort hole, an unsolved
    image, a keyless `Fail` label or an undeclared or miscounted
    application reach completion and the obligations, which assume
    them.
  - `Features.Check.Strategy.Effects.Package`: `erase` gives the
    substitution G0 judges and must agree with generation's
    `recordedWith`; `settle` gives the defaults every obligation reads,
    which must be lowering's; `under` reads recorded types and marks
    through a package; `key` decides which labels match and when a `Fail`
    label is keyless (spec §2.2, §2.4, §2.5, §4.2).
  - `Features.Check.Strategy.Effects.Rows`: `grouped`, R-A's row normal
    form, decides which rows are equal up to scoped order; a wrong group
    makes E1 and E2 relate the wrong labels (spec §9).
  - `Features.Check.Strategy.Effects.Sites`: the site checks E4, E5,
    E6, E8 and E9 (`HandlerLit`, `Install`, `Defer`, `Entry`,
    `FailConcrete`); a dropped own-abort, frame or deferral demand lets
    a handler that may fail run where failure is not allowed, and E9
    decides which `Fail` payloads have a key (statements §4, spec §9).
  - `Features.Check.Strategy.Effects.Term`: `norm`, `holds` and
    `sameTerm` decide every mark edge and mark equality (statements §5).
  - `Features.Check.Strategy.Effects.Validate`: `prerequisites` (record
    validation, the first `Unsupported`, I3) and `judgeObligations`,
    each obligation in recorded order by its kind's check on the settled
    completed package, the first failure classified; a wrong order or
    package reports the wrong refusal or accepts a package a step should
    refuse (spec §4, §5). Strategy.Substitution's `validate` composes them
    with G0, completion and coverage.
  - `Features.Check.Strategy.Effects.Record`,
    `Features.Check.Strategy.Effects.RecordCompanions`,
    `Features.Check.Strategy.Effects.RecordEntries` and
    `Features.Check.Strategy.Effects.RecordRefs`: record validation (spec
    §4.1): the site table, the record's domains, forced-tail placement,
    the `Fail` invariant and the companion table (the consumptions or
    `UnframedInstall` each `Install`, `HandlerLit` and `Defer` requires,
    dossier §18.148 (2)), over every recorded entry in spec §5's order;
    a check they miss lets a generation defect reach the obligation
    checks, which trust the record.
    `Features.Check.Strategy.Effects.RecordArity` adds check 5, the
    recorded arities and every recorded application against them;
    `Features.Check.Strategy.Effects.RecordDuplicates` check 6, no entry
    repeated in the declaration lists `flexEff` and `positions`.
  - `Domain.Recorded.Atom`: its hand-written `Eq RTExpr` (`sameSpine`) is
    the equality G0's equation judgements, the hole contract and
    `elaborate`'s problem identity rest on.
  - `Domain.Recorded.Hole`: `holeVar`, `isHole` and `holeIndex` decide
    which variables are holes, for `settled` and for `build`'s images
    alike; a disagreement makes the judged sigma and the built IR differ.
  Modules of plain data whose instances are all derived are out of
  scope for this list (the review's ruling, 2026-10-24); a hand-written
  instance or function that a check rests on brings its module in.
  Review-required lowering boundary (BACKLOG R029; D1 spec §8.2 puts
  `build` and the witness adapter inside it): the code that turns a
  `Judged` solution into checked IR. A wrong step here lowers ill-typed
  IR from a correct verdict. test/structure-trusted.test.mjs pins this
  list and the marker, including every module of the generator family.
  - `Features.Check.Elaborate`: `elaborate`'s steps before `build`, and
    the only constructor of a successful `Elaboration`.
  - `Domain.Elaborating`, `Domain.Elaborating.Internal`,
    `Domain.Elaborating.Build` and `Domain.Elaborating.Types`: the sealed
    generator result, its read-only view, `build`'s one accessor and its
    faults.
  - `Domain.Verdict.Judged` and `Domain.Verdict.Judged.Internal`: the
    pairing of a problem with its solution (minted only by `decide`).
  - `Domain.Verdict.Witness`: what each binding means to `build`.
  - `Features.Check.Generate` and every module under it: generation
    builds both the recorded problem and the `build` closure, so its
    reads, images (Generate.Elab.Image) and label checks are lowering
    code.
  - Shared checker helpers generation reads (BACKLOG R030; each has
    hand-written logic a check or `build` rests on, and today's live
    checker uses them too): `Features.Check.Holes` and
    `Features.Check.Walk` (hole numbering in `build`'s output),
    `Features.Check.Implied` (the declared facts G0 judges against),
    `Features.Check.Tables` and `Features.Resolve.Builtin` (the
    signatures the recorded problem is built from), and
    `Features.Check.Functional`, `Features.Check.Nested`,
    `Features.Check.NestedArguments` and `Features.Check.Components`
    (which types hold functions, read by the static rules), and
    `Features.Check.Admitted` (Scope A's admitted heads, which narrow
    the `DataApplication` marker).
  The core allowlist (scripts/structure.mjs `coreLibraries`) is Prelude and
  Data.{Either, Maybe, Int, String, Foldable, Traversable} modules, plus
  exactly Data.Array and Data.Array.NonEmpty (F007: Data.Array.ST and its
  submodules are mutation and stay rejected, pinned by the same test file)
  and, since A003 Task 3b, exactly Control.Monad.Rec.Class, for `tailRecM`
  loops over long inputs (BACKLOG E002); test/structure.test.mjs pins that
  Control.Monad.ST, Control.Monad and near-miss names stay rejected. Since
  P001 Task 3 it also admits exactly Data.Map, Data.Set and Data.Tuple
  (packages ordered-collections and tuples), for the unifier's
  substitution; their submodules (Data.Map.Internal, Data.Set.NonEmpty,
  Data.Tuple.Nested) and Data.List stay rejected, pinned by the same file.
  Since Text v1 Task 2 it also admits exactly Data.Enum (package enums), for
  `toEnum`/`fromEnum` between Int and CodePoint in `\u{…}` decoding and Go
  literal escaping; Data.Char and Data.Enum.* stay rejected, pinned by the
  same file;
- no JS FFI files outside src/Runtime; all runtime capabilities live in
  Runtime and Program; Program.Command runs over the Domain.Host ports and
  may not import Effect or Runtime, so tests drive it with fake hosts;
- separate language-cst-parser style package rejects let-in, anonymous lambdas,
  Maybe/Either constructor cases (including record-building or guarded cases),
  and do-blocks directly in case/if branches; parse recovery fails the gate;
- the same CST gate keeps parser productions applicative (G001;
  tools/style/src/Style/Parser.purs): in Format.Parse and
  Format.Parse.{Literal, Pattern, Expression, Declaration, Type, Lambda,
  Block, Mark}
  it rejects every `do` block, the operators `>>=`, `=<<`, `>=>` and
  `<=<` (including sections such as `(>>=)`), and the names `bind`,
  `join`, `discard`, Prelude's `ap`, `ifM`, `whenM`, `unlessM` and
  `liftM1`, and Control.Bind's `bindFlipped`, `composeKleisli` and
  `composeKleisliFlipped`, plain,
  qualified or in backticks. Format.Parse.Grammar, which holds the
  Parser instances, and Format.Parse.Cursor, the token cursor beneath it,
  are exempt; fixtures in test/style.test.mjs pin both the rejected and the
  exempt modules. The gate is syntactic: an aliased or re-exported Bind
  under another name would pass it, which review must catch;
- only Format.Parse may run a parser (G001 Task 5, same CST gate): every
  other module that imports Format.Parse.Grammar or Format.Parse.Cursor
  must name its imports, without `run` or `initialState`; an open, `as`-only
  or `hiding` import of either module is rejected. Format.Parse.Grammar,
  which defines `run` and re-exports `initialState`, is exempt. Without
  this, a production could run a sub-parser and inspect its result, which
  is Bind by another route. Fixtures in test/style.test.mjs cover the
  rejected forms, the exempt modules and an ordinary named import;
- structured negative diagnostics (test/diagnostics.test.mjs, one row per
  code family with exact code, span and text), generated-Go snapshots
  (bootstrap/answer.go, bootstrap/shapes.go, bootstrap/text.go), positive
  build/run, seeded AST roundtrips and reference execution (nested and flat
  multi-arm matches), a brute-force coverage oracle with brute-forced
  inhabitedness over generated type systems (test/coverage.test.mjs), and
  fake-host command tests (test/program.test.mjs);
- `npm run verify` runs every test/*.test.mjs file (32 files, 302 tests at
  P001 Task 9, no skips; the list is read from the directory, never
  hand-kept) in one parallel `node --test` run, except the
  `test/*.serial.test.mjs` files, which it runs afterwards in a second
  run with `--test-concurrency=1` (scale tests that build `go` or run long
  Waxwing phases, so the parallel runner's own load cannot fail them; user
  decision 2026-10-09, FN001 Task 8). A new test that builds large Go
  programs takes the `.serial.test.mjs` suffix (review convention; the
  split by suffix is automated in scripts/verify.mjs). Since the
  verification contract (below), the time bounds those tests once held are
  in `*.perf.test.mjs` files, which verify excludes. The FX001 Task 11
  timing tests (now test/fx-scale.perf.test.mjs) follow one convention, a
  review convention, not an enforced rule: time the whole process after a
  warm-up run (which also checks the output), take the median of five runs on a
  quiet host to choose the bound, and set the bound to 3x that median; the
  `go build` test assumes the warm `.build/go-cache` that verify provides.
  test/text-scale.serial.test.mjs (Text v1) refines the `go build` timing:
  one warm-up build of a trivial program first, then each measured build is
  the minimum of three, since Go's fixed startup and link cost (about 130
  ms) is as large as the smaller bounds and load inflates single runs while
  a real regression inflates all of them. Only the 10,000-part case keeps a
  `go build` bound: for the 1 MB literal and the 100,000-escape program,
  `go build` time is Go's fixed startup (~130 ms) plus ~17/~4 ms of Waxwing
  output, so a time bound there tests the host, not the compiler (user
  decision 2026-10-13); they still build, run and match exactly.
  Under verify's load the measured figures did not stay inside the bounds
  on this shared machine (dossier 18.130), which is why the bounds moved to
  `npm run perf`. FN006's 20,000-parameter suite is
  test/fn-linear-timing.serial.test.mjs (workloads and outcome assertions)
  with its eight bounds in test/fn-linear-timing.perf.test.mjs, unchanged;
  fn-linear.serial.test.mjs is separate. The T003 deep/wide match ladder
  block is test/match-lift-timing.serial.test.mjs (outcome) and
  match-lift-timing.perf.test.mjs (its 1500 ms bound, unchanged);
  semantic match-lift tests stay parallel. These moves keep each bound's
  constant and workload.
  Then verify runs
  scripts/regression.mjs (T013: one plain-purs baseline compiled per run in
  .build/regression/baseline, never the spago output, whose bytes differ;
  each row an independent `cp -cR` clone of it, or an ordinary recursive
  copy where cloning fails, never a hard link; the row's edits applied to
  the clone's sources and compiled incrementally with relative globs so
  source paths match; row directories removed in `finally`, a failing row's
  error saved to .build/regression-failed/<row>.log first, the
  baseline removed at the end; rows run in a bounded async pool
  (scripts/regression-pool.mjs: min(6, cores - 2) at once, or
  WAXWING_REGRESSION_JOBS=<n>, 1 being sequential), every row runs even if
  one fails, and failing rows are named with exit status 1; a row fails
  when its prover rejects, with or without a reason (the pool's `ok`
  field, not the error value, marks failure); the pool is tested in
  test/regression-pool.test.mjs.
  test/regression-incremental.test.mjs, run by
  verify, keeps this honest: it mutates Domain.Ids (TypeId newtype to
  data), asserts that modules other than the edited one change, and
  compares an incremental compile with a clean one over every output file
  except cache-db.json; it also forces the copy fallback and checks inode
  and nlink independence), a table of isolated-copy mutations, each of which
  must pass on the healthy build and fail on its mutant: `branch`
  (Features.Check.Infer branch type), `nil-guard` (Format.Go.Match drops the
  `!= nil`
  test; probe requires the unmatched panic, not a runtime error),
  `exhaustive` (Features.Check.Coverage always succeeds), `ctor-order`
  (Format.Go.Compare reverses the tag comparison), `first-field` (compares
  the last field first), `show-fields` (Format.Go.Show prints only the
  first field) and `state-thread` (Format.Parse.Steps' `applyAt` runs the
  second parser from the original state; examples/answer.wxw must still
  compile to bootstrap/answer.go) and `capture` (Format.Go.Match drops a
  match's scrutinee from its free locals, so an enclosing lifted match
  misses a local read only there; probe builds and runs test/match-lift's
  capture program), and since P001 four more, whose probes live in
  test/regression-poly.mjs (imported by test/regression.mjs): `occurs`
  (`bindBounded` skips the occurs check, in Features.Check.Binding since
  FX001 Task 3, Features.Check.Unify before; probe
  requires E_TYPE `Infinite type: _ occurs in List(_)`), `rigid` (a rigid
  variable unifies with any type; probe requires `fn f(x: a): Int = x;`
  to be E_TYPE `Expected Int, found a`), `instantiate`
  (Features.Check.Scheme `instantiate` does not advance the meta counter,
  so uses of a scheme share metas; probe requires `pair(id(1), id(true))`
  to print `Pair(1, true)`) and `spec-key` (Features.Specialize.Keys keys
  a type application's data-type arguments without their identity, so
  `List(List(Int))` and `List(List(Bool))` share one Go type; probe
  requires a program using both to build and print `Pair(1, 2)`), and
  since FN001 ten more, rows in scripts/regression-fn.mjs and probes in
  test/regression-fn.mjs (ADR 008): `stage-value` and `stage-lambda` (a
  named value or a lambda eta-expanded to its type's arity; timing probe
  `use(stuck)` must enter `stuck`, via test/support.mjs `panicOnEntry`),
  `partial-strict` (partial arguments evaluated inside the closure),
  `pipe-order` (every pipe lowered as the rewritten call), `block-order`
  (an application helper evaluates its 64 arguments before applying any),
  `lambda-capture` (Format.Go.Capture leaves a lambda's parameters free),
  `fun-compare` (Comparable ignores arrows), `functional-fixpoint`
  (Functional stops at its seeds), `value-edge` (bare references and
  lambda bodies are no instantiation edges) and `arrow-key` (arrows
  interned without their parameter), and since FX008
  `fx008-cycle-presence` (rows in scripts/regression-fx008.mjs, probes in
  test/regression-fx008.mjs, all probe files aggregated by
  test/regression-probes.mjs; Cycle.purs weighs a cycle by presence, so
  dup.wxw never settles, caught by a child-process compile under a 20 s
  timeout) and `fx008-settle-order-linear` (the settle order stays linear
  in the number of deferrals; 16,000 `defer`s compile under a 12 s
  timeout), and since FX001 Task 12 fifteen rows: the checker and
  diagnostics rows in scripts/regression-fx.mjs (`fx-side-condition`,
  `fx-defer-fail`, `fx-defer-rigid`, `fx-defer-unified`,
  `fx-closed-opened`, `fx-layout-edges`, `fx-provenance`,
  `fx-abbreviation`, and FX017's `fx-callback-row`, which restores the
  old classification of a callback row that lacks a caller label; probes
  in test/regression-fx.mjs) and the emitted-Go
  rows in scripts/regression-fx-go.mjs (`fx-clause-context`,
  `fx-abort-target`, `fx-clause-order`, `fx-cleanup-context`,
  `fx-cleanup-cause`, `fx-cleanup-defect`, `fx-ctx-reachable`; probes in
  test/regression-fx-go.mjs), both aggregated by
  test/regression-probes.mjs. A probe that could loop (`fx-side-condition`)
  compiles in a child process with its own 20 s timeout and reports the
  timeout as the detected defect, so the runner's 180 s spawn timeout never
  fires. Emitting `ctx` only for effect-using programs is the older row
  `effect-free-ctx`, not duplicated. The Task 12 verify
  (.build/task12a-verify.log in the worktree) printed 81 `Regression
  proof (…)` lines in all (`node scripts/regression.mjs name…` proves
  only the named rows); the A003 order and print tests also use an independent
  value
  oracle (test/value-oracle.mjs);
- Text v1 (ADR 011) adds seven regression rows, in
  scripts/regression-text.mjs with probes in test/regression-text.mjs (an
  import and a spread in scripts/regression.mjs and
  test/regression-probes.mjs): `text-order` (interpolation parts evaluated
  right to left), `text-nested-raw` (a Text in data printed raw),
  `text-indent-count` (a block's indent removed by length, not as an exact
  prefix), `text-dollar` (`\$` interpolating), `text-hash-mismatch` (a
  closing quote with too many `#`s accepted), `text-surrogate` (`\u{D800}`
  accepted) and `text-utf16-order` (the field comparison orders Text by
  UTF-16 unit). Go compares strings bytewise, which on valid UTF-8 is
  code-point order, and no Go helper compares Text, so the UTF-16 mutant
  replaces the field comparison itself. The scale rule is
  test/text-scale.serial.test.mjs (a serial test): a 1 MB literal, 10,000
  interpolation parts and a literal of 100,000 escapes each compile and run,
  and emission is deterministic. Each bound is 3x the median of five runs
  on the development host, for the in-process compile and, for the
  10,000-part case only, for `go build` alone (figures in docs/progress.md, Text
  entry). Examples are snapshotted
  byte for byte (examples/text.wxw to bootstrap/text.go,
  test/text-literal.test.mjs);
- D001 Task 3 (binary `-`) adds five regression rows, in
  scripts/regression-arith.mjs with probes in test/regression-arith.mjs:
  `sub-operands` (the helper's operands swapped), `sub-inline` (`-`
  emitted inline, so Go folds and rejects `INT_MIN - 1`),
  `sub-helper-missing` (the helper never emitted), `sub-check-right` (the
  right operand's Int check skipped for `-`) and `sub-generated-as-plus`
  (the R0 generator building `+` for `-`);
- D001 Task 4 (`*`) adds four rows there: `mul-precedence` (the `+` and
  `*` levels swapped, so `2 + 3 * 4` prints 20), `mul-inline` (`*`
  emitted inline, so Go folds and rejects `65536 * 65536`),
  `mul-check-right` (the right operand's Int check skipped for `*`) and
  `mul-generated-as-plus` (`sub-generated-as-plus`'s defect, probed on
  `x * 2`); since Task 5 `mul-precedence` swaps the levels above unary
  minus, which stays beneath both;
- D001 Task 5 (unary minus) adds five rows there: `neg-binding` (the
  operand read at the additive level, so `-x + 1` at x = 5 prints -6),
  `neg-fold` (no literal folding, so `-2147483648` is E_INTEGER),
  `neg-inline` (unary minus emitted inline, so Go rejects
  `-(-2147483648)` as a constant overflow), `neg-check` (the operand's
  Int check skipped, so `-true` is accepted) and `neg-generated-as-plus`
  (the R0 generator building a binary `+` for unary minus);
- R001 (records, ADR 013) adds sixteen regression rows, in
  scripts/regression-r001.mjs with probes in test/regression-r001.mjs:
  `r001-print-ground` (no ground-type printable check: the probe must see
  Go's own `go build` error, read after the `# command-line-arguments`
  header), `r001-record-order` (fields kept in written order),
  `r001-row-sort-propagation`, `r001-duplicate-field`,
  `r001-callee-to-caller`, `r001-settled-sort`, `r001-caller-conflict` and
  `r001-sort-feedback` (the row-sort solver), `r001-field-bound-tail`
  (tails decided against stale rows), `r001-sorted-layout` (layouts keyed in
  written order), `r001-lacks` (no lacks check), `r001-shared-remainder`
  (two open tails each given their own remainder), `r001-field-order`
  (every field used in place in the Go struct literal),
  `r001-shape-types` (layouts keyed by labels alone), `r001-body-lacks`
  (body types not held to the signature's lacks sets) and
  `r001-record-guard` (no repeated-label guard in lowering). R012 adds
  seven rows in scripts/regression-r012.mjs (probes in
  test/regression-r012.mjs), R004 seven in scripts/regression-r004.mjs
  (probes in test/regression-r004.mjs): `r004-missing-field`,
  `r004-label-span` (a field's span taken from its pattern),
  `r004-widening` (record patterns not widened to their type's labels),
  `r004-walk-binders` (settlement skipping patterns in record fields),
  `r004-inhabitation` (record fields read as Int), `r004-go-fields`
  (lowered conditions testing no field) and `r004-hole-tail` (a hole tail
  never extended), R005 nine in scripts/regression-r005.mjs (probes in
  test/regression-r005.mjs): `r005-overlap` (no overlap check),
  `r005-overlap-order` (the overlap reported at the item whichever was
  written first), `r005-written-use` (written lacks not seeded at a use),
  `r005-provenance` (the violation's clause forgotten, the shape text
  instead), `r005-rest-type` (a rest typed as the whole record),
  `r005-go-order` (extension temporaries out of written order),
  `r005-empty-unit` (`{}` unifying with Unit), `r005-rest-layout` (a
  remainder layout interned and forgotten, so an unused rest's struct is
  never emitted) and `r020-selection-refused` (a broken row fact at a
  selection reported as the missing field, BACKLOG R020), and FX024 adds
  `fx-label-argument-ambient` to scripts/regression-fx.mjs. Every one of
  these rows' `message`s pins the symptom of its restored defect (the
  wrong diagnostic, a wrong acceptance, an internal error, Go's build
  error, the wrong output, or, for `r001-record-guard`, the lowered
  layout `{ a, a }`), not only the probe's own failure label, so an
  unrelated mutant failure cannot satisfy the proof (BACKLOG T012, done
  in R001 Task 13). The scale rule is test/r001-scale.serial.test.mjs
  (programs in
  test/r001-scale-programs.mjs): 200 shapes through 20 generic links give
  exactly 4,001 keys and checked output, with compile, `go build` (the Text
  v1 method) and Go-line bounds of 3x the median of five runs (figures in
  docs/progress.md, "R001 Task 10"); a services proxy runs in the same file
  with exact keys and no time bound. The records example is snapshotted
  (examples/records.wxw to bootstrap/records.go, test/compiler.test.mjs);
- Go execution in tests is batched per test file (T001, test/go-batch.mjs):
  `runGoBatch(import.meta.url, cases, label?)` takes an array of
  `[name, source]` pairs (an array, so a computed name collision is refused
  at declaration rather than collapsing silently) and, on the first `run(name)`,
  compiles them all, writes a synthetic module
  under `.build/go-batches/<id>/` (its own go.mod with module path
  `waxwingbatch` and the pinned toolchain's language version, one package
  `c<N>` per case, a dispatcher `main` importing them), builds once with
  GOCACHE under .build and GOWORK off, and runs each case as its own process
  (the binary invoked with the case's package name). `<id>` is the test
  file's basename plus an optional label, sanitized; a batch clears only its
  own per-process directory, never the root, and an id may be claimed once
  per process.
  Before rewriting, each program must have exactly one `package main` clause
  and exactly one canonical printed entry (`func main() { fmt.Println(...) }`)
  or Unit entry (`func main() { waxwingFnN() }`), and no `func Main`; only
  those two lines change. Failure
  contract: a Waxwing rejection is recorded per case and rethrown, unchanged,
  by that case's `run` (runGo's error), while the other cases still build;
  an unexpected program shape or a Go compile failure is a batch
  infrastructure failure, thrown by every case's `run`, naming the offending
  case(s) when Go's output identifies their package. `run` keeps runGo's
  contract (stdout, exit status 0 asserted); `result` returns the raw
  process outcome. Panics keep their message and exit status; stack traces
  differ (package path `waxwingbatch/c<N>`, `Main`). Each process builds
  under its own `.build/go-batches/<id>.<pid>/` (T002), so concurrent runs
  of one file in a checkout do not race; the directory (binary included) is
  removed when the process exits or gets SIGINT/SIGTERM. A SIGKILLed run
  can leave one behind; `rm -rf .build/go-batches` reclaims them.
  The `go build` timeout (300 s) kills only the go command, not its compile
  children (spawnSync cannot kill a process group); depth-build's
  builds group-kill with a termination timeout (the 10 s budget is in
  depth-timing.perf.test.mjs). Self-tests:
  test/go-batch.test.mjs (the concurrency one spawns
  test/go-batch-child.mjs). Not batched: depth-build.serial.test.mjs's
  builds, scripts/regression.mjs probes, `goTest`, and the slow
  accepted probes of test/fx008-probes.test.mjs (the batch compiles
  in-process, which would escape their child-process timeout); `runGo`
  remains as the self-tests' standalone reference;
- scripts/strict-rebuild.mjs (run by verify after the build) copies the
  workspace to .build/strict-rebuild, checks the unmodified copy builds, adds
  a shadowed name to one module and requires two consecutive builds to fail
  with ShadowedName (F004).

The CST ban on all anonymous lambdas is deliberately stronger than MileAhead's
manual 'name what you pass' rule. The Maybe/Either rule is stronger than its
pass-through-only automated eliminator gate, following explicit user steering.
Named where helpers and maybe' preserve laziness for computed fallbacks.

## Verification contract

(Dossier 18.132; docs/plans/2026-10-30-verification-contract-proposal.md.)
Two questions are kept apart. Functional acceptance is `npm run verify`:
every functional test, the structural gates, the regression proofs, the
stack-safety checks and generous timeouts that catch hangs. Performance
qualification is `npm run perf` (scripts/perf.mjs): the absolute
elapsed-time budgets. The shared machine's load can fail a budget without any
compiler change (dossier 18.130), so a budget is not a condition of
routine acceptance. File names decide the command: `test/*.perf.test.mjs`
files run only under `npm run perf`, one at a time, after a conditions
line, every file even after a failure, exit 1 if any failed, no retry;
verify skips them by name and ends with the dynamically counted line
"Performance qualification was not run: N files under npm run perf." Perf
does not build; run `npm run build` first. Neither command is run by the
other.

Where a file mixed a budget with functional or stack-safety assertions, the
routine file keeps the workload and every outcome assertion, without the
time bound, and the `.perf.test.mjs` file keeps the budget with the same
workload and constants. The split was checked by a before/after inventory
of test names and assertion counts per file (scripts/test-inventory.mjs).
Growth checks (doubling ratios) may run in routine verify only through
test/growth.mjs and only after a demonstration against a healthy base, the
healthy head and a quadratic mutant. test/growth.mjs fixes the protocol: two
untimed warm-ups (small, then large), then exactly ten timed invocations in
the order S L L S S L L S S L, the statistic median(L) / median(S), the
caller's threshold, every sample printed with its position, size and load1.
It bounds growth between two sizes; it does not prove linearity, and a ratio
reduces but does not remove interference. The one adopted check is
partialFirst at 10,000 and 20,000 parameters, threshold 3.0
(test/fn-linear-growth.serial.test.mjs; regression row `partialfirst-growth`
shows the ratio assertion failing on a constructed quadratic, not a
historical one). The existing ratio check (fx008-install's doubling) stays
in perf until it has its own demonstration. Thresholds are reviewed, not
machine-checked.

Inventory categories (test/fixtures/timing-inventory.json). Each clock use
is classified by its actual assertion, not by the file name:
- absolute budget: an elapsed-time bound on a workload; perf files only;
- existing ratio check: a ratio of two timings; perf only until
  demonstrated;
- termination safeguard: a timeout or kill that ends a hung child
  (go-timed.mjs's group kill, `spawnSync` timeouts, `go build` kills). It is
  not a budget, but it can also fail on a computation that is merely slow.
  A margin of about ten times the measured time is a review guideline, not
  a guarantee and not a calibration prerequisite;
- functional clock use: a read the program needs (the cache nonce in
  go-timed.mjs, the shrink time limit in fx-shrink.mjs); a named exception
  by use, never a whole-file exemption;
- diagnostics only: a duration returned or printed and never compared in a
  routine file (go-timed.mjs's `buildMs`);
- growth check: imports of test/growth.mjs by its listed callers, and the
  clock reads inside test/growth.mjs itself; a direct clock read in any
  other file labeled growth check is a finding;
- the shrink deadline's `limitMs` argument (fx-differential's `shrinkMs`) is
  a functional clock use, the parameter of fx-shrink's deadline, not a kill.
A limit that proves to be a budget is reclassified, not loosened. An
assertion on elapsed time inside a file that looks like a termination test
(poly-termination-timing) is a budget.

Clock gate policy. Parallel phase: no clock reads except listed functional
exceptions. Regression phase: as serial. Serial phase: reads only
through listed uses of a category the scope allows (growth helper,
termination helpers, diagnostics). Perf files
and the helpers only they reach: free to read clocks, but every
`*.perf.test.mjs` file and every read must be in the inventory. An unlisted
read, an import of go-timed.mjs or growth.mjs from an unlisted file, and a
listed use that no longer matches are findings. Limits: the gate sees
syntax, not intent. It cannot tell a generous timeout from a tight one (the
ten-times margin is a review rule; timeouts are listed but read no clock, so
the gate only checks that the listed line exists). It cannot see a duration
a child process reports in its output. It cannot stop misuse of a listed
helper, such as comparing go-timed's `buildMs` in a routine file or calling
the growth helper with a lax threshold. It does not judge thresholds.
It also has the older blind spots: clocks reached through modules outside
test/ (scripts/, compiled output, child processes); computed property access
with a non-literal key, and eval; a clock root passed as a value
(`f(performance)`, `{ c: performance }`, `[performance]`); elapsed time
asserted through a runner timeout; dynamic imports when building the scope;
`require` or `createRequire` of perf_hooks; a clock read in one file and
compared in another; an alias made at top level and used in a function
declared earlier; non-.mjs modules under test/ (skipped; none exist today).

Regression phase. test/regression.mjs and test/regression-*.mjs run in
verify's regression phase and are a routine gate scope (the serial
categories; no absolute budget). The `r005b-quiet` probe lost its
`Date.now()` limit and is now the functional check it already was: the
mutant fails with E_INTERNAL "re-examination passed". The row
`duplicate-scan-timing` (an absolute 5 s budget over three 20,000-type
compiles) left the routine registry: it is a perf regression proof in
scripts/regression-perf.mjs, run by `npm run perf` after the perf files
through the regression runner (probe: test/perf-regression.mjs). A fixed
compiler must pass it and the restored defect must fail it; either
failing counts as a perf failure. A growth check on it is a later
candidate. A row flagged `alone` runs one at a time after the pooled rows;
the growth row uses it, because the pool's load is not the load a ratio
should be measured under.

Growth mutant calibration. The constructed mutant of row
`partialfirst-growth` is not a pre-registered form. Two scratch trials
preceded the formal run: a first form (scan of the leading `at` elements,
ratio 3.078, marginal), then the final form (scan of the whole list, ratio
3.444); the formal run gave 3.425. Choosing the form after seeing ratios
is a selection effect. The margin over the 3.0 threshold is 14% (3.425 /
3.0), so the row shows sensitivity to this slowdown, not that 3.0 separates
every quadratic. The mutant text builds clean under the strict build
(`spago build --strict --pedantic-packages`, 0 warnings, 0 errors, checked
by applying the row's edits to a scratch copy). A row's mutant is not
subject to the style gates (purs-tidy, anonymous-lambda and let rules):
those run on the real src tree and on nothing in an isolated clone.

Counts and corrections. The proposal's first-pass table named five
existing ratio checks. By assertion only one is: fx008-install's doubling.
large-source-timing, r013-scale, r0-mgu-scale and fx008-scale hold
absolute bounds only. The inventory also missed r005b-predicates (a
`Date.now` bound on each check), now a perf file. `npm run perf` has a
termination safeguard of its own: a perf file running longer than 600 s
(`fileTimeoutMs`, about ten times the longest file) is killed and reported
as failed, and the run continues; a skipped, todo or `only` test inside a
perf file is a failure. The perf file count is pinned exactly in the gate
(`floors.perfFiles`), and each perf file must reach a listed absolute
budget or ratio use.

scripts/test-inventory.mjs counts static test sites and `assert` call sites
inside each file. Its blind spots: assertions made by a helper in another
file are not counted, a test generated by a loop is one site, and a
timeout is not an assertion, so an unlisted timeout is not a finding.

Completion reports state functional acceptance (routine verify) and
performance qualification (`npm run perf`: run or not run, result,
conditions) separately. A perf check that did not run is never described as
passing.

## Hosted checks

Every push to a branch, except one named run/<something> or
perf/<something>, runs two GitHub Actions workflows on hosted Linux
runners, which are free for a public repository:

- .github/workflows/verify.yml runs `npm run verify` in five parts, then a
  `complete` job;
- .github/workflows/lean.yml runs the proof gate once for each Lean
  dossier (Composition/App, Effects/Proofs, Effects/Statements/Controls),
  each on a runner of its own, and then the W3 corpus gate
  (research/composition-proofs/README.md).

`node scripts/verify.mjs <part>` runs every gate and one part's share of the
tests: parallel-1, serial-1, serial-2, regression-1 or regression-2
(scripts/verify-parts.mjs). With no argument, verify still runs everything.
The `complete` job runs even after a failure. It requires every part to have
succeeded, then builds the full lists from the checkout and compares them
with what the test runner reported (scripts/verify-parts-check.mjs). It
refuses a test file or regression row that ran twice or not at all, a test or
suite marked skip or todo, a file with no tests, and a part that ran another
commit. test/regression-rows.test.mjs finds a group of regression rows left
out of the run list. Nothing here notices a test file deleted from the
repository or a gate removed from scripts/verify.mjs; a whole verify would not
either, so both are left to review.

One push runs at most six jobs at once, since all of the author's projects
appear to share GitHub's limit of 20 (author, 2026-12-25). The five parts and
the Lean jobs, which run one at a time, use exactly six.

Tool versions, actions and the commit of the skills repository that holds
check-axioms.sh are pinned in the workflow files, and the token can only
read. Neither workflow filters by path: GitHub applies a path filter only
to the commits a push adds, so a branch whose commits it already had got
no run (2026-12-25).

The Lean workflow was tested with two planted defects on 2026-12-25. A
`sorry` failed all three gates, since each searches the whole project, and
a line removed from the controls report failed the controls gate alone. A
line over 80 columns failed the verify workflow.

Neither workflow measures performance (see "Performance comparison"
below) or runs `npm run perf`. Its budgets were not set on these
runners, and unchanged code has exceeded some of them on a Linux container
(BACKLOG T007).

## One command on a hosted runner

.github/workflows/hosted-run.yml runs one command, for work too heavy for the
shared machine that the workflows above do not cover: some regression rows, a
mutant set, a corpus sweep, a long experiment. Push the commit to a branch
named run/<something> and start it by hand:

    git push origin HEAD:refs/heads/run/<something>
    gh workflow run hosted-run.yml --ref run/<something> \
      -f command='node scripts/regression.mjs r0-links-call-path'

The runner has Node, Go, the PureScript tools, elan and a built compiler
(`-f build=false` skips the build). Files that the command leaves in
.build/hosted-run are kept for 14 days. A push to a run/ or perf/ branch
starts neither verify nor lean, so nothing may land on the strength of one:
push the commit to an ordinary branch for that. The branch, the command and
its log are public. Delete the branch when the run is over.

`npm run perf` is not moved here, because its fixed budgets do not hold on
hosted runners.

## Performance comparison

Hosted runners differ in speed by a factor of two or more, so a fixed time
limit says little there. .github/workflows/perf-compare.yml instead times the
compiler on a branch and at the commit where the branch left main, both on
one runner. Run it by hand from the Actions page, or push the commit to a
branch named perf/<something>.

Both sides run the branch's own perf files; only src and the Spago files come
from the base. By default ten rounds follow one uncounted round, and the side
that goes first alternates. A test is reported as slower or faster only if
every round agrees and the median change is at least 5%
(scripts/perf-stats.mjs). A change that large on which some round disagrees
is listed as unclear. The
method is durable-effect's. The perf files' own time limits would stop them
early on a slow runner, so scripts/perf-clock.mjs slows the clock that they
read. The test runner measures the durations with a clock of its own.

Measured on 2026-12-26 in seven hosted runs of ten rounds (run 51872269147,
37 to 66 minutes each):

| Difference between the sides | Tests reported slower | Median change |
| --- | --- | --- |
| None, first run | 0 of 74 | -0.1% |
| None, second run | 0 of 78 | +0.1% |
| 3% planted | 2 of 73 | +3.1% |
| 5% planted | 14 of 73 | +5.1% |
| 10% planted | 58 of 74 | +10.4% |
| 20% planted | 71 of 75 | +19.8% |
| `duplicate-scan-timing`'s defect | 8 of 75, up to +971% | +0.1% |

So a test that took 20% longer was nearly always reported, 10% longer
usually, and 5% longer seldom. The planted delay was a wait added after each
test. A test's time covers everything it does, which for some includes a Go
build, so a slowdown in one phase of the compiler shows up diluted. A small
slowdown of the whole compiler shows in the median change over all tests,
which each report gives; one confined to a few tests does not, as the last
row shows. These runs came before the unclear label, so they counted such
tests as showing no difference. The planted runs had two
faults of their own: the wait added after each test made one 130 ms test look
faster in two runs, and one test that starts a compiler failed. Neither
happened in the runs without a planted slowdown.

The comparison reports and does not block a landing (author, 2026-12-25). It
does not replace `npm run perf`. A test that fails, is skipped or is missing
on either side is listed as not compared, and a test under 50 ms on both sides
is left out and counted. Two tests with the same name can still do different
work if the two compilers behave differently; r0-cx-cost.perf.test.mjs, for
example, times certificates that the compiler itself finds.

## A warm Lean build for new worktrees

The main checkout keeps a built research/composition-proofs/.lake at main's
tip, and each new worktree gets a copy (BACKLOG TOOL004). After a landing
that changes research/composition-proofs, bring the copy up to date from
that directory in the main checkout:

    LEAN_NUM_THREADS=2 lake build

After `git worktree add`, clone it from the root of the main checkout,
where `<worktree>` is the new worktree's path:

    cp -cR research/composition-proofs/.lake \
      <worktree>/research/composition-proofs/.lake

On macOS `cp -c` clones the files, so the copy takes about a second and
uses little disk space until they change. Do not link the directory
instead: the proof gate refuses a symbolic link. If the worktree is not at
main's tip, Lean rebuilds the modules that differ and those that import
them.

Measured on 2026-12-25 with other projects using the machine (load average
about 75): the clone took 0.9 s and `lake build` in the new worktree 0.4 s.
Starting from a copy made before the records round, the build took 14 min
55 s. A false theorem added to a cloned worktree still failed its build.
The clone speeds up work on a branch and is not evidence for a landing: the
proof gate always deletes the build and starts again.

## Batched verification

One full verify covers a batch of branches that are ready to land
(BACKLOG TOOL005). While working on a branch, run the tests its change can
affect. When the batch is ready:

1. Stack the branches in landing order: rebase the first onto main and
   each later one onto the one before it. Make no merge commits.
2. Push the tip of the stack to a branch. GitHub runs the full verify and
   the Lean gates on that commit ("Hosted checks" above).
3. If both workflows pass, main may fast-forward to that tip and no
   further. The runs cover the whole stack as landed. They do not show that
   an earlier commit in the stack passes on its own.
4. If either fails, land nothing from the batch. Fix the branch at fault,
   or take it out and restack, then push the new tip.
5. A commit added after the runs, or a rebase onto a changed main, needs
   new runs, except a commit that only records the runs' results in
   docs/progress.md. Run `node scripts/width.mjs` on that one.

A full local verify is the fallback when the hosted runs are unavailable.
On the shared machine run it with WAXWING_VERIFY_TEST_CONCURRENCY=2 and
WAXWING_REGRESSION_JOBS=1. Going above 2 there needs the author's explicit
approval.

When both workflows pass on the exact commit and any review says land, land
and push without asking the author again (author, 2026-12-26; BACKLOG
TOOL007). Ask first if the change moves a pin or a recorded baseline, or if
anything about it is unusual.

Each landing's entry in docs/progress.md names the commit that was
checked, links or names the runs, gives their results and lists the
branches they covered. This is a review
convention; no check enforces it.

## Review conventions, not full automated lint yet

Types/instances, constants, public functions, private functions; descriptive
names; named constants except 0/1/2 and test data; 30 declaration lines,
3 nested decisions, 8 active branches, 8 where bindings. Branch expressions
should call a named helper when they hold computation. The CST gate currently
catches branch do blocks, not every complicated operator/record expression.
Comments explain why. These conventions were inspected in MileAhead and apply
here; E001 tracks extending automation after the first slice.

Loops whose length grows with the input (characters, tokens, declarations)
use `tailRecM` or a self tail call, and accumulate with Format.Stack or
indexing rather than Array.snoc/uncons/drop per item, which copy the array.
This is a review convention; only test/large-source.test.mjs (megabyte
padding, 20,000 declarations) checks it, and only for the paths it drives.

The FX008 probe gate (test/fx008-probes.test.mjs, data in test/fx008-probes/,
table in test/fx008-probe-table*.mjs) pins the outcome of every review probe
(code, text, span, Go SHA-256, stdout, stderr, status). A task may change an
entry only where the FX008 plan lists that probe for that task; any other
change stops the work, and a hash of the table without `flipped`
(test/fx008-probe-hash.mjs) catches accidental edits only, so the reviewer's
diff of the table is the real control.

No coverage percentage is claimed. Properties use deterministic generators
and explicit edge cases with no discarded inputs. Parsing tests compare with
independent generated trees; executable comparisons use a BigInt interpreter.
Record rows with several tails (R005 Tranche B Task 4,
Features.Check.UnifyRecord) are compared with an independent brute force
(test/row-merge-oracle.mjs, ported from research/open-row-merge/) on
generated and exhaustive labels-only problems in several orders, with
the solver's state read back by the test itself (property E,
test/row-merge-readback.mjs) and a sensitivity check of that read-back.
The unifier (Features.Check.Unify, P001 Task 3) is compared with an
independent union-find oracle (test/unify-oracle.mjs) and checked for
soundness, acyclicity and most-generality over generated pairs. Row
unification (Features.Check.UnifyRow, FX001 Task 3) is compared with an
independent recursive Leijen oracle (test/row-oracle.mjs) over generated
rows with repeated keys, shared tails and rigid tails, and checked for
soundness (scoped-label equality), symmetric acceptance and acyclicity; its
side-condition test runs in a timeout-guarded child process. These solved
properties remain in test/unify-row.test.mjs. The separate deferred-row
properties (test/row-properties.test.mjs) distinguish pending acceptance
from solved equality: an independent transactional oracle models rollback,
postponement and settling, with deferred keys, same-family payloads, arrow
label arguments and nonempty starting substitutions. Pending constraints
are retried after the body's ordinary constraints; they are not equality
witnesses. groundErased is used only at Resolve/Seeds monomorphism
boundaries; strict ground still checks both type variables and row tails.

Measurement and checking tools are committed, not ad hoc (T003); neither
runs in verify. scripts/differential.mjs compares two built compilers
phase by phase (lex, parse, resolve, check, specialize, Go emission, full
compile) over the sources the test suite parses (harvested by
scripts/differential-hook.mjs into .build), token soups, generated
nested-match programs and mutations, and exits 1 on any difference: run
it against an isolated build of the previous commit for every
behavior-preserving refactor or performance change. Its digests carry
normalisations for fields an IR gained, each dropped only where a baseline
without it agrees: a Plain token's `kind` (Text v1), an empty `records` in
the monomorphic IR (R001 Task 7) and a checked function's `sorts`, a copy
of resolve-phase data (R001 Task 8).
R005 Tranche B Task 4 adds two such tools for the row solver:
scripts/row-merge-exhaustive.mjs runs a whole exhaustive domain (A is
about 19 million runs) through the compiler against the independent
oracle, as test/row-merge-domains.test.mjs runs a sample, and
scripts/row-merge-cross.mjs compares the compiler with the research
prototype on generated problems.
scripts/ladder-profile.mjs times the match-lift ladder cold and per phase,
alternating with a baseline build. Both are review conventions. The
differential loads compilers and harvests sources through
scripts/differential-load.mjs.

FX020's corpus migration used one-off tools (a resolver-driven rewriter and
a paired differential of each original program with its migrated twin).
They were removed in FX020 Task 7; git history keeps them.

The FX001 differential corpus (Task 10) is a test-side reference
interpreter (test/fx-oracle*.mjs, written from the design, no compiler code)
and a seeded generator of well-typed programs over two user effects, two
failure families and Console traces (test/fx-programs.mjs, fx-gen-*.mjs).
test/fx-differential.serial.test.mjs (serial phase, ruling F11) builds the
programs in go-batches of at most 100 and compares Go stdout, stderr and exit
status with the interpreter exactly; the census (test/fx-census.mjs counts
what the interpreter observed, not what the generator intended) must meet its
minimums (50 programs per scoped-handler scenario, 25 per cleanup outcome) or
the run fails, and so does a generated program the compiler rejects, with its
seed. Knobs, outside verify: `WAXWING_FX_SEED` (default 20261010; program
`i` has seed SEED+i, reproduced with `generate(SEED + i, i)`) and
`WAXWING_FX_PROGRAMS` (default 500; the minimums need about 400, so a
smaller count fails by design; larger counts build in more batches). A
differing program's source, both outcomes and a shrunk source
(test/fx-shrink.mjs) are written to .build/fx001-differential/. The 25
rejection variants of strict `defer` are generated from the same seed, and
25 more reach a failing handler (FX008: directly, through a forwarding
clause, through a clause calling an ambient callback).
Since FX020 Task 5 the interpreter reads qualified operations, signature
aliases and imports, with Console and Fail as effects
(test/fx-oracle-names.mjs; tests in test/fx020-oracle.test.mjs), and the
generator spells each function's operations bare, qualified (some through
an alias) or through imports of its own row (test/fx-gen-names.mjs), from
a stream of its own so a seed keeps its program shape. Each performed
operation reports its spelling, and the census requires programs that
perform one qualified (400), imported (150), through an alias (50) and
bare (75, until Task 7).
Since R001 Task 9 the interpreter models records (test/fx-oracle-records.mjs;
hand traces in test/fx-oracle-records.test.mjs): fields and update
replacements evaluate once in written order, values compare and print in
sorted label order (Text quoted as nested data), and a record payload's
Fail family is its label set. A record frame (test/fx-gen-records.mjs, in
70% of programs) draws a label universe with one type per label, writes
literals and types in shuffled order, and calls generic functions over open
records (test/fx-gen-record-fns.mjs). The census requires 250 programs each
running a record literal, access, update, generic record function,
comparison, print and Fail payload.
Since R004 Task 4 it also matches record patterns (fields, puns and
`...`; test/fx-oracle-records.mjs). test/fx-oracle-record-patterns.test.mjs
runs 200 generated programs (test/fx-gen-record-patterns.mjs), each match
an ordered partition of its scrutinee's type so it is exhaustive and
non-redundant by construction, through the compiler and Go, and compares
stdout, stderr and status with the interpreter's. It requires 95% of the
programs to be accepted and each pattern form in at least 10. It shares no
code with the compiler or with the coverage oracle.
Since R005 Task 3 it also evaluates a literal's spread (items left to
right, the base once), `without`, a named rest and `{}` (printed `{}`;
test/fx-oracle-records.mjs). test/fx-oracle-record-extension.test.mjs runs
200 generated programs (test/fx-gen-record-extension.mjs: each record
expression is built for a known label set, so it is well typed by
construction, with effectful items so output order is checked), through the
compiler and Go, and compares stdout, stderr and status with the
interpreter's. It requires 95% accepted and each form in at least 10.
test/fx-oracle.test.mjs validates the interpreter against the hand-derived
traces of Tasks 2, 4, 7 and 8 (imported from their program modules), the
shrinker, and a sensitivity check (clauses run in the operation's context
must change some of 50 programs). Both run in verify; the differential test
is in the serial phase.

Random clauses may fail (FX008 Task 11): a clause is fail-free, fails with a
family handled outside its `with` (parameter `w`, reserved for generated
failing clauses; the census counts the aborts of such clauses as `failing
random clause`, at least 25 programs), or forwards to an outer operation
whose handler may fail. A failing clause is reachable: the `with` may sit in
its own `handle`, and its body ends with the operation. Designed failing
frames (test/fx-gen-failing.mjs) add the shapes lexical, forward, callee,
value and ambient; they are extras outside the focus rotation, and the
random path alone meets the census row. The generator tracks the user
labels whose innermost handler may fail (`ctx.failing`): constrained cleanup
performs none and no function whose row names one is called under it, so
every program compiles. The one-way soundness differential
(test/fx008-soundness.serial.test.mjs, serial phase) generates 300 programs
`generate(SEED + 100000 + i, i, { unconstrained: true })` whose cleanup
ignores those frames. A rejected program must carry an FX008 headline at a
`defer` or at a call, or a strict `defer` text at a `defer`; a witnessed
escape must be rejected by an FX008 headline. An accepted program must never
make the interpreter report `typed abort escaped cleanup` and must agree with
Go exactly. Minimums: 50 accepted programs whose cleanup performs a user
operation, 50 rejected by an FX008 headline, 25 oracle-witnessed escapes
(`oracle error: typed abort escaped cleanup`), every one rejected, and at
least 5 witnessed escapes in each shape (lexical, forward, callee-plain,
callee-nofail, value-passed, value-returned, ambient, random). Failures are
saved to .build/fx008-soundness/. Sensitivity (ruling R1), run on commit
ff0c6d1 (Task 8, no mark check) with this corpus at the default seed: 110
of the 120 witnessed escapes are accepted, every shape except value-returned
(its 10 hit the strict `Fail` text), and the test fails.

## Definition of done and handoff

Report functional acceptance (`npm run verify`) and performance
qualification (`npm run perf`) separately; see "Verification contract".
Acceptance criteria must run through the actual CLI/backend, with typed
rejections and regression sensitivity. Check new instructions from a clean
output directory, because incremental zero warnings do not prove a rebuild.
Update plan, progress, findings, ADRs, provenance, and backlog together.
Record known failures with concrete next actions; deferred language features
are scope decisions, not hidden failures. No external issue/commit/push rule
from a reference project is inherited.

Generated output/output caches and lockfiles are excluded from line limits.
Waxwing fixture files and generated Go are data; maintained source or test code
cannot be moved into those trees to evade checks. The checker tests test the
checker itself. Structural guarantees are bounded by direct imports and known
library APIs, not a proof of arbitrary dependency purity.

## Installed workflow material

Superpowers is project-local, revision-pinned third-party guidance, preserved
unmodified under .agents/skills with its MIT notice. It is distinct from
maintained Waxwing source/tests/tooling; project gates still cover their
existing
roots without weakened checks. docs/planning-skills.md records instruction
precedence and adoption. Migrated plans preserve historical evidence without
asserting retroactive TDD/commit records. Execution uses the installed
plan/task/review helpers and real commit ranges.

## Audit review findings (2026-10-07)

The audit moved computed Maybe fallbacks to named maybe' functions, contextual
traversal callbacks into where, independent resolver bindings into where, and
branch calculations into helpers. Private comma-list parsing functions now
have an explicit export boundary. No language semantics or gate was relaxed.
Numeric limits in maintained checking/mutation scripts are named constants.

The 30-line/3-decision/8-branch/8-binding budgets are review targets. The
flat exhaustive mappings in Format.Diagnostic (codeName: seventeen
ErrorCode arms, one unrendered; code and message: fifteen Problem arms
each) are retained together for readability;
E003 records this specific target exception and its next review.
All maintained code remains below 250 lines; automatic counts do not prove
full naming/complexity compliance. No new source behavior or unification is
claimed. Existing executable/snapshot/diagnostic tests validate this refactor.

## Research scripts

research/ holds maintained evidence for designs that is not part of the
compiler: prototypes, oracles and generators a design relies on (first
research/open-row-merge/, for R005 Tranche B). It is maintained but not
in verify: nothing there is built, tested or run by `npm run verify`.
Automated: scripts/width.mjs scans it like every tracked .mjs and .md
file, so the 80-column rule applies. Review convention: the 250-line
limit and the other tooling rules hold there too, although
scripts/structure.mjs scans only src, test, scripts and tools/style/src.
Each directory has a README.md with exact commands, seeds, expected
output and what each script checks; a design citing a result names the
command that reproduces it.

## Evidence for solvers and diagnostics

Approved by the user on 2026-10-17 as a general rule, with proportional
scope. It binds **new or materially changed solving rules and the
diagnostic claims they make** (a unifier's rule, a constraint solver, a
decision procedure whose result a diagnostic reports). Routine checker
edits (a new text for an existing failure, a refactor, a rule extended
to a new syntactic form with the same meaning) do not need a new
three-way result type, an exhaustive oracle or a claims ledger. Where
the evidence a rule below asks for is unavailable (no independent
oracle can be written, the domain is too large, a part of the system is
absent from the prototype), the design says so explicitly and names
the compiler test that covers it instead. All of this is review
convention: no gate checks it.

- The solver returns an explicit result, `Solved`, `Contradiction` or
  `Unresolved`, and diagnostics are rendered only from it: a
  contradiction text only from `Contradiction`, an unresolved text only
  from `Unresolved`. Result types and behavioural tests are the
  safeguard; no test bans a word in source. No internal state is named
  for a property it has not established (for example "ambiguous").
- An independent oracle checks the claim behind each result: a solved
  problem's emitted solution satisfies every constraint; a contradiction
  has no solution by brute force; an unresolved result makes no claim
  about the number of solutions, and permanent fixtures cover it with
  zero, one and several solutions, asserting those fixtures' counts.
- Each worked example of a design is an executable fixture (source,
  result class, exact text, primary location, notes), checked against
  the oracle before approval and through the compiler once implemented,
  at the stage each test can run (solver, complete source, execution).
- Every solving rule has a written argument before implementation, by
  kind: a rewrite preserves solutions (fresh variables accounted for:
  the new system's solutions restricted to the old variables are
  exactly the old ones); a defaulting rule selects a solution, which
  must satisfy every constraint (and be least where that is the
  acceptance policy); a rejection establishes impossibility; iteration
  terminates. Each is tested on small exhaustive domains and on random
  problems, and performance heuristics are labelled apart from
  correctness rules.
- A design keeps a claims ledger: each factual claim names the fixture
  or oracle property behind it or is marked "argument, not yet checked"
  with the reason; no unbacked claim passes the review before
  implementation.
- A review finding closes with a regression fixture or an oracle
  property, not with a document edit alone.
- A cross-boundary generator of real programs compares the compiler's
  outcome with an independent reference and shrinks failures into
  permanent fixtures.

- **Result boundary classification** (the user, 2026-10-18; same
  proportional scope). Where failures are converted into semantic
  claims, no catch-all: each failure constructor is classified
  explicitly (a proven mismatch or violated constraint is a
  contradiction; a depth or resource limit an operational stop; a
  broken internal invariant an internal error; an unimplemented stage a
  placeholder stop), so adding a constructor forces a decision about
  what it establishes. The classifier is tested on its own, with limits
  and internal failures injected directly, since generated problems
  rarely reach them. Tests are reviewed against the result's contract:
  for each path producing a contradiction, name what established
  impossibility. First instance: the RowOutcome table in
  docs/plans/2026-10-17-open-row-merge-rules.md, §11b.

- **Blame needs evidence** (the user, 2026-10-20, after B5's D6 named
  a compatible field). A diagnostic that assigns blame (names a part, a
  field, a fact) states the obligation its selection meets before it is
  implemented, and each selection condition is reviewed against it: what
  establishes that this one caused the rejection? Difference is not
  incompatibility in a unifying checker (an unknown type differs from
  `Int` and unifies with it); uncertainty keeps the failure's own text.
  Its tests include an earlier plausible suspect that is compatible
  beside a later one that fails, in each order, with the conflicting
  value made compatible accepted. Rejection correctness and explanation
  correctness are reviewed apart: a solver oracle backs the first only.
  Each new heuristic is challenged for a case where its condition holds
  and its conclusion is false before its output is pinned, and a state
  snapshot read for blame is checked for bindings made earlier inside
  the operation that failed. First instance: test/r005b-render.test.mjs,
  row `r005b-clash-established`.

First applied in docs/plans/2026-10-17-open-row-merge-plan.md (R005
Tranche B); its rule arguments are
docs/plans/2026-10-17-open-row-merge-rules.md.

## Adversarial review of proposed procedures

Directed by the user on 2026-10-20, after a review refuted the
completeness claim of a proposed signature checker (record composition
dossier, §13.7) and, earlier, a forced-placement claim (§3.2, C7).
Both defects had the same shape: the examples exercised cases where two
different properties happened to coincide. Before a proposed procedure
or a claim about one is approved for proof or implementation:

- **Restrictions table.** List every restriction the proposed
  representation introduces beyond the semantics (for example
  "indivisible rests", "fresh records stand for arbitrary types", "one
  generic solution per pattern"), why each is believed harmless, and
  an example built to challenge it: something the semantics permits
  that the representation cannot express.
- **Separate passes.** Soundness: try to make the procedure accept an
  invalid problem. Completeness: start from a valid construction and
  try to make the procedure reject it.
- **Distinguishing examples.** For each claim, at least one example
  built to separate it from its nearest weaker or stronger variant,
  not only the motivating programs.
- **Bounded oracle at the level of the claim.** Where a claim
  quantifies over problems (validity, ∀∃), the oracle enumerates small
  problems and compares the proposal with bounded evaluation of the
  semantics, not only concrete assignments. Bounded evidence still.
- **Adversarial reviewer.** An independent reviewer gets the task
  "find a false statement or a missing case", not "does this look
  reasonable". A reviewer's counterexamples are checked independently
  too (they are arguments, not conclusions).

Review convention; no gate checks it.

## Charter guidance in design and review

The approved [Waxwing charter](waxwing-charter.md) guides substantive
language, library, runtime and tooling decisions. Name the relevant
principles and explain material tradeoffs in the design's existing
rationale and assurance sections. The [decision note][charter-adoption]
asks about the programmer's problem, library alternatives, guarantees,
evidence and any departure. Use those questions where they help; a new
form is unnecessary when the design already answers them.

This is a review convention. Neither a link check nor an automated prose
check can establish semantic compliance. Latest explicit author decisions
govern within scope; record supersession and raise substantially disruptive
consequences before applying them. Charter approval does not authorize a
feature, proof or implementation plan.

[charter-adoption]: plans/2026-10-24-charter-adoption.md

## Prose review for READMEs and explanatory docs

Review convention (not automated), adopted 2026-10-19 at the user's
request. Applies to READMEs and documents written to explain a design to
readers (not to plans, logs or progress records).

1. **Catalog before rewriting.** For each problem, record the exact
   passage, the pattern it shows, and why it weakens this particular text
   (what a reader misreads, skips or has to reconstruct). Patterns include
   the AI-writing signs the `humanizer` skill lists (not-X-but-Y contrasts,
   one-line closers, staged openers, forced triads, dash overuse, inflated
   claims, sales language, stock words, bold labels, filler) and Bryan A.
   Garner's plain-English concerns (*Garner's Modern English Usage*; *Legal
   Writing in Plain English*): needless words, buried nominalizations
   ("make a determination" for "determine"), passive voice that hides the
   actor, abstract nouns where a concrete example would serve, unexplained
   jargon, inconsistent terms for one idea, and points buried mid-paragraph
   instead of stated first.
2. **Rewrite** to fix the catalogued findings.
3. **Review the rewrite the same way** and fix what remains.
4. **Preserve** facts, qualifications ("measured, not proved"), technical
   distinctions and the author's intentional voice. Don't manufacture
   informality, and don't drop a hedge that records a real limit.
5. The `humanizer` skill is the tool for steps 1-3 where available; record
   the catalogue in the commit or review notes.

## Known gaps in enforcement (A001)

Review conventions only: the layer names describe reasons to change, which no
gate checks; the gate checks import direction, purity and IR access.
F005: the nil-guard probe's temp-directory cleanup is not asserted.

## Porting compiler guarantees (draft, 2026-10-27)

The [self-hosting roadmap](bootstrap.md) and its
[source inventory](plans/2026-10-27-self-hosting-readiness.md) identify
parity obligations. This section is proposed review guidance; it adds no
automated gate and authorizes no implementation or gate exception.

For each ported subsystem, record the existing static invariant, its
Waxwing counterpart, the language/library assumptions, and the check or
argument supporting it. Include negative cases for hidden constructors,
scoped handles, variable sorts, witness coupling and read tracking where
those properties apply. Preserve the independent boundary between
untrusted proposals and trusted certification.

Adapt import/export and trusted-surface checks to Waxwing's parsed module
information. Keep executable, rejection and oracle fixtures; replace
white-box adapters that depend on compiled PureScript's JavaScript shapes.
Repeated self-compilation is convergence evidence, separate from a proof
of model-to-implementation correspondence.

Before claiming a tail-call or iterator-cost guarantee, name the source
forms and backends covered. Test self, mutual and indirect tail calls,
short-circuiting, callback order, failures and pending cleanup as applicable.
On Go and JavaScript, specify Waxwing lowering that supplies the promised
space bound rather than relying on host tail-call optimization. Account
for pending cleanup and installed handler frames. Measure compiler-scale
time, allocation and stack use. Keep the reference
loop and size-dependent measurements; a small example passing is not a
stack-safety or zero-overhead guarantee.
