# Taskfolio log — proposal rules (step 3)

Read from [SKILL.md](../SKILL.md) at step 3. Work window, lunch window, project mappings and the user's first name come from the workspace's `references/taskfolio-guide.md` (`{WORK_START}`–`{WORK_END}`, `{LUNCH_START}`–`{LUNCH_END}`, default lunch 12:00–13:00). A value the guide lacks → ask once and save it there.

## Day window

- Slots run continuously from `{WORK_START}` to `{WORK_END}`. Evidenced work after `{WORK_END}` is overtime and gets its own slot.
- Start/End use 15-minute steps. Round a meeting's start and end to the nearest step (11:40 → 11:45) and write the real time in Description — the Start/End selects offer 15-minute options only.

## Lunch

- Taskfolio takes the lunch hour off **any** entry whose Start–End overlaps the lunch window. Morning slots end at `{LUNCH_START}`, afternoon slots start at `{LUNCH_END}`, unless there is evidence of work inside lunch.
- A short non-meeting action inside lunch (e.g. a comment at 12:50) gets no lunch slot: keep the slots around lunch and write its real time in the Description of that card's entry.
- A meeting that overlaps lunch → a question with the day total for each option: (a) end it at `{LUNCH_START}` and note the real end in Description; (b) keep the span — logged = span − lunch (offer only when that is ≥ 15 m); (c) keep the span and raise Logged by hand to the real duration.

## Hours, in this order

1. Meetings at their (rounded) Calendar times.
2. Each kept card gets the 15-minute slots its evidence times cover; a point-in-time event covers the slot that contains it (14:40 → 14:30–14:45).
3. The rest of the work window is split across that day's cards in proportion to their event count (an event = a status, TC or result change, a comment, or a sent chat message naming the key; a link, other field edit or mention is not), in 15-minute steps rounded down, minimum 30 m per entry; leftover steps go one each to the cards in order of latest event. Example: 3 h left, card A 2 events, card B 1 event → A 2 h, B 1 h.
4. Filler goes into the gaps next to each card's own blocks (meetings are skipped when looking for neighbours): a gap between two blocks of the same card → that card; between two different cards → split so each reaches its step-3 total; before the first card block → that card; after the last → the last card, up to its step-3 total; time still left → one step at a time over the day's cards in order of latest event. Say in the notes which card got how much filler, and mark time with no direct timestamp as `filler` in the Evidence column.
5. One card = one entry per continuous block: the card's draft takes its first evidenced block, later blocks are `+ Add`.

## Meetings (Calendar)

- `declined` → not logged. `accepted` or `tentative` → logged.
- No answer → logged when the event is part of a recurring series (`recurringEventId`); a non-recurring event with no answer → ask.
- Two meetings in the same slot → keep the one the user accepted; both accepted → ask which one they attended.
- Subcategory: Sprint ceremony (title names a ceremony: stand-up, grooming, planning, demo, retro) · External (an attendee outside the company domain) · Internal (otherwise).

## Other evidence

When a day still has ≥ 1 h of the work window not covered by any Jira, Slack or Calendar event, check the other sources the guide lists (git commits, chat tools). Otherwise list them as "not checked" in the gaps. A source the guide requires but you cannot reach → `failed`, never "not checked".

## Questions — collect, never guess

A cell no rule fills shows exactly `?` with a numbered question below the tables; a value a rule derives is filled, never asked. Typical questions: a Subcategory no event or meeting rule gives, a meeting over lunch, overlapping meetings, a non-recurring unanswered meeting, a Project no mapping gives, any `failed` source. If an answer changes a row or total, show that day's table again and wait for a new confirm.
