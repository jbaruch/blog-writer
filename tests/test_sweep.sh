#!/usr/bin/env bash
# Outcome-based tests for sweep.py.
#
# Covers the behaviors the script promises in its header contract:
#   1. Exit codes — 0 with no hits, 1 with hits, 2 for every usage/tool error.
#   2. Coverage is always stated — the report names what ran and what did not on
#      a zero-hit run too, and never prints a bare "clean". This is the contract
#      that stops a passing sweep from displacing the contextual read.
#   3. #7/#8 em-dash observations — report exact pairs and per-section counts
#      without producing hard findings or changing the exit code.
#   5. #3/#4 fragment chains — fires on a run of short sentences, not on a
#      shorter run, and not on a list of short items. Blockquotes count as
#      prose; sentence boundaries survive a trailing capital.
#   6. #14 low burstiness — fires on a monotone run, not on varied lengths.
#   6b. #47 wh-clause scaffolding — fires on three distinct wh-forms or two
#      sentential "which" clauses in one paragraph, ignores questions, a
#      noun-attached "which", and the same forms spread across paragraphs.
#   6c. #48 invented imperative scenarios and #38 clipped-verb echo endings —
#      fire on the motivating reply and its siblings (English and Russian),
#      stay quiet on an instruction with no outcome, a how-to step, a
#      comparative ending, a question, and the reply's rewrite.
#   6d. #49 displaced agent — fires on "gets" allocations and on a thing that
#      sees or knows, in the reply that motivated it and in Russian; stays quiet
#      on a passive "gets merged", an idiom, a pronoun recipient, a person who
#      sees, and the reply's rewrite.
#   6e. #50 performed accuracy — fires on narrated care and on uncertainty
#      reports in English and Russian, stays quiet on plain approximations and
#      on the rewrites.
#   6f. #51 handling instructions, #52 essence claims, #31 verdict stamps and
#      #30 countdowns — fire on the corpus shapes, stay quiet on concrete tasks.
#   6g. #53 intent stamps, #54 disclaimed judgment, #55 production residue —
#      fire on the corpus shapes; the narrator's own "deliberately" and a
#      design brief named as a document stay quiet.
#   5c. #31 category claims — a subject-copula-category sentence is reported with
#      the claim as its token so the subject-swap test gets run and recorded; a
#      concrete claim about the same subject is not matched.
#   5b. #28/#30 announcement clauses — a cataphoric clause handing over to a
#      colon is reported with the clause as its token, a colon sentence that
#      names its own subject is not, and the catalog's fixed openers report as
#      contextual so a declared spoken connector stays the skill's disposition.
#   7. #18 unicode giveaways — an opening and closing curly quote report as one
#      finding with the combined count, not as two identical lines.
#   8. Markdown exclusions — a region is excluded only when it closes, so an
#      unterminated fence or a leading thematic break cannot sweep the draft
#      clean. Fenced code, frontmatter, HTML comments, headings
#      and asset placeholders do not contribute hits, for #18 as well as for the
#      sentence sweeps, with a control proving the sweep still fires in prose.
#   9. Abbreviation guard — "e.g." does not end a sentence, so it cannot
#      manufacture a fragment chain.
#  10. Output shape — valid JSON carrying each hit's documented fields, and
#      `verify_context` set on the sentence-counting sweeps only, since that is
#      the flag SKILL.md routes on.
#  11. Judgment patterns are never reported — the watchlist families stay with
#      the agent, so no hit may carry #1, #7, #8, #10, #12, #17, #32, #35,
#      #36, #40, #41, or #42.
#  12. Coverage total — read from references/ai-anti-patterns.md on every run,
#      never a literal. A file that cannot be counted exits 2 rather than
#      reporting a guessed figure, and so does a catalog no larger than the
#      sweep's own examined count, which would report zero unexamined or drive
#      the note negative.
#  13. Draft/final modes — draft mode permits the five supported placeholders
#      and VERIFY comments; final mode reports every unresolved marker while
#      accepting ordinary headings, lists, tables, and repeated title metadata.
#  14. Interface residue — standalone contentReference and oaicite tokens,
#      Perplexity uploads, and generalized writing wrappers report their exact
#      token and source line. Ambiguous assistant-chatter phrases are reported
#      as candidates, not findings, with legitimate reader invitations covered.
#  15. Entry-point guard — importing the module runs nothing.
#
# Approach: every fixture is written programmatically into a suite-owned temp
# directory, so the suite touches no network, clock, randomness, or real draft.
#
# Run: bash tests/test_sweep.sh

# Shell options are set inside main() rather than at file scope: the entry-point
# guard below makes this file sourceable, and a sourced file must not change the
# caller's shell options.
#
# The suite drops `-e` under `jbaruch/coding-policy: error-handling`'s
# aggregate-reporting carve-out — each case is independent, every exit code is
# captured explicitly, and main() returns non-zero if any case failed.
#
# Every fixture lives inside one suite-owned root, so a single EXIT trap removes
# them all. `return 0` keeps cleanup from rewriting the suite's exit status.

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills/blog-writer" && pwd)
readonly SCRIPT="${SCRIPT_DIR}/sweep.py"

pass_count=0
fail_count=0

fail() {
  echo "    FAIL: $1" >&2
  fail_count=$((fail_count + 1))
}

ok() {
  pass_count=$((pass_count + 1))
}

# Writes $2 to a fixture named $1 and sweeps it. Sets CASE_OUT and CASE_RC.
sweep_fixture() {
  local name=$1
  local body=$2
  sweep_fixture_mode "$name" "$body" draft
}

# Writes $2 to a fixture named $1 and sweeps it in $3. Sets CASE_OUT and CASE_RC.
sweep_fixture_mode() {
  local name=$1
  local body=$2
  local mode=$3
  shift 3
  local fixture="${SUITE_TMP}/${name}.md"

  printf '%s\n' "$body" >"$fixture"
  CASE_OUT=$("$PYTHON" "$SCRIPT" --mode "$mode" "$@" "$fixture" 2>"${SUITE_TMP}/err")
  CASE_RC=$?
  CASE_ERR=$(cat "${SUITE_TMP}/err")
}

# The findings, flattened to one line each. The coverage object names every
# sweep on every run, so a negative assertion against the whole document would
# always match coverage's own "ran" list and never fail.
hit_lines() {
  jq -r '.hits[] | "\(.pattern) \(.label) \(.detail)"' <<<"$CASE_OUT"
  return 0
}

# Asserts the sweep of $2 exits $3 and that its FINDINGS do ($4=yes) or do not
# ($4=no) mention $5.
assert_sweep() {
  local label=$1 body=$2 expect_rc=$3 want=$4 needle=$5
  local found

  sweep_fixture "$(echo "$label" | tr -c 'a-zA-Z0-9' '_')" "$body"

  if [ "$CASE_RC" -ne "$expect_rc" ]; then
    fail "${label}: expected exit ${expect_rc}, got ${CASE_RC} (stderr: ${CASE_ERR}) findings: $(hit_lines | tr '\n' ';')"
    return 1
  fi

  found=$(hit_lines)
  if [ "$want" = "yes" ] && ! grep -qF "$needle" <<<"$found"; then
    fail "${label}: findings do not mention '${needle}' (findings: ${found:-none})"
    return 1
  fi
  if [ "$want" = "no" ] && grep -qF "$needle" <<<"$found"; then
    fail "${label}: findings should not mention '${needle}' but do"
    return 1
  fi

  ok
  echo "  ${label}"
  return 0
}

# Asserts the sweep of $2 exits $3 and that the jq filter $4 holds on the result.
# Used for the coverage object, which is deliberately not a finding.
assert_json() {
  local label=$1 body=$2 expect_rc=$3 filter=$4

  sweep_fixture "$(echo "$label" | tr -c 'a-zA-Z0-9' '_')" "$body"

  if [ "$CASE_RC" -ne "$expect_rc" ]; then
    fail "${label}: expected exit ${expect_rc}, got ${CASE_RC} (stderr: ${CASE_ERR})"
    return 1
  fi
  if ! jq -e "$filter" <<<"$CASE_OUT" >/dev/null; then
    fail "${label}: filter '${filter}' did not hold on the result"
    return 1
  fi

  ok
  echo "  ${label}"
  return 0
}

# Asserts a mode-specific run exits $4 and satisfies jq filter $5.
assert_json_mode() {
  local label=$1 body=$2 mode=$3 expect_rc=$4 filter=$5
  shift 5

  sweep_fixture_mode "$(echo "$label" | tr -c 'a-zA-Z0-9' '_')" "$body" "$mode" "$@"

  if [ "$CASE_RC" -ne "$expect_rc" ]; then
    fail "${label}: expected exit ${expect_rc}, got ${CASE_RC} (stderr: ${CASE_ERR})"
    return 1
  fi
  if ! jq -e "$filter" <<<"$CASE_OUT" >/dev/null; then
    fail "${label}: filter '${filter}' did not hold on the result"
    return 1
  fi

  ok
  echo "  ${label}"
  return 0
}

# Asserts the first hit whose pattern is $4 sits on line $5.
assert_hit_line() {
  local label=$1 body=$2 pattern=$3 expect_line=$4
  local actual

  sweep_fixture "$(echo "$label" | tr -c 'a-zA-Z0-9' '_')" "$body"
  actual=$(jq -r --arg p "$pattern" 'first(.hits[] | select(.pattern == $p) | .line) // "none"' <<<"$CASE_OUT")

  if [ "$actual" != "$expect_line" ]; then
    fail "${label}: expected ${pattern} on line ${expect_line}, got ${actual}"
    return 1
  fi

  ok
  echo "  ${label}"
  return 0
}

# Asserts the first paired em-dash observation sits on line $3.
assert_emdash_observation_line() {
  local label=$1 body=$2 expect_line=$3
  local actual

  sweep_fixture "$(echo "$label" | tr -c 'a-zA-Z0-9' '_')" "$body"
  actual=$(jq -r 'first(.observations.em_dashes.paired_asides[].line) // "none"' <<<"$CASE_OUT")

  if [ "$actual" != "$expect_line" ]; then
    fail "${label}: expected paired em-dash observation on line ${expect_line}, got ${actual}"
    return 1
  fi

  ok
  echo "  ${label}"
  return 0
}

