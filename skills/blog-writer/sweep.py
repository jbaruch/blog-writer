#!/usr/bin/env python3
"""Run the counting sweeps of the Pass 1 anti-pattern check over a draft.

`references/process.md` Phase 3 Pass 1 splits the anti-pattern check into two
kinds of work. This script owns one of them.

    Counting  the match falls out of an arithmetic result and no reading is
              involved: word counts per sentence, occurrences per section,
              character presence, runs and windows. A model approximates these
              silently and reports clean; a script does not. That is this file.

    Judging   the string match is trivial and the call is the work: the delete
              test applied to a clause the script did not match (#28, #30),
              the delete test (#10, #35), the interchangeability test (#36), the usage
              qualifiers on the #12 watchlist ("key" as adjective, "navigate"
              abstract, "rich" figurative), whether two noun phrases denote one
              concept (#17), whether two numbers make the same point (#32),
              whether a "rather than" joins two candidates for the same slot
              (#1). No regex decides any of those. They stay with the agent.

The result lists the numbered counting sweeps and supplemental checks that ran,
including their language scope. The numbered total is counted from
`references/ai-anti-patterns.md` rather than restated here.
Every result carries its coverage, including a result with no findings: silence
about coverage is what lets a passing script displace the contextual read it
never performed.

Usage:
    sweep.py [--mode draft|final] [--log PATH] [--history PATH] [--sentence-cap N]
             <draft.md>

Input:
    --mode  `draft` permits supported asset placeholders and VERIFY comments;
            `final` reports them as finalization blockers. Defaults to `draft`.
    --log   the review log written while reading the draft (format in
            `references/sweep-review.md`). Required for a final run to report
            readiness; checked whenever it is given.
    --history  UTF-8 file or flat directory of earlier pieces to check for overlap.
    --sentence-cap  caller's positive maximum for prose sentences (including quotes).
    draft   path to the draft. Markdown is parsed, not treated as flat text —
            see "What is excluded" in parse().

Output (stdout):
    A single JSON object (`script-delegation` Script Requirements):
      {"ok": true, "path": "<file>", "hits": [ ... ],
       "candidates": {"assistant_chatter": [ ... ]},
       "observations": { ... }, "coverage": { ... }}

    Each hit carries {"pattern", "label", "line", "detail", "context",
    "verify_context", "token", "review"}. `line` is the 1-indexed source line. `token`
    is the exact matched text for deterministic residue and finalization hits;
    aggregate counting hits use null. `review` is `contextual` for stylistic
    candidates and `required` for corrections that cannot be waived as voice.
    See CONTEXTUAL_PATTERNS for classification. The script never decides that
    a contextual hit may stay; the skill records that editorial disposition.

    Each assistant-chatter candidate carries {"pattern", "label", "line",
    "detail", "context", "token", "test"}. These ambiguous phrases require
    contextual review and do not affect the exit code.

    `observations.em_dashes` carries paired-aside locations and per-section
    counts, plus spacing counts (`spaced`, `closed`, `mixed`, `boundary`).
    They require the identity/genre judgment in patterns #7 and #8 and
    never affect the exit code on their own.

    `coverage` carries {"ran", "supplemental_checks", "not_run_judgment",
    "patterns_examined", "patterns_total", "note"}. It is present on every run,
    including a run with no hits, because an empty `hits` reads as "the check
    passed" when it means "the counting half passed".

    `review_log` carries {"state", "problems"}. `state` is `not supplied`,
    `full`, `targeted`, `open` (complete, with confirmed defects left in place)
    or `incomplete`; `problems` lists what the log is missing:
    a catalog pattern with no entry, a quote that is not in the draft, a hit with
    no disposition.

Exit codes:
    0  swept, no hits in the counting sweeps. NOT "the draft is clean" — most
       of the patterns were not examined by this script, and `.coverage.note`
       says how many.
    1  swept, at least one hit. Raw matches remain visible even when the skill
       justifies retaining a contextual stylistic hit. Consult each hit's review
       field; exit 1 alone is not an editorial rejection.
    2  tool or usage error (no path given, file unreadable, not valid UTF-8,
       or references/ai-anti-patterns.md missing so the coverage total cannot
       be counted).
    3  final mode without a complete review log, or any mode with a log that
       has problems or records open findings. The full result is still printed. The artifact is not
       ready: the sweep is not the review.

Re-run after each completed editing pass. Both misses that motivated this script were
regressions introduced by edits made after a check had already reported clean.

The thresholds below are this script's decision contract per
`jbaruch/coding-policy: script-as-black-box` — skill prose points here rather
than restating them.
"""

import argparse
import json
import re
import stat
import sys
from collections import defaultdict
from pathlib import Path

# --- Decision contract -------------------------------------------------------
# Phrase lists grow on evidence only: add a branch when its phrasing occurs in at
# least two pieces outside the corpus it was written from. A phrasing seen once
# goes into the catalog's Symptoms, where the pattern's test reads it.
# Each constant is the literal figure `references/process.md` Pass 1 names for
# its sweep. Changing one changes the check; they are not tuning knobs.

# #3/#4 — "every sentence under six words ... whether 3+ appear consecutively"
# These counts need an editorial disposition even with accurate segmentation.
# Everything else requires correction; adding a new sweep defaults to required.
CONTEXTUAL_PATTERNS = frozenset(
    {
        "#3/#4",
        "#14",
        "#28/#30",
        "#31",
        "#38",
        "#44",
        "#45",
        "#47",
        "#48",
        "#49",
        "#50",
        "#51",
        "#52",
        "#53",
        "#54",
        "#55",
        "#57",
        "HISTORY:OVERLAP",
    }
)

AGREEMENT_SENTENCE = re.compile(
    r"(?:agreed|fair|right|true|exactly|yes|согласен|согласна|верно|точно|да)"
    r"[.!?…]*",
    re.IGNORECASE,
)
EARLY_AGREE = re.compile(r"\b(?:agree|согласен|согласна)\b", re.IGNORECASE)
EARLY_AGREEMENT_CHARS = 40
# This is a construction cue, not a part-of-speech classifier. The review
# distinguishes a conditional verb from, for example, "I'd rather".
CONDITIONAL = re.compile(r"\b(?:i['’]d|я\s+бы)\s+[^\W\d_]+", re.IGNORECASE)
HISTORY_MIN_WORDS = 6
HISTORY_WORD = re.compile(r"[^\W_]+(?:['’][^\W_]+)*")

FRAGMENT_MAX_WORDS = 6
FRAGMENT_RUN = 3

# #14 — "any run of 3+ consecutive sentences within 5 words of each other"
BURSTINESS_RUN = 3
BURSTINESS_SPREAD = 5

# #47 — wh-clause scaffolding. Density is the signal: one wh-clause is ordinary
# English, a paragraph that reaches for three different ones is the tell. Only
# statements count; a real question is allowed its interrogative. "when" is left
# out because its temporal sense dominates technical prose.
WH_FORM = re.compile(r"\b(what|how|why|where|who|which)\b", re.IGNORECASE)
WH_FORMS_MIN = 3
# A "which" that attaches to the whole previous clause rather than to a noun:
# ", which means", ", which is why". The verb list keeps "the agent, which had
# failed twice" (a noun-attached aside) out of the count.
SENTENTIAL_WHICH = re.compile(
    r",\s+which\s+(?:is|was|means|meant|makes|made|leaves|left|explains"
    r"|gives|gave|turns|brings|tells|says|matters|puts|lets)\b",
    re.IGNORECASE,
)
SENTENTIAL_WHICH_MIN = 2
QUESTION_END = re.compile(r"\?[\"'”’»)\]]*\s*$")

# #48 — invented imperative scenario: a sentence that opens on a bare imperative
# (or a Russian second-person future) and goes on to predict an outcome, "Put ten
# agents on one role and any of the ten still can". A how-to instruction with no
# outcome clause ("Run the tests and check the log") does not match; one with an
# outcome does, which is why the review is contextual.
SCENARIO_IMPERATIVE = re.compile(
    r"^[\s\"'“‘«(*_]*(?:"
    r"(?:put|give|ask|add|point|run|hand|connect|leave)\b[^.!?]*?,?\s+and\s+"
    r"(?:it|they|the|any|every|each|nobody|no\s+one|you|your|someone|that|this)\b"
    r"|(?:посадишь|поставишь|поставь|дашь|дай|дайте|добавь|добавьте|добавишь"
    r"|попроси|попросишь|запусти|запустишь|подключи|подключишь|оставь|оставишь)"
    r"\b[^.!?]*?,?\s+и\s+[^\W\d_]"
    r")",
    re.IGNORECASE,
)

# #49 — displaced agent: a thing takes the verb that belongs to the person who
# acts. Two enumerable shapes: an allocation by "gets" ("Each timeline gets a
# timestamp", "all developers get a CLI"), and a perception or mental verb on
# "it" ("so it never sees the time"). A noun subject that sees or knows ("the
# metric knows") is left to the review: the script cannot tell a metric from a
# reviewer. "has", "needs" and "finishes" carry the same move but are too common
# in ordinary technical English to count, so they stay with the review too. In the allocation
# shape the object must open with a determiner, which keeps the passive "gets
# merged" and idioms like "gets worse" out, and a purpose clause ("the CLI to
# get a token") is not an allocation. The perceiving "it" must open its clause,
# so "the team that runs it decides" is not read as "it decides".
_PERCEIVE = (
    r"(?:sees|knows|notices|wants|decides|understands|cares|remembers|forgets"
    r"|(?:doesn['’]t|does\s+not|can['’]t|cannot|won['’]t|will\s+not)\s+"
    r"(?:see|know|notice|want|decide|understand|care|remember|forget))"
)
DISPLACED_AGENT = re.compile(
    r"\b(?:(?:each|every|the|your|our|its|this|that)\s+(?:(?!(?:to|i|you|we|they|he|she|and|or|then|can|will|would|could|should|may|might|must)\s)[\w-]+\s+){0,2}gets"
    r"|(?:all|both|most|many|the)\s+(?:(?!(?:to|i|you|we|they|he|she|and|or|then|can|will|would|could|should|may|might|must)\s)[\w-]+\s+){0,2}get)"
    r"\s+(?!a\s+(?:lot|bit|little)\s+(?:more|less|worse|better|cleaner|clearer|quicker|messier|nicer|smoother|tighter|faster|slower|harder|easier|longer|shorter|higher|lower|bigger|smaller|larger|cheaper|safer|simpler|louder|quieter|older|newer|closer|later|earlier|stronger|weaker)\b)(?:a|an|its|their|one|two|three|own|the|his|her)\b"
    r"|(?:^|[,;:—(]\s*|\b(?:so|and|but|because|since|then|when|if|while|that)\s+)"
    r"it\s+(?:(?:never|still|already|just|only|also|always|rarely)\s+)?"
    + _PERCEIVE
    + r"\b"
    r"|\bкажд\w*\s+(?!раз\b)(?:[^\W\d_]+\s+){0,2}получа(?:ет|ют)\b",
    re.IGNORECASE,
)

