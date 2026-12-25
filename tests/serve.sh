#!/usr/bin/env bash
# serve.sh -- `hadara serve` against clients that misbehave
#
# Usage: tests/serve.sh [binary] [port]
#
# A server that a client can end, hold up for good or fill up fails here, and so
# does one that puts a client's text into its JSON as it came.
set -u
BIN="${1:-build/hadara}"
PORT="${2:-18391}"
URL="http://127.0.0.1:$PORT/stats"

"$BIN" serve "$PORT" > /dev/null 2>&1 &
SERVER=$!
trap 'kill "$SERVER" 2> /dev/null' EXIT

fail() { echo "FAIL: $1"; exit 1; }

# Up?
up=0
for _ in $(seq 1 50); do
    if curl -sf --max-time 2 "$URL" > /dev/null 2>&1; then up=1; break; fi
    sleep 0.1
done
[ "$up" -eq 1 ] || fail "the server does not answer on port $PORT"
# Another program on this port answers in its place.
kill -0 "$SERVER" 2> /dev/null || fail "the server did not start; is port $PORT in use?"

# search <text> <the body expected> -- one search. The text goes out as it stands:
# in a URL, curl would refuse a control character.
search() {
    local got
    got=$(curl -s --max-time 10 --request-target "/search?q=$1" "$URL")
    [ "$got" = "$2" ] || fail "a search for '$1' answers '$got', not '$2'"
}
search 'Maya' '{"query":"Maya","results":[{"id":10,"name":"Maya"}]}'
search 'a"b' '{"query":"a\"b","results":[]}'
search 'a\b' '{"query":"a\\b","results":[]}'
search $'a\tb\001c' '{"query":"a\tb\u0001c","results":[]}'
echo "ok: a client's text is escaped in the answer to its search"

# A client that leaves before its answer. The first connection says nothing and
# keeps the server waiting; the second asks and leaves meanwhile, so the server
# answers a client that has gone.
exec 3<> "/dev/tcp/127.0.0.1/$PORT"
exec 4<> "/dev/tcp/127.0.0.1/$PORT"
printf 'GET /list HTTP/1.1\r\n\r\n' >&4
exec 4>&-
sleep 0.2
exec 3>&-
curl -sf --max-time 10 "$URL" > /dev/null || fail "no answer after a client left before its own"
kill -0 "$SERVER" 2> /dev/null || fail "the server ended"
echo "ok: a client that leaves early does not end the server"

# A client that connects and says nothing.
exec 3<> "/dev/tcp/127.0.0.1/$PORT"
curl -sf --max-time 20 "$URL" > /dev/null || fail "a silent client keeps every other one waiting"
exec 3>&-
echo "ok: a silent client does not hold the server for good"

# Many requests: the server gives back what each one took. A server that keeps it
# grows by more than 10 MB here; 4 MB leaves room for a huge page.
rss() { awk '/^VmRSS/ { print $2 }' "/proc/$SERVER/status"; }
ask_years() { curl -sf --fail-early --max-time 10 "http://127.0.0.1:$PORT/at?year=[1-$1]" > /dev/null || fail "no answer"; }
ask_years 50
before=$(rss)
ask_years 2000
grown=$(($(rss) - before))
[ "$grown" -lt 4096 ] || fail "2000 requests left $grown KB behind"
echo "ok: 2000 requests leave $grown KB behind"
