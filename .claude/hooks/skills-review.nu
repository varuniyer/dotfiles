#!/usr/bin/env nu
# In this Git commit-msg hook, a model reviews the staged diff and the commit message against the code
# and prose skills, and a violation blocks the commit. The byte budget keeps the review prompt
# inside the model context window.

const diff_byte_budget = 100_000

def main [message_file: path] {
    if ("SKILLS_REVIEW_SKIP" in $env) {
        return
    }
    let diff = (^git diff --cached --no-color --no-ext-diff -- . ':!*.asc')
    if ($diff | is-empty) {
        return
    }
    let diff_bytes = (($diff | str stats).bytes)
    if $diff_bytes > $diff_byte_budget {
        print -e $"The skills review blocked the commit before sending a request: the staged diff holds ($diff_bytes) bytes, above the ($diff_byte_budget)-byte budget for the review prompt. Set SKILLS_REVIEW_SKIP to commit without review."
        exit 1
    }
    let system_prompt = $"You review a staged git commit against two rule sets, the code skill and the prose skill, given below. Judge only the lines the diff adds or changes and the commit message, and read the surrounding lines for context. A line that broke a rule before this commit is out of scope. The prose skill governs the commit message, comments, docstrings, documentation, user-facing strings, and every prose file. The code skill governs everything else. If nothing in scope breaks a rule, reply with the single word PASS. Otherwise, reply with FAIL on the first line, then one line per violation that names the file and line or the commit message, the rule it breaks, and the fix.\n\n(
        [code prose]
        | each {|skill|
            $"<($skill)-skill>\n(open --raw ($nu.home-dir | path join .claude skills $skill SKILL.md))\n</($skill)-skill>"
        }
        | str join "\n\n"
    )"
    let prompt = $"<commit-message>\n(open --raw $message_file | lines | where not ($it starts-with "#") | str join "\n")\n</commit-message>\n\n<staged-diff>\n($diff)\n</staged-diff>"
    let llm_review = ($prompt | ^llm -m claude -s $system_prompt | complete)
    let review = if ($llm_review.exit_code != 0) or (($llm_review.stdout | str trim) | is-empty) {
        print -e $"llm failed, so the review runs through Claude Code: ($llm_review.stderr | str trim)"
        (
            $prompt
                | ^claude -p --model (open ($nu.home-dir | path join .config io.datasette.llm extra-openai-models.yaml) | where model_id == claude | get model_name.0) --tools "" --setting-sources "" --strict-mcp-config
                    --output-format text --system-prompt $system_prompt
                | complete
        )
    } else {
        $llm_review
    }
    let verdict = ($review.stdout | str trim)
    if $review.exit_code != 0 or ($verdict | lines | first 1) != ['PASS'] {
        print -e $"The skills review blocked the commit:\n($verdict)\n($review.stderr)"
        exit 1
    }
}
