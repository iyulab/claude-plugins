#!/bin/sh
# What earlier sessions in this folder did after the handoff was written (resume step 2).
#
# Usage:  sh last-session.sh <root>
#         <root> is the continuity root the caller already resolved (continuity-docs.md section 1).
# Output: at most 3,000 bytes. For each earlier session (the 2 newest) with something after the
#         handoff: the user's requests, the end of the last reply, how many tool calls ran, and whether
#         it stopped mid-turn. One line when the handoff covers everything.
# Exit:   0. What cannot be read is said so on its line.
#
# A handoff is written by the session that ends well. One that crashed, hit a limit, was closed, or
# went on after its handoff leaves its last part only in Claude Code's own transcript, so this reads
# that. It reads only the user's messages and the replies: tool output, which may hold anything a
# command printed, is counted and never shown. The transcript format is undocumented, so a record it
# does not recognize is skipped and a folder it cannot find is reported, not guessed.
#
# RESUME_SESSION_ID and RESUME_TRANSCRIPTS, when set, replace this session's id and the transcript
# folder; the fixture suite uses them.

set -u
LC_ALL=C
export LC_ALL

limit=3000
sessions=2

say() { printf 'last session: %s\n' "$1"; exit 0; }

root=${1:-}
[ -n "$root" ] && [ -d "$root" ] || say "continuity root not readable: ${root:-<none given>}"
here=$(pwd)
self=${RESUME_SESSION_ID:-${CLAUDE_CODE_SESSION_ID:-}}
base=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects

