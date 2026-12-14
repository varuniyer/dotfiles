#!/usr/bin/env nu
# In this Git commit-msg hook, a model reviews the staged diff and the commit message against the code
# and prose skills, and a violation blocks the commit.

def main [message_file: path] {
    let diff = (^git diff --cached --no-color --no-ext-diff -- . ':!*.asc')
    if ($diff | is-empty) {
        return
    }
    let verdict = (
        ^pi -p --no-tools --no-skills --no-session --no-context-files --no-extensions --no-mcp
            --thinking low --model radius/kimi-k3.1-pro
            --system-prompt $"You review a staged git commit against two rule sets, the code skill and the prose skill, given below. Judge only the lines the diff adds or changes and the commit message, and read the surrounding lines for context. A line that broke a rule before this commit is out of scope. The prose skill governs the commit message, comments, docstrings, documentation, user-facing strings, and every prose file. The code skill governs everything else. If nothing in scope breaks a rule, reply with the single word PASS. Otherwise, reply with FAIL on the first line, then one line per violation that names the file and line or the commit message, the rule it breaks, and the fix.\n\n(
                [code prose]
                | each {|skill|
                    $"<($skill)-skill>\n(open --raw ($nu.home-dir | path join .claude skills $skill SKILL.md))\n</($skill)-skill>"
                }
                | str join "\n\n"
            )"
            $"<commit-message>\n(open --raw $message_file | lines | where not ($it starts-with "#") | str join "\n")\n</commit-message>\n\n<staged-diff>\n($diff)\n</staged-diff>"
        | str trim
    )
    if ($verdict | lines | first) != "PASS" {
        print -e $"The skills review blocked the commit:\n($verdict)"
        exit 1
    }
}
