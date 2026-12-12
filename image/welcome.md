# You are in a Studio sandbox

This PriorStates Studio runs in a container of its own. It can't see your computer's files, settings, passwords or
coding agents' sign-ins. What you make here stays in the sandbox.

- **Your work:** what you build is kept inside the sandbox. `/work` is a folder you can open as a project.
- **Your AI:** Studio's free starter AI works right away. To use your own coding agent, click **Sign in** where
  Studio offers it, or run `studio-sandbox agent claude` (or `codex`) from your computer's terminal. Its sign-in
  stays in the sandbox.
- **A folder of yours:** nothing is shared unless you share it: `studio-sandbox share ~/projects/demo` (add `--ro` to
  let Studio read it without changing it).
- **Your servers:** Studio only reaches the machines you add in it, with keys you give it here.
- **Done trying?** `studio-sandbox remove` deletes the sandbox and everything in it.
