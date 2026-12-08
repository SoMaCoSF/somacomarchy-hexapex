<!--
Ghost Catalog: SOM-DOC-11163-v1.0.0
BUILD NOTE — Hexapex scaffold (SOM-DOC-11163): the harness we
iterate on. Two seats, one content contract: the web scaffold
at somacomarchy.somacosf.com/hexapex and the fleet panel
somacomarchy.hexapex on OMEN-02.
-->

# BUILD NOTE — SOM-DOC-11163 · HEXAPEX SCAFFOLD

## TOP HEADER

- **STAMP:** SOM-DOC-11163-v1.0.0 · plugin `somacomarchy.hexapex`
  0.1.0 · contract `hexapex.content/1` · 2026-12-08
- **BUILDER:**
  - Panel seat (this repo): `python3 -m unittest discover -s tests`
    · QML gate: `HOME=<fixture> LD_LIBRARY_PATH=<qml-rig>/syslibs/usr/lib/x86_64-linux-gnu <qml-rig>/venv/bin/python tests/qml_load_gate.py`
  - Web seat (sites tree): `python3 hexapex/build_hexapex.py`
    (mirror + validate + sha-assert) →
    `python3 nav/apply_nav.py` (spine stamp) →
    `python3 deploy-fleet.py` (full-union deploy)
  - Click-through: `node hexapex/clickthrough.mjs` (site tree)
  - Box install: `git clone https://github.com/SoMaCoSF/somacomarchy-hexapex ~/.config/omarchy/plugins/somacomarchy.hexapex` →
    `OMARCHY_PATH=/usr/share/omarchy omarchy-shell shell rescanPlugins`
- **VALIDATOR:**
  - Panel: the suite + gate above on final bytes; on the box,
    `bin/hexapex-probe` (one JSON object), `bin/hexapex-update-check`,
    `bin/hexapex-update`; sha256 of `git ls-files` vs the repo.
  - Web: fetch every union route, sha1 vs local bytes; rail-1
    block identity across the nine stamped routes; live
    `/hexapex/content.json` sha256 vs the canonical file.
- **THE MATH:**
  - Contract: 35 elements = 1 root plate + 5 regions + 16 fleet
    members + 5 Rex facets + 4 globe views + 4 topic layers.
    Deepest paths: 4 panes (`stack/compute/rex/rex-bridge`,
    `stack/globe/globe-topics/layer-geohex`).
  - Contract sha256: at scaffold ship `016b3717…`; after the
    exercise edit `56f9059a…` — the two seats and the box agree
    on the second value (see §4).
  - Checks: plugin suite 10/10 · QML gate 3/3 surfaces ·
    click-through 13 checks, 35/35 elements · union 80 files ·
    box install 23/23 files sha256-identical.

```mermaid
flowchart TD
  C["hexapex-content.json<br/>CANONICAL — this repo"] -->|panel reads its checkout| P["OMEN-02 panel<br/>somacomarchy.hexapex"]
  C -->|"build_hexapex.py mirror<br/>sha-asserted"| W["web seat<br/>/hexapex/ content.json"]
  E["edit records"] --> PUSH["git push"]
  PUSH -->|update-check: version + content-sha drift| UC["hexapex-update-check"]
  UC -->|state: available| UP["hexapex-update<br/>snapshot → pull --ff-only → standup"]
  UP --> P
  PUSH -->|builder + full-union deploy| W
```

## 1 · What this is

A **scaffold**: the reusable machinery for documentation crossed
with infographic architectural panels, plus a starter content
set proving it end to end. The interaction is the founder's
formulation: the plate is the interface — clicking an element
**selects that direction**, and the element's own pane assembles
(its sub-diagram as hex tiles, its documentation, its facts,
its record). A spine/breadcrumb always shows the path taken
and walks it back. It is iteration infrastructure, not a
finished surface; §5 lists what the founder's clicks judge.

## 2 · The content contract (the iteration surface)

Panes and elements are **data**: `content/hexapex-content.json`,
schema `hexapex.content/1` (full spec: CONTRACT.md in this
repo). An element carries `id, name, gloss, kind, eyebrow,
children, record`, optional `body`, `facts` (receipt rows),
`plate` (an SVG from the SOM-DOC-11153 set), and fleet
`version`/`status` where they exist. The validator — run by
the panel suite and by the web builder — rejects dangling
directions, duplicate ids, and elements unreachable from the
root: **a click that goes nowhere fails the build**, on either
seat.

**Canonical home: this repo** (`SoMaCoSF/somacomarchy-hexapex`).
Reason: the panel's update path pulls this repo, so the
iteration loop (edit → push → panel applies) only closes if
the records ride it. The web seat deploys a build-time mirror
(`hexapex/content.json`) produced by `build_hexapex.py` from
the canonical file and sha-asserted at build time; it never
edits records itself.

Starter content = the fleet/globe multiplexer stack: the root
plate (the fleet vectored-harness plate), five regions, all 16
fleet members with versions/statuses verbatim from the fleet
registry, five Rex facets (sessions, bridge, Tailscale leg,
receipts, standup — from SOM-DOC-11140/11142/11148), the four
globe views, and the topics layer's four strata (from
SOM-DOC-11156/11157/11160/11161). Facts trace to those records;
no grade is upgraded anywhere.

## 3 · The two seats

**Web** — `somacomarchy.somacosf.com/hexapex/`: a generic
walker (`hexapex.js`) over the mirror. State is the path in
the URL hash (`#/stack/compute/rex/rex-bridge`), deep-linkable
and reload-safe. Transitions are one system: the pane
dissolves out (opacity/translate/blur, 160 ms) and the next
layers in; `prefers-reduced-motion` swaps instantly, in CSS
and in the walker both. Hex tiles are clip-path hexagons
(LCARS-HEX: the tile is the entity); gold appears only on the
active spine tab and the current breadcrumb segment. The page
carries the common SOMANAV spine — Hexapex joined the route
registry as the ninth route, and rail 1 is one distinct block
across all nine routes (active marker normalized).

