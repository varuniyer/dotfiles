#!/home/linuxbrew/.linuxbrew/bin/nu
# This Git post-checkout and post-merge hook links each tracked skill into the Codex and agents skill directories.

def main [...rest] {
    for skill in (^git -C $nu.home-dir ls-files '.claude/skills/*/SKILL.md' | lines | path dirname) {
        for target in [.codex/skills .agents/skills] {
            let dir = ($nu.home-dir | path join $target)
            mkdir $dir
            let link = ($dir | path join ($skill | path basename))
            if not ($link | path exists) {
                ^ln -s ($nu.home-dir | path join $skill) $link
            }
        }
    }
}
