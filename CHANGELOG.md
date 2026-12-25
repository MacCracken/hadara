# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

## [1.2.2] — 2026-12-24

### Changed

- **Cyrius pin `6.7.18` → `6.7.24`.** The pin alone changed no output, and neither did the repairs below:
  one capture of the CLI and the HTTP server (4,875 lines: every command but a successful `ask`, all 50 ids,
  every endpoint, the error cases) is byte-identical for 1.2.1, for 1.2.1's source on 6.7.24 and for 1.2.2.
  The pin leaves the bundle as it was, too. The program built as CI builds it goes from 547,616 bytes in
  1.2.1 to 138,720, because the newer compiler removes unused functions instead of blanking them.
- **No benchmark is slower than in 1.2.1 as released**: the 33 take 35 to 100 % of its time (the least of 101
  alternating runs each, on a busy x86_64 machine). That is the compiler's work: 1.2.1's source on 6.7.24 is
  within 1 ns or 15 % of 1.2.2 in all but `hadara_civilizations`, the one at 100 %: 10 ns in 1.2.1 and
  1.2.2, and 8 for 1.2.1's source on 6.7.24.
- **`dist/hadara.cyr` needs nothing but the standard library.** It called `to_cstr` and
  `str_builder_add_buf`, which it did not define, so a program that did not bring its own copies did not
  build. It now builds under 6.7.24, 6.7.18 and 6.7.2, and 6.7.2 is the oldest compiler that takes
  it. `dist/hadara.deps` names a fifth leaf, `syscalls`, which `alloc` already brings along.
- `assert` and `bench` moved from `[deps] stdlib` to `[test] stdlib`. `cyrius.lock` goes from 50 rows to 47:
  the 6.7.24 library no longer brings six Unicode files along, and brings three others.
- **CI** fails on a `cyrius.lock` that is not what the pin resolves (`cyrius deps --locked`), where a plain
  `cyrius deps` could rewrite it. It also fails on a bundle that calls a function nobody defines, checks
  `dist/hadara.deps` along with the bundle, and no longer passes the install step when the download of the
  installer failed. The benchmarks run through `cyrius bench`.

### Fixed

- **`hadara serve` ended when a client left before its answer.** A write to the closed connection raised
  SIGPIPE, so any client could end the server. The answer now goes through `sock_send_all`, which returns
  an error instead.
- **`hadara serve` waited for a silent client without limit**, and no other client was served meanwhile. A
  client that sends nothing is now dropped after 5 seconds.
- **`hadara serve` grew with every request**, in 1.2.1 by 14.7 KB for each `/list`. What a request allocates
  is given back after its answer: 2,000 requests leave its memory where it was.
- **`/search` put the client's text into its JSON answer as it came**, so a quote, a backslash or a control
  character made the answer invalid. It is escaped.
- **`hadara_ask` sent a malformed header**, `Content-Length510` for `Content-Length: 510`, and a tab, a
  carriage return or another control character in the question made the body invalid JSON. A gateway that
  leaves while the request is sent is now an error, not a SIGPIPE that ends the program, and a reply of 64 KB
  or more no longer puts its terminator one byte past the buffer.
- **`hadara_context_json` did not escape** a quote or a backslash in the name or the values of a culture that
  the caller added. The 50 seeded cultures have none.
- **`hadara_ask` works in an AGNOS build.** It made its system calls by their Linux numbers, which mean
  something else there: `hadara ask` printed nothing and ended with 0. It uses the standard library's
  socket calls now. Tested against a stand-in gateway on Linux x86_64, on aarch64 under qemu, and as an
  AGNOS program under mirshi; not on an AGNOS kernel.
- **The registry, the transition log and the 50 seeded cultures are static storage.** They came from
  `alloc()`, the practices, texts and other records of `hadara_seed()` in 184 blocks, so a program that called
  `hadara_init()` and `hadara_seed()` inside an allocation scope (cyrius 6.7.19) lost them when it closed the
  scope and reused the memory. Strings and arrays that a caller hands to `hadara_add()` and
  `hadara_set_*()` are still the caller's to keep.
- **`hadara_evolve` before `hadara_evo_init` crashed.** The log needs no set-up now; `hadara_evo_init()`
  empties it.
- **Four queries wrote past the caller's buffer.** `hadara_traditions` ignored `max`, and so did the first
  step of `hadara_influence_chain` and `hadara_lineage`. `hadara_civilizations` wrote its first name even
  when there was room for none.
- **`hadara_civilizations` gave only the first name when there was not room for all.** It now fills the room,
  as the other queries do: 2 of Persian's 3 names with room for 2, where it gave 1.
- **Ids and categories from outside were used as addresses.** A start id outside the registry, or one in a
  caller's own relation records, could crash `hadara_influence_chain` and `hadara_lineage`; an id that no
  registry slot has is now passed over. A practice with a category that does not exist did the same to
  `hadara_dominant_practice`, which no longer counts it.
- `CONTRIBUTING.md` and `SECURITY.md` described another project. `docs/guides/usage.md` ended its example
  with the Linux number for exit, and two links in `CLAUDE.md` led nowhere.

### Added

- 80 assertions (345 → 425): the library and its 50 cultures loaded inside an allocation scope, full tables,
  all 24 queries that fill a buffer with room for -1 to 5 entries, records with impossible ids and
  categories, a quote in a caller's culture, and the request to hoosh byte for byte.
- `tests/serve.sh`, a CI step: the server's answer to a search with a quote, a backslash and control
  characters, a client that leaves early, one that says nothing, and 2,000 requests.

## [1.2.1] — 2026-11-04

### Changed

