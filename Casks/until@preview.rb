cask "until@preview" do
  os macos: "darwin-arm64.dmg", linux: "linux-amd64.tar.gz"

  version "0.42.1-rc.1"
  sha256 arm:          "7a3ece64de1e53446e8d2e20277f67d504cd531de2f13af9768ce4b5bdb1289e",
         x86_64_linux: "aa416016e7c436d0cca71309571d0fc15ff0dddab2337e2bc2cdff3086f72c86"

  on_macos do
    depends_on arch: :arm64

    app "untl-desktop.app"
    binary "#{appdir}/untl-desktop.app/Contents/Resources/bin/untl"
    bash_completion "#{appdir}/untl-desktop.app/Contents/Resources/bin/completions/untl.bash", target: "untl"
    zsh_completion "#{appdir}/untl-desktop.app/Contents/Resources/bin/completions/_untl"
    fish_completion "#{appdir}/untl-desktop.app/Contents/Resources/bin/completions/untl.fish"

    # The app is signed, notarized and checksum-verified, so skip the
    # "downloaded from the internet" prompt on first launch. Clear the flag on
    # the staged copy before Homebrew moves it into the appdir: macOS refuses
    # changes to an app in /Applications without App Management, and a
    # refusal must never fail the install.
    preflight_steps do
      run "/usr/bin/xattr", args: ["-drs", "com.apple.quarantine", "{{staged_path}}/untl-desktop.app"],
          must_succeed: false, print_stderr: false
    end
  end
  on_linux do
    depends_on arch: :x86_64

    app_image "untl-desktop.AppImage"
    binary "untl"
    bash_completion "completions/untl.bash", target: "untl"
    zsh_completion "completions/_untl"
    fish_completion "completions/untl.fish"

    zap trash: "~/.config/untl-desktop"
  end

  url "https://github.com/until-dev/homebrew-tap/releases/download/v#{version}/untl-desktop-#{os}"
  name "Until"
  desc "Git-backed ticketing for people and agents"
  homepage "https://until.dev/"

  conflicts_with cask: "until"

  caveats <<~EOS
    Until sends one anonymous ping a day: a hash of you, a hash of your
    Workspace, and the Until version. It never sends names, emails,
    repository names or Ticket content.
    See exactly what it sends with `untl telemetry`. Turn it off with
    `untl telemetry off`, or set UNTIL_TELEMETRY=0 or DO_NOT_TRACK=1.

    To get started from the command line, run:

        $ untl

    Until is free to use under the Until Free License:
    https://until.dev/license
  EOS
end
