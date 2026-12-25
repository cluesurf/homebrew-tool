<br/>
<br/>
<br/>

<h3 align='center'>cluesurf/tool/fate</h3>
<p align='center'>
  The Fate language: compiler, package manager and toolchain.
</p>

<br/>
<br/>

## Install

```bash
brew install cluesurf/tool/fate
```

That taps `cluesurf/tool` and installs the cask. It downloads the native
release for this machine straight from the Fate registry,
`ghcr.io/cluesurf/fate/code`, and checks it against the registry's own digest.

Without Homebrew, the same release installs with:

```bash
curl -fsSL https://fate.surf/load | sh
```

## Usage

```bash
fate --help
fate build       # build the project in this directory
fate test        # run its tests
fate install     # install its dependencies
fate login       # log in to fate.surf, to publish
fate publish     # publish it
```

## Updating

```bash
brew upgrade cluesurf/tool/fate
```

`fate update` is for installs made by `fate.surf/load`; a Homebrew
copy says so and points here.

## Uninstall

```bash
brew uninstall --cask cluesurf/tool/fate
```

## Releasing (maintainers)

1. `pnpm fate:release` in the Fate repository publishes every platform
   to `ghcr.io/cluesurf/fate/code`.
2. `pnpm sync:fate` here rewrites the cask's version and digests from
   that release.
3. Commit and push this tap.

## Related

- Cask: [`../../Casks/fate.rb`](../../Casks/fate.rb)
- Fate: [fate.surf](https://fate.surf), [github.com/cluesurf/fate](https://github.com/cluesurf/fate)
