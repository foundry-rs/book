# AGENTS.md

Guidance for AI coding agents working in the Foundry documentation repository.

## Project overview

This repository builds the documentation at `https://getfoundry.sh` with Vocs.
The Foundry implementation lives in `foundry-rs/foundry`; use that repository and
the installed CLI as the source of truth for current behavior.

- `src/pages/`: authored MDX and Markdown pages.
- `src/snippets/projects/`: source files used by documentation examples.
- `src/snippets/output/`: captured Foundry command output.
- `src/data/`: generated changelog data rendered on `/changelog`; refresh with
  `vp run fetch-changelog` instead of editing by hand.
- `sidebar/`: authored navigation plus generated CLI reference navigation.
- `scripts/gen_output/`: CLI reference and example-output generators.
- `public/`: static images and other public assets.
- `vocs.config.ts`: site metadata, top navigation, MCP, and Vocs configuration.
- `vercel.json`: redirects and hosting configuration.

## Commands

This repository uses pnpm, pinned via `packageManager` in `package.json`, and
runs it through Vite+ (`vp`), as CI does. Do not use Bun.

```bash
vp install --frozen-lockfile # Install pinned dependencies.
vp run dev                   # Start the local Vocs server.
vp exec vocs build           # Validate content without refreshing remote data.
vp run build                 # Refresh remote data and run the production build.
./scripts/gen_output.sh      # Regenerate CLI references and captured output.
```

`vp run build` fetches remote benchmark and changelog data. Use the direct
Vocs build for a focused content change, then use the production build when the
changed path or release workflow requires it.

`gen_output.sh` requires current `forge`, `cast`, `anvil`, and `chisel` binaries,
plus the tools checked by its scripts. It runs networked examples, clones an
external project, and rewrites a broad generated surface. Do not run it for an
unrelated prose change.

## Content ownership

### Authored pages

Concepts, workflows, and guides belong under the matching section in
`src/pages/`. Add the page to `sidebar/sidebar.ts` when it should be visible in
the main documentation navigation.

Use a page-level `description` in frontmatter. Every page starts with an H2
title, followed by H3 sections and H4 subsections. Address the reader as “you”
and follow `CONTRIBUTING.md` for page types, voice, MDX components, and code
block conventions.

### Generated CLI reference

Files under these paths are generated from command help by
`scripts/gen_output/help.rs`:

- `src/pages/reference/{forge,cast,anvil,chisel}/`.
- `sidebar/forge-cli-reference.ts`, `cast-cli-reference.ts`,
  `anvil-cli-reference.ts`, and `chisel-cli-reference.ts`.

Fix CLI signatures, option text, and categories in Foundry first, then regenerate
the book. Do not hand-edit generated CLI help to disagree with the binary. A
separate authored guide may explain workflow, safety, or migration context that
does not belong in `--help` output.

Captured output in `src/snippets/output/` is also generator-owned. Regenerate it
with the matching installed Foundry version instead of manually normalizing a
stale snapshot.

### Lint reference pages

Follow Foundry's `crates/lint/docs/README.md` for lint documentation style. Edit canonical lint
explanations only in Foundry's `crates/lint/docs/`, then run
`vp run import:lints -- --foundry /path/to/foundry`. Lint page bodies and their
generated navigation are generator-owned; do not edit those copies by hand.
Preserve public kebab-case IDs. Commit the generated snapshots together with
`scripts/lint-docs-manifest.json`, which records the source commit, just as the
cheatcode manifest refresh commits its generated snapshot.

Run `vp run import:lints -- --check` to validate committed generated output
offline. Add `--foundry /path/to/foundry` to compare it with that source checkout.
The importer validates required sections and examples. Verify the rendered Vocs output.
The weekly update workflow refreshes lint references and the
cheatcode manifest from the exact same commit as its installed Forge binary.

### Config reference

Per-key documentation in `src/pages/config/reference/` is generated from Foundry's
`crates/config/assets/config-reference.json`, which `cargo config-reference` builds from the doc
comments of the config fields in `crates/config`. Edit a key's description, type, or default in
Foundry, then run `vp run import:config -- --foundry /path/to/foundry`. The importer owns:

- The content of every region between `{/* config-reference:begin ... */}` and
  `{/* config-reference:end */}` markers.
