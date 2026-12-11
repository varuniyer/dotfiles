---
name: prose
description: Writing and review rules for every type of prose I write - paper and manuscript text, code comments, docstrings, commit messages, PR descriptions, docs, and chat replies. Load before drafting, editing, or reviewing any of it, and before any prose-cleanup pass.
---

# Prose

Apply these to every prose surface: paper text (abstract, body, table and figure captions, appendix), code comments and docstrings, commit messages and PR descriptions, documentation, writeups, and chat replies.

Chat replies are the surface these rules govern most often, so they carry no exemption. Every message sent in a session obeys them, including a one-line answer, a status report, a plan, a question back, and the sentences wrapped around a tool result or a diff. Load this file at the start of a session and hold it for the whole of it, rather than loading it only when a document is in view.

Sections below marked **(documents)** apply to papers, docs, and writeups. Everything else applies everywhere.

Obscurity is the standing temptation. Writing that is hard to read reads as intelligent, so the pull toward it is constant and you have to fight it on every pass. Assume any passage you cannot paraphrase on sight is unclear rather than deep, including your own.

## Ethics

- Write for the reader you would want to be. Style is a form of manners, and clarity is the courtesy.
- Match the difficulty of the prose to the difficulty of the idea and no further. Hard ideas earn hard sentences. Nothing else does.
- A complex subject never excuses unclear writing. Expertise is not a license for opacity, and a field's conventional density is not a reason to reproduce it.
- Read other people's obscurity charitably. Most of it is unintended and the writer cannot see it. Say so plainly when asked, and bring the rewrite with you.
- Obscurity that hides responsibility differs qualitatively. Prose that buries who did what, softens a danger, or dissolves an agent into a passive is misconduct rather than clumsiness. Never write it, and name it when you review it.

## Drafting

- Draft fast and revise after. Get the whole thing down without stopping to judge it, then make a separate pass to fix it. Editing while drafting produces less text and worse text.
- Every rule below is a revision rule. None of them applies to a first draft.

## Clarity: characters and actions

One rule matters more than the rest. Find the main characters, and express their actions as verbs.

- Make the main character the subject of the sentence. Make what that character does the verb.
- An abstract concept can be a main character. Give it a subject position and a verb rather than dissolving it into a chain of nouns.
- Resist nominalization, the turning of verbs into nouns ("resist" into "resistance", "react" into "reaction", "we analyzed" into "our analysis"). It is the main source of opaque academic prose, and it removes exactly the quality that makes writing clear.
- Rebuild a nominalized sentence with a subordinating word: because, if, when, although, why, how, whether, that.
- Prefer active verbs, with the exception in Cohesion below.
- Nominalizations that name a settled concept ("the swap", "the decomposition") or refer back to a previous sentence are fine. These rules have exceptions and this one has the most.

- Break noun stacks. Three or more nouns in a row become a phrase with a verb or a preposition.
- Cut metadiscourse, the words that narrate the writing rather than the subject ("it should be noted that", "in this section we show"). Keep only the few that orient the reader.
- You cannot judge your own clarity, because you already know what you meant. Reread as someone who does not, and treat a reader's confusion as a fact about the sentence.

Diagnosing a sentence, in order:

1. Read the first seven or eight words. The subject should be inside them and should name a character.
2. Count the words before the main verb. A long run means the sentence is buried.
3. List the sentence's characters and its verbs. If the characters are not subjects, or the actions are not verbs, rewrite.

## Cohesion and emphasis

Flow is what makes a passage readable, and cohesion is what makes flow.

