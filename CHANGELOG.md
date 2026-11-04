# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

## [1.1.3] — 2026-11-04

### Added

- **Test Part 12, seed string lengths (8 assertions; 329 → 337).** Walks all 50 seeded cultures
  and checks that every name, endonym, region, language and script length matches the real
  length of its string literal. It also pins the three values fixed below. Verified to fail
  against the old seed data.

### Changed

- **Cyrius pin `6.6.2` → `6.6.20`.** `cyrius lib sync --full` re-vendored the 6.6.20 stdlib
  snapshot. This cleared the shadow-lib warning: 10 bundled libs had drifted from the pin
  (ganita, niyama, sigil, sandhi, yukti, patra, vani, mabda, sankoch, yantra). `cyrius deps` now
  writes `cyrius.lock` (113 deps locked). Build, lint gate, tests, benchmarks (33) and
  `distlib` are all green at the new pin.
- **`dist/hadara.cyr` gains a `Requires` header.** 6.6.20's `distlib` writes a compile-verified
  block of `include "lib/…"` lines for the stdlib leaves the bundle needs (alloc, string, str,
  fmt). `dist/hadara.deps` now lists only those 4 leaves instead of all 21 declared deps. The
  bundled module body is byte-identical to 1.1.2.

### Removed

- **Duplicate `sakshi_span_enter` / `sakshi_span_exit` stubs** in `src/main.cyr` and
  `tests/hadara.bcyr`. These were the two same-arity duplicate-fn warnings flagged for the 6.6.20
  "last definition binds" change. sakshi is a declared stdlib dep, so the real definitions are
  always present, and nothing in hadara calls either function. The build is now free of
  duplicate-fn warnings.

### Fixed

- **Two culture names were truncated by one byte** (present since 1.0.0). `src/seed.cyr` passed
  a length one short for `"Vedic-Hindu"` (10, not 11) and for `"Ancient Greek"` (12, not 13),
  both as Greek's name and as its language. Every CLI and HTTP display, the hoosh context, and
  name searches saw "Vedic-Hind" and "Ancient Gree", so `search Hindu` and `search Greek` found
  nothing. `seed.cyr` is outside `[lib].modules`, so `dist/hadara.cyr` is unchanged.
- **`hadara search` printed "no cultures found" after every result list** (present since
  1.0.0). In `cmd_search`, a `var found = 0;` inside the loop shadowed the outer counter, so the
  outer `found` stayed 0. The per-culture flag is now `hit`, and the footer prints only when
  nothing matches. Match lists and exit codes are unchanged. The HTTP `/search` route uses
  `json_search` and was not affected. A scan of `src/` and `tests/` found no other inner `var`
  that shadows a live outer one.

## [1.1.2] — 2026-09-11

### Changed

- **Toolchain `6.5.27` → `6.6.2`.** Migrated to the `Result` value form:
  1 first-party file(s) changed. Every surface re-verified — build, tests, and any
  bench/fuzz/distlib target the repo ships.

## [1.1.1] — 2026-08-17

### Changed

- **Cyrius pin `6.2.11` -> `6.5.27`** (2026-08-17, ecosystem-wide ML/AI-arc realign ahead of
  the arc reopening). `cyrius lib sync --full` re-vendored the whole version-matched stdlib
  snapshot, clearing the toolchain-drift warning. Suite green at the new pin, identical to the
  pre-bump baseline.

## [1.1.0] — 2026-06-15

### Changed

#### Toolchain & Build Modernization
- Migrated `cyrius.toml` → `cyrius.cyml`; `[package].version` now derives from the `VERSION` file via the `${file:VERSION}` template, making `VERSION` the single source of truth
- Pinned Cyrius toolchain to **6.2.11** in `cyrius.cyml` `[package].cyrius` (was 3.7.0); removed the standalone `.cyrius-toolchain` pin
- Added `[package].language = "cyrius"` and switched `[build]` to the `entry`/`output` keys
- Stdlib is now auto-included via `cyrius.cyml` `[deps]` — removed all manual `include "lib/*.cyr"` lines from `src/`, `tests/hadara.tcyr`, and `tests/hadara.bcyr`
- Resolved dependencies (`lib/`) are now populated by `cyrius deps` and git-ignored rather than vendored
- Replaced the `json` and `toml` stdlib deps with `bayan` (the consolidated serialization module in Cyrius 6.2.11)

