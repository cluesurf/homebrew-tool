cask "fate" do
  name "Fate"
  desc "The Fate language: compiler, package manager and toolchain"
  homepage "https://fate.surf"

  # `pnpm sync:fate` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "0.4.0"

  # One release layer per platform, published by `pnpm fate:release`
  # to ghcr.io/cluesurf/fate/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "875b6cd69056606a82fdee6cd29bba8db33f93923d6b24bc37fd2154e9daece2",
    "darwin-x64"   => "d94e1cbc4e28ae67f6fc6bd7ec5b168034abecca6b7cc2d6c8638ac3bd0887fb",
    "linux-arm64"  => "6e10c4a8aca09fcbee8b867725e59c9542e351a5b470796b3c2f0ac84df335d5",
    "linux-x64"    => "260f7e9022d3e22595f2a3744017fdb6d85f6a9508e4dadd98ea24c70d0c2036",
  }

  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  sha256 arm:          digests["darwin-arm64"],
         intel:        digests["darwin-x64"],
         arm64_linux:  digests["linux-arm64"],
         x86_64_linux: digests["linux-x64"]

  # Download from GitHub Releases so Homebrew never forwards an OCI
  # Authorization header across GHCR's redirect to Azure Blob Storage
  # (which rejects Authorization headers with HTTP 403).
  url "https://github.com/cluesurf/fate/releases/download/v#{version}/fate-#{os}-#{arch}.tar.gz"

  livecheck do
    skip "Released through GHCR; `pnpm sync:fate` in this tap keeps the version current"
  end

  # The native binary resolves its own symlink back into the Caskroom to
  # find the stdlib and shipped packages unpacked beside it.
  binary "fate/call/fate"

  # Warm macOS syspolicyd and OS page cache during install so the user's
  # first `fate` call is instant (~5ms) instead of hitting the 1-2s first-exec scan.
  postflight do
    system_command "#{staged_path}/fate/call/fate",
                   args:         ["-v"],
                   must_succeed: false,
                   print_stdout: false,
                   print_stderr: false
  end

  caveats <<~EOS
    Homebrew updates this copy:
      brew upgrade cluesurf/tool/fate

    `fate update` is for installs made with
      curl -fsSL https://fate.surf/load | sh
  EOS
end
