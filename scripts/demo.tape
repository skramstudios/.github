# The org page's recording; run scripts/demo.sh, which fills in the @…@ values (a new port every run).
Output .demo-frames/

Set Shell bash
Set FontSize 15
Set Width 1040
Set Height 660
Set Padding 14
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms
Set Framerate 20

# Each prompt appends its exit to $RC_DIR/rcs for demo.sh; vhs cannot wait on scrolled-off text, so steps sleep.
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
