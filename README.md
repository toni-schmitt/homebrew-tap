# homebrew-tap

Homebrew formulae and casks for [@toni-schmitt](https://github.com/toni-schmitt)'s tools.

## Install

```sh
brew install toni-schmitt/tap/ember
brew install toni-schmitt/tap/steadytube
brew install --cask toni-schmitt/tap/balarm
brew install --cask toni-schmitt/tap/just-chat
```

Homebrew expands `toni-schmitt/tap` to this repository, so there is no need to
`brew tap` first.

## Formulae

| Formula | Description |
|---|---|
| [`ember`](Formula/ember.rb) | A two-line status line for [Claude Code](https://code.claude.com), plus a companion subagent row renderer. Source: [toni-schmitt/claude-code-statusline](https://github.com/toni-schmitt/claude-code-statusline) |
| [`steadytube`](Formula/steadytube.rb) | A local IPv4 Invidious bridge for stock [FreeTube](https://freetubeapp.io), providing reliable 4K playback without IPv6 bans or SABR loops. Source: [toni-schmitt/steadytube](https://github.com/toni-schmitt/steadytube) |

## Casks

| Cask | Description |
|---|---|
| [`balarm`](Casks/balarm.rb) | A keyboard-first countdown alarm for macOS. Source: [toni-schmitt/balarm](https://github.com/toni-schmitt/balarm) |
| [`just-chat`](Casks/just-chat.rb) | Private chats with Claude, ChatGPT, Mistral Vibe, and Gemini in one desktop app, with a local archive. Source: [toni-schmitt/just-chat](https://github.com/toni-schmitt/just-chat) |

## A note on updates

`Formula/ember.rb`, `Formula/steadytube.rb`, `Casks/balarm.rb`, and
`Casks/just-chat.rb` are **generated**, not hand-written. The release workflow in
each tool's repository renders them from `packaging/<name>.rb.tmpl` on every non-prerelease tag,
filling in the version and the checksum of the published release, then pushes
them here.

Send fixes to the template in that repository — edits made directly to the
files here are overwritten by the next release.
