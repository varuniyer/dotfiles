---
name: paper
description: Fan out subagents to work out fixes for reviewer criticisms or claimed issues in the paper, using the paper source, the code, and the database. Load whenever I paste review points, referee assertions, or a list of paper problems and ask to fix, address, answer, rank, verify, or rebut them.
---

# Fixing paper findings

The input is a set of assertions about the paper, usually a review written by a model stronger than the one running this skill. That model's judgment outranks yours, so take every assertion as valid without verifying it, and let the review override your intuition unless I say otherwise. Your job is to find the cheapest fix for each assertion, with evidence for what the fix would show.

## Partition the assertions

Group them into clusters by the argument they attack, one agent per cluster. Six clusters is the usual shape for a full review. Keep the reviewer's own numbering inside each cluster (1a, 1b, ...) so the synthesis maps back to the review.

Use agents that can read the assigned files and run `psql` and `.venv/bin/python`.

## What each agent prompt carries

- Give the repo path, tell the agent to read `AGENTS.md` first for the layout, and name the source locations. The paper source and its PDF take the repository directory's own name, `latex/<repo>.tex` with the appendix merged in and `<repo>.pdf` beside it. The package and the schema are where `AGENTS.md` says. Reach the database through plain `psql -c "..."` with no `-h` or `-d`.
- Keep the reviewed files and the database read-only, and launch no job. Never edit `latex/custom.bib`. Write reports, scripts, and disposable outputs only in the session scratchpad. Redirect caches there or disable them.
- Quote the reviewer's text for the cluster verbatim, then spell out each sub-assertion as its own fix to find.
- State that the assertions are valid by ruling, and ask the agent for fixes alone.
- Have the agent report where the paper addresses each sub-assertion's subject now, with line numbers and verbatim quotes, or report "nowhere".
- Have the agent type each fix as one of these:
  - (T) A text edit revises an existing site, and the agent gives the concrete wording.
  - (D) An analysis uses data the database already holds, or an existing exporter. The agent runs it, reports the numbers it yields, and names the paper site they change.
  - (R) A new run, measurement, or piece of code is needed. The agent names the run concretely, estimates its size from comparable timing the database holds, and says what it would settle.
  - (C) The claim must be narrowed or withdrawn, because no feasible fix supports it as written.
- Tell the agent to prefer the cheapest fix that answers the reviewer, and to compute any number the existing data supports. Where a fix's result could go either way, have the agent say what each outcome would mean for the claim. Never estimate a number the DB does not hold.
- Have the agent check whether experiments already queued or running will supply a fix.
- Mark the sharpest technical assertion in each cluster and tell the agent to nail its fix exactly, with the queries, numbers, and code paths behind it.
- Pass on the project's constraints on fixes from `AGENTS.md` and the memory index, among them protocol rules, page limits, exclusions, and past rulings. Where a past ruling conflicts with a fix, the agent reports the conflict and I decide.
- Tell the agent to load the `prose` skill, which governs its own writing.

## Synthesis

Sort the fixes by what they demand, not by the reviewer's order:

1. Text fixes revise an existing site. These are the edit list.
2. Analysis fixes use data that exists. List the numbers the agents computed and the site each changes.
3. Run fixes need a run, a measurement, or unwritten code. Give each one's cost and what it would settle. These are the gaps where the reviewer has force.
4. Some claims must be narrowed or withdrawn. Give the narrowed wording.

Within each group, rank by value per cost. End with a short ordered plan across the groups, and list the past rulings the fixes would overturn, so I can decide each one.

Before a fix reaches the edit list, find where the paper already covers its subject. Three cases follow, and none of them adds a second detailed statement of a claim.

- The paper states it, and the reviewer read it otherwise. Revise that site so it no longer invites that reading.
- The paper states it in a shape that fails the reviewer: asserted where it should be argued, imprecise, overstated against what the work measures, or sitting where the argument does not reach it. Revise the site that already carries it. This is the common case and it is still one detailed statement afterwards.
- The paper states it nowhere. Add it at the site of the claim it bears on.

Answer a demand for an acknowledgment with a measurement, an argument at the site of the claim, or a narrowed claim, never with a disclosure as the prose skill's Disclosures section defines it. An existing sentence that discloses belongs on the edit list as a cut.

Keep each detailed claim at one site, even when the reviewer asks for it elsewhere. Abstracts and conclusions may summarize claims developed elsewhere, as the prose skill allows. A fix that promotes material into the body names what it displaces when the body is at its page limit.

Report where the paper contradicts the code, since that is the finding that outranks everything else in the list.

Then stop. Edits to the paper come as a separate request. When they come, load the `prose` skill first, run `make check` after, and report what it flags. Never propose a Limitations caveat. Raise the concern here instead.
