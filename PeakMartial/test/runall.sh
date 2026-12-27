# all suites at once, 8 at a time, 100 s each at most
cd /c/Users/tyren/LOTM-export/PeakMartial; D=/tmp/pm77; mkdir -p $D; rm -f $D/*.txt
one(){ a="$*"; T=$SECONDS; timeout 100 lune run test/$1.luau ${@:2} </dev/null >"$D/$a.txt" 2>&1; x=$?; grep -q "^FAIL\|FAIL$\|^OPEN [1-9]" "$D/$a.txt" && x=FAIL; echo "$a exit $x $((SECONDS-T))s | $(grep -v '^$' "$D/$a.txt" | tail -1 | cut -c1-150)"; }
export -f one; export D
printf '%s\n' "dead_check" "cast" "will_test 1" "will_test 4" "will_test 9" "music_check" "root_check" "past" "threads" "oath_check" "came_check" "spine" "ends_test" "parents" "quotes" "arrive_before" "saga_slots" "thin" "story_check" "return_check" "days_test" "arcs" "guard_check" "vow_check" "kin" "same_result" "intro" "called" "old_names" "sides" "fork" "wants" "map_check" | xargs -P 12 -I{} bash -c 'one {}'