- **Cyrius pin `6.7.9` → `6.7.18`.** No source change was needed. cyrius's migration notes for
  6.7.10–6.7.18 (about 6,700 lines) were reviewed in full against every stdlib call and construct
  hadara uses. Nothing in them changes how hadara compiles or behaves. The constructs they do
  touch are clean in hadara:
  - every enum member ends in `;` (6.7.16 now refuses bare separators);
  - every `syscall(1, …)` write passes a computed length (6.7.11's new write-length lint);
  - no global is redeclared (the duplicate-symbol warnings of 6.7.12 and 6.7.14–15);
  - there is no top-level `return` (6.7.11);
  - no hadara fn collides with the stdlib names 6.7.10–6.7.18 add.

  The build and lint are warning-free, and all 345 tests pass. The 33 benchmarks are within noise
  of 6.7.9; the one consistent move is `registry/len`, 2 → 5 ns, below the harness's stated clock
  resolution.
- **Output identity verified.** All 2,498 lines of CLI and HTTP output (the same capture as
  1.2.0) are byte-identical under 6.7.9 and 6.7.18. The `dist/hadara.cyr` body and
  `dist/hadara.deps` are unchanged; only the version header moves.
- **`cyrius.lock` is now the declared closure: 50 rows instead of the full 113-file
  snapshot.** Since 6.7.13, `cyrius deps` on a fresh checkout vendors only what `[deps].stdlib`
  resolves and drops lock rows for files not in `lib/`. The full-snapshot lock that 1.1.3 and
  1.2.0 committed therefore failed `cyrius deps --locked` on a fresh checkout (63 differences),
  and CI's `cyrius deps` rewrote it on every run. `lib/` is now vendored with
  `rm -rf lib && cyrius deps`. Every vendored file is the 6.7.18 version, a fresh checkout passes
  `--locked` and leaves the lock untouched, and the layout matches itihas and avatara. The roadmap
  records this as the pin-move procedure.

## [1.2.0] — 2026-11-04

### Added

- **Test Part 12 covers sub-entity strings (8 assertions; 337 → 345).** It now also walks every
  seeded practice, art form, figure, text and artifact. For each it checks that the stored
  length of every name, description, role, title and author matches its string literal, and it
  pins three of the values fixed below. Against the unfixed seed data it fails as expected (1
  practice, 10 figures, plus the 3 pinned values).

### Changed

- **Cyrius pin `6.6.20` → `6.7.9`** (the 6.7.x language minor). No source change was needed. A
  grep of `src/` and `tests/` found none of the constructs whose meaning changed between 6.7.0
  and 6.7.9: a lone `!` (dropped before 6.7.3), the newly reserved words (`true`, `false`,
  `const`, `trait`, `do`, `dyn`), a unary `-` or `~` on a constant before a literal operator
  (rebound in 6.7.9), typed pointers, structs, `impl` or floats. The 6.7.9 build has no
  warnings or new refusals. The lint gate is clean, all tests pass, and the 33 benchmarks are
  within noise of 6.6.20.
- **Output identity verified across the pin move.** Before the seed fix below, the CLI and HTTP
  API produced byte-identical output under 6.6.20 and 6.7.9 (2,498 lines). The capture covered
  all 50 ids for `info`, `lineage`, `influence`, `relations` and `context`, plus `list`,
  `stats`, `at`, `search`, help, the missing-argument cases, an unknown command, and every HTTP
  endpoint through `serve`. A live `ask` was not exercised, since it needs a hoosh gateway.
  `dist/hadara.cyr` and `dist/hadara.deps` are also byte-identical apart from the version
  header.
- **Stdlib re-vendored from the 6.7.9 snapshot** (`cyrius lib sync --relock --full`). The
  first build after the pin move re-locked `cyrius.lock` under the new pin but with the 6.6.20
  files' hashes, so a plain `lib sync` refused (41 rows disagreed). `--relock` is the prescribed
  fix when the pin really moved. `lib/` now matches the snapshot, all 113 lock rows match the
  files on disk, and `cyrius deps --locked` passes. The 10 bundled libs that had drifted were
  updated: ganita 1.2.15, niyama 1.1.0, sigil 3.13.11, sandhi 1.10.9, yukti 2.3.16,
  patra 1.16.0, vani 1.2.10, mabda 4.2.0, sankoch 2.8.3 and yantra 1.0.10. hadara uses none of
  them.
- **`scripts/version-bump.sh` puts the new CHANGELOG stub below `## [Unreleased]`.** It
  inserted before the first `## [` heading, which since 1.1.3 is `[Unreleased]`.

### Fixed

- **Eleven seeded sub-entity strings had a length off by one byte** (present since 1.0.0). These
  are the `store64(… _PTR, "…")` / `store64(… _LEN, N)` pairs in `src/seed.cyr`, a pattern the
  1.1.3 scan did not cover.
  - **One byte too long (10).** The figure roles of DJ Kool Herc, KRS-One, Zoroaster, Socrates,
    Laozi, Sundiata Keita, Ibn Khaldun, Sejong the Great and Padmasambhava, and Yoruba's
    "Egungun Festival" practice. Each read its literal's NUL terminator into the output. That
    put raw NUL bytes into `info` and `context` output, and made `/culture/{id}` return invalid
    JSON for 9 cultures (ids 1, 3, 5, 9, 11, 13, 14, 15 and 26).
  - **One byte short (1).** Confucius's role was cut off at "…ethics and governanc".

  All 50 `/culture/{id}` responses now parse as JSON. A re-run of the full CLI and HTTP capture
  changes exactly those 11 sections. A check of all 686 string literals in `seed.cyr` found only
  two patterns that carry a separate length, and both are now scanned with 0 mismatches.
  `seed.cyr` is outside `[lib].modules`, so `dist/hadara.cyr` is unchanged.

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
