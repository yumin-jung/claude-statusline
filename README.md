# claude-statusline

One-line status line for [Claude Code](https://claude.com/claude-code):

```
Opus 5.5 high  @account  repo (branch)  ctx 42%  $1.23  5h 12%  7d 30% 3d4h
```

model · effort · signed-in account · directory (git branch) · context used · session cost · 5-hour / 7-day usage limits · time until the 7-day reset.

## Install

Needs `jq`.

```sh
git clone git@github.com:yumin-jung/claude-statusline.git ~/claude-statusline
ln -s ~/claude-statusline/statusline.sh ~/.claude/statusline.sh
```

`~/.claude/settings.json`:

```json
"statusLine": { "type": "command", "command": "bash ~/.claude/statusline.sh" }
```
