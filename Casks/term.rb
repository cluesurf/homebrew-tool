cask "term" do
  name "Term"
  desc "The Term language: compiler, package manager and toolchain"
  homepage "https://term.surf"

  # `pnpm sync:term` rewrites `version` and the digests below from the
  # release on GHCR. Nothing else here changes between releases.
  version "0.4.0"

  # One release layer per platform, published by `pnpm term:release`
  # to ghcr.io/cluesurf/term/code. A layer's OCI digest IS the sha256 of
  # the tarball, so the same value is both the download address and the
  # checksum Homebrew verifies. Generated: keep the keys as they are.
  digests = {
    "darwin-arm64" => "d3b27d155524f560b96e4fb1511915178d512805cc27972c6478d1864e714829",
    "darwin-x64"   => "f3f3b628efc643c476bcfbd8849a69eda5bf92a01b3e90067ed1971449cae2f4",
    "linux-arm64"  => "7fc9b0a273e9158372c065e0cdbb0493c9a170d9f44b763f8ab362aac2d6da34",
    "linux-x64"    => "4f5b58cc943362e8c2798db63698996bc912376ae316d798f511257ade0c11b8",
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
  binary "term/call/term"

  # Warm macOS syspolicyd and OS page cache during install so the user's
  # first `term` call is instant (~5ms) instead of hitting the 1-2s first-exec scan.
  postflight do
    system_command "#{staged_path}/term/call/term",
                   args:         ["-v"],
                   must_succeed: false,
                   print_stdout: false,
                   print_stderr: false
  end

  caveats <<~EOS
    Homebrew updates this copy:
      brew upgrade cluesurf/tool/term

    `term update` is for installs made with
      curl -fsSL https://term.surf/load | sh
  EOS
end
