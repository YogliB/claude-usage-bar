# claude-usage-bar

A macOS menu bar app. It shows how much of the Claude Code monthly spend limit you used. It runs `claude -p /usage` every 5 minutes. Click it to see the amount spent and the reset date.

![Claude usage bar](screenshot.png)

You need macOS 13 or later and the `claude` command line tool, logged in. It runs on Apple silicon and Intel Macs.

## Install

```bash
brew tap YogliB/claude-usage-bar https://github.com/YogliB/claude-usage-bar
brew install --cask claude-usage-bar
open -a ClaudeUsageBar
```

To start it when you log in, add the app in System Settings > General > Login Items.

Update it with `brew upgrade --cask claude-usage-bar`. Remove it with `brew uninstall --cask claude-usage-bar`.

## Release a new version

You need the Xcode Command Line Tools (`xcode-select --install`).

1. Run `./build.sh`. It builds the app, writes `ClaudeUsageBar.zip` and prints its SHA-256 checksum.
2. In `Casks/claude-usage-bar.rb`, set `version` and `sha256`.
3. Run `gh release create v<version> ClaudeUsageBar.zip`.
4. Commit and push.
