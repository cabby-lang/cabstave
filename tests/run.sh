#!/bin/sh
# CabStave's tests: its parts (tests/parts.cby: notes, keys, tunes read
# from text, every lesson's exercises, marking), and its window run by a
# script with no screen, "hearing" a guitar played along (tests/played.cby
# makes it: CABBY_SOUND_IN) and no sound played (CABBY_SOUND=none):
#
#   played right: most notes marked right, its best kept; played with some
#   wrong notes: those marked wrong; some late: those marked late. Then a
#   picture of each page (and on a phone), if asked for.
#
#   tests/run.sh ./cabstave [where-to-put-the-pictures]
set -eu
EXE=${1:-./cabstave}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; echo "--- what it printed"; cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
export CABBY_LOOK="$HERE/look" CABBY_SOUND=none CABSTAVE_TELL=1 LANG=C.UTF-8
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
mkdir -p "$HOME"

# its parts
cabby "$HERE/parts.cby" >"$WORK/out" 2>&1 || fail "the parts ran"
has "read: true F#4 66 54 1" "F#4 read: its key, how it sounds, its place on the staff"
has "middle C: -2 60" "middle C: a line below the staff"
has "keys: 1 -1 1 -1 -2" "keys' sharps and flats"
has "tune: 1 3 4 9 9.0 D5:q G4:e A4:e B4:e C5:e D5:q G4:q G4:q A4:h." "a tune read from text, and written again"
has "exercises bad: 0" "every lesson's exercises: whole bars, lengths that can be written"
has "same seed: true" "the same seed: the same exercise"
has "marks: 1 1 3 4 5 score 50 stars 0" "marking: right, right, late, wrong, missed"
ok "its parts: notes, keys, tunes, exercises, marking"

# (real time passing, for what's heard, and the script's clock, for its
# timers: a fiftieth of a second at a time)
play=""
i=0
while [ $i -lt 1000 ]; do play="$play pause 20; wait 20;"; i=$((i+1)); done
LESSON=21 SEED=5 TEMPO=120
run() {
	cabby "$HERE/played.cby" $LESSON $SEED $TEMPO "$WORK/played.wav" $1 > /dev/null || fail "the playing made"
	CABBY_SOUND_IN="$WORK/played.wav" CABSTAVE_LESSON=$LESSON CABSTAVE_SEED=$SEED CABSTAVE_TEMPO=$TEMPO \
		CABBY_GUI_SCRIPT="wait 200; key space; $play $2 close" timeout 300 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
}
score() { sed -n 's/^score \([0-9]*\).*/\1/p' "$WORK/out" | tail -1; }
count() { sed -n "s/^score.* $1 \([0-9]*\).*/\1/p" "$WORK/out" | tail -1; }

run "" "$(shot played)"
has "started 120" "Space: started, at 120"
[ "$(score)" -ge 80 ] || fail "played right: 80 or more (it was $(score))"
grep -rq "best-steps-and-thirds" "$XDG_CONFIG_HOME" || fail "its best kept"
ok "played right: $(score)%, its best kept"

run wrong ""
[ "$(count wrong)" -ge 5 ] || fail "every fourth note wrong: 5 or more marked wrong (it was $(count wrong))"
ok "some wrong notes: $(count wrong) marked wrong"

run late ""
[ "$(count off)" -ge 6 ] || fail "every third note late: 6 or more marked early or late (it was $(count off))"
ok "some late notes: $(count off) marked late"

# pictures of its pages: the lessons, a tune's music, and on a phone
if [ -n "$SHOTS" ]; then
	CABBY_GUI_SCRIPT="wait 100; $(shot lessons) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the lessons' page"
	CABSTAVE_LESSON=37 CABBY_GUI_SCRIPT="wait 100; $(shot minuet) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "a tune's page"
	CABSTAVE_PHONE=1 CABSTAVE_LESSON=37 CABBY_GUI_SCRIPT="wait 100; $(shot phone) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "on a phone"
	ok "pictures of its pages"
fi
echo "all passed"