# --- 1. The transcript folder: the one holding this session, else the one named after this folder ---
dir=${RESUME_TRANSCRIPTS:-}
if [ -z "$dir" ] && [ -n "$self" ]; then
    for f in "$base"/*/"$self.jsonl"; do
        [ -f "$f" ] && dir=${f%/*} && break
    done
fi
if [ -z "$dir" ]; then
    # Claude Code names the folder after the Windows path, which Git Bash gives with -W.
    path=$(pwd -W 2>/dev/null || pwd)
    dir=$base/$(printf '%s' "$path" | sed 's/[^A-Za-z0-9]/-/g')
fi
[ -d "$dir" ] || say "no transcript folder for this directory - only the documents and git show what happened"

# --- 2. When the handoff was last written, in UTC ------------------------------------------------
cd "$root" 2>/dev/null || say "continuity root not readable: $root"
since=
if [ -f HANDOFF.md ]; then
    if [ -z "$(git --no-optional-locks status --porcelain --ignored -- HANDOFF.md 2>/dev/null)" ]; then
        since=$(TZ=UTC git log -1 --date=format-local:%Y-%m-%dT%H:%M:%SZ --format=%cd -- HANDOFF.md 2>/dev/null)
    fi
    # Edited since its commit, ignored, or outside git: the file's own time.
    [ -n "$since" ] || since=$(date -u -r HANDOFF.md +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)
fi
cd "$here" || exit 0

# --- 3. The earlier sessions, newest first --------------------------------------------------------
list=$(ls -t "$dir" 2>/dev/null | grep '\.jsonl$')
if [ -n "$self" ]; then
    list=$(printf '%s\n' "$list" | grep -v "^$self\.jsonl$")
else
    list=$(printf '%s\n' "$list" | sed 1d) # the newest is this session
fi
list=$(printf '%s\n' "$list" | sed -n "1,${sessions}p")
[ -n "$list" ] || say 'no earlier session in this folder'

report() {
    printf '%s\n' "$list" | while IFS= read -r name; do
        live=
        [ -n "$(find "$dir/$name" -mmin -5 2>/dev/null)" ] && live=1
        awk -v since="$since" -v live="$live" -v file="$dir/$name" -v id="$(printf %.8s "$name")" '
            function cont(c) { return c >= "\200" && c <= "\277" }
            # The first / last n bytes of s, moved to a character boundary.
            function head(s, n) {
                if (length(s) <= n) return s
                while (n > 0 && cont(substr(s, n + 1, 1))) n--
                return substr(s, 1, n) "..."
            }
            function tail(s, n,    p) {
                if (length(s) <= n) return s
                p = length(s) - n + 1
                while (p <= length(s) && cont(substr(s, p, 1))) p++
                return "..." substr(s, p)
            }
            # The JSON string that starts at the beginning of s (after its opening quote), unescaped to
            # one line. A quote inside a JSON string is always escaped, so none can end it early.
            function str(s,    v) {
                match(s, /^([^"\\]|\\.)*/)
                v = substr(s, 1, RLENGTH)
                gsub(/\\\\/, "\001", v); gsub(/\\[nrt]/, " ", v); gsub(/\\"/, "\"", v); gsub(/\\\//, "/", v)
                gsub(/\001/, "\\", v); gsub(/[ \t]+/, " ", v); sub(/^ /, "", v); sub(/ $/, "", v)
                return v
            }
            function after(s, key,    p) { p = index(s, key); return p ? substr(s, p + length(key)) : "" }
            index($0, "\"isSidechain\":true") { next }
            index($0, "\"type\":\"user\"") && index($0, "\"role\":\"user\"") {
                t = str(after($0, "\"timestamp\":\""))
                if (t == "" || index($0, "\"isMeta\":true")) next
                if (index($0, "\"isCompactSummary\":true")) { if (t > since) summary = NR; next }
                if (index($0, "\"type\":\"tool_result\"")) { if (t > since) open = 1; last = t; next }
                body = after($0, "\"content\":\"")
                if (body == "") body = after($0, "\"type\":\"text\",\"text\":\"")
                body = str(body)
                if (body == "") next
                if (index(body, "[Request interrupted") == 1) { if (t > since) { open = 1; last = t }; next }
                if (match(body, /<command-name>[^<]*/)) {
                    v = substr(body, RSTART + 14, RLENGTH - 14)
                    if (match(body, /<command-args>[^<]*/)) v = v " " substr(body, RSTART + 14, RLENGTH - 14)
                    body = v
                } else if (index(body, "<local-command-") == 1 || index(body, "<task-notification>") == 1) next
                if (t > since) { ask[++asks] = head(body, 240); at[asks] = t; open = 1 } else before = head(body, 160)
                last = t
                next
            }
            index($0, "\"type\":\"assistant\"") && index($0, "\"role\":\"assistant\"") {
                t = str(after($0, "\"timestamp\":\""))
                if (t == "") next
                last = t
                if (t <= since) next
                if (index($0, "\"content\":[{\"type\":\"tool_use\"")) { calls++; open = 1 }
                else if ((body = after($0, "\"content\":[{\"type\":\"text\",\"text\":\"")) != "") {
                    reply = str(body)
                    open = index($0, "\"stop_reason\":\"end_turn\"") && !index($0, "\"isApiErrorMessage\":true") ? 0 : 1
                }
            }
            END {
                # Closing a handoff takes a few calls after its commit; a reply then ends the session.
                if (!asks && !open && calls <= 5) exit
                printf "session %s, last active %sZ: %d request(s), %d tool call(s) after the handoff%s%s\n", id, substr(last, 1, 16), asks, calls,
                    (open ? (live ? "" : " - STOPPED MID-TURN") : ""), (live ? " - written to in the last 5 minutes, may still be running" : "")
                if (before != "" && calls) print "  in hand at the handoff: " before
                for (i = (asks > 5 ? asks - 4 : 1); i <= asks; i++) print "  asked " substr(at[i], 6, 5) " " substr(at[i], 12, 5) "Z: " ask[i]
                if (reply != "") print "  last reply: " (length(reply) > 760 ? head(reply, 260) " " tail(reply, 480) : reply)
                if (summary) print "  a summary of the whole session is at line " summary " of its transcript"
                print "  transcript: " file
            }' "$dir/$name"
    done
}

out=$(report)
[ -n "$out" ] || say "nothing after the handoff (${since:-no HANDOFF.md}) - it covers the earlier sessions"
{
    printf 'after the handoff (%s), from the transcripts:\n' "${since:-no HANDOFF.md}"
    printf '%s\n' "$out"
} | awk -v limit="$limit" '
    full { next }
    used + length($0) + 1 > limit - 80 { full = 1; print "... cut at " limit " bytes; read the transcript named above for the rest"; next }
    { used += length($0) + 1; print }
'
exit 0
