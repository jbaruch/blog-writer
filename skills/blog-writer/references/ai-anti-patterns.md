# AI Writing Anti-Patterns

These are defined checks with different evidence weights. During the anti-pattern check
(Phase 3 and Phase 4), scan the draft for every pattern listed here. Rewrite an established contextual defect;
do not turn a candidate phrase or punctuation count into a finding before applying its
stated test.

## Running the check

The anti-pattern check is a defined procedure, not a vibe check. Three rules govern it:

**Always re-read this file before running the check.** Use the definitions below —
specific patterns, symptoms, examples, structural variants, and alternatives — not your
general knowledge of AI writing patterns.

**Follow the three-pass procedure exactly as written in `skills/blog-writer/references/process.md`.** Pass 1
is the surface scan against every pattern in this file. Pass 2 is the skeleton scan on adjacent
sentence pairs. Pass 3 is the soul check — a read for specific mismatches with the selected
identity and assignment that survive pattern checks, not a test of AI authorship. Then the
rewrite audit. Then voice
calibration. Then the proportionality check — was the amount of rewriting proportional to the
slop found, and would the author still recognize the draft as their own voice. In that
order. Do not skip passes, do not merge them, do not substitute your own method.

**Do not invent patterns outside this file or `sweep.py`.** The script also owns fixed
vendor-artifact, tracking-parameter, and repeated-section-break checks whose verdicts need
counting rather than judgment. If something feels "AI-ish" but doesn't match a pattern
defined here, one of its structural variants, or a script finding, leave it alone.
False positives from improvised rules damage the author's voice more than the pattern
they're trying to fix.

**Your own drafting intent is not evidence.** A clause you wrote minutes ago to
satisfy a brief arrives at the check already labelled "deliberate", and that
label is not a disposition — it is the reason the check exists. Recalling why a
line is there answers a different question from the one the pattern asks. Apply
the pattern's stated test to your own sentences exactly as written, and where a
test is mechanical (the delete test, the interchangeability test), run it rather
than recognising that the line does not resemble the catalog's examples. A
resemblance check passes anything phrased in a genre the examples do not quote.

**A requested register does not exempt its stock phrases.** When the assignment
asks for a trailer, a punchy open, or any other genre voice, that genre's stock
lines are the likeliest matches in the draft, because they are assembled from
the same corpus the patterns describe. Name the conflict to the author and let
them rule on it; do not resolve it silently in favour of the brief.

**Non-findings:** Perfect grammar, mixed casual and formal registers, bland or robotic
prose, fancy or academic prose, transition words in isolation, and unsourced content do
not establish AI authorship. Do not flag them as AI-style findings on their own. Verify
unsupported factual claims in the accuracy pass. Apply voice checks only against the
selected identity and assignment; do not invent humor or informality as requirements.

## Evidence classes and boundaries

Keep the origin of a check visible in its verdict:

- **Current source-derived indicator:** the current Wikipedia source names the behavior in
  contemporary model output. Apply the pattern's relationship, concentration, or
  identity/genre test; source recency does not make a phrase a blacklist.
- **Historical source-derived indicator:** the source records an older model-era signal.
  Keep it in the inventory with weaker standalone weight.
- **Wikipedia-only or interface tell:** the behavior belongs to Wikipedia drafting or a
  model interface. Apply it to a developer blog only when the same residue leaks into the
  artifact. The `WP:*` supplemental checks in `sweep.py` use this class.
- **General developer-blog check:** the rule protects clarity, voice, or narrative craft in
  this genre even when Wikipedia does not name it. Most numbered patterns are in this class.
- **Accuracy defect:** an unsupported claim, wrong citation, or bad link belongs to the
  product-accuracy or source-verification pass. Do not relabel it as an AI-style finding.

Markdown headings, lists, an H1 repeated from CMS title metadata, and a useful table are
valid blog constructs. The scanner checks repeated section breaks; it does not check
heading hierarchy. Neither formatting choice proves AI authorship. A small table is a
judgment finding only when one sentence or a short list communicates the same information
more clearly.

---

## 1. Rhetorical Contrastive Negation

**The tell:** "Not X. Y." or "Not X. Just Y." or "It's not about X. It's about Y."
A negation followed by an affirmation, framed as revelation.

**Symptoms:**
- Two short sentences, first negating, second affirming
- Often starts with "Not" or "It's not about"
- The pair is supposed to sound like a mic drop

**Examples:**
- ❌ "Not just a tool. A methodology."
- ❌ "It's not about the code. It's about the process."
- ❌ "Not hype. Results."

**Structural variants:**
The negation doesn't have to lead the sentence or use the word "Not."
- "I went from 65 to zero by fixing the input, not the output." — Contrastive negation
  embedded at the end of a sentence.
- "The only thing I changed was the prompt, not the code." — Same structure, different
  position.
- Any "[positive claim], not [contrasting thing]" at the end of a sentence is this pattern
  in a less obvious position.
- "X rather than Y" — the same contrast wearing a comparative. "The agent inherits the
  developer's permissions rather than the automation account's." Reads as measured prose,
  but it is still negation-then-affirmation with "rather than" doing the work of "not."
  The hardest of the three to catch by eye: "Not X. Y." announces itself, while this one
  survives a read precisely because it does not sound like a mic drop. It also fronts:
  "Rather than the automation account's, the agent inherits the developer's permissions."
  Catch it mechanically: any "rather than" joining two candidates for the same slot,
  searched case-insensitively so the sentence-initial form doesn't slip through.
- "No tests, no guardrails." / "No spec, no safety net." — Negative parallelism. Two
  "no [noun]" phrases mirrored for dramatic effect. Same mechanism as "Not X. Y." but
  using symmetrical negation instead of negation-then-affirmation.
- "No monitoring, no alerting, no idea what's happening in production." — Extended
  negative parallelism building to a kicker. Overlaps with pattern #3 (tricolon).
- "I wasn't measuring the plugin. I was measuring the judge's reading comprehension." —
  Confession-as-negation. The most dangerous variant because it disguises contrastive
  negation as self-deprecating narration. "I wasn't doing X. I was doing Y." feels like
  a genuine admission, which makes it pattern-match to the voice profile's
  confession-as-thesis device during review. It's still "Not X. Y." — the confession
  doesn't change the structure. Catch it mechanically: any "I wasn't [verb]. I was [verb]."
  or "I wasn't measuring X. I was measuring Y." is this pattern regardless of tone.
- The stock foil: "not decoration", "not decorative", «не украшение», «а не декорация».
  "The carved front is not decoration; it is the shop's sample card." The foil is the
  negated half, and the reveal it sets up is often #56.

**Why it's a tell:** This is the single most common LLM writing pattern. It sounds
confident and pithy to a machine. To a human reader it sounds like a LinkedIn post.

**Instead:** Make the point directly.
- ✅ "The process matters more than the code, and here's three hours of public
  embarrassment proving it."

**Test:** Delete the negated half. If the sentence says the same thing without it, the negation was a setup; state the claim directly. Keep it when the reader really holds the negated view and the text answers it.

---

## 2. Parallel Binary Comparisons

**The tell:** Balanced A/B sentence pairs with mirrored structure. One thing does X,
the other does Y, and the two clauses are suspiciously symmetrical.

**Symptoms:**
- Two clauses with identical grammatical structure
- "Where X gives you A, Y gives you B"
- "One approach [verb]. The other [same verb]."

**Examples:**
- ❌ "Where vibecoding gives you speed, spec-driven development gives you correctness."
- ❌ "One approach trusts the model. The other trusts the process."

**Structural variants:**
Watch for identical grammatical skeletons even when the vocabulary differs.
- "Tessl gates what goes into the agent. SonarQube validates what comes out." — Different
  verbs, different subjects, but the skeleton is identical: [Tool] [verb] what [preposition]
  the agent.
- "'Build queries dynamically' meant X. 'Graceful error recovery' meant Y." — Two quoted
  phrases followed by the same verb. The parallel is in the structure, not the words.
- "skills (how to build things), rules (what to always do), and documentation (accurate API
  knowledge)" — Triple parallel with identical parenthetical structure.

**Why it's a tell:** Real comparisons are messy. Things don't map 1:1 onto neat
structural parallels. When they do in prose, it's because the writer manufactured
the symmetry.

**Instead:** Show the comparison through narrative. Tell the story of A failing,
then tell the story of B succeeding. Let the reader draw the conclusion.

**Test:** Do the two clauses make two claims the reader needs, or one claim split for balance? Merge them, or drop the mirror half.

---

## 3. Manufactured Rule of Three

**The tell:** Three beats arranged for cadence without three earned contributions.
The kicker variant is "X. Y. Z. And then [dramatic conclusion]."

**Kicker symptoms:**
- Three sentence fragments, usually 1-4 words each
- Followed by a longer sentence starting with "And"
- Designed to build rhythm toward a reveal

**Examples:**
- ❌ "Fast. Cheap. Wrong. And deployed to production."
- ❌ "No tests. No specs. No way to verify. And 25% of Y Combinator is built this way."

**Structural variants:**
The three items don't have to be single words or short fragments.
- "We wrote the spec. We tested the agent. We validated the output. And then we realized
  the spec was wrong." — Full sentences, but the same rhythm: three setup beats + punchline.
- Any list of three that exists only to build momentum toward a fourth item is this pattern,
  regardless of item length.
- **Dense-paragraph tricolon:** Three examples buried in a long paragraph, each following
  the same grammatical skeleton (e.g., "[problem] — fix went into [location]"). The length
  and density of the paragraph disguises the repetition, but the skeleton is identical across
  all three items. Especially suspect when followed by a neat summary like "Three bugs, three
  different parts" that announces the manufactured symmetry.
- **Thematic number echo:** When the post's topic already involves a specific number (e.g.,
  three tiers, three layers), the LLM will manufacture tricolons to echo it. The content
  showing three examples is fine; a sentence announcing "Three X, three Y" on top of that
  is the pattern.
- **Padded neutral triple:** Three phrases or neutral items, with no fourth beat,
  where an item merely repeats another or adds breadth unsupported by the source.
  Judge each item's contribution in context; three items alone are not a finding.

**Judgment fixtures:**
- Flag for judgment: "The exporter records events, captures occurrences, and logs things
  that happen." In a description of one event log, the three neutral phrases restate one
  operation to fill the cadence. Rewrite as "The exporter records events."
- Retain: "The exporter records timestamps, status codes, and request IDs." The documented
  schema contains those three distinct fields; every item contributes information.

**The boundary:** Three real contributions can stay, in fragments or a flowing sentence.
Flag manufactured cadence only when the setup or a padded item substitutes rhythm for
meaning; do not infer it from the number three alone.

**Instead:** Embed the list in a flowing sentence.
- ✅ "No tests. No specs. No way to verify if it's doing what you actually wanted."
  (Works because it's part of a paragraph about vibecoding's failures, not standing
  alone as a dramatic fragment.)

**Test:** Name what each item adds that the others do not. Cut an item that repeats another or is there for the cadence.

---

## 4. Choppy Fragment Chains

**The tell:** Multiple sentence fragments in sequence for "dramatic effect." Each
fragment is 1-5 words, usually noun phrases.

**Symptoms:**
- Three or more consecutive fragments
- No verbs, just noun phrases with periods
- Reads like a movie trailer voiceover

**Examples:**
- ❌ "Purple gradients. Chat interface. Zero tests. Pure vibes."
- ❌ "Same model. Same prompt. Different result."

**Structural variants:**
Fragments don't have to be noun phrases.
- "Tested it. Broke it. Fixed it. Shipped it." — Verb-phrase fragments, same pattern.
- "New model. Retrained from scratch. Still hallucinating." — Mixed lengths, but still a
  chain of fragments substituting rhythm for meaning.
- Any sequence of three or more sentences under six words where none carries a full thought.
- **Examples-after-a-colon trap:** "AI is good at local problems. Buffer overflows. Missing
  null checks. SQL injection." — The colon or introductory sentence makes the fragments
  *feel* like an embedded list, but each one has its own period, making it a fragment chain.
  If the items are period-terminated, they're fragments regardless of what precedes them.
  The fix is a comma-separated list inside a single sentence: "...local problems -- buffer
  overflows, missing null checks, SQL injection in a query builder."

**Why it's a tell:** It substitutes rhythm for meaning. Every fragment carries equal
weight, which means none of them carry any weight.

**Instead:** Write actual sentences.
- ✅ "You get something that looks like an app. Purple gradients, chat interface, the
  whole AI-generated aesthetic. But underneath? Useless error handling."

**Test:** Does each fragment have a verb and a claim of its own? If not, join the run into a sentence that says what happened. Keep a run that is an earned short answer or a setup and its payoff.

---

## 5. Symmetrical LLM Patterns

**The tell:** Any sentence where the two halves mirror each other structurally.
The clauses are balanced like a seesaw.

**Symptoms:**
- "[Subject A] [verb] [object]. [Subject B] [same verb] [contrasting object]."
- Chiasmus or antithesis that reads like a fortune cookie
- Inverted parallelism: "X without Y yields A. Y without X yields B."

**Examples:**
- ❌ "The model is smart, but the context is dumb."
- ❌ "Process without knowledge yields organized hallucinations. Knowledge without
  process yields correctly spelled chaos."
- ❌ "The linter handles the style. The formatter provides the structure."

**Structural variants:**
The symmetry can span separate sentences and use different vocabulary.
- "The old pipeline caught errors at deployment. The new pipeline catches them at design
  time." — Two sentences, structurally mirrored, different words.
- "Without guardrails, the agent hallucinates. With guardrails, the agent delivers." — The
  only difference is one word; the grammatical skeleton is identical.
- Three parallel clauses are a tricolon wearing a fortune-cookie costume and should be caught
  as both this pattern and #3.
- The perception forecast: "You'll smell them before you see them.", "You'll feel it
  before you notice it.", "they'll tell you they're northern before they tell you they're
  Thai". A chiasmus that predicts the reader's senses. Keep it once when the order is
  true and useful (you will hear the falls from the car park); otherwise state the
  sensory fact.
- The mirrored denial: "Baba food is neither Chinese nor Thai. Baba houses are neither
  Chinese nor European." Say what the food is.
- The start-and-end mirror: "Today is a travel day that ends somewhere very different
  from where it starts." It carries no fact the itinerary that follows does not.

**Why it's a tell:** These read like fortune cookies. The structural balance makes
the writer feel clever, but the reader feels lectured.

**Instead:** Make the point once, directly, without the balancing act.
- ✅ "The linter will tell your code what's wrong, but it has no idea what your
  API endpoint actually needs to look like. That's what integration tests are for."

**Test:** Remove the mirrored half. If the point survives, the symmetry was decoration.

---

## 6. Self-Answering Fragment Questions

**The tell:** A short noun phrase posed as a question, immediately answered by its
own punchy fragment. The "question" never actually asks anything.

**Symptoms:**
- [Short noun phrase, 2-4 words]? [Short declarative fragment].
- Two fragments, neither a real sentence
- The question mark is doing the work of an em-dash

**Examples:**
- ❌ "And the UI? No purple gradients."
- ❌ "The result? A cleaner architecture."
- ❌ "The best part? It just works."
- ❌ "The takeaway? Context is everything."
- ❌ "And the error message? Also hallucinated."

**Structural variants:**
The question can be any length. The tell is the structure, not the word count.
- "Every single one of those 65 SonarQube findings from earlier? Now a prevention rule." —
  Same move as "The result? Great." The question exists only to set up its own answer.
- "That prompt I thought matched my design philosophy? It was basically an OWASP tutorial."
  — Full-clause question, still only exists to deliver the punchline.
