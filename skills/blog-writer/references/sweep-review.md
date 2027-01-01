# Sweep review and delivery

`<blog-writer-dir>` in the commands below is blog-writer's own skill directory. If
blog-writer loaded this file, use its base directory. Otherwise use the sibling
`acr__jbaruch__blog-writer__blog-writer` directory beside the loading skill. In a source
checkout the sibling is named `blog-writer`.

Shared procedure for blog, social and scoped work. Replace `<draft-path>` with the
actual artifact path. For pasted prose, put a working copy in a temporary file; do not
create a blog home or rename the user's artifact merely to run a check.

Read first, then sweep. In every pass, apply the catalog to the whole draft and write the
review log below before running the sweep. Then run it:

```bash
python3 <blog-writer-dir>/sweep.py --mode draft --log <log-path> <draft-path>
```

A hit the log does not already cover is a miss of the reading: add its disposition to the
log. Hits read before the draft become the review, which is the failure this order
prevents.

Run with `--mode final --log <log-path>` on the final artifact before claiming it ready. For a review-only
request, run it on the unchanged input and report blockers without modifying that input.

For social composition, sweep RU and EN separately in draft and final modes, even
for a single sentence. Use the full catalog on each. Keep recent cards out of
`--history`. Recheck both halves after edits and require resolved personal calibration.