# #50 — performed accuracy: the text narrates its own care about facts ("I want
# to be careful here", "I'd like to be more precise and I can't", "I'll flag it
# as a story") or reports uncertainty where an approximation belongs ("sources
# argue about the exact figure", "the date is not documented"). "Treat it as X
# rather than Y" belongs to #46, which stays a judgment. Each phrase is
# ordinary on its own; the review decides whether the sentence carries a fact the
# reader needs.
PERFORMED_ACCURACY = re.compile(
    r"\bI(?:['’]m going to|\s+want to|\s+need to|\s+have to)?\s+be careful\b"
    r"|\bI(?:['’]d|\s+would)\s+like to be more (?:precise|exact|specific)\b"
    r"|\brather than (?:guess|invent|make (?:it|something|one) up|fill (?:it|them) in"
    r"|pick whichever)\b"
    r"|\bI(?:['’]d|\s+would)\s+rather\b[^.!?]*?\bthan\s+(?:guess|invent|speculate"
    r"|fill (?:it|them) in|make (?:it|something|one) up|give you a (?:date|number|figure))"
    r"|\bthe (?:record|records|sources?|archive) (?:doesn['’]t|does not|don['’]t|do not) say\b"
    r"|\b(?:won['’]t|will not|don['’]t|do not|not going to)\s+(?:guess|invent|speculate"
    r"|make (?:it|that|this|anything|something) up)\b"
    r"|\bI(?:['’]ll|\s+will|['’]m|\s+am)\s+flag(?:ging)? (?:it|this|that)\b"
    r"|\b(?:one|an?)\s+(?:honest|important)\s+(?:note|caveat|caution)\b"
    r"|\b(?:sources|accounts|records|estimates|figures)\s+(?:\w+\s+){0,3}?"
    r"(?:disagree|differ|vary|conflict|argue)\b"
    r"|\bthe exact (?:date|year|figure|number|count|age|story|origin|height|length)\b"
    r"|\b(?:is|are|was|were|remains?)\s+(?:not\s+(?:documented|recorded|known|certain"
    r"|settled|confirmed|verified)|uncertain|unclear|disputed|contested|debated|unverified)\b"
    r"|\bне\s+(?:буду|стану)\s+(?:выдумывать|гадать|придумывать|фантазировать"
    r"|притворяться)"
    r"|\bисточники\s+(?:[^\W\d_]+\s+)?(?:расходятся|спорят|противоречат)"
    r"|\b(?:оценки|данные|свидетельства)\s+(?:[^\W\d_]+\s+)?(?:расходятся|разнятся)"
    r"|\bточно\s+не\s+(?:установлен|известн|задокументирован)[^\W\d_]*"
    r"|\bне\s+установленн[^\W\d_]*\s+факт"
    r"|\b(?:дата|год|авторство|происхождение|автор)\s+(?:[^\W\d_]+\s+)?не\s+"
    r"(?:установлен|задокументирован|зафиксирован|известен)[^\W\d_]*"
    r"|\bнигде\s+не\s+(?:задокументирован|зафиксирован)[^\W\d_]*"
    r"|\bоговор(?:юсь|ка)\b",
    re.IGNORECASE,
)

_CLAUSE_OPENER = re.compile(
    r"^(?:[,;:—(]\s*|(?:so|and|but|because|since|then|when|if|while|that)\s+)",
    re.IGNORECASE,
)

# #38 — clipped-verb echo: a statement ends on an auxiliary or modal whose main
# verb is elided, echoing an earlier one ("…and any of the ten still can",
# "…but quality won't"). Counted when the sentence turns on "but", "and" or ";",
# or closes its paragraph. A comparative ("than humans do", "the way the old one
# did"), a condition ("if you can") and "did what roots do" are
# ordinary English and are not counted.
_AUX = (
    r"(?:can|can['’]t|cannot|could|couldn['’]t|will|won['’]t|would|wouldn['’]t"
    r"|shall|should|shouldn['’]t|must|do|don['’]t|does|doesn['’]t|did|didn['’]t"
    r"|is|isn['’]t|are|aren['’]t|was|wasn['’]t|were|weren['’]t"
    r"|has|hasn['’]t|have|haven['’]t|had|hadn['’]t)"
)
ECHO_ENDING = re.compile(
    r"\b(?:(?:still|just|already|never|always|too|also)\s+)?"
    + _AUX
    + r"[\"'”’»)\]]*[.!…]*[\"'”’»)\]]*\s*$",
    re.IGNORECASE,
)
ECHO_TURN = re.compile(r"\b(?:but|and)\b|;", re.IGNORECASE)
ECHO_COMPARATIVE = re.compile(
    r"\b(?:than|as|the way)\s+(?:\S+\s+){0,4}" + _AUX + r"\W*$"
    # A condition or an object wh-clause ends on its own verb ("if the build
    # does", "is what we did"). Neither crosses a comma ("if anything,
    # doesn't"). A what-clause is exempt only after a verb that takes it as an
    # object; elsewhere it is the subject of an echo ("so what we shipped
    # wasn't").
    r"|\bif\s+(?!anything\b)(?:[^\s,]+\s+){1,2}" + _AUX + r"\W*$"
    r"|\b(?:is|was|are|were|be|been|do|does|did|know|knows|knew|see|sees|saw"
    r"|say|says|said|mean|means|meant|show|shows|showed|tell|tells|told"
    r"|explain|explains|explained|want|wants|wanted)"
    r"\s+what\s+(?:[^\s,]+\s+){1,2}" + _AUX + r"\W*$",
    re.IGNORECASE,
)

# #28/#30 — the countable half of "labelling the device" and "telegraphing".
# Both patterns share one test: delete the clause and re-read the sentence that
# follows. If it is unchanged, the clause announced rather than said. The test
# itself needs a reading, but two of its shapes are enumerable, and those two
# are where a self-reviewing author is weakest — a clause written for effect is
# read back as intent, not as a candidate.
#
# Shape one: a clause that points forward with a pronoun and a light verb, then
# hands over to a colon ("and they all have names:", "it comes down to this:").
# The subject must be cataphoric. "Context is an engineering problem:" names its
# own subject and is not matched.
ANNOUNCEMENT_CATAPHORIC = re.compile(
    r"^(?:and\s+|but\s+|so\s+)?"
    r"(?:they|these|those|it|this|there)\s+"
    r"(?:all\s+|both\s+)?"
    r"(?:have|has|had|is|are|was|were|comes?\s+down\s+to|boils?\s+down\s+to"
    r"|looks?\s+like|goes?\s+like|works?\s+like)\b",
    re.IGNORECASE,
)
ANNOUNCEMENT_CLAUSE_MAX_WORDS = 8

