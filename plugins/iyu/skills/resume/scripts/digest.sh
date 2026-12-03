#!/bin/sh
# A short, read-only digest of a continuity root for the start of a session (resume step 2).
#
# Usage:  sh digest.sh <root>
#         <root> is the continuity root the caller already resolved (continuity-docs.md section 1).
# Output: at most 3,000 bytes: git state, commits since the handoff was last committed, the size of
#         each continuity doc against its budget, the handoff's Updated and Backlog source lines,
#         the age of ## Waiting on you, and the ## Watching entries whose Next check date has come,
#         with the Check each one names.
# Exit:   0. What cannot be read is said so on its line.
#
# It only reads. It runs none of the commands the documents name: a Check is printed for the
# session to run itself, under its own permissions.
#
# RESUME_DIGEST_TODAY (YYYY-MM-DD), when set, replaces today's date; the fixture suite uses it.

set -u
LC_ALL=C
export LC_ALL

limit=3000

root=${1:-}
if [ -z "$root" ] || [ ! -d "$root" ] || ! cd "$root" 2>/dev/null; then
    printf 'digest: continuity root not readable: %s\n' "${root:-<none given>}"
    exit 0
fi
today=${RESUME_DIGEST_TODAY:-$(date +%Y-%m-%d 2>/dev/null)}

git_part() {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo 'git: not a repository (or git unavailable)'
        return
    fi
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    changed=$(git --no-optional-locks status --porcelain 2>/dev/null)
    count=0
    [ -n "$changed" ] && count=$(printf '%s\n' "$changed" | awk 'END { print NR }')
    sync=$(git rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null |
        awk '{ printf "behind %d, ahead %d (as of the last fetch)", $1, $2 }')
    printf 'git: %s · %s changed path(s) · %s\n' "${branch:-?}" "$count" "${sync:-no upstream}"
    [ "$count" -gt 0 ] && printf '%s\n' "$changed" | awk 'NR <= 5 { print "  " $0 } NR == 6 { print "  ..." }'
    [ -f HANDOFF.md ] || return 0
    last=$(git log -1 --format='%h %cs' -- HANDOFF.md 2>/dev/null)
    if [ -z "$last" ]; then
        echo 'since the handoff: HANDOFF.md has never been committed'
        return
    fi
    since=$(git rev-list --count "${last%% *}..HEAD" 2>/dev/null)
    printf 'since the handoff was last committed (%s): %s commit(s)\n' "$last" "${since:-?}"
    git log -6 --format='  %h %s' "${last%% *}..HEAD" 2>/dev/null |
        awk "$utf8"' { print head($0, 100) }'
}

# head(s, n): the first n characters of a UTF-8 string read as bytes.
utf8='function head(s, n,    i, c, k) {
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c < "\200" || c > "\277") { if (k == n) return substr(s, 1, i - 1) "..."; k++ }
    }
    return s
}
function clen(s,    t) { t = s; return length(s) - gsub(/[\200-\277]/, "", t) }'

docs_part() {
    line='docs:'
    for d in HANDOFF:20000 ROADMAP:60000 STRANDS:12000; do
        f=${d%%:*}.md
        if [ -r "$f" ]; then
            n=$(awk "$utf8"' { sub(/\r$/, ""); n += clen($0) + 1 } END { print n + 0 }' "$f")
            over=
            [ "$n" -gt "${d##*:}" ] && over=' OVER'
            line="$line $f $n/${d##*:} chars$over ·"
        else
            line="$line $f none ·"
        fi
    done
    printf '%s\n' "${line% ·}"
}

