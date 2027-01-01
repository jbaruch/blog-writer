# Changelog

## 1.1.68

### Fixed

- #38 no longer reports conditions such as "if the build does", "if anyone can" or "if
  you can't", which each needed a review-log item; "if needed; they don't" is still
  reported. Object what-clauses ("That is what we did.") stay reported: their shape is
  the echo's ("we knew what we shipped could"), and the log records the reading.
- A draft run repeated across several earlier pieces is one `HISTORY:OVERLAP` hit that
  names every earlier place, so it takes one log item instead of one per piece.

## 1.1.67

### Changed

- Read first, then sweep: each pass applies the catalog and writes the review log before
  the sweep runs, and a hit the log does not cover is a miss of the reading.
- `sweep.py --log` checks the review log: an entry for every catalog pattern (or the
  short-reply entries for `review: targeted`), quotes that are the draft's own text, and
  a disposition for every hit. A final run without a complete log exits 3, so a sweep
  alone can no longer report an artifact ready. The format is in `sweep-review.md`.
- Phrase lists grow on evidence only: a branch needs its phrasing in two pieces outside
  the corpus it was written from; a phrasing seen once goes into the catalog.

### Fixed

- #53 no longer reports "not a random-access structure" or "a random sample"; #38 again
  reports "if anything, doesn't" and "what we shipped wasn't"; #55 again reports "Do not
  try to reduce the city to one style".

## 1.1.66

### Added

- `sweep.py` reports more #28/#30 shapes (spoken headers like "Practical notes.", "Here is
  the shape", "is the interesting one", "What matters historically is", «Главное здесь»,
  «Теперь — почему»), #51's "Think about what that means" and "I'd like you to keep", and
  #53's negated chance ("not a random name", "was not improvised", «не случайна»).
- Variants: #5's mirrored denial and start-and-end mirror, and #30's withheld name.
- History overlap at the opening or closing of a series piece is reviewed as a series
  formula.

### Fixed

- #38 no longer reports "if you can", "what roots do" or "the way the old one did".
- #53 no longer reports «Я сознательно…» or "not accident insurance".
- #57 reports contracted forms ("isn't booked"); #55 no longer reports "Do not try to read
  the response body twice" or "a misleading name" in developer prose.

## 1.1.65

### Added

- The reader's job: scoped work and Phase 2 record who reads the artifact, where, and what
  they need to do, and Pass 1 asks of each sentence whether it serves that reader or the
  producer, the fact-checker or the brief.