- Any sentence you could restructure as "[statement]. [period]" without losing information
  is this pattern wearing a question mark as a costume.
- **The colon reveal** — the same setup/punchline couplet with a colon instead of a
  question mark. "The best part: it learns." "The result: a cleaner architecture." "The
  detail that makes it work: a separate agent grades it." A noun phrase, a colon, then a
  dramatic reveal. No question mark anywhere, but structurally identical: fake tension,
  then the payoff. Colons are for lists, labels, and quotes — not for drama. Rewrite as a
  plain sentence: "A separate agent does the grading, and that's what makes it work."

**Why it's a tell:** It creates fake dramatic tension where none exists. It's a
formatting trick pretending to be rhetoric — a setup/punchline couplet disguised
as inquiry.

**Instead:** Use real rhetorical questions that invite the reader to actually think.
- ✅ "You know what's worse than an agent that hallucinates an API? One that
  hallucinates the error message too."
- ✅ "Who hasn't shipped code they were embarrassed by?"

Real rhetorical questions work because the reader pauses to consider them. The
self-answering version never invites thought.

**Test:** Would the reader ask this question at this point? If not, state the answer as a sentence.

---

## 7. Parenthetical Em-Dashes

**Evidence class:** Historical source-derived indicator (2022 to September 2026), calibrated
by personal identity and assignment genre.

**The candidate:** Paired em-dashes used to set off an aside. The pair becomes a finding
when it is formulaic emphasis, the aside does not earn the interruption, and comparable
passages from the author in this writing mode do not use the construction that way.

**Symptoms:**
- "X — [subordinate clause] — Y" structure
- The aside between the dashes is not dramatic or surprising enough to warrant them
- Often used for simple relative clauses or appositives

**Examples:**
- ❌ "The agent — which had already failed twice — tried again."
- ❌ "The project's CLI — the part most developers interact with first — handles all of this."

**Source evidence:** The 2026-12-09 Wikipedia refresh moved em-dash overuse to its historical
indicators, dated 2022 to September 2026. Older models and the people still using them keep
producing it, but the newest models are increasingly built to avoid em dashes entirely. The
September refresh already said the dash helps only alongside other indicators. Model, author,
and genre carry more weight than the punctuation's presence, and a draft with no em dashes
proves nothing either way. The article's further claim that comma-and-period-only punctuation
is now its own sign is marked citation-needed there; it is not a check here.

**Test:** Read the same-mode calibration passages selected by
`skills/blog-writer/references/voice-calibration.md`. Judge whether the pair matches the
author's cadence and whether the aside earns a hard interruption. Compare the script's
spacing observations with those passages too; spaced or closed dashes alone are not findings.
If calibration evidence is unresolved, report the judgment as unresolved instead of treating
the pair as a hard finding.

**Instead:** Use commas or parentheses.
- ✅ "The agent, which had already failed twice, tried again."
- ✅ "The project's CLI (the part most developers interact with first) handles all of this."

**Carve-outs:** A single em-dash for a hard break can stay: "It worked — barely." A paired
aside can also stay when the selected passages establish it as part of the author's cadence
and the interruption carries real emphasis.

---

## 8. Excessive Em-Dashes

**Evidence class:** Historical source-derived indicator (2022 to September 2026), calibrated
by personal identity and assignment genre.

**The candidate:** Em dashes have become the section's default punctuation or cluster in a
formulaic, sales-like rhythm.

**Source evidence:** The 2026-12-09 Wikipedia refresh dates em-dash overuse to 2022 through
September 2026 and reports newer models suppressing the dash. Frequency stays a weak
signal used with other indicators, mainly for text from older models. That does not support
one genre-independent count as a hard failure.

**Symptoms:**
- Density well above the author's same-mode calibration passages
- Em-dashes used as default punctuation instead of commas, colons, or periods
- Similar interruption rhythm repeated across adjacent paragraphs

**Test:** Read the arithmetic observations from `sweep.py`: paired-aside locations and
the em-dash count for each section, plus spacing counts. Compare spaced and closed usage
with the same-mode passages, keeping mixed and line-boundary cases distinct. Consider the
genre's needs too. The script reports counts, not findings. No universal per-section
threshold survives the refreshed evidence.

**Instead:** When the calibrated judgment fires, keep the interruptions that carry weight
and rewrite the rest with commas, colons, semicolons, or periods. Preserve a higher density
when it matches usable identity evidence and remains readable in the assignment mode.

---

## 9. Preamble Announcements

**The tell:** Announcing what the post is about to do before doing it.

**Symptoms:**
- "In this post, we'll explore..."
- "Let's take a look at..."
- "What follows is..."
- Closing variants: "In summary," "In conclusion," "Overall," "To sum up"

**Why it's a tell:** The TLDR handles the preview. The reader clicked the title. They
know what the post is about. Announcing it again is filler. The closing variant is the
same move in reverse — restating the point the reader just read.

**Instead:** Just start. Open with the hook, the story, the confession. End with the CTA
or the kicker, not a restatement. The reader doesn't need a table of contents narrated to
them, and they don't need the post summarized back at them.

**Test:** Delete the announcement. If what follows still makes sense, it goes.

---

## 10. Sycophantic Hedging

**The tell:** Filler phrases that soften a point without adding information.

**Symptoms:**
- "It's worth noting that..."
- "Interestingly enough..."
- "To be fair..."
- "It bears mentioning that..."
- Didactic variants: "It's important to note/remember...", "It's crucial to consider...",
  "It's essential to understand...", "may vary". The Wikipedia source dates these
  disclaimers to 2023–2024 models, so they are a historical indicator. They still fail the
  delete test as filler; they are weak evidence of current-model authorship.

**Structural variants — casual filler hedges:**
- "basically" — adds nothing, signals the writer is about to oversimplify
- "essentially" — same as "basically" in a blazer
- "in order to" — always replaceable with "to"
- "it turns out" / "it turns out that" — false surprise, especially when the thing that
  "turned out" was the whole point of the investigation
- "just" (as minimizer) — "we just added an allowlist" downplays what might be the key fix

These are subtler than the formal hedges above but equally empty. They pad sentences
without adding meaning.

**Structural variants — introductory filler words:**

These words serve as verbal scaffolding — they helped the writer organize their thoughts
while drafting, but in the final text they add zero information. They're the written
equivalent of "um" and "so" in speech. Each one can almost always be deleted without
changing the meaning. When they can't be deleted (rare), they're doing real work — marking
a genuine contrast, a genuine concession, or a genuine sequence.

The watchlist (delete unless doing real grammatical work):
- **False-emphasis openers:** "of course", "naturally", "obviously", "clearly", "certainly",
  "indeed", "in fact", "as a matter of fact", "needless to say"
- **False-concession openers:** "to be honest", "honestly", "frankly", "admittedly",
  "truth be told"
- **False-structure markers:** "first of all", "on another note", "on a related note",
  "speaking of which", "that said", "with that in mind", "that being said"
- **Padding connectors:** "additionally", "furthermore", "moreover" (when they connect two
  points that don't need a connector — the paragraph break does it), "also" (at sentence
  start as filler), "in addition to this"
- **Downtoners:** "somewhat", "rather", "quite", "fairly", "pretty much" — these soften
  claims that should either be stated directly or supported with evidence
- **Empty framing phrases:** "at the end of the day", "when it comes to", "at its core",
  "the reality is", "the truth is", "in terms of", "with regard to" — multi-word wrappers
  that delay the point. "When it comes to testing, coverage matters" is "Test coverage
  matters" with a warm-up lap. "The reality is" and "the truth is" imply everything else
  you wrote was neither.

**Test (delete):** remove the filler word and re-read the sentence. If the meaning is
identical, the word was scaffolding. If the sentence now reads as too abrupt or loses a
genuine logical connection, the word was earning its place — keep it.

**Why it's a tell:** These are throat-clearing. They signal the writer isn't confident
enough to just make the point. LLMs insert them as politeness padding. The didactic
variants are worse — they talk down to the reader, implying they need to be told what's
important. The casual filler hedges are sneakier — they sound conversational but still
add zero information. The introductory fillers are sneakiest of all — they sound like
natural English transitions but in aggregate they bloat the text with empty calories,
one per sentence, until the reader feels like they're wading through cotton.

**Instead:** Delete the hedge and start with the actual point. If it's important, the
reader will know because you showed them why, not because you announced it. For casual
fillers: delete the word and re-read the sentence. If it still works (it will), leave it
out.


---

## 11. Emojis

Never. Zero. Not even in the TLDR. Not even ironically.

**Test:** Is there an emoji? Remove it.

---

## 12. AI Vocabulary Contamination

**Evidence class:** Mixed current and historical source-derived indicators. The model-era
weights below decide how much a cluster means. The source's separate promotional-language
list ("boasts", "vibrant", "rich", "profound", "nestled", "in the heart of", "groundbreaking",
"renowned", "diverse array", "commitment to", "exemplifies") is dated 2023–2025 and is now a
historical indicator.

**The tell:** Specific words and phrases that appear 5-50x more frequently in AI-generated
text than in human writing. These are LLM "comfort words" — they sound authoritative to
a model but scream machine to a reader.

**The watchlist:**

Verbs: "delve", "deep dive", "underscore", "emphasize" and its inflections,
"highlight" and its inflections (as a verb), "foster", "leverage", "harness",
"showcase" and its inflections, "streamline", "navigate" (abstract), "cultivate",
"illuminate", "orchestrate", "spearhead", "bolster", "enhance" and its inflections
(when inflating mundane improvements), "garner",
"align with", "resonate with", "exemplify", "encompass", "embark" (on a journey/effort),
"elevate" (figurative: "elevate your workflow"), "causal", "empirical", and "correlate"
when used as vague authority signals rather than precise technical terms

Pretentious-for-no-reason verbs (use the plain alternative): "utilize" (use), "leverage"
(use), "facilitate" (help, enable), "demonstrate" (show), "implement" (build, add, write —
when the verb is vague filler, not a technical term), "optimize" (improve, speed up, shrink —
when vague), "indicate" (show, mean), "enable the creation of" (let you create)

Nouns: "tapestry", "landscape" (abstract), "realm", "journey" (abstract), "ecosystem",
"paradigm", "trajectory", "blueprint", "interplay", "intricacies", "testament", "beacon",
"focal point", "commitment" (abstract), "diverse array", "game changer"

