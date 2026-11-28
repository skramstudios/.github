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

# vhs cannot wait on text once the output has scrolled, so each step sleeps for its known
# length; a hidden line after it records the command's exit status for demo.sh to check.
# Another agent's build holds the lane first.
Hide
Type "cd ~/dev/site && set -o pipefail && clear" Enter
Type "SKRAM_ACTOR=cursor skram run site build --json > /dev/null; echo $? > @ROOT@/build.rc; export SKRAM_ACTOR=claude-code; clear" Enter
Sleep 1s
Show

Type `skram-vault lore search "quick tunnel"` Enter
Sleep 3s
Hide
Type "echo $? > @ROOT@/lore.rc && clear" Enter
Sleep 500ms
Show

Type "skram run site deploy -f" Enter
Sleep 15s
Hide
Type "echo $? > @ROOT@/deploy.rc && clear" Enter
Sleep 500ms
Show

Type "skram-tunnel @PAGE@" Enter
Sleep 14s
Hide
Type "echo $? > @ROOT@/tunnel.rc && clear" Enter
Sleep 500ms
Show

# The banner scrolls its top off a 33-row screen; status carries the share URL and the QR whole.
Type "skram-tunnel status --json | jq -r '.share_url, .qr'" Enter
Sleep 5s
Hide
Type "echo $? > @ROOT@/qr.rc && clear" Enter
Sleep 500ms
Show

Type `skram-chat note "review link is up, code in the banner"` Enter
Sleep 3s
Hide
Type "echo $? > @ROOT@/note.rc" Enter
Sleep 500ms
Show
