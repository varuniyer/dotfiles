#!/home/linuxbrew/.linuxbrew/bin/nu
# In this Git commit-msg hook, a model reviews the staged diff and the commit message against the code
# and prose skills, and a violation blocks the commit. The diff budget keeps a commit small enough
# for the model to review whole.

const diff_byte_budget = 50_000
const context_byte_budget = 400_000
const signature_exclusion = ':!*.asc'

def budgeted_blocks [tag: string, paths: list<string>, used_bytes: int] {
    mut blocks = []
    mut used = $used_bytes
    for path in $paths {
        let body = (^git show $":($path)" | complete | get stdout)
        let body_bytes = (($body | str stats).bytes)
        if ($used + $body_bytes) <= $context_byte_budget {
            $blocks = ($blocks | append $"<($tag) path=\"($path)\">\n($body)\n</($tag)>")
            $used = $used + $body_bytes
        }
    }
    {blocks: $blocks, used_bytes: $used}
}

def main [message_file: path] {
    let diff = (^git diff --cached --no-color --no-ext-diff -- . $signature_exclusion)
    if ($diff | is-empty) {
        return
    }
    let diff_bytes = (($diff | str stats).bytes)
    if $diff_bytes > $diff_byte_budget {
        print -e $"The skills review blocked the commit before sending a request: the staged diff holds ($diff_bytes) bytes, above the ($diff_byte_budget)-byte budget for one review. Split the commit into smaller ones."
        exit 1
    }
    let staged_paths = ($diff | lines | where {|line| $line | str starts-with "+++ b/"} | each {|line| $line | str substring 6..})
    let staged_files = (budgeted_blocks "staged-file" $staged_paths 0)
    let system_prompt = ([
        "You review a staged git commit against two rule sets, the code skill and the prose skill, given below. Judge only the lines the diff adds or changes and the commit message. A line that broke a rule before this commit is out of scope. The prose skill governs the commit message, comments, docstrings, documentation, user-facing strings, and every prose file. The code skill governs everything else."
        "The full text of each staged file, as it stands after the commit, follows the diff, up to a size budget. Look there for definitions and other uses of a name the diff touches before you flag a naming collision. Unchanged files that share names with the diff follow as related files. Use them to check that the change is consistent with its other uses. Check that every reference to a renamed or removed name is updated. Check that a rule stated once is not stated again elsewhere. The commit message's trailer lines that start with Co-Authored-By: or Claude-Session: are attribution the tooling adds, so skip them."
        "Report every violation in one pass, because the commit is retried after each fix and a later pass must find nothing new. Work through the rules of both skills one at a time, and for each rule check the commit message and every added or changed line. When the list is done, read the diff and the message once more from the top for any violation the list missed, and add it."
        "Every violation must quote the offending line and name the rule it breaks. Omit line width, wrapping, and any note that a rule holds or that you skipped a check."
        "If nothing in scope breaks a rule, reply with the single word PASS. Otherwise, reply with one line per violation that names the file and line or the commit message, the rule it breaks, and the fix, then end the reply with the line FAIL. Decide before you write: end with exactly one verdict line, PASS or FAIL, and put the verdict only on the final line."
    ] | str join "\n\n") + "\n\n" + (
        [code prose]
        | each {|skill|
            $"<($skill)-skill>\n(open --raw ($nu.home-dir | path join .claude skills $skill SKILL.md))\n</($skill)-skill>"
        }
        | str join "\n\n"
    )
    let prompt = $"<commit-message>\n(open --raw $message_file | lines | where not ($it starts-with "#") | str join "\n")\n</commit-message>\n\n<staged-diff>\n($diff)\n</staged-diff>\n\n<staged-files>\n(($staged_files.blocks | str join "\n\n"))\n</staged-files>\n\n<related-files>\n((
        budgeted_blocks "related-file" (
            $diff
                | lines
                | where {|line| ($line | str starts-with "+" ) or ($line | str starts-with "-")}
                | where {|line| not (($line | str starts-with "+++") or ($line | str starts-with "---"))}
                | each {|line| $line | parse --regex '(?P<token>[A-Za-z_][A-Za-z0-9_.-]{5,})' | get token}
                | flatten
                | uniq
                | first 400
                | each {|token| ^git grep --cached -I -l -w -F -e $token -- . $signature_exclusion | complete | get stdout | lines}
                | where {|files| ($files | length) <= 8}
                | flatten
                | where {|file| not ($file in $staged_paths)}
                | uniq --count
                | sort-by count --reverse
                | get value
        ) $staged_files.used_bytes
    ).blocks | str join "\n\n")\n</related-files>"
    let llm_review = ($prompt | ^llm -m claude -s $system_prompt | complete)
    let review = if ($llm_review.exit_code != 0) or (($llm_review.stdout | str trim) | is-empty) {
        print -e $"llm failed, so the review runs through Claude Code: ($llm_review.stderr | str trim)"
        # Auto memory loads even with no setting sources, and the reviewer then judges the diff
        # against this repository's notes.
        with-env {CLAUDE_CODE_DISABLE_AUTO_MEMORY: "1"} {
            (
                $prompt
                    | ^claude -p --model (open ($nu.home-dir | path join .config io.datasette.llm extra-openai-models.yaml) | where model_id == claude | get model_name.0) --tools "" --setting-sources "" --strict-mcp-config
                        --output-format text --system-prompt $system_prompt
                    | complete
            )
        }
    } else {
        $llm_review
    }
    let verdict = ($review.stdout | str trim)
    let verdict_lines = ($verdict | lines | each { str trim } | where { $in in ['PASS', 'FAIL'] })
    if $review.exit_code != 0 or ($verdict_lines | is-empty) or ($verdict_lines | last) != 'PASS' {
        print -e $"The skills review blocked the commit:\n($verdict)\n($review.stderr)"
        exit 1
    }
}
