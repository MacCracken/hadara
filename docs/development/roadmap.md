# Hadara Development Roadmap

Open work only. What shipped is in [CHANGELOG.md](../../CHANGELOG.md), one entry per release, pin
moves included. The commands, and the rules a change must meet, are in
[CLAUDE.md](../../CLAUDE.md); hadara is also listed in agnosticos's
[library registry](https://github.com/MacCracken/agnosticos/blob/main/docs/applications/libs/hadara.md).

Three of the rules decide what can be done from this page:

- **Depth follows a consumer.** Structure came first; content is added where someone uses it. No
  project in the tree takes `dist/hadara.cyr` today (looked for on 2026-12-22).
- **Every claim has a source** in `docs/sources/`, or the mark `# VERIFY: source needed`.
- **No culture is modelled that the user has not reviewed.**

## Start here

1. **Show each relation once, and say what it was.** `hadara relations 3` prints seven lines for the four
   relations Ancient Greek has. Seven of the relations are stored on both cultures, and the queries
   return both copies, so the 21 that `hadara stats` counts are 14 different ones (run on 2026-12-22).
   All 14 have a sentence that says how the two are connected, in `hadara_relation_desc`
   (`src/seed.cyr`), and no command or endpoint shows it: only tests call it.
   - First step: one helper in `src/query.cyr` that says whether an equal relation (source, target and
     type) is stored earlier, on this culture or one before it. Skip those in `hadara_influences_on`,
     `hadara_influenced_by`, `hadara_all_relations`, `hadara_related_by_type`, `hadara_relations_at`
     and `hadara_exchanges_at`. `hadara_connected_at`, the influence chain and lineage already
     skip repeats.
   - Twelve checks in `tests/hadara.tcyr` expect the doubled numbers and change with it. Tried on a
     scratch copy on 2026-12-22, without `hadara_influenced_by`, which no test counts: these twelve
     fail and the other 333 pass.

     | query | was | is |
     |---|---|---|
     | influences on Roman, on Japanese | 2, 2 | 1, 1 |
     | exchanged with Persian (checked twice), Vedic, Chinese | 3, 2, 2 | 2, 1, 1 |
     | syncretized with Greek, with Egyptian | 2, 2 | 1, 1 |
     | all relations of Greek | 7 | 4 |
     | Egyptian in 100 CE, Roman in 200 BCE | 2, 2 | 1, 1 |
     | exchanges in 400 CE (ids, two per pair) | 4 | 2 |

   - The total in `stats` is added up from the stored copies in two places in `src/main.cyr`, the
     command and the HTTP answer. Use the helper in both.
   - Then print the sentence under each line of `hadara relations`.
   - Run `cyrius distlib`: `src/query.cyr` is in the bundle, and CI checks that the bundle is current.
   - Done when no culture's list has the same line twice, both `stats` count 14, and a test walks every
     seeded relation and fails if one has no sentence.
2. **Make CI refuse a stale lock.** `ci.yml` runs a plain `cyrius deps`, which rewrites a stale
   `cyrius.lock` instead of failing. Change it to `cyrius deps --locked`. The lock has been the declared
   closure since 1.2.1, so a fresh checkout passes. Done when a lock with one changed hash fails CI.
3. **Move `assert` and `bench` out of `[deps].stdlib`** into a `[test] stdlib` list (cyrius 6.7.6), since
   only tests and benchmarks use them. `dist/hadara.deps` already lists only the four leaves the bundle
   needs, so this tidies the manifest and changes nothing for a consumer. Done when the build, the tests
   and the benchmarks pass and `dist/hadara.cyr` is byte-identical.

The rest is content and structure. It waits for a consumer to say which part it needs.

## Content depth

Every culture has practices, art forms and values. The rest is thinner, counted in `src/seed.cyr` on
2026-12-22:

| | cultures out of 50 that have some |
|---|---|
| key figures | 14 |
| texts | 13 |
| artifacts | 9 (Aboriginal, Chinese, Egyptian, Hip-Hop, Japanese, Maya, Norse, Roman, West African) |
| relations to another culture | 15 |

- [ ] Figures for cultures that have none (Polynesian, Aboriginal, Amazigh, Inuit, etc.)
- [ ] Texts for cultures that have none (Aztec, Inca, Korean, Swahili, etc.)
- [ ] Artifacts for cultures beyond those nine
- [ ] More relations between cultures: Mongol → Chinese / Persian / Arab (Pax Mongolica; Mongol has none
  today), Byzantine → Norse (Varangian), Polynesian internal lineage

One culture and one kind of content per change. Done, for each, when `hadara info <id>` shows it, its
source is in `docs/sources/`, and a test reads it back.

## Links to avatara and itihas

`src/bridge.cyr` maps a hadara culture to avatara's traditions and to itihas's civilizations.

- [ ] avatara tradition mappings for the remaining 31 cultures (`hadara_traditions` answers for 19)
- [ ] itihas civilization mappings for the remaining 34 cultures (`hadara_civilizations` answers for 16)
- [ ] Date validation: hadara's dates agree with itihas's civilization dates. This is best done first: it
  checks the 16 mappings that exist.
- [ ] Shared temporal queries with itihas: "what cultures existed during this event?"

A culture that has no counterpart on the other side is an answer too. Write it down as such, so the next
reader does not look again. Done when each of the 50 cultures has either a mapping or that note, and a
test checks every mapped name against the other library's own list.

## Adopting cmdit (CLI parsing)

**Waits for the next time the CLI changes; not a forced sweep.** hadara is the smallest of the programs an
ecosystem review of 2026-06-25 named for it: 12 verbs that take only positional arguments, and **no
flags**.

**What is hand-rolled** (`src/main.cyr`; no `flags_`, `FLAG_ERR_`, `getenv` or `/proc/self/cmdline`
anywhere in `src/`):

- `main()` is `args_init()` plus a `streq(argv(1), …)` chain over `list stats help info search at
  lineage influence relations context ask serve`.
- Eight `argc() < N` guards each print `usage: hadara <verb> …` to **stdout** and exit 1.
  `ask … [hoosh_port]` and `serve [port]` take an optional trailing positional. Ints are parsed with
  `parse_int`, an alias for `atoi`.
- `usage()` is a stdout wall that has already drifted from the file's header comment, which lists a
  `status` verb that does not exist.
- There is no `--help` or `--version` (`--help` is an "unknown command"), and an unknown command exits
  **0**. The HTTP `streq(path, …)` router is not argv, so it is out of scope.

**Site → cmdit:**

- [ ] The `streq` chain becomes `cmdit_verb` × 12 + `cmdit_dispatch(h)`, switching on `cmdit_verb_matched`
  (`-1`, no verb, keeps today's usage + exit 0).
- [ ] The guards become per-verb handles, using `cmdit_parse_verb` + `cmdit_require_positionals` (plus
  `_max` for `ask` and `serve`) and `cmdit_positional(vh, i)`. Per-verb handles also give
  `hadara info --help` for free.
- [ ] `usage()` → `cmdit_help(h)`, or keep the brand line and call `cmdit_verbs_help(h)` under it. Unknown
  command → `cmdit_print_error` + `CMDIT_EXIT_USAGE`.
- [ ] `--version`/`-V` are auto-registered, so hadara needs a compiled-in version string. Have
  `scripts/version-bump.sh` rewrite it; otherwise it drifts from `VERSION`, as stiva's
  `_stiva_version_str` did.

**Gaps (none blocking):**

- **Negative positionals.** `hadara at -1000` is the documented BCE form. cmdit reads `-1000` as a bundled
  short flag (`CMDIT_ERR_BUNDLED`). `cmdit_verb_trailing_after(h, v_at, 0)` covers it with today's API. An
  opt-in "`-<digits>` is a positional" rule would be an append-only cmdit addition; hadara is evidence
  for one, not blocked on it.
- **Stream.** cmdit renders help and errors on stderr; hadara uses stdout. Moving them is a deliberate
  change that the CHANGELOG must name. Typed positionals stay caller-side (`atoi`).

**cyrius.cyml:** `[deps].stdlib` already has `args` and `io` and no `flags`; add the block below with
cmdit's newest tag. `main.cyr` is outside `[lib].modules`, so `dist/hadara.cyr` must regenerate
byte-identical, which CI's dist-is-current step checks.

```
[deps.cmdit]
git = "https://github.com/MacCracken/cmdit.git"
tag = "<newest>"
modules = ["dist/cmdit.cyr"]
```

**Tests / output-identity bar.** There is nothing to migrate, because nothing exercises the CLI:
`tests/hadara.tcyr` includes `src/lib.cyr` + `src/seed.cyr`, and `ci.yml` only checks the binary's ELF magic.

- [ ] Before migrating, capture stdout, stderr and exit code for every verb, no arguments, `help`, an
  unknown command, `at -1000`, and each missing-argument arm. Diff afterwards. Only these may differ:
  unknown command exits 2 (was 0), a missing argument exits 2 (was 1), usage errors move to stderr, and
  `--help`/`-h`/`--version`/`-V` are new. Keeping the capture as a gate is optional (cyim's
  `tests/cli_smoke.sh` is the model).

References: cmdit's `README.md` ("Verb dispatch", API reference) and `docs/adr/0002-verb-dispatch.md`;
stiva's `src/main.cyr` is the worked verb-tool migration.

## v2.0 — Structural

- [ ] Culture evolution: Dormant→Extinct transitions, revival probability modeling
- [ ] Diaspora transformation modeling (culture changes in diaspora vs homeland)
- [ ] Consumer: kshetra (spatiotemporal cultural layer)
- [ ] Consumer: varna (language↔culture associations using language/script fields)
- [ ] 100+ cultures target
- [ ] Subculture depth: region-specific variants for more cultures

## Moving the cyrius pin

Tested when the pin went to 6.7.18 (1.2.1):

1. Set `[package].cyrius`.
2. `rm -rf lib && cyrius deps` (`lib/` is git-ignored). Do not use `lib sync --full`: it locks the whole
   standard library, and `--locked` then fails on a fresh checkout.
3. `cyrius deps --locked` should then pass; commit `cyrius.lock` with the pin.

Don't build first. Since cyrius 6.7.12, a stale `lib/` under a moved pin makes `deps`, `build` and `test`
refuse with `cyrius.lock not re-locked: [package].cyrius moved …`.

Then build, test, and regenerate `dist/hadara.cyr`. It must be byte-identical apart from its header:
hadara emits fixed data, so a difference after a pin move means the compiler changed what the data says,
and that is a reason to stop. Check too that the bundle still builds under the oldest pin among the projects
that take it.

## Looked at and not worth it

- **New models of cultural data.** No consumer has asked for more than the present fields hold.

## Small corrections to make

- `src/seed.cyr`'s header says "29 cultures". It seeds 50.
- `CLAUDE.md` links the first-party standards and the shared-crates list under
  `docs/development/applications/` in agnosticos. Both answer 404 on `main` (2026-12-22), and no public
  copy was found under another path. Remove the two links, or ask the maintainer where the pages went.
- agnosticos's registry entry for hadara says 329 assertions. Test counts belong in the CHANGELOG only.