Pretentious-for-no-reason nouns: "functionality" (feature), "methodology" (method, approach),
"utilization" (use), "implementation" (when used as a noun to avoid a verb: "the
implementation of X" → "we built X")

Adjectives: "pivotal", "crucial", "vital", "paramount", "nuanced", "multifaceted", "robust", "seamless",
"comprehensive", "cutting-edge", "groundbreaking", "transformative", "enduring", "vibrant",
"meticulous/meticulously", "renowned", "nestled", "profound", "rich" (figurative: "rich
history", "rich cultural heritage"), "key" (as adjective: "key role", "key turning point"),
"valuable" ("valuable insights")

Inflation phrases: "plays a significant role in shaping", "serves as a testament to",
"it is important to note", "a vibrant tapestry of", "in the heart of", "setting the stage
for", "reflects broader", "deeply rooted", "marks/represents a significant shift",
"evolving landscape", "this is huge". "Additionally," as a sentence opener is a historical,
weak candidate; a transition word alone is not a finding.

**Why it's a tell:** Research tracking word frequency before and after ChatGPT shows
"delve" spiked 10-50x, "tapestry" and "landscape" (abstract) 5-20x, and "plays a
significant role in shaping" appeared 207x more often in AI text. Readers have learned
to pattern-match on these words even if they can't articulate why.

**Instead:** Use plain words. "Delve into" → "look at." "Leverage" → "use."
"Navigate the landscape" → "figure out." "Pivotal" → "important" (or better: show
why it matters instead of asserting it). "Nuanced" → "detailed" or just describe the
actual nuance. "Utilize" → "use." "Facilitate" → "help." "Methodology" → "method."
"Functionality" → "feature." "Prior to" → "before." "In order to" → "to."
"Subsequent" → "next."

The test for pretentious vocabulary: replace the fancy word with the plain one. If nothing
is lost, it was showing off. If the fancy word carries a precise technical nuance the plain
word lacks, keep it — but only if you're sure the reader needs that nuance.

One of these words in a 2,000-word post is fine. Three in a paragraph is a contamination
event. Scan for them.

**Weight by model era, not as one timeless blacklist.** The familiar GPT-4-era terms
(`delve`, `intricate`, `tapestry`, `testament`, `pivotal`, `landscape`, `meticulous`,
`Additionally`) are historical signals and weak on their own; `delve` dropped sharply
after 2024. GPT-4o-era terms (`align with`, the enhance family, `fostering`, the showcase
family, `underscore`, `vibrant`) are older but still common. The source dates the GPT-5-era
concentration (the emphasize, enhance, highlight, and showcase verb families) to mid-2025
through mid-2026; it remains the strongest documented cluster.

The 2026-12-09 refresh adds a mid-2026 (GPT-6) list: `challenge`, `clearer`, `dependable`,
`echoed`, `foster`, `leverage`, `matters`, `multifaceted`, `practical`, `prioritize`,
`quietly`, `steady`, `universally`, with shorter sentences and more periods and commas.
The source itself flags that list as possibly unreliable and gives no examples. Treat these
words as concentration candidates only: most are ordinary plain English, and a single
occurrence, or several in their literal sense, is not a finding.

Always apply the usage and concentration tests above. Do not rewrite one precise
occurrence from any group, and give a lone historical term still less weight.

**Test:** For a word that fails the usage and concentration tests above, replace it with the plainest one that means the same thing. If nothing is lost, keep the plain word. A lone precise occurrence stays.

---

## 13. Copula Avoidance and Nominal Style

**The tell:** LLMs avoid simple "is", "are", and "has" constructions, substituting
elaborate verbs that inflate the significance of mundane statements. They also hide
actions behind verbal nouns (nominal style), turning verbs into -tion/-ment/-ance nouns
that require filler verbs to function.

**Symptoms:**
- "serves as" / "stands as" / "acts as" instead of "is"
- "boasts" / "features" / "offers" instead of "has"
- "represents" / "marks" / "signals" instead of "is"
- "underscores" / "highlights" / "reflects" instead of "shows"
- "the implementation of X" instead of "we implemented X"
- "perform an evaluation" instead of "evaluate"
- "provides support for" instead of "supports"
- "refers to" / "operates as" / "maintains" when "is" or "has" says the same thing
- "began his career as" or "ventured into politics as a candidate" when the fact is
  simply that someone was in that role

**Examples:**
- ❌ "This feature serves as a bridge between the developer and the runtime."
- ❌ "The config file stands as the single source of truth."
- ❌ "The dashboard boasts a real-time monitoring panel."
- ❌ "The utilization of the API requires careful consideration."
- ❌ "We conducted an analysis of the failure modes."
- ❌ "The execution of the pipeline enables the generation of artifacts."

**Structural variants:**
The inflated verb doesn't always replace "is" — it can replace any simple verb.
- "provides" / "delivers" / "enables" instead of "has" or "lets you"
- "This approach empowers developers to..." instead of "This lets developers..."
- "The framework facilitates seamless integration" instead of "The framework connects to..."
- Any verb that makes a mundane statement sound like a press release.

Nominal style has its own variants:
- A noun ending in -tion/-ment/-ance/-ence + a supporting verb (perform, conduct, provide,
  ensure, enable, carry out) is almost always a verb hiding behind a noun. Replace the whole
  construction with the verb it's hiding.
- "The deployment of the service was completed" → "We deployed the service."
- Passive voice compounds the problem: "An investigation was conducted" → "We investigated."
  The noun hides the action; the passive hides the actor. Fix both.

**Why it's a tell:** These substitutions make everything sound ceremonial. A config
file doesn't "stand as" anything. It IS the source of truth. The inflated verb implies
the sentence is making a grander point than it actually is. Nominal style does the same
thing in reverse — it drains the action from a sentence, making it read like a government
memo. Active verbs create motion in the reader's head. Nouns create still lifes.

**Instead:** Use "is", "are", "has." They're not boring — they're precise. And use verbs
for actions — they're not informal, they're alive.
- ✅ "This feature connects the developer to the runtime."
- ✅ "The config file is the source of truth."
- ✅ "The dashboard has a real-time monitoring panel."
- ✅ "We used the API." (not "the utilization of the API")
- ✅ "We analyzed the failure modes." (not "conducted an analysis of")
- ✅ "The pipeline runs and produces artifacts." (not "the execution enables the generation")

**Test:** Who in the sentence does what? Write an elaborate verb as "is" or "has" when that is all it means, and a -tion/-ment/-ance noun as the verb with its actor. When the subject is a thing that gets, has or sees what a person does, apply #49.

---

## 14. Low Burstiness

Sentence-length windows are candidates for contextual review, not proof of bad prose or
AI authorship. Apply the disposition procedure in `skills/blog-writer/references/sweep-review.md`.
A supported short question/answer sequence or setup and payoff may retain its counts.

**The tell:** Every sentence is roughly the same length and structure. No rhythm
variation between short punchy sentences and longer complex ones.

**Symptoms:**
- Three or more consecutive sentences within 5 words of each other in length
- Every paragraph has the same cadence: medium sentence, medium sentence, medium sentence
- No one-line paragraphs for emphasis, no long flowing sentences for complexity
- Reads like it was generated by the same function called in a loop

**Why it's a tell:** Human writers naturally vary sentence length. A short sentence
after a long one creates emphasis. A long sentence after two short ones builds complexity.
The scanner measures lengths, not monotony, argumentative function, or authorship.
Judge whether the repeated rhythm obscures relationships or substitutes cadence for
content in this passage. Do not infer a defect solely from the arithmetic window.

**Instead:** Read your paragraphs out loud. If every sentence takes the same number of
breaths, rewrite. Break a long sentence into a punchy two-worder. Combine two medium
sentences into one that flows. The goal is rhythm, not uniformity.

Do not target a sentence-length distribution. Keep short answers, qualifications, and
payoffs that serve the assignment; never add padding just to change a count.

**Test:** Read the reported window aloud. Does sentence length follow the thought, or stay flat? Split or join where the thought calls for it.

---

## 15. Fabricated Experience

**The tell:** The AI simulates personal encounters, emotional reactions, or sensory
moments that never happened. It narrates an internal state to sound human.

**Symptoms:**
- "What I find genuinely interesting is..."
- "I keep bumping into this pattern..."
- "Picture the workflow: you sit down at your desk and..."
- "I've been wrestling with this question..."
- "Something feels off about this approach..."
- "The thing that struck me watching this was..."

**Why it's a tell:** Blog posts SHOULD have personal voice and real experience — that's
what makes them good. The problem is when the AI manufactures these moments instead of
drawing from the author's actual experience. The fabricated version is always vague ("I
find this interesting") where real experience is specific ("I tried this at 2 AM and the
build broke in a way I'd never seen").

**Instead:** Personal moments must come from the source material — the transcript, the
author's notes, the actual events. If the author said something funny on camera, use that.
If you don't have a real moment, don't invent one. Write the point directly instead of
wrapping it in fake experience.

- ❌ "I keep coming back to this idea that agents need guardrails."
- ✅ "Twelve minutes into the demo, the agent deleted the test database. That's when we
  started talking about guardrails."

**Test:** Did this happen to the author, and does the source say so? If not, cut it or make the point directly.

---

## 16. False Ranges

**The tell:** "From X to Y" constructions that claim universal applicability without
evidence. The range sounds inclusive but says nothing specific.

**Symptoms:**
- "From beginners to experts"
- "From startups to enterprises"
- "From simple scripts to complex architectures"
- "Whether you're building a side project or scaling to millions of users"

**Examples:**
- ❌ "This approach works for teams of all sizes, from two-person startups to
  hundred-engineer organizations."
- ❌ "From junior developers just learning the ropes to seasoned architects designing
  distributed systems, everyone can benefit."

**Why it's a tell:** Real tools have a sweet spot. Real blog posts are honest about who
they're for. "From X to Y" is a hedge disguised as inclusivity — it avoids committing
to an audience because the AI doesn't know who the audience actually is. It's the
equivalent of a restaurant claiming to serve "everyone from toddlers to gourmands."

**Instead:** Be specific about who this is for and own the limitation.
- ✅ "If you've shipped a production app and gotten paged for it, this will make sense.
  If you're still in tutorials, bookmark it for later."

**Test:** Name who sits at each end of the range. Does the evidence cover both ends and the middle? If not, name who it applies to.

---

## 17. Synonym Cycling

**The tell:** The same thing is called by a different name every time it appears.
"The CLI" becomes "the tool" becomes "the interface" becomes "the command-line solution"
across consecutive paragraphs — all referring to the exact same thing.

**Symptoms:**
- A technical concept is named differently in each paragraph
- "Developers" → "engineers" → "practitioners" → "builders" → "teams"
- "The feature" → "the capability" → "the functionality" → "the offering"
- Each synonym is less precise than the original term

**Examples:**
- ❌ "The CLI scaffolds the project. Once the tool finishes, review the output.
  The interface will prompt you for confirmation."
- ❌ "Developers can install the plugin. Engineers who need customization can fork it.
  Practitioners in larger teams should use the workspace feature."

**Structural variants:**
Cycling can happen within a single sentence or across sections, not just adjacent paragraphs.
- "managing your dependencies, tracking your packages, and updating your libraries" — all
  three noun phrases describe the same concept within one sentence.
- The intro calls it "the CLI" and the conclusion calls it "the command-line experience" —
  cycling across sections is harder to spot but equally confusing.
- Pronoun avoidance is a subtle form: using "the tool" or "the solution" instead of "it"
  when the referent is obvious from context.

**Why it's a tell:** LLMs are trained with repetition penalties that discourage reusing
tokens. So the model reaches for synonyms even when the original word was the right one.
In technical writing, this creates confusion — the reader wonders whether "the tool" and
"the interface" are the same thing or different things. Repetition of the precise term
is clarity. Variation with imprecise synonyms is noise.

**Current weight:** This is a historical AI indicator, not a strong current-model
fingerprint. Newer models cycle synonyms less often. Keep fixing it as a comprehension
cost in technical prose; never use it alone to infer authorship.

**Instead:** Use the same word. "The CLI" is "the CLI" every time. If it appears too
often in a passage, restructure the sentences or use a pronoun — don't swap in a vaguer
synonym.
- ✅ "The CLI scaffolds the project. Once it finishes, review the output. It will
  prompt you for confirmation."

**Test (term inventory):** After writing, build a term inventory: list every noun phrase used for
each core concept in the post. Example inventory:
- The export job: "the pipeline", "the export job", "the batch process" ← PICK ONE
- The database: "Postgres", "the database", "the data store" ← PICK ONE

If any concept has more than one name, replace all variants with the most precise term.
Do this as an explicit pass — read the draft looking ONLY for this. Cross-section synonym
cycling (one term in the Problem section, a different one in the Fix section) is the most
common miss because each section reads fine in isolation.

---

## 18. Unicode Giveaways

**The tell:** The draft contains Unicode characters that a human typing in a text editor
would not produce. These are character-level fingerprints of LLM-generated text.

**Characters to scan for:**
- Curly double quotes: `\u201C` (") and `\u201D` (") — instead of straight `"` (U+0022)
- Curly single quotes: `\u2018` (') and `\u2019` (') — instead of straight `'` (U+0027)
- Horizontal ellipsis: `\u2026` (…) — instead of three dots `...`
- Bullet character: `\u2022` (•) — instead of markdown `-` or `*`
- En dash: `\u2013` (–) — instead of a hyphen or em-dash

**Why it's a tell:** A human writing in a text editor, markdown file, or code editor
produces straight quotes, three dots, and hyphens. The CMS or publishing platform
converts these to typographically correct characters for the reader. When the markdown
source already contains curly quotes or a Unicode ellipsis, it means the text was
generated by an LLM (ChatGPT in particular outputs curly quotes by default).

**Instead:** Use plain ASCII in the draft. Straight quotes, three dots, hyphens. Let the
publishing system handle typography. During the anti-pattern scan, search the draft file
for these Unicode characters and replace any that appear.

**Test:** Replace each reported character with its plain equivalent unless the assignment requires it.

---

## 19. Participle-Phrase Filler

**The tell:** A sentence ends with a present-participle ("-ing") clause tacked on as
fake analysis. The clause sounds like it's adding insight but says nothing the main
clause didn't already say.

**Symptoms:**
- "..., significantly enhancing developer productivity."
- "..., highlighting the importance of testing."
- "..., demonstrating the ongoing relevance of this approach."
- "..., ensuring consistent behavior across environments."
- "..., contributing to the overall reliability of the system."
- "..., symbolizing the team's progress."
- "..., cultivating trust" / "..., fostering collaboration."
- The "-ing" clause could be deleted without losing any information

**Examples:**
- ❌ "The new feature reduces build times by 40%, significantly enhancing developer
  productivity."
- ❌ "The team adopted trunk-based development, reflecting a broader industry shift toward
  continuous integration."
- ❌ "We added input validation to every endpoint, ensuring robust error handling across
  the application."

**Structural variants:**
The participle clause doesn't have to be at the end.
- "Significantly reducing build times, the new feature..." — participle clause leading the
  sentence instead of trailing it. Same pattern, different position.
- "The migration, encompassing three services and two databases, completed on schedule." —
  participle clause as a parenthetical aside, combining this pattern with #7.
- A participle clause used as a transition between paragraphs: "Building on this success,
  we then turned to..." — the "-ing" phrase connects paragraphs without adding information.

**Why it's a tell:** LLMs append these clauses to make simple statements sound analytical.
The participle phrase restates the main clause's implication as if it's a separate insight.
"Reduces build times by 40%" already means "enhances developer productivity" — saying both
is redundant inflation.

**Instead:** End the sentence at the real point. If the implication is worth stating, give
it its own sentence with specific evidence.
- ✅ "The new feature reduces build times by 40%."
- ✅ "We added input validation to every endpoint. The 500-error rate dropped from twelve
  per hour to zero."

**Test:** Delete the -ing clause. If the main clause already says it, or the clause asserts an unsupported effect, cut it or state the effect with its evidence.

---

## 20. Significance Inflation

**The tell:** Mundane facts are framed as historically important moments, broader shifts,
or lasting legacies. The sentence asserts significance instead of showing it.

**Symptoms:**
- "This marks a pivotal moment in..."
- "...represented a significant shift toward..."
- "...solidifying its role as..."
- "This highlights the enduring legacy of..."
- "...the transformative power of..."
- "...plays a crucial role in the ecosystem"

**Examples:**
- ❌ "The v2.0 release marks a pivotal moment in the evolution of developer tooling."
- ❌ "This migration represented a significant shift toward cloud-native architecture."
- ❌ "The framework's adoption highlights the transformative power of open source."

**Structural variants:**
The inflation doesn't have to use the word "pivotal" or "significant."
- "This was a turning point for how we thought about deployment." — "turning point" is
  significance inflation without the flagged vocabulary.
- "The decision would go on to reshape our entire engineering culture." — retrospective
  inflation that frames a mundane choice as historically momentous.
- "It was at this moment that everything changed." — narrative inflation without any
  specific AI vocabulary tells.
- **Shaped the discussion:** "has shaped conversations about...", "generated debate about...",
  "contributed to wider discussions about...", "prompted broader reflection on...". The
  subject is placed inside an unnamed debate, often followed by three abstract topics
  ("authenticity, consent, and dignity"). Name who discussed what and where, or cut the
  claim. The Wikipedia source lists this as a current form.
- **Editorial superlatives:** "The most underrated announcement," "The most important shift
  this year," "The most predictable turn in AI history." The superlative form is significance
  inflation cranked to maximum — it doesn't just assert importance, it asserts MOST importance.
  Let the content prove the claim; don't announce the ranking.

**Why it's a tell:** LLMs inflate significance because they pattern-match on authoritative
encyclopedia prose. A version bump is not a pivotal moment. A migration is not a
significant shift. These phrases are significance-assertions without evidence — the
written equivalent of an applause sign.

**Instead:** Show the impact with specifics. Let the reader decide if it's significant.
- ✅ "The v2.0 release cut the config file from 200 lines to 12."
- ✅ "After the migration, deploys went from 45 minutes to 90 seconds."

**The repair is not to tone it down — it's to replace the evaluation with the fact that
earns it.** When you catch a significance-inflated sentence, ask: "What fact would make
the reader reach this conclusion on their own?" Write that fact. Don't write
"groundbreaking performance improvements" — write "p95 latency dropped from 800ms to 12ms."
Don't write "a revolutionary approach to testing" — write "we deleted 6,000 lines of mocks
and the test suite got faster."

The strongest evaluations are the ones the reader makes themselves. Give them the evidence.
Never give them the verdict.

**Test:** Delete the claim of significance and ask what fact would make the reader reach it on their own. Write that fact.

---

## 21. Challenge-Optimism Sandwich

**The tell:** A formulaic structure: acknowledge positives, pivot to challenges with
"Despite," then resolve with vague optimism about the future.

**Symptoms:**
- "Despite its [positive words], [subject] faces several challenges..."
- "Despite these challenges, [subject] continues to thrive/gain traction/evolve"
- "Future investments/developments could further enhance..."
- The "challenges" are vague and the "optimism" is unsupported

**Examples:**
- ❌ "Despite its growing adoption, the framework faces challenges in enterprise
  environments. Despite these challenges, the community continues to thrive, and future
  developments could further enhance its capabilities."
- ❌ "Despite its promise, the tool faces challenges around documentation and onboarding.
  Nevertheless, it continues to gain traction among developers."

**Structural variants:**
The pivot word doesn't have to be "Despite."
- "While the framework has seen impressive adoption, scalability remains a concern.
  Nevertheless, the community continues to grow." — "While" as the pivot word.
- "Although early results were promising, the team faced hurdles. Even so, the project
  moved forward." — "Although" + "Even so" is the same sandwich.
- The optimism half can be disguised as a forward-looking statement: "Future improvements
  are expected to address these limitations." — vague future tense is the tell.
- **Standalone positive conclusions** — the optimism half of the sandwich without the
  challenge preamble. "The future looks bright." "Exciting times lie ahead." "This is just
  the beginning of the journey toward excellence." These can appear as the last sentence of
  a post, a section closer, or a TLDR bullet. The tell is vague optimism that asserts a
  bright future without naming a single specific thing that will happen.
- "As [tool/approach] continues to evolve, it will reshape how we think about [topic]." —
  forward-looking vagueness masquerading as a conclusion.

**Why it's a tell:** This is a structural formula, not analysis. The "despite" pivot is
a template the LLM fills in for any subject. Real analysis of challenges names specific
problems and proposes specific solutions. The sandwich structure exists to sound balanced
without committing to an actual opinion.

**Instead:** If there are real challenges, name them specifically and say what you'd do
about them. If there aren't, don't manufacture them for "balance."
- ✅ "The docs assume you already know Kubernetes. If you don't, you'll spend your first
  hour on Stack Overflow, not on the tool."

**Test:** Remove the "despite" pivot and the closing optimism. Is what remains the actual finding? State each challenge with its facts.

---

## 22. Inline-Header Lists

**The tell:** Bullet points where each item starts with a boldfaced term followed by a
colon and then a description. The format is inherited from READMEs, sales pages, and
how-to guides.

**Symptoms:**
- "**Term:** Description of what it does..."
- "**Feature Name:** Why this matters..."
- Every bullet follows the identical bold-colon-description structure
- Often used for "Key Takeaways" or "What We Learned" sections

**Examples:**
- ❌ "**Spec-driven development:** Define what you're building before the agent starts."
- ❌ "**Context management:** Keep the agent focused by limiting what it can see."
- ❌ "**Guardrails:** Prevent the agent from making unauthorized changes."

**Structural variants:**
The pattern doesn't require bold formatting or bullet points.
- "Spec-driven development -- Define what you're building before the agent starts." — em-dash
  instead of bold+colon, same glossary structure.
- Numbered lists with the same format: "1. Context management: Keep the agent focused..." —
  numbered instead of bulleted.
- A "Key takeaways" or "What we learned" section where every item follows the same
  term-then-definition template is this pattern at the section level.

**Why it's a tell:** This format is a glossary pretending to be prose. It signals that the
content was generated as a list of definitions rather than written as part of a narrative.
Blog posts should flow, not read like a feature matrix.

**Instead:** Integrate the points into the narrative. If a list is genuinely the right
format, use plain bullets without the bold-colon template.
- ✅ "We defined what we were building before the agent started (the spec). We limited
  what it could see (context). We told it what it couldn't do (guardrails). Three files.
  That's it."

**Test:** Would the items read as well as sentences? Write explanations as prose; keep labelled lists for reference material.

---

## 23. Performed Credentialism

**The tell:** Inserting unnecessary technical specificity to sound authoritative. The
jargon depth exceeds what the surrounding context requires — the writer is performing
expertise rather than communicating.

**Symptoms:**
- Naming protocols, algorithms, or internal engine components that are irrelevant to
  the point being made
- Qualifying simple concepts with their formal computer-science terminology
- Dropping implementation details from a layer below the one the post operates at
- Technical precision that impresses but doesn't inform

**Examples:**
- ❌ "Utilizing the WebSocket protocol's full-duplex communication channel" when the
  post is about a chat feature (just say "using WebSockets")
- ❌ "Leveraging V8's TurboFan JIT compilation pipeline" in a post about Node.js
  deployment workflows
- ❌ "The garbage collector's concurrent mark-sweep phase" in a post about reducing
  memory usage (just say "the GC")
- ❌ "Employing a declarative, idempotent infrastructure-as-code paradigm" instead of
  "using Terraform"

**Structural variants:**
The credentialism doesn't have to be jargon — it can be unnecessary precision in any form.
- "The 200 OK HTTP response status code indicates..." — specifying the status code number
  AND its name AND that it's HTTP, when context makes all three obvious.
- "We observed a 47.3% reduction in p99 latency" in a post where the actual number doesn't
  matter and "latency dropped by half" would serve the story better.
- Parenthetical specifications that nobody asked for: "the container orchestrator
  (Kubernetes, specifically the kube-scheduler component)" — each layer of specificity
  adds precision that the reader doesn't need and didn't request.

**Why it's a tell:** LLMs over-specify because their training data rewards technical
precision. A human writer matches depth to context — you say "WebSockets" in a blog post
about chat features and "the WebSocket protocol's frame-masking mechanism" in a post about
WebSocket security. The LLM doesn't adjust; it defaults to maximum specificity because
that's what gets rewarded in training data (Stack Overflow answers, documentation,
textbooks). The result reads like someone trying to pass a job interview, not someone
explaining something to a peer.

**Instead:** Match precision to purpose. Name the technology at the level your reader
needs. If the post is about deployment, "WebSockets" is enough. If the post is about
WebSocket internals, then name the internals.
- ✅ "We switched to WebSockets and the UI stopped polling every 500ms."
- ✅ "Latency dropped by half."
- ✅ "We use Terraform."

**Test:** Does the reader need this technical detail to follow or act? Cut detail that only signals expertise.

---

## 24. "Did Nothing" Constructions

**The tell:** Using "did nothing" or "did little" as a formal negation where a native
speaker would use idiomatic alternatives. The phrasing is grammatically correct but
stilted.

**Symptoms:**
- "X did nothing to address Y"
- "X did nothing to resolve the issue"
- "The change did little to improve performance"
- "This approach did nothing for reliability"

**Examples:**
- ❌ "The migration did nothing to resolve the latency issues."
- ❌ "Adding more replicas did nothing to improve throughput."
- ❌ "The refactor did little to address the underlying problem."

**Structural variants:**
The stilted negation extends beyond "did nothing."
- "failed to yield any improvement" — formal negation of a formal positive
- "proved insufficient to address" — bureaucratic hedging
- "did not succeed in resolving" — passive circumlocution around "didn't fix"

**Why it's a tell:** Native speakers in casual technical writing say "didn't help,"
"didn't fix it," "made no difference," or just "still broken." The "did nothing to
[verb]" construction reads like a formal report or a translated text. It's not wrong —
it's just not how practitioners talk about things that didn't work.

**Instead:** Use idiomatic negation.
- ✅ "The migration didn't fix the latency."
- ✅ "More replicas didn't help."
- ✅ "Still broken after the refactor."

**Test:** Replace "did nothing to" or "did little to" with the verb a native speaker would use: "didn't fix", "failed to".

---

## 25. Vague Attributions

**The tell:** Citing unnamed "experts," "reports," or "observers" to lend authority to a
claim without naming an actual source.

**Symptoms:**
- "Experts argue that..."
- "Industry reports suggest..."
- "Observers have noted..."
- "Many developers believe..."
- "Studies have shown..."
- "According to recent research..."

**Examples:**
- ❌ "Experts argue that this approach will dominate the next decade of software development."
- ❌ "Industry reports suggest adoption has tripled year over year."
- ❌ "Many seasoned engineers have noted the shift toward this paradigm."

**Structural variants:**
The attribution doesn't have to be at the start of the sentence.
- "...a trend that analysts have widely recognized." — vague attribution buried at the end.
- "The community has largely embraced..." — "the community" is a weasel-word collective
  standing in for unnamed individuals.
- "It's widely accepted that..." / "It's generally understood that..." — passive-voice
  attributions to nobody in particular.
- **Quantity inflation:** One named source becomes "reviewers", or one or two opinions
  become a widely held view. Compare the claimed breadth with the sources actually cited.
- **Unsupported non-exhaustive hedges:** "Among others" or "such as" implies further
  examples the source does not establish. Retain these phrases when the source supports
  the broader set; do not ban them by literal match.

**Why it's a tell:** LLMs can't cite real sources, so they invent authoritative-sounding
collectives. A human writer either names the source ("Kelsey Hightower said on stage at
KubeCon...") or makes the claim on their own authority ("I think this approach wins").
The vague attribution is a confidence trick — it borrows credibility from a source that
doesn't exist.

**Instead:** Name the actual source, or own the opinion yourself.
- ✅ "ThoughtWorks put it on their 'Adopt' ring in the last Technology Radar."
- ✅ "I've seen three teams adopt this in the last year, and two of them stuck with it."

**Test:** Who exactly said it? Name the source, or cut the attribution and the claim it carries.

---

## 26. Boldface Overuse

**The tell:** Mechanical bolding of key terms throughout prose paragraphs, as if the text
is a study guide or a sales page highlighting features.

**Symptoms:**
- Multiple `**bolded terms**` per paragraph in body prose (not headings, not code)
- Every new concept gets bolded on first mention like a textbook definition
- Bold used for emphasis on words that don't need it: "This is **really** important"
- The bolding pattern is uniform — every Nth sentence has a bold term

**Examples:**
- ❌ "The **spec-driven approach** ensures that the **agent** operates within **guardrails**,
  producing **deterministic output** that matches the **developer's intent**."
- ❌ "We used **Tessl** to define the **skill**, added **rules** for the **context window**,
  and deployed the **plugin** to production."

**Structural variants:**
- Italics used the same way — `*every concept*` gets emphasized on first appearance.
- Bold-colon inline headers outside of lists: "**The key insight:** we needed to..." in
  the middle of a flowing paragraph.
- Bold used on every instance of a term, not just first mention — the page looks like it
  was attacked by a highlighter.

**Why it's a tell:** LLMs bold terms to signal "this is important" because they can't
achieve emphasis through sentence structure or narrative position. A human writer makes
something important by where they put it in the story and how they set it up, not by
formatting it in bold. When everything is emphasized, nothing is.

**Instead:** Remove the bold from prose. If a term needs emphasis, earn it through the
sentence around it. Reserve bold for actual structural elements: headings, the occasional
single-word emphasis where the reader genuinely needs a visual anchor.
- ✅ "The spec-driven approach keeps the agent inside guardrails. The output is
  deterministic — it matches what you asked for."

**Test:** Remove the bolding. Keep it only where a reader scanning the page loses a cue they need.

---

## 27. Title Case Headings

**The tell:** Headings where Every Significant Word Is Capitalized, like a book title or
a news headline.

**Symptoms:**
- "## Strategic Negotiations And Global Partnerships"
- "## How We Built The New Pipeline"
- "## Key Takeaways From The Migration"

**Why it's a tell:** Blog posts use sentence case ("How we built the new pipeline"). Title
case is the default for LLMs because their training data includes a disproportionate amount
of formal titles, academic papers, and news headlines. It's a small tell but an easy one to
catch — and it stacks with other tells to create an overall "AI-generated" impression.

**Instead:** Sentence case for all headings. Capitalize only the first word and proper nouns.
- ✅ "## How we built the new pipeline"
- ✅ "## Key takeaways from the migration"

**Test:** Write the heading in sentence case unless the style guide says otherwise.

---

## 28. Labeling the Device

**The tell:** Announcing the rhetorical move you're about to make instead of just making it.
Naming irony, beauty, paradox, or a pattern before executing it.

**Symptoms:**
- "The irony?" / "The irony is that..."
- "The beauty of it is..."
- "The paradox here is..."
- "Compound effect." / "That's the scale."
- "Here's the kicker:"
- "The punchline:" / "Plot twist:"

**Examples:**
- ❌ "The irony? Anthropic brands itself as safety-first, but reliability is safety tier zero."
- ❌ "Post 1: 12 corrections. Post 5: three. Compound effect."
- ❌ "The beauty of it is that the whole thing fits in a single file."

**Structural variants:**
The label doesn't have to be a standalone sentence.
- "There's a certain irony in the fact that..." — buried in a clause instead of a standalone
  fragment, but still labeling.
- "Which brings us to the paradox at the heart of this approach..." — transition that labels
  the device while pretending to introduce it.
- Naming an emotion the reader should feel: "The surprising part is..." — if it's really
  surprising, the reader will be surprised without the label.

**Why it's a tell:** When you label a rhetorical device, you kill it. "The irony?" warns the
reader that irony is coming, so they process it analytically instead of feeling it. A human
writer trusts the device to land on its own. LLMs label devices because they're constructing
rhetoric from a template — "insert ironic observation here" — and the label is the template
leaking through.

**Instead:** Delete the label. Let the device do its own work.
- ✅ "Anthropic brands itself as safety-first, but their API was down for six hours last
  Tuesday."
- ✅ "Post 1: 12 corrections. Post 5: three."
- ✅ "The whole thing fits in a single file."

**Test:** Delete the label. If the device still works, the label goes; if it does not, rewrite the device.

---

## 29. Restating the Proven Point

**The tell:** A concluding paragraph that summarizes what the narrative already demonstrated.
The story proved the point, and then a paragraph explains what the reader just read.

**Symptoms:**
- A paragraph at the end of a section starting with "The key takeaway:", "The main lesson:",
  "What this shows is...", "In other words..."
- A summary sentence that could be deleted without the reader losing any information
- The concluding paragraph says the same thing as the preceding narrative but in abstract terms

**Examples:**
- ❌ "We added input validation. The error rate dropped from twelve per hour to zero.
  [paragraph break] The key takeaway: input validation matters."
- ❌ "Three teams adopted the framework. Two shipped faster. One abandoned it after a week.
  [paragraph break] What this shows is that the framework works for most teams but isn't
  universal."

**Structural variants:**
The restatement doesn't have to be labeled with "key takeaway."
- "In short, the migration paid off." — after two paragraphs that already showed it paying
  off with specific metrics.
- "All of this goes to show that..." — burying the restatement in a transition to the next
  section.
- A TLDR bullet that restates a section's narrative instead of provoking curiosity is this
  pattern at the post level.
- The biography epitaph: an unlabelled closing sentence that compresses the object's story
  into three stages. "You are standing in a room built to be sealed forever, opened by
  thieves, and now lit for visitors." "A memorial to a wife, condemned by a court, and
  rebuilt on appeal." Each stage is real, so #3 passes it; it is still the summary the
  story already told. Keep at most one per piece, at the end.

**Why it's a tell:** This is the tail-end mirror of #9 (Preamble Announcements). Where #9
announces what the post is about to say, this pattern announces what the post just said.
LLMs do it because they're trained on explanatory text (textbooks, documentation) where
summaries serve a pedagogical purpose. In a blog post, the reader doesn't need a teacher
restating the lesson — they just lived through the story.

**Instead:** End on the strongest moment in the narrative. If the data or story proves the
point, stop. Trust the reader to connect the dots.
- ✅ "We added input validation. The error rate dropped from twelve per hour to zero."
  (End. Done. The reader gets it.)

**Test:** Delete the summary. Does the reader lose anything the story did not already show?

---

## 30. Telegraphing Transitions

**The tell:** Announcing that something important is about to be said, instead of just
saying it. Mid-post preamble announcements that create artificial suspense.

Transition words in isolation are ineffective AI indicators. Ordinary human essays use
them, and most transitions carry real logic. This pattern fires only on the narrow
telegraphing forms below, where the transition announces importance and can be deleted
without changing the argument. Do not flag `but`, `however`, or another connective merely
for existing.

**Symptoms:**
- "But here's the thing:"
- "Here's what I mean:"
- "And here's the most interesting part:"
- "Now, here's where it gets interesting:"
- "This is where things get tricky:"
- "The important thing to understand is:"

**Examples:**
- ❌ "We migrated to trunk-based development. But here's the thing: the migration wasn't
  the hard part."
- ❌ "The agent handled most of the work. And here's the most interesting part: it caught
  a bug we'd missed for months."

**Structural variants:**
The telegraph can be subtle.
- "What's worth paying attention to here is..." — politely announcing importance instead of
  demonstrating it.
- "The part that really matters is..." — same move with different words.
- "This next part is crucial:" — labeling the importance of what follows rather than letting
  the content earn its own weight.
- **Faux-insight setups:** "What nobody tells you...", "The part everyone misses...",
  "What most people get wrong...", "Here's what they don't want you to know...". Same
  telegraph, plus an extra move: it flatters the writer as the lone expert and the reader
  as the initiated insider. Neither has earned it. "The part everyone misses: distribution
  is the real moat" becomes "Distribution is the moat" — if the claim is genuinely
  non-obvious, the reader will notice without being told everyone else is blind.
- **The Matrix setup:** "What if I told you..." — a rhetorical question that exists only
  to make its own answer sound revelatory. Delete the setup, state the claim.
- **The importance stem:** "Now the important part, and it is the simplest", "The
  interesting part is what they reconstructed it from", "Теперь главное". Count
  "interesting" and "important" stems across the piece; one is emphasis, one per section
  is the template.
- **The one idea to carry:** "Now the one thing worth knowing before any of it makes
  sense", "Now the frame you need", «Теперь одна мысль, с которой стоит начать
  поездку». The quantifier promises a thesis; the thesis that follows is often a #38
  aphorism.
- **The countdown:** "One last thing.", "One more thing.", «И последнее.», «И ещё
  одно.». In spoken or step-by-step text a countdown can carry navigation, so it is not
  deleted for existing. It is the template when it opens most sections or more than once
  in a piece; it almost always introduces a kicker, so test the sentence after it under
  #38.
- **The spoken header:** "Here is the shape.", "Practical notes.", «Теперь — почему
  многие центральные улицы выглядят так цельно.», «Теперь про то, куда вы едете.» A
  section heading read aloud as a sentence. In audio it can mark a turn; when it opens
  most episodes, it is the template.
- **The ranked half:** "The first way is the interesting one.", "What matters
  historically is…", «Главное здесь — …». The text ranks its own material before
  delivering it.
- **The withheld name:** "What grew out of that is a specific culture with a specific
  name." The sentence promises the name the next one gives; start with the name.
- Any sentence that could be deleted while leaving the following sentence perfectly intact is
  this pattern.

**Why it's a tell:** These are the mid-post cousins of #9 (Preamble Announcements). LLMs
insert them because they model writing as a sequence of importance signals followed by content.
A human writer makes something important by WHAT they say, not by announcing that importance
is coming. The telegraph is an empty calorie — it takes up space without adding meaning, and
it trains the reader to ignore your emphasis because you emphasize everything.

**Instead:** Delete the telegraph and start with the content.
- ✅ "We migrated to trunk-based development. The migration wasn't the hard part."
- ✅ "The agent handled most of the work. It caught a bug we'd missed for months."

**Test:** Delete the transition. If the next sentence says the same thing, it goes.

---

## 31. Incomplete Assertions

**The tell:** A sentence that sounds conclusive but says nothing specific. It asserts that
something is clear, significant, or important without naming what it actually is.

**Symptoms:**
- "The direction is clear."
- "The implications are significant."
- "The impact cannot be overstated."
- "This changes everything."
- "The writing is on the wall."
- "The takeaway is obvious."

**Examples:**
- ❌ "The direction is clear." (What direction? Clear to whom?)
- ❌ "The implications for the industry are significant." (Name one.)
- ❌ "This fundamentally changes the game." (How? For whom?)

**The category claim:** "Context is an engineering problem." "Onboarding is a
design problem." "Security is a culture problem." A subject, a copula, and a
category noun (problem, question, challenge, issue, discipline), usually handing
over to a colon and a tidy list. It sounds like a thesis and asserts nothing
checkable.

**Test (subject swap):** replace the subject noun with an unrelated one from
the same domain. "Testing is an engineering problem." "Deployment is an
engineering problem." If the sentence still works, it was never about its
subject — the same move #36 catches in product copy, applied to a thesis. Write
the specific claim instead, or delete the sentence and let the examples carry
the point.

**Structural variants:**
The assertion can be dressed up with specificity that doesn't actually specify.
- "The future of developer tooling will never be the same." — sounds specific (developer
  tooling) but says nothing about HOW it will be different.
- "These results speak for themselves." — sounds confident but is actually an abdication;
  the writer's job is to speak for the results.
- "The numbers tell the story." — close cousin of "speak for themselves." If the numbers
  tell a story, tell the reader which story.
- **The verdict stamp:** a two- to four-word sentence placed after the fact it rates:
  "That distinction matters.", "The posture matters.", «Это важно.», «Разница
  принципиальная.», «Это важная деталь.». Unlike the symptoms above it follows evidence,
  so it reads as earned. Delete the stamp: if the sentence before it already shows why it
  matters, it stays deleted; if it doesn't, write the consequence instead of the
  stamp.

**Why it's a tell:** LLMs generate these because they're trained on persuasive text that
asserts conclusions. But the assertion is a placeholder — the model knows a conclusion
belongs here but doesn't have a specific one. A human writer knows what the direction is
and says it: "Everything will run on tokens within three years." An LLM says "The direction
is clear" and moves on.

**Instead:** Say the specific thing, or delete the sentence entirely.
- ✅ "Everything will run on tokens within three years."
- ✅ "Deploy times dropped 80%. The migration was worth it."
- Or just delete the sentence — if the evidence is already there, the reader drew the
  conclusion before you did.


---

## 32. Stacked Data Points

**The tell:** Multiple statistics making the same point piled into a single sentence or
passage. Each number restates what the previous one already proved, but from a different
angle.

**Symptoms:**
- Three or more data points in a row that all say "this improved"
- A raw number, a percentage, AND a time/cost savings all describing the same change
- "From X to Y, a Z% improvement, saving N hours per week"
- The second and third numbers don't add new information — they restate the first

**Examples:**
- ❌ "Deploy frequency went from biweekly to daily, a 1,400% improvement, saving roughly
  80 engineering hours per month."
- ❌ "Reduced from 45 minutes to 90 seconds, a 97% improvement, saving 6 hours per week."
- ❌ "Error rate dropped from 12 per hour to zero — a 100% reduction that eliminated
  roughly 2,000 false alerts per month."

**Structural variants:**
The stack doesn't have to be in one sentence.
- "Build times dropped from 20 minutes to 3 minutes. That's an 85% reduction. Over a
  month, it saves the team 40 hours." — Three sentences, one fact restated three ways.
- A TLDR bullet with two statistics making the same point is this pattern in compressed
  form.
- Data stacking across a paragraph: the opening sentence states the metric, the middle
  restates it as a percentage, and the closing converts it to business impact. Each sentence
  sounds like it's adding information, but it's the same number in a different costume.

**Why it's a tell:** LLMs stack data points because they pattern-match on "evidence" —
more numbers sounds more convincing. But past the first strong number, each additional
statistic dilutes the impact. "From biweekly to daily" is vivid. "A 1,400% improvement"
restates it abstractly. "Saving 80 engineering hours" restates it a third time in business
terms. The reader gets the point at "biweekly to daily" — the rest is noise.

**Instead:** Pick the one number that hits hardest and cut the rest. Usually that's the
most concrete, human-scale metric — not the percentage.
- ✅ "Deploy frequency went from biweekly to daily."
- ✅ "Build times dropped from 20 minutes to 3."
- If two metrics genuinely add different information (one about speed, one about
  reliability), they can coexist. The test: would a reader learn something NEW from the
  second number that the first didn't already tell them?

**Test:** Does each number make a different point? If yes, keep each one. If they make the same point, keep the one that proves it.

---

## 33. Amplifier Intensifiers

**The tell:** Adverbs stacked on top of evaluative adjectives to make claims sound
stronger. "Very", "truly", "really", "incredibly", "extremely", "absolutely",
"remarkably", "exceptionally", "fundamentally" before an adjective or verb.

**Symptoms:**
- Adverb + evaluative adjective where removing the adverb changes nothing
- The amplifier is doing the work the *evidence* should be doing
- Often clustered: "truly remarkable", "incredibly powerful", "extremely efficient"

**Examples:**
- ❌ "This is a truly powerful feature."
- ❌ "The results were incredibly promising."
- ❌ "We were extremely impressed with the performance."
- ❌ "The API is remarkably simple to use."
- ❌ "This fundamentally changes how we think about deployment."

**Structural variants:**
- "Absolutely" before a non-gradable adjective: "absolutely essential", "absolutely
  critical" — redundant by definition (essential is already absolute).
- "Really" as filler intensifier: "It really does simplify the workflow." Remove "really"
  and the sentence is identical.
- "Just" as a false-modesty amplifier: "It just works." Sounds casual but functions as
  an amplifier — it asserts reliability without evidence.
- Amplifiers hiding in verbs: "dramatically improved", "significantly reduced",
  "substantially increased" — the adverb inflates a vague verb instead of letting a
  specific number speak for itself.

**Why it's a tell:** Amplifiers signal that the author is trying to *convince* rather
than *prove*. They're a substitute for evidence. "Very powerful" is weaker than
"handles 10K concurrent connections" because the reader has to take your word for it.
Facts don't need amplifiers. If you need to write "incredibly fast," you haven't found
the number yet.

**Instead:** Replace the amplifier + adjective with the fact that proves the claim.
- ✅ "This feature handles 10K concurrent connections." (not "truly powerful")
- ✅ "Error rate dropped from 12% to 0.3%." (not "incredibly promising")
- ✅ "We shipped it to production that week." (not "extremely impressed")
- ✅ "Three endpoints. No auth dance. Returns JSON." (not "remarkably simple")
- ✅ "Deploy time went from 45 minutes to 90 seconds." (not "dramatically improved")

The test: remove the amplifier. If the sentence means the same thing, the amplifier was
dead weight. If the sentence now feels too weak, the problem isn't the missing amplifier —
it's the missing fact.

**Test:** Remove the adverb. If the claim does not change, it goes.

---

## 34. Unproven Assessment Adjectives

**The tell:** Evaluative adjectives that assert a quality without providing the fact that
proves it. The adjective does *word work* — it makes the author feel like they've said
something meaningful — but the reader learns nothing they can verify.

**Symptoms:**
- An adjective the reader can't verify from the sentence alone
- The adjective could apply to any product/feature/tool — it's not specific to this one
- Stripping the adjective from the sentence leaves it empty or trivially obvious
- Multiple assessment adjectives stacked: "innovative, robust, and scalable"
- "natural beauty" or another generic assessment presented without observable detail
- "exemplifies" followed by an asserted quality rather than evidence

The Wikipedia source now dates its promotional-language examples, including "natural
beauty" and "exemplifies", to 2023–2025 models. This pattern stays a general developer-blog
check: an unproven adjective fails the reader whoever wrote it. Treat a match as weak
evidence of current-model authorship.

**Examples:**
- ❌ "A robust and scalable solution for modern teams."
- ❌ "An elegant API design that developers love."
- ❌ "Comprehensive documentation with everything you need."
- ❌ "Our innovative approach to CI/CD pipelines."
- ❌ "A seamless developer experience from start to finish."

**Structural variants:**
- Assessment adjective + vague noun: "quality content", "effective solution",
  "powerful platform" — the noun is as empty as the adjective.
- Adjective chains that substitute for research: "fast, reliable, and easy to use" —
  three unsupported claims in a row. Each one should be a fact.
- Assessment buried in a relative clause: "the framework, which provides a seamless
  experience, also supports..." — the assessment hides inside a clause to look like
  incidental description.
- Assessment as assumed context: "Given the robust architecture..." — the adjective is
  presented as a premise rather than a claim, so it never gets questioned.

**Test (false work):** Strip all evaluative adjectives from the paragraph. Read what's
left. If the skeleton is empty — "A solution for teams," "An API design," "Documentation"
— the paragraph needs *research*, not better adjectives. The author did *word work* instead
of finding the facts that would make the reader reach the conclusion on their own.

**Why it's a tell:** LLMs reach for assessment adjectives because they pattern-match on
marketing copy and product descriptions. They've learned that "innovative" sounds like
praise, but they can't provide the evidence because they don't have it. Human writers
who know their subject lead with the evidence and let the adjective become unnecessary.

**Instead:** Replace each adjective with the specific fact that earns it.
- ✅ "Handles 50K RPS on a single node. Add nodes to grow linearly." (not "robust and scalable")
- ✅ "Three endpoints. No auth dance. Returns JSON." (not "elegant API")
- ✅ "400 pages. Every method has a runnable example." (not "comprehensive documentation")
- ✅ "We deleted the Jenkinsfile and replaced it with 12 lines of YAML." (not "innovative approach")
- ✅ "Install, run one command, deploy. No config file." (not "seamless experience")

Any evaluative adjective that the reader has to take on faith is this pattern. If you can't
immediately follow the adjective with the evidence, delete the adjective and go find the
evidence.


---

## 35. Temporal Filler (Time Parasites)

**The tell:** Phrases that assert present-tense relevance when present tense is already
the default. The reader assumes everything you write is current unless you say otherwise —
so "in today's world" adds zero information.

**Symptoms:**
- Sentence opens with a temporal phrase asserting "now" or "currently"
- The temporal phrase can be deleted without changing the meaning
- Often paired with a vague noun: "landscape," "era," "world," "climate"
- Used to make a mundane observation sound urgent

**The watchlist:**

Opening phrases (delete entirely): "In today's [anything]", "In the current [anything]",
"Now more than ever", "In this day and age", "In the modern era", "As we move into [year]",
"In an increasingly [adjective] world", "In the age of [technology]", "As [technology]
continues to evolve", "In the rapidly evolving landscape of", "At a time when",
"In the ever-changing world of"

Urgency filler (delete or replace with data): "today" (when not contrasting with a specific
past), "currently" (when not contrasting with a planned future state), "nowadays", "these
days", "at this point in time", "going forward"

**Examples:**
- ❌ "In today's rapidly evolving tech landscape, developers need better tools."
- ❌ "Now more than ever, observability matters."
- ❌ "In the age of AI, testing is critical."
- ❌ "As cloud-native architectures continue to evolve, teams face new challenges."
- ❌ "In an increasingly distributed world, latency is king."

**Structural variants:**
- Mid-sentence insertion: "Developers, in today's fast-paced environment, need..." — same
  parasite, different position.
- Pseudo-contrast with no actual past: "Today, teams deploy hundreds of times a day." — If
  you're not explicitly comparing to a specific past state, "today" is filler.
- Compound temporal + significance: "In today's landscape, it's more important than ever
  to..." — combines temporal filler (#35) with significance inflation (#20). Double flag.

**Why it's a tell:** LLMs front-load temporal phrases to create a sense of urgency and
relevance. Human writers writing about current technology don't need to remind the reader
it's current — the context makes that obvious. The temporal phrase is a crutch: it lets
the writer skip the work of explaining *why* the topic matters by asserting that it matters
because it's happening *now*. The book "Пиши, сокращай" calls these "паразиты времени"
(time parasites) — they pollute the sentence with meaningless information.

**Instead:** Delete the temporal phrase. If the sentence collapses without it, the sentence
had no real content — replace it with a specific fact that earns the reader's attention.
- ✅ "Developers spend 40% of their time context-switching between tools." (not "In today's
  rapidly evolving tech landscape, developers need better tools.")
- ✅ "When your p99 latency hits 2 seconds, users leave." (not "Now more than ever,
  observability matters.")
- ✅ "LLMs generate plausible code that passes linting and fails in production." (not "In
  the age of AI, testing is critical.")

If you ARE contrasting with a specific past state, the temporal marker is earned:
- ✅ "Five years ago, deploying meant a weekend maintenance window. Now it's a git push."
  — "Now" contrasts with "five years ago." The temporal phrase does work.

**Test:** Delete the temporal phrase. If the meaning does not change, it goes.

---

## 36. Corporate Cliché Phrases

**The tell:** Multi-word phrases borrowed from corporate marketing and "About Us" pages.
Each individual word might pass a vocabulary check, but the phrase as a whole is an empty
calorie — it says something that any company could say about any product.

**Symptoms:**
- The phrase could describe any competitor's product without changing a word
- It asserts a quality ("passionate," "trusted," "comprehensive") without evidence
- It addresses no specific reader need — it's written to impress, not to inform
- Multiple cliché phrases cluster together, reinforcing each other's emptiness

**The watchlist:**

Team/company phrases: "passionate team of engineers", "team of like-minded professionals",
"dedicated team", "world-class engineers", "our talented team", "driven by innovation"

Product phrases: "end-to-end solution", "one-stop shop", "best-in-class", "industry-leading",
"enterprise-grade", "production-ready" (when not followed by what that means), "battle-tested"
(without the battle), "turnkey solution", "out-of-the-box"

Relationship phrases: "trusted by industry leaders", "trusted partner", "your success is our
success", "we're committed to [vague noun]", "commitment to [vague noun]",
"empowering developers to", "enabling teams to"

Value phrases: "solve your business problems", "drive business value", "accelerate your
digital transformation", "unlock the full potential of", "take your [X] to the next level",
"supercharge your workflow"

**Examples:**
- ❌ "Our passionate team of engineers built an end-to-end solution for modern development teams."
- ❌ "Trusted by industry leaders, our platform empowers developers to ship faster."
- ❌ "We're committed to helping teams unlock the full potential of their CI/CD pipelines."
- ❌ "A best-in-class, enterprise-grade platform that drives real business value."

**Structural variants:**
- Cliché-as-aside: "The tool — trusted by thousands of developers — integrates with..." —
  corporate cliché hiding inside em-dashes.
- Testimonial framing: "Teams love our solution because it's production-ready and
  battle-tested." — The cliché phrases masquerade as user sentiment.
- Cliché chain: when 2+ corporate phrases appear in the same sentence, the sentence is
  almost certainly empty. "Our world-class team built an industry-leading, enterprise-grade
  platform" is four clichés in one sentence and says nothing.

**Test (interchangeability):** Replace the product/company name with a competitor's. If the
sentence still works perfectly, it's a corporate cliché. "Acme's passionate team built an
end-to-end solution" → "Globex's passionate team built an end-to-end solution." Nothing
changed. The sentence was about no one.

**Why it's a tell:** LLMs train on corporate websites, marketing copy, and landing pages.
These phrases are statistically dominant in that corpus. When an LLM describes a product,
it defaults to the vocabulary of product marketing because that's what it's seen most. Human
writers with actual experience describe what the product *does*, not what category of praise
it belongs to.

**Instead:** Replace the phrase with the specific fact it's hiding behind.
- ✅ "Four engineers built it over six months. Two of them had shipped container runtimes
  before." (not "our passionate team of engineers")
- ✅ "Covers build, test, deploy, and rollback — one config file, no glue scripts." (not
  "end-to-end solution")
- ✅ "Stripe and Shopify run their deploy pipelines on it." (not "trusted by industry leaders")
- ✅ "Cut our deploy time from 45 minutes to 90 seconds." (not "drives real business value")

One corporate cliché in a 2,000-word post is a yellow flag. Two or more in the same
paragraph is a contamination event — the paragraph needs to be rewritten with facts.


---

## 37. Euphemistic Smoothing

**The tell:** Softening uncomfortable truths with padded, indirect language. Instead of
saying what happened, the writer wraps it in a cushion of formal or abstract phrasing
that reduces the reader's ability to understand the actual situation.

**Symptoms:**
- A negative event is described without any sharp edges
- The sentence uses more words than a plain description would
- Removing the euphemism reveals a simpler, more honest statement
- The writer seems to be protecting someone (the product, the team, themselves) from
  looking bad

**Examples:**
- ❌ "We encountered some challenges during the migration." → It broke.
- ❌ "Performance was suboptimal under load." → It was slow.
- ❌ "The initial results were not entirely aligned with expectations." → It gave wrong answers.
- ❌ "There were some issues with data consistency." → We lost data.
- ❌ "The deployment process presented some complexity." → Deploys kept failing.
- ❌ "The team had to make some adjustments to the timeline." → We missed the deadline.

**Structural variants:**
- Passive euphemism: "Errors were encountered" — hides both the actor and the severity.
  Who encountered them? How bad were they? The passive + euphemism combo conceals everything.
- Hedge-wrapped euphemism: "There were arguably some minor inconsistencies in the output."
  — hedging (#10) + euphemism together. The sentence has four layers of padding around
  "the output was wrong."
- Euphemism-as-positive-spin: "This gave us an opportunity to revisit our approach." — The
  "opportunity" was a failure. Say so.
- Technical euphemism: "The system exhibited non-deterministic behavior" — it crashed
  randomly. Technical vocabulary used not for precision but to soften the blow.
- Euphemistic smoothing of others' failures: "The vendor's solution didn't fully meet our
  requirements" — when the vendor's product was broken and you switched away. Being polite
  is fine; being so smooth the reader can't tell what happened is not.

**Why it's a tell:** LLMs are trained with RLHF to be diplomatic and non-confrontational.
They default to softening negative events because their training rewards inoffensive output.
But blog posts — especially technical ones — earn trust through honesty. When you describe
a failure, the reader wants to know what actually happened so they can avoid it. Smoothing
the failure robs them of that knowledge. The book "Пиши, сокращай" calls this "сглаженные
углы" (smoothed corners) — language designed to hide inconvenient truths rather than
communicate them.

**Instead:** Say what happened. Use plain, specific language. If it broke, say it broke.
If it was slow, say how slow. The reader respects honesty more than polish.
- ✅ "The migration broke three production tables. We rolled back at 2 AM." (not "encountered
  some challenges")
- ✅ "Response time hit 12 seconds under load. Users saw timeout errors." (not "suboptimal
  performance")
- ✅ "It hallucinated API endpoints that don't exist." (not "results were not entirely aligned
  with expectations")
- ✅ "We lost two hours of transaction data." (not "issues with data consistency")
- ✅ "We missed the deadline by three weeks." (not "adjustments to the timeline")

Euphemistic smoothing is the opposite of the blog's core principle: show the failure, earn
trust, then show the fix. If you smooth the failure, there's nothing to fix and nothing to
trust.

**Test:** What happened, in plain words? Write that.

---

## 38. Fake-Profound Kickers

**The tell:** The post or section ends on a "deep" line — a cute metaphor, an aphorism, or
a mic-drop sentence that reframes the concrete story as a universal truth. The ending
performs profundity instead of earning it.

**Symptoms:**
- The final sentence is a metaphor that appeared nowhere else in the post
- The ending zooms out from the specific story to a life lesson
- The last line would work as an inspirational poster or a fortune cookie
- Reads like the writer is stepping toward the microphone drop in slow motion

**Examples:**
- ❌ "In the end, the real bug was never in the code. It was in how we thought about code."
- ❌ "Maybe the best deploy pipeline is the one you never have to think about."
- ❌ "The agent didn't just write our tests. It taught us what testing means."
- ❌ "Because at the end of the day, software is people."

**Structural variants:**
- The aphorism can be section-level, not just post-level: a paragraph that ends its section
  with a zoomed-out "and isn't that what engineering is really about?" beat.
- The callback kicker: reusing an earlier image ("the 2 AM rollback") but inflating it into
  a metaphor for everything. Callbacks are good; callbacks promoted to universal truths are
  this pattern.
- The rhetorical-question kicker: ending on "And isn't that the point?" — a question that
  performs depth instead of asking anything.
- The equivalence callback: a link to an earlier section stated as an identity of
  principle. «Это тот же принцип, что у Османа.», «Круг замкнулся.», "The pavement
  sellers here did the same thing, in 1977, with a folding table." Name the shared
  mechanism in one concrete clause; if it only holds at the level of "both were about
  power", cut the link. An identity appositive that orients the reader ("Kawila — the
  same prince who brought the silversmiths") is not this variant.
- The paragraph capstone: a body paragraph ends on a consequence or stakes line that its
  own sentences never built. "That's the difference between a demo and a product." "And
  that changes how teams ship." There is no metaphor and nothing profound in it, so it
  slips past the symptoms above, but it is the same move at paragraph scale. Delete the
  last sentence: if the paragraph still makes its point, and the deleted line brought in
  an abstraction or a stake the earlier sentences do not support, it was a capstone. It can
  also be a trailing clause on the last sentence: "Thanks for bringing the talk here,
  where attendees named it a favorite" grafts an impact claim onto a thank-you. One
  in a post can be a choice. Capstones closing most paragraphs are the tell, and Audit 1
  in `skills/blog-writer/references/structural-audits.md` counts them.
- The clipped-verb echo: the sentence ends on an auxiliary or modal whose verb is elided,
  echoing an earlier one. "…and any of the ten still can." "That part will settle on its
  own, but quality won't." "CloudTrail will just tell you which one did." It has the
  rhythm of a mic drop without a metaphor, usually after "but", "and" or a semicolon, or
  as the last words of a paragraph. Spell the verb out, or end on the concrete clause
  before it. A comparative ("more than humans do") is ordinary English, not this variant.
  `skills/blog-writer/sweep.py` reports the shape (`ECHO_ENDING`); the verdict is yours.

**Why it's a tell:** LLMs end on fake-profound kickers because their training data rewards
closure — essays that "land." But the profundity is generated, not earned; the metaphor is
assembled from the post's keywords, not from insight. The reader can feel the difference
between an ending that follows from the story and one that's been draped over it.

**The repair rule — delete, don't rewrite:** When you catch a fake-profound kicker, the fix
is NOT a better metaphor. An LLM asked to fix a bad kicker will produce a shinier bad
kicker — same costume, better tailoring. Delete the line entirely and end on the strongest
concrete sentence already in the draft. If the ending then feels abrupt, the problem is a
missing fact or a missing CTA, not a missing aphorism.
- ✅ "We added input validation. The error rate dropped from twelve per hour to zero." (End
  there. No lesson about what error rates teach us about ourselves.)

**Carve-out:** The author bio may end with a deliberate kicker when the personal identity's
`bio` resource defines one — that's
a schema element, a joke connected to the post's content, not a profundity claim. This
pattern is about body prose endings. The bio kicker stays.

**Test:** Delete the last sentence of the post, section or paragraph. If the point still stands and the deleted line brought in a metaphor, a lesson or a stake the text did not build, it was a kicker: end on the strongest concrete sentence.

---

## 39. Body-Performance Emotion

**The tell:** A feeling delivered through the body or the room instead of named. The
stomach drops, the chest tightens, the cursor blinks mockingly. The emotion gets staged
rather than stated.

**Symptoms:**
- A body part acting on the writer's behalf: chest tightening, stomach dropping, breath
  catching, heart sinking, throat closing, hands shaking
- The environment carrying the mood: the cold glow of the monitor, the silence of the
  office at 3 AM, the cursor blinking accusingly
- An emotional beat where no feeling is ever named, only performed
- "Something shifted." "Something clicked." — an internal event reported without saying
  what it was

**Examples:**
- ❌ "My stomach dropped when I saw the diff."
- ❌ "I felt my chest tighten as the pipeline went red."
- ❌ "The terminal sat there, cursor blinking, mocking me."
- ❌ "Something shifted in how I thought about testing that day."
- ❌ "I let out a breath I didn't know I was holding."

**Structural variants:**
- **Setting as mirror** — the weather, the lighting, or the empty office doing the
  emotional work the sentence won't do. "The rain hadn't stopped since the incident began."
- **Sensory pile-on** — stacking smell, sound, and texture detail at an emotional beat as
  a substitute for saying what the beat was.
- **The unnamed realization** — "something clicked," "it finally made sense," without ever
  stating what clicked or what made sense.
- **Deferred naming** — three sentences of body-performance followed by the feeling named
  anyway. The naming was the whole sentence; the performance was throat-clearing.

**Why it's a tell:** This is the single largest human-AI gap measured in the StoryScope
corpus (Russell et al. 2026, arXiv:2604.03136): AI performs emotion through the body 81%
of the time against 38% for human writers, while humans name the feeling outright 29%
against 8%. It inverts the advice every writing class gives, and that's exactly why it
became a signature — models were trained on "show, don't tell" and apply it far harder
than people do. The underlying mechanism is worth knowing: a model reaches for a body
because it has no feeling to report.

**Instead:** Name it plainly, in the author's register. Reserve physical detail for the one
moment that actually earns it.
- ✅ "Honestly, that one stung."
- ✅ "I was pissed."
- ✅ "I read the diff twice, then went to get coffee, which is what I do instead of
  screaming."

**Carve-out — this is not a ban on physical detail.** Detail that is factually what
happened is reportage: the one sock, the cat on the keyboard, the 2:14 AM kitchen, the
terminal output you actually saw. That's narrative density and it stays (see
`skills/blog-writer/references/tone-guide.md`). The pattern is a body part standing in for a feeling the
sentence declines to name. Concrete lived specifics are the human marker; body-performance
is the machine one.

**Test:** Name the emotion. If the bodily staging adds nothing beyond the name, or beyond the fact that caused it, use those.

---

## 40. Vague Connection or Association

**Evidence class:** Current source-derived indicator whose verdict remains a relationship
judgment.

**The tell:** A sentence names an association but hides the relationship that matters:
`in connection with`, `associated with`, `connected with`, `connected to`, or
`in association with`. This is especially easy to miss in technical prose: "a bug
associated with the connection pool" sounds precise while declining to say whether the
pool caused, exposed, or merely contained the bug.

**Test (relationship):** Try `of`, `for`, `by`, `caused by`, or `used for`. If one says
the same thing, use it. If none works, name the actual relationship from the draft's
evidence. When that requires knowledge the draft does not contain, mark the claim for
verification instead of inventing a connection.

**Instead:** State the relationship directly.
- ❌ "Latency associated with the retry path increased."
- ✅ "Retries increased latency by 400 ms."
- ❌ "The service was developed in association with Acme."
- ✅ "Acme funded the service and reviewed its API."

**Carve-out:** Keep precise domain relationships. "The client connected to Postgres over
TLS" names a literal connection and needs no rewrite. A candidate phrase is not a finding
when its technical meaning already states the relationship.


---

## 41. Knowledge-Cutoff and Source-Unavailability Hedging

**The tell:** Epistemic cover stands in for a missing fact: `as of my last knowledge
update`, `while specific details are limited`, `not widely documented`, `based on
available information`, `in the provided sources`, or the speculative claim that someone
`maintains a low profile`.

**Evidence class:** Split by era. Knowledge-cutoff statements (`as of my last knowledge
update`, `up to my last training update`) are a historical indicator from 2022–2023
models with fixed cutoffs. Source-unavailability hedging from search-enabled chatbots
(`not widely documented`, `in the provided sources`) is dated 2024–2025 and still occurs.
Both remain defects in a blog. The newer warnings about how to read a source belong to #46.

These phrases differ from polite hedging in #10. They imply that a search boundary or
model limitation is evidence. "Not widely documented" is itself an unsupported claim;
"maintains a low profile" invents intent from an absence of sources.

**Instead:** Cut the unsupported sentence. If the missing fact is essential, mark it for
research and do not publish the claim until a source supports it. Do not soften the hedge
or turn the unavailable source into the subject of another sentence.

**Test:** Delete the hedge. Is a fact missing? Find it, mark it for research, or drop the claim.

---

## 43. Intent-Only Sentences

**Evidence class:** General developer-blog check. It catches what every other pattern
misses by construction: the other 42 describe *shapes*, and a sentence can match none of
them while still failing to mean anything to a reader who was not in the writer's head.

**The tell:** The sentence parses, sounds conclusive, and can only be understood by
someone who already knows what it was meant to say. Nothing is inflated, nothing is
padded, no watchlist word appears. It reads as a claim and delivers none.

**Symptoms:**
- A verb taking the wrong object: "a model that can answer questions can also refuse
  them" — you refuse a request, not a question, so the sentence says the model declines
  to answer.
- A pronoun pointing at an abstraction several sentences back: "So the company gets one."
  One what?
- An aphorism standing in for the mechanism: "nobody to blame but the queue." Blame for
  what?
- A wink where the fact belongs: "a backend that fails in the least convenient way
  available." Which way? The writer knows; the reader does not.
- A closer whose claim cannot be stated: "Alice would like to finish her vacation without
  approving commands from the beach." Should she approve or not?
- The writer's working jargon: "build a map of waits", "label each wait with its cause".
  The writer knows what goes on the map and which causes count; the reader does not. A
  writer-run paraphrase of the second one came back as "each wait gets one of four
  causes" and was marked clean.

**Test (paraphrase):** take each load-bearing sentence on its own, without the
paragraph around it, and restate it in different words: an assertion as a claim someone
could agree or disagree with, a genuine question as the question it asks, an instruction
as the action it asks for. If the restatement needs a fact from elsewhere in the draft, the sentence
is leaning on its neighbours and should carry its own weight. If the restatement needs
the writer's intent, the sentence has none of its own and gets rewritten as the plain
claim underneath it.

**Why the writer cannot see it:** the author supplies the missing meaning automatically
on re-reading, which is why this one survives every other pass. Run it hardest on your own
sentences, and hardest of all on the ones that sound finished.

**Who runs it:** a cold reader as well as the writer. Where the runtime can start a
subagent, give it only the text and the reader's question from the preservation
contract: no research, no conversation, no earlier drafts. The writer still completes
the review and decides each verdict, including on routes that require the writer's own
review; the cold reader's findings are evidence for it. Run it on the whole draft
in every full review pass, inside the pass budget in
`skills/blog-writer/references/sweep-review.md`. Its findings in the first pass are
admissible on any sentence, including ones the writer already kept; in later passes they
follow the same admissibility as the writer's. It runs the paraphrase test above on every
sentence, keeping a genuine question's uncertainty. For a list or a colon it asks whether every item fits the word
before the colon. Where a sentence tells the reader to do something, as in a
method or instructions, it also asks: "What will you physically do after reading this?"
Rewrite each sentence it cannot restate, or, for an instruction, act on.
Where no subagent is available, the writer runs the test alone and the review log says
so, which is the weaker check.

**Instead:** write the claim, then the consequence.
- ❌ "A model that can answer questions can also refuse them."
- ✅ "The same model that answers who owns this is the thing that can say no."
- ❌ "Nothing was broken, and nobody to blame but the queue."
- ✅ "Nothing was broken. Nothing in the diffs explained it either."

---

## 42. Ceremonial Proof by Coverage

**Evidence class:** Current source-derived indicator originating in Wikipedia notability
prose, transferred here only when coverage replaces evidence in a developer blog.

**The tell:** A sentence treats publication or source status as proof of importance,
credibility, adoption, or quality without saying what the source established.

**Candidate phrases:** `independent coverage`, `featured in`, `profiled in`, `trade
publications`, `prominent media outlets`, `active social media presence`, and `strong
digital presence`.

**Structural variant: the record identifies.** The sentence stresses that a database,
listing, filing, CV, or profile "identifies", "lists", "records", or "describes" the subject
as something, instead of stating the fact and citing the record. "His institutional record
also lists his involvement in training physicians" is "He trained physicians" plus a
citation. The Wikipedia source dates this form to 2026 output. It is mostly a Wikipedia
biography habit; in a developer blog it shows up as "the changelog describes X as" or
"the docs list X as" where the plain fact would do.

**Test (evidence use):** Name the claim the sentence wants the reader to accept. Then ask
whether it gives the source's relevant evidence. A named publication is valid when the
draft uses its reporting, measurement, quotation, or finding. It becomes ceremonial when
the publication's existence or category does all the argumentative work.

**Examples:**

- ❌ "The project has received independent coverage and was featured in several leading
  trade publications, proving its importance to platform engineering."
- ❌ "The maintainer has an active social media presence and has been profiled in Wired."
- ✅ "Wired measured the tool's cold start at 180 ms across 500 runs."
- ✅ "InfoQ quoted three teams that removed their retry wrappers after the 2.0 migration."

**Instead:** Use the fact the source establishes and cite it through the normal source
workflow. If the draft knows only that coverage exists, cut the claim or mark the missing
evidence for research. Citation correctness and link health remain accuracy checks; this
pattern judges the sentence's argumentative use of a source.


## 44. Agreement Openers

**What it is:** A reply spends its opening on assent before it says anything about
the post. For automated cues, see `skills/blog-writer/sweep.py` (`sweep_reply_shapes`,
`AGREEMENT_SENTENCE`, and `EARLY_AGREE`).

**Test:** Remove the opener. If the reply loses no stance the reader needs, lead
with the specific claim or evidence. A direct answer to a question or disagreement
with a particular claim can carry information. The match alone is not the verdict.

## 45. First-Person Conditional as a Selection Frame

**What it is:** The reply frames a point as the thing the author “I'd steal,”
“I'd underline,” or “I'd push,” often in “the part I'd…” or “the one I'd…”.
Changing the verb does not change the construction. For the automated cue, see
`skills/blog-writer/sweep.py` (`CONDITIONAL`).

**Test:** State the point and why it matters without the hypothetical selection.
Retain a real conditional if the condition and action carry the meaning. The same
surface cue also appears in unrelated forms such as “I'd already finished.”

## 46. Corrective Source Framing

**Evidence class:** Current source-derived indicator. The Wikipedia source dates it to
mid-2026 output, roughly from the July 2026 GPT-5.6 release, and calls it close to unheard
of before then. Its date is what makes it useful; the phrases themselves are ordinary.

**The tell:** The text adds a caution about how a source or claim should be read, without
a fact that motivates the caution. Three forms:

- **Treat as X rather than Y:** "should be treated as speculative rather than definitive",
  "described as a research system undergoing testing rather than a validated product". The
  "rather than" form of #1, aimed at how to read the evidence.
- **Does not establish:** "the available information does not by itself establish...",
  "this alone does not demonstrate...". The claim is withheld without saying what is missing.
- **Should be distinguished from:** "should not be confused with", "should be
  distinguished from". The source calls this the least reliable of the three.

**Test:** Delete the caution and ask what the reader loses. If the caution names a
specific gap the draft can support (a sample of five, a vendor's own benchmark, a survey of
people who chose to attend), keep it and make the gap the subject. An honest limitation
backed by a fact is the opposite of this pattern. If the caution only hedges the claim in
general, cut it or state what evidence would settle the claim. A disambiguation stays when
readers do confuse the two things and the draft says why.

**Instead:** Name the limit, then the claim.
- ❌ "These results should be treated as indicative rather than conclusive."
- ✅ "Five teams ran it for two weeks, so treat the 40% as a first reading."
- ❌ "The survey does not by itself establish that the policy causes confidence."
- ✅ "Everyone who answered had paid to attend the conference, so the gap is a
  correlation."

## 47. Wh-Clause Scaffolding

**Evidence class:** General developer-blog check, added from reader feedback on a draft
that had passed the full catalog (December 2026). Wikipedia does not name it. Density is
the signal; a single wh-clause is ordinary English.

**The tell:** One paragraph leans on several different wh-words to hold its sentences
together. It answers who, what, where, how and why in turn, as if replying to questions
the reader never asked, and chains its claims with "which" instead of stating them.

**Symptoms:**
- Pseudo-clefts: "What this changes is the review step." "How it fails matters more."
- Sentential "which": ", which means", ", which is why", ", which makes". The clause
  attaches to the whole previous statement, not to a noun.
- Embedded-question frames: "That's where", "That's how", "Here's why", "Who owns it
  decides", "You can tell how far".
- Explanatory asides hung on names: "the green lane, which approves changes by risk,",
  "at the conference, where attendees…". Each one is fine alone. Together they answer
  "what is that?" and "where?" before anyone asks.
- Several distinct wh-forms (what, how, why, where, who, which) across one paragraph's
  statements, or repeated sentential "which" clauses.

**Examples:**
- ❌ "That's where the agent earns its keep. What matters isn't the model but how the
  context gets assembled, which is why teams who skip this step stall." (Six forms in two
  sentences, plus #1.)
- ✅ "The agent earns its keep in context assembly. Teams that skip it stall because the
  model sees a stale schema and guesses."
- ❌ "The retry loop hid the failure, which meant nobody saw it, which is how it reached
  production."
- ✅ "The retry loop hid the failure. Nobody saw it until production."
- ❌ A short social reply that passed the full catalog and drew this exact feedback:
  "You can tell how far you've come because the bottleneck is now review and merge.
  Review queues more than doubled and merges in the biggest repos went from minutes to
  hours, so the green lane, which approves changes by risk, matters as much as the agent
  itself. Thank you both for bringing this talk to the conference, where attendees named
  it one of their favorite sessions." (how, which, where in three sentences; the last
  clause is also a #38 capstone.)
- ✅ "The bottleneck is review and merge now. Review queues more than doubled, and merges
  in the biggest repos went from minutes to hours. The green lane approves changes by
  risk, and it matters as much as the agent. Thank you both for bringing the talk to the
  conference."

**Why it's a tell:** Assistant-style answers are trained to cover the questions a reader
might ask, so they orient by interrogatives. A wh-word also lets the writer point at a
relationship (a cause, a place, a method) without naming it. A sentential "which" often
sits exactly where a stated cause belongs. That overlaps with #40 (vague connection) and
#43 (intent-only sentences).

**Counting cue:** `skills/blog-writer/sweep.py` reports the paragraphs that cross either
threshold (`WH_FORMS_MIN`, `SENTENTIAL_WHICH_MIN`). Questions are not counted. The review
is contextual: a relative "who" naming a person, a how-to post's "how", and a "which"
that picks between options can all stay.

**Test:** Restate each wh-clause subject-first. "What this changes is X" becomes
"This changes X". ", which is why Y" becomes a sentence that names the cause, or a
"because". If the restatement says the same thing more directly, use it. If the wh-form
carries meaning the restatement loses, such as a genuine question or a clause that
identifies who, keep it.

## 48. Invented Imperative Scenario

**Evidence class:** General developer-blog check, added from operator review of drafts that
had passed the full catalog and a clean final sweep (December 2026). A pass over about 350
short replies, plus blog and abstract drafts written with this skill, found it repeatedly.

**The tell:** Where the text needs evidence, it orders the reader into a made-up experiment
and predicts the outcome: "Put ten agents on one role that can delete production buckets
and any of the ten still can." It reads like a concrete example, but nothing in it
happened. The writer built the evidence on the spot instead of pointing at the source's
own case.

**Symptoms:**
- A sentence opens on a bare imperative ("Put", "Give", "Ask", "Add", "Point", "Run",
  "Hand", "Connect", "Leave"), then "and" plus a predicted outcome: "Give an agent the job
  of fixing failing checks, and the cheapest way to get CI green is skipping the test."
- The outcome clause often ends on a clipped-verb echo, the #38 variant.
- It survives translation as a second-person future: «Посадишь десять агентов на одну
  роль… и любой из десяти по-прежнему сможет».

**Structural variants:**
- The second-person future in English: "You put ten agents on one role, and…".
- The "Let's say…" or "Say you…" setup followed by a predicted result.

**Examples:**
- ❌ "Per-agent identity on its own doesn't narrow any agent's permissions, because the
  role still sets them. Put ten agents on one role that can delete production buckets and
  any of the ten still can; CloudTrail will just tell you which one did." (Passed the full
  catalog and a clean final sweep.)
- ✅ "Per-agent identity does not narrow permissions, because the role sets them. If ten
  agents share a role that can delete production buckets, each of them can delete those
  buckets. CloudTrail records which agent made the call."
- ❌ "Hand coding to agents and the pull requests pile up in review."
- ✅ "Review queues more than doubled after the team moved coding to agents." (The
  source's own number.)

**Why it's a tell:** A model without a real case at hand can still produce the shape of
one. The imperative performs concreteness, and the predicted outcome is the claim restated
as if it had been observed.

**Test:** Ask what happened in the source. If it describes a real case (an incident,
a number, a PR), use that case. If it does not, state the claim as a conditional with its
subject ("If ten agents share one role, each can delete the bucket") and let it stand as
a claim.

**Counting cue:** `skills/blog-writer/sweep.py` reports sentences that match the opening
shape (`SCENARIO_IMPERATIVE`). The review is contextual: a how-to step with an outcome is
literal instruction, and it stays.

**Carve-outs:** Real instructions to the reader ("Send me the deck and I'll review it"), and
how-to steps in a tutorial, where the reader is meant to run the command and see the
result.

## 49. Displaced Agent

**Evidence class:** General developer-blog check, added from operator review of a reply to
a program committee that had passed a claimed full catalog review and a clean sweep
(December 2026).

**The tell:** A thing takes the verb that belongs to the person who acts. The timeline
"gets" a timestamp, the metric "never sees" the wait, the change "needs" rework, the stage
"finishes" changes. The sentence reads as a description of a system and hides who does
the work, how, and with what consequence.

**Symptoms:**
- Allocation by "gets": "Each timeline gets a timestamp", "Every agent gets its own
  identity", "The platform team gets a dashboard, the developers get a CLI". Nobody hands
  anything over. In a series it also builds the parallel skeleton of #2 and #5.
- Perception or mental verbs on a thing: "lead time never sees the time before the first
  commit", "the pipeline knows", "the model wants".
- Possession and need on a thing: "the stage that has the longest wait", "the changes
  need more rework", "the changes the stage finishes a week". These are ordinary English
  in many places; the test decides.
- Russian: «каждая задача получает», «метрика не видит».

**Examples:**
- ❌ "Back at work, attendees take the last twenty or so changes their team shipped and
  rebuild each one's timeline from the ticket, the pull request and the deploy log. Each
  timeline gets a timestamp for the request, the first commit, the opened pull request,
  the merge and the production deploy. DORA's lead time starts at the commit, so it never
  sees the time between the request and the first commit." (Passed a claimed full catalog
  review and a clean sweep. The reviewer matched only #13's symptom words.)
- ✅ "Back at work, attendees take the last twenty or so changes their team shipped and,
  from the ticket, the pull request and the deploy log, write down when each was
  requested, first committed, opened as a pull request, merged and deployed. DORA's lead
  time starts at the commit, so it does not measure the time between the request and the
  first commit."

**Why it's a tell:** Moving the verb onto the thing lets the writer describe a process
without deciding who runs it. The sentence sounds like a design and skips the part a
reader would act on.

**Test:** For each verb, ask who does it. If a person or team does it and the reader
needs to know that, make them the subject with their own verb ("they record", "the team
finishes", "someone reworks"). If a thing really does it (a metric measures, a cache
stores), use the verb for what it does: measure, not see. Keep the original when the
thing's verb is the literal mechanism ("the build needs Go 1.27").

**Counting cue:** `skills/blog-writer/sweep.py` reports the shapes it can enumerate
(`DISPLACED_AGENT`): "gets" allocations, a perceiving "it", and «каждый … получает». A
noun subject that sees, knows or wants ("lead time never sees", «метрика не видит»), and
the possession and need forms, are left to the review, because the script cannot tell a
thing from a person.

---

## 50. Performed Accuracy

**Evidence class:** General check, added from operator review of about 42,000 words of
assistant-written audio-tour narration in English and Russian (December 2026). Models
trained hard against invented facts announce that training on the page.

**The tell:** The text narrates its own care about facts instead of giving them, or
reports uncertainty where an approximation belongs. A sentence about the writer's
scruples, or about what the sources fail to agree on, stands where "about seventy
metres" or "in the late 1960s" would do.

**Symptoms:**
- Performed scruple: "I want to be careful here", "I'd like to be more precise about that
  year, and I can't", "I'll flag it as a story", "One honest note about dating", "An
  important caveat first", "I'd rather have a hole in the story than fill it in", "Where
  the sources disagree, I'll tell you they disagree, rather than pick whichever version
  sounds tidier". Russian: «не буду притворяться, что знаю», «важная оговорка», «не буду
  выдумывать».
- Uncertainty report instead of an approximation: "though sources argue about the exact
  figure", "the exact story of how this head ended up here is not documented", "its
  maker, date and original place of carving are uncertain", "estimates vary widely".
  Russian: «год точно не установлен», «источники расходятся», «реконструкция, а не
  установленный факт».
- Density gives it away: one hedge is care; a hedge in every second paragraph turns the
  text into a report on its own reliability.

**Examples:**
- ❌ "I'd like to be more precise about that year, and I can't. One history says 1965.
  Another says 1967, with a four-lane bridge opening in the December. The archive says
  1967. So: late sixties, and I'd rather say that than give you a date I'd have to
  retract."
- ✅ "The concrete bridge opened in the late 1960s."
- ❌ "About seventy metres, though sources argue about the exact figure."
- ✅ "About seventy metres."
- ❌ "Population estimates vary widely, and the famous figure of around a million should
  be treated as an estimate rather than a census. What is not in doubt is the scale."
  (Also #46.)
- ✅ "Perhaps a million people lived here, which made it one of the region's great
  capitals."
- ❌ "What it originally sold, I can't tell you, because the record doesn't say, and I'd
  rather have a hole in the story than fill it in."
- ✅ (Delete it. The reader loses nothing.)

**Why it's a tell:** A model trained not to invent facts makes the training visible. The
hedge proves the writer's caution to the reader and spends the reader's attention on the
writer instead of the subject. #41 covers a hedge standing in for a missing fact, and #46
a caution about how to read a source; this pattern is the writer's own carefulness as
content, and the uncertainty report that replaces a usable approximation.

**Test:** Delete every sentence or clause about the writer's care, method or honesty. If no
fact goes with it, it stays deleted. For each uncertainty report, ask whether "about X",
"around X" or "in the late X" says what the reader needs; if so, write that. Keep a
disagreement only when the reader needs both versions, because the difference changes the
conclusion or the reader will meet the other figure on a sign or a page; then give both,
plainly ("you will see 1987 and 1989"), without commentary on the writer's care. A
correction the reader needs ("Thai sources call it khua lek, not the Black Bridge") stays.

**Counting cue:** `skills/blog-writer/sweep.py` reports sentences carrying the phrases
(`PERFORMED_ACCURACY`). The review is contextual: a plain approximation is never a hit,
and a needed disagreement or correction stays.

---

## 51. Handling Instructions

**Evidence class:** General check, added from the same audio-tour corpus as #50, where
it appears in every trip in English and Russian.

**The tell:** The text tells the reader what to do with an idea (hold it, carry it, sit
with it, keep it in mind) or how to be present (take a moment, put the phone away),
instead of giving the idea the weight that would make the reader hold it.

**Symptoms:**
- Cognitive handling: "Hold onto that.", "That is worth sitting with.", "Which is worth
  holding lightly rather than piously.", "So the question to carry down the street
  is…", "Think about that ratio for a moment.", "Think about what that means
  commercially.", "That's the fact I'd like you to keep for the end of the walk.",
  «Держите в голове 1789 год.»,
  «Полезно держать в голове обе вещи одновременно».
- Presence sermons: "Look out. Take a moment before anything else.", "Put the phone down
  for thirty seconds. The scale works better without a screen.", «Постойте здесь молча
  минуту. Это тот случай, когда объяснение мешает.»
- In written posts the same move reads "Let that sink in.", "Sit with that for a
  second.", "Keep this in mind as we go."

**Examples:**
- ❌ "Eighty percent of the island's tin went through three families. That is worth
  sitting with."
- ✅ "Eighty percent of the island's tin went through three families, which is why the
  clan halls on this street are bigger than the governor's house."
- ❌ "Put the phone down for thirty seconds. The scale works better without a screen."
- ✅ "Find the freestanding rock to your left. That is Ko Tapu, and the boat you came on
  would fit under its overhang twice."

**Why it's a tell:** It is the imperative cousin of "it's worth noting" (#10). The text
asserts that a fact deserves weight and hands the weighing to the reader. A guide or a
writer makes a fact stick by its consequence; the model adds a stage direction, and the
mindfulness register (be present, no screens) arrives whether or not the place calls for
it.

**Test:** Does the instruction name a concrete task (picture the plaster back, count the
heads, find the rock on the left)? If yes, keep it. If it only says hold, carry, keep, sit
with or take a moment, delete it; if the fact then seems weightless, add the consequence
that makes it matter. A safety instruction ("don't read anything on the bridge") stays.

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases
(`HANDLING_INSTRUCTION`). The review is contextual: a concrete look-or-imagine task can
match ("Take a moment to picture the plaster back") and is kept after review.

---

## 52. Essence Claims

**Evidence class:** General check, from the same corpus as #50 and #51.

**The tell:** One detail or fact is declared to be the whole point, the entire idea, or a
whole place or era in miniature, instead of the text showing what the detail explains.

**Symptoms:**
- "That combination is the whole nineteenth century in one view.", "That is Phuket in
  one observation.", «Иллюзия изобилия, поддерживаемая вручную, — это Версаль в одной
  детали.»
- "Phra That means relic, and that's the entire point of the place.", "the speed is the
  whole point.", "That is the entire idea."
- "This is the reason for everything you have seen in the last two days.", "everything
  else today is downstream of it", «Вот эти двести-триста метров открытого песка и есть
  вся суть дня.», «Вот это сопоставление и есть весь смысл этого эпизода.»

**Examples:**
- ❌ "Iron columns, Chinese tiles and a Portuguese arch on one shopfront. That combination
  is the whole nineteenth century in one view."
- ✅ "Iron columns from Glasgow, tiles from Fujian and an arch copied from Melaka: the
  tin money bought from everywhere the ships went."
- ❌ "Вот это сопоставление и есть весь смысл этого эпизода."
- ✅ (Delete it. The comparison was in the previous paragraph.)

**Why it's a tell:** The claim promotes a detail to a thesis without the argument that
would make it one. It is #31's incomplete assertion with a specific subject, and #28's
labelled device ("That's the scale.") turned from naming the device to naming the
essence. A human writer who believes the detail explains the rest says how.

**Test:** Does the text show that this detail explains the rest? If yes, say what it
explains and delete the essence label. If the claim adds nothing beyond "this matters",
delete it.

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases (`ESSENCE_CLAIM`). The
review is contextual.

---

## 53. Intent Stamps

**Evidence class:** General check, from the same audio-tour corpus as #50, where it
recurs about once every five episodes across all three trips.

**The tell:** A short sentence declares a feature deliberate, intentional or "not an
accident" without naming who decided it or what shows the decision.

**Symptoms:**
- "That's deliberate.", "This is deliberately modern.", "That is deliberate and you have
  earned it.", "it is front-loaded on purpose".
- "That isn't an accident of terrain.", "This is not an accident of layout."
- Negated chance: "It is not a random name.", "This market was not improvised.", "It is
  no coincidence that…", «Композиция у Дега не случайна.»
- Russian: «Это специально.», «Мане делал это намеренно.», «Сезанн делал это
  сознательно.», «Это оптический приём, применённый сознательно.»

**Examples:**
- ❌ "What you are looking at is deliberately unfinished." (The same episode says the
  restorers repaired the base and the stairways, and then stopped.)
- ✅ "The Fine Arts Department repaired the base and the stairways in the 1990s and left
  the upper tiers as ruins."
- ❌ "That isn't an accident of terrain."
- ✅ "The founders put the temple on the only rise the river never flooded."

**Why it's a tell:** The model settles "why is it like this?" by imputing design, and the
stamp works as a cadence beat after a description. It reads as insight and claims more
than the evidence: an intent needs someone who intended it.

**Test:** Whose intent, and what shows it (a record, a quote, a rule)? With evidence, name
the decider and the evidence. Without it, cut the stamp, or say "probably" and why.

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases (`INTENT_STAMP`). The
review is contextual: "a deliberate choice" with its decider named stays, and the
narrator's own choice ("I am deliberately leaving…", «Я сознательно оставил…») is not
reported.

---

## 54. Disclaimed Judgment

**Evidence class:** General check, from the same corpus as #50, in all three trips.

**The tell:** The text builds a pointed contrast and then announces that no judgment is
being made, or grants that both sides are partly right.

**Symptoms:**
- "I'm not going to make that into a lesson. Both things are real, they're four metres
  apart, and you can stand between them."
- "That isn't a complaint about the arch.", "That's not a scandal."
- "Whether they succeed is a fair question and you are allowed to have an opinion.",
  "Whether that counts as preservation or as scenery is a fair argument, and both answers
  are partly right."
- Russian: «Никакого суждения тут нет. Просто стоит один раз это заметить.»

**Examples:**
- ❌ "The influencer queue is on one side of the road, and the rattan weavers who supplied
  the old trade are on the other. I'm not going to make that into a lesson."
- ✅ "The influencer queue is on one side of the road, and the rattan weavers who supplied
  the old trade are on the other." (The juxtaposition stands.)

**Why it's a tell:** It is trained balance. A human writer either makes the point or lets
the juxtaposition stand silently; the model does both, building the contrast and then
disowning the conclusion it built. #10 covers hedging the reader's feelings ("To be
fair"); this is disowning the writer's own argument.

**Test:** Delete the disclaimer. If the juxtaposition still stands, it stays deleted. If
the text does hold a view, state it.

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases
(`DISCLAIMED_JUDGMENT`). The review is contextual.

---

## 55. Production Residue

**Evidence class:** General check, from the same corpus as #50, where a fact-check pass
rewrote claims and left the trace in the text.

**The tell:** The text corrects a phrasing the reader never heard (an earlier draft, the
brief, a popular line the text has not quoted), or names its own production inputs and
obligations.

**Symptoms:**
- A rejected draft line in quotation marks: «Финальная фраза «Парижу понравилось» была бы
  красивой, но неверной.», «Но фраза «её никогда не мыли» слишком красива…», «Но формула
  «детская травма породила Версаль» слишком простая.»
- The brief or route: "The brief I was given asked a good question about this", "the one
  the brief put well", «в маршруте не зафиксирован конкретный мемориал».
- Self-obligations: "this episode should not turn a booking assumption into a fact".
- An unquoted correction of a popular version: «Важно не преувеличивать: Осман не
  «перестроил почти весь Париж»», «сводить всю перестройку к борьбе с восстаниями
  неправильно», «И ещё одна поправка к популярной истории», "Do not try to assign all of
  that damage to one event", "a slightly misleading name". A whole section can be built
  from these, each fact arriving as the denial of a myth.
- Sibling contradiction: one section corrects a claim another section still makes.

**Examples:**
- ❌ «Финальная фраза «Парижу понравилось» была бы красивой, но неверной. Парижане
  освистали премьеру.»
- ✅ «Парижане освистали премьеру.»
- ❌ "The brief I was given asked a good question about this, and I'll pass it on: why is
  the gate younger than the wall?"
- ✅ "The gate is younger than the wall."

**Why it's a tell:** The revision history leaks into the artifact. A correction is useful
only to a reader who holds the corrected claim; one nobody asserted spends the reader's
attention on the drafting. Unlike #50 it is not about uncertainty: the fact is known, and
the text narrates how it got there.

**Test:** Has the reader met this claim anywhere, in this text or in what they will
plainly have read? If not, drop the correction and state the fact. Remove every mention of
the brief, route, draft or the text's own obligations unless it changes what the reader
does. Booking and production state belong to #57.

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases
(`PRODUCTION_RESIDUE`). The review is contextual; sibling contradictions are a
whole-artifact read the sweep lists as a judgment.

---

## 56. Category-Swap Reveals

**Evidence class:** General check, from the same corpus as #50, where nearly every site
gets one.

**The tell:** A concrete object is re-identified as belonging to another domain (a map, a
sample card, a supply chain, a stage, an instrument of government), stated as a plain
copula, and used as the section's payoff.

**Symptoms:**
- "A temple roof was a navigation mark.", "Which makes the trim a sample card.", "So what
  you're looking at is a supply chain with a shelf life of a few hours."
- "You are looking at a scale model of the cosmos, built in brick.", "It sold the future
  in instalments."
- Russian: «Это инструмент управления страной, построенный в форме дворца.», «Лестница —
  сцена. Балконы вокруг — зрительный зал.»
- The same reveal reused for the same fact in two sections ("A library that could not
  burn").

**Examples:**
- ❌ "The carved front shows every joint the workshop could cut. Which makes the trim a
  sample card."
- ✅ "The carved front shows every joint the workshop could cut, so a customer could
  order from the façade."

**Why it's a tell:** One memorable reframe per piece is craft. A reframe at every stop is a
template, and the payoff is the metaphor, not the fact. The bare copula has no negated
half, so #1 misses it; it is specific, so #31 misses it; and it is often mid-section, so
#38 misses it.

**Test (literal):** State the function literally ("the façade showed customers the
joinery"). If the literal version loses nothing, use it. Keep at most one reframe per
piece, the one the literal version cannot replace.

**Counting cue:** No sweep. The shape is a copula, which no phrase list separates from
ordinary definition; the review applies the literal test.

---

## 57. Status Reports

**Evidence class:** General check, from the same corpus as #50, where every day overview
recited which parts of the trip were booked, paid and confirmed.

**The tell:** The text reports the state of arrangements or of its own production
(booked, confirmed, paid, requested, checked, true at the time of writing) to a reader who
needs only what to do.

**Symptoms:**
- Arrangement state: "A van collects you at nine — booked and confirmed — for the run to
  the airport.", "Four nights, a two-bedroom pool villa, paid in full.", "That appointment
  is requested but not yet confirmed, so hold it as a plan rather than a promise.",
  «Жёсткая точка — Орсе: вход в три часа дня, билеты уже куплены.»
- Production time: "When this was written, tonight's sleeper had not yet been booked.",
  "As of this recording that train is not booked.", "If you are hearing this on the way to
  the station, the plan survived."

**Examples:**
- ❌ "A van collects you at nine — booked and confirmed — for the run to the airport. The
  transfer is confirmed and paid per vehicle."
- ✅ "A van collects you at nine for the airport. The driver waits thirty minutes, and
  there is nothing to pay."
- ❌ "As of this recording that train is not booked."
- ✅ "Check the ticket for your carriage number before you reach the platform."

**Why it's a tell:** The status is the producer's checklist read aloud. The reader cannot
act on "confirmed", and a note about the time of writing describes the artifact's
pipeline, not the reader's day: by the time it is read, the reader knows more than the
text did. The same fact-check pass that produces #50 produces this: each claim arrives
with its verification label.

**Test:** Does the status change what the reader does? Keep an action the status implies
("Tickets are sold at the door", «забронируйте сегодня вечером», "there is nothing to
pay"), written as that action. Cut a label that changes nothing. A state that is
unresolved at the time of writing is a fact for the producer to settle before delivery;
the text gives the reader what to check or whom to ask, not the history of the gap. A
date or version that limits whether a claim about the subject is true stays ("As of
version 8.4, the plugin does not support the configuration cache").

**Counting cue:** `skills/blog-writer/sweep.py` reports the phrases (`STATUS_REPORT`).
The review is contextual: in a post about payments or bookings these words are the
subject.
