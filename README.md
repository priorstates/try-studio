# Try PriorStates Studio in a Codespace

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/priorstates/try-studio?quickstart=1)

This runs the real PriorStates Studio on a GitHub Codespace: a machine under your own GitHub account. Nothing is
installed on your computer, and Studio can't see your files, passwords or other projects.

1. Click **Open in GitHub Codespaces** above, then **Create codespace**. It takes a few minutes the first time.
2. Studio's window opens in a new browser tab. If it doesn't, open the **Ports** tab, find **Studio** (port 6080) and
   click the globe icon. Use this window, not other ports: Studio only works fully there.
3. Ask Studio's AI for something, for example "a page that tracks my reading list". The free starter AI works right
   away.

## Use your own coding agent

Open the Codespace's terminal and sign in with your own account:

```
claude        # Claude Code: type /login
codex         # Codex
```

Studio finds them and lets you pick them in its chat.

## What it costs

GitHub gives personal accounts free Codespaces hours each month, and this template uses the smallest machine that
runs Studio well. Stop the Codespace when you're done; delete it to remove everything.

## Open it from VS Code on your desktop

If you open the Codespace in VS Code on your computer, you can also use Studio's page in your own browser: in the
**Ports** tab, click **Forward a Port**, type `8898`, then open http://localhost:8898/desk/. This works only from VS
Code on your desktop, not from a github.dev address in the browser.

## What's in this repo

- `.devcontainer/`: the Codespace's setup.
- `image/`: how the container is made: the released PriorStates Studio for Linux, git, Python, Node with the
  Claude Code and Codex command-line tools, and a desktop shown in your browser. The workflow in `.github/` builds it
  into `ghcr.io/priorstates/studio`.

## Keep using Studio

When you want Studio on your own computer, [download it](https://priorstates.com/hub.html). To keep it in a sandbox
on your computer instead, see [studio-sandbox](https://priorstates.com/docs/studio/sandbox.html).