- Pattern #57, status reports: booking, payment and production state read to a reader who
  needs only the action ("booked and confirmed", "As of this recording that train is not
  booked", «билеты уже куплены»).
- `sweep.py` reports #57 in English and Russian, and #55's unquoted corrections of a
  popular version («Важно не преувеличивать», «поправка к популярной истории», "Do not
  try to assign…"). #55's sibling contradictions are listed as a judgment.

### Changed

- #55 no longer keeps a status note about the time of recording; #57 owns booking and
  production state.

## 1.1.64

### Added

- Pattern #53, intent stamps: "That's deliberate.", "not an accident of layout",
  «Сезанн делал это сознательно» with no decider or evidence.
- Pattern #54, disclaimed judgment: the text builds a contrast and then disowns it ("I'm
  not going to make that into a lesson", «Никакого суждения тут нет»).
- Pattern #55, production residue: corrections of claims the reader never met («Фраза
  «Парижу понравилось» была бы красивой, но неверной») and mentions of the brief or the
  text's own obligations.
- Pattern #56, category-swap reveals: an object re-identified as another domain's thing
  ("Which makes the trim a sample card") as the payoff of every section. Review only.
- Variants: #1's stock foil ("not decoration"), #5's perception forecast ("You'll smell
  them before you see them"), #29's biography epitaph, and #38's equivalence callback
  («Круг замкнулся»).
- `sweep.py` reports #53–#55 in English and Russian as contextual hits; #56 is listed as a
  judgment.

### Changed

- The #50 hit offers keeping an uncertainty that is itself the fact; the #30 importance
  stem no longer drops "The interesting part to note is…"; the final-pass rule names the
  third full pass.

## 1.1.63

### Added

- Pattern #50, performed accuracy: the text narrates its care about facts ("I'd like to
  be more precise about that year, and I can't") or reports uncertainty where an
  approximation belongs ("though sources argue about the exact figure"). Found across
  42,000 words of English and Russian tour narration that passed review.
- Pattern #51, handling instructions: the reader is told to hold, carry or sit with an
  idea, or to take a moment, instead of being given its consequence.
- Pattern #52, essence claims: a detail is declared the whole point or a whole era "in
  one view" without the text showing what it explains.
- #30 names the importance stem, the "one idea to carry" announcement and the countdown
  ("One last thing", «И последнее»); #31 names the verdict stamp after a fact ("That
  distinction matters.", «Это важно.»).
- `sweep.py` reports all of these in English and Russian as contextual hits.

### Changed

- The third and final review pass reports findings without rewriting, since no later
  pass would review its edits.
- The #4 and #32 tests say when to keep a fragment run or a second number.
- #49's degree-idiom exclusion lists comparatives instead of matching any "-er" word, so
  "Each service gets a little helper" is reported.

## 1.1.62

### Added

- Pattern #49, displaced agent: a thing takes the verb of the person who acts ("Each
  timeline gets a timestamp", "lead time never sees the wait"). `sweep.py` reports
  "gets" allocations in English and Russian and a perceiving "it" in English, from the
  visible prose; noun and Russian subjects that see or know, and the "has", "needs" and
  "finishes" forms, stay with the review.
- Every catalog pattern now has exactly one `**Test**` line: the question asked of each
  sentence and what to do with the answer. 33 patterns had only symptoms and examples,
  so a manual review had nothing to apply but the word lists; the named tests that did
  exist now share the label.
- The preservation contract records the question a reply answers and the kind of answer
  it asks for, and delivery fails when the text answers a different one.

### Changed

- A manual review applies each pattern's test and keeps a written log: per pattern, the
  scope tested and the sentences changed or kept despite matching. The log lives in
  working notes and is returned only on routes that return review states. Reporting that no symptom words appear is the sweep's
  job and no longer counts as a review. The short-reply route now checks actors and
  claims.
- #43's paraphrase test is run by a cold reader (a subagent with only the text and the
  reader's question) where the runtime allows one, since the writer fills in the missing
  meaning. It restates assertions as claims and questions as questions, asks what the
  reader will do only of sentences that tell them to act, and reads the whole draft in
  every full pass; its first-pass findings stand even on sentences the writer kept. The
  writer keeps the verdict. After every editing pass
  the review reruns on the whole draft, because a cut can orphan a later reference, and
  each remaining reference is checked for its antecedent. A repeat pass may raise only
  defects in changed text, regressions they caused, and findings left open, and it may not
  reverse a sentence kept with a reason. The review stops when a pass raises nothing
  admissible; three full passes per language version is a backstop, and findings left
  there are reported as unresolved. The cap covers the assistant's own
  review-and-rewrite loop and restarts after any author-requested edit. Phase 4 reruns
  and scoped edits now read the whole draft for what a change broke.
- Motivating failure: a reply to a program committee passed a claimed full manual review
  and a clean sweep three times. The review had matched #13's symptom words, the
  paraphrase test had been run by the writer, and the reply answered a different
  question than the reviewer asked.

## 1.1.61

### Added

- Compose Russian and English replies, repost commentary and quote posts from a
  sourced position and verified author examples in the same mode. Both drafts
  receive full editorial review before delivery.

## 1.1.60

### Changed

- Load the full reading order, shape audit instructions and draft checks on demand
  so scoped edits carry less context after compaction.

## 1.1.59

### Added

- Pattern #48, invented imperative scenario: where the text needs evidence, it orders the
  reader into a made-up experiment and predicts the result ("Put ten agents on one role
  that can delete production buckets and any of the ten still can"). The test is to use
  the source's real case, or state the claim as a conditional with its subject.
  `sweep.py` reports the opening shape in English and Russian as a contextual hit.
- A clipped-verb echo variant of #38: a sentence that ends on an auxiliary with its verb
  elided ("…but quality won't", "…which one did"), used as a punchline. `sweep.py`
  reports the shape after "but", "and" or a semicolon, or at the end of a paragraph, and
  leaves comparatives alone.
- Motivating failure (#88): a short reply with both moves passed the full catalog and a
  clean final sweep, and the closed catalog kept the reviewer from flagging either.

## 1.1.58

### Changed

- Publish through coding-policy's pinned `publish-acr` action instead of the ACR reusable
  workflow. A separate job writes the GitHub release notes from the PRs merged since the
  previous tag, so a notes failure reruns alone without re-running `acr publish`.
- Replace the README's Tessl migration preview with the full sequence, verified end to end
  on a Tessl 1.1.52 consumer, including the two differences finalization asks you to accept.

## 1.1.57

### Added

- Pattern #47, wh-clause scaffolding: a paragraph held together by several different
  wh-words (pseudo-clefts like "What matters is", sentential ", which is why", frames
  like "That's where"). `sweep.py` reports a paragraph over its wh-density thresholds as
  a contextual hit. Questions are not counted.
- #38 paragraph capstones: a body paragraph that ends on a consequence or stakes line its
  own sentences never built, including a trailing clause grafted onto the last sentence.
  Audit 1 now counts them in drafted prose, and the judging half of Pass 1 delete-tests
  every paragraph's last sentence.

## 1.1.56

### Added

- Pattern #46, corrective source framing: mid-2026 cautions about how to read a source
  ("treat as X rather than Y", "does not by itself establish", "should be distinguished
  from") with no fact behind them. A caution that names a supported gap stays.
- `WP:AIPLACEHOLDER` sweep check: unfilled `INSERT_` tokens and dates whose month or day is
  still `XX` are required residue in both modes.
- New Wikipedia variants: "has shaped discussions about" under #20, and records that
  "identify" or "list" the subject plus "strong digital presence" under #42.
- The mid-2026 vocabulary list under #12, as concentration candidates only, since the
  source marks it possibly unreliable.

### Changed

- Em-dash overuse (#7/#8) is now a historical indicator (2022 to September 2026), per the
  2026-12-09 Wikipedia refresh. The sweep still reports em-dash observations.
- Promotional language (2023–2025), didactic disclaimers (2023–2024), and knowledge-cutoff
  statements (2022–2023) are weighted as historical indicators in #10, #12, #34, and #41.
  Their rewrite tests are unchanged.

## 1.1.55

### Changed

- Review short social replies with the existing sweep and targeted editorial checks. Full catalog review remains the default for substantive writing.

## 1.1.54

### Fixed

- Flag English and Russian agreement openers and first-person conditional cues in short drafts.
- Add optional comparisons against earlier pieces and an optional sentence cap.
- Report the checks run and preserve source lines through Markdown formatting.

## 1.1.53

### Changed

- Distribute all four skills and the script-location rule through Agentic Context Registry.
- Publish tagged releases after CI passes. Tests and editorial fixtures stay outside the package.
- Check the bundled catalog version against the latest ACR release metadata on GitHub.

### Added

- Pattern #43, intent-only sentences: prose that parses, sounds conclusive, and only means
  something to someone who already knows what it was meant to say. The other 42 patterns
  describe shapes, so a sentence can match none of them and still fail to make a claim —
  a verb taking the wrong object, a pronoun pointing at an abstraction, an aphorism where
  the mechanism belongs, a wink where the fact belongs. The paraphrase test: restate each
  load-bearing sentence alone as a claim someone could disagree with; if the restatement
  needs the writer's intent, the sentence has none of its own.
- The paraphrase test runs in the craft sweep, before Pass 2, and #43 is named in the
  script's judgment coverage so it cannot be skipped silently. The `cfp-abstract` skill
  routes to it explicitly, since one opaque sentence is a large fraction of a 200-word
  abstract.
- Motivating failure: "A model that can answer questions can also refuse them. So Alice's
  company gets one." Both sentences passed a full 43-pattern review, a clean sweep, and a
  craft sweep. You refuse a request, not a question, so the first sentence says the model
  declines to answer; "gets one" points at an abstraction two sentences back.

- New `cfp-abstract` skill for conference talk abstracts and their notes for the program
  committee. An abstract states what the talk is about and withholds the mechanism; the
  committee note carries every fact, figure, link and risk in a fixed field order. The
  skill separates the two readers explicitly, because writing either artifact into the
  other is the failure it exists to prevent.
- The skill encodes what a body must never carry: stage directions, interaction
  mechanics, delivery history, prior-delivery observations from a rhetoric vault, and any
  sentence that only lands for someone who has seen the speaker before. Framing the
  author supplies to explain a talk is guidance for the writer, never copy.
- A never-fabricate list: duration flexibility, recorded fallbacks, ratings, delivery
  counts, and stage practices the speaker has not stated. Ask or omit.
- For an undelivered talk, the skill requires establishing the spine before any copy is
  written, since prose over an undefined session slides under every review.

### Fixed

- Add #31's category claim: a subject, a copula and a category noun ("Context is an
  engineering problem"), usually handing over to a tidy list. `sweep.py` reports the
  shape; the verdict is a subject swap — replace the subject with an unrelated one from
  the same domain, and if the sentence still works it was never about its subject. This
  generalizes #36's interchangeability test, which was scoped to product copy only.
- Split Pass 2 into its two halves explicitly. The series half — comparing item skeletons
  inside every list, colon tail, and run of examples — is the half that gets skipped
  because the adjacent-pair half feels like the whole pass. The checked series must be
  named, so a half-run Pass 2 cannot be reported as complete.
- Run audit 1 (theme explicitness) on the prose in scoped work. Audits 1, 2 and 6 are
  outline audits, and scoped edits have no outline phase, so a sentence that states the
  artifact's point instead of showing it had no owner: no numbered pattern covers it and
  the audit never ran.
- Motivating failure: "Context is an engineering problem: artifacts you version, tools you
  match to the job, and a number that tells you whether any of it helped" survived a
  by-the-book pass. It fails the subject swap, two of its three items share one skeleton,
  and it states the theme the preceding paragraph already implied.

- Mechanize the countable half of #28 (labelling the device) and #30 (telegraphing).
  `sweep.py` now reports two enumerable shapes as contextual hits: a cataphoric clause
  that hands over to a colon ("and they all have names:", "it comes down to this:"), and
  the catalog's fixed openers ("here's the thing", "what if I told you", "the irony"). A
  colon sentence that names its own subject is not matched. Coverage rises to 6 patterns
  across 4 sweeps, and the residual read stays named in `not_run_judgment`.
- Add the clause-level delete test to Pass 1's judging half. The test applies to every
  deletable clause — coordinated clauses, clauses before a colon, sentence-initial
  adverbials — and is run over the assistant's own sentences first.
- State that drafting intent is not evidence. A clause written to satisfy a brief arrives
  at the check pre-labelled "deliberate"; that label is not a disposition, and a
  resemblance check against the catalog's examples passes anything phrased in a genre the
  examples do not quote.
- State that a requested register does not exempt its stock phrases. A trailer, a punchy
  open, or any other requested genre voice supplies the likeliest matches in the draft;
  name the conflict to the author instead of resolving it silently.
- Extend the retention rule in `sweep-review.md`: "it is my deliberate device" carries no
  more weight than an unevidenced voice claim.
- Motivating failure: a CFP abstract passed a full 42-pattern review with "Four things
  quietly wreck that architecture, and they all have names:" intact. Deleting the clause
  left the list untouched, which is #30's own test. The clause was assistant-written for a
  requested trailer register and was read back as intent rather than as a candidate.

## 1.1.51 — 2026-10-19

### Fixed

- **Script commands resolve from the skill's base directory.** Every command spelled its
  script as `.tessl/plugins/jbaruch/blog-writer/skills/blog-writer/...`, a path that exists
  only at the root of a Tessl consumer project. An agent running the skill elsewhere, such
  as a NanoClaw container whose project root is `/workspace/group` and whose skills live
  in `~/.claude/skills/tessl__blog-writer`, got file-not-found on the sweep, identity and
  catalog scripts, so the humanization pass could not finish (jbaruch/nanoclaw#1019). The
  commands now name `<blog-writer-dir>`, blog-writer's skill directory: the base directory
  the runtime announces for blog-writer itself, and `tessl__blog-writer` beside the loading
  skill in the shared references `cfp-abstract` and the identity skills also load, each of
  which defines the name so it never resolves to the wrong skill's directory.
  The new rule `blog-writer-script-location` is the authority for that lookup under
  coding-policy's Scoped Plugin Contracts carve-out: the loaders, the nine co-shipped
  scripts and the resolution contract, with `tests/test_script_location.sh` checking every
  command against it and resolving the lookup in a simulated install.

## 1.1.46 — 2026-09-18

### Fixed

- Add a source-to-revision preservation check for full drafting and scoped prose work
  (#69). Assignment-specific framing and endorsed wording protect claims, stance,
  argument progression, and rhetorical functions independently of formal personal voice
  readiness. Check within-paragraph placement as well as connections between paragraphs.
- Route existing-artifact edits, review-only requests, and non-blog writing directly to
  scoped work without blog setup, repeated planning approvals, or shape bookkeeping (#68).
  Reuse the same preservation and scanner-disposition procedures in both routes.
- Keep fragment-chain and sentence-length matches visible with an explicit contextual
  review classification. Require passage evidence to retain purposeful rhetoric; do not
  force filler or semantic loss to reach exit 0. Artifact corrections, unsupported facts,
  and unresolved finalization markers receive no voice waiver. Check preservation after
  scanner and corporate edits, and retain unaffected wording in local corrections.
- The motivating CFP session ran 1.1.42. Current-main 1.1.45 already improves the soul
  check, but reproduces the same three arithmetic hits on the supplied Goldratt and closing
  excerpts. This change addresses the remaining conflict between mandatory zero-hit
  rewrites and source-backed rhetoric, rather than attributing every past failure to it.

## 1.1.45 — 2026-09-18

### Fixed

- Make blog-writer discoverable for humanizer, humanization/humanisation, de-AI, AI-slop
  removal, and natural-prose editing requests even when the prompt does not mention a
  blog. Align the plugin description and README with the skill discovery wording.

## 1.1.44 — 2026-09-16

### Fixed

- Guard Wikipedia refresh comparisons with the executing plugin's installed version and
  registry latest version. Mismatched or unverified versions skip the comparison while
  drafting continues with the existing catalog, preventing already-shipped patterns from
  being reported as new (#63).
- Reconcile `Additionally` with its historical evidence weight; judge padded neutral triples
  without penalizing real enumerations; include inflated source counts and unsupported
  non-exhaustive hedges in vague attributions. Pass 3 now checks evidenced voice fidelity,
  with explicit ineffective-indicator boundaries. Clarify that heading hierarchy is not
  implemented by the scanner.
- Report spaced, closed, mixed, and line-boundary em dashes as arithmetic observations for
  same-mode voice calibration, without converting spacing into automatic findings.

## 1.1.43 — 2026-09-16

### Removed

- Retired the eval scenarios, instruction inventory, and summary metadata at the
  maintainer's request. Removed the scenario-generator dependency and obsolete
  packaging exclusion; publish-time evals remain disabled. Script tests continue
  to run. Eval inventory regeneration ([#33](https://github.com/jbaruch/blog-writer/issues/33))
  is no longer planned.

## 1.1.42 — 2026-09-04

### Fixed

- **The prose catalog now weights current tells by evidence instead of enforcing timeless
  punctuation rules** ([#57](https://github.com/jbaruch/blog-writer/issues/57)) — the
  2026-09-04 source says em dashes work only with other indicators and reports that, among
  contemporary models in its cited comparison, only Claude exceeded professional writers.
  That evidence moves paired asides and section counts from hard sweep hits to arithmetic
  observations judged against author identity, assignment mode, genre, and rhetorical
  function. Sentence-length uniformity stays in the arithmetic sweep because reading for
  content can hide a pattern that becomes clear in the counts. The coverage report names
  unexamined checks so an empty hit list is not mistaken for a complete prose review. The
  catalog adds ceremonial proof by coverage, extends vague relationships with
  `connected to`, aligns the current emphasize/enhance/highlight/showcase families while
  retaining weaker historical terms, and separates source indicators, Wikipedia/interface
  residue, developer-blog craft checks, and accuracy defects. A new eval fixture exercises
  the evidence tests and Markdown boundaries together.

## 1.1.41 — 2026-09-04

### Fixed

- **Finalization now catches leaked residue and unresolved draft machinery**
  ([#58](https://github.com/jbaruch/blog-writer/issues/58)) — `sweep.py` gains explicit
  draft and final modes. Both catch standalone ChatGPT citation tokens, Perplexity upload
  markers, and generalized writing wrappers with the exact token and source line. It also
  locates assistant-chatter phrases as contextual-review candidates with exact locations;
  those phrases are not unconditional findings because the same words can intentionally
  address a post's reader. Draft mode still permits the five supported asset placeholders
  and their VERIFY comments; final mode blocks them. Ordinary headings, lists, tables,
  repeated title metadata, and legitimate reader invitations remain valid blog Markdown.

## 1.1.40 — 2026-09-04

### Fixed

- **Personal voice calibration now requires representative prose from the assignment's
  writing mode** ([#53](https://github.com/jbaruch/blog-writer/issues/53)) — an approved
  identity or a list of rhetorical devices can no longer stand in for evidence. The writer
  selects two or three passages with known authorship, compares five voice dimensions before
  and after editing, checks paragraph continuity for card-deck flow, protects dependent
  punchlines and earned connective tissue, and reports mechanical, manual, and voice states
  independently. Two eval fixtures cover the unresolved-evidence path and an evidence-backed
  continuity repair. The personal-identity authoring contract now has a concrete v1 manifest
  template and a dedicated package reference shared by create, migrate, update, and audit
  paths.

## 1.1.39 — 2026-09-03

### Added

- **The anti-pattern refresh adds five current Wikipedia findings** ([#42](https://github.com/jbaruch/blog-writer/issues/42)) — `sweep.py` now detects leaked model-interface citations, AI-product tracking parameters, and thematic breaks repeated between every H2 section. The judgment catalog adds vague-connection and source-unavailability hedging checks, expands the existing vocabulary and corporate-language watchlists, weights vocabulary and synonym cycling by model era, and clarifies that ordinary transition words are weak evidence on their own.

## 1.1.38 — 2026-09-03

### Fixed

- **Reference paths now use one repository-relative convention** ([#46](https://github.com/jbaruch/blog-writer/issues/46)) — `SKILL.md` mixed repository-relative `skills/blog-writer/references/...` paths with skill-relative `references/...` paths. A real consumer install preserves the plugin root above `skills/blog-writer/`, and successful use confirms that resource resolution is not based on the consumer's shell directory. Every cross-reference in `SKILL.md` and its reference documents now uses the repository-relative form required by the authoring contract.

## 1.1.37 — 2026-09-03

### Changed

- **Step 10's mechanical-sweep routes now use atomic directives** ([#38](https://github.com/jbaruch/blog-writer/issues/38)) — the Exit 0, Exit 1, and Exit 2 bullets previously bundled interpretation, reading, rewriting, rerunning, and reporting actions. Splitting those actions makes each route scannable while preserving the context-verification exception that protects prose from rewrites based on split sentence artifacts. The script-invocation preamble also drops implementation rationale already archived in the changelog and keeps only its two directives.

## 1.1.36 — 2026-09-01

### Fixed

- **Shared writing identities are established and discovered before first-use selection**
  ([#51](https://github.com/jbaruch/blog-writer/issues/51)) — v1 creators named
  `~/.claude/blog-writer-identities/{personal,corporate}/<name>/` as a default but owned no
  lifecycle for the shared root. On a machine whose legacy persona already lived in Google
  Drive, a Port corporate identity fell back into the first blog project's `_blog-skill/`
  directory. A tested setup tool now probes or establishes the canonical directory or its
  user-selected symlink, reports dangling links and occupying files without replacing them,
  prepares both package directories, and discovers a legacy persona without modifying it.
- **A clean blog project offers validated shared packages instead of silently taking the
  legacy fallback** — first use enumerates manifest-valid personal and corporate candidates,
  rejects malformed and escaping entries, asks for personal selection at every candidate
  count, and keeps corporate selection explicit. Confirmed selection is written only after
  every resulting package resolves. The next session treats that schema-v2 project record
  as authoritative and performs no rediscovery.
- **Legacy migration now compiles into shared storage without rewriting its source** — the
  former migration contract added v1 files directly to the legacy directory, including
  through an established legacy symlink. The legacy package is now a read-only source for a
  new personal identity, preserving its path, target, and original files.

## 1.1.35 — 2026-09-01

### Publishing — keep local eval scenarios out of registry releases

Plugin publishing now passes Tessl's supported `--skip-evals` control through the shared `coding-policy` workflow. The six local scenarios remain available for deliberate development runs, while routine releases neither upload them to the registry nor launch credit-consuming task evals. Changed-skill quality reviews remain enabled.

## 1.1.34 — 2026-09-01

### Added

- **Personal identity creation is self-contained and correction-driven** — the creator now
  carries the v1 manifest and provenance contract in its own instructions, recognizes
  natural requests about tone and writing style, and re-presents corrected conclusions
  beside their cited sources before approval. It also owns an explicit legacy v0-to-v1
  rewrite that preserves the old files, excludes mixed product context from personal
  resources, and requires approval before selection.
- **Corporate identity creation has an explicit correction loop** — consequential creates
  and updates stay in `draft` while the user reviews the summary, guidance, inferences, and
  unresolved items. Rejected or corrected conclusions are revised, traced back to their
  cited sources, and presented again before the identity can return to `approved`.
- **Personal and corporate writing identities compose without collapsing into one persona** — personal identity owns expression, while an explicitly selected corporate identity owns audience, terminology, claims, evidence, positioning, and editorial constraints. Either layer can stand alone, and assignment instructions plus verified facts remain above both.
- **Two creator skills compile heterogeneous sources into a shared, provenance-aware package** — `create-personal-identity` and `create-corporate-identity` preserve source authority, distinguish explicit rules from observed patterns, keep contradictions visible, and require user approval before an identity becomes reusable.
- **A tested resolver and configuration writer own identity selection** — project configuration represents personal-only, corporate-only, and combined modes without accidentally activating a legacy persona. Selection schema v2 rejects new named-user paths; the writer migrates resolvable v1 values to absolute paths while the resolver remains dual-read. Resource roles survive shared-file declarations, paths stay inside each identity package, and the legacy `~/.claude/blog-writer-persona/` remains the fallback only when a project has no explicit selection.

## 1.1.33 — 2026-08-30

### Fixed

- **The freshness check reports its findings instead of writing them into a file that gets overwritten** (#41) — Step 5 ended with "update the file to incorporate them", naming `references/ai-anti-patterns.md`. In a consumer that path resolves inside the installed plugin, which `tessl install` re-materializes: the edit is erased on the next update, never reaches `jbaruch/blog-writer`, and never reaches any other consumer. Confirmed against the 1.1.29 install in a consumer repo, where the mount is committed to that repo's own git, so the edit would have landed in the wrong repository and still been clobbered. The instruction and the practice had already disagreed — #22 was a real finding from this step, and it arrived as an issue filed here and fixed here, which is the path that works.
- **What the report has to carry** — a bare "the article has something new" is not actionable, so each finding names three things: the article's own wording for the tell, the closest existing pattern or that there is none, and whether its verdict is a count or a judgment. The third is what routes the work, since the counting half belongs in `sweep.py` and the judging half in the catalog (#35). A refresh that finds nothing says so rather than going quiet.
- **The session continues on the current file either way** — a finding changes the skill through its own review; it never changes the draft being written in the session that noticed it.
- **The two other options were dropped**: a local overlay in the persona directory adds a second source of truth for the check to reconcile, and having the skill open an issue upstream puts issue-filing inside a writing workflow and runs into `jbaruch/coding-policy: external-repo-contributions` for anyone who is not the owner.

## 1.1.32 — 2026-08-30

### Changed

- **`tone-guide.md` points at the pattern list instead of carrying its own copy of it** — the "Quick index for scanning" restated all 39 patterns as one-liners, a second catalog with the same drift exposure the hardcoded count had, and one the 1.1.31 derivation could not protect: a pattern added to `ai-anti-patterns.md` leaves the index quietly short, and the agent reads both files. Verified nothing was lost before deleting — every term in the index resolves in the canonical file, including the one entry that looked unique (`the cursor blinked mockingly`, which is in #39's tell line and its examples). The section now names the canonical file and states that this one carries no copy, so the index does not grow back.
- **`process.md`'s six pattern mentions stay** — they name the test that decides each judgment pattern (the delete test, the interchangeability test, whether two numbers make the same point), which is the counting-versus-judging split from #35 rather than a restatement of the definitions.

## 1.1.31 — 2026-08-30

### Changed

- **The pattern count lives in the pattern file, and nowhere else** — `39` was written into 22 places: `PATTERNS_TOTAL` in `sweep.py`, a literal assertion in `tests/test_sweep.sh`, and 20 prose statements across `SKILL.md`, `README.md`, `process.md`, `structural-audits.md`, `tone-guide.md` and `ai-anti-patterns.md` itself. Adding a pattern meant editing all of them, and the one that mattered most was the one nobody would think to check: `.coverage.note` tells the agent how much of the check went unexamined, so a stale total there understates the gap in the exact sentence written to prevent that. `sweep.py` now counts the `## <n>. ` headings in `references/ai-anti-patterns.md` on every run, and the prose says "every pattern" or "the catalog" instead of a number. Adding a pattern is now one edit to one file.
- **A total that cannot be counted is a run that reports nothing** — the count happens before the sweep, and a missing or heading-less pattern file exits 2 with a diagnostic naming the cause, rather than falling back to a guess. Falling back would produce the same silently-wrong coverage figure the change exists to remove.
- **The floor sits strictly above the sweep's own examined count, not at zero** — this script's contract is that it covers a minority of the catalog, and a catalog no larger than the sweep breaks that in two directions. At exactly six the note reports zero unexamined while `not_run_judgment` still names seven sweeps that did not run; below six the arithmetic goes negative, and a three-pattern file reported "-3 of the 3 patterns were not examined". Rejecting only an empty file left both emitting structured nonsense, which is worse than emitting nothing. Both bounds were review findings on #43, where the first derivation test asserted the negative output as a success.
- **Every way the catalog read can fail exits 2** — the first version caught `OSError` alone, so a pattern file present but not valid UTF-8 escaped as a traceback where the contract promises exit 2, and an `OSError` whose `strerror` is `None` rendered the cause as "None". Both were review findings on #43.
- **The suite reads the total the same way the script does** — `tests/test_sweep.sh` derives the expected figure from the shipped file rather than asserting `39`, so the assertion cannot rot into a second stale copy. Three new cases cover the derivation itself: a script running beside an eight-pattern file reports eight, and a catalog that cannot be counted exits 2 in each of its shapes — no numbered headings, no more patterns than the sweep examines, exactly as many as the sweep examines, not valid UTF-8, absent — each checked for the actionable half of its diagnostic. 70 assertions, up from 64.
- **What stays a literal:** `PATTERNS_EXAMINED = 6`, which is this script's own coverage rather than a fact about the catalog, and every `#39`-style pattern reference in prose, which is an identifier and not a count.

## 1.1.30 — 2026-08-30

### Fixed

- **Every script invocation in `SKILL.md` names its interpreter** — tessl materializes a plugin's files without the executable bit. The scripts are `rwxr-xr-x` in this repo and `rw-r--r--` under `.tessl/plugins/jbaruch/blog-writer/skills/blog-writer/` in a consumer, so all six invocations, each printed as a bare path in a `bash` fence, came back `permission denied` when an agent ran the command exactly as written. The symptom reported was the Step 5 Wikipedia refresh failing, but that step is only the first one an agent reaches after onboarding; the same break covered the persona probe (Steps 2 and 3), the shape-convergence audit (Step 8), the counting sweep (Step 10), and the shape record (Step 12). Reproduced against a 1.1.29 install in a consumer repo, where `bash <mount-path>` and `python3 <mount-path>` both run clean. Each invocation now carries `bash` or `python3`, and the preamble states the rule so a later edit does not drop a prefix back to a bare path.
- **The prefix is safe for the scripts that need their own location** — `check-shape-convergence.sh` and `record-post-shape.sh` resolve `SCRIPT_DIR` from `BASH_SOURCE[0]` to source `post-shapes-lib.sh`, and every script gates `main` on `[ "${BASH_SOURCE[0]}" = "${0}" ]`. Under `bash <path>` both variables hold that path, so sourcing and the entry-point guards behave as they do under a direct execution. `sweep.py` keeps its `#!/usr/bin/env python3` shebang and runs the same way under an explicit `python3`.
- **The skill does not depend on the installer's mode bits** — restoring the executable bit at materialization time is tessl's to decide, and a fix there would not reach the installs already on disk. Naming the interpreter works under either behavior.

## 1.1.29 — 2026-08-22

### Fixed

- **The publish pipeline can run the Python gate it was given** — 1.1.28's `.github/lint-python.sh` needed `ruff` and `pyright`, and only `test.yml` installed them. `publish.yml` calls the reusable publish workflow, whose `pre-publish-script` runs `.github/pre-publish.sh` on a runner that installs nothing, so the gate exited 2 on the missing engines and the publish step skipped. The gate behaved correctly — it failed loudly and shipped nothing rather than publishing unverified, and the registry never advanced — but no merge to `main` could publish while it stood. `publish.yml` now requests the Python and Node runtimes from the reusable workflow, and `.github/pre-publish.sh` provisions the engines on top of them when running in CI.
- **Every input the publish call passes is declared by the revision it pins** — the first attempt at the above read the input list from the reusable workflow's default branch and passed `node-version`, which the pinned revision did not declare. A caller passing an undeclared input fails the run at startup, before any job is scheduled, so the publish came back `startup_failure` with zero jobs and no step log — it presents as an Actions outage rather than as the caller error it is, and the only way to see it is to diff the caller's inputs against the pinned revision's declarations rather than the default branch's. The pinned ref moves to `f96cd07`, which declares `node-version`, so the input and the bump land together; Dependabot's weekly github-actions scan is that pin's renewal mechanism. Node is pinned rather than taken from whatever `ubuntu-latest` ships, per `dependency-management` Pinning.
- **The engine pins live in one place** — `.github/install-python-gate.sh` holds the `ruff` and `pyright` versions and installs them idempotently. They were env vars on a `test.yml` step, which is why the publish path had no way to reach them; a second copy would have let the two pipelines gate the same code with different engines. `test.yml` and `.github/pre-publish.sh` both call the script now. The quarterly renewal cadence moves with the pins.
- **The installer is held to the same standards as every other script here** — it shipped with its workflow at file scope and no tests, both of which this repo requires of the scripts it already had. It now runs through `main()` behind a `${BASH_SOURCE[0]}` guard so it can be sourced without installing anything, and `.github/tests/test_install_python_gate.sh` covers the idempotent path, each missing installer, each installer failure, an install that reports success without putting the tool on PATH, and the guard itself. Every engine and installer is a stub on a suite-owned PATH, so no case reaches a package index; stub invocations are logged, so "nothing installed" is asserted rather than assumed. `.github/run-script-tests.sh` discovers suites under `.github/` as well as `skills/`.
- **The pin is verified after installing, not just before** — post-install checking asked only whether each executable existed. An installer can exit 0 while an older executable stays ahead on PATH (a distro package, a stale shim), and presence alone reported that as pinned tooling while handing the gate the wrong engine. Both engines are now re-checked against the pin after installing, with a diagnostic naming what they actually report. The suite's mismatch cases had encoded the hole — their stubs kept reporting the old version after "installing" and still expected success — so engine stubs now read their version from a file the installer stub rewrites, which is what separates an install that took effect from one that silently did not.
- **The version check is exact, not a substring** — `grep -qF 0.9.5` accepts `0.9.50`, a different release, so a mismatched engine would have been left in place and reported as pinned. The check now compares the complete version token, with the near-miss as its own regression test. The suite reads the pins out of the script rather than restating them, so a bump cannot strand it on the old values.
- **A developer's machine is not silently modified** — the CI install is conditional on `GITHUB_ACTIONS`. Locally the gate still fails with the exact command to run, since an unasked global install is intrusive and skipping the engines is not an option in either place (`ci-safety` Install, Don't Skip).

### Added

- **The counting half of the Pass 1 anti-pattern check runs as a script** (#35) — `skills/blog-writer/sweep.py` implements fragment chains (#3/#4), paired em-dashes (#7), em-dash density (#8), low burstiness (#14), and unicode giveaways (#18). `process.md` Phase 3 had specified eleven "mechanical sweeps" as prose for the agent to reproduce, which `jbaruch/coding-policy: script-delegation` forbids for fixed-input/fixed-output work: roughly 120 literal searches and a per-sentence word count of the whole draft, performed by reading. The approximation was silent — nothing distinguished "ran the sweep, clean" from "did not run the sweep." In the session that filed the issue the agent read 12 of the 39 patterns, cited pattern numbers it had never opened, and reported "anti-pattern check: clean" three times, while a #7 paired em-dash it had introduced during its own humanization pass (`Three facilities — Austin, Berlin, Osaka — where...`, replacing correct commas from an earlier draft) survived to the author's eye. Writing the sweep as a script found it in one run, along with a #14 burstiness regression the agent had introduced while fixing an unrelated note.
- **Five of the eleven, not eleven** — the split is counting versus judging, not pattern-by-pattern taste. A counting sweep's verdict falls out of an arithmetic result with no reading involved, and that is where a model is structurally worse than a script: uniform sentence length is invisible when reading for content and obvious when counting. The other six are semantic tests wearing a watchlist. #10 and #35 are defined by the delete test ("if the phrase can be deleted without changing the meaning, delete it"), #36 by the interchangeability test, #17 by whether two noun phrases denote one concept, #32 by whether two numbers make the same point, and #1 by whether a "rather than" joins two candidates for the same slot. #12's watchlist carries 26 usage qualifiers across roughly 70 terms — `"key" (as adjective)`, `"navigate" (abstract)`, `"rich" (figurative)`, `"highlight" (as verb)` — and the qualifier is the check: in a post about API key rotation a script flagging `key` produces noise, and noise gets ignored.
- **The issue's proposal to parse the watchlists from `ai-anti-patterns.md` was dropped**, and counting-only makes the question moot — no watchlist in the script means no parsing, no drift test, no sync problem. It would not have survived the file either. Pattern #12's section holds 120 quoted strings against a ~70-term watchlist and #10's holds 62 against ~35; the excess is the *good* examples, quoted identically to the bad terms (`"Deploy time went from 45 minutes to 90 seconds." (not "dramatically improved")`), so a naive parser adds the cure to the watchlist. The `**The watchlist:**` marker appears in #12, #35 and #36 but not #10. And one of the two drift channels the issue cited does not exist: `fetch-signs-of-ai-writing.sh` downloads the Wikipedia article to a temp path for the agent to read and never writes into `ai-anti-patterns.md`.
- **The report names its own coverage on every run and never prints a bare `clean`** — the inverse failure, documented on the same issue. After the script existed in draft form, a `#30` faux-insight setup ("Here is the part everyone skips:", a named structural variant verbatim except one word) shipped in a CFP abstract because "script says clean" had displaced the contextual read. A tool that covers 6 of 39 patterns and prints `clean` invites exactly that, since `clean` reads as "the check passed" rather than "six of thirty-nine passed." Every run now lists the five sweeps that ran, the seven judgment patterns that did not, and the count of patterns left unexamined.
- **Markdown is parsed rather than treated as flat text**, and each exclusion is a correctness fix. Fenced code, frontmatter, and `<!-- VERIFY: ... -->` markers are draft machinery, not prose. Headings are not sentences, and counting them inflates the short-sentence runs #3/#4 looks for. Asset placeholders (`[Screenshot 01: ...]`) are markers. List items and table rows are excluded from #3/#4 and #14 only: a list of five three-word items is a list rather than a fragment chain, and parallel list items are supposed to be uniform in length, so both sweeps would fire on every post containing a list. The em-dash and unicode sweeps still cover list text, since an em-dash in a list item is still an em-dash. #7 matches per sentence and, in a list, per item — matching across a whole block paired the trailing dash of one list item with the leading dash of the next, which is how the repo's own README produced a phantom finding during development. #18 runs over the same parsed blocks rather than the raw file, so a bullet character in a fenced code sample or a curly quote in a `<!-- VERIFY -->` marker is not a prose tell; it still covers headings and list items, which the reader sees. The sentence splitter guards abbreviations and lone initials but deliberately carries no digit guard: the split pattern already requires whitespace after the period, so a decimal never reaches it, while "It failed at 4. 3 people knew." is two real sentences that a digit guard merges — suppressing exactly the fragment-chain and burstiness findings the script exists to catch.
- **stdout is a JSON object, the only format** — `script-delegation` Script Requirements makes scripts JSON-producing, and a second human-readable mode would have been a second contract to keep true. The object carries `hits[]` with `pattern`, `label`, `line`, `detail` and `context`, plus a `coverage` object holding `ran`, `not_run_judgment`, `patterns_examined`, `patterns_total` and a `note` stating in words how many patterns went unexamined. Coverage is present on a zero-hit run, which is the point: an empty `hits` reads as "the check passed" when it means "the counting half passed". Rendering findings for the author is the skill's job, not the script's.
- **A block splits where its structure changes** — a blank-line-delimited group was labelled a list if any line in it looked like a list item, and markdown lets prose run straight into a list with no blank line between them. That put the prose in a list block, and the sentence sweeps skip lists, so a fragment chain sitting immediately above a list went unreported. Groups now split into runs of a single kind. A prose line *following* a list, table, or quote is the opposite case — markdown reads it as a lazy continuation of the item above — so it stays with its segment, which keeps a wrapped list item whole rather than shattering it into one-line fragments.
- **Every excluded region is recognised by a real grammar, not by a lookalike** — three more ways a malformed draft could sweep clean while examining nothing. Frontmatter matched any later `---`, so a document opening with a thematic break and carrying a second one hid every line between them; it now needs a YAML key on the line after the delimiter and every non-blank line up to the closer still looking like YAML, which is what separates frontmatter from a thematic break. A fenced block closed on any fence-looking line, so a ``` opener closed on ~~~ or on a shorter run of its own character; per CommonMark the closer now matches the opener's character, runs at least as long, and carries no info string. And an unterminated `<!--` was tracked as state that never cleared, making every later line transparent; only the closed form is matched now, so a stray `<!--` stays ordinary content. Each has a control test proving the properly-closed form is still excluded.
- **A region is excluded only when it closes** — a draft whose first line was `---` with no second one, or which opened a fence it never terminated, had every later line marked transparent. No blocks meant no findings, so the script exited 0 having examined nothing: a false clean, the worst outcome it can produce and the one it exists to prevent. Frontmatter and fences are now recognised only as closed pairs, so an unterminated fence is a typo whose content still reads and a leading `---` is the thematic break it actually is. Closed regions are excluded exactly as before, with a control test proving it.
- **Which hits need a second look is emitted, not restated** — the exit-1 route named the sweeps whose findings rest on sentence segmentation, which is a per-tier classification rule `script-as-black-box` keeps in the script. Each hit now carries `verify_context`, set by the sweep that produced it, and the skill routes on the field: fix every hit, and where the flag is true read the `context` first in case the split shown there is an artifact. The classification lives once, where the sweeps are defined, so adding a sweep cannot leave the skill describing the old set.
- **`process.md` points at the coverage contract instead of copying it** — the Pass 1 procedure enumerated the counted patterns with a description each, duplicating what the run reports in `.coverage.ran` and what `ai-anti-patterns.md` already defines. The counting half now names what kind of work it is and points at the script's decision contract and the run's own output; the judging half keeps its per-pattern instructions, since the delete test, the interchangeability test, and the term inventory are the agent's procedure and live nowhere else.
- **The exit-1 route no longer calls every hit definitive** — the skill said each hit is a finding rather than a candidate, while the script documents that ambiguous sentence boundaries deliberately split rather than merge, producing the occasional false fragment for the agent to dismiss. Step 10 then told the author to fix all of them, which is an instruction to edit valid prose. The route now separates the two: `#7`, `#8` and `#18` count punctuation and characters and are definitive, while `#3/#4` and `#14` count sentences and carry the hit's `context` to be read first.
- **The three CI gates check their own discovery** — each enumerated its files through a process substitution, whose exit status the parent shell discards, so a `find` that failed part-way would hand the gate a short list it then reported clean. Silent under-checking in the gates that exist to prevent silent under-checking. Discovery now runs in a command substitution whose status is checked. Two of the three predate this change and are fixed here rather than left, since a round was already in flight.
- **Excluded regions are transparent, not deleted and not blanked** — three line roles rather than two, because both simpler options are wrong in opposite directions. Deleting an excluded region collapses its newlines, which shifts the reported line of every later finding and concatenates the prose on either side of a multi-line comment onto one line. Blanking it preserves the numbering but turns that comment into a paragraph break, splitting a paragraph the author wrote as one and losing the fragment-chain or burstiness finding inside it — the exact failure the script exists to prevent. A transparent line holds its number without being either content or a separator, so `It failed. We knew.` / a two-line `<!-- VERIFY -->` / `Nobody cared.` stays one paragraph and still reports its chain at the author's line 1. An inline comment is removed without breaking the sentence around it.
- **Three narrowings that would have shipped as silent misses** — each was the script quietly checking less than it claimed, which is the failure the whole change exists to prevent. The sentence splitter treated every sentence ending in a lone capital as an initial, so "Pick A. Go. Stop." merged at "A." and took its fragment chain with it; the guard now fires only inside a genuine run of initials, which is enumerable where "detect an initial" is not (`script-delegation` The Regex Trap). Blockquotes were classified, handled by the splitter, and then dropped from #3/#4 and #14 by a `kind != "prose"` filter, though nothing documented them as excluded; they are reader-visible prose and now read as prose, wrapped across lines with their markers stripped rather than cut at each line break. And #7 capped the text between a pair at 80 characters, which exempted exactly the long asides that are the pattern's most characteristic form ("The system — a Rails monolith running on three boxes in a colo nobody remembers renting — fell over"); per-sentence matching, not a length limit, is what keeps two unrelated asides from reading as one pair.
- **A run of initials survives whole, its last initial included** — the first attempt protected an initial only when another followed it, which left "J. R. R. Tolkien" splitting before the surname into `[4, 1, 1, 5]` and reading as a six-sentence fragment chain. Since Step 10 tells the author to fix every hit, a false one costs real edits. The guard now protects the span of any run of two or more initials. Two is the threshold that keeps this enumerable: a single lone capital before a period is genuinely ambiguous ("A. Smith wrote it." against "Pick A. Smith wrote it."), no regex settles it, and pretending otherwise is the Regex Trap. The single capital stays unprotected, so "Pick A. Go. Stop." still ends three times.
- **Both remaining splitter guards fail toward a false split, never a merge** — a false split inflates the count of short sentences and surfaces as a #3/#4 hit the agent dismisses, while a merge silently removes a finding. The bias is now stated in the code beside the guards, since the two bugs above were both merges.
- **Every finding points at its own line** — a hit inside a list names the item's line rather than the block's, and a hit inside a wrapped paragraph names the line the sentence starts on, mapped back through the block's retained source numbering. Raised by Copilot as an advisory and folded into a round already in flight (`boy-scout`).
- **`.github/lint-python.sh` gates the new language** — `ruff format --check`, `ruff check`, then `pyright` at zero findings, in the order `code-formatting` and `language-diagnostics` require, chained into both `test.yml` and `.github/pre-publish.sh` beside the existing ShellCheck gate. `pyproject.toml` pins the target version so a finding cannot appear or vanish with the runner image. Python rather than bash for this one script: sentence segmentation needs lookbehind, which bash ERE lacks, and the unicode sweep counts characters where bash counts bytes. The five existing scripts stay in bash, so the language boundary is by job — environment plumbing in bash, text analysis in Python — rather than by accident.
- **`tests/test_sweep.sh` covers the contract, not the implementation** — every exit code, the coverage statement on a zero-hit run, the assertion that no judgment pattern is ever reported as a hit, each threshold at and above its limit, every markdown exclusion, the abbreviation guard (a false split on "e.g." would manufacture a fragment chain), and the cross-item em-dash regression. Fixtures are written programmatically into a suite-owned temp directory, so the suite touches no network, clock, or randomness.

### Changed

- **`process.md` Pass 1 is recategorized, which is the root cause the issue attributed to the agent** (#35) — all eleven sweeps sat under one heading, "do a dedicated mechanical sweep instead of relying on contextual reading alone," while six of them were semantic tests. The document taught that a string scan discharges the check, so both failure directions follow from it: a vibe read replacing the mechanical sweep, and the mechanical sweep replacing the contextual read. Pass 1 now splits explicitly into "the counting half, which the script does, not you" and "the judging half, which no script does," with each judgment pattern naming the test that decides it. No instruction was dropped; the literal searches for #1, #10, #12 and #35 remain, reframed as locating candidates the agent then judges.
- **The counting sweeps' figures live only in the script** — `process.md` had restated them ("under six words", "3+ consecutive", the paired-em-dash match), which `script-as-black-box` forbids because copies drift: changing a constant would have left the reference lying. The procedure keeps what is its own — what each pattern is and how to fix it — and points at the named constants under "Decision contract" at the top of `sweep.py` for the figures, and at `ai-anti-patterns.md` for the pattern definitions those constants implement.
- **The exit-0 route names both halves of what went unchecked** — `not_run_judgment` holds the seven sweeps that look mechanical and are not, which is 7 of the 33 patterns the script leaves unexamined. Routing the agent through that field alone read as an exhaustive list and would have licensed skipping the other 26. The step now points at `.coverage.note` for the count, at the field for the sweeps that specifically cannot be assumed covered, and at `ai-anti-patterns.md` for the rest. The narrower wording was itself introduced while addressing a presentation advisory, which is the argument for the two-tier severity split rather than against it: the follow-up round caught it.
- **`SKILL.md` Step 10 carries the sweep's executable contract** — the invocation, the exit-code routing, and the re-run-after-every-rewrite rule, as a fourth bound rule beside persona, anti-pattern, and structural adherence. It is the only file that carries them (`script-as-black-box`); `process.md` points at it. Step 11 already re-runs the Step 10 checks after every change, so the rewrite-audit requirement needed no separate wiring — which matters, because two of the three real findings in the originating session were regressions introduced by edits made after a clean check.
- **The README no longer violates the patterns it advertises detecting** — the anti-pattern section carried six em-dashes against #8's limit of two, a #7 paired em-dash in the preceding section, and three `- **Label** — description` bullets, which pattern #22 names verbatim as its own structural variant ("em-dash instead of bold+colon, same glossary structure"). Found by running the new script over the repo's own README, including on the paragraph written to describe the script. Two of those findings predate this change and are fixed here rather than left, since a round was already in flight.

## 1.1.27 — 2026-08-11

### Added

- **A structural audit layer above the 39 anti-patterns** (#29) — `references/structural-audits.md` adds six discourse-level audits that work on the shape of the whole post rather than its sentences: theme explicitness, structural tidiness, emotion mode, reference specificity, reader engagement, and shape convergence. Grounded in StoryScope (Russell et al. 2026, arXiv:2604.03136), which classified 61,608 stories using only discourse features at 93.2% macro-F1, then ran the AI text through a professional span-level rewriting pass and watched detection fall 1.6 points. Surface editing is not the durable half, so a draft can pass all 39 patterns and still be identifiable from its skeleton. Reimplemented from the published findings; the paper is cited, not relicensed.
- **The audits split across two altitudes and two phases** — audits 1, 2, and 6 run on the outline at Phase 2 (new section `2f`), where structure is nearly free to change; audits 3, 4, and 5 run on the prose in Phase 3 and 4 alongside the anti-pattern check. This follows the study's own method finding: comparing raw prose surfaces style features while comparing structured outlines surfaces structural ones, with only 6 of the top 20 features overlapping between the two methods. Each audit runs one at a time, since aspect-based checking found 95.4% of features against 68.4% for a single combined pass.
- **`_blog-skill/post-shapes.json` records each finished post's skeleton** — audit 6 is the only audit that cannot be run against a single post in isolation, so it needs history. Schema, field meanings, and both contracts live in `references/post-shapes-schema.md` per `jbaruch/coding-policy: stateful-artifacts`; `blog-writer` is the sole owner, writer, and migrator, and `schema_version` is stamped per record so a partially migrated history still describes itself accurately. It sits beside `series-tracker.md` rather than inside it because convergence is cross-series while the tracker is series-scoped prose.
- **Two scripts own every operation on the shape history** — `check-shape-convergence.sh` reads and compares, `record-post-shape.sh` appends, and `post-shapes-lib.sh` holds the record contract both enforce. Parsing JSON, selecting the comparison window, applying the convergence predicate, and stamping records are fixed-input/fixed-output work, so they live in tested scripts rather than agent prose (`jbaruch/coding-policy: script-delegation`); the window size, history minimum, and predicate are the scripts' decision contract, referenced rather than restated in the skill (`script-as-black-box`).
- **The history's failure modes are distinguished rather than collapsed** — an absent history exits 0 with `can_fire: false`, the normal first-post state. An unreadable file, a malformed one, a dangling symlink, a record missing `schema_version`, a version below the documented minimum, and duplicate slugs each exit 1 with an actionable diagnostic. A history holding any record from a newer plugin makes the *whole* history unusable rather than partly readable: the records a lagging install can still parse are the older ones, so a verdict built from them would describe the wrong posts while appearing to describe the most recent.
- **The verdict names the records it was built from** — SKILL.md requires checking each recalled shape against the actual post before acting, which was unexecutable while the script reported only a count. The result now carries `compared_posts` with the complete record — slug, date, three axes, and `interventions` — of every record used. The completeness matters: a correction re-records the post through the writer, and a reported record missing `interventions` would have silently replaced the list with an empty one. A `blocked_by` code (`no_history`, `insufficient_history`, `newer_records`) replaces prose-parsing for the no-verdict cases, which need different answers: more posts, or a plugin update.
- **Audit 6 verifies the recalled shape before acting on it** — the history is a hint, not authority (`jbaruch/coding-policy: stateful-artifacts`), so on a converged verdict the skill now checks the compared posts' recorded shapes against the actual posts, and the post wins on disagreement. SKILL.md Step 9 also distinguishes the three exit-0 outcomes: `can_fire` false reports and continues, a clean verdict proceeds silently, and a converged verdict enters the change-and-re-run loop. The previous wording said to report every result and continue, which would have let an agent lock an outline the audit had just fired on.
- **The convergence contract lives in one place** — the invocation and exit-code routing were fanned across SKILL.md and four reference files, which `script-as-black-box` forbids because copies drift. SKILL.md Step 9 carries the executable contract — the invocation, the exit-code routing, and the correction loop — and it is the only file that does. `process.md`, `structural-audits.md`, `blog-anatomy.md`, and `post-shapes-schema.md` point at it and keep only what is theirs: the audit's intent, the mode menus, and the artifact's schema.
- **Every shell script has an entry-point guard, test harnesses included** — all five scripts and all three suites ran their workflow at top level, so none could be sourced for testing or reuse without executing (`jbaruch/coding-policy: file-hygiene` Standalone Scripts). Each now wraps its flow in `main()` behind a `${BASH_SOURCE[0]}` guard, with `set -euo pipefail` moved inside `main` so sourcing cannot change the caller's shell options either. The two pre-existing scripts are fixed alongside the new ones rather than left inconsistent, verified against their existing suites. The suites also move their temp-root creation and `EXIT` trap inside `main`, since creating a directory is a side effect a sourced file must not have; sourcing all three now creates nothing and runs nothing. Two subtleties the refactor surfaced: `record-post-shape.sh` keeps `staging` at file scope, since its `EXIT` trap runs after `main` returns and a local would be out of scope exactly when cleanup needs it; and the fetch suite's heredocs are wrapped without indentation, since an unquoted-delimiter heredoc needs its terminator at column 0.
- **Staging is attempted, not pre-checked** — the writer tested the destination with `-w` before staging, which is always true for root, so the branch could not be exercised by a test that runs on every runner. It now creates the staging file and reports the failure, which also covers the non-permission ways creation fails (path too long, filesystem full). Guarding that test surfaced a real bug in the cleanup trap: with the staging path itself unusable, `rm` failed, and under `set -e` that aborted the trap before its `return 0` — so cleanup rewrote the script's exit status with `rm`'s, turning an environment error (2) into a corrupt-history refusal (1).
- **The writer is safe to re-run, and safe on real filesystems** — recording is idempotent by slug, so a second run for the same post replaces its record and reports `"action": "updated"` rather than filing a duplicate. It keeps the history sorted by `date` so backfilling an earlier post cannot skew the reader's window, writes through a symlinked destination to its target so a history on a synced drive keeps its link, streams the existing history through stdin so a large file cannot exceed the argv limit, and stages through a `mktemp`-created file beside the target so an interrupted run cannot truncate an author's history and a repeated PID cannot collide with a stale staging file or follow a pre-created symlink out of the history's directory. The reader sorts by `date` before windowing, so even a hand-edited history compares the most recent posts. Step 12 is the only invocation site.
- **`tests/test_post_shapes.sh` covers both scripts**, including the exactly-two-records case, every malformed-record shape, the mixed-version history, backfill ordering, symlink handling, and each refusal path asserting the history is left byte-identical.

### Fixed

- **The three script test suites no longer strand temp directories** — every suite created case directories with `mktemp -d` and never removed them, leaving litter in `TMPDIR` on each run and violating `jbaruch/coding-policy: testing-standards` Independence. Each suite now creates one owned root and removes it in an `EXIT` trap that ends with `return 0`, so cleanup cannot rewrite the suite's exit status. Two suites predate this PR; fixed here rather than left, since a round was already in flight.
- **Test dates are fixed past literals** — two cases used dates that were in the future at the time of writing, which `testing-standards` Determinism forbids outside the live-upstream fixture carve-out. Every date in the suite is now a fixed past literal, and the scripts take the date as an argument rather than reading the clock, so the assertions cannot rot.
- **The per-case stderr file lives under the suite root** — it was created with an unscoped `mktemp`, so an interrupt between creating it and removing it stranded a file the suite's own cleanup contract promised to remove.
- **The new suite no longer switches errexit on globally** — `run_case` restored `set -e` after each case even though the harness runs under `set -uo pipefail`, so from the first case onward every later command ran under an errexit the suite was never written for.

### Changed

- **Audits calibrate against the persona, not a generic human** — every rate in the study compares humans-in-general to AI-in-general, and the author is not humans-in-general. Each audit reads `persona/voice.md` first: where the profile already prescribes the human-side behavior, the audit becomes a drift check rather than a new rule. A persona whose declared devices include parenthetical asides already satisfies audit 5, and enforcing it again would double the dose. Where `persona/framework.md` exists it governs, and audits 2 and 6 read its declared opening and closing modes as the menu to vary across.
- **The blog anatomy is a starting point, not a template** — the fixed eight-part shape was itself a convergence machine, running the same skeleton every post. TLDR and author bio stay fixed schema; everything between them is one arrangement among several, and `blog-anatomy.md` gains opening-mode and closing-mode menus to vary across. "The broader point" is now explicitly optional and named as the first thing to cut: a zoom-out section placed after the story already landed is the epilogue habit, the most distinctive fingerprint of the model doing the drafting.
- **The convergence trap is stated before any audit is applied** — the study's deepest result is that five models occupy one tight region of structural space while human writing is dispersed, with 24.7% of human stories in the corpus's rarest 10% against 7.1% of AI stories. Rarity is the signal, so a checklist applied uniformly builds a new detectable cluster. The guidance is one or two interventions per post, varied across posts, with an audit that finds nothing recorded as a valid result.

## 1.1.26 — 2026-08-11

### Added

- **Anti-pattern #39, body-performance emotion** (#29) — a feeling delivered through the body or the room instead of named: "my stomach dropped", "the cursor blinked mockingly", "something shifted". This is the single largest human-AI gap measured in the StoryScope corpus (Russell et al. 2026, arXiv:2604.03136), which classified 61,608 stories using only discourse-level features: AI performs emotion through the body 81% of the time against 38% for humans, while humans name the feeling outright 29% against 8%. The pattern covers setting-as-mirror, sensory pile-on, the unnamed realization, and deferred naming, and carries a carve-out protecting factual physical detail — the one sock, the cat on the keyboard, the terminal output you actually saw — which is reportage and stays.

### Changed

- **The narrative-density doctrine is scoped, not reversed** (#29) — `tone-guide.md` opened by calling "Show, Don't Summarize" the single biggest quality differentiator, which collides with the finding above. The collision turned out to be narrower than it looked: every "good (specific)" example in that section is a *named, checkable specific* — real terminal output, a real file count — which is the half of the advice where humans beat machines roughly two to one. Only the emotional half inverted. The section now splits the rule explicitly with a push-harder / cut table, and points at #39 for the emotional half rather than restating it. No existing guidance was dropped, and the density rule still governs.
- **The anti-pattern count reads 39 across every surface** — `SKILL.md` frontmatter and reading list, `plugin.json` description, three README claims, the `tone-guide.md` quick index (which gains its 39th entry), and five scan-procedure references in `process.md` and `ai-anti-patterns.md` that name the count in the check itself. A count that disagrees with the file it describes teaches the agent to distrust both.

## 1.1.25 — 2026-08-11

### Changed

- **The ShellCheck tarball is verified before it is unpacked** (#28) — `.github/workflows/test.yml` pinned the release version but trusted the artifact on name alone: `--fail` catches HTTP errors and says nothing about integrity, and the resulting binary runs against every shell script in the repo before the tests, on every pull request. The step now carries `SHELLCHECK_SHA256` beside `SHELLCHECK_VERSION` and checks it with `sha256sum --check --strict`, with a message that distinguishes the two ways it can fail — a forgotten checksum bump after a version bump, versus an artifact that should not be trusted. The checksum renews with the version under the quarterly cadence already documented beside the pin, so it adds no new renewal duty. Raised by Copilot as an advisory on #24 and deferred there under `review-severity` rather than folded into an already-approved PR.

## 1.1.24 — 2026-08-10

### Changed

- **Migrated the plugin manifest from `tile.json` to `.tessl-plugin/plugin.json`** — `summary` becomes `description`, the `skills` map becomes an array, and the manifest declares `private: false` explicitly rather than relying on a default that would make a published plugin private. Residual "tile" wording is reconciled to "plugin" across the publish workflow name, the anti-pattern examples, and `evals/scenario-7/criteria.json`; the `docs.tessl.io` references in `example-persona/product.md` keep "tiles" because those are live external URLs and page titles. `tessl.json` moves `jbaruch/coding-policy` to the `latest` specifier the consumer-manifest carve-out requires.
- **Moved the skill to `skills/blog-writer/` and restructured it into flat steps** — `SKILL.md`, `references/` and `example-persona/` now live in the skill directory the manifest declares. The move brought `SKILL.md` inside `skill-authoring`'s `applyTo` scope for the first time, and the workflow is now `## Step 1` through `## Step 11`: resolve the persona path, probe its state, establish it, onboard, refresh the anti-patterns, read the references, then one step per writing phase. Post shape and series handling moved to `references/blog-anatomy.md`, placeholder handling to `references/process.md` Phase 3, and the anti-pattern check procedure to the top of `references/ai-anti-patterns.md` — SKILL.md is the execution plan, not the reference manual. No instruction text was dropped.
- **Wired the CHANGELOG stamp step into the publish pipeline** — `publish.yml` now passes `stamp-changelog: true`, an input that defaults to `false` and had never been set, so the step silently skipped on every publish this repo has done. That is why entries accumulated under an `## Unreleased` heading `context-artifacts` forbids: auto-bump assigns the version at publish time, so an author cannot write the heading, and un-headed blocks are illegal when nothing stamps them. The heading is gone and the stamp action, which mirrors `tesslio/patch-version-publish`'s version computation, now heads these entries.
- **The Wikipedia freshness fetch is a script** — `skills/blog-writer/fetch-signs-of-ai-writing.sh` replaces an inline `curl` and an instruction to improvise temp-file handling. It carries a documented JSON contract with distinct exit codes (0 fetched, 1 fetch failed, 2 tool error), emits its result through `jq` rather than `printf` so a path containing a quote cannot break the output, downloads into a script-owned staging file and moves it into place only after every validation passes — so a failed fetch never truncates an existing destination — and cleans up under any exit via an EXIT trap, including signals.
- **Persona directory setup is a script** — `skills/blog-writer/setup-persona-dir.sh` replaces an `ln -s` the skill told the agent to reproduce. `--probe` reports `exists`, `kind`, `target` and `voice_ready` as JSON without writing, so the skill routes on that instead of running its own filesystem checks; `voice_ready` distinguishes a directory that exists from onboarding that actually finished. It is idempotent: an established persona is reported `unchanged` and never repointed, and a dangling symlink or occupying file is reported rather than replaced, so re-running cannot orphan an author's voice profile.
- **Both scripts ship with tests that run in CI behind a diagnostics gate** — `.github/workflows/test.yml` runs ShellCheck over every shell script and then every `skills/**/test_*.sh` suite, on each pull request and on `main`; `.github/pre-publish.sh` chains the same two gates into the publish pipeline, so a script whose tests fail cannot reach the registry. Suites are discovered by glob. The tests stub `curl` on `PATH` and isolate `HOME`, so they touch no network, clock, randomness, or real persona. `.tesslignore` keeps them out of the published plugin, verified with `tessl plugin pack`.
- **Synchronised the README with the manifest** — added the Tessl registry badge, a skills table and installation instructions required by `context-artifacts` Plugin Structure, corrected an anti-pattern count that read 32 in two places when there are 38, and reworded a claim that the anti-pattern list "auto-updates" from Wikipedia: the refresh is a step the agent runs, not a background process. The manifest `description` is condensed to one sentence, retaining every discovery and trigger term.

### Fixed

- **Pattern #1 missed the "X rather than Y" variant** (#22) — the reference covered "Not X, but Y" and "Not just X, but also Y" but not the comparative form, which does identical structural work (negation plus affirmation competing for one slot) while reading as measured prose. It is the hardest of the three to catch by eye, because it does not sound like a mic drop. Added the variant to pattern #1 and a literal "rather than" sweep to the Pass 1 mechanical checks.
- **Pass 1 had no mechanical check for pattern #7** (#5) — only #8's em-dash density count existed, so paired em-dashes collapsed into "too many em-dashes" and individual occurrences survived all three passes. Added a #7 sweep that flags every ` — X — ` pair regardless of count, and made #8's entry state that it is the density check only, so a passing count no longer reads as clearing #7.
- **Eval scenario-2 (voice-profile onboarding) was scoring 0/0** — its output spec and all 11 criteria targeted the absolute `~/.claude/blog-writer-persona/` path, which the eval grader (working-directory only) cannot see, so every criterion failed in both baseline and with-context. Redirected outputs to the working directory; the scenario now grades real output (baseline 91 → with-context 100).

### Removed

- **Retired four no-lift eval scenarios** per `jbaruch/coding-policy: plugin-evals` ("lift, not attainment"), confirmed across two runs: the `blog-writer-framework-override` scenario (contrived, near-zero lift), and scenario-1 / scenario-5 / scenario-6 (anti-pattern cleanup, soul check, tightening) whose baselines run 94–99% — coincidence with universal competence, no headroom for the plugin to show lift. Kept scenarios (0, 2, 3, 4, 7, 8) all contribute positive lift.

### Added

- **Optional `persona/framework.md` for post-level voice overrides** — A persona can now ship a `persona/framework.md` declaring post-level architecture (opening modes, argument shape by post type, density philosophy, first-person rules, closing modes, off-voice moves). When the file exists and has content, the skill reads it immediately after `persona/voice.md` and it overrides the *Blog Anatomy* section plus the narrative-density doctrine in `references/tone-guide.md`. Personas without the file are unaffected — the generic Blog Anatomy still applies. Originally contributed by @shelajev.
