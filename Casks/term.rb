cask "term" do
  name "Term"
  desc "The Term language: compiler, package manager and toolchain"
  homepage "https://term.surf"

  # `pnpm sync:term` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "3.5.0"

  # One release layer per platform, published by `pnpm term:release`
  # to ghcr.io/cluesurf/term/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "563e549466c48ad49cb7dc4137ec6da0e2656c3c22ee852ad36c79a2eae422b9",
    "darwin-x64"   => "a47e362153ed17b294741395bfc5d08599b26a463b23b54e32a9024946098f1e",
    "linux-arm64"  => "a229e8fbc71f8e92b9554ff37edbc4353b0e82dcbdf785982f27886eae48c1e5",
    "linux-x64"    => "0378b332dec8b0f4585a0c241d208ea18f8f54ed785deb23ec26b3fd956a5a86",
  }

  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  sha256 arm:          digests["darwin-arm64"],
         intel:        digests["darwin-x64"],
         arm64_linux:  digests["linux-arm64"],
         x86_64_linux: digests["linux-x64"]

  # Straight from the registry. GHCR serves a public package to this
  # fixed anonymous token, which is what Homebrew sends for its own
  # bottles on GHCR.
  url "https://ghcr.io/v2/cluesurf/term/code/blobs/sha256:#{digests["#{os}-#{arch}"]}",
      header: "Authorization: Bearer QQ=="

  livecheck do
    skip "Released through GHCR; `pnpm sync:term` in this tap keeps the version current"
  end

  # The native binary resolves its own symlink back into the Caskroom to
  # find the stdlib and shipped packages unpacked beside it.
  binary "term/bin/term"

  # Warm macOS syspolicyd and OS page cache during install so the user's
  # first `term` call is instant (~5ms) instead of hitting the 1-2s first-exec scan.
  postflight do
    system_command "#{staged_path}/term/bin/term",
                   args:         ["-v"],
                   must_succeed: false,
                   print_stdout: false,
                   print_stderr: false
  end

  caveats <<~EOS
    Homebrew updates this copy:
      brew upgrade cluesurf/tool/term

    `term self update` is for installs made with
      curl -fsSL https://term.surf/load | sh
  EOS
end