If the assignment sets a sentence limit, pass it as `--sentence-cap N` in both modes.
For `short-reply review`, use a cap of three or the caller's stricter limit, and sweep
each language version separately.
For blog and scoped work, if the writer provides earlier pieces, add `--history PATH`
with a UTF-8 file or a flat directory of UTF-8 files. The current draft is skipped.
History matches show shared word runs in both pieces. Review each for recycled phrasing.
A match at the opening or closing of a piece in a series is a series formula ("This one
is for breakfast", "Play the next episode on the plane"). Keep it only when the format
requires it and this reader needs it at this point; say it once per piece.
For counting and matching rules, see `skills/blog-writer/sweep.py`
(`sweep_sentence_cap`, `history_words`, and `sweep_history`).
The interchangeability test (#36) still needs a reader even if there are no matches.

## Read the result

- Exit 0: no raw hits. The sweep alone is partial coverage. Run the applicable manual
  review below.
- Exit 1: read every hit and apply the dispositions below. Do not loop to zero at the
  expense of the assignment. Retained matches remain hits with exit 1.
- Exit 2: report the tool diagnostic. Do not claim the check ran or the artifact is ready.
- Exit 3: the review log is missing or has problems, listed in `review_log.problems` and on
  stderr, or it is complete with open findings (`review_log.state: open`). A final run
  without `--log` always exits 3. Do the missing reading and fix the log, or report the
  open findings; never describe the artifact as ready on exit 3.

Stdout carries `mode`, `hits`, `candidates`, `observations`, and `coverage`.
Each hit has `pattern`, `label`, `line`, `detail`, `context`, `token`, `verify_context`, and
`review`. `token` identifies literal residue; aggregate counting hits use null.
`review` is the required/contextual routing signal; its classification belongs to
`skills/blog-writer/sweep.py` (`CONTEXTUAL_PATTERNS`), not to an inferred exemption.
Read the full passage at the reported line; `context` is only a truncated preview.
`verify_context` requires checking sentence segmentation, not assuming it was wrong.

`candidates.assistant_chatter` carries phrases to judge with their emitted `test`.
Remove assistant-to-author residue, retain intentional reader-facing prose, and record
that decision. Em-dash observations inform the catalog's calibration judgment and never
constitute findings on their own. `coverage` names what ran and what still needs reading;
`not_run_judgment` is not an exhaustive list of unexamined catalog patterns.
The coverage lists distinguish English-only phrase matching, English/Russian reply cues,
and checks that work on text shape without detecting its language.

## Give every hit a disposition

For `review: required`, correct every confirmed hit regardless of author preference.
When `verify_context` is set, record any demonstrated segmentation artifact with the
actual sentence boundary and the mistaken split.
For `review: contextual`, verify the segmentation and apply the catalog's actual test to
the whole passage in its assignment. Record one of:

- **Rewrite:** name the defect and make the smallest correction that retains the protected
  meaning and rhetorical function. Avoid padding, invented facts, and unrelated rewording.
- **Retain:** cite the passage, its source or explicit author direction, and the concrete
  function the construction serves here. Explain why removing it harms that function or
  why the pattern's contextual test does not establish a defect. An earned contrast,
  short answer, or setup/payoff is not a quota to reproduce elsewhere.
- **Segmentation artifact:** cite the actual sentence boundary and the mistaken split.
  A real arithmetic match cannot use this disposition.

"It is the author's voice" without passage evidence is insufficient. So is "it is
my deliberate device": a construction the assistant wrote for effect in this
session carries no retention weight, and a genre the author requested is not a
source. Retention needs the author's own wording, their explicit direction about
that passage, or the catalog's own test failing to establish a defect. Endorsement establishes
an assignment preference, not factual truth or independent authorship. Unsupported claims,
fabricated experience, citation problems, and scope violations still require correction or
an explicit unresolved report; they cannot inherit a stylistic retention decision.
Do not hide, filter, or relabel retained hits as a clean sweep. A retention applies only
to that passage in that assignment; reassess after changes to it or its surrounding argument.
If a requested exact wording conflicts with a non-stylistic requirement, identify the
conflict rather than silently changing the user's intent or declaring the artifact ready.

## Complete the editing pass

After either exit 0 or 1, read the full anti-pattern catalog and complete its contextual
checks unless scoped prose work selected the explicit short-reply route below. On either
route, match strings are not automatic defects. Apply the same passage-specific
retention test to manual stylistic matches, including supported parallel or interrogative
rhetoric. Generic style preferences do not override evidenced assignment choices.

A manual review applies each pattern's test to the text, not its symptom list. For every
sentence, ask who does each verb, what the sentence claims, and what is lost if it goes.
Reporting that the listed symptom words do not appear is a lexical search, which is the
sweep's job, and it does not count as a manual review of any pattern.

Record the manual review as a log file, written while reading. An excerpt:

```text
review: full
#1 | every sentence
#30 | every sentence
- kept: One more thing before you move on. | on-location navigation to the next stop
- changed: Here is the shape. => The van leaves at nine. | spoken header, #30
- changed: Practical notes. => | spoken header, cut
- advice: the second section could name the fire
#53 | every sentence
- artifact: That is deliberate. | the sentence ends at "1911."; the split is mistaken
HISTORY:OVERLAP | opening and closing sentences
- kept: This one is for breakfast | the format opens every day overview this way
```

- The first line is `review: full`, or `review: targeted` for the short-reply review.
- One entry per catalog pattern (all of them for `full`, the short-reply entries for
  `targeted`): its number and the scope its `**Test**` line was applied to ("every
  sentence", "paragraphs 2–5", "the section endings").
- Under an entry, one item per sentence changed or kept despite matching. `kept` and
  `artifact` quote the draft as written; `changed` gives the old text, `=>`, and the new
  text as it now stands, or nothing after `=>` for a deletion. `open` quotes a confirmed
  defect left in the text (a review-only request, or the backstop's last pass). Each ends
  with ` | ` and the reason.
- Every hit the sweep reports needs its own `kept` or `artifact` item under its pattern
  number (either number for `#28/#30`, the pattern name for other hits), quoting text on
  the hit's `line`. One item disposes of one hit; two hits in one sentence need two
  items. The exception is a run repeated across several earlier pieces: one
  `HISTORY:OVERLAP` item covers its hits on that line. A `review: required` hit is corrected or left `open`; it takes an `artifact`
  item only when it has `verify_context`.
- `review: targeted` needs `--sentence-cap 3` or less.
- Say who ran #43's test in its entry (a cold reader with the writer, or the writer
  alone).

The sweep checks the log's shape and quotes, not its judgment; an entry is a record that
the test was applied, so an entry written without the reading is a false report. Keep
the log beside the working draft, and return it only on routes that already return
review states; a copy-only route returns the copy.

After every editing pass, rerun the review on the whole draft, never only on the changed
sentences: a cut or a rewrite can break a sentence it did not touch, and a rerun scoped
to the change cannot see that. Before the rerun, check that every remaining reference to
earlier or later content (a callback, "that number", "as above", "the second case", a
pronoun) still points at something the draft contains.

A review asked to find problems will find some on every pass, so each pass is bounded by
what it may raise, not only by how many passes run:

- **A finding** names the pattern, quotes the sentence, and shows the test it fails (the
  restatement that needs the writer's intent, the deletion that loses nothing). "Could
  be tighter" is not a finding. Log such a note as advice and leave the sentence alone.
- **A repeat pass** reads the whole draft but raises only: defects in text changed since
  the previous pass, regressions those changes caused (including an orphaned reference),
  and findings the previous pass left open. A new objection to text the previous pass
  read and kept is not admissible. Factual errors and preservation failures are always
  admissible, and so is anything the cold reader raises in its first pass (#43), since
  the writer's keep cannot bind a reader who was not there.
- **No reversals.** A sentence an earlier pass kept with a recorded reason is not
  rewritten without new evidence.
- **Stop** when a pass raises no admissible finding. That is the normal end of the review.
- **Backstop:** at most three full passes of the assistant's own review-and-rewrite loop
  per language version, each covering the writer's review and the cold reader. A full
  pass here is one complete review of the draft; the three-pass anti-pattern check in
  `skills/blog-writer/references/process.md` (Pass 1, 2 and 3) is one full pass, not
  three. The third full pass reports findings without rewriting
  prose, since no later pass would review its edits; it may still make the deterministic
  corrections a `review: required` hit calls for, verified by rerunning the sweep. Reaching it with findings still open means
  the review is not converging. Report those findings as `unresolved` and say that the
  backstop stopped the review. The count restarts after any edit the author
  requests, and whenever the author changes the preservation contract (the claim, the
  reader's question, the sources, or the scope of the assignment): that is a new
  version, not another pass over the old one.

The log is part of the same bound: one entry per pattern, plus one line for each sentence
changed or kept despite matching, and one line per piece of advice.

### Short-reply review

Do not read the full catalog. Read the named entries below and look up only the
additional entries needed to judge reported hits or observations. The script's catalog
read counts headings, and its coverage note describes gaps relative to a full review.
Neither is editorial review. Keep all the same hit and candidate dispositions. Read
each version in its own language, including when the sweep reports no hits:

- **Opening and framing (#1, #44, #45).** Delete empty agreement or concession and
  check whether a contrast or hypothetical selection obscures the direct point.
  Keep a contrast, concession, or conditional that changes the meaning.
- **Actors and claims (#13, #43, #49).** For every sentence, name who does each verb
  and restate what it claims in plain words. Give the verb back to the person who acts,
  and rewrite a sentence whose restatement needs the writer's intent.
- **Ending (#29, #38).** Delete a restatement or wordy tail if nothing is lost.
  Cut an invented aphorism, kicker or impact capstone and end on the strongest
  concrete point.
- **Specificity (#36) and evidence.** Apply the interchangeability test. Check every
  claim against the supplied source and each version against the author's intended
  contribution. Correct or flag unsupported claims and lost meaning. Keep any
  caller-specified checks and report unresolved findings.

Use a `review: targeted` log. Report `Manual anti-pattern review: targeted (partial)`
when these checks have been performed, name the checks run, and state that the remaining catalog was not reviewed.
Report any unfinished required check as unresolved, never as a completed catalog review.

### Verify the final text

Complete source-to-revision preservation, argument continuity, accuracy, and any
selected corporate review. Rerun the sweep after all resulting edits, then verify
preservation and the applicable manual checks on that version. A local correction
need not reopen unrelated wording or ask for a new approval.

Delivery readiness within the chosen scope requires the applicable manual checks,
a final-mode run with `--log` that exits 0 or 1, no unresolved required hits,
a disposition for every contextual hit and assistant-chatter candidate, and no known
preservation regression or unresolved factual blocker. The raw exit may still be 1 for
documented segmentation artifacts or justified stylistic hits. Report the reasons for
those hits alongside the states in `skills/blog-writer/references/voice-calibration.md`.
Formal voice calibration may remain unresolved without erasing known assignment evidence.
A draft or review with unresolved work may be returned as such, never described as ready.
