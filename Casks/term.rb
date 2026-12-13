cask "term" do
  name "Term"
  desc "The Term language: compiler, package manager and toolchain"
  homepage "https://term.surf"

  # `pnpm sync:term` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "3.6.0"

  # One release layer per platform, published by `pnpm term:release`
  # to ghcr.io/cluesurf/term/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "64b72a64398536462602b619909a840b1c1fbde4d211bead8a016cf08c9bfce8",
    "darwin-x64"   => "4f60cf1e07489595b800cef5b685ae8c9d1bd75e3578140fe44a7189fde62fbe",
    "linux-arm64"  => "ebba71dada134fbc745cc64e46faec22bb66f7b4d5b3bb79ca8559372ea7cfa9",
    "linux-x64"    => "bf534d3532845b872054c25514bffa88507146db34ca0af7e96bab48e32c3892",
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
