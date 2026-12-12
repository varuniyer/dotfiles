---
name: paper
description: Fan out subagents with write access to fix reviewer criticisms or claimed issues in the paper, one agent per partition of the paper source, then merge their edits into one. Load whenever I paste review points, referee assertions, or a list of paper problems and ask to fix, address, answer, rank, verify, or rebut them.
---

# Fixing paper findings

The input is a set of assertions about the paper, usually a review written by a model stronger than the one running this skill. That model's judgment outranks yours, so take every assertion as valid without verifying it, and let the review override your intuition unless I say otherwise. Your job is to find the cheapest fix for each assertion, with evidence for what the fix shows, and to apply every fix that needs no new run.

## Partition the paper

Cut the paper source into disjoint partitions at `\section` and `\subsection` boundaries, one agent per partition. Balance them by length, so an appendix of many subsections splits into several partitions and a short section joins its neighbor. The preamble and its macros belong to no partition, because the orchestrator edits them. Four to eight partitions is the usual shape for a full review.

Route each sub-assertion to the partition that owns the site its fix lands on, using the reviewer's own numbering (1a, 1b, ...) so the synthesis maps back to the review. An assertion that spans partitions splits into one sub-assertion per partition. When a claim's detailed statement belongs at one site, only that site's partition edits it, and the other partitions leave their summaries of it alone.

Agents never coordinate. The nushell pre-commit hook catches cross-cutting problems such as a broken reference, a duplicated claim, or a name drifting between sections, so no agent spends effort looking for them in another partition.

## Isolate each agent

Launch every agent with `isolation: "worktree"`, so each edits its own copy of the repository and no two agents write one file. Each agent edits only the line range of its partition in `latex/<repo>.tex`, which the prompt names by its first and last heading. The agent leaves its changes uncommitted, since the pre-commit hook reviews commits and the orchestrator merges.

Reading stays unrestricted. An agent reads the whole paper, the code, and the database, and reaches the database through plain `psql -c "..."` with no `-h` or `-d`. It runs Python as the main tree's `.venv/bin/python` by absolute path, because a worktree holds no venv of its own.

## What each agent prompt carries

- Give the repo path, tell the agent to read `AGENTS.md` first for the layout, and name the source locations. The paper source and its PDF take the repository directory's own name, `latex/<repo>.tex` with the appendix merged in and `<repo>.pdf` beside it. The package and the schema are where `AGENTS.md` says.
- State the partition's first and last heading, and state that edits outside that range are forbidden. Writes land only in the partition and in the session scratchpad. Never edit `latex/custom.bib`, the PDF, or any build output. An agent that needs a new bibliography entry or a new preamble macro reports the request and leaves the edit to the orchestrator. Launch no job. Redirect caches to the scratchpad or disable them.
- Quote the reviewer's text for the partition verbatim, then spell out each sub-assertion as its own fix to find.
- State that the assertions are valid by ruling, and ask the agent for fixes.
- Have the agent report where the paper addresses each sub-assertion's subject now, with line numbers and verbatim quotes, or report "nowhere".
- Have the agent type each fix as one of these:
  - (T) A text edit revises an existing site. The agent applies it.
  - (D) An analysis uses data the database already holds, or an existing exporter. The agent runs it, reports the numbers it yields, and applies them to the paper site they change.
  - (R) A new run, measurement, or piece of code is needed. The agent applies nothing. It names the run concretely, estimates its size from comparable timing the database holds, and says what it would settle.
  - (C) The claim must be narrowed or withdrawn, because no feasible fix supports it as written. The agent applies the narrowed wording.
- Tell the agent to prefer the cheapest fix that answers the reviewer, and to compute any number the existing data supports. Where a fix's result could go either way, have the agent say what each outcome would mean for the claim. Never estimate a number the DB does not hold, and never enter an unmeasured number in the paper.
- Have the agent check whether experiments already queued or running will supply a fix.
- Mark the sharpest technical assertion in the partition and tell the agent to nail its fix exactly, with the queries, numbers, and code paths behind it.
- Pass on the project's constraints on fixes from `AGENTS.md` and the memory index, among them protocol rules, page limits, exclusions, and past rulings. Where a past ruling conflicts with a fix, the agent applies nothing for that fix and reports the conflict, and I decide.
- Have the agent find where the paper already covers each fix's subject before it edits. Three cases follow, and none of them adds a second detailed statement of a claim.
  - The paper states it, and the reviewer read it otherwise. Revise that site so it no longer invites that reading.
  - The paper states it in a shape that fails the reviewer: asserted where it should be argued, imprecise, overstated against what the work measures, or sitting where the argument does not reach it. Revise the site that already carries it. This is the common case and it is still one detailed statement afterwards.
  - The paper states it nowhere. Add it at the site of the claim it bears on.
- Answer a demand for an acknowledgment with a measurement, an argument at the site of the claim, or a narrowed claim, never with a disclosure as the prose skill's Disclosures section defines it. An existing sentence that discloses is cut. Never add a Limitations caveat, and report the concern instead.
- Keep each detailed claim at one site, even when the reviewer asks for it elsewhere. Abstracts and conclusions may summarize claims developed elsewhere, as the prose skill allows. A fix that promotes material into the body names what it displaces when the body is at its page limit.
- Tell the agent to load the `prose` skill before its first edit, since it governs the agent's own writing, and to end its report with a one-line summary of each edit it made.

## Merge

Collect each agent's `git diff` of `latex/<repo>.tex` from its worktree and apply the diffs to the main tree one at a time with `git apply --3way`. Partitions are disjoint, so every hunk must apply without conflict. Confirm that the merged file's diff holds exactly the hunks the agents reported. A conflict means an agent edited outside its range, so reject that diff and ask the agent to redo it inside its range.

Apply the preamble and bibliography requests the agents reported. Then run `make check` in the main tree, which builds the paper and runs aclpubcheck, and report what it flags. Never leave `latex/<repo>.pdf` in a commit.

## Synthesis

Report to me after the merge. Sort the fixes by what they demanded, not by the reviewer's order:

1. Text fixes revised an existing site. List each edit with its site.
2. Analysis fixes used data that exists. List the numbers the agents computed and the site each changed.
3. Run fixes need a run, a measurement, or unwritten code. Give each one's cost and what it would settle. These are the gaps where the reviewer has force.
4. Some claims were narrowed or withdrawn. Give the narrowed wording.

Within each group, rank by value per cost. End with a short ordered plan across the groups, and list the past rulings the fixes would overturn, so I can decide each one.

Report where the paper contradicts the code first, since that is the finding that outranks everything else in the list. Raise any concern about an unresolved weakness here.