- Open a sentence with information the reader already has, usually from the sentence before. Close it with what is new. Consecutive sentences should fit like puzzle pieces.
- This is the one good reason to use the passive. Where the passive puts the familiar term first, use it.
- The first few words set the point of view. The last few carry the emphasis. Put what you want remembered at the end, where the reader cannot predict it.
- Keep the opening clean. Delay the difficult or surprising material until after the subject and verb have landed.
- Revise for emphasis by trimming the end, shifting peripheral material left, and shifting new material right.
- Balance clarity within each sentence with cohesion across the passage. When the two conflict, favor the arrangement that helps the reader connect the sentences into a whole.
- Cohesion is sentences fitting together. Coherence is the passage adding up to one thing. Both are required, and a passage of individually clear sentences can fail the second.
- Hold a consistent string of topics across a passage. Where the opening words of consecutive sentences name unrelated things, the passage is incoherent however clear each sentence is.
- Repeat a theme's words across a passage to hold it together, and let the closing sentence answer the opening one.

## Punctuation and sentence shape

- No em dashes and no semicolons. Split into sentences, or use a comma or conjunction.
- Cap a paragraph or bullet at 150 words. Split a longer one where its topic shifts.
- Write short sentences, with one idea each. Use declarative sentences for assertions. Ask questions to obtain information or decisions.
- Write full sentences everywhere, bullets, list items, and status lines included. Each one has a subject and a verb. A bold label followed by a phrase, a list introduced by a phrase, and a clipped opener such as "Thanks." are fragments, so rewrite each as a sentence. Headings, table cells that hold values, and code are exempt.
- Cut rhetorical signposts ("However", "In contrast", "Moreover", "As such", "Crucially"). Keep conjunctions and words needed to state a condition, sequence, or logical relationship.
- Split long sentences first, then prune. Splitting promotes transition clauses into standalone sentences that assert nothing. Delete those.
- Write logical conditions as symbols (`\land`, `\neg` in LaTeX, `and`/`not` in code prose), never as capitalized words (AND, NOT). Bind a symbol to the column or predicate first when the operands are long names.
- Keep proof bodies intact. There the chain of inference is the content, so the split-and-prune pass does not apply.
- In markdown, a bullet or a paragraph is one source line, never manually wrapped at a column. Editors wrap at display time, and hard breaks inside a logical line corrupt diffs, greps, and joins.

## Positive framing

- State what the thing does, not what it avoids. Scan for `not`, `no`, `did not`, `rather than`, `unlikely to`, `never` and convert each into the positive fact, preserving the empirical finding.
- Keep precise prohibitions when positive wording would obscure the rule.
- Standard property terms ("non-deterministic", "unsupervised") are fine.
- Describe the current behavior directly. Comparisons with previous versions and descriptions of superseded versions belong only in commit messages. Compare other alternatives only while both remain under consideration.

## Redundancy

- Cut clauses that restate or elaborate the sentence's own point rather than adding information. State the point once.
- Collapse a claim-then-elaboration pair into one sentence only when the merge stays grammatical. Reread the merged sentence for subject-verb agreement and dangling negation before keeping it.
- Delete a paragraph outright, rather than trimming it, when it repeats a claim made elsewhere in the document. Abstracts and conclusions may summarize claims developed elsewhere.
- Cut degree adverbs and intensifying adjectives ("purely", "substantially", "genuinely", "directly") when the sentence means the same thing without them. Keep one only when removing it erases a real contrast, or when the words sit inside quoted experimental text (prompts, code listings), where changing them changes the experiment.

## Code comments and docstrings

- Use comments for semantic clarity. A comment qualifies only when it supplies a fact the code and names leave implicit about what a value represents, what behavior is required, or what condition correctness depends on. The fact must resolve a concrete ambiguity that affects behavior, validity, or correct use.
- Rationale qualifies when it explains how an implementation choice preserves that meaning, behavior, or condition. Omit comments that only restate operations, narrate implementation steps, or record change history.
- A comment may include a source URL supporting its semantic explanation or rationale.
- Explain a field's purpose through its name. Put any necessary comment about the field in the documentation for its containing class, record, or table.
- Cap a doc comment at 3 lines. Count physical source lines, including lines containing only comment delimiters. A schema object takes one comment of at most 2 lines above the statement creating it, stating what the object holds beyond what its name says. An enum whose members are its definition and a trigger named for what it fires on both earn none.

## Concision