#### Consumer Distribution Bundle
- Added `[lib].modules` to `cyrius.cyml` and committed `dist/hadara.cyr`, a single bundled library (built by `cyrius distlib`) for consumers (bhava, joshua, natya, jnana, kshetra, varna, itihas) to include directly

#### CI / Release
- CI installs the toolchain from the `cyrius.cyml` pin via the upstream `install.sh`; added a lint gate, DCE build, ELF verification, benchmark run, dist-bundle freshness check, and version-consistency check (`VERSION` ↔ `cyrius.cyml` ↔ `CHANGELOG.md`)
- Release workflow verifies the tag against `VERSION` and `cyrius.cyml`, regenerates the bundle, and attaches the source archive, `hadara.cyr`, binary, and `SHA256SUMS`
- `scripts/version-bump.sh` now bumps `VERSION` (manifest derives automatically), stubs a `CHANGELOG` section, updates the `CLAUDE.md` status line, and regenerates the dist bundle

## [1.0.0] — 2026-04-12

### Added

#### Core Types and Registry
- Culture entity: 336-byte record with name, endonym, status, region, language, script, 4 display dimensions (formality/expressiveness/individualism/directness), parent/child/subculture pointers, values, diaspora
- CultureStatus: Active, Dormant, Revived, Historical, Extinct
- Sub-entity types: Practice (8 categories, frequency, sacred/secular), ArtForm (11 media), Figure (name, role, era), Text (title, author, year, sacred), Artifact (9 categories)
- CultureRelation: 7 relation types (influenced, syncretized, branched_from, conflicted, exchanged, absorbed, revived_from) with time bounds
- In-memory registry: 256 max cultures, ID-based lookup, add/get/set operations
- CultureId enum constants for all 50 cultures (deterministic add order)

#### Seed Data — 50 Cultures
- **Ancient/Classical**: Egyptian, Persian, Vedic-Hindu, Ancient Greek, Roman, Mesopotamian, Byzantine
- **East Asian**: Japanese, Chinese, Korean, Ainu (revived)
- **South/Central Asian**: Tibetan, Tamil, Sikh
- **Southeast Asian**: Javanese, Khmer, Balinese
- **African**: West African Mande, Yoruba, Swahili, Ethiopian, Igbo, Zulu, Somali, Tuareg, Amazigh
- **European**: Scottish Gaelic (revived), Norse, Basque, Armenian, Georgian, Romani, Catalan
- **Americas**: Maya, Inca-Quechua, Aztec, Hip-Hop, Haudenosaunee, Lakota, Inuit
- **Oceanian**: Aboriginal Australian, Polynesian, Maori
- **Subcultures**: East Coast Hip-Hop, West Coast Hip-Hop, Southern Hip-Hop
- All 50 cultures have: practices (85 total), art forms (84 total), values (3 per culture, 150 total), display dimensions, region, language/script
- 25 figures, 13 text sets, 9 artifact sets, 21 inter-culture relations with 14 annotated descriptions
- 6 cultures with diaspora data (Jewish, Chinese, West African, Polynesian, Hip-Hop, Persian)