**Box** — the fleet panel in this repo, a vectored harness:
manifest schemaVersion 1; seats Navigate (the same walker over
the same records, path persisted by `bin/hexapex-state`),
Standup (SOM-DOC-11143: elements content/elements/version,
fired on launch and on update), Update (the SOM-DOC-11016
contract seat), Docs (README + contract spec in-panel);
`bin/hexapex-probe` prints one JSON object and carries the
full records plus `sampleGloss`, the exercise canary. One
focus addition to the inherited check: **content drift** —
this plugin's release is its content, so when the version
stands still but the contract sha differs upstream, the check
reports `available` with the reason stated (inside the 11016
grammar; the panel's Update button enables on it unchanged).

## 4 · The update loop, exercised (receipts, not assertion)

1. Install: clone onto OMEN-02 at `65153a9`; probe answered
   (35 elements, valid); **23/23 files sha256-identical** to
   the repo; the first probe fired the launch standup
   (unknowns, first-fire semantics).
2. A code-only push (`f07d90e` content-drift check, `78d2fee`
   test fix) was pulled by `bin/hexapex-update` on the box:
   `verdict: updated somacomarchy.hexapex: 0.1.0 -> 0.1.0
   (content rides the same pull)`; gloss unchanged, as expected.
3. The exercise edit — commit `f845409`, one word in the Rex
   gloss: *terminal → session*. On the box, before the update:

   ```
   "state": "available",
   "reason": "content records changed upstream (contract sha
              differs); plugin version unchanged",
   "content": { "current":  "016b371783f3e10e216be7dee359ff…",
                "upstream": "56f9059a403196ff6e67e218071…" }
   ```

4. `bin/hexapex-update` pulled `f845409` and fired the standup.
   Probe readback on the box:

   ```
   sampleGloss: The session multiplexer as a fleet harness: …
   content sha256: 56f9059a403196ff6e67e218071a2c4d14216dff…
   standup: content -> changed · elements -> restored ·
            version -> restored · unknowns: none
   ```

5. Web seat refreshed the same act: builder re-mirrored,
   full-union deploy `dpl_Gc6UBeSHFpNt4WUUTDeogDGJdr4h` READY,
   union 80/80 sha-identical, live `/hexapex/content.json`
   sha256 `56f9059a…` with the new gloss. **Both seats render
   the same records at the same sha.** (First web deploy of the
   scaffold: `dpl_An5tJrpz7BXowmFVkBJpmd9GtiNT`.)

## 5 · Iteration points — what the founder's clicks judge

- **Transition feel.** Dissolve-out 160 ms + layer-in is a
  first guess, in one place (`hexapex.js` `show()` + the
  `.pane` CSS); the panel seat has no transition yet — QML
  pane swap is instant. Judge whether the web feel is the one
  to port.
- **Hex density.** Tiles are 168×148, one size for every kind.
  Regions, members, facets, and layers all wear the same hex;
  whether kinds should differ in size or weight is open.
- **Pane grammar.** Eyebrow → name → gloss → body → plate →
  facts → record door → direction tiles. Facts are receipt
  rows; the record is the only door out. Nothing else is on a
  pane — additions are contract fields, not layout changes.
- **Stubbed, stated:** no search, no category chips on the
  stage (STYLE.md §5 filtering is a later round); the panel's
  bar widget shows the last-stood-on pane name and nothing
  more; Sculta-derived forms are a later phase — plates are
  the fleet's existing SVGs.

## 6 · Verification summary

| Check | Result |
|---|---|
| Plugin suite (final bytes) | 10/10 |
| QML load gate (Panel, Service, HexTile) | 3/3 created, 0 errors, 0 invalid assignments |
| Web click-through (local bytes, sha-identical to live) | 13/13 checks; deep path by real clicks; breadcrumb walk-back; deep link + reload; **35/35 elements render — no dead clicks**; reduced-motion pass |
| Deploys | `dpl_An5tJrpz…` (scaffold), `dpl_Gc6UBeSH…` (exercise refresh), both READY |
| Union verification | 80/80 files 200 + sha1-identical, both deploys |
| Rail 1 identity | 1 distinct block across 9 routes |
| Box install | clone at `65153a9`, 23/23 sha256, probe valid |
| Update loop | §4, verbatim receipts |

## 7 · Seams, at full size

- **Panel rendering on OMEN-02 is UNVERIFIED from here** —
  the probe, verbs, and update path are exercised on the box;
  the QML surfaces pass the load gate on this VM; whether the
  panel *renders* is the founder's grade, as with every fleet
  panel. BarWidget.qml follows Main's shipped pattern
  import-for-import and is not a gate surface (the rig stubs
  no qs.Ui).
- **Live web render** is graded fetched + sha-matched +
  locally rendered: headless screenshots run against local
  bytes sha-identical to the live files (the VM's proxy blocks
  live-URL screenshots — the standing seam). The founder's
  open of the page is the seen-grade.
- Coordinate clicks on breadcrumb segments can land on the
  sticky spine after scroll-into-view (the estate template's
  known overlap); the exercise dispatches the crumb click in
  JS — the same handler a tap runs — and says so in the
  harness source.
- The fleet registry gained the hexapex row (17 rows, status
  `built`); the registry's conversation row still reads 0.4.13
  against the tree's 0.4.15 — pre-existing drift, untouched here.
