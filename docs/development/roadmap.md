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

*Last Updated: 2026-04-13*

---

## Moving the cyrius pin to 6.6.6

**Current pin: `cyrius = "6.6.2"`** — four releases behind. Nothing must change first;
this is a pin bump and a rebuild.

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
