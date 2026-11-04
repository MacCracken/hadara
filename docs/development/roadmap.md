# Hadara Development Roadmap

> For the full spec, see [agnosticos/docs/development/applications/hadara.md](https://github.com/MacCracken/agnosticos/blob/main/docs/development/applications/hadara.md)

## v1.0.0 ✓ (2026-04-12)

- [x] Core types: Culture (336 bytes), Practice, ArtForm, Figure, Text, Artifact, CultureRelation
- [x] 50 cultures with verified academic citations, all with practices, art forms, values, display dimensions
- [x] 20+ query types: temporal, status, graph traversal, search, diaspora
- [x] Consumer APIs: bhava, joshua, natya, jnana
- [x] Cross-references: avatara (19 traditions), itihas (16 civilizations), reverse lookups
- [x] Subculture modeling: Hip-Hop (3 variants), Polynesian→Maori, Japanese→Ainu, Vedic→Sikh
- [x] Evolution tracking: 16 historical transitions, point-in-time status queries
- [x] Hoosh integration: context builder, JSON context, ask endpoint
- [x] CLI (13 commands), HTTP API (9 endpoints)
- [x] 329 assertions (11 test sections), 33 benchmarks
- [x] CI/CD: GitHub Actions build + test + release

## v1.1 — Content Depth

- [ ] Figures for cultures that have none (Polynesian, Aboriginal, Amazigh, Inuit, etc.)
- [ ] Texts for cultures that have none (Aztec, Inca, Korean, Swahili, etc.)
- [ ] Artifacts for cultures beyond the original 9
- [ ] Relation descriptions for all 21 relations (14 of 21 done)
- [ ] More inter-culture relations: Mongol→Chinese/Persian/Arab (Pax Mongolica), Byzantine→Norse (Varangian), Polynesian internal lineage

## v1.2 — Cross-reference Expansion

- [ ] Shared temporal queries with itihas: "what cultures existed during this event?"
- [ ] Date validation: hadara dates align with itihas civilization dates
- [ ] avatara tradition mappings for remaining 31 cultures
- [ ] itihas civilization mappings for remaining 34 cultures

## v2.0 — Structural

- [ ] Culture evolution: Dormant→Extinct transitions, revival probability modeling
- [ ] Diaspora transformation modeling (culture changes in diaspora vs homeland)
- [ ] Consumer: kshetra (spatiotemporal cultural layer)
- [ ] Consumer: varna (language↔culture associations using language/script fields)
- [ ] 100+ cultures target
- [ ] Subculture depth: region-specific variants for more cultures

---

*Last Updated: 2026-11-04*

---

## Moving the cyrius pin to 6.6.6 ✓ (done in 1.1.3, at 6.6.20)

**Done 2026-11-04.** The pin moved from `6.6.2` straight to `6.6.20`. Build, lint gate, tests
(329/329), benchmarks and `distlib` are clean. The `dist/hadara.cyr` module body is byte-identical;
the only change is a compile-verified `Requires` header that the new `distlib` writes. No local
consumer includes the bundle yet. The pre-bump analysis below is kept for the record.

**What was checked** (16 `.cyr` under `src/`; vendored `lib/` excluded):

- **Windows write corruption: not a hadara exposure.** `O_APPEND` / `O_TRUNC` appear **42
  times, all inside the vendored `lib/` fold, zero in `src/`**. hadara opens no files — no
  `file_open` / `sys_open` / `file_read_all` / `file_exists` call site in `src/`. The 50
  cultures are compiled-in data, not loaded from disk.
- **No shape the new refusals catch.** Zero `struct` declarations in `src/`, so no
  struct/vector copy, no by-value struct parameter, no struct-valued return, no top-level
  struct call. No `async fn`, no `operator` fn, no SIMD-returning fn, no `var` inside a
  top-level block (zero top-level `{` / `if (` / `while (` at column 0), no raw
  `SYS_STATFS`, no `lib/regression.cyr` consumer, no `vec_*` of hadara's own, no duplicate
  top-level global, no symlink in `lib/`.
- **The 6.6.4 string-literal fix does NOT apply here — measured, not assumed.** 6.6.4 fixed
  a literal of **64 KB or more** reading back from its second byte, silently, `rc=0`.
  `src/seed.cyr` is a 127 KB wall of prose, which looks like the shape that hits it, but the
  longest single literal in the whole repo is **146 bytes** (`src/hoosh.cyr`) — three orders
  of magnitude under the threshold. No exposure.
- **Platform:** CI is `ubuntu-latest` only, no `CYRIUS_TARGET_*` branch in `src/`.

**What it gains:** 6.6.3's `#inline`-disarms-`#derive` fix, 6.6.5's aggregate-layout fix
(silently wrong since 5.8.17) and the corrected ENTRY stack bases, and 6.6.6's nine new
refusals. For a repo that is mostly data, the refusals are the value — they are a free audit
of the 16 modules that shape it.

**Verify after bumping:** `cyrius deps` → `cyrius build` → `cyrius test` →
**regenerate `dist/hadara.cyr`** and confirm it is byte-identical apart from the version
header. hadara emits fixed data; a content diff after a toolchain bump would mean codegen
changed what the data says, and that is worth stopping for rather than tagging through.
Bundle consumers (bhava, joshua, natya, jnana, kshetra, varna, itihas) compile
`dist/hadara.cyr` with their own toolchain, so check it still builds under the oldest pin in
that set before tagging.

## Moved from cyrius's roadmap (2026-10-08) — for the next cyrius pin move

cyrius no longer carries this repo's follow-ups; the items below were moved here from its roadmap. Each
applies from the cyrius version it names. Everything else that changes between this repo's pin and cyrius
6.7.6 is in cyrius's `CHANGELOG.md` and `docs/development/ecosystem-migration.md`.

- **Same-arity duplicate fns** — cyrius's 6.6.3 ecosystem sweep (2026-09-12) recorded **2** same-arity
  duplicate-fn warning(s) in this repo's build (not re-derived since). Since cyrius **6.6.20** every call binds
  the LAST definition (before, a non-tail call to an already-defined fn bound the first), so a duplicate whose
  body differs changes what runs at the pin bump. Remove the duplicates or confirm the last definition is the
  intended one.
  - [x] **Resolved in 1.1.3.** The pair was the no-op `sakshi_span_enter` / `sakshi_span_exit` stubs in
    `src/main.cyr` (the same pair was also in `tests/hadara.bcyr`). They predate sakshi being a declared dep, and
    nothing in hadara calls them. Both were removed; the 6.6.20 build has no duplicate-fn warnings.

## Cyrius pin at 6.7.9 ✓ (done in 1.2.0, 2026-11-04)

The pin moved `6.6.20` → `6.7.9` with no source change. hadara is untyped integer code: it has no `!`, no
`~`, no structs, `impl`, typed pointers or floats, and no identifiers that 6.7.x reserved. So none of the
silent behaviour changes in 6.7.0–6.7.9 reach it, and the build has no warnings. All CLI and HTTP output
(2,498 lines), `dist/hadara.cyr` and the benchmarks matched 6.6.20.

At 6.7.9 the lock was the full 113-file snapshot (`cyrius lib sync --relock --full`). 1.2.1 replaced that
procedure; see the next section.

## Cyrius pin at 6.7.18 ✓ (done in 1.2.1, 2026-11-04)

The pin moved `6.7.9` → `6.7.18`, again with no source change. Four parallel reads of cyrius's
`ecosystem-migration.md` §6.7.10–6.7.18 (about 6,700 lines), checked against hadara's call and construct
inventory, found nothing that changes how hadara compiles or behaves. The 6.7.18 build and lint are
warning-free. All 345 tests pass, the 2,498 lines of CLI and HTTP output are byte-identical to 6.7.9, the
`dist/hadara.cyr` body is unchanged, and the benchmarks are within noise.

**The lock is now the declared closure, not the full snapshot.** Since 6.7.13 (TL-9), `cyrius deps` on a
fresh checkout vendors only what `[deps].stdlib` resolves (50 files) and drops every lock row for a file not in
`lib/`. A full-snapshot lock (113 rows) therefore fails `cyrius deps --locked` on a fresh checkout, with 63
differences, and CI's plain `cyrius deps` rewrote it on every run. The committed lock now has 50 rows. It is
stable across a fresh checkout and matches the itihas and avatara convention.

**For the next pin move** (tested from the committed 1.2.0 tree):

1. Set `[package].cyrius`.
2. `rm -rf lib && cyrius deps` (`lib/` is git-ignored). Do not use `lib sync --full`.
3. `cyrius deps --locked` should then pass; commit `cyrius.lock` with the pin.

Don't build first. Since 6.7.12 (TL-12), a stale `lib/` under a moved pin makes `deps`, `build` and `test` refuse
with `cyrius.lock not re-locked: [package].cyrius moved …`.

**Optional, adopt on demand (6.7.6 additions):**

- [ ] CI: `cyrius deps` → `cyrius deps --locked`, so a stale `cyrius.lock` fails CI instead of being rewritten.
  This is viable now that the lock is the closure: a fresh checkout passes `--locked`.
- [ ] Move `assert` and `bench` from `[deps].stdlib` to a `[test] stdlib` list (test/bench compiles only).
  `dist/hadara.deps` already lists only the 4 leaves the bundle needs, so this tidies the manifest rather
  than consumers.

## Adopting cmdit (CLI parsing)

hadara is a tier-2 ("verb tool") candidate from the 2026-06-25 ecosystem CLI review
([agnosticos `planning/cmdit.md`](https://github.com/MacCracken/agnosticos/blob/main/docs/development/planning/cmdit.md)).
It is the smallest of that tier: 12 positional-only verbs and **no flags**. **Demand-gated, not a forced sweep**
— do it the next time the CLI changes.

**What is hand-rolled** (surveyed 2026-10-14 in `src/main.cyr`, line refs re-based 2026-11-04 after 1.1.3 dropped 4 lines; vendored `lib/` excluded; no `flags_`,
`FLAG_ERR_`, `getenv` or `/proc/self/cmdline` anywhere in `src/`):

- `main()` (`:991`) is `args_init()` plus a `streq(argv(1), …)` chain over `list stats help info search at
  lineage influence relations context ask serve` (`:1004-1074`).
- Eight `argc() < N` guards (`:1009`–`:1054`) each print `usage: hadara <verb> …` to **stdout** and exit 1.
  `ask … [hoosh_port]` (`:1058`) and `serve [port]` (`:1072`) take an optional trailing positional. Ints are parsed
  with `atoi` (`:962`).
- `usage()` (`:970-989`) is a stdout wall that has already drifted from the header comment (`:3-10` lists a
  nonexistent `status` verb).
- There is no `--help` or `--version` (`--help` is an "unknown command"), and an unknown command exits **0**
  (`:1076-1078`). The HTTP `streq(path, …)` router (`:788-797`) is not argv, so it is out of scope.

**Site → cmdit:**

- [ ] The `streq` chain becomes `cmdit_verb` × 12 + `cmdit_dispatch(h)`, switching on `cmdit_verb_matched`
  (`-1`, no verb, keeps today's usage + exit 0).
- [ ] The guards become per-verb handles, using `cmdit_parse_verb` + `cmdit_require_positionals` (plus `_max` for
  `ask` and `serve`) and `cmdit_positional(vh, i)`. Per-verb handles also give `hadara info --help` for free.
- [ ] `usage()` → `cmdit_help(h)`, or keep the brand line and call `cmdit_verbs_help(h)` under it. Unknown
  command → `cmdit_print_error` + `CMDIT_EXIT_USAGE`.
- [ ] `--version`/`-V` are auto-registered, so hadara needs a compiled-in version string. Have
  `scripts/version-bump.sh` rewrite it; otherwise it drifts from `VERSION`, as stiva's `_stiva_version_str`
  did.

**Gaps (none blocking):**

- **Negative positionals.** `hadara at -1000` is the documented BCE form (`README.md:18`, usage line `:979`).
  cmdit reads `-1000` as a bundled short flag (`CMDIT_ERR_BUNDLED`). `cmdit_verb_trailing_after(h, v_at, 0)`
  covers it with today's API. An opt-in "`-<digits>` is a positional" rule would be an append-only cmdit
  addition; hadara is evidence for one, not blocked on it.
- **Stream.** cmdit renders help and errors on stderr; hadara uses stdout. Moving them is a deliberate,
  CHANGELOG'd change. Typed positionals stay caller-side (`atoi`).

**cyrius.cyml:** `[deps].stdlib` already has `args` and `io` and no `flags`; add the block below. No pin move is
needed: the cmdit dist compiled on 6.6.2 (the pin is now 6.7.18; re-check at adoption). `main.cyr` is outside `[lib].modules`, so `dist/hadara.cyr` must
regenerate byte-identical, which CI's dist-is-current step checks.

```
[deps.cmdit]
git = "https://github.com/MacCracken/cmdit.git"
tag = "1.3.0"
modules = ["dist/cmdit.cyr"]
```

**Tests / output-identity bar.** There is nothing to migrate, because nothing exercises the CLI:
`tests/hadara.tcyr` includes `src/lib.cyr` + `src/seed.cyr`, and `ci.yml` only checks the binary's ELF magic.

- [ ] Before migrating, capture stdout, stderr and exit code for every verb, no arguments, `help`, an unknown
  command, `at -1000`, and each missing-argument arm. Diff afterwards. Only these may differ: unknown command
  exits 2 (was 0), a missing argument exits 2 (was 1), usage errors move to stderr, and
  `--help`/`-h`/`--version`/`-V` are new. Keeping the capture as a gate is optional (cyim's
  `tests/cli_smoke.sh` is the model).

References: cmdit `README.md` ("Verb dispatch", API reference), `docs/adr/0002-verb-dispatch.md`; stiva's
`src/main.cyr` is the worked verb-tool migration.