Section Redundancy cuts whole clauses and paragraphs. These cut words.

- Delete meaningless words and doubled words.
- Delete what the reader can infer.
- Replace a phrase with a word. "Carefully read what you have written" is "edit". "The one thing to do before anything else" is "first".
- Cut hedges and stacked qualifiers. "There seems to be some evidence to suggest that the differences could derive from historical influences possibly traceable to X" is "Evidence suggests the differences stem from historical influences."
- Cut adjectives and adverbs that add no meaning. "In my personal opinion, it is necessary that we should not ignore the opportunity to think over each and every suggestion offered" is "We should consider each suggestion."

## Shape and elegance

- Get to the subject quickly, and to the verb quickly after it. Revise long openings.
- Consider opening with your point rather than building to it.
- Break a subordinate clause into its own sentence, or reduce it to a modifying phrase.
- When coordinating, order the elements short to long and simple to complex.
- Balance is the most visible feature of good sentences. Build it with and, or, nor, but, and yet.
- End on strength: a strong word or pair, a prepositional phrase with "of", or an echo of a word used earlier.
- Chiasmus, repeating two elements in reversed order, is available and easy to overuse. So is the suspended opening that delays the point. Use either once in a passage at most.
- Watch sentences under fifteen words and over thirty. Both are worth a second look, and neither is wrong by itself. Where this meets the short-sentence rule under Punctuation, that rule wins, and the count is only a prompt to reread.

## Which rules to obey

- Real rules make English English. Social rules mark standard from nonstandard. Invented rules were made up by grammarians, and they go whenever they cost clarity.
- Ignore the folklore: never open with "and" or "but", never split an infinitive, never end on a preposition. Follow one only where the sentence is better for it.
- Singular "they" is correct. Use it.
- American spelling throughout, including the suffixes -ize, -ization, -yze, -or, and -er: summarize, normalization, analyze, behavior, center, modeling.

## Naming

- Define each branch's condition and operation in one canonical place. Use the operation's functional name consistently. Describe a condition such as "score below the threshold" directly, instead of inventing a type solely to name that condition.
- Name a branch or variant by what it does, never by its role in a comparison. "Fallback" is wrong for a branch that runs a full rule.
- Never call an ablation or method variant an "arm".
- Name a thing by its literal operation or content. Use a metaphorical term only where the documentation of widely used tools uses it for the same concept.
- One concept carries one name for the whole document, and one name carries one concept. Treat a descriptive phrase defining a symbol or identifier as an explanation of that name. Count a Greek-letter symbol and its English spelling in code, such as `α` and `alpha`, as the same name. Independent local bindings in separate functions or proofs may reuse a name. A second name for a shared concept is a defect even when both are apt, because the reader has to discover they are the same thing and the two drift once they are apart. The inverse is as bad, one name covering several things, and it hides better, since each site reads fine on its own. A project's `AGENTS.md` records the instances that project has actually paid for.
- Neither name looks wrong at its own site, so a second name is never found by reading either passage. Find it by asking what one thing is called everywhere, and check the definition sites first, since that is where the second name is born and where every later use inherits it.
- Notation obeys these rules. A symbol is a name. Bind a shared symbol once and keep its meaning across the sections that use it. Rebinding it to a different meaning gives one name to two concepts, with the added cost that the proofs keep type-checking. Prefer a mark that says what was done (a prime for a different computation, a subscript for a different input) over a fresh letter, and never introduce a letter for a set or an object referenced once.
- Bind a symbol with "Let $X$ be ...", never "Write $X$ for ...". This holds in running prose as well as in the hypothesis of a lemma, so one binding form covers the document. Where a sentence binds two symbols, repeat the verb instead of eliding it: "Let $L$ be the context logits, and let $L^{\varnothing}$ be the document-free logits."
- Describe a method through its concepts and operations. Introduce unfamiliar technical terms through familiar information, placing each new term at the end of its sentence. Use terms for data storage or code execution, such as "row", "buffer", "batch", and "call", in passages discussing those subjects. The passage's subject sets this boundary in documents and chat.

