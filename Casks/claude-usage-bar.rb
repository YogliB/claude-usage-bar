cask "claude-usage-bar" do
  version "1.0.1"
  sha256 "3787a2f9757dc2449c16fe23152f4411e472b5b15aa27e316a1d42bf62f67e83"

  url "https://github.com/YogliB/claude-usage-bar/releases/download/v#{version}/ClaudeUsageBar.zip"
  name "Claude Usage Bar"
  desc "Menu bar app that shows the Claude Code monthly spend limit"
  homepage "https://github.com/YogliB/claude-usage-bar"

  depends_on macos: ">= :ventura"

  app "ClaudeUsageBar.app"

  postflight do
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{appdir}/ClaudeUsageBar.app"]
  end

  uninstall quit: "local.claude-usage-bar"
end
