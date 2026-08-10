# claude-code-statusline

Custom status line for [Claude Code](https://claude.com/claude-code).

- Line 1: current directory, git repo/branch
- Line 2: model, context usage %, session cost, 5h rate-limit usage %

Uses only native terminal ANSI colors (no 256-color/truecolor, no icons).

## Usage

Standalone:

```bash
nix run github:shashinh/claude-code-statusline
```

As a flake input, add the `claude-statusline` package to `environment.systemPackages`
(or `home.packages`), then point Claude Code's `~/.claude/settings.json` at it:

```json
{
  "statusLine": {
    "type": "command",
    "command": "claude-statusline"
  }
}
```

## Requirements

`jq` and `git` (wrapped automatically as runtime deps by the flake package).
