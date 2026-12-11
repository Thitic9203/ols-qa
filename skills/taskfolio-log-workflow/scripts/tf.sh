#!/bin/bash
# Run a JS file inside the open Taskfolio tab in Google Chrome (macOS) and print the result.
# usage: tf.sh <file.js> [tab-url-substring]   (default substring: "taskfolio")
# Escape non-ASCII as \uXXXX inside the JS file.
# Chrome must allow it: View > Developer > Allow JavaScript from Apple Events.
# Optional: TF_CMUX=1 also tries a cmux browser surface whose title or URL has the substring
# when no Chrome tab matches (off by default; needs the cmux CLI).
[ -f "$1" ] || { echo "usage: tf.sh <file.js> [tab-url-substring]"; exit 2; }
MATCH="${2:-taskfolio}"
r=$(osascript -l JavaScript -e "
const app=Application('Google Chrome');
const js=$(python3 -c 'import json,sys;print(json.dumps(open(sys.argv[1]).read()))' "$1");
const m=$(python3 -c 'import json,sys;print(json.dumps(sys.argv[1]))' "$MATCH");
let r='NO TASKFOLIO TAB';
app.windows().forEach(w=>w.tabs().forEach(t=>{if(t.url().includes(m))r=t.execute({javascript:js});}));
r" 2>&1); rc=$?
if [ "$r" = "NO TASKFOLIO TAB" ] && [ "${TF_CMUX:-0}" = "1" ] && command -v cmux >/dev/null 2>&1; then
  s=$(cmux tree 2>/dev/null | grep '\[browser\]' | grep -iF -- "$MATCH" | grep -o 'surface:[0-9]*' | head -1)
  if [ -n "$s" ]; then
    r=$(cmux browser --surface "$s" eval "$(cat "$1")" 2>&1); rc=$?
    [ "$rc" -eq 0 ] || r="NO TASKFOLIO TAB (cmux $s: $r)"
  fi
fi
printf '%s\n' "$r"
exit $rc