#### Queries (20+ types)
- Temporal: `culture_existed_at`, `hadara_find_by_year`, `hadara_coexisting_at`
- Status: `hadara_count_by_status`, `hadara_count_active`
- Graph traversal: `hadara_influences_on`, `hadara_influenced_by`, `hadara_all_relations`, `hadara_related_by_type`, `hadara_influence_chain` (BFS forward), `hadara_lineage` (BFS backward)
- Temporal relations: `hadara_relations_at`, `hadara_connected_at`, `hadara_exchanges_at`
- Typed shortcuts: `hadara_syncretized_with`, `hadara_exchanged_with`
- Search: `hadara_with_practice_category`, `hadara_with_art_medium`, `hadara_by_region`, `hadara_search_all` (full-text across name/endonym/region/language), `hadara_diaspora_in`

#### Consumer Integration (consumer.cyr)
- **bhava**: `hadara_display_rule` — data-driven formality/expressiveness/individualism/directness per culture
- **joshua**: `hadara_dominant_practice`, `hadara_sacred_ratio` — NPC behavior patterns
- **natya**: `hadara_narrative_count`, `hadara_narratives` — narrative tradition mapping
- **jnana**: `hadara_fact_count`, `hadara_total_facts` — knowledge graph export metrics

#### Cross-references (bridge.cyr)
- **avatara**: `hadara_traditions` — culture → avatara tradition names (19/50 mapped across 22 traditions)
- **itihas**: `hadara_civilizations` — culture → itihas civilization names (16/50 mapped)
- Reverse lookups: `hadara_culture_for_tradition`, `hadara_culture_for_civilization`

#### Evolution Tracking (evolution.cyr)
- `hadara_evolve` — change culture status and record transition
- `hadara_status_at` — point-in-time status query
- `hadara_evo_for` — get all transitions for a culture
- 16 historical transitions seeded: Scottish Gaelic 3-phase (Active→Dormant→Revived), Norse, Egyptian, Greek, Byzantine, Ainu 3-phase, Aztec

#### Subculture Modeling
- Parent/child relationships: `hadara_set_subcultures`, `hadara_subculture_count`, `hadara_subculture_ids`
- Subculture tree: Hip-Hop (East Coast, West Coast, Southern), Polynesian→Maori, Japanese→Ainu, Vedic→Sikh

#### Hoosh Integration (hoosh.cyr)
- `hadara_context` — builds rich text cultural context for LLM system prompts
- `hadara_context_json` — compact JSON cultural context
- `hadara_ask` — POST culturally-grounded question to hoosh gateway, returns LLM response

#### CLI (13 commands)
- `list`, `info <id>`, `search <query>`, `at <year>`, `stats`
- `lineage <id>`, `influence <id>`, `relations <id>`
- `context <id>`, `ask <id> <question> [port]`
- `serve [port]`, `help`

#### HTTP JSON API (11 endpoints, port 8391)
- `/stats`, `/list`, `/culture/{id}`, `/at?year=N`, `/search?q=...`
- `/lineage/{id}`, `/influence/{id}`
- `/context/{id}` (text/plain), `/evolution/{id}`

#### Documentation
- Academic source citations: 7 per-module files in `docs/sources/` (general, cultures, practices, art-forms, figures, texts, relations)
- Source citations in all module headers
- P(-1) audit document with gap analysis
- Development roadmap with 6 phases

#### CI/CD
- GitHub Actions CI: build + smoke test, format check (`cyrfmt`), security scan, test suite, documentation verification
- GitHub Actions Release: CI gate, version verification, binary + source archive, SHA256 checksums, GitHub Release
- `scripts/version-bump.sh`
- Vendored stdlib in `lib/` (matches avatara/sigil pattern)

#### Benchmarks
- 33 benchmarks across 8 tiers: registry, queries, search, graph traversal, temporal relations, consumer APIs, bridge lookups, evolution + context generation
- Registry lookup: 6ns, temporal query (50 cultures): ~600ns, influence chain BFS: 3μs, context build: 5μs

#### Test Suite
- 329 assertions across 11 test sections
- Coverage: registry operations, seed data integrity, graph traversal, temporal relations, consumer APIs, bridge cross-references, query enhancements, subcultures, evolution tracking, relation descriptions, hoosh context builder