main() {
  set -uo pipefail

  if ! command -v python3 >/dev/null; then
    echo "error: python3 not found on PATH — sweep.py needs it; install python3 and re-run" >&2
    exit 2
  fi
  PYTHON=python3

  if ! SUITE_TMP=$(mktemp -d); then
    echo "error: could not create the suite temp directory — check TMPDIR is writable" >&2
    exit 1
  fi
  cleanup_suite_tmp() {
    rm -rf "$SUITE_TMP"
    return 0
  }
  trap cleanup_suite_tmp EXIT

  echo "test_sweep"

  # 1. Exit codes and the coverage contract
  local clean_draft='# Title

The deploy took ninety seconds. Before the rewrite it ran for forty-five minutes,
which everyone had quietly accepted as simply the cost of shipping anything at all.

We cut it.'

  assert_json "clean draft exits 0 with no hits" "$clean_draft" 0 '(.hits | length) == 0'
  assert_json "clean draft still names what ran" "$clean_draft" 0 '(.coverage.ran | length) == 18'
  assert_json "clean draft names supplemental checks" "$clean_draft" 0 '(.coverage.supplemental_checks | length) == 5'
  assert_json "clean draft still names what did not run" "$clean_draft" 0 '(.coverage.not_run_judgment | length) == 21'
  assert_json "em-dash verdicts are routed to judgment" "$clean_draft" 0 \
    '([.coverage.ran[] | select(startswith("#7 ") or startswith("#8 "))] | length) == 0 and ([.coverage.not_run_judgment[] | select(startswith("#7 ") or startswith("#8 "))] | length) == 2'
  # The total is read out of the pattern file, never restated here — a literal
  # in the suite would be the same stale second copy the script stopped keeping.
  # grep's status is captured explicitly rather than discarded by the command
  # substitution: an unreadable catalog exits 2 and no-match exits 1, and both
  # would otherwise leave `defined` empty for a numeric test to choke on.
  local defined="" grep_rc=0
  defined=$(grep -cE '^## [0-9]+\. ' "${SCRIPT_DIR}/references/ai-anti-patterns.md") || grep_rc=$?
  if [ "$grep_rc" -ne 0 ]; then
    fail "could not count patterns in references/ai-anti-patterns.md (grep exit ${grep_rc})"
  elif [ "$defined" -lt 2 ]; then
    fail "references/ai-anti-patterns.md reported only ${defined} pattern(s)"
  else
    assert_json "clean draft states partial coverage" "$clean_draft" 0 ".coverage.patterns_examined == 20 and .coverage.patterns_total == ${defined} and (.coverage.note | length) > 0"
  fi

  # The contract's core guarantee: a zero-hit run must still carry coverage, so
  # no consumer can read an empty hits list as "the check passed".
  sweep_fixture coverage_on_clean "$clean_draft"
  if ! jq -e '(.hits | length) == 0 and (.coverage | has("note")) and (.coverage.patterns_examined < .coverage.patterns_total)' <<<"$CASE_OUT" >/dev/null; then
    fail "a zero-hit run does not carry the coverage statement"
  else
    ok
    echo "  a zero-hit run still carries coverage"
  fi

  # 2. #7/#8 em-dash observations
  assert_json "a real pair is an observation, not a hard finding" \
    'Three facilities — Austin, Berlin, Osaka — ran the nightly job without complaint.' \
    0 '(.hits | length) == 0 and .observations.em_dashes.total == 2 and .observations.em_dashes.paired_asides == [{"line":1,"token":"— Austin, Berlin, Osaka —","context":"Three facilities — Austin, Berlin, Osaka — ran the nightly job without complaint."}]'

  # Two asides in adjacent sentences are not one pair. Matching over the whole
  # paragraph would join the dash of one sentence to the dash of the next.
  assert_json "observations do not pair across a sentence boundary" \
    'The build broke — again, predictably. Nobody noticed for a while — the alerts were off.' \
    0 '.observations.em_dashes.total == 2 and (.observations.em_dashes.paired_asides | length) == 0'

  # Regression: two list items each ending in an em-dash aside were reported as
  # a single pair spanning both items.
  assert_json "observations do not pair across two list items" \
    '- **Surface scan** — matches known pattern forms
- **Skeleton scan** — compares grammatical shape' \
    0 '.observations.em_dashes.total == 2 and (.observations.em_dashes.paired_asides | length) == 0'

  assert_json "high em-dash density remains an observation" \
    '## Section

One — two — three — four dashes live in this single section of the draft.' \
    0 '(.hits | length) == 0 and .observations.em_dashes.sections == [{"heading":"## Section","line":1,"count":3}]'

  assert_json "observations carry density below the former threshold too" \
    '## Section

The build broke — twice that week. Nobody filed a ticket — we all just moved on.' \
    0 '.observations.em_dashes.sections == [{"heading":"## Section","line":1,"count":2}]'

  assert_json "em-dash observations count per section" \
    '## First

The build broke — twice that week. Nobody filed a ticket — we all moved on.

## Second

The deploy stalled — briefly, that time. The alert stayed quiet — as it always does.' \
    0 '[.observations.em_dashes.sections[].count] == [2,2] and .observations.em_dashes.total == 4'

  assert_json "em-dash spacing observes all neighbor forms" \
    'A — B and C—D and E —F and G— H.' \
    0 '.observations.em_dashes.spacing == {"spaced":1,"closed":1,"mixed":2,"boundary":0} and .observations.em_dashes.total == 4 and (.hits | length) == 0'

  assert_json "em-dash spacing keeps line boundaries separate" \
    $'—Leading text\nTrailing text—' \
    0 '.observations.em_dashes.spacing == {"spaced":0,"closed":0,"mixed":0,"boundary":2}'

  assert_json "em-dash spacing excludes code and comments" \
    $'Text — here.\n\n```text\nCode—here\n```\n\n<!-- Hidden—dash -->' \
    0 '.observations.em_dashes.spacing == {"spaced":1,"closed":0,"mixed":0,"boundary":0} and .observations.em_dashes.total == 1'

  assert_json "em-dash spacing and totals exclude headings consistently" \
    $'## Heading — aside\n\nText — here.\n\n### Another—heading\n\nThe draft uses ordinary punctuation.' \
    0 '.observations.em_dashes.spacing == {"spaced":1,"closed":0,"mixed":0,"boundary":0} and .observations.em_dashes.total == 1 and ([.observations.em_dashes.spacing[]] | add) == .observations.em_dashes.total'

  # 4c. #31 category claims
  assert_sweep "#31 fires on a subject-copula-category claim" \
    'Context is an engineering problem: artifacts you version, tools you match to the job, and a number that tells you whether any of it helped.' \
    1 yes "category claim"

  assert_sweep "#31 does not fire on a concrete claim about the same subject" \
    'Your context window is not a giant drawer. Break it into artifacts you can version and test, then measure what each piece buys you.' \
    0 no "category claim"

  assert_json "#43 is named in the judgment coverage so it cannot be skipped silently" \
    'A paragraph of ordinary prose that carries no findings, written plainly so only the coverage object is under test.' \
    0 '[.coverage.not_run_judgment[] | select(startswith("#43"))] | length == 1'

  assert_json "#46 corrective framing stays a judgment, never a hit" \
    'The results should be treated as indicative rather than conclusive, and the survey does not by itself establish a cause.' \
    0 '([.coverage.not_run_judgment[] | select(startswith("#46 "))] | length == 1) and ([.hits[] | select(.pattern == "#46")] | length == 0)'

  assert_json "#31 reports the claim as its token and stays contextual" \
    'Onboarding is a design problem, and the fix is a checklist nobody reads twice.' \
    1 '[.hits[] | select(.pattern == "#31")] | length == 1 and (.[0].token == "Onboarding is a design problem") and (.[0].review == "contextual")'

  # 4b. #28/#30 announcement clauses
  assert_sweep "#28/#30 fires on a cataphoric clause before a colon" \
    'Four things quietly wreck that architecture, and they all have names: the stuffed prompt, the wrong tool, the goldfish, and the eval nobody runs.' \
    1 yes "announcement clause"

  assert_sweep "#28/#30 does not fire when the clause names its own subject" \
    'The release checklist has three steps: freeze the branch, run the migration on the replica, and tag the build once the smoke tests are green.' \
    0 no "announcement clause"

  assert_sweep "#28/#30 fires on a catalog opener" \
    'We shipped the migration on Tuesday and the rollback took nine minutes. Here is the thing, nobody had read the runbook since 2023.' \
    1 yes "announcement clause"

  assert_json "#28/#30 reports the clause as its token and stays contextual" \
    'Four things quietly wreck that architecture, and they all have names: the stuffed prompt, the wrong tool, the goldfish, and the eval nobody runs.' \
    1 '[.hits[] | select(.pattern == "#28/#30")] | length == 1 and (.[0].token == "and they all have names") and (.[0].review == "contextual")'

  assert_json "#28/#30 is named in the coverage statement" \
    'A paragraph that carries no findings at all, written plainly so the coverage object is the only thing under test here.' \
    0 '[.coverage.ran[] | select(startswith("#28/#30"))] | length == 1'

  # 4. #3/#4 fragment chains
  assert_sweep "#3/#4 fires on three short sentences" \
    'It failed. We knew. Nobody cared. Then the pager went off at three in the morning.' \
    1 yes "fragment chain"

  assert_sweep "#3/#4 does not fire on two short sentences" \
    'It failed. We knew. Then the pager went off at three in the morning and stayed on.' \
    0 no "fragment chain"

  # A list of short items is a list, not a fragment chain.
  assert_sweep "#3/#4 does not fire on a list of short items" \
    '- one thing
- another thing
- a third thing
- a fourth thing' \
    0 no "fragment chain"

  assert_json "Goldratt cadence stays a reported contextual match" \
    'Can all of this be fixed? And what if each improvement moves the bottleneck somewhere else? Goldratt would recognize this factory.' \
    1 '(.hits | length) == 1 and .hits[0].pattern == "#14" and .hits[0].review == "contextual" and .hits[0].verify_context == true'

  assert_json "#47 fires on three distinct wh-forms in one paragraph" \
    'That is where the agent earns its keep. What matters is how the context gets assembled before the model sees anything at all.' \
    1 '[.hits[] | select(.pattern == "#47")] | length == 1 and .[0].token == "how, what, where" and .[0].review == "contextual" and .[0].verify_context == true and .[0].line == 1'
  assert_json "#47 fires on the social reply that motivated it" \
    "You can tell how far you've come because the bottleneck is now review and merge. Review queues more than doubled and merges in the biggest repos went from minutes to hours, so the green lane, which approves changes by risk, matters as much as the agent itself. Thank you both for bringing this talk to the conference, where attendees named it one of their favorite sessions." \
    1 '[.hits[] | select(.pattern == "#47") | .token] == ["how, where, which"]'
  assert_json "#47 stays quiet on the rewrite of that reply" \
    'The bottleneck is review and merge now. Review queues more than doubled, and merges in the biggest repos went from minutes to hours. The green lane approves changes by risk, and it matters as much as the agent. Thank you both for bringing the talk to the conference.' \
    0 'all(.hits[]; .pattern != "#47")'
  assert_json "#47 fires on two sentential which clauses" \
    'The retry loop hid the failure from the dashboard, which meant nobody saw it for a week, which made the outage longer.' \
    1 'any(.hits[]; .pattern == "#47" and (.detail | contains("2 sentential which")))'
  assert_json "#47 ignores wh-forms in questions" \
    'Why does the build fail on the second run? How do we know the cache is the cause? Where does the runner write its log?' \
    1 'all(.hits[]; .pattern != "#47")'
  assert_json "#47 ignores a noun-attached which" \
    'The agent, which had already failed twice, tried again with a longer timeout, which had worked for the previous release.' \
    0 'all(.hits[]; .pattern != "#47")'
  assert_json "#47 counts per paragraph, not per document" \
    $'What changed was the cache layer and its eviction policy.\n\nThe team that owns it shipped how the eviction works.\n\nNobody asked why the old policy existed in the first place.' \
    0 'all(.hits[]; .pattern != "#47")'

  assert_json "#48 and #38 fire on the reply that motivated them" \
    "Per-agent identity on its own doesn't narrow any agent's permissions, because the role still sets them. Put ten agents on one role that can delete production buckets and any of the ten still can; CloudTrail will just tell you which one did." \
    1 '([.hits[] | select(.pattern == "#48") | [.token, .review]] == [["Put", "contextual"]]) and ([.hits[] | select(.pattern == "#38") | [.token, .review]] == [["did", "contextual"]])'
  assert_json "#48 and #38 stay quiet on the rewrite of that reply" \
    'Per-agent identity does not narrow permissions, because the role sets them. If ten agents share a role that can delete production buckets, each of them can delete those buckets. CloudTrail records which agent made the call.' \
    0 'all(.hits[]; .pattern != "#48" and .pattern != "#38")'
  assert_json "#48 fires on a comma-and outcome" \
    'Give an agent the job of fixing failing checks, and the cheapest way to get CI green is editing or skipping the test.' \
    1 '[.hits[] | select(.pattern == "#48") | .token] == ["Give"]'
  assert_json "#48 fires on the Russian second-person future" \
    'Посадишь десять агентов на одну роль, которая может удалять продовые бакеты, и любой из десяти по-прежнему сможет.' \
    1 '[.hits[] | select(.pattern == "#48") | .token] == ["Посадишь"]'
  assert_json "#48 ignores an instruction with no outcome clause" \
    'Send me the deck and I will review it before the meeting on Friday. Run the full test suite and check the log for the flaky timeout.' \
    0 'all(.hits[]; .pattern != "#48")'
  assert_json "#38 echo fires after but" \
    'Model prices will keep falling and that part will settle on its own, but quality won'"'"'t.' \
    1 '[.hits[] | select(.pattern == "#38") | .token] == ["won'"'"'t"]'
  assert_json "#38 echo fires on a paragraph-final elided verb" \
    'Speeding up a machine that is not the bottleneck only grows the pile of inventory in front of the one that is.' \
    1 '[.hits[] | select(.pattern == "#38") | .token] == ["is"]'
  assert_json "#38 echo ignores comparatives" \
    $'Agents read far more documentation than most humans do, but they still miss the one page that matters.\n\nThe new runner finishes the suite twice as fast as the old one did.' \
    0 'all(.hits[]; .pattern != "#38")'
  assert_json "#38 echo ignores a mid-paragraph ending with no turn" \
    'The second reviewer said it was. The release went out on Tuesday after the checks finished.' \
    0 'all(.hits[]; .pattern != "#38")'
  assert_json "#49 fires on the reply that motivated it" \
    "Back at work, attendees take the last twenty or so changes their team shipped and rebuild each one's timeline from the ticket, the pull request and the deploy log. Each timeline gets a timestamp for the request, the first commit, the opened pull request, the merge and the production deploy. DORA's lead time starts at the commit, so it never sees the time between the request and the first commit." \
    1 '([.hits[] | select(.pattern == "#49") | [.token, .review]] == [["Each timeline gets a", "contextual"], ["it never sees", "contextual"]])'
  assert_json "#49 stays quiet on the rewrite of that reply" \
    'Back at work, attendees take the last twenty or so changes their team shipped and, from the ticket, the pull request and the deploy log, write down when each was requested, first committed, opened as a pull request, merged and deployed. DORA'"'"'s lead time starts at the commit, so it does not measure the time between the request and the first commit.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "#49 fires on allocation series and Russian" \
    'The platform team gets a dashboard, and all developers get a command-line tool for the same data. Каждый агент получает свою роль в общем аккаунте.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["The platform team gets a", "all developers get a", "Каждый агент получает"]'
  assert_json "#49 ignores passive get, idioms, pronoun recipients and people who see" \
    'The pull request gets merged after the second review. It gets worse under load. We get a report every Monday morning from the deploy bot, usually before anyone has opened the dashboard. The reviewer sees the diff first.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "#49 reads visible prose: inline code is masked, emphasis is not a barrier" \
    $'The fixture contains `it knows` in its name. Each `Pod` gets its own address on the cluster network. Each *timeline* gets a timestamp from the deploy log.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["Each code gets its", "Each timeline gets a"]'
  assert_json "#49 ignores every-time, an object it, and fires on a plural the-subject" \
    $'Сервис каждый раз получает новый токен от сервера авторизации. People who rely on it never see the error in the dashboard.\n\nThen the developers get a CLI for the same data.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["the developers get a"]'
  assert_json "#49 ignores purpose clauses and an object it inside a relative clause" \
    $'Use the CLI to get the logs from the last deploy before you open a ticket.\n\nThe team that runs it decides when to page. Whoever wrote it knows why the retry is there.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "#49 ignores a pronoun recipient after a determiner" \
    $'From the API you get a token that expires after an hour.\n\nIn that case she gets a warning in the console before the job stops.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "#49 reads a that-clause subject it" \
    'The dashboard claims that it knows which jobs failed during the nightly run.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["it knows"]'
  assert_json "#49 ignores conjunctions, modals and degree idioms between subject and get" \
    $'Open the dashboard and get a token before the session expires.\n\nShe opens the app and gets a warning about the expired certificate. The users can get a token from the portal.\n\nThis gets a lot worse under load at the end of the quarter.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "#49 reads a perceiving it after a spaced dash or a parenthesis" \
    $'The stage is logged — it never sees the wait between the request and the commit.\n\nThe owner field (it knows the owner) stays in the record for every change.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["it never sees", "it knows"]'
  assert_json "#49 keeps a small-object allocation that is not a degree idiom" \
    'Each timeline gets a little clock icon next to the first commit in the report.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["Each timeline gets a"]'
  assert_json "#50 fires on narrated care and uncertainty reports" \
    $'I would like to be more precise about that year, and I cannot.\n\nThe tower is about seventy metres tall, though sources argue about the exact figure.\n\nOne honest note about dating comes from the survey, which gives two different years.' \
    1 '[.hits[] | select(.pattern == "#50") | [.token, .review]] == [["I would like to be more precise", "contextual"], ["sources argue", "contextual"], ["One honest note", "contextual"]]'
  assert_json "#50 fires on the Russian forms" \
    'Это возможная гипотеза, но не установленный факт, поэтому лучше рассказать о главном.' \
    1 '[.hits[] | select(.pattern == "#50") | .token] == ["не установленный факт"]'
  assert_json "#50 stays quiet on plain approximations and the rewrites" \
    $'The concrete bridge opened in the late 1960s and carried four lanes from the start.\n\nThe chedi is roughly twenty-four metres tall, square at the base, with a ringed spire.\n\nPerhaps a million people lived here, which made it one of the great capitals of the region.' \
    0 'all(.hits[]; .pattern != "#50")'
  assert_json "#49 keeps an allocation whose object ends in -er" \
    'Each service gets a little helper that polls the queue every few seconds and restarts it.' \
    1 '[.hits[] | select(.pattern == "#49") | .token] == ["Each service gets a"]'
  assert_json "#51 fires on handling instructions in English and Russian" \
    $'Eighty percent of the tin went through three families, and that is worth sitting with.\n\nPut the phone down for thirty seconds and look at the water below the deck.\n\nИ держите в голове 1789 год, когда будете проходить через этот зал.' \
    1 '[.hits[] | select(.pattern == "#51") | [.token, .review]] == [["worth sitting with", "contextual"], ["Put the phone down", "contextual"], ["держите в голове", "contextual"]]'
  assert_json "#51 stays quiet on a concrete look-or-imagine task" \
    $'Find the freestanding rock to your left, which is Ko Tapu, and count the boats under it.\n\nIn your head, add some of that plaster back onto the bare brick of the chedi.' \
    0 'all(.hits[]; .pattern != "#51")'
  assert_json "#52 fires on essence claims" \
    $'Iron columns and Chinese tiles share one shopfront here, and that is the nineteenth century in one view.\n\nPhra That means relic, and that is the entire point of the place on the hill.\n\nВот это сопоставление и есть весь смысл этого эпизода про два зала музея.' \
    1 '[.hits[] | select(.pattern == "#52") | .token] == ["in one view", "entire point", "и есть весь"]'
  assert_json "#31 verdict stamps fire only as a short standalone sentence" \
    $'The king sat on the left side of the hall during audiences. That distinction matters. The posture matters for the reading of every statue in the courtyard here.\n\nЗал строили для приёмов, а не для жизни. Это важно.' \
    1 '[.hits[] | select(.label == "verdict stamp") | .token] == ["That distinction matters.", "Это важно."]'
  assert_json "#30 reports countdowns and importance stems" \
    $'One last thing before you leave the courtyard and walk back to the gate.\n\nThe interesting part is what they reconstructed the tower from after the fire.\n\nИ последнее: вход закрывают в пять, а билеты продают до половины пятого.' \
    1 '[.hits[] | select(.pattern == "#28/#30") | .token] == ["One last thing", "The interesting part", "И последнее"]'
  assert_json "#50 stays quiet on installed and pinned in Russian technical prose" \
    $'Если Docker не установлен, скрипт завершится с ошибкой и подскажет команду.\n\nВерсия зависимости не зафиксирована, поэтому сборка может поменяться.' \
    0 'all(.hits[]; .pattern != "#50")'
  assert_json "#50 fires on the catalog examples it lists" \
    $'What it originally sold, I cannot tell you, because the record does not say.\n\nI would rather have a hole in the story than fill it in with a guess.\n\nГод постройки точно не установлен, хотя дом стоит на старых планах.' \
    1 '[.hits[] | select(.pattern == "#50") | .token] == ["the record does not say", "I would rather have a hole in the story than fill it in", "точно не установлен"]'
  assert_json "#51 stays quiet on technical take-a and screen uses" \
    $'The constructor can take a second argument that sets the timeout for every call.\n\nThe integration tests take a minute to run on the shared runner.\n\nThe sensor ships without a screen and reports over the serial port.' \
    0 'all(.hits[]; .pattern != "#51")'
  assert_json "#51 fires on sink-in, spaced hold-on-to and an opening take-a-moment" \
    $'Ninety percent of the outages came from one config file. Let that sink in.\n\nHold on to that number when we get to the second incident later.\n\nTake a moment before you scroll to the graph below the table.' \
    1 '[.hits[] | select(.pattern == "#51") | .token] == ["Let that sink in", "Hold on to that", "Take a moment"]'
  assert_json "#52 stays quiet on literal one-view and single-image uses" \
    $'Package the app and its sidecar in a single image so the deploy stays atomic.\n\nThe dashboard shows every pod in one view, grouped by namespace and node.' \
    0 'all(.hits[]; .pattern != "#52")'
  assert_json "#30 reports the one idea to carry" \
    'Here is the one idea to carry through the trip, before the first temple and the river.' \
    1 '[.hits[] | select(.pattern == "#28/#30") | .token] == ["the one idea to carry"]'
  assert_json "#31 verdict stamp and #30 countdown survive emphasis markup" \
    $'The king sat on the left side of the hall during audiences. **That distinction matters.**\n\n**И последнее:** вход закрывают в пять, а билеты продают до половины пятого.' \
    1 '([.hits[] | select(.label == "verdict stamp") | .token] == ["That distinction matters."]) and ([.hits[] | select(.pattern == "#28/#30")] | length == 1)'
  assert_json "#49 keeps degree idioms quiet" \
    'After the refactor the code gets a lot cleaner, and the tests get a bit quicker on every run.' \
    0 'all(.hits[]; .pattern != "#49")'
  assert_json "wrapped lines still match #30, #50, #51 and #52" \
    $'One last\nthing before the gate.\n\nThe tower is about seventy metres, though sources\nargue about the exact figure.\n\nThree families held the tin, and that is worth\nsitting with for the rest of the walk.\n\nPhra That means relic, and that is the whole\npoint of the place on the hill.' \
    1 '[.hits[] | select(.pattern | test("^#(28/#30|50|51|52)$")) | .pattern] == ["#28/#30", "#50", "#51", "#52"]'
  assert_json "#30 reports a long-form opener once, not twice" \
    'The important thing to remember is to save the file before the build starts.' \
    1 '[.hits[] | select(.pattern == "#28/#30")] | length == 1'
  assert_json "#30 keeps a stem the long-form opener does not cover" \
    'The interesting part to note is that the cache survives a restart of the node.' \
    1 '[.hits[] | select(.pattern == "#28/#30") | .token] == ["The interesting part"]'
  assert_json "#51 stays quiet on take-a after a conjunction" \
    'The migration can lock the table and take a minute, so run it at night.' \
    0 'all(.hits[]; .pattern != "#51")'
  assert_json "#53 fires on intent stamps in English and Russian" \
    $'The staircase turns twice before the terrace. That is deliberate.\n\nThe square is open on the river side, and that is not an accident of layout.\n\nМане делал это намеренно, когда писал фон плоским и тёмным.\n\n«Это специально.»\n\nThe gate faces west, and that\'s not an accident of the road.' \
    1 '[.hits[] | select(.pattern == "#53") | [.token, .review]] == [["deliberate", "contextual"], ["is not an accident", "contextual"], ["намеренно", "contextual"], ["«Это специально", "contextual"], ["\u0027s not an accident", "contextual"]]'
  assert_json "#53 stays quiet on the narrator choosing deliberately" \
    'I am deliberately leaving the second gallery out of this walk because it closes at four.' \
    0 'all(.hits[]; .pattern != "#53")'
  assert_json "#54 fires on disclaimed judgment" \
    $'The queue is on one side of the road and the weavers are on the other. I am not going to make that into a lesson for anyone.\n\nThe arch is newer than the wall, and that is not a complaint about the arch.\n\nНикакого суждения тут нет, просто стоит один раз это заметить.' \
    1 '[.hits[] | select(.pattern == "#54") | .token] == ["not going to make that into", "is not a complaint", "Никакого суждения"]'
  assert_json "#55 fires on production residue" \
    $'The brief I was given asked a good question about the gate and the wall.\n\nThose details vary, and this episode should not turn a booking into a fact.\n\nФинальная фраза «Парижу понравилось» была бы красивой, но неверной.' \
    1 '[.hits[] | select(.pattern == "#55") | .token] == ["The brief", "this episode should not", "фраза «"]'
  assert_json "#55 stays quiet on a brief as the subject of the text" \
    $'Фраза «Привет, мир» была быстро переведена на русский язык.\n\nФраза «Привет, мир» появилась в 1978 году, а формула «цена × количество» даёт выручку.\n\nWe rewrote the brief for the second release after the pilot users complained.\n\nThis post will not cover pricing, and it should not be read as legal advice.\n\nThe brief interruption cost us two builds, as the brief outage showed.\n\nThe script must not run as root, and the reply must not exceed 4 KB.' \
    0 'all(.hits[]; .pattern != "#55")'
  assert_json "#55 fires on corrections of claims nobody made" \
    $'Do not try to assign all of that damage to one event.\n\nDo not rely on this recording for records like the longest tunnel.\n\nThe style gets called Sino-Portuguese, which is a slightly misleading name.\n\nВажно не преувеличивать: Осман не перестроил весь город.\n\nНо сводить всю перестройку к борьбе с восстаниями неправильно.\n\nИ ещё одна поправка к популярной истории.' \
    1 '[.hits[] | select(.pattern == "#55") | .token] | length == 6'
  assert_json "#55 sibling contradictions are a judgment" \
    'The gate is younger than the wall, and both were rebuilt after the fire.' \
    0 '[.coverage.not_run_judgment[] | select(startswith("#55 sibling"))] | length == 1'
  assert_json "#57 fires on status reports in English and Russian" \
    $'A van collects you at nine, booked and confirmed, for the airport.\n\nFour nights in a pool villa, paid in full.\n\nThat appointment is requested but not yet confirmed.\n\nAs of this recording that train is not booked.\n\nIf you are hearing this on the platform, the plan survived.\n\nВход в три часа, билеты уже куплены.\n\nНа момент записи столик пока не подтверждён.\n\nYour rooms have not yet been booked.\n\nБилеты ещё не куплены.\n\nThat train isn\'t booked yet.' \
    1 '[.hits[] | select(.pattern == "#57") | [.token, .review]] == [["booked and confirmed","contextual"],["paid in full","contextual"],["requested but not yet confirmed","contextual"],["As of this recording","contextual"],["If you are hearing this","contextual"],["уже куплены","contextual"],["На момент записи","contextual"],["have not yet been booked","contextual"],["ещё не куплены","contextual"],["isn\u0027t booked","contextual"]]'
  assert_json "#57 stays quiet on ordinary state in technical prose" \
    $'The order is confirmed and the payment clears overnight.\n\nWe wrote the parser when this was a side project.\n\nЕсли сервер ещё не подтвердил соединение, клиент повторяет запрос.\n\nContrary to the docs, the flag is ignored on Linux.\n\nDo not try to read the response body twice.\n\nThe method isEmpty is a misleading name.' \
    0 'all(.hits[]; .pattern != "#57" and .pattern != "#55")'
  assert_json "#28/#30 fires on spoken headers and importance stems" \
    $'Here is the shape.\n\nPractical notes.\n\nThe first way is the interesting one.\n\nWhat matters historically is that the tunnel was the obstacle.\n\nГлавное здесь не свести всё к одному образу.\n\nТеперь — почему улицы выглядят так цельно.' \
    1 '[.hits[] | select(.pattern == "#28/#30") | .token] == ["Here is the shape", "Practical notes.", "is the interesting one", "What matters historically is", "Главное здесь", "Теперь — почему"]'
  assert_json "#28/#30 stays quiet on a header named in a sentence" \
    $'The practical notes are in the appendix, after the schedule.\n\nТеперь сервер отвечает быстрее, чем раньше.' \
    0 'all(.hits[]; .pattern != "#28/#30")'
  assert_json "#51 fires on what-it-means and keep-this instructions" \
    $'Think about what that means commercially.\n\nThat is the fact I\'d like you to keep for the end of the walk.' \
    1 '[.hits[] | select(.pattern == "#51") | .token] == ["Think about what that means", "I\u0027d like you to keep"]'
  assert_json "#53 fires on negated chance" \
    $'It is not a random name.\n\nThis market was not improvised.\n\nIt is no coincidence that the gate faces west.\n\nКомпозиция у Дега не случайна.' \
    1 '[.hits[] | select(.pattern == "#53") | .token] == ["is not a random name", "was not improvised", "no coincidence", "не случайна"]'
  assert_json "#53 stays quiet on insurance and the Russian narrator's choice" \
    $'It\'s not accident insurance, it is liability cover.\n\nЯ сознательно оставил этот зал на конец маршрута.\n\nThe seed is not random in the test build.' \
    0 'all(.hits[]; .pattern != "#53")'
  assert_json "#38 stays quiet on conditions, relatives and the-way comparatives" \
    $'Then sleep if you can.\n\nThe roots did what roots do.\n\nIt does not taper the way the old chedi did.\n\nIt fails if the build does.\n\nShip it if anyone can.\n\nUse your passkey if you can. Enter a recovery code if you can\'t.' \
    0 'all(.hits[]; .pattern != "#38")'
  assert_json "#53 stays quiet on random-access and random samples" \
    $'A linked list is not a random-access structure.\n\nThis is not a random sample of the users.' \
    0 'all(.hits[]; .pattern != "#53")'
  assert_json "#38 still reports echoes behind if-anything and what-clauses" \
    $'The old script retried, and the new one, if anything, doesn\'t.\n\nWe planned it well, but what we shipped wasn\'t.\n\nWhat we shipped wasn\'t.\n\nSo what we shipped wasn\'t.\n\nBut then what we shipped wasn\'t.\n\nThe prototype was stable, but we knew what we shipped wasn\'t.\n\nWe retry if needed; they don\'t.\n\nI know what broke; you don\'t.\n\nThe prototype couldn\'t scale, but we knew what we shipped could.' \
    1 '[.hits[] | select(.pattern == "#38")] | length == 9'
  assert_json "#55 reports reduce-to-one corrections" \
    'Do not try to reduce the city to one style.' \
    1 '[.hits[] | select(.pattern == "#55") | .token] == ["Do not try to reduce"]'
  assert_json "#56 is a judgment, never a hit" \
    'A temple roof was a navigation mark for the boats that came up the river at night.' \
    0 '([.coverage.not_run_judgment[] | select(startswith("#56 "))] | length == 1) and all(.hits[]; .pattern != "#56")'
  assert_json "#38 echo ignores questions" \
    'The cache was supposed to expire after an hour, and it did not. So why does it still?' \
    0 'all(.hits[]; .pattern != "#38")'

  assert_json "endorsed question and answer cadence is not silently exempted" \
    'Did AI solve coding? Maybe. Did AI solve software engineering? Not even close. Can we do better software engineering with AI? By the end of this session, you will be the judge.' \
    1 '([.hits[].pattern] | sort) == ["#14","#3/#4"] and all(.hits[]; .review == "contextual")'

  assert_json_mode "style and final artifact hits have separate dispositions" \
    $'Did AI solve coding? Maybe. Did AI solve software engineering? Not even close.\n\n[Fact 01: verify the claim]\n\ncontentReference[oaicite:7]{index=12}' \
    final 3 'any(.hits[]; .review == "contextual") and any(.hits[]; .pattern == "WP:FINALIZATION" and .review == "required") and any(.hits[]; .pattern == "WP:OAICITE" and .review == "required")'

  # 5. #14 low burstiness
  assert_sweep "#14 fires on a monotone run" \
    'The system indexes every file on disk. It writes the results to a local cache.
The cache is invalidated on each commit.' \
    1 yes "low burstiness"

  assert_sweep "#14 does not fire on varied lengths" \
    'We shipped. The rewrite had taken eleven weeks of steady, unglamorous work that
nobody outside the team ever saw or asked about. It held.' \
    0 no "low burstiness"

  # 6. #18 unicode giveaways
  assert_sweep "#18 groups a curly quote pair into one finding" \
    'He said “no” and walked out of the room without waiting for an answer.' \
    1 yes 'curly double quotes (") x2'

  assert_sweep "#18 catches the ellipsis character" \
    'The build finished… eventually, after three unexplained retries on the runner.' \
    1 yes "ellipsis character"

  # 7. Fixed model-interface artifacts
  assert_sweep "citation artifacts cover each vendor family" \
    'ChatGPT left turn0search0. Gemini left [cite: 1]. Grok left grok_card.
DeepSeek left 【85†L261-269】. Perplexity left [web:1].' \
    1 yes "citation artifact"

  assert_json "every documented citation artifact form is covered" \
    'contentReference[oaicite:0]{index=0}
oai_citation
turn0search0
attributableIndex
[cite: 1]
[span_1](start_span)
grok_card
grok_render_citation_card_json
【85†L261-269】
[attached_file:1]
[web:1]
:::writing{variant="document" id=12345}
turn1search2 +1' \
    1 '([.hits[] | select(.pattern == "WP:OAICITE")] | length) == 14 and any(.hits[]; .detail == "ChatGPT trailing +1")'

  assert_json "ordinary arithmetic ending in +1 is not a citation artifact" \
    'Increment the retry count by +1' \
    0 '([.hits[] | select(.pattern == "WP:OAICITE")] | length) == 0'

  assert_sweep "unclassified writing wrappers are citation artifacts" \
    ':::writing{variant="document" id=12345}' \
    1 yes "unclassified writing wrapper"

  assert_json "standalone ChatGPT residue reports exact tokens and lines" \
    'Ordinary prose starts here.

contentReference

oaicite' \
    1 '[.hits[] | select(.pattern == "WP:OAICITE") | {line, token}] == [{"line":3,"token":"contentReference"},{"line":5,"token":"oaicite"}]'

  assert_json "composite contentReference remains one exact token" \
    'contentReference[oaicite:7]{index=12}' \
    1 '[.hits[] | select(.pattern == "WP:OAICITE")] == [{"pattern":"WP:OAICITE","label":"citation artifact","line":1,"detail":"ChatGPT contentReference","context":"contentReference[oaicite:7]{index=12}","verify_context":false,"review":"required","token":"contentReference[oaicite:7]{index=12}"}]'

  assert_json "Perplexity upload residue reports its exact token" \
    'The pasted marker was ppl-ai-file-upload and it must not ship.' \
    1 'any(.hits[]; .pattern == "WP:OAICITE" and .token == "ppl-ai-file-upload" and .line == 1)'

  assert_json "generalized writing wrappers report every exact token" \
    ':::writing{id="alpha"}
:::writing{audience="developers" tone="direct"}
:::writing{}' \
    1 '[.hits[] | select(.pattern == "WP:OAICITE") | .token] == [":::writing{id=\"alpha\"}",":::writing{audience=\"developers\" tone=\"direct\"}",":::writing{}"]'

  assert_json "assistant chatter candidates report exact tokens and source lines" \
    'I hope this helps.

Would you like a second version?

Please let me know if you want changes.' \
    0 '[.candidates.assistant_chatter[] | {line, token}] == [{"line":1,"token":"I hope this helps"},{"line":3,"token":"Would you like"},{"line":5,"token":"let me know"}] and ([.hits[] | select(.pattern == "WP:ASSISTANT")] | length) == 0'

  assert_json "reader invitation remains a candidate rather than a blocker" \
    'If you have measured this failure mode, let me know in the comments.' \
    0 '(.hits | length) == 0 and [.candidates.assistant_chatter[] | {line, token}] == [{"line":1,"token":"let me know"}]'

  assert_sweep "AI-source tracking parameters are reported" \
    'Read https://example.test/post?utm_source=chatgpt.com and judge the source yourself.' \
    1 yes "AI-source tracking parameter"

  assert_json "every documented AI-source parameter is covered" \
    'https://a.test/?utm_source=openai
https://b.test/?utm_source=chatgpt.com
https://c.test/?utm_source=copilot.com
https://d.test/?referrer=grok.com' \
    1 '[.hits[] | select(.pattern == "WP:TRACKING")] | length == 4'

  assert_json "longer tracking values do not match known attribution values" \
    'https://example.test/?utm_source=copilot.com.evil' \
    0 '([.hits[] | select(.pattern == "WP:TRACKING")] | length) == 0'

  assert_json "analytics config outside a URL is not a tracking leak" \
    'utm_source=openai is the analytics source configured for this test.' \
    0 '([.hits[] | select(.pattern == "WP:TRACKING")] | length) == 0'

  assert_sweep "tracking parameter in a double-quoted URL is reported" \
    'Read "https://example.test/?utm_source=openai" before publishing.' \
    1 yes "AI-source tracking parameter"

  assert_sweep "tracking parameter in a single-quoted URL is reported" \
    "Read 'https://example.test/?referrer=grok.com' before publishing." \
    1 yes "AI-source tracking parameter"

  assert_json "unfilled template tokens and XX dates are required residue" \
    'The program started 2022-11-XX, per INSERT_SOURCE_URL_30.
Accessed {{CURRENTYEAR}}-xx-xx and 2025-XX.' \
    1 '[.hits[] | select(.pattern == "WP:AIPLACEHOLDER") | [.line, .token, .review]] == [[1,"INSERT_SOURCE_URL_30","required"],[1,"2022-11-XX","required"],[2,"{{CURRENTYEAR}}-xx-xx","required"],[2,"2025-XX","required"]]'

  assert_json "complete dates and other XX tokens are not placeholders" \
    'Released 2024-11-12 under ticket XX-12 on model GPT-4-XX, with an Insert_key helper.' \
    0 '([.hits[] | select(.pattern == "WP:AIPLACEHOLDER")] | length) == 0'

  assert_sweep "thematic breaks between every H2 section are reported" \
    '## First

Ordinary prose belongs here.

---

## Second

More ordinary prose belongs here.

---

## Third

The final prose belongs here.' \
    1 yes "thematic break between every section"

  assert_sweep "an occasional thematic break is not reported" \
    '## First

Ordinary prose belongs here.

---

## Second

More ordinary prose belongs here.

## Third

The final prose belongs here.' \
    0 no "thematic break between every section"

  # 8. Markdown exclusions
  assert_json "fenced code does not contribute em-dash observations" \
    '# Title

```bash
echo "this — has — paired dashes and must be ignored"
```' \
    0 '.observations.em_dashes.total == 0 and (.observations.em_dashes.paired_asides | length) == 0'

  assert_json "HTML comments do not contribute em-dash observations" \
    '# Title

<!-- VERIFY: reconstructed — from — the transcript -->

The paragraph itself is ordinary prose that carries no findings of any kind here.' \
    0 '.observations.em_dashes.total == 0 and (.observations.em_dashes.paired_asides | length) == 0'

  assert_json "frontmatter does not contribute em-dash observations" \
    '---
title: A — post — title
---

The body itself is ordinary prose that carries no findings of any kind at all.' \
    0 '.observations.em_dashes.total == 0 and (.observations.em_dashes.paired_asides | length) == 0'

  assert_sweep "asset placeholders do not form a fragment chain" \
    '[Screenshot 01: the dashboard]

[Screenshot 02: the detail view]

[Screenshot 03: the error state]' \
    0 no "fragment chain"

  # 8. Abbreviation guard — a false split here manufactures short sentences
  assert_sweep "e.g. does not split a sentence into fragments" \
    'We pinned the usual suspects, e.g. the linter, e.g. the formatter, e.g. the
test runner, and the build finally went quiet for the first time in weeks.' \
    0 no "fragment chain"

  # Regression: a digit guard on the sentence splitter merged two real
  # sentences when one ended and the next began with a number, which suppressed
  # exactly the fragment-chain and burstiness findings the script exists for.
  assert_sweep "adjacent numeric sentences still split" \
    'It failed at 4. 3 people knew. Nobody cared. Then the pager went off at three.' \
    1 yes "fragment chain"

  # Regression: #18 read the raw file, so it reported characters inside regions
  # the parser excludes for every other sweep.
  assert_sweep "#18 ignores unicode inside fenced code" \
    '# Title

```text
Bullet • and “curly quotes” and an en–dash live in this sample output.
```

The prose itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 no "unicode giveaway"

  assert_json "artifact checks ignore fenced code" \
    '# Title

```text
turn0search0 utm_source=openai
```

The visible prose carries no leaked tokens or parameters in it.' \
    0 '(.hits | length) == 0'

  assert_sweep "#18 ignores unicode inside an HTML comment" \
    '# Title

<!-- VERIFY: reconstructed, the “quoted” bit is uncertain -->

The prose itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 no "unicode giveaway"

  assert_sweep "#18 ignores unicode inside frontmatter" \
    '---
title: A “quoted” title
---

The body itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 no "unicode giveaway"

  assert_sweep "#18 ignores unicode inside an asset placeholder" \
    '[Screenshot 01: the “dashboard” view]

The prose itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 no "unicode giveaway"

  # Control for the four above: the same character in prose is still a finding,
  # so the exclusions narrow the input rather than disabling the sweep.
  assert_sweep "#18 still fires on unicode in the prose itself" \
    'The prose carries a “curly quote” that genuinely sits in the sentence.' \
    1 yes "unicode giveaway"

  # #18 covers headings and list items, since the reader sees them.
  assert_sweep "#18 covers a heading" \
    '## A “quoted” heading

The prose itself carries nothing else wrong at all in any way whatsoever.' \
    1 yes "unicode giveaway"

  # Regression: every sentence ending in a lone capital was read as an initial,
  # so an ordinary sentence merged with the next and took the chain with it.
  assert_sweep "a sentence ending in a capital still ends" \
    'Pick A. Go. Stop. Then the pager went off at three in the morning and woke us.' \
    1 yes "fragment chain"

  # The guard it was replaced by, asserted on a fixture that discriminates: the
  # run must survive whole, its LAST initial included. Splitting anywhere inside
  # "J. R. R. Tolkien" turns one 11-word sentence into [4, 1, 1, 5] and the
  # paragraph into a six-sentence fragment chain, so a regression here is a
  # finding the author is told to fix rather than a silent difference.
  assert_json "a run of initials survives whole, last initial included" \
    'It failed. We knew. Beside it sat J. R. R. Tolkien, unopened for eleven years.' \
    0 '(.hits | length) == 0'

  # Regression: blockquotes were classified, handled by the splitter, and then
  # silently dropped from both sentence sweeps.
  assert_sweep "#3/#4 covers a blockquote" \
    '> It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  assert_sweep "#14 covers a blockquote" \
    '> The system indexes every file on disk. It writes results to a local cache.
> The cache is invalidated on each commit.' \
    1 yes "low burstiness"

  # A wrapped blockquote is one sentence across two lines, not two sentences,
  # and its markers are not words.
  assert_sweep "a wrapped blockquote is not cut at the line break" \
    '> This quoted sentence wraps across two source lines without ending
> anywhere near the first of them, so it must not read as two.' \
    0 no "fragment chain"

  # Regression: the span cap silently exempted long aside candidates.
  assert_json "em-dash observations include pairs spanning more than 80 characters" \
    'The system — a Rails monolith running on three aging boxes in a colo nobody on the current team remembers renting or visiting — finally fell over.' \
    0 '(.observations.em_dashes.paired_asides | length) == 1 and (.observations.em_dashes.paired_asides[0].token | length) > 80'

  # Wrapped prose is one sentence, but observation tokens remain one line for
  # stable display and downstream routing.
  assert_json "wrapped em-dash observation tokens are normalized" \
    'The system — a Rails monolith running on three aging boxes
in a colo nobody remembers — finally fell over.' \
    0 '.observations.em_dashes.paired_asides[0].token == "— a Rails monolith running on three aging boxes in a colo nobody remembers —"'

  # Regression: an opener with no closer made every later line transparent, so a
  # draft with no blocks swept clean. A false clean is the worst outcome this
  # script can produce, and it exited 0 while examining nothing.
  assert_sweep "unclosed frontmatter does not swallow the draft" \
    '---
It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  assert_sweep "an unterminated code fence does not swallow the draft" \
    '# Title

```bash
echo hi

It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  # A leading thematic break is valid markdown, not an unclosed frontmatter.
  assert_sweep "a leading thematic break is content" \
    '---

It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  # The control: closed regions are still excluded, so the fixes above widened
  # the input rather than disabling the exclusions.
  assert_sweep "closed frontmatter is still excluded" \
    '---
title: It failed. We knew. Nobody cared.
---

The body itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 no "fragment chain"

  # Regression: any later `---` counted as the closing delimiter, so a document
  # opening with a thematic break and carrying a second one hid every line
  # between them from every sweep.
  assert_sweep "two thematic breaks are not frontmatter" \
    '---

It failed. We knew. Nobody cared. Then the pager went off at three today.

---

More prose follows here.' \
    1 yes "fragment chain"

  # Regression: a fence closed by a different marker, or a shorter run of the
  # same one, is not a close (CommonMark). Accepting either silently excluded
  # the prose after it.
  assert_sweep "a backtick fence is not closed by a tilde fence" \
    '# Title

```bash
echo hi
~~~

It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  assert_sweep "a fence is not closed by a shorter run" \
    '# Title

````bash
echo hi
```

It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  # Regression: an unterminated comment made every later line transparent, so
  # the sweep exited 0 after examining no prose.
  assert_sweep "an unterminated HTML comment does not swallow the draft" \
    '# Title

<!-- VERIFY: this comment never closes

It failed. We knew. Nobody cared. Then the pager went off at three today.' \
    1 yes "fragment chain"

  # The control for all four: a real closed region is still excluded, so the
  # fixes widened the input rather than disabling the exclusions.
  assert_json "real frontmatter is still excluded" \
    '---
title: It failed. We knew. Nobody cared.
---

The body carries nothing wrong at all so the sweep must stay entirely quiet.' \
    0 '(.hits | length) == 0'

  assert_json "a matched fence is still excluded from em-dash observations" \
    '# Title

````bash
echo "this — has — paired dashes and must be ignored"
````

The prose itself carries nothing wrong at all, so the sweep must stay quiet.' \
    0 '.observations.em_dashes.total == 0 and (.observations.em_dashes.paired_asides | length) == 0'

  # Regression: a group was labelled a list if ANY line in it looked like a list
  # item, so prose running straight into a list (valid markdown, no blank line)
  # was swept as a list — and the sentence sweeps skip lists.
  assert_sweep "prose running straight into a list is still swept" \
    'It failed. We knew. Nobody cared.
- one thing
- another thing' \
    1 yes "fragment chain"

  assert_hit_line "the transition reports the prose line, not the list" \
    '# Title

It failed. We knew. Nobody cared.
- one thing
- another thing' \
    "#3/#4" 3

  # The control: a wrapped list item is a lazy continuation, so it stays with
  # its list rather than opening a prose segment of one-line fragments.
  assert_sweep "a wrapped list item is still one list" \
    '- one item that wraps
  onto a second line
- two
- three
- four' \
    0 no "fragment chain"

  # `verify_context` is the routing signal SKILL.md acts on, so which sweeps set
  # it is part of the emitted contract rather than something the skill restates.
  # Sentence-counting sweeps rest on segmentation; character-counting ones do not.
  sweep_fixture verify_flag 'It failed. We knew. Nobody cared. Then it broke.

Three facilities — Austin, Berlin, Osaka — ran the nightly job without complaint.'
  if ! jq -e '[.hits[] | select(.pattern == "#3/#4" or .pattern == "#14") | .verify_context] | length > 0 and all' <<<"$CASE_OUT" >/dev/null; then
    fail "sentence-counting hits do not carry verify_context true"
  elif ! jq -e '[.hits[] | select(.pattern == "#18") | .verify_context] | all(. == false)' <<<"$CASE_OUT" >/dev/null; then
    fail "character-counting hits carry verify_context true"
  else
    ok
    echo "  verify_context marks the segmentation-dependent hits only"
  fi

  # 9. Judgment families are never reported
  sweep_fixture judgment 'Rather than delve into the tapestry, we leveraged a seamless, robust paradigm.
In todays landscape, it is important to note that this is, of course, pivotal.
The release — covered in trade publications — was connected to the platform team.'
  local leaked
  leaked=$(jq -r '[.hits[].pattern | select(. == "#1" or . == "#7" or . == "#8" or . == "#10" or . == "#12" or . == "#17" or . == "#32" or . == "#35" or . == "#36" or . == "#40" or . == "#41" or . == "#42")] | join(" ")' <<<"$CASE_OUT")
  if [ -n "$leaked" ]; then
    fail "judgment patterns reported as hits: ${leaked} — those stay with the agent"
  else
    ok
    echo "  judgment patterns are never reported as hits"
  fi

  # 10. The object shape every consumer routes on
  local json_fixture="${SUITE_TMP}/shape.md"
  printf '%s\n' 'He said “no” and left before the deployment finished.' >"$json_fixture"
  local json_out json_rc
  json_out=$("$PYTHON" "$SCRIPT" "$json_fixture")
  json_rc=$?
  if [ "$json_rc" -ne 1 ]; then
    fail "object shape: expected exit 1 on a hit, got ${json_rc}"
  elif ! jq -e '.ok == true and .mode == "draft" and (.hits | length) >= 1 and (.path | length) > 0 and (.candidates | has("assistant_chatter")) and (.observations | has("em_dashes"))' <<<"$json_out" >/dev/null; then
    fail "object shape: output is not the promised object"
  elif ! jq -e '.hits[0] | has("pattern") and has("label") and has("line") and has("detail") and has("context") and has("verify_context") and has("token")' <<<"$json_out" >/dev/null; then
    fail "object shape: a hit is missing a documented field"
  else
    ok
    echo "  stdout is the promised JSON object"
  fi

  # 11. Exact hit lines. Excluded regions are blanked rather than deleted, so a
  # finding after frontmatter or a multi-line comment still points at the line
  # the author sees in their editor.
  assert_emdash_observation_line "em-dash observation line is exact after frontmatter" \
    '---
title: A post
date: 2026-01-01
---

# Heading

Three facilities — Austin, Berlin, Osaka — ran the nightly job.' \
    8

  assert_emdash_observation_line "em-dash observation line is exact after a multi-line HTML comment" \
    '# Heading

<!-- VERIFY: reconstructed
     from the transcript
     confirm this -->

Three facilities — Austin, Berlin, Osaka — ran the nightly job.' \
    7

  # A multi-line comment must not join the prose on either side of it into one
  # line, and must not split a paragraph the author wrote as one. Deleting the
  # comment does the first; blanking it does the second, which would lose this
  # fragment chain entirely.
  assert_sweep "a multi-line comment does not split the paragraph around it" \
    'It failed. We knew.
<!-- VERIFY: reconstructed
     confirm this -->
Nobody cared. Then the pager went off at three in the morning.' \
    1 yes "fragment chain"

  assert_hit_line "prose before a multi-line comment keeps its own line" \
    'It failed. We knew. Nobody cared.

<!-- VERIFY: a note
     spanning two lines -->

Then the pager went off at three in the morning and everyone woke up at once.' \
    "#3/#4" 1

  # An inline comment is removed without breaking the sentence around it.
  assert_sweep "an inline comment does not break the sentence around it" \
    'The build broke <!-- VERIFY: which build? --> twice that week, and the second
time nobody noticed until the pager went off at three in the morning.' \
    0 no "fragment chain"

  # Inside a list, the finding points at the item, not at the block.
  assert_emdash_observation_line "em-dash observation line is the list item, not the block" \
    '# Heading

- a plain first item
- a plain second item
- a third item — with an aside — inside it' \
    5

  # Inside a wrapped paragraph, the finding points at the sentence's own line.
  assert_emdash_observation_line "em-dash observation line is the sentence, not the paragraph" \
    '# Heading

This first sentence is perfectly ordinary and carries nothing worth reporting.
This second one is also ordinary and equally quiet on every count.
The third — an aside — is not.' \
    5

  # 11. Error paths all exit 2 with an actionable diagnostic
  local case_err
  "$PYTHON" "$SCRIPT" "${SUITE_TMP}/absent.md" >/dev/null 2>"${SUITE_TMP}/err"
  case_err=$?
  if [ "$case_err" -ne 2 ] || ! grep -q "no such file" "${SUITE_TMP}/err"; then
    fail "missing file: expected exit 2 naming the path, got ${case_err}"
  else
    ok
    echo "  a missing file exits 2"
  fi

  "$PYTHON" "$SCRIPT" "$SUITE_TMP" >/dev/null 2>"${SUITE_TMP}/err"
  case_err=$?
  if [ "$case_err" -ne 2 ] || ! grep -q "is a directory" "${SUITE_TMP}/err"; then
    fail "directory argument: expected exit 2, got ${case_err}"
  else
    ok
    echo "  a directory argument exits 2"
  fi

  printf '\xff\xfe not utf8\n' >"${SUITE_TMP}/bad.md"
  "$PYTHON" "$SCRIPT" "${SUITE_TMP}/bad.md" >/dev/null 2>"${SUITE_TMP}/err"
  case_err=$?
  if [ "$case_err" -ne 2 ] || ! grep -q "not valid UTF-8" "${SUITE_TMP}/err"; then
    fail "non-UTF-8 file: expected exit 2, got ${case_err}"
  else
    ok
    echo "  a non-UTF-8 file exits 2"
  fi

  "$PYTHON" "$SCRIPT" >/dev/null 2>&1
  case_err=$?
  if [ "$case_err" -ne 2 ]; then
    fail "no argument: expected exit 2, got ${case_err}"
  else
    ok
    echo "  a missing argument exits 2"
  fi

  # 12. Coverage total is derived from the pattern file, not carried as a
  # literal. Each case runs a copy of the script beside its own pattern file, so
  # the shipped one is never touched.
  local iso="${SUITE_TMP}/isolated"
  mkdir -p "${iso}/references"
  cp "$SCRIPT" "${iso}/sweep.py"
  local probe="${SUITE_TMP}/probe.md"
  printf 'A sentence of ordinary length that trips none of the counting sweeps.\n' >"$probe"

  printf '## %s. A pattern\n' {1..21} >"${iso}/references/ai-anti-patterns.md"
  local iso_out iso_rc
  iso_out=$("$PYTHON" "${iso}/sweep.py" "$probe" 2>"${SUITE_TMP}/iso_err")
  iso_rc=$?
  if [ "$iso_rc" -ne 0 ]; then
    fail "isolated sweep expected exit 0, got ${iso_rc} ($(cat "${SUITE_TMP}/iso_err"))"
  elif ! jq -e '.coverage.patterns_total == 21' <<<"$iso_out" >/dev/null; then
    fail "the total ignores the pattern file: expected 21, got $(jq -r '.coverage.patterns_total' <<<"$iso_out")"
  else
    ok
    echo "  the total is counted from the pattern file"
  fi

  printf '## Running the check\n\nProse with no numbered pattern headings.\n' >"${iso}/references/ai-anti-patterns.md"
  "$PYTHON" "${iso}/sweep.py" "$probe" >/dev/null 2>"${SUITE_TMP}/iso_err"
  iso_rc=$?
  if [ "$iso_rc" -ne 2 ]; then
    fail "a pattern file with no numbered headings expected exit 2, got ${iso_rc}"
  elif ! grep -qF 'defines 0 numbered pattern(s)' "${SUITE_TMP}/iso_err"; then
    fail "the empty-pattern-file diagnostic is not actionable: $(cat "${SUITE_TMP}/iso_err")"
  else
    ok
    echo "  a pattern file with no numbered headings exits 2"
  fi

  # A catalog no larger than the sweep is the dangerous case. At exactly the
  # examined count the note claims zero unexamined while not_run_judgment still
  # names sweeps; below it the arithmetic goes negative. Both must fail rather
  # than report.
  printf '## %s. A pattern\n' {1..20} >"${iso}/references/ai-anti-patterns.md"
  "$PYTHON" "${iso}/sweep.py" "$probe" >/dev/null 2>"${SUITE_TMP}/iso_err"
  iso_rc=$?
  if [ "$iso_rc" -ne 2 ]; then
    fail "a catalog of exactly the examined count expected exit 2, got ${iso_rc}"
  elif ! grep -qF 'not more than the 20 this script sweeps for' "${SUITE_TMP}/iso_err"; then
    fail "the exactly-examined diagnostic is not actionable: $(cat "${SUITE_TMP}/iso_err")"
  else
    ok
    echo "  a catalog of exactly the examined count exits 2"
  fi

  printf '## 1. A\n\n## 2. B\n\n## 3. C\n' >"${iso}/references/ai-anti-patterns.md"
  "$PYTHON" "${iso}/sweep.py" "$probe" >/dev/null 2>"${SUITE_TMP}/iso_err"
  iso_rc=$?
  if [ "$iso_rc" -ne 2 ]; then
    fail "a catalog smaller than the examined count expected exit 2, got ${iso_rc}"
  elif ! grep -qF 'not more than the 20 this script sweeps for' "${SUITE_TMP}/iso_err"; then
    fail "the truncated-catalog diagnostic is not actionable: $(cat "${SUITE_TMP}/iso_err")"
  else
    ok
    echo "  a catalog smaller than the examined count exits 2"
  fi

  printf '## 1. A\n\n## 2. B\n\n## 3. C\n\n## 4. D\n\n## 5. E\n\n## 6. F\n\n## 7. G\n' >"${iso}/references/ai-anti-patterns.md"
  printf '\xff\xfe not utf-8\n' >>"${iso}/references/ai-anti-patterns.md"
  "$PYTHON" "${iso}/sweep.py" "$probe" >/dev/null 2>"${SUITE_TMP}/iso_err"
  iso_rc=$?
  if [ "$iso_rc" -ne 2 ]; then
    fail "a non-UTF-8 pattern file expected exit 2, got ${iso_rc}"
  elif ! grep -qF 'is not valid UTF-8' "${SUITE_TMP}/iso_err"; then
    fail "the non-UTF-8 catalog diagnostic is not actionable: $(cat "${SUITE_TMP}/iso_err")"
  else
    ok
    echo "  a non-UTF-8 pattern file exits 2"
  fi

  rm -f "${iso}/references/ai-anti-patterns.md"
  "$PYTHON" "${iso}/sweep.py" "$probe" >/dev/null 2>"${SUITE_TMP}/iso_err"
  iso_rc=$?
  if [ "$iso_rc" -ne 2 ]; then
    fail "a missing pattern file expected exit 2, got ${iso_rc}"
  elif ! grep -qF 'cannot read the pattern file' "${SUITE_TMP}/iso_err"; then
    fail "the missing-pattern-file diagnostic is not actionable: $(cat "${SUITE_TMP}/iso_err")"
  else
    ok
    echo "  a missing pattern file exits 2"
  fi

  # 13a. The review log
  local logd="${SUITE_TMP}/logs"
  mkdir -p "$logd"
  local catalog="${SCRIPT_DIR}/references/ai-anti-patterns.md"
  local logged=$'The gate is younger than the wall. That is deliberate.\n\nThe tower was rebuilt in 1911 after the fire.'
  full_log() {
    printf 'review: full\n'
    grep -oE '^## [0-9]+\. ' "$catalog" | tr -dc '0-9\n' | sed 's/^/#/; s/$/ | every sentence/'
  }
  full_log >"${logd}/bare.md"
  assert_json_mode "final mode without a log exits 3 and says the review is missing" \
    "$logged" final 3 '.review_log.state == "not supplied" and (.hits | length) > 0'
  assert_json_mode "draft mode without a log keeps its exit code" \
    "$logged" draft 1 '.review_log.state == "not supplied"'
  assert_json_mode "a full log that leaves a hit undisposed exits 3" \
    "$logged" final 3 '.review_log.state == "incomplete" and any(.review_log.problems[]; startswith("hit #53 on draft line 1"))' \
    --log "${logd}/bare.md"
  { full_log; printf '#53 | every sentence\n- kept: That is deliberate. | the gate record names the abbot who ordered it\n- advice: the second paragraph could name the fire\n- changed: rebuilt after a fire => rebuilt in 1911 after the fire | date from the parish record\n'; } >"${logd}/good.md"
  assert_json_mode "a complete full log restores the sweep exit code" \
    "$logged" final 1 '.review_log == {"state": "full", "problems": []}' \
    --log "${logd}/good.md"
  { full_log | grep -v '^#17 '; printf '#53 | every sentence\n- kept: That is deliberate. | recorded decision\n'; } >"${logd}/gap.md"
  assert_json_mode "a full log missing a catalog pattern exits 3" \
    "$logged" final 3 'any(.review_log.problems[]; . == "no entry for #17")' \
    --log "${logd}/gap.md"
  { full_log; printf '#53 | every sentence\n- kept: That was deliberate. | recorded decision\n'; } >"${logd}/forged.md"
  assert_json_mode "a quote that is not the draft's own text exits 3" \
    "$logged" final 3 'any(.review_log.problems[]; test("not in the draft: That was deliberate"))' \
    --log "${logd}/forged.md"
  { full_log; printf '#53 | every sentence\n- kept: That is deliberate.\n'; } >"${logd}/noreason.md"
  assert_json_mode "a kept item without a reason exits 3" \
    "$logged" final 3 'any(.review_log.problems[]; test("needs .<text> \\| <reason>."))' \
    --log "${logd}/noreason.md"
  printf '#53 | every sentence\n- kept: That is deliberate. | recorded decision\n' >"${logd}/headless.md"
  assert_json_mode "a log without its review header exits 3" \
    "$logged" final 3 '.review_log.state == "incomplete"' \
    --log "${logd}/headless.md"
  printf 'review: targeted\n#1 | every sentence\n#13 | every sentence\n#29 | the ending\n#36 | every sentence\n#38 | the ending\n#43 | every sentence\n#44 | the opening\n#45 | the opening\n#49 | every verb\n' >"${logd}/targeted.md"
  assert_json_mode "a targeted log covers the short-reply entries only" \
    'The tower was rebuilt in 1911 after the fire.' final 0 '.review_log == {"state": "targeted", "problems": []}' \
    --log "${logd}/targeted.md" --sentence-cap 3
  assert_json_mode "a targeted log on a draft without a short-reply cap exits 3" \
    'The tower was rebuilt in 1911 after the fire.' final 3 'any(.review_log.problems[]; startswith("a targeted log is for the short-reply review"))' \
    --log "${logd}/targeted.md"
  assert_json_mode "a log in draft mode is still checked" \
    "$logged" draft 3 '.review_log.state == "incomplete"' \
    --log "${logd}/bare.md"
  local opener_line='Welcome back to the walk across the old city and its river gates.'
  mkdir -p "${logd}/series"
  printf '%s\nThe first stop was the market.\n' "$opener_line" >"${logd}/series/ep1.md"
  printf '%s\nThe second stop was the temple.\n' "$opener_line" >"${logd}/series/ep2.md"
  { full_log; printf 'HISTORY:OVERLAP | every sentence\n- kept: %s | the series opener the format requires\n' "$opener_line"; } >"${logd}/series-kept.md"
  assert_json_mode "one overlap item covers a run repeated across the history" \
    "$opener_line" final 1 '([.hits[] | select(.pattern == "HISTORY:OVERLAP") | .detail | test("ep1.md:1, .*ep2.md:1$")] == [true]) and .review_log == {"state": "full", "problems": []}' \
    --log "${logd}/series-kept.md" --history "${logd}/series"
  local long_opener='Welcome back to the walk across the old city, its river gates, its markets and the temples on the hill.'
  local long_line="${long_opener} Today we start at the north gate."
  mkdir -p "${logd}/runs"
  printf '%s\nThe first stop was the market.\n' "$long_opener" >"${logd}/runs/ep1.md"
  printf '%s\n' "$long_line" >"${logd}/runs/ep2.md"
  { full_log; printf 'HISTORY:OVERLAP | every sentence\n- kept: %s | the series opener the format requires\n' "$long_opener"; } >"${logd}/runs-kept.md"
  assert_json_mode "runs of different lengths on one line each need an item" \
    "$long_line" final 3 '([.hits[] | select(.pattern == "HISTORY:OVERLAP") | .context] | unique | length) == 1 and .review_log.state == "incomplete"' \
    --log "${logd}/runs-kept.md" --history "${logd}/runs"
  local hill="${long_opener%hill.}hill." ridge="${long_opener%hill.}ridge."
  mkdir -p "${logd}/twins"
  printf '%s\n' "$hill" >"${logd}/twins/ep1.md"
  printf '%s\n' "$ridge" >"${logd}/twins/ep2.md"
  { full_log; printf 'HISTORY:OVERLAP | every sentence\n- kept: %s | the series opener the format requires\n' "$hill"; } >"${logd}/twins-kept.md"
  assert_json_mode "equal-length runs at different places on one line each need an item" \
    "${hill} ${ridge}" final 3 '([.hits[] | select(.pattern == "HISTORY:OVERLAP")] | length) == 4 and .review_log.state == "incomplete"' \
    --log "${logd}/twins-kept.md" --history "${logd}/twins"
  local multi=$'What the team built, how they built it, and why it mattered is what this post covers, which is where the story starts.\n\nThe gate is younger than the wall. That is deliberate. The arch is deliberate too.\n\nEach `make` run gets a timestamp.'
  # shellcheck disable=SC2016 # the backticks are literal Markdown inline code
  { full_log; printf '#47 | every paragraph\n- kept: What the team built, how they built it | the post lists its three questions\n#14 | every paragraph\n- kept: The gate is younger than the wall. | a short descriptive run\n#49 | every verb\n- kept: Each `make` run gets a timestamp. | make is the actor the reader knows\n#53 | every sentence\n- kept: That is deliberate. | the abbot ordered it\n'; } >"${logd}/one-for-two.md"
  assert_json_mode "one item cannot dispose of two hits" \
    "$multi" final 3 '[.review_log.problems[] | select(startswith("hit #53"))] | length == 1' \
    --log "${logd}/one-for-two.md"
  { cat "${logd}/one-for-two.md"; printf -- '- kept: The arch is deliberate too. | the same record covers the arch\n'; } >"${logd}/each-hit.md"
  assert_json_mode "#47, inline-code #49 and repeated #53 hits each take their own item" \
    "$multi" final 1 '.review_log == {"state": "full", "problems": []}' \
    --log "${logd}/each-hit.md"
  # shellcheck disable=SC2016 # the backticks are literal Markdown inline code
  { full_log; printf '#47 | every paragraph\n- kept: What the team built | x\n#14 | every paragraph\n- kept: The gate is younger than the wall. | x\n#49 | every verb\n- kept: Each `make` run gets a timestamp. | x\n#53 | every sentence\n- kept: What the team built | elsewhere\n- kept: That is deliberate. | x\n'; } >"${logd}/elsewhere.md"
  assert_json_mode "a quote on another line does not dispose of a hit" \
    "$multi" final 3 'any(.review_log.problems[]; startswith("hit #53 on draft line 3"))' \
    --log "${logd}/elsewhere.md"
  { full_log; printf '#53 | every sentence\n- changed: That is deliberate. => | cut, no decider\n- kept: The tower was rebuilt in 1911 after the fire. | x\n'; } >"${logd}/deleted.md"
  assert_json_mode "a deletion is recorded with an empty replacement" \
    'The tower was rebuilt in 1911 after the fire.' final 0 '.review_log == {"state": "full", "problems": []}' \
    --log "${logd}/deleted.md"
  printf '> The gate is older than\n> the wall, deliberate as it is.\n' >"${logd}/quoted.md"
  { full_log; printf '#53 | every sentence\n- kept: The gate is older than the wall, deliberate as it is. | quoted source\n'; } >"${logd}/quoted-log.md"
  local quoted_rc=0
  "$PYTHON" "$SCRIPT" --mode final --log "${logd}/quoted-log.md" "${logd}/quoted.md" >"${SUITE_TMP}/quoted.json" 2>/dev/null || quoted_rc=$?
  if [ "$quoted_rc" -eq 1 ] && jq -e '.review_log.state == "full"' "${SUITE_TMP}/quoted.json" >/dev/null; then
    ok
    echo "  a quote across blockquote lines matches without the markers"
  else
    fail "a quote across blockquote lines expected exit 1 and a full log, got ${quoted_rc}: $(jq -c '.review_log' "${SUITE_TMP}/quoted.json")"
  fi
  { full_log; printf '#53 | every sentence\n- kept: That is deliberate. | the abbot ordered it\n'; } >"${logd}/ls.md"
  assert_json_mode "a line separator before a hit does not shift the log's line numbers" \
    $'Intro\u2028line.\n\nThat is deliberate.' final 1 '.review_log == {"state": "full", "problems": []}' \
    --log "${logd}/ls.md"
  { full_log; printf 'WP:OAICITE | every line\n- kept: contentReference[oaicite:7]{index=12} | the author likes it\n'; } >"${logd}/required.md"
  { full_log; printf 'WP:OAICITE | every line\n- artifact: contentReference[oaicite:7]{index=12} | split\n'; } >"${logd}/fake-artifact.md"
  assert_json_mode "a required hit without verify_context cannot be an artifact" \
    'contentReference[oaicite:7]{index=12}' final 3 'any(.review_log.problems[]; startswith("hit WP:OAICITE on draft line 1 has no item of its own"))' \
    --log "${logd}/fake-artifact.md"
  { full_log; printf '#53 | every sentence\n- open: That is deliberate. | no decider in the source; review-only request\n'; } >"${logd}/open.md"
  assert_json_mode "a review-only log records an open finding and still exits 3" \
    "$logged" draft 3 '.review_log == {"state": "open", "problems": []}' \
    --log "${logd}/open.md"
  assert_json_mode "a required hit cannot be kept" \
    'contentReference[oaicite:7]{index=12}' final 3 'any(.review_log.problems[]; startswith("hit WP:OAICITE on draft line 1 has no item of its own"))' \
    --log "${logd}/required.md"
  { full_log; printf '#43 | every sentence\n- open: The tower was rebuilt in 1911 after the fire. | unsupported claim, review-only\n'; } >"${logd}/open-manual.md"
  assert_json_mode "an open finding from the reading alone keeps the artifact not ready" \
    'The tower was rebuilt in 1911 after the fire.' final 3 '.review_log == {"state": "open", "problems": []}' \
    --log "${logd}/open-manual.md"
  { full_log; printf '#53 | every sentence\n- kept: deliberate | the record names who decided\n- kept: The gate is deliberate. | the same record\n'; } >"${logd}/order.md"
  assert_json_mode "items match hits whatever their order" \
    $'The gate is deliberate.\n\nThe wall is deliberate.' final 1 '.review_log == {"state": "full", "problems": []}' \
    --log "${logd}/order.md"
  local missing_rc=0
  "$PYTHON" "$SCRIPT" --mode final --log "${logd}/absent.md" "${logd}/bare.md" >/dev/null 2>"${SUITE_TMP}/err" || missing_rc=$?
  if [ "$missing_rc" -eq 2 ] && grep -qF 'cannot read the review log' "${SUITE_TMP}/err"; then
    ok
    echo "  an unreadable log exits 2"
  else
    fail "an unreadable log expected exit 2 with a diagnostic, got ${missing_rc}: $(cat "${SUITE_TMP}/err")"
  fi

  # 13. Draft and final modes
  local unresolved_draft='[Screenshot 01: dashboard]
[Code 01: command output]
[Link 01: product documentation]
[Fact 01: adoption count]
[Diagram 01: request flow]
<!-- VERIFY: replace every unresolved marker -->'

  assert_json_mode "draft mode permits supported placeholders and VERIFY" \
    "$unresolved_draft" draft 0 \
    '.mode == "draft" and (.hits | length) == 0 and (.coverage.supplemental_checks | length) == 5'

  assert_json_mode "final mode reports every supported placeholder and VERIFY" \
    "$unresolved_draft" final 3 \
    '.mode == "final" and ([.hits[] | select(.pattern == "WP:FINALIZATION")] | length) == 6 and ([.hits[] | select(.pattern == "WP:FINALIZATION") | .line] == [1,2,3,4,5,6]) and all(.hits[] | select(.pattern == "WP:FINALIZATION"); (.token | length) > 0) and (.coverage.supplemental_checks | length) == 6'

  assert_json_mode "final mode reports a multiline VERIFY marker exactly" \
    $'Ordinary prose before the marker.\n\n<!-- VERIFY: reconstructed\nconfirm the source -->\n\nOrdinary prose after the marker.' \
    final 3 \
    'any(.hits[]; .pattern == "WP:FINALIZATION" and .line == 3 and .token == "<!-- VERIFY: reconstructed\nconfirm the source -->")'

  assert_json_mode "final mode reports draft machinery inside fenced blocks" \
    $'```html\n[Screenshot 01: unresolved dashboard]\n<!-- VERIFY: replace this example -->\n```' \
    final 3 \
    '[.hits[] | select(.pattern == "WP:FINALIZATION") | {line, token}] == [{"line":2,"token":"[Screenshot 01: unresolved dashboard]"},{"line":3,"token":"<!-- VERIFY: replace this example -->"}]'

  assert_json_mode "final mode accepts normal blog Markdown" \
    '---
title: A useful guide
---

# A useful guide

## What changed

The deploy now finishes quickly enough for the team to watch it complete.

- one measured result
- one operational caveat

## Useful comparison

| Item | Use |
| --- | --- |
| Cache | Repeated reads |
| Queue | Deferred work |' \
    final 3 \
    '.mode == "final" and (.hits | length) == 0'

  assert_json_mode "final mode does not confuse verification prose with a marker" \
    'The verification pass checked every cited source and every destination link.' \
    final 3 \
    '(.hits | length) == 0'

  assert_json_mode "final mode routes ambiguous assistant chatter to judgment" \
    'The implementation details are complete. Let me know if you want another version.' \
    final 3 \
    '(.hits | length) == 0 and any(.candidates.assistant_chatter[]; .token == "Let me know" and .line == 1)'

  # 14. Short replies, optional history and format constraints.
  local opener
  for opener in Agreed Fair Right True Exactly Yes; do
    assert_json "$opener as an isolated opener" "**${opener}.** The cache expires after the second read." \
      1 'any(.hits[]; .pattern == "#44" and .line == 1 and .review == "contextual")'
  done
  for opener in Agreed Точно; do
    assert_json "$opener with a Unicode ellipsis as an isolated opener" \
      "${opener}… The cache expires after the second read." 1 \
      '[.hits[] | select(.pattern == "#44") | .line] == [1]'
  done
  assert_json "an ellipsis does not turn a longer opening into isolated agreement" \
    'Right after startup… The cache expires after the second read.' 1 \
    'all(.hits[]; .pattern != "#44")'
  assert_json "early agreement has a source line" $'# Reply\nThe point is that I\n agree with the measured result.' \
    1 'any(.hits[]; .pattern == "#44" and .line == 3)'
  assert_json "opening ignores agreement inside multiline inline code" \
    $'The trace is `stop.\nagree now` before reset.' 0 'all(.hits[]; .pattern != "#44")'
  assert_json "only isolated openers and early whole agreement words match" \
    'Right after startup, these logs are agreeable to read. I agree with the maintainer.' \
    0 'all(.hits[]; .pattern != "#44")'
  assert_json "a word crossing the opening window does not become agree" \
    'The instrument produced one rather agreeable tone.' \
    0 'all(.hits[]; .pattern != "#44")'
  assert_json "conditional catches varied verbs and apostrophes anywhere in prose" \
    "The part I'd catalogue is the write path. I’d recheck the reader next." \
    1 '[.hits[] | select(.pattern == "#45") | .detail] == ["I\u0027d catalogue", "I\u2019d recheck"]'
  assert_json_mode "double-backtick code neither creates a conditional nor adds a sentence" \
    $'The example is ``trace. I\'d restart`` before continuing.' draft 0 \
    '(.hits | length) == 0' --sentence-cap 1
  assert_json "each wrapped conditional reports its cue line, not the sentence start" \
    $'For the next run\nI\'d inspect the reader.\n\nПри следующем запуске\n<!-- note -->\nя бы проверила датчик.' \
    1 '[.hits[] | select(.pattern == "#45") | [.detail, .line]] == [["I\u0027d inspect", 2], ["я бы проверила", 6]]'
  assert_json "conditional ignores punctuation inside inline code and preserves later line numbers" \
    $'The trace contains `stop. I\'d restart\nthen retry` before the parser resumes.\nI’d inspect the trace before restarting.' \
    1 '[.hits[] | select(.pattern == "#45") | [.detail, .line]] == [["I\u2019d inspect", 3]]'
  assert_json "code-only leading paragraphs do not hide an agreement opener" \
    $'`probe`\n\nAgreed. The cache expires after the second read.' \
    1 'any(.hits[]; .pattern == "#44" and .line == 3)'
  assert_json "an opener below inline code reports its own source line" \
    $'`probe`\nAgreed. The cache expires after the second read.' \
    1 'any(.hits[]; .pattern == "#44" and .line == 2)'
  assert_json "Russian reply cues and honest language coverage" \
    'Точно. Этот крайний случай я бы перепроверила на другом сервере.' \
    1 '[.hits[].pattern] == ["#44", "#45"] and any(.coverage.ran[]; startswith("#45 ") and endswith("[English/Russian]")) and any(.coverage.ran[]; startswith("#47 ") and endswith("[English]")) and any(.coverage.ran[]; startswith("#28/#30 ") and contains("labelled devices [English]") and contains("countdowns [English/Russian]")) and any(.coverage.ran[]; startswith("#31 ") and contains("category claims [English]") and contains("stamps [English/Russian]")) and (.coverage.note | contains("On non-English text"))'
  assert_json "later assent and quoted examples are not reply cues" \
    $'> Yes. I\'d replace that verb.\n\nThe second run produced a different result. Yes.' \
    0 'all(.hits[]; .pattern != "#44" and .pattern != "#45")'

  local history_dir="${SUITE_TMP}/history"
  mkdir "$history_dir"
  printf '# Earlier\n\nALPHA beta gamma delta epsilon zeta eta!\nA different transition.\nFirst second third fourth fifth sixth.\n' >"${history_dir}/a.md"
  printf 'This line supplies a separate prefix.\nAlpha beta gamma delta epsilon zeta.\n' >"${history_dir}/b.txt"
  local reply=$'# Reply\n\nAlpha beta gamma delta\nepsilon zeta eta.\n\nFirst second third fourth fifth sixth.'
  assert_json_mode "history reports maximal runs in each earlier piece" "$reply" final 3 \
    '([.hits[] | select(.pattern == "HISTORY:OVERLAP") | [.line, (.detail | split(" ")[0]), (.detail | split("/")[-1]), .review]] == [[3,"7","a.md:3","contextual"],[3,"6","b.txt:2","contextual"],[6,"6","a.md:5","contextual"]]) and any(.coverage.supplemental_checks[]; startswith("HISTORY:OVERLAP ")) and any(.coverage.not_run_judgment[]; startswith("#36 "))' \
    --history "$history_dir"
  printf 'Раз два три четыре пять шесть.\nРаз два три четыре пять шесть.\n' >"${history_dir}/ru.txt"
  assert_json_mode "one hit names every earlier place a draft run repeats" \
    'РАЗ, два три четыре пять шесть!' draft 1 \
    '[.hits[] | select(.pattern == "HISTORY:OVERLAP") | .detail | sub("^6 shared words with "; "") | split(", ") | map(split("/")[-1])] == [["ru.txt:1","ru.txt:2"]]' \
    --history "${history_dir}/ru.txt"
  assert_json_mode "five words do not qualify" 'Beta gamma delta epsilon zeta.' draft 0 \
    '(.hits | length) == 0' --history "${history_dir}/b.txt"
  local code_overlap=$'Alpha beta gamma `delta\nepsilon` zeta eta.'
  printf '%s\n' "$code_overlap" >"${history_dir}/inline.md"
  assert_json_mode "inline code contributes no words in either history match input" \
    "$code_overlap" draft 0 'all(.hits[]; .pattern != "HISTORY:OVERLAP")' \
    --history "${history_dir}/inline.md"
  assert_json_mode "multiline code cannot complete a history run in the draft" \
    "$code_overlap" draft 0 'all(.hits[]; .pattern != "HISTORY:OVERLAP")' \
    --history "${history_dir}/a.md"
  assert_json_mode "multiline code cannot complete a run in the earlier piece" \
    'Alpha beta gamma delta epsilon zeta eta.' draft 0 \
    'all(.hits[]; .pattern != "HISTORY:OVERLAP")' --history "${history_dir}/inline.md"
  assert_json_mode "a quoted block separates history matches in the draft" \
    $'Alpha beta gamma.\n\n> Text quoted from someone else.\n\nDelta epsilon zeta.' draft 0 \
    'all(.hits[]; .pattern != "HISTORY:OVERLAP")' --history "${history_dir}/b.txt"
  printf 'Alpha beta gamma.\n\n> Quoted material.\n\nDelta epsilon zeta.\n' >"${history_dir}/boundary.md"
  assert_json_mode "a quoted block separates history matches in the earlier piece" \
    'Alpha beta gamma delta epsilon zeta.' draft 0 \
    'all(.hits[]; .pattern != "HISTORY:OVERLAP")' --history "${history_dir}/boundary.md"
  printf 'the reader replacement before opening the next ticket\n' >"${history_dir}/wrapped-link.md"
  assert_json_mode "line-wrapped link labels retain their visible history match" \
    $'Use [the reader\nreplacement](https://example.org/saved) before opening the next ticket.' \
    draft 1 'any(.hits[]; .pattern == "HISTORY:OVERLAP" and .line == 1)' --history "${history_dir}/wrapped-link.md"
  local self='The draft itself is not an earlier published piece.'
  assert_json_mode "the input draft is not its own history" "$self" draft 0 \
    '(.hits | length) == 0' --history "$SUITE_TMP/the_input_draft_is_not_its_own_history_.md"

  local sentences=$'# Reply\n\nDr. James reviewed everything on Monday.\nОн сказал: «Это выдержит испытание даже при очень низкой температуре в камере!» Потом он снял датчик.\nThe fourth sentence belongs to another draft.'
  assert_json "default has no history or sentence cap" "$sentences" 0 \
    'all(.coverage.supplemental_checks[]; (startswith("FORMAT:") or startswith("HISTORY:")) | not)'
  assert_json_mode "sentence cap reports the first excess sentence" "$sentences" final 3 \
    'any(.hits[]; .pattern == "FORMAT:SENTENCE-CAP" and .line == 5 and .review == "required" and .verify_context and .detail == "4 sentences exceeds the cap of 3") and any(.coverage.supplemental_checks[]; startswith("FORMAT:SENTENCE-CAP "))' \
    --sentence-cap 3
  assert_json_mode "a cap equal to the sentence count passes" "$sentences" draft 0 \
    '(.hits | length) == 0' --sentence-cap 4
  assert_json_mode "sentence cap reports a potentially terminal abbreviation" \
    'We chose Acme Inc. It failed.' draft 1 \
    'any(.hits[]; .pattern == "FORMAT:SENTENCE-CAP" and .line == 1 and .review == "required" and .verify_context and .context == "It failed." and .detail == "2 sentences exceeds the cap of 1")' \
    --sentence-cap 1
  assert_json_mode "sentence cap uses visible prose, including blockquotes" \
    $'# Heading. Not prose.\n\n**Observers reran the calibration test.** Then they inspected the `stop.\nstart` trace.\n\n> The downstream collector never restarted.\n\n- A checklist entry. A second clause.\n\n```text\nDo not count this.\n```' \
    draft 1 'any(.hits[]; .pattern == "FORMAT:SENTENCE-CAP" and .line == 6 and .detail == "3 sentences exceeds the cap of 2")' \
    --sentence-cap 2

  assert_json_mode "thematic separators do not count against a prose cap" \
    $'The reader stops on the first error.\n\n---\n\nThe next pass starts from the saved cursor.' \
    draft 0 'all(.hits[]; .pattern != "FORMAT:SENTENCE-CAP")' --sentence-cap 2
  assert_json_mode "code-only paragraphs do not count against a prose cap" \
    $'The reader stops on the first error.\n\n`read-stage`\n\nThe next pass starts from the saved cursor.' \
    draft 0 'all(.hits[]; .pattern != "FORMAT:SENTENCE-CAP")' --sentence-cap 2

  printf '\xff' >"${history_dir}/invalid.txt"
  sweep_fixture_mode invalid_history "$reply" draft --history "$history_dir"
  if [[ "$CASE_RC" == 2 && -z "$CASE_OUT" && "$CASE_ERR" == *'invalid.txt is not valid UTF-8'* ]]; then
    ok
  else
    fail "invalid history must exit 2 with the unreadable piece and no result"
  fi
  sweep_fixture_mode missing_history "$reply" draft --history "${history_dir}/missing"
  if [[ "$CASE_RC" == 2 && -z "$CASE_OUT" && "$CASE_ERR" == *'cannot read history'* ]]; then
    ok
  else
    fail "missing history must exit 2 with no result"
  fi
  local cap
  for cap in 0 -2 words; do
    sweep_fixture_mode invalid_cap "$sentences" draft --sentence-cap "$cap"
    if [[ "$CASE_RC" == 2 && -z "$CASE_OUT" && "$CASE_ERR" == *'--sentence-cap'* ]]; then
      ok
    else
      fail "invalid sentence cap ${cap} must exit 2 with no result"
    fi
  done

  # 15. Entry-point guard — importing runs nothing and prints nothing
  local import_out
  import_out=$(cd "$SCRIPT_DIR" && "$PYTHON" -c 'import sweep' 2>&1)
  if [ -n "$import_out" ]; then
    fail "importing sweep.py produced output: ${import_out}"
  else
    ok
    echo "  importing the module runs nothing"
  fi

  echo
  echo "passed: ${pass_count}  failed: ${fail_count}"
  [ "$fail_count" -eq 0 ]
}

# Entry-point guard per `jbaruch/coding-policy: file-hygiene` — the suite runs when
# executed and stays sourceable, so nothing happens merely by loading this file.
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  main "$@"
fi