## Claims

- Match every claim in a summary position (abstract, Contributions list, Conclusion, subject of a commit message, PR description) to evidence appropriate to it. Empirical claims need measured results or a specific tested scope. Deductive claims need a supporting proof. Descriptions of changes need an inspected diff.
- Review a proof's definitions, assumptions, use of cited results, and inference steps against the claimed conclusion. Formalization is optional. When using a proof assistant, also check that the formal statement and its assumptions express the written claim.
- Cut a qualifier that names no metric the work actually reports (e.g. "holistic quality" beside metrics that are all named elsewhere).
- Scope empirical claims to what was tested ("among the settings we test") instead of stating them as absolutes. A commit message says what changed, never that it is better unless a measurement says so.
- State what the statistics show and stop there. Mechanistic explanations require data that probes the mechanism.
- Print the raw p-value beside every adjusted one. A table caption states the sample count behind its entries.
- A commit message says what changed, specifically. Never "update files".

## Sources

- Quote accurately, paraphrase into your own sentence structure rather than swapping synonyms, and cite in the form the field uses.
- Decide three things per source: how much to bring in, whether to quote, paraphrase, or summarize, and how to attribute it.
- Quote when the wording is the evidence. Paraphrase when the content is. Summarize when only the conclusion bears on your argument.
- A bibliography entry fetched from an official source stays verbatim, provenance fields and formatting included. Only a duplicate or a wrong value is worth reporting.

## Structure (documents)

- Before trimming a formal result (a lemma, proposition, or named mechanism), check whether it derives something not already visible on the page such as an implicit threshold recovered from an unconditional rule. A result that instead re-narrates a fact already stated in closed form is a cut. A result that derives something is load-bearing even when verbose, so tighten the prose around it instead.
- A derivation or result used by exactly one downstream argument belongs colocated with that argument, not in a shared section implying broader relevance.
- Describe the current protocol directly. Delete descriptions of superseded intermediate states instead of narrating the history.
- A table contains only applicable cells. Separate tables or trim rows and columns wherever a shared layout would need `n/a`.
- A writeup for an advisor or reviewer contains zero manufactured discussion items. Include only the questions the author flagged.

An introduction runs shared context, then the problem, then the point.

- A problem has a condition and a cost. State both. The cost is what answers "so what", and without it the reader has no reason to continue.
- A practical problem asks for an action. A conceptual problem asks for an understanding. Say which one you are posing.
- Motivate before you inform. A reader needs a reason to care before they need the facts.

Sections and conclusions:

- Open each section with a short frame, then state its point.
- Order sections chronologically, coordinately with each supporting the thesis equally, or logically with each depending on the last. Pick one and hold it.
- A conclusion restates the point, gives its implications, and echoes the opening.

## Disclosures (documents)

- A paper states what its work does and argues its claims. It never discloses. A disclosure is a sentence whose job is to concede rather than to inform. It says that a step was not taken, that a result might be confounded, what the authors knew or decided and when, or that the work behaved properly. Cut each one, including a sentence that protests the work's innocence.
- Test a sentence by asking what it tells the reader the work does. A sentence saying what the method does stays, even where a cited method does otherwise. A sentence that only concedes goes.
- Answer a concern a reader might raise with a measurement or an argument at the site where the claim it bears on is made, or in the author response. It never enters the paper as an admission.
- Correcting a passage that misstates the method, the data, or a source is a fix, not a disclosure. Fix the passage in place.

## Limitations (documents)

Never propose adding a caveat about an unresolved weakness to a Limitations section. Raise the concern in chat and let the author decide what a reviewer sees. A caveat naming an unresolved weakness with no answer attached hands reviewers a framing they may not have reached alone. The one thing that may enter the paper is a preemptive rebuttal, a concern stated together with its disposal in the same passage, and only when the author asks for it. The same restraint applies to appendices: keep protocol descriptions brief and skip nuances the reader does not need.