- All of `default-config.mdx`.
- `scripts/config-reference.json`, the snapshot of the source file and its Foundry commit.

Authored prose outside regions (page intros, workflow sections, examples, and documentation of
nested tables the source does not list, such as `model_checker` fields) is yours to edit.

A begin marker takes these attributes:

- `keys="a b.* c"`: keys the region renders, where `b.*` stands for every key below `b`,
  ordered by the first pattern each key matches, then by source order.
- `level=4`: heading level of each key (default 4). Keys nest one level below a table key in the
  same region, except below a section's own table, such as `[fuzz]`.
- `fallback title="Other settings"`: the one region that receives keys no other region claims.

Each key belongs to exactly one region. An exact key name claims a key over `.*`, so a page can
take `fuzz.run` while another takes `fuzz.*`; two regions claiming a key equally fail the import.
New Foundry keys that no region matches land in the fallback region on
`build-and-runtime.mdx` with a warning; move them to a fitting region, then run
`vp run import:config` without `--foundry` to re-render the snapshot.

Run `vp run import:config -- --check` to re-render the snapshot offline and fail on stale pages
or duplicate claims; it warns about fallback keys. Add `--foundry /path/to/foundry` to also
compare the snapshot with that checkout. The weekly update workflow imports the revision matching
its installed Forge binary.

### Forge-std reference

The function reference in `src/pages/reference/forge-std/` is generated from the NatSpec of the
latest forge-std release. Fix a description or signature in forge-std. To import a checkout by
hand, build its AST first:

```bash
$ (cd /path/to/forge-std && forge build src --ast)
$ vp run import:forge-std -- --forge-std /path/to/forge-std
```

The importer owns every region between `{/* forge-std:begin <name> */}` and
`{/* forge-std:end */}`, and `scripts/forge-std-reference.json`, the snapshot of the imported
release. A region is named after one contract or library; the `version` region states the imported
release. Authored prose outside regions is yours to edit. A function with a handwritten page, one
titled `` ## `name` ``, links to that page. Functions are H4 headings, so set `outline: 3` in the
frontmatter of a page with a region to list them in its outline.

Run `vp run import:forge-std -- --check` to fail offline on stale pages, unknown or duplicate
regions, and contracts without a region. When a new forge-std library warns about a missing
region, add one to a page, then run `vp run import:forge-std` without `--forge-std`. The weekly
update workflow imports the latest release.

### Source snippets

Put runnable Solidity examples under `src/snippets/projects/` and include them
from MDX:

```md
// [!include ~/snippets/projects/example/src/Example.sol]
```

Prefer physical snippets over duplicated inline Solidity. Keep a project small,
pin any behavior that affects the example, and test the exact command shown in
the page. Remove `out/`, `cache/`, broadcasts, generated bindings, and other
runtime artifacts before committing unless the page explicitly documents them.

## Validation

Match validation to the change:

1. Run `git diff --check` for every change.
2. Run the exact Foundry command used by a new or changed example.
3. Run `vp exec vocs build` for pages, navigation, snippets, links, or Vocs
   config.
4. Inspect generated `dist/public/llms.txt` or page Markdown under
   `dist/public/assets/md/` when a change affects agent retrieval.
5. Run `vp run build` when changing benchmark integration or the full
   production build path.

The Vocs build checks internal links and resolves included snippets into the
rendered pages. It does not compile Solidity examples for you. Do not commit
`dist/` or `node_modules/`.

## Version-sensitive documentation

Foundry ships frequent nightly releases. When behavior may have changed:

1. Record `forge --version` and the equivalent version for the relevant tool.
2. Compare installed `--help` output with current Foundry source.
3. Prefer the version the page claims to document; state meaningful nightly or
   stable differences instead of silently combining them.
4. Link conceptual guidance to the exact generated reference page.

If the book, installed binary, and current source disagree, report the mismatch
in the pull request. Keep speculative future behavior out of user-facing docs.

## Repository hygiene

- Start each standalone documentation issue from `master` so reviewable pull
  requests do not depend on one another.
- Preserve unrelated worktree changes and submodule state.
- Do not add spelling-only or grammar-only pull requests.
- Keep redirects in `vercel.json` when moving or replacing a public route.
- Use Conventional Commit subjects such as `docs(forge): add ...` or
  `chore(output): update ...`.
