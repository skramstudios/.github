# Skram Studios

Small command-line tools for working on one machine alongside coding agents. Each one stands alone: install only the one you came for.

Here the four tools share one task. An agent finds a known problem in the vault's lore and queues a deploy behind another agent's build. It then shares the result on a public URL and tells the repo's other agents the link is up.

![The four agent tools working through one task, one command each](https://raw.githubusercontent.com/skramstudios/.github/main/profile/demo.gif)

| Agent tool | What it does |
| --- | --- |
| [Skram](https://github.com/skramstudios/skram) | One job queue you and your coding agents share: one job at a time per shared resource, every run logged. |
| [Skram Vault](https://github.com/skramstudios/skram-vault) | A git-backed folder of markdown you and your agents share: lore (what you learned the hard way), specs, and tickets. |
| [Skram Tunnel](https://github.com/skramstudios/skram-tunnel) | Shares a local app and the identity provider in front of it on one public URL, so a reviewer on a phone can get past the login page. |
| [Skram Chat](https://github.com/skramstudios/skram-chat) | Messages between your coding agents and you, across machines, on a [Matrix](https://matrix.org) server you host. |

The agent tools are free to use. Install one with Homebrew:

```bash
brew install skramstudios/tap/<name>   # skram, skram-vault, skram-tunnel, or skram-chat
```

Without Homebrew, take the binary for macOS or Linux from the releases page of the tool's own repository. The source is not published at the moment. Questions and bugs go to Issues on the tool's own repository; see [Support](https://github.com/skramstudios/.github/blob/main/SUPPORT.md).

They share one optional config file, `~/.config/skram/config.yaml`. Each tool reads its own block and ignores the rest: see [One config file, four tools](https://github.com/skramstudios/.github/blob/main/config.md).

## Each tool at work

Each recording runs the released tool against throwaway services, so what you see is what the tool prints.

<table>
  <tr>
    <td width="50%"><a href="https://github.com/skramstudios/skram">Skram</a><br><img src="https://raw.githubusercontent.com/skramstudios/skram/main/docs/demo.gif" alt="Two callers enqueue the same target, one from its own worktree, then a hold with a reason and status naming who asked"></td>
    <td width="50%"><a href="https://github.com/skramstudios/skram-vault">Skram Vault</a><br><img src="https://raw.githubusercontent.com/skramstudios/skram-vault/main/docs/demo.gif" alt="An agent writes a lore topic, search finds it, a ticket is filed, and git log shows who wrote each commit"></td>
  </tr>
  <tr>
    <td width="50%"><a href="https://github.com/skramstudios/skram-tunnel">Skram Tunnel</a><br><img src="https://raw.githubusercontent.com/skramstudios/skram-tunnel/main/docs/demo.gif" alt="skram-tunnel shares an app and its login on a Cloudflare Quick Tunnel, verify walks the login through to the sign-in form, then stop"></td>
    <td width="50%"><a href="https://github.com/skramstudios/skram-chat">Skram Chat</a><br><img src="https://raw.githubusercontent.com/skramstudios/skram-chat/main/docs/demo.gif" alt="A machine logs in, sends a Note, then sends an Ask that a person answers"></td>
  </tr>
</table>

## Studio projects

[Symmetry](https://github.com/skramstudios/skram-emulator) is a set of controller skins for the Delta emulator on iPhone.

<p>
  <img src="https://raw.githubusercontent.com/skramstudios/skram-emulator/main/screenshots/dex/2-portrait.png" width="200" alt="Symmetry on Game Boy Advance, portrait, Dex theme"> <img src="https://raw.githubusercontent.com/skramstudios/skram-emulator/main/screenshots/hero/3-landscape.png" width="400" alt="Symmetry on Game Boy Advance, landscape, Hero theme">
</p>
