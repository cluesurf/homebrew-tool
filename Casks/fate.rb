cask "fate" do
  name "Fate"
  desc "The Fate language: compiler, package manager and toolchain"
  homepage "https://fate.surf"

  # `pnpm sync:fate` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "0.4.2"

  # One release layer per platform, published by `pnpm fate:release`
  # to ghcr.io/cluesurf/fate/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "a5c4b61878e266dd769540a6bbeb1a854047ce758e02950257907422c1077502",
    "darwin-x64"   => "231def456e847594b832f3dca8e8f05ceea63aee6fcb4aca5d3c16b23c66a3d1",
    "linux-arm64"  => "4d5f1a21aeafa8b2bf928617e85e874915bd7c21ea1f8c0c4ddde15df3d36361",
    "linux-x64"    => "4d6050b8ae8394f3ab58f671262233f1a3b7a7b3692dab99e3d43bb3d5ad5037",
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