# Shape two: the fixed openers `ai-anti-patterns.md` lists under #28 and #30.
# Contextual, never required: a personal identity may declare one of these as a
# spoken connector, and the disposition is the skill's to record.
ANNOUNCEMENT_PHRASES = [
    (
        "telegraph",
        re.compile(
            r"\bhere(?:\'s| is) (?:the thing|what I mean|the kicker|the shape)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "telegraph",
        re.compile(
            r"\bhere(?:\'s| is) where it gets (?:interesting|tricky)\b", re.IGNORECASE
        ),
    ),
    (
        "telegraph",
        re.compile(r"\bthis is where (?:things get|it gets)\b", re.IGNORECASE),
    ),
    (
        "telegraph",
        re.compile(
            r"\bthe important thing to (?:understand|remember|note) is\b", re.IGNORECASE
        ),
    ),
    ("telegraph", re.compile(r"\bthe part that really matters\b", re.IGNORECASE)),
    (
        "telegraph",
        re.compile(
            r"\bis the interesting one\b|\bwhat (?:really )?matters(?: \w+)? is\b"
            r"|\bглавное\s+здесь\b"
            r"|^[*_«\"“\s]*теперь\s*(?:[—–-]\s*)?(?:почему|про\s+то|о\s+том)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "spoken header",
        re.compile(
            r"^[*_\s]*(?:(?:a few |some )?practical notes|практические заметки)"
            r"[*_\s]*[.:]?[*_\s]*$",
            re.IGNORECASE,
        ),
    ),
    (
        "telegraph",
        re.compile(r"\bwhat(?:\'s| is) worth paying attention to\b", re.IGNORECASE),
    ),
    (
        "telegraph",
        re.compile(
            r"\bthe (?:important (?:part|bit)|interesting (?:part|thing|bit)"
            r"|important thing(?! to (?:understand|remember|note) is\b))\b",
            re.IGNORECASE,
        ),
    ),
    (
        "telegraph",
        re.compile(
            r"\b(?:one|the) (?:one )?(?:thing|idea|thought|thread|frame)"
            r" (?:worth (?:knowing|understanding|remembering)|you need|to (?:carry|keep|hold))\b",
            re.IGNORECASE,
        ),
    ),
    (
        "telegraph",
        re.compile(
            r"\bтеперь\s+(?:самое\s+)?главное\b"
            r"|\bодна\s+(?:мысль|идея|вещь|установка)\s*,\s*(?:с\s+которой|которая|которую)",
            re.IGNORECASE,
        ),
    ),
    (
        "countdown",
        re.compile(
            r"\bone (?:last|more|final) (?:thing|thought|note)\b"
            r"|^[*_«\"“\s]*и\s+(?:последнее|ещё\s+одно|еще\s+одно)\b",
            re.IGNORECASE,
        ),
    ),
    ("faux-insight", re.compile(r"\bwhat nobody tells you\b", re.IGNORECASE)),
    (
        "faux-insight",
        re.compile(r"\bthe part (?:everyone|most people) miss(?:es)?\b", re.IGNORECASE),
    ),
    ("faux-insight", re.compile(r"\bwhat most people get wrong\b", re.IGNORECASE)),
    ("faux-insight", re.compile(r"\bwhat if I told you\b", re.IGNORECASE)),
    ("labelled device", re.compile(r"\bthe irony(?=\s*[?:,]|\s+is\b)", re.IGNORECASE)),
    (
        "labelled device",
        re.compile(r"\bthe (?:beauty|paradox) (?:of it |here )?is\b", re.IGNORECASE),
    ),
    (
        "labelled device",
        re.compile(r"\b(?:the punchline|plot twist)\s*[:?]", re.IGNORECASE),
    ),
    (
        "labelled device",
        re.compile(
            r"\bthe (?:best part|surprising part)(?=\s*[?:]|\s+is\b)", re.IGNORECASE
        ),
    ),
]

# #31 — the category claim. "Context is an engineering problem." A short subject,
# a copula, and a category noun. The pattern's test is a swap the script cannot
# perform (replace the subject with an unrelated one from the same domain and see
# whether the sentence still works), but the shape is enumerable, and it is the
# shape a thesis-shaped sentence takes when it asserts nothing checkable.
CATEGORY_NOUNS = r"problem|question|challenge|issue|discipline|matter|exercise"
CATEGORY_CLAIM = re.compile(
    r"\b(?P<subject>[A-Za-z][\w-]*(?:\s+[a-z][\w-]*){0,2})\s+"
    r"(?:is|are|was|were|becomes?|remains?)\s+"
    r"(?:a|an|the)\s+[a-z][\w-]*\s+"
    r"(?:" + CATEGORY_NOUNS + r")\b",
    re.IGNORECASE,
)

# #31 — the verdict stamp: a short sentence after a fact that rates it ("That
# distinction matters.", "Это важно.") instead of saying what follows from it.
VERDICT_STAMP = re.compile(
    r"^(?:and\s+)?(?:that|this|it|(?:the|that|this)\s+[\w-]+)\s+(?:really\s+|still\s+)?"
    r"(?:matters|is\s+(?:important|crucial|key|significant))\s*[.!]$"
    r"|^(?:и\s+)?(?:это|разница|деталь|различие)\s+(?:очень\s+|тоже\s+)?"
    r"(?:важн|принципиальн|существенн)[^\W\d_]*(?:\s+деталь)?\s*[.!]$",
    re.IGNORECASE,
)

# #51 — handling instructions: the text tells the reader what to do with an idea
# ("hold onto that", "worth sitting with", "держите в голове") or to be present
# ("take a moment", "put the phone away") instead of giving the idea its weight.
# A concrete task can still match ("take a moment to picture the plaster back");
# the review keeps it.
HANDLING_INSTRUCTION = re.compile(
    r"\bhold (?:on ?)?to (?:that|this|it)\b"
    r"|\blet (?:that|this|it) sink in\b"
    r"|\bworth (?:sitting with|holding(?: onto)?|carrying|keeping in mind)\b"
    r"|\bsit with (?:that|this|it)\b"
    r"|\bthe (?:question|idea|thought|fact) to (?:carry|keep|hold)\b"
    r"|\bthink about (?:that|this)(?: \w+)? for a (?:moment|second|minute)\b"
    r"|\bthink about what (?:that|this) means\b"
    r"|\bI['’]d like you to (?:keep|remember|carry|hold on to)\b"
    r"|\bkeep (?:that|this|it) in mind\b"
    r"|(?:^|[,;:—(]\s*|\b(?:please|now|just)\s+)"
    r"(?P<core>take a (?:moment|minute|second)\b)"
    r"|\bput (?:the|your) phones? (?:away|down)\b"
    r"|\b(?:better|properly) without a screen\b|\bwithout a screen in front\b"
    r"|\bдерж(?:ите|и|ать)\s+в\s+голове"
    r"|\b(?:постойте|побудьте)\s+(?:здесь\s+)?молча"
    r"|\bуберите\s+телефон",
    re.IGNORECASE,
)

# #52 — essence claims: one detail is declared the whole point or the whole era
# ("the whole point", "the nineteenth century in one view", "вся суть").
ESSENCE_CLAIM = re.compile(
    r"\b(?:whole|entire) (?:point|idea)\b"
    r"|\b(?:is|was|are)\s+(?:[\w-]+\s+){1,4}?(?P<core>in (?:one|a single) (?:view|observation|detail|glance))\b"
    r"|\bthe reason for everything\b"
    r"|\beverything else (?:\w+ )?is downstream\b"
    r"|\bвся\s+суть\b|\bвесь\s+смысл\b|\bв\s+одной\s+детали\b"
    r"|\bи\s+есть\s+(?:весь|вся|всё)\b",
    re.IGNORECASE,
)

# #53 — intent stamps: a feature is declared deliberate with no decider or
# evidence ("That's deliberate.", "not an accident of layout", «Это специально.»).
# The narrator's own "I am deliberately not…" and «я сознательно» are excluded.
INTENT_STAMP = re.compile(
    r"(?<!\bI )(?<!I['’]m )(?<!I am )\bdeliberate(?:ly)?\b"
    r"|\bon purpose\b"
    r"|\b(?:isn['’]t|is not|wasn['’]t|was not)\s+an\s+accident\b|['’]s\s+not\s+an\s+accident\b"
    r"|\bno\s+accident\b"
    r"|\b(?:is|was|are|were)\s+not\s+(?:a\s+random\s+(?:name|choice)\b|improvised\b|a\s+coincidence\b)"
    r"|\b(?:isn['’]t|wasn['’]t|aren['’]t|weren['’]t)\s+"
    r"(?:a\s+random\s+(?:name|choice)\b|improvised\b|a\s+coincidence\b)"
    r"|\bno\s+coincidence\b"
    r"|(?<!\bя )\bнамеренно\b|(?<!\bя )\bсознательно\b|\bне\s+случайн\w*"
    r"|^[«\"“„\s]*это\s+специально\b",
    re.IGNORECASE,
)

# #54 — disclaimed judgment: the text builds a contrast and then disowns the
# conclusion ("I'm not going to make that into a lesson", «Никакого суждения тут
# нет»).
DISCLAIMED_JUDGMENT = re.compile(
    r"\bnot going to (?:make|turn) (?:that|this|it) into\b"
    r"|\b(?:isn['’]t|is not|that['’]s not|this is not|it['’]s not)\s+a\s+"
    r"(?:complaint|criticism|scandal|judg(?:e)?ment|verdict)\b"
    r"|\ba fair (?:question|argument)\b"
    r"|\ballowed to have an opinion\b"
    r"|\bboth (?:answers|sides|views|readings) are (?:partly |equally )?(?:right|true|fair)\b"
    r"|\bникакого\s+(?:суждения|осуждения|упр[её]ка)\b"
    r"|\bэто\s+не\s+(?:упр[её]к|критика|осуждение|скандал)\b",
    re.IGNORECASE,
)

# #55 — production residue: the text corrects a phrasing the reader never heard,
# or names its own brief, route or obligations ("The brief I was given",
# «Фраза «Парижу понравилось» была бы красивой», "this episode should not").
PRODUCTION_RESIDUE = re.compile(
    r"\bthe brief(?=\s+(?:I|we|asked|said|put|says|wanted|gave)\b)"
    r"|\b(?:as|what) the brief (?:said|asked|says|wanted|put it)\b"
    r"|\bthis (?:episode|draft) (?:should|must) not\b"
    r"|\bthis (?:episode|draft) (?:shouldn['’]t|mustn['’]t)\b"
    r"|\bthe (?:phrase|line|formula|sentence) [\"“«][^\"”»]+[\"”»] (?:would be|is too|was too|sounds)\b"
    r"|\b(?P<core>(?:фраза|формула|формулировка)\s+«)[^»]+»\s*(?:[—–-]\s*)?"
    r"(?:был[аио]?\s+бы\b|слишком|неверн|скорее|звучит)"
    r"|\bв\s+(?:маршруте|брифе|задании)\s+не\b"
    r"|\bdo not try to (?:assign|reduce)\b"
    r"|\bdo not rely on this (?:recording|episode)\b"
    r"|\b(?:slightly|somewhat) misleading name\b"
    r"|\b(?:contrary to (?:the )?popular|a (?:common|popular) (?:myth|misconception))\b"
    r"|\bважно не преувеличивать\b"
    r"|\bнеправильно\s+(?:сводить|свести)\b"
    r"|\b(?:сводить|свести)\b[^.!?]{0,80}\bнеправильно\b"
    r"|\bпоправк\w*\s+к\s+(?:популярн|расхож)\w*"
    r"|\bне нужно заранее (?:предполагать|думать)\b",
    re.IGNORECASE,
)

# #57 — status reports: the text reports the state of arrangements or of its own
# production ("booked and confirmed", "as of this recording", «билеты уже
# куплены») instead of what the reader does.
STATUS_REPORT = re.compile(
    r"\b(?:booked|reserved) and (?:confirmed|paid)\b"
    r"|\bconfirmed and paid\b"
    r"|\bpaid in full\b"
    r"|\b(?:requested|pending)\b[^.!?]{0,20}?\b(?:not (?:yet )?|rather than )confirmed\b"
    r"|\b(?:(?:is|are|was|were|has|have|had) not|(?:isn|aren|wasn|weren|hasn|haven|hadn)['’]t)"
    r" (?:yet )?(?:been )?booked\b"
    r"|\bas of (?:this|the) (?:recording|writing)\b"
    r"|\bat the time of (?:this )?(?:recording|writing)\b"
    r"|\bwhen this was (?:written|recorded)\b"
    r"|\bif you(?: are|['’]re) hearing this\b"
    r"|\bуже\s+(?:куплен|оплачен|забронирован|подтвержд[её]н)\w*"
    r"|\bполностью\s+оплачен\w*|\bоплачен\w*\s+полностью\b"
    r"|\b(?:пока|ещё|еще)\s+не\s+(?:забронирован|подтвержд[её]н|оплачен|куплен)\w*"
    r"|\bна момент (?:записи|написания)\b"
    r"|\bкогда (?:это|этот эпизод) (?:записывал|писал)\w*",
    re.IGNORECASE,
)

EM_DASH = "—"

# Blocks whose sentences the fragment and burstiness sweeps read. A blockquote
# is reader-visible prose the author most often wrote, so excluding it narrowed
# the sweep without saying so. A quoted passage that is genuinely someone else's
# words is a finding the agent dismisses, which is the safe direction.
PROSE_KINDS = ("prose", "quote")

# #18 — characters a human keyboard does not produce by accident in a draft.
# The ASCII form is what belongs in the file; the curly and composed forms are
# what a model emits.
# Grouped by what the author would type instead, so an opening and closing quote
# report as one finding with one fix rather than as two identical-looking lines.
UNICODE_GIVEAWAYS = [
    ('curly double quotes (")', "“”"),
    ("curly single quotes / apostrophe (')", "‘’"),
    ("ellipsis character (...)", "…"),
    ("bullet character (-)", "•"),
    ("en dash (- or --)", "–"),
    ("non-breaking space", "\u00a0"),
]

# WP:OAICITE — fixed output artifacts emitted by specific model interfaces.
CITATION_ARTIFACTS = [
    (
        "ChatGPT contentReference",
        re.compile(r"\bcontentReference(?:\[oaicite:\d+\]\{index=\d+\}|\b)"),
    ),
    ("ChatGPT oaicite", re.compile(r"(?<!contentReference\[)\boaicite\b")),
    ("ChatGPT oai_citation", re.compile(r"\boai_citation\b")),
    ("ChatGPT search reference", re.compile(r"\bturn\d+search\d+\b")),
    ("ChatGPT attributableIndex", re.compile(r"\battributableIndex\b")),
    ("Gemini citation", re.compile(r"\[cite:\s*\d+\]")),
    ("Gemini span", re.compile(r"\[span_\d+\]\(start_span\)")),
    ("Grok card", re.compile(r"\bgrok_card\b")),
    ("Grok citation card", re.compile(r"\bgrok_render_citation_card_json\b")),
    ("DeepSeek line citation", re.compile(r"【\d+†L\d+(?:-\d+)?】")),
    ("Perplexity attached file", re.compile(r"\[attached_file:\d+\]")),
    ("Perplexity web citation", re.compile(r"\[web:\d+\]")),
    ("Perplexity file upload", re.compile(r"\bppl-ai-file-upload\b")),
    (
        "unclassified writing wrapper",
        re.compile(r":::writing\{[^}\r\n]*\}"),
    ),
]

# WP:AIPLACEHOLDER — fill-in-the-blank residue a chatbot leaves for its user.
# Only shapes no author types on purpose: an INSERT_ token, or a date whose
# month or day is still XX. Bracketed prose blanks are left to the reader,
# because Markdown links and this skill's own asset placeholders share them.
TEMPLATE_PLACEHOLDERS = [
    ("INSERT_ token", re.compile(r"\bINSERT_[A-Z0-9_]+\b")),
    (
        "date with XX month or day",
        re.compile(
            r"(?:\b(?:19|20)\d{2}|\{\{CURRENTYEAR\}\})"
            r"-(?:(?:0[1-9]|1[0-2])-[Xx]{2}|[Xx]{2}(?:-(?:[Xx]{2}|\d{2}))?)\b"
        ),
    ),
]

ASSISTANT_CHATTER_CANDIDATES = [
    ("assistant sign-off", re.compile(r"\bI hope this helps\b", re.IGNORECASE)),
    ("assistant offer", re.compile(r"\bWould you like\b", re.IGNORECASE)),
    ("assistant follow-up", re.compile(r"\blet me know\b", re.IGNORECASE)),
]

TRACKING_PARAMETERS = re.compile(
    r"[?&]"
    r"(?P<parameter>utm_source=(?:openai|chatgpt\.com|copilot\.com)|referrer=grok\.com)"
    r"(?=$|[&#\s)\]}>]|['\"]|[.,;](?:\s|$))",
    re.IGNORECASE,
)

THEMATIC_BREAK = re.compile(r"^\s{0,3}(?:-{3,}|\*{3,}|_{3,})\s*$")
H2_HEADING = re.compile(r"^\s{0,3}##\s+")

# --- Coverage statement ------------------------------------------------------
# Printed on every run, hits or not. The inverse failure this script is built to
# avoid is a clean report displacing the read it never performed.

# The total is not a literal here. `references/ai-anti-patterns.md` defines the
# patterns, so it is the thing that knows how many there are; a number copied
# into this script is a second answer that goes stale the next time the
# Wikipedia refresh adds a pattern, and it goes stale silently, inside the one
# sentence whose job is to state honestly how much went unexamined.
ANTI_PATTERNS_FILE = (
    Path(__file__).resolve().parent / "references" / "ai-anti-patterns.md"
)

# A pattern is an H2 heading that opens with its number: "## 12. AI Vocabulary
# Contamination". The "## Running the check" preamble carries no number and is
# not a pattern.
PATTERN_HEADING = re.compile(r"^## \d+\. ", re.MULTILINE)
PATTERN_HEADING_NUMBER = re.compile(r"^## (\d+)\. ", re.MULTILINE)

# The review log. The sweep reports shapes; the log is the record that someone
# read the draft against every pattern's test. A final run without one exits 3.
# `targeted` is the short-reply review in `references/sweep-review.md`, which
# reads only these entries.
TARGETED_REVIEW = (1, 13, 29, 36, 38, 43, 44, 45, 49)
LOG_HEADER = re.compile(r"^review:\s*(full|targeted)\s*$", re.IGNORECASE)
LOG_ENTRY = re.compile(r"^(#\d+|[A-Z]+:[A-Z-]+)\s*\|\s*(\S.*)$")
BLOCKQUOTE_MARKER = re.compile(r"^\s*(?:>\s?)+")
LOG_ITEM = re.compile(
    r"^-\s*(kept|changed|artifact|open|advice):\s*(.*)$", re.IGNORECASE
)
# The short-reply review is for a reply of at most this many sentences.
TARGETED_SENTENCE_CAP = 3

COUNTING_SWEEPS = [
    ("#3/#4", "fragment chains [whitespace words]"),
    ("#14", "low burstiness [whitespace words]"),
    ("#18", "unicode giveaways [any language]"),
    (
        "#28/#30",
        "announcement clauses and labelled devices [English]; "
        "importance openers, spoken headers and countdowns [English/Russian] "
        "(enumerable shapes only)",
    ),
    (
        "#31",
        "category claims [English]; verdict stamps [English/Russian] (shape only)",
    ),
    ("#44", "agreement openers [English/Russian]"),
    ("#45", "first-person conditional construction cues [English/Russian]"),
    ("#38", "clipped-verb echo endings (shape only) [English]"),
    ("#47", "wh-clause density per paragraph [English]"),
    ("#48", "imperative scenarios with a predicted outcome [English/Russian]"),
    (
        "#49",
        "displaced agent: 'gets' allocations [English/Russian], perceiving 'it' [English]",
    ),
    ("#50", "performed accuracy and uncertainty reports [English/Russian]"),
    ("#51", "handling instructions to the reader [English/Russian]"),
    ("#52", "essence claims [English/Russian]"),
    ("#53", "intent stamps [English/Russian]"),
    ("#54", "disclaimed judgment [English/Russian]"),
    ("#55", "production residue [English/Russian]"),
    ("#57", "status reports [English/Russian]"),
]
PATTERNS_EXAMINED = sum(len(number.split("/")) for number, _ in COUNTING_SWEEPS)

SUPPLEMENTAL_SWEEPS = [
    ("WP:OAICITE", "citation-artifact leakage [any language]"),
    ("WP:TRACKING", "AI-source tracking parameters [any language]"),
    ("WP:AIPLACEHOLDER", "unfilled template tokens and XX dates [any language]"),
    ("WP:ASSISTANT", "assistant-chatter candidate discovery [English]"),
    ("WP:SECTIONBREAK", "thematic breaks between every section [any language]"),
]

FINAL_SUPPLEMENTAL_SWEEP = (
    "WP:FINALIZATION",
    "unresolved placeholders and VERIFY markers [any language]",
)
HISTORY_SWEEP = ("HISTORY:OVERLAP", "shared runs of words [Unicode word tokens]")
SENTENCE_CAP_SWEEP = ("FORMAT:SENTENCE-CAP", "caller-specified sentence cap")

JUDGMENT_SWEEPS = [
    ("#1", "contrastive negation — is it the same slot?"),
    ("#7", "paired em-dashes — compare identity, genre, and rhetorical function"),
    ("#8", "em-dash density — compare observations with same-mode evidence"),
    ("#10", "introductory filler — apply the delete test"),
    ("#12", "AI vocabulary — the watchlist qualifiers are the check"),
    ("#17", "synonym cycling — do two phrases denote one concept?"),
    ("#28", "labelled devices — delete-test the clauses the sweep did not match"),
    ("#30", "telegraphing — delete-test the clauses the sweep did not match"),
    ("#32", "stacked data points — do two numbers make one point?"),
    ("#35", "temporal filler — apply the delete test"),
    ("#36", "corporate cliche — apply the interchangeability test"),
    ("#38", "paragraph capstones — does the closer add unbuilt stakes?"),
    ("#40", "vague connection — name the relationship"),
    ("#41", "source-unavailability hedging — cut unsupported claims"),
    ("#42", "ceremonial coverage — use what the source establishes"),
    ("#43", "intent-only sentences — run the paraphrase test on each sentence"),
    ("#46", "corrective source framing — does the caution carry a sourced fact?"),
    ("#48", "invented scenarios — does the source have a real case to use instead?"),
    ("#49", "displaced agent — noun and Russian subjects that see; 'has', 'needs'"),
    ("#55", "sibling contradictions — does one section correct what another claims?"),
    ("#56", "category-swap reveals — does the literal statement lose anything?"),
]

# --- Sentence segmentation ---------------------------------------------------

# The required cap favors a reviewable split at a potentially terminal
# abbreviation ("We chose Acme Inc. It failed."), but still protects prefixes
# such as "Dr. James". Keep the broader guard for stylistic sweeps.
_NONTERMINAL_ABBREVIATIONS = frozenset("e.g. i.e. mr. mrs. ms. dr. prof.".split())
ABBREVIATIONS = _NONTERMINAL_ABBREVIATIONS | frozenset(
    """
    etc. vs. cf. al. ca. approx. sr. jr. st.
    inc. ltd. co. corp. dept. est.
    a.m. p.m. u.s. u.k. e.u.
    fig. no. vol. pp. ed. eds. repr.
    """.split()
)

_SENTENCE_END = re.compile(r"([.!?])([\"'”’»)\]]*)(\s+)")

# A run of two or more single-letter initials ("J. R. R. ", "H. G. "). Two is
# the threshold that makes this enumerable: one lone capital before a period is
# genuinely ambiguous ("A. Smith wrote it." against "Pick A. Smith wrote it."),
# and no regex settles it. Two in a row is a name.
_INITIAL_RUN = re.compile(r"(?:\b[A-Z]\.[ \t]+){2,}")


def split_sentences(text, *, abbreviations=ABBREVIATIONS):
    """Split prose into sentences, guarding abbreviations and runs of initials."""
    protected = [found.span() for found in _INITIAL_RUN.finditer(text)]
    sentences = []
    start = 0
    for match in _SENTENCE_END.finditer(text):
        end = match.end(2)
        head = text[start:end]

        last_token = head.split()[-1].lower() if head.split() else ""
        if last_token in abbreviations:
            continue

        # No period inside a run of initials ends a sentence, the run's last one
        # included — "J. R. R. Tolkien" is one name, and splitting before the
        # surname leaves two one-word sentences that read as a fragment chain.
        #
        # A single lone capital is deliberately NOT protected. Treating every
        # trailing capital as an initial swallowed the boundary in ordinary
        # prose ("Pick A. Go. Stop." merged at "A."), and telling the two apart
        # needs to know whether a name follows, which is reasoning rather than
        # scripting (`script-delegation` The Regex Trap).
        #
        # There is deliberately no digit guard either: the pattern above
        # requires whitespace after the period, so a decimal ("v1.2", "0.3%")
        # never matches in the first place, while "It failed at 4. 3 people
        # knew." is two real sentences a digit guard would merge.
        #
        # Every remaining ambiguity falls toward a split rather than a merge. A
        # false split inflates the count of short sentences and surfaces as a
        # #3/#4 hit the agent dismisses; a merge removes a finding silently.
        if any(lo <= match.start(1) < hi for lo, hi in protected):
            continue

        sentence = head.strip()
        if sentence:
            sentences.append(sentence)
        start = match.end(3)

    tail = text[start:].strip()
    if tail:
        sentences.append(tail)
    return sentences


# --- Markdown handling -------------------------------------------------------

_PLACEHOLDER = re.compile(
    r"\[(?:Screenshot|Code|Link|Fact|Diagram)\s+\d+:[^\]]*\]", re.IGNORECASE
)
_FENCE = re.compile(r"^(\s{0,3})(`{3,}|~{3,})(.*)$")

# A YAML key line, and a continuation or list item under one. Together they are
# the bounded grammar that separates real frontmatter from a thematic break.
_YAML_KEY = re.compile(r"^[A-Za-z_][A-Za-z0-9_.-]*\s*:")
_YAML_CONTINUATION = re.compile(r"^(?:\s+\S|-\s+\S)")

# Only a comment that closes. A stray `<!--` stays ordinary content.
_CLOSED_COMMENT = re.compile(r"<!--.*?-->", re.DOTALL)
_HEADING = re.compile(r"^\s{0,3}#{1,6}\s")
_LIST_ITEM = re.compile(r"^\s*(?:[-*+]\s+|\d+[.)]\s+)")
_BLOCKQUOTE = re.compile(r"^\s*>")

# The marker itself, stripped before a blockquote is read as prose.
_BLOCKQUOTE_MARKER = re.compile(r"^\s*>\s?")
_TABLE_ROW = re.compile(r"^\s*\|")

_LINK = re.compile(r"!?\[([^\]]*)\]\([^)]*\)")
# Delimiters are whole runs of equal length, even around shorter runs in code.
_INLINE_CODE = re.compile(r"(?<!`)(`+)(?!`)[\s\S]*?(?<!`)\1(?!`)")
_EMPHASIS = re.compile(r"(\*\*|\*|__|_)")


def normalize_inline(text):
    """Strip markdown decoration so a word count counts words, not syntax."""
    text = _PLACEHOLDER.sub(" ", text)
    text = _LINK.sub(r"\1", text)
    text = _INLINE_CODE.sub("code", text)
    text = _EMPHASIS.sub("", text)
    return text


def count_words(sentence):
    return len(normalize_inline(sentence).split())


class Block:
    """One markdown block, with the source lines it was built from.

    `numbered` keeps each surviving source line paired with its 1-indexed
    number, so a sweep that reports per line (#18) can point at the real line
    while still seeing only content the parser did not exclude.
    """

    def __init__(self, kind, line, text, numbered=None):
        self.kind = kind
        self.line = line
        self.text = text
        self.numbered = numbered if numbered is not None else [(line, text)]


def line_kind(line):
    """The structural kind of a single line."""
    if _HEADING.match(line):
        return "heading"
    if _LIST_ITEM.match(line):
        return "list"
    if _TABLE_ROW.match(line):
        return "list"
    if _BLOCKQUOTE.match(line):
        return "quote"
    if _PLACEHOLDER.fullmatch(line.strip()):
        return "placeholder"
    return "prose"


def segment(group):
    """Split one blank-line-delimited group into runs of a single kind.

    Markdown lets prose run straight into a list with no blank line between
    them. Labelling the whole group by whether any line looked like a list item
    put that prose in a list block, and the sentence sweeps skip lists — so a
    real fragment chain sitting immediately above a list went unreported.

    A prose line following a list, table, or quote is the opposite case: markdown
    reads it as a lazy continuation of the item above, so it stays with its
    segment rather than opening a new one. That keeps a wrapped list item whole.

    Yields (kind, [(line number, text), ...]).
    """
    segments = []
    for number, text in group:
        kind = line_kind(text)
        if segments and (
            kind == segments[-1][0] or (kind == "prose" and segments[-1][0] != "prose")
        ):
            segments[-1][1].append((number, text))
            continue
        segments.append((kind, [(number, text)]))
    return segments


def frontmatter_end(source):
    """Index of the line closing YAML frontmatter, or None when there is none.

    Frontmatter is recognised by a bounded grammar, not by "a `---` followed by
    another `---`. A document that opens with a thematic break and carries a
    second one later would otherwise hide every line between them from every
    sweep, and a draft with no blocks sweeps clean. So the delimiter must be
    followed by a YAML key, and every non-blank line up to the closer must keep
    looking like YAML; the first line that does not means this was never
    frontmatter.
    """
    if not source or source[0].strip() != "---":
        return None
    if len(source) < 2 or not _YAML_KEY.match(source[1]):
        return None

    for index in range(1, len(source)):
        stripped = source[index].strip()
        if stripped == "---":
            return index
        if not stripped:
            continue
        if not (
            _YAML_KEY.match(source[index]) or _YAML_CONTINUATION.match(source[index])
        ):
            return None
    return None


def fence_end(source, index, marker):
    """Index of the line closing the fence opened at `index`, or None.

    Per CommonMark the closer uses the same character, runs at least as long as
    the opener, and carries no info string. Accepting any fence-looking line let
    a ``` block be closed by ~~~, or by a shorter run, which silently excluded
    the prose in between.
    """
    char = marker[0]
    for candidate in range(index + 1, len(source)):
        found = _FENCE.match(source[candidate])
        if not found:
            continue
        closer = found.group(2)
        if (
            closer[0] == char
            and len(closer) >= len(marker)
            and not found.group(3).strip()
        ):
            return candidate
    return None


def excluded_spans(source):
    """Line indices inside frontmatter or a closed fenced block.

    Every region here must close. An opener with no closer that still swallowed
    the rest of the file would leave the sweep with nothing to examine and an
    exit code that reads as clean — the failure this script exists to prevent.
    An unterminated fence is a typo whose content still reads.
    """
    spans = set()
    index = 0

    close = frontmatter_end(source)
    if close is not None:
        spans.update(range(0, close + 1))
        index = close + 1

    while index < len(source):
        found = _FENCE.match(source[index])
        if found:
            fence_close = fence_end(source, index, found.group(2))
            if fence_close is None:
                index += 1
                continue
            spans.update(range(index, fence_close + 1))
            index = fence_close + 1
            continue
        index += 1

    return spans


def strip_closed_comments(source):
    """Blank the characters inside closed HTML comments, keeping every line.

    Only a comment with a closing marker is a comment. Tracking `<!--` as state
    meant an unterminated one made every later line transparent, so the sweep
    exited 0 having examined no prose. Matching the closed form leaves a stray
    `<!--` as ordinary content instead.

    Characters are replaced one for one and newlines are left alone, so line
    numbers and the columns around the comment survive untouched.
    """
    text = "\n".join(source)
    if "<!--" not in text:
        return list(source)

    out = list(text)
    for found in _CLOSED_COMMENT.finditer(text):
        for position in range(found.start(), found.end()):
            if out[position] != "\n":
                out[position] = " "
    return "".join(out).split("\n")


def read_lines(source):
    """Label every source line content, blank, or transparent.

    Three roles rather than two, because deleting excluded text is not safe in
    either direction. Deleting it outright collapses its newlines, which shifts
    the reported line of every later finding and can concatenate the prose on
    either side onto one line. Blanking it preserves the numbering but turns a
    multi-line comment into a paragraph break, which splits a paragraph the
    author wrote as one and can lose a fragment-chain or burstiness finding
    entirely — the failure this script exists to prevent.

    A transparent line therefore holds its number without being either content
    or a separator: block assembly skips it and does not flush on it.
    """
    excluded = excluded_spans(source)
    stripped = strip_closed_comments(source)
    records = []

    for index, line in enumerate(stripped, start=1):
        if index - 1 in excluded:
            records.append((index, "", "transparent"))
            continue

        if not line.strip():
            # A line the author left empty separates paragraphs; a line left
            # empty by removing a comment does not.
            was_blank = not source[index - 1].strip()
            records.append((index, "", "blank" if was_blank else "transparent"))
            continue

        records.append((index, line, "content"))

    return records


def parse(raw):
    """Split a draft into blocks and sections.

    What is excluded, and why each exclusion is a correctness fix rather than a
    narrowing of the check:

      fenced code, frontmatter, HTML comments
          not prose. `<!-- VERIFY: ... -->` markers and ```d2 diagram sources
          are draft machinery per `process.md` placeholder conventions. Draft
          mode makes them transparent rather than deleting them. Final mode also
          scans unresolved machinery directly from the raw artifact through
          sweep_finalization_artifacts().
      headings
          not sentences. Counting them inflates the short-sentence runs #3/#4
          looks for. They are still swept for #18, which the reader sees.
      list items and table rows (for #3/#4 and #14 only)
          a list of five three-word items is a list, not a fragment chain, and
          parallel list items are supposed to be uniform in length. Flagging
          them would fire on every post that contains a list. Em-dash
          observations (#7, #8) and the unicode sweep (#18) still cover list
          text, including em dashes inside list items.
      placeholder lines
          `[Screenshot 01: ...]` is an asset marker, not a sentence.

    Returns (blocks, sections). A section is (heading_text, line, [block, ...])
    delimited by markdown headings; text before the first heading forms an
    implicit leading section so a heading-less draft is still swept.
    """
    blocks = []
    pending = []
    pending_line = 0

    def flush():
        nonlocal pending, pending_line
        if not pending:
            return
        for kind, lines in segment(pending):
            text = "\n".join(line for _, line in lines).strip()
            if text:
                blocks.append(Block(kind, lines[0][0], text, list(lines)))
        pending = []

    for index, text, role in read_lines(raw.split("\n")):
        if role == "transparent":
            continue
        if role == "blank":
            flush()
            continue
        if _HEADING.match(text):
            flush()
            blocks.append(Block("heading", index, text.strip(), [(index, text)]))
            continue
        if not pending:
            pending_line = index
        pending.append((index, text))
    flush()

    sections = []
    current = ("(before the first heading)", 1, [])
    for block in blocks:
        if block.kind == "heading":
            if current[2]:
                sections.append(current)
            current = (block.text, block.line, [])
            continue
        current[2].append(block)
    if current[2]:
        sections.append(current)

    return blocks, sections


# --- Sweeps ------------------------------------------------------------------
# Each returns a list of hits. A hit is a dict, so --json and the readable
# report render the same finding rather than diverging.


def visible_block(block, *, code="code"):
    """Mask inline code before normalizing each line, preserving its number."""
    source = "\n".join(text for _, text in block.numbered)
    masked = _INLINE_CODE.sub(lambda match: code + "\n" * match[0].count("\n"), source)
    masked = _LINK.sub(
        lambda match: match[1] + "\n" * (match[0].count("\n") - match[1].count("\n")),
        masked,
    )
    numbered = [
        (number, normalize_inline(text))
        for (number, _), text in zip(block.numbered, masked.split("\n"))
    ]
    return Block(
        block.kind, block.line, "\n".join(text for _, text in numbered), numbered
    )


def sentence_units(block, *, abbreviations=ABBREVIATIONS):
    """Yield (source line, sentence) for every sentence a sweep may look inside.

    A prose paragraph is one unit wrapped across source lines, so it is
    sentence-split whole and each sentence is mapped back to the line it starts
    on. A blockquote is prose too — wrapped the same way, just marked — so it
    takes the same path with the markers stripped; splitting it per line would
    cut every wrapped sentence in half. A list or table is a set of independent
    items that happen to be adjacent, so each line is split separately —
    otherwise the trailing em-dash of one item pairs with the leading em-dash of
    the next and reports an aside that does not exist.
    """
    if block.kind == "list":
        for number, text in block.numbered:
            for sentence in split_sentences(text, abbreviations=abbreviations):
                yield number, sentence
        return

    sources = [
        (number, _BLOCKQUOTE_MARKER.sub("", text) if block.kind == "quote" else text)
        for number, text in block.numbered
    ]

    starts = []
    cursor = 0
    for number, text in sources:
        starts.append((cursor, number))
        cursor += len(text) + 1
    whole = "\n".join(text for _, text in sources)

    searched = 0
    for sentence in split_sentences(whole, abbreviations=abbreviations):
        found = whole.find(sentence, searched)
        if found < 0:
            found = searched
        searched = found + len(sentence)
        number = starts[0][1] if starts else block.line
        for start, candidate in starts:
            if start > found:
                break
            number = candidate
        yield number, sentence


def hit(
    pattern,
    label,
    line,
    detail,
    context="",
    verify_context=False,
    token=None,
):
    """One finding.

    `verify_context` says whether the finding rests on where this script placed
    sentence boundaries. Counting characters or punctuation does not; counting
    sentences does, and where a boundary is ambiguous the splitter splits rather
    than merges, so a rare hit is the artifact of a split and not a real run.
    The flag travels with the hit so the consuming skill routes on emitted data
    instead of carrying its own copy of which sweeps are which
    (`jbaruch/coding-policy: script-as-black-box`).
    """
    return {
        "pattern": pattern,
        "label": label,
        "line": line,
        "detail": detail,
        "context": " ".join(context.split())[:90],
        "verify_context": verify_context,
        "review": "contextual" if pattern in CONTEXTUAL_PATTERNS else "required",
        "token": token,
    }


def sweep_fragments(blocks):
    """#3/#4 — a run of consecutive short sentences in one paragraph."""
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue

        def flag(run):
            hits.append(
                hit(
                    "#3/#4",
                    "fragment chain",
                    run[0][0],
                    f"{len(run)} consecutive sentences under "
                    f"{FRAGMENT_MAX_WORDS} words",
                    " ".join(sentence for _, sentence in run),
                    verify_context=True,
                )
            )

        run = []
        for number, sentence in sentence_units(block):
            if count_words(sentence) < FRAGMENT_MAX_WORDS:
                run.append((number, sentence))
                continue
            if len(run) >= FRAGMENT_RUN:
                flag(run)
            run = []
        if len(run) >= FRAGMENT_RUN:
            flag(run)
    return hits


def _announcement_clause(sentence):
    """The clause a cataphoric announcement occupies, or None.

    Takes the text before the first colon, then its last clause, because the
    announcement is what hands over to the colon: in "Four things wreck it, and
    they all have names: X, Y", the flagged span is "and they all have names",
    not the whole sentence.
    """
    head, separator, _ = sentence.partition(":")
    if not separator:
        return None
    clause = re.split(r"[,;]", head)[-1].strip()
    if not clause or count_words(clause) > ANNOUNCEMENT_CLAUSE_MAX_WORDS:
        return None
    if not ANNOUNCEMENT_CATAPHORIC.match(clause):
        return None
    return clause


def sweep_announcements(blocks):
    """#28/#30 — clauses that announce what the next span is about to say.

    Two enumerable shapes only. The pattern's full test is a reading, and the
    coverage note says so; what this sweep removes is the case where the author
    of the clause is also its reviewer and recalls the intent instead of
    applying the test.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        for number, sentence in sentence_units(block):
            clause = _announcement_clause(sentence)
            if clause:
                hits.append(
                    hit(
                        "#28/#30",
                        "announcement clause",
                        number,
                        "cataphoric clause before a colon — delete it and "
                        "re-read what follows; if the rest is unchanged, it "
                        "announced instead of saying",
                        sentence,
                        verify_context=True,
                        token=clause,
                    )
                )
            for label, expression in ANNOUNCEMENT_PHRASES:
                found = expression.search(" ".join(sentence.split()))
                if found:
                    hits.append(
                        hit(
                            "#28/#30",
                            f"announcement clause ({label})",
                            number,
                            "catalog opener — delete it and re-read what "
                            "follows; a declared spoken connector in the "
                            "selected identity is a retention, not a clean pass",
                            sentence,
                            token=found.group(0),
                        )
                    )
    return hits


def sweep_category_claims(blocks):
    """#31 — a subject, a copula and a category noun, asserting nothing checkable.

    The shape is countable; the verdict is the subject-swap test in #31, which
    needs a reading. Reported so the swap gets run and recorded rather than
    skipped because the sentence sounds like a thesis.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        for number, sentence in sentence_units(block):
            found = CATEGORY_CLAIM.search(sentence)
            if found:
                hits.append(
                    hit(
                        "#31",
                        "category claim",
                        number,
                        "swap the subject for an unrelated one from the same "
                        "domain; if the sentence still works, it is not about "
                        "its subject",
                        sentence,
                        token=found.group(0),
                    )
                )
        for number, sentence in sentence_units(visible_block(block)):
            stamp = VERDICT_STAMP.search(" ".join(sentence.split()))
            if stamp:
                hits.append(
                    hit(
                        "#31",
                        "verdict stamp",
                        number,
                        "delete the stamp; if the sentence before already shows "
                        "why it matters, it stays deleted, otherwise write the "
                        "consequence",
                        sentence,
                        token=stamp.group(0).strip(),
                    )
                )
    return hits


def observe_emdashes(blocks, sections):
    """Count #7/#8 candidates without turning them into findings.

    Pair locations and section counts are arithmetic. Their verdict depends on
    author identity, assignment genre, and rhetorical function, so patterns #7
    and #8 own the judgment.
    """
    pattern = re.compile(EM_DASH + r"[^" + EM_DASH + r"]+" + EM_DASH)

    pairs = []
    for block in blocks:
        if block.kind in ("heading", "placeholder"):
            continue
        for number, sentence in sentence_units(block):
            for match in pattern.finditer(sentence):
                pairs.append(
                    {
                        "line": number,
                        "token": " ".join(match.group().split()),
                        "context": " ".join(sentence.split())[:90],
                    }
                )

    # Count source-line neighbors, not normalized sentence text. A dash at a
    # line boundary has unknown spacing on one side; do not infer a closed dash.
    spacing = {"spaced": 0, "closed": 0, "mixed": 0, "boundary": 0}
    for block in blocks:
        if block.kind in ("heading", "placeholder"):
            continue
        for _, text in block.numbered:
            for match in re.finditer(EM_DASH, text):
                index = match.start()
                if index == 0 or index == len(text) - 1:
                    kind = "boundary"
                else:
                    left = text[index - 1].isspace()
                    right = text[index + 1].isspace()
                    kind = (
                        "spaced"
                        if left and right
                        else "mixed"
                        if left or right
                        else "closed"
                    )
                spacing[kind] += 1

    section_counts = []
    for heading, line, blocks in sections:
        count = sum(
            block.text.count(EM_DASH) for block in blocks if block.kind != "placeholder"
        )
        section_counts.append(
            {
                "heading": heading,
                "line": line,
                "count": count,
            }
        )

    return {
        "paired_asides": pairs,
        "spacing": spacing,
        "sections": section_counts,
        "total": sum(section["count"] for section in section_counts),
        "note": (
            "Observations only: apply patterns #7 and #8 with same-mode identity "
            "evidence and assignment genre."
        ),
    }


def sweep_burstiness(blocks):
    """#14 — a run of sentences whose lengths sit close to each other."""
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        units = list(sentence_units(block))
        lengths = [count_words(sentence) for _, sentence in units]
        if len(lengths) < BURSTINESS_RUN:
            continue
        for index in range(len(lengths) - BURSTINESS_RUN + 1):
            window = lengths[index : index + BURSTINESS_RUN]
            if max(window) - min(window) <= BURSTINESS_SPREAD:
                hits.append(
                    hit(
                        "#14",
                        "low burstiness",
                        units[index][0],
                        f"{window} of {lengths}",
                        block.text,
                        verify_context=True,
                    )
                )
                break  # one hit per paragraph; the fix is the paragraph
    return hits


def sweep_wh_scaffolding(blocks):
    """#47 — a paragraph held together by several different wh-words.

    Counts distinct wh-forms across the paragraph's statements and, separately,
    sentential "which" clauses. The verdict is the rewrite test in #47; a
    relative "who" naming a person or a how-to's "how" can survive it.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        forms = set()
        sentential = 0
        first_line = None
        for number, sentence in sentence_units(block):
            if QUESTION_END.search(sentence):
                continue
            found = {match.lower() for match in WH_FORM.findall(sentence)}
            which_clauses = len(SENTENTIAL_WHICH.findall(sentence))
            if (found or which_clauses) and first_line is None:
                first_line = number
            forms |= found
            sentential += which_clauses
        if len(forms) < WH_FORMS_MIN and sentential < SENTENTIAL_WHICH_MIN:
            continue
        hits.append(
            hit(
                "#47",
                "wh-clause scaffolding",
                first_line,
                f"{len(forms)} distinct wh-forms ({', '.join(sorted(forms))}); "
                f"{sentential} sentential which — restate each wh-clause "
                "subject-first and keep the original only where it says more",
                block.text,
                verify_context=True,
                token=", ".join(sorted(forms)),
            )
        )
    return hits


def sweep_unicode(blocks):
    """#18 — characters that mark the text as machine-set.

    Runs over parsed blocks rather than the raw file, so the exclusions
    `parse()` documents hold here too: a bullet character inside a fenced code
    block, a curly quote in a `<!-- VERIFY -->` marker, or an en dash in the
    frontmatter is not a tell in the prose. Headings and lists are included,
    since the reader sees them; asset placeholders are not.
    """
    eligible = [
        (number, text)
        for block in blocks
        if block.kind != "placeholder"
        for number, text in block.numbered
    ]

    hits = []
    for description, chars in UNICODE_GIVEAWAYS:
        total = sum(text.count(char) for _, text in eligible for char in chars)
        if not total:
            continue
        number, text = next(
            (number, text)
            for number, text in eligible
            if any(char in text for char in chars)
        )
        hits.append(
            hit("#18", "unicode giveaway", number, f"{description} x{total}", text)
        )
    return hits


def eligible_lines(blocks):
    """Reader-visible draft lines used by literal artifact sweeps."""
    return [
        (number, text)
        for block in blocks
        if block.kind != "placeholder"
        for number, text in block.numbered
    ]


def sweep_citation_artifacts(blocks):
    """WP:OAICITE — model-interface citation tokens leaked into the draft."""
    hits = []
    for number, text in eligible_lines(blocks):
        chatgpt_artifact = False
        for description, pattern in CITATION_ARTIFACTS:
            for found in pattern.finditer(text):
                chatgpt_artifact = chatgpt_artifact or description.startswith("ChatGPT")
                hits.append(
                    hit(
                        "WP:OAICITE",
                        "citation artifact",
                        number,
                        description,
                        found.group(),
                        token=found.group(),
                    )
                )
        if chatgpt_artifact and re.search(r"\+1\s*$", text):
            hits.append(
                hit(
                    "WP:OAICITE",
                    "citation artifact",
                    number,
                    "ChatGPT trailing +1",
                    "+1",
                    token="+1",
                )
            )
    return hits


def sweep_tracking_parameters(blocks):
    """WP:TRACKING — AI-product attribution leaked into a pasted URL."""
    hits = []
    for number, text in eligible_lines(blocks):
        for found in TRACKING_PARAMETERS.finditer(text):
            parameter = found.group("parameter")
            hits.append(
                hit(
                    "WP:TRACKING",
                    "AI-source tracking parameter",
                    number,
                    parameter,
                    text,
                    token=found.group(),
                )
            )
    return hits


def sweep_template_placeholders(blocks):
    """WP:AIPLACEHOLDER — template blanks the chatbot user never filled in."""
    hits = []
    for number, text in eligible_lines(blocks):
        for description, pattern in TEMPLATE_PLACEHOLDERS:
            for found in pattern.finditer(text):
                hits.append(
                    hit(
                        "WP:AIPLACEHOLDER",
                        "unfilled template placeholder",
                        number,
                        description,
                        text,
                        token=found.group(),
                    )
                )
    return hits


def find_assistant_chatter_candidates(blocks):
    """Locate phrases that need a reader-facing-prose judgment.

    The same phrase can be leaked assistant chatter or an intentional address to
    the post's reader. The script reports exact locations; it does not decide
    which use the author intended.
    """
    candidates = []
    for number, text in eligible_lines(blocks):
        for description, pattern in ASSISTANT_CHATTER_CANDIDATES:
            for found in pattern.finditer(text):
                candidates.append(
                    {
                        "pattern": "WP:ASSISTANT",
                        "label": "possible assistant chatter",
                        "line": number,
                        "detail": description,
                        "context": " ".join(text.split())[:90],
                        "token": found.group(),
                        "test": (
                            "remove only if an assistant is addressing the author; "
                            "keep intentional prose addressed to the post's reader"
                        ),
                    }
                )
    return candidates


def sweep_finalization_artifacts(raw):
    """WP:FINALIZATION — unresolved draft machinery in a final artifact."""
    source = raw.split("\n")
    hits = []

    for index, text in enumerate(source, start=1):
        for found in _PLACEHOLDER.finditer(text):
            token = found.group()
            hits.append(
                hit(
                    "WP:FINALIZATION",
                    "unresolved asset placeholder",
                    index,
                    token,
                    text,
                    token=token,
                )
            )

    for found in re.finditer(r"<!--\s*VERIFY\b", raw, re.IGNORECASE):
        line = raw.count("\n", 0, found.start()) + 1
        close = raw.find("-->", found.end())
        if close >= 0:
            token = raw[found.start() : close + 3]
        else:
            token = raw[found.start() :].split("\n", 1)[0]
        hits.append(
            hit(
                "WP:FINALIZATION",
                "unresolved VERIFY marker",
                line,
                token,
                token,
                token=token,
            )
        )
    return hits


def sweep_section_breaks(raw):
    """WP:SECTIONBREAK — a thematic break in every gap between H2 sections."""
    visible = [
        (number, text)
        for number, text, role in read_lines(raw.split("\n"))
        if role == "content"
    ]
    headings = [number for number, text in visible if H2_HEADING.match(text)]
    breaks = [number for number, text in visible if THEMATIC_BREAK.match(text)]
    if len(headings) < 3:
        return []

    gaps = list(zip(headings, headings[1:]))
    separated = [
        (left, right)
        for left, right in gaps
        if any(left < line < right for line in breaks)
    ]
    if len(separated) != len(gaps):
        return []

    return [
        hit(
            "WP:SECTIONBREAK",
            "thematic break between every section",
            separated[0][0],
            f"{len(separated)} of {len(gaps)} section gaps contain a thematic break",
            "remove the repeated separators",
        )
    ]


def sweep_scenarios_and_echoes(blocks):
    """#48 invented imperative scenarios and #38 clipped-verb echo endings.

    Both are shapes, not verdicts. #48's test is whether the source has a real
    case the scenario stands in for; #38's is whether the elided verb is a
    punchline or ordinary ellipsis.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        units = list(sentence_units(visible_block(block)))
        for index, (number, sentence) in enumerate(units):
            if QUESTION_END.search(sentence):
                continue
            scenario = SCENARIO_IMPERATIVE.search(sentence)
            if scenario:
                opener = scenario[0].strip(" \"'“‘«(*_").split()[0]
                hits.append(
                    hit(
                        "#48",
                        "invented imperative scenario",
                        number,
                        "imperative setup with a predicted outcome — use the "
                        "source's real case, or state the claim as a conditional "
                        "with its subject",
                        sentence,
                        token=opener,
                    )
                )
            echo = ECHO_ENDING.search(sentence)
            if (
                echo
                and not ECHO_COMPARATIVE.search(sentence)
                and (
                    ECHO_TURN.search(sentence[: echo.start()])
                    or index == len(units) - 1
                )
            ):
                hits.append(
                    hit(
                        "#38",
                        "clipped-verb echo",
                        number,
                        "ends on an auxiliary with its verb elided — spell out "
                        "the verb, or end on the concrete clause before it",
                        sentence,
                        token=echo[0].strip(" .!…\"'”’»)]"),
                    )
                )
    return hits


def sweep_displaced_agent(blocks):
    """#49 — a thing takes the verb of the person who acts.

    The verdict is whether naming that person and their own verb says more.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        for number, sentence in sentence_units(visible_block(block)):
            for found in DISPLACED_AGENT.finditer(sentence):
                hits.append(
                    hit(
                        "#49",
                        "displaced agent",
                        number,
                        "a thing receives or perceives where a person acts — name "
                        "who does it, with their own verb",
                        sentence,
                        token=_CLAUSE_OPENER.sub("", found[0]),
                    )
                )
    return hits


def sweep_performed_accuracy(blocks):
    """#50 — the text narrates its care about facts instead of giving them.

    The verdict is whether an approximation, both figures, or deletion says more.
    """
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        for number, sentence in sentence_units(visible_block(block)):
            found = PERFORMED_ACCURACY.search(" ".join(sentence.split()))
            if found:
                hits.append(
                    hit(
                        "#50",
                        "performed accuracy",
                        number,
                        "the sentence reports care or uncertainty — give the "
                        "approximation, give both figures if the difference matters, "
                        "keep it if the uncertainty is itself the fact, or delete it",
                        sentence,
                        token=found[0],
                    )
                )
    return hits


def sweep_empty_emphasis(blocks):
    """#51–#55 and #57: handling, essence, intent, disclaimer, residue, status.

    All are shapes; each verdict is its pattern's test in the catalog.
    """
    checks = (
        (
            "#51",
            "handling instruction",
            HANDLING_INSTRUCTION,
            "the reader is told what to do with an idea — name the concrete task, "
            "or delete it and give the fact its consequence",
        ),
        (
            "#52",
            "essence claim",
            ESSENCE_CLAIM,
            "a detail is declared the whole point — say what it explains, or "
            "delete the claim",
        ),
        (
            "#53",
            "intent stamp",
            INTENT_STAMP,
            "a feature is declared deliberate — name who decided and what shows "
            "it, or cut the stamp",
        ),
        (
            "#54",
            "disclaimed judgment",
            DISCLAIMED_JUDGMENT,
            "the text disowns the conclusion it built — delete the disclaimer, "
            "or state the view",
        ),
        (
            "#55",
            "production residue",
            PRODUCTION_RESIDUE,
            "the text corrects a claim the reader never heard or names its own "
            "brief — state the fact and drop the process",
        ),
        (
            "#57",
            "status report",
            STATUS_REPORT,
            "the text reports booking, payment or production state — keep only "
            "what changes what the reader does, written as that action",
        ),
    )
    hits = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        for number, sentence in sentence_units(visible_block(block)):
            for pattern, label, expression, detail in checks:
                found = expression.search(" ".join(sentence.split()))
                if found:
                    token = found.groupdict().get("core") or found[0]
                    hits.append(
                        hit(pattern, label, number, detail, sentence, token=token)
                    )
    return hits


def sweep_reply_shapes(blocks):
    prose = [
        visible_block(block, code=" ") for block in blocks if block.kind == "prose"
    ]
    prose = [block for block in prose if any(char.isalnum() for char in block.text)]
    if not prose:
        return []

    hits = []
    opening_lines = [
        (number, source.strip()) for block in prose for number, source in block.numbered
    ]
    opening = "\n".join(text for _, text in opening_lines)
    # An ellipsis can end an isolated opener without ending prose sentences.
    before_ellipsis = re.split(r"(?<=…)\s+", prose[0].text, maxsplit=1)[0]
    first = split_sentences(before_ellipsis)
    agreement = AGREEMENT_SENTENCE.fullmatch(first[0]) if first else None
    if agreement:
        first_line = next(number for number, source in opening_lines if source)
        hits.append(hit("#44", "Agreement opener", first_line, agreement[0], opening))
    else:
        offset = 0
        for number, text in opening_lines:
            agreement = EARLY_AGREE.search(text)
            if agreement and offset + agreement.end() <= EARLY_AGREEMENT_CHARS:
                hits.append(
                    hit("#44", "Agreement opener", number, agreement[0], opening)
                )
                break
            offset += len(text) + 1
            if offset >= EARLY_AGREEMENT_CHARS:
                break

    for block in prose:
        source_indices = {number: i for i, (number, _) in enumerate(block.numbered)}
        for line, sentence in sentence_units(block):
            for found in CONDITIONAL.finditer(sentence):
                cue_index = source_indices[line] + sentence.count(
                    "\n", 0, found.start()
                )
                cue_line = block.numbered[cue_index][0]
                hits.append(
                    hit("#45", "First-person conditional", cue_line, found[0], sentence)
                )
    return hits


def history_words(blocks):
    words = []
    lines = []
    for block in blocks:
        if block.kind != "prose":
            if words and words[-1] is not None:
                words.append(None)
                lines.append(block.line)
            continue
        for number, prose in visible_block(block, code=" ").numbered:
            for word in HISTORY_WORD.findall(prose):
                words.append(word.casefold().replace("’", "'"))
                lines.append(number)
    return words, lines


def sweep_history(blocks, history):
    words, lines = history_words(blocks)
    size = HISTORY_MIN_WORDS
    seeds = defaultdict(list)
    for start in range(len(words) - size + 1):
        seed = tuple(words[start : start + size])
        if None not in seed:
            seeds[seed].append(start)

    hits = []
    for path, raw in history:
        earlier, earlier_lines = history_words(parse(raw)[0])
        for previous in range(len(earlier) - size + 1):
            seed = tuple(earlier[previous : previous + size])
            for start in seeds.get(seed, ()):
                # Interior seeds are part of the same run on this alignment.
                if (
                    start
                    and previous
                    and words[start - 1] is not None
                    and words[start - 1] == earlier[previous - 1]
                ):
                    continue
                length = size
                while (
                    start + length < len(words)
                    and previous + length < len(earlier)
                    and words[start + length] is not None
                    and words[start + length] == earlier[previous + length]
                ):
                    length += 1
                hits.append(
                    hit(
                        HISTORY_SWEEP[0],
                        "History overlap",
                        lines[start],
                        f"{length} shared words with {path}:{earlier_lines[previous]}",
                        " ".join(words[start : start + length]),
                    )
                )
    return hits


def sweep_sentence_cap(blocks, cap):
    sentences = []
    for block in blocks:
        if block.kind not in PROSE_KINDS:
            continue
        sentences.extend(
            (line, sentence)
            for line, sentence in sentence_units(
                visible_block(block, code=" "), abbreviations=_NONTERMINAL_ABBREVIATIONS
            )
            if any(character.isalnum() for character in sentence)
        )
    if len(sentences) <= cap:
        return []
    line, sentence = sentences[cap]
    return [
        hit(
            SENTENCE_CAP_SWEEP[0],
            "Sentence cap exceeded",
            line,
            f"{len(sentences)} sentences exceeds the cap of {cap}",
            sentence,
            verify_context=True,
        )
    ]


def run_sweeps(raw, mode="draft", *, history=None, sentence_cap=None):
    blocks, sections = parse(raw)
    observations = {"em_dashes": observe_emdashes(blocks, sections)}
    hits = []
    hits += sweep_fragments(blocks)
    hits += sweep_announcements(blocks)
    hits += sweep_category_claims(blocks)
    hits += sweep_burstiness(blocks)
    hits += sweep_wh_scaffolding(blocks)
    hits += sweep_scenarios_and_echoes(blocks)
    hits += sweep_displaced_agent(blocks)
    hits += sweep_performed_accuracy(blocks)
    hits += sweep_empty_emphasis(blocks)
    hits += sweep_unicode(blocks)
    hits += sweep_citation_artifacts(blocks)
    hits += sweep_tracking_parameters(blocks)
    hits += sweep_template_placeholders(blocks)
    hits += sweep_section_breaks(raw)
    hits += sweep_reply_shapes(blocks)
    if history is not None:
        hits += sweep_history(blocks, history)
    if sentence_cap is not None:
        hits += sweep_sentence_cap(blocks, sentence_cap)
    if mode == "final":
        hits += sweep_finalization_artifacts(raw)
    hits.sort(key=lambda h: (h["line"], h["pattern"]))
    candidates = {
        "assistant_chatter": find_assistant_chatter_candidates(blocks),
    }
    return hits, candidates, observations


# --- Result -----------------------------------------------------------------


class PatternCountError(Exception):
    """`ai-anti-patterns.md` could not be counted. Carries an actionable message."""


def count_patterns(path=ANTI_PATTERNS_FILE):
    """How many patterns `ai-anti-patterns.md` defines.

    Raises PatternCountError rather than falling back to a guess: a coverage
    note built on a wrong total understates what went unexamined, which is the
    exact failure the note exists to prevent. A run that cannot count is a run
    that reports nothing.
    """
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as exc:
        # strerror is None on some OSError shapes, which would render the cause
        # as "None"; the exception's own str is the fallback.
        raise PatternCountError(
            f"error: cannot read the pattern file at {path} ({exc.strerror or exc}) — "
            "it ships beside this script, so a missing or unreadable copy means "
            "a broken install; reinstall the plugin"
        ) from exc
    except UnicodeDecodeError as exc:
        # Not an OSError, so it needs its own branch or it escapes as a
        # traceback — a crash where the contract promises exit 2.
        raise PatternCountError(
            f"error: the pattern file at {path} is not valid UTF-8 — its headings "
            "are counted from decoded text; re-save it as UTF-8"
        ) from exc

    numbers = sorted(int(n) for n in PATTERN_HEADING_NUMBER.findall(text))
    total = len(numbers)
    # The floor is strictly above the examined count, not zero. This script's
    # whole contract is that it covers a minority: at four the note reports zero
    # unexamined while `not_run_judgment` still names twelve checks it did not
    # run, and below four the arithmetic goes negative ("-1 of the 3 patterns
    # were not examined"). Both are structured nonsense, which is worse than no
    # report at all.
    if total <= PATTERNS_EXAMINED:
        raise PatternCountError(
            f"error: {path} defines {total} numbered pattern(s), not more than "
            f"the {PATTERNS_EXAMINED} this script sweeps for — the coverage note "
            "reports how many patterns went unexamined, which is only meaningful "
            "for a catalog larger than the sweep; every pattern is an H2 heading "
            'opening with its number ("## 12. AI Vocabulary Contamination"), so '
            "check the file was not truncated"
        )
    return numbers


class _DraftText:
    """The draft as one casefolded, whitespace-collapsed string, with the source
    line of every character, so a quote can be found and placed.

    Blockquote markers are dropped from each line first: a quoted sentence that
    wraps keeps no `>` between its words. Everything else is the draft as written.
    """

    def __init__(self, raw):
        words, lines = [], []
        # Lines split on newline only, as the sweeps number them.
        for number, line in enumerate(raw.split("\n"), 1):
            for word in BLOCKQUOTE_MARKER.sub("", line).split():
                words.append(word.casefold())
                lines.append(number)
        self.text = " ".join(words)
        self.char_line = []
        for word, number in zip(words, lines):
            self.char_line.extend([number] * (len(word) + 1))

    def spans(self, quote):
        """(first line, last line) of every place `quote` occurs."""
        needle = " ".join(quote.split()).casefold()
        found = []
        start = self.text.find(needle)
        while needle and start != -1:
            last = start + len(needle) - 1
            found.append((self.char_line[start], self.char_line[last]))
            start = self.text.find(needle, start + 1)
        return found


def check_review_log(raw, hits, log_text, catalog, sentence_cap=None):
    """The log's state and its problems, checked against the draft and the hits.

    The check is mechanical: entries exist, quotes are the draft's own text, and
    each hit has its own disposition, an item whose quote covers the hit's line.
    It cannot tell a careful read from a careless one; it makes skipping the read
    visible.
    """
    lines = log_text.split("\n")
    problems = []
    first = next((line for line in lines if line.strip()), "")
    header = LOG_HEADER.match(first.strip())
    if not header:
        return "incomplete", [
            "the log's first line must be 'review: full' or 'review: targeted'"
        ]
    kind = header[1].lower()
    if kind == "targeted" and (
        sentence_cap is None or sentence_cap > TARGETED_SENTENCE_CAP
    ):
        problems.append(
            "a targeted log is for the short-reply review: run with "
            f"--sentence-cap {TARGETED_SENTENCE_CAP} or less, or log a full review"
        )
    draft = _DraftText(raw)
    entries = {}
    current = None
    for number, line in enumerate(lines, 1):
        stripped = line.strip()
        if not stripped or LOG_HEADER.match(stripped):
            continue
        entry = LOG_ENTRY.match(stripped)
        if entry:
            current = entry[1]
            entries.setdefault(current, [])
            continue
        item = LOG_ITEM.match(stripped)
        if not item:
            problems.append(f"log line {number}: not an entry or an item: {stripped}")
            continue
        if current is None:
            problems.append(f"log line {number}: item before any pattern entry")
            continue
        action, body = item[1].lower(), item[2]
        if action == "advice":
            continue
        quote, sep, reason = body.rpartition(" | ")
        if not sep or not quote.strip() or not reason.strip():
            problems.append(f"log line {number}: {action} needs '<text> | <reason>'")
            continue
        if action == "changed":
            old, arrow, quote = quote.rpartition("=>")
            if not arrow or not old.strip():
                problems.append(
                    f"log line {number}: changed needs '<old> => <new> | <reason>', "
                    "or '<old> => | <reason>' for a deletion"
                )
                continue
            if not quote.strip():
                continue
        spans = draft.spans(quote)
        if not spans:
            problems.append(
                f"log line {number}: the quoted text is not in the draft: "
                f"{quote.strip()}"
            )
            continue
        if action in ("kept", "artifact", "open"):
            entries[current].append((action, spans))

    wanted = catalog if kind == "full" else TARGETED_REVIEW
    missing = [f"#{n}" for n in wanted if f"#{n}" not in entries]
    if missing:
        problems.append("no entry for " + ", ".join(missing))

    # One overlap item stands for a run repeated across the history: those
    # hits share a draft line, run length and text, and differ only in the
    # earlier piece. `context` is truncated, so the length tells runs apart.
    units, overlaps = [], set()
    for found in hits:
        if found["pattern"] == HISTORY_SWEEP[0]:
            key = (found["line"], found["detail"].split()[0], found["context"])
            if key in overlaps:
                continue
            overlaps.add(key)
        units.append(found)

    # Each hit needs an item of its own: a bipartite match of hits to the
    # items that may dispose of them, so the order of items cannot matter.
    candidates = []
    for found in units:
        ids = (
            found["pattern"].split("/")
            if found["pattern"].startswith("#")
            else [found["pattern"]]
        )
        line = found["line"]
        # A required hit is corrected, not kept: only a segmentation artifact
        # or an open finding (a confirmed defect left in place) stands for it.
        if found["review"] != "required":
            allowed = ("kept", "artifact", "open")
        elif found["verify_context"]:
            allowed = ("artifact", "open")
        else:
            allowed = ("open",)
        candidates.append(
            [
                (pattern, index)
                for pattern in ids
                for index, (action, spans) in enumerate(entries.get(pattern, []))
                if action in allowed
                and any(first <= line <= last for first, last in spans)
            ]
        )

    owner = {}

    def assign(hit_index, seen):
        for item in candidates[hit_index]:
            if item in seen:
                continue
            seen.add(item)
            if item not in owner or assign(owner[item], seen):
                owner[item] = hit_index
                return True
        return False

    for hit_index, found in enumerate(units):
        if not assign(hit_index, set()):
            ids = (
                found["pattern"].split("/")
                if found["pattern"].startswith("#")
                else [found["pattern"]]
            )
            problems.append(
                f"hit {found['pattern']} on draft line {found['line']} has no "
                f"item of its own under {' or '.join(ids)} quoting text on line "
                f"{found['line']} (kept and artifact need a contextual hit; "
                "artifact on a required hit needs verify_context)"
            )
    if problems:
        return "incomplete", problems
    opened = any(action == "open" for items in entries.values() for action, _ in items)
    return ("open" if opened else kind), problems


def result(
    path,
    hits,
    candidates,
    observations,
    patterns_total,
    mode="draft",
    *,
    history=False,
    sentence_cap=None,
    review_log=None,
):
    """The full result object.

    `coverage` is not decoration. This script examines a minority of the
    patterns, and an empty `hits` on its own reads as "the check passed" rather
    than "the counting half passed". Every consumer sees what was not examined
    in the same object that tells it what was.
    """
    examined = PATTERNS_EXAMINED
    supplemental = list(SUPPLEMENTAL_SWEEPS)
    if mode == "final":
        supplemental.append(FINAL_SUPPLEMENTAL_SWEEP)
    if history:
        supplemental.append(HISTORY_SWEEP)
    if sentence_cap is not None:
        supplemental.append(SENTENCE_CAP_SWEEP)
    if review_log is None:
        review_log = {
            "state": "not supplied",
            "problems": [
                "the sweep is not the review: read the draft against every "
                "pattern's test, write the log, then pass it with --log"
            ],
        }
    return {
        "ok": True,
        "path": str(path),
        "mode": mode,
        "review_log": review_log,
        "hits": hits,
        "candidates": candidates,
        "observations": observations,
        "coverage": {
            "ran": [f"{number} {name}" for number, name in COUNTING_SWEEPS],
            "supplemental_checks": [
                f"{number} {name}" for number, name in supplemental
            ],
            "not_run_judgment": [
                f"{number} {name}" for number, name in JUDGMENT_SWEEPS
            ],
            "patterns_examined": examined,
            "patterns_total": patterns_total,
            "note": (
                f"{patterns_total - examined} of the {patterns_total} patterns "
                "have no counting sweep. On non-English text, English-only "
                "matches are not coverage. The reply cues cover English and Russian. "
                "Counts based on whitespace and sentence punctuation are not "
                "language-aware. An empty hits list is not an "
                "anti-pattern check: the judgment sweeps in not_run_judgment and "
                "the rest of references/ai-anti-patterns.md still need a read."
            ),
        },
    }


def read_history(path, draft):
    mode = path.stat().st_mode
    if stat.S_ISDIR(mode):
        files = sorted(entry for entry in path.iterdir() if entry.is_file())
    elif stat.S_ISREG(mode):
        files = [path]
    else:
        raise ValueError(f"{path} is not a regular file or directory")

    draft = draft.resolve()
    for piece in files:
        if piece.resolve() == draft:
            continue
        try:
            yield piece, piece.read_text(encoding="utf-8")
        except UnicodeDecodeError as exc:
            raise ValueError(f"{piece} is not valid UTF-8") from exc


def main(argv=None):
    parser = argparse.ArgumentParser(
        prog="sweep.py",
        description="Counting sweeps of the Pass 1 anti-pattern check.",
    )
    parser.add_argument("draft", help="path to the draft markdown file")
    parser.add_argument(
        "--mode",
        choices=("draft", "final"),
        default="draft",
        help="draft permits placeholders; final reports unresolved draft machinery",
    )
    parser.add_argument("--log", type=Path, help="the review log for this draft")
    parser.add_argument("--history", type=Path, help="UTF-8 file or flat directory")
    parser.add_argument(
        "--sentence-cap", type=int, help="positive prose sentence maximum"
    )
    args = parser.parse_args(argv)
    if args.sentence_cap is not None and args.sentence_cap < 1:
        parser.error("--sentence-cap must be a positive integer")

    path = Path(args.draft)
    try:
        raw = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        print(
            f"error: no such file: {path} — pass the path to the draft to sweep",
            file=sys.stderr,
        )
        return 2
    except IsADirectoryError:
        print(
            f"error: {path} is a directory — pass the draft file itself",
            file=sys.stderr,
        )
        return 2
    except PermissionError:
        print(
            f"error: cannot read {path} — check the file's permissions",
            file=sys.stderr,
        )
        return 2
    except UnicodeDecodeError:
        print(
            f"error: {path} is not valid UTF-8 — the sweep counts characters, so "
            "it needs decodable text; re-save the draft as UTF-8",
            file=sys.stderr,
        )
        return 2

    # Counted before the sweep runs: a report this script cannot state the
    # coverage of is a report it must not print at all.
    try:
        catalog = count_patterns()
    except PatternCountError as exc:
        print(exc, file=sys.stderr)
        return 2

    try:
        hits, candidates, observations = run_sweeps(
            raw,
            args.mode,
            history=read_history(args.history, path)
            if args.history is not None
            else None,
            sentence_cap=args.sentence_cap,
        )
    except (OSError, ValueError) as exc:
        print(f"error: cannot read history at {args.history}: {exc}", file=sys.stderr)
        return 2

    review_log = None
    if args.log is not None:
        try:
            log_text = args.log.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as exc:
            print(
                f"error: cannot read the review log at {args.log}: {exc} — pass "
                "the UTF-8 log written while reading this draft",
                file=sys.stderr,
            )
            return 2
        state, problems = check_review_log(
            raw, hits, log_text, catalog, args.sentence_cap
        )
        review_log = {"state": state, "problems": problems}
    print(
        json.dumps(
            result(
                path,
                hits,
                candidates,
                observations,
                len(catalog),
                args.mode,
                history=args.history is not None,
                sentence_cap=args.sentence_cap,
                review_log=review_log,
            ),
            indent=2,
        )
    )
    if review_log is not None and review_log["problems"]:
        for problem in review_log["problems"]:
            print(f"review log: {problem}", file=sys.stderr)
        return 3
    if review_log is not None and review_log["state"] == "open":
        print(
            "review log: complete, with open findings — the artifact is not ready",
            file=sys.stderr,
        )
        return 3
    if args.mode == "final" and review_log is None:
        print(
            "review log: not supplied — a final run reports readiness only with "
            "--log; the sweep is not the review",
            file=sys.stderr,
        )
        return 3
    return 1 if hits else 0


# Entry-point guard per `jbaruch/coding-policy: file-hygiene` — the script runs
# when executed and stays importable for testing or reuse.
if __name__ == "__main__":
    sys.exit(main())