handoff_part() {
    if [ ! -r HANDOFF.md ]; then
        echo 'handoff: none'
        return
    fi
    roadmap=no
    [ -f ROADMAP.md ] && roadmap=yes
    awk -v today="$today" -v roadmap="$roadmap" "$utf8"'
    # Days since a fixed origin, for a civil date.
    function days(y, m, d) {
        if (m <= 2) { y--; m += 12 }
        return 365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * (m - 3) + 2) / 5) + d
    }
    function num(s) { return s + 0 }
    # The first date in s as a day number: YYYY-MM-DD, or MM-DD taken as the occurrence nearest today.
    function date_of(s,    v, t, best, y, c) {
        if (match(s, /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) {
            v = substr(s, RSTART, 10)
            return days(num(substr(v, 1, 4)), num(substr(v, 6, 2)), num(substr(v, 9, 2)))
        }
        if (match(s, /(^|[^0-9-])(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])($|[^0-9-])/)) {
            v = substr(s, RSTART, RLENGTH); sub(/^[^0-9]/, "", v)
            for (y = ty - 1; y <= ty + 1; y++) {
                c = days(y, num(substr(v, 1, 2)), num(substr(v, 4, 2)))
                if (best == "" || (c - now) * (c - now) < (best - now) * (best - now)) best = c
            }
            return best
        }
        return ""
    }
    # The value of a "Label:" field on this line, up to the next field separator.
    function field(s, label,    p, v) {
        p = index(s, "**" label "**:")
        if (p) v = substr(s, p + length(label) + 5)
        else if ((p = index(s, label ":")) && (p == 1 || substr(s, p - 2, 2) == "- " || substr(s, p - 1, 1) == "*")) v = substr(s, p + length(label) + 1)
        else return ""
        sub(/ · \*\*[A-Z].*$/, "", v); sub(/^[ \t*]+/, "", v)
        return v
    }
    function end_watch(    d) {
        if (!w) return
        watching++
        d = date_of(next_check)
        if (d == "") undated++
        else if (d <= now) { due++; due_line[due] = "  " head(title, 80) " (next check " head(next_check, 20) ")\n    check: " head(check == "" ? "none written" : check, 140) }
        else if (soonest == "" || d < soonest) { soonest = d; soonest_text = head(next_check, 20) }
        w = 0
    }
    function end_wait() {
        if (!e) return
        waiting++
        if (registered != "") { if (oldest == "" || registered < oldest) { oldest = registered }; if (now - date_of(registered) > 14) stale++ }
        e = 0
    }
    BEGIN { ty = num(substr(today, 1, 4)); now = days(ty, num(substr(today, 6, 2)), num(substr(today, 9, 2))) }
    {
        sub(/\r$/, "")
        if (NR == 1) sub(/^\xEF\xBB\xBF/, "")
    }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    /^##[ \t]/ {
        end_watch(); end_wait(); h = tolower($0); sec = ""
        if (h ~ /(^##[ \t]+|[ (])waiting on you([ )]|$)/) sec = "wait"
        else if (h ~ /(^##[ \t]+|[ (])watching([ )]|$)/) sec = "watch"
        top = 0
        next
    }
    NR == 1 { top = 1 }
    top && /^(>[ \t]*)?(\*\*)?Updated(\*\*)?[ \t]*:/ { updated = $0 }
    top && /^[ \t>]*(\*\*)?Backlog source(\*\*)?[ \t]*:/ { source = $0 }
    /^###[ \t]/ {
        end_watch(); end_wait()
        if (sec == "watch") { w = 1; title = substr($0, 5); check = ""; next_check = "" }
        else if (sec == "wait") { e = 1; registered = "" }
        next
    }
    sec == "watch" && w {
        if ((v = field($0, "Check")) != "") check = v
        if ((v = field($0, "Next check")) != "") next_check = v
    }
    sec == "wait" && e && registered == "" {
        if ((v = field($0, "Registered")) != "" && match(v, /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) registered = substr(v, 1, 10)
    }
    END {
        end_watch(); end_wait()
        if (updated != "") print "updated: " head(updated, 160)
        if (source != "" && roadmap == "no") print "declared " head(source, 200)
        printf "waiting on you: %d entr%s", waiting, (waiting == 1 ? "y" : "ies")
        if (oldest != "") printf " · oldest registered %s · %d older than 14 days", oldest, stale
        print ""
        printf "watching: %d entr%s · %d due", watching, (watching == 1 ? "y" : "ies"), due
        if (undated) printf " · %d wait on an event, not a date", undated
        if (soonest_text != "") printf " · next dated check %s", soonest_text
        print ""
        for (i = 1; i <= due; i++) print due_line[i]
    }' HANDOFF.md
}

{
    printf 'resume digest · %s\n' "$today"
    docs_part
    handoff_part
    git_part
} | awk -v limit="$limit" '
    # Whole lines only, so a multi-byte character is never cut.
    full { next }
    used + length($0) + 1 > limit - 80 { full = 1; print "... digest cut at " limit " bytes; read the documents for the rest"; next }
    { used += length($0) + 1; print }
'
exit 0
