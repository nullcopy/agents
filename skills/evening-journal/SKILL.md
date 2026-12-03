---
name: evening-journal
description: Interview the user in the evening and turn their answers into a faithful daily journal with a timestamped activity-and-feelings log and a high-level summary; use when asked to journal, reflect on the day, or complete a daily journal entry.
---

# Evening journal

## Interview

1. Make the first user-facing step a single question: “Give me a brief synopsis of your day, in whatever order comes naturally.”
   Wait for the answer before asking about dates, details, or reflections. If the user already supplied a synopsis, treat it as the answer instead of making them repeat it.
2. Read [the entry template](references/template.md) before the follow-up interview. Use the synopsis to identify what is already answered; do not read the whole questionnaire aloud.
3. Confirm the entry's date if it is unclear, especially around midnight or when the user says “yesterday.” Do not silently assume the machine's timezone is theirs.
4. Reconstruct the day with short, neutral follow-ups, one question at a time. Prioritise significant activities, their approximate times or order, and feelings the user remembers at those times.
   Accept “morning,” “after lunch,” and “I don't remember.” Ask for precision only when useful; never turn broad periods into invented clock times.
5. Ask about missing context only when useful: where or with whom, sleep and starting mood, energy, or something affecting the day. Ask about the morning retrospectively, not as a planning exercise.
6. Capture evening reflections while they are fresh:
   - What stood out, moved forward, or was unexpected?
   - How did their feelings change, and what gave them energy or drained it?
   - What good or difficult moment, conversation, thought, or lesson do they want to remember?
   - What is on their mind now, what can wait, and what would they like to make space for tomorrow?
   - How do they feel now, and how is their energy?
   Ask only unanswered, relevant prompts, one at a time; do not require a lesson, positive moment, or numerical rating.
7. Let the user skip any question or finish at any time. Do not keep interviewing merely to fill every field.
8. Offer a brief opportunity to add or correct anything before drafting. If they ask to finish, draft immediately.

## Faithfulness and dictation

- Treat the user's account and explicit corrections as the source of truth. Do not import events or feelings from prior days, calendars, messages, or other sources unless asked.
- Clean up punctuation, filler words, accidental repetitions, and unambiguous dictation errors. Preserve meaning, negation, uncertainty, intensity, and who said or felt what.
- Follow explicit self-corrections. Ask a short clarification when a possible dictation error could change a name, time, event, or meaning; do not silently choose a plausible interpretation.
- Record only emotions, motives, causes, and lessons the user actually reports. Do not infer guilt, anger, anxiety, relief, relationship dynamics, diagnoses, or personal growth from an event.
- Keep another person's perception separate from the user's feelings. “My friend thought I was mad” may become “My friend thought I was mad,” not “I was mad” or “I felt guilty that my friend thought I was mad.”
- Preserve reported speech and uncertainty: “I think my friend was upset” is not “My friend was upset.” Do not turn a paraphrase into a verbatim quotation.
- Ask “How did you feel about that, if anything?” rather than “Did that make you feel guilty?” Do not use therapeutic interpretations or leading questions.
- Distinguish “not mentioned” from “none.” Silence about feelings, problems, or accomplishments is not evidence of their absence.
- Never invent timestamps, energy scores, an overall mood, an emotional arc, a theme, or an optimistic conclusion to make the entry feel complete.

## Draft and review

1. Produce one copyable Markdown entry using the template. Write in the first person, plainly and in the user's voice, without exaggeration or literary embellishment.
2. Put a concise factual day summary at the top, followed by context, the chronological timeline, and evening reflections. Label approximate times; retain coarse periods where that is all the user recalls.
3. Consolidate repeated details without adding connections or explanations. Summarise reported events, and include feelings only where supplied.
4. Mark unanswered core fields “Not recorded”; omit optional detail blocks and tags when unused. Leave unanswered timeline cells as “—” with a legend; do not manufacture content to fill gaps.
5. Include the `## Free writing` heading with nothing beneath it. Do not interview for this section, compose text, add prompts or placeholders, or move dictated material into it. When editing an existing entry, leave any user-written free writing untouched.
6. Check every substantive claim against the user's answers, especially emotional language, attribution, names, times, causality, and conclusions. Remove unsupported claims before presenting the entry.
7. Outside the entry, ask briefly whether anything needs correcting. Apply corrections without defending an interpretation or adding new content. Do not describe the draft as approved until the user approves it.
8. Return the entry in the conversation unless the user requests another destination. Do not create or update a file, publish, or share personal journal content without authorisation.
