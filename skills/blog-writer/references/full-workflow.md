# Full Blog Workflow

## Step 6 — Reading order

Read these reference files in order:

1. Every personal identity file in the resolver's `read_order`, stopping before the first
   corporate file. Read its entry point first and follow its routing. For a legacy identity,
   this starts with `persona/voice.md`. If there is no personal identity, use the generic
   tone guide for expression without inventing an individual persona.
2. Every corporate identity file in `read_order`, if selected. Read its entry point first
   and follow its routing. Record any explicit conflict the assignment does not resolve.
3. `persona/framework.md` for a legacy identity, if it exists and has content. It defines
   post-level architecture and overrides `skills/blog-writer/references/blog-anatomy.md`
   and the narrative-density doctrine in `skills/blog-writer/references/tone-guide.md`.
4. `skills/blog-writer/references/voice-calibration.md` — The evidence gate for personal
   voice, assignment-mode matching, paragraph continuity, and independent completion states.
5. `skills/blog-writer/references/tone-guide.md` — The generic writing framework. Narrative density rules,
   anti-pattern index, tone calibration, TLDR format.
6. `skills/blog-writer/references/ai-anti-patterns.md` — the catalog of named AI writing patterns to never use. Each has
   symptoms, examples, structural variants, and alternatives. The anti-pattern check in
   Phase 3 and 4 scans the draft against this file.
7. `skills/blog-writer/references/structural-audits.md` — Six discourse-level audits that work above the
   sentence: theme explicitness, structural tidiness, emotion mode, reference specificity,
   reader engagement, and shape convergence. Audits 1, 2, and 6 run on the outline in Phase 2;
   audits 3, 4, and 5 run on the prose in Phase 3 and 4.
8. `skills/blog-writer/references/process.md` — The workflow from transcript to published draft.
9. `skills/blog-writer/references/blog-anatomy.md` — Post shape (TLDR, hook, technical meat, CTA, bio) and
   series handling. Fallback only — a selected personal `composition` resource, including
   legacy `persona/framework.md`, overrides it.
10. Product-context resources from selected identities. Scan an index to know what is
   available, then fetch only relevant sources during Phase 0. A legacy
   `persona/product.md` remains available but does not activate corporate identity.

## Step 9 — Audit 6

Route on the exit code:

- **Exit 0, `can_fire` false** — no verdict is possible. Report the `blocked_by` code and continue.
- **Exit 0, `converged` false** — the planned shape differs enough. Proceed silently.
- **Exit 0, `converged` true** — the audit fired. Follow the correction loop below before locking.
- **Exit 1** — the history exists but is unusable. Report the script's diagnostic and continue without audit 6.
- Never delete or overwrite an unusable history file.
- **Exit 2** — a tool error. Report the diagnostic and stop.

`blocked_by` says why no verdict was possible, and the three need different answers. Do not
report one as another:

- `no_history` — nothing recorded yet. Normal for a new author.
- `insufficient_history` — some posts recorded, not enough yet.
- `newer_records` — a newer plugin wrote part of the history, so this install cannot read the
  most recent posts. The fix is updating the plugin, not writing more posts.

On a `converged` verdict, verify before acting. The shape history is a hint, not authority.
Check each entry in `compared_posts` against the actual post.

Where a record disagrees, the post wins. Correct it by re-recording that post through
`record-post-shape.sh` (Step 12's script) with the corrected values, passing back every
field the entry carries — its `interventions` included, since re-recording without them
replaces the list with an empty one. Never hand-edit the JSON; the writer owns the file.
Then re-run the check.

Once the verdict is built on verified records, change the axes in `converged_axes`, re-run
on the revised plan, and repeat until it reports no convergence.

## Steps 10 and 11 — Draft and revision checks

Six rules bind Steps 10 and 11:

**Identity adherence.** When personal identity is selected, re-read its entry point, voice
resource, and selected calibration passages before every writing action — before this
draft, before every Step 11 revision, and before the anti-pattern rewrite voice-calibration
check. Name the assignment mode, calibration readiness, and passages used. If corporate identity is
selected, re-read its entry point and name its consequential requirements too.

**Voice calibration adherence.** Follow `skills/blog-writer/references/voice-calibration.md`.
Compare the pre-edit and post-edit prose on narrator presence, spoken cadence, connective
flow, reader relationship, and argument movement. Run the paragraph continuity check after
prose edits. Verify author preservation against source and revision passages before
delivery. Report author preservation, mechanical sweep, manual anti-pattern review, voice
calibration, and paragraph continuity as independent states. Never report voice as
calibrated while its evidence gate is unresolved.

**Anti-pattern check adherence.** Follow the three rules under "Running the check" at the
top of `skills/blog-writer/references/ai-anti-patterns.md` — re-read the file first, run the three-pass
procedure in order, and never invent a pattern the file or mechanical sweep does not define.

**Mechanical sweep adherence.** Read the draft and write the review log first, then run
the draft-mode command and exit-code routing in
`skills/blog-writer/references/sweep-review.md`. Record a disposition for every hit.
Preserve raw findings when a contextual stylistic hit is retained. Run the catalog's
manual checks after either successful sweep exit. Rerun after a completed editing pass.

**Structural check adherence.** Run audits 3, 4, and 5 from
`skills/blog-writer/references/structural-audits.md` one at a time, after the anti-pattern
passes. Read the personal voice resource first when selected. Where the profile already prescribes the human-side
behavior, the audit is a drift check rather than a new rule. Never apply more than two
interventions from the menu to one post.

Run paragraph continuity after those audits. It is a voice-calibration check, not a seventh
structural intervention, and it does not change the two-intervention limit.

**Corporate review adherence.** If the selected corporate identity declares an
`editorial-review` resource, run it after the generic structural checks. Apply its scoped
requirements, then rerun the sweep and source-to-revision preservation check.
