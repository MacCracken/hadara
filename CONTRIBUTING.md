# Contributing to Hadara

## Development

1. Install the Cyrius toolchain at the version pinned in `cyrius.cyml`.
2. `cyrius deps` fills `lib/` from that toolchain.
3. `cyrius build src/main.cyr build/hadara` builds the program.

## Gates

CI runs these, and every change must pass them:

```sh
cyrius deps --locked                       # cyrius.lock is what the pin resolves
cyrius lint src/<file>.cyr                 # no warning but the 120-character one
cyrius test tests/hadara.tcyr              # "0 failed"
tests/serve.sh build/hadara                # the server against clients that misbehave
cyrius bench tests/hadara.bcyr
cyrius distlib && git diff --exit-code dist   # the bundle is current
```

## Constraints

- No invented cultural data. Every claim has a source in `docs/sources/`, or the mark
  `# VERIFY: source needed`.
- A new culture needs the maintainer's review before it is modelled.
- Depth follows a consumer: add content where a project uses it.
- No dependency beyond the Cyrius standard library.

Open work is in [docs/development/roadmap.md](docs/development/roadmap.md).

## License

GPL-3.0-only.
