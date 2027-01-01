cask "fate" do
  name "Fate"
  desc "The Fate language: compiler, package manager and toolchain"
  homepage "https://fate.surf"

  # `pnpm sync:fate` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "0.4.6"

  # One release layer per platform, published by `pnpm fate:release`
  # to ghcr.io/cluesurf/fate/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "8dde8a45abdd0f38a3cf157fa8b1fd8eec89138a481a0d4c8f288e38306035d2",
    "darwin-x64"   => "972e826ec2943fb6318464cdbdafada9e285e6d918d64a0a9f61d2b98535af6d",
    "linux-arm64"  => "9fc853c7cd11b1e7bbb1edfb2f3cacfa2e3deaa687e68bd262bd00bc3a88d676",
    "linux-x64"    => "b0129747f7ece02f3b530c14553c5908496b1e88e3178ae9bc0bd2dd9328e99d",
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
