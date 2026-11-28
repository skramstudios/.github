# The org page's recording. scripts/demo.sh builds the sandbox, fills in the @…@ values
# (a different page port every run) and encodes the frames; run that.
Output .demo-frames/

Set Shell bash
Set FontSize 15
Set Width 1040
Set Height 660
Set Padding 14
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms
Set Framerate 20

# Hidden: pipefail, and each prompt appends the last command's exit code to $RC_DIR/rcs, so
# demo.sh can fail on any step that exited non-zero or outlasted its Sleep. vhs cannot wait
# on text once the output has scrolled, so those steps sleep for their known length.
Hide
Type `set -o pipefail; PROMPT_COMMAND='echo $? >> "$RC_DIR/rcs"'` Enter
Type "cd ~/dev/site && clear" Enter
# Another agent's build holds the lane first.
Type "SKRAM_ACTOR=cursor skram run site build --json > /dev/null" Enter
Type "export SKRAM_ACTOR=claude-code && clear" Enter
Sleep 1s
Show

Type `skram-vault lore search "quick tunnel"` Enter
Sleep 2s
Hide
Type "clear" Enter
Sleep 300ms
Show

# The other agent's build is running; the deploy below queues behind it.
Type "skram status" Enter
Sleep 2500ms
Type "skram run site deploy -f" Enter
Wait+Screen@60s /(?m)^up\s*$/
Sleep 2s
Hide
Type "clear" Enter
Sleep 300ms
Show

Type "skram-tunnel @PAGE@" Enter
Sleep 14s
Hide
Type "clear" Enter
Sleep 300ms
Show

# The banner scrolls its top off a 33-row screen; status carries the share URL and the QR whole.
Type "skram-tunnel status --json | jq -r '.share_url, .qr'" Enter
Sleep 5s
Hide
Type "clear" Enter
Sleep 300ms
Show

Type `skram-chat note "review link is up, code in the banner"` Enter
Sleep 3s
