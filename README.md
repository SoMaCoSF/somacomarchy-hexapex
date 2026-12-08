<!--
Ghost Catalog: SOM-DOC-11163-v1.0.0
somacomarchy.hexapex — the Hexapex panel: documentation crossed
with the infographic. Fleet plugin repo; the content contract in
this repo is canonical for both seats (this panel and the web
scaffold at somacomarchy.somacosf.com/hexapex).
-->

# Hexapex — somacomarchy.hexapex

Documentation crossed with the infographic architectural panel:
**the plate is the interface.** Panes and elements are data —
the `hexapex.content/1` records in
[`content/hexapex-content.json`](content/hexapex-content.json) —
and clicking a hex tile selects that direction: the tile's own
pane assembles (its sub-diagram as tiles, its documentation,
its facts, its record). A breadcrumb spine shows the path
taken and walks it back.

Two seats render the same records:

- **This panel** (OMEN-02): the fleet plugin in this repo.
- **The web** (somacomarchy.somacosf.com/hexapex): a scaffold
  page whose `content.json` is a build-time mirror of the
  canonical file here, sha-verified by its builder
  (`hexapex/build_hexapex.py` in the sites tree).

**This repo is canonical for the contract.** The iteration loop
is the fleet's own update path: edit the records → push →
press **Update** in the panel (or run `bin/hexapex-update`) →
the box checkout pulls fast-forward, a standup fires, and the
next summon renders the new records. No manual file copying,
on either seat's behalf: the web mirror is refreshed by its
builder from this repo at deploy time.

## The seats (Panel Standard)

| Seat | What it holds |
|---|---|
| Navigate | the pane walker over the contract records |
| Standup | the SOM-DOC-11143 statement (content sha, element count, version) |
| Update | the SOM-DOC-11016 contract seat: check, one Update button, one verdict |
| Docs | this README and the contract spec, in-panel |

## Verbs

| Verb | Contract |
|---|---|
| `bin/hexapex-probe` | one JSON status object; exit 0 always |
| `bin/hexapex-state` | persisted panel state (active tab, walker path) |
| `bin/hexapex-standup` | `fire [trigger]` / `latest`, schema `somacomarchy.standup/1` |
| `bin/hexapex-update-check` | SOM-DOC-11016 check object (raw manifest primary, ls-remote pin fallback) |
| `bin/hexapex-update` | snapshot → pull --ff-only → standup → one `verdict:` line |
| `bin/hexapex-docs` | the Docs seat's text source |

## Invocation doors

Bar widget (click summons) and the shell IPC target:
`omarchy-shell shell toggle somacomarchy.hexapex`.

## Build and verify (this VM)

```
python3 -m unittest discover -s tests
bin/hexapex-probe | python3 -m json.tool | head
```

Install on OMEN-02 is a git clone into
`~/.config/omarchy/plugins/somacomarchy.hexapex` (a checkout,
so the update pull works), then
`OMARCHY_PATH=/usr/share/omarchy omarchy-shell shell rescanPlugins`.
The full ship record is BUILD-NOTE-11163.md.
