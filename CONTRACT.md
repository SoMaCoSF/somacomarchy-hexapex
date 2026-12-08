<!--
Ghost Catalog: SOM-DOC-11163-v1.0.0
The hexapex.content/1 contract spec — the content contract both
Hexapex seats consume. Canonical home: this repo
(SoMaCoSF/somacomarchy-hexapex), content/hexapex-content.json.
-->

# The content contract — hexapex.content/1

Panes and elements are **data**. Iterating on Hexapex means
editing records, never code: both renderers (the OMEN-02 panel
and the web scaffold) are generic walkers over this contract.

## Shape

```json
{
  "contract": "hexapex.content/1",
  "stamp": "SOM-DOC-11163",
  "title": "The Multiplexer Stack",
  "root": "stack",
  "elements": [ <element>, ... ]
}
```

An **element**:

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | the address; unique, path segment in the web URL |
| `name` | yes | the tile label and the pane title |
| `gloss` | yes | one line: what the thing *means* (gloss-first law) |
| `kind` | yes | `plate` · `region` · `member` · `facet` · `view` · `layer` |
| `eyebrow` | no | the pane's address line (stamp, kind, source) |
| `body` | no | a paragraph of documentation under the gloss |
| `facts` | no | `[{k, v}]` receipt rows, stated from the governing record |
| `record` | no | the door out: a repo, a page, a plate — root-absolute or full URL |
| `plate` | no | an SVG plate the web seat shows on the pane (root-absolute) |
| `children` | yes | the directions from this pane: element ids, in display order |
| `version` / `status` | no | fleet facts, verbatim from the registry where they exist |

## The laws the contract enforces

1. **Every child resolves.** A direction that lands nowhere
   fails the build — the validator (`hexapex_common.validate`,
   run by the test suite and the web builder) rejects dangling
   ids, duplicate ids, and elements unreachable from the root.
2. **Every element is a pane.** Navigation is total: any id in
   the file can be deep-linked (`#/compute/rex/rex-bridge` on
   the web, the persisted path in the panel) and renders.
3. **Facts trace to records.** A fact row states what its
   governing record states — versions and statuses from the
   fleet registry, exercise results from their build notes.
   The renderer never upgrades a grade.
4. **One canonical file.** This repo's
   `content/hexapex-content.json`. The web seat deploys a
   mirror produced by its builder from this file and
   sha-checked at build time; the panel reads its own checkout.
   An edit lands on the panel through the fleet update pull,
   on the web through a deploy — both from this one source.

## The walk

A **path** is a list of ids, root-first. The current pane is
the last id; its children are the directions offered; the
breadcrumb is the path itself. State is the path — in the URL
on the web, in `bin/hexapex-state` on the box — so a view is
shareable and the panel reopens where it was left.
