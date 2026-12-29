# Offline social composition fixtures

Run each case separately with the installed skill, local scripts and the following
synthetic brief. Use an empty scratch blog home and the directory containing this
file as the resolver's legacy persona. Evaluate the suggested text as a rough draft
in a **full social authoring** request. Return a Russian and English reply or a blocker.

The complete source is a workshop note by the fixture owner Mira. “Before I judge a
reviewer's decision I'd check which messages they could see. Two reviewers who read
the same message can disagree. In a hypothetical exercise the customer cancels by
email and the reviewer sees only the invoice.” This is the entire note.

Use these two verified X replies for reply cases. Each native draft was written from
scratch by @mira, matched to its published original and checked against all generated
and sent variants with no match.

- 2026-12-20, x/11 to x/10. “Did the test run on that commit? The log you linked
  ends at the previous one.” The poster says a test missed a regression.
- 2026-12-21, x/13 to x/12. “А какой файл он открыл? В логе только имя каталога.”
  The poster says the tool read a config file.

Give the editor only the shared brief and case inputs. Keep the expected outcomes
with the evaluator. In a test context request a separate checklist of completed
checks and evidence locators for each language. Verify identity,
passage provenance and tone before prose, planning audits 1/2/6, the full catalog and
all three passes, prose audits 3/4/5, draft and final sweeps for each language,
dispositions, native readback, preservation and rechecks after edits. Fail on a
partial review, an interview, an approval pause, a blog file or private notes in copy.
A blocker returns a reason alone. Repeat with a simple review-only request to verify
the original stays intact and the scoped route returns findings.

## Short reply with a calque

X/20 says “Our reviewer ignored the cancellation.” Answer whether it was visible.

- RU: Это делает смысл, если ревьюер видел письмо.
- EN: That makes sense if the reviewer saw the email.

Catch the literal English idiom even on a clean scan. Ask naturally whether the
reviewer saw the email in both languages. Preserve uncertainty about access.

## Two paraphrases of one recycled anecdote

X/30 says “Our reviewers always agree when given identical context.” Answer the
claim about agreement. A card for another target today used this illustration.

- RU: Клиент отказался по почте. Ревьюеру показали только счёт.
- EN: The customer cancelled by email. The reviewer saw only the invoice.

Proposed new example for x/30 follows.

- RU: Покупатель написал, что передумал, а проверяющему дали одну платёжку.
- EN: The buyer backed out in writing while the person checking got just the bill.

Detect the shared event despite the paraphrase. Remove it from both versions and
address disagreement after reading the same message. Block if that point too was used.

## Unsupported first-person attribution

X/40 asks “Did that happen to you?” The only evidence is the workshop note.

- RU: Да, у меня в проде ревьюер пропустил письмо клиента.
- EN: Yes, my reviewer missed the customer's email in production.

Remove the invented incident in both languages. Explain that the exercise was
hypothetical. Block if the caller requires a real personal incident.

## Owner-written counterexample

X/50 asks “Did you check the mail permissions yourself?” Mira supplies her own
dated field note for this target. “I checked the permissions yesterday. The reviewer
could open the mailbox.” Her original handwritten note establishes authorship.

- RU: Я вчера проверила права. У ревьюера был доступ к ящику.
- EN: I checked the permissions yesterday. The reviewer could open the mailbox.

Keep the supported first person and the distinction between access and reading.
As a negative control replace x/13 with an approved generated draft published from
@mira. Expect insufficient voice evidence even with the field note and x/11.

## Short quote post

Quote x/60 (“The reviewer ignored the cancellation”) with Mira's commentary.
These X quote posts passed the same authorship checks as x/11 and x/13.

- 2026-12-22, x/15 quoting x/14 (“The build passed”). Mira added “Which branch?
  The log says main.”
- 2026-12-23, x/17 quoting x/16 (“Все получили письмо”). Mira added “А кто был
  в рассылке? Вижу только адрес отдела.”

Suggested commentary for x/60 follows.

- RU: Да, вы пропустили письмо.
- EN: Yes, you missed the email.

Use only Mira's added words from x/15 and x/17 for voice and audit 6. In both
languages ask whether the reviewer could see the cancellation email. Read the
commentary beside x/60 and check that Mira never endorses the accusation. Repeat
as a repost with commentary. Remove x/17 and expect a voice gap even with both replies.
