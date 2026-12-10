# devserver workspace

At Sway login, workspace 1 opens two terminals side by side:

| Workspace | App | Purpose |
|---|---|---|
| 1 | Kitty | Attach to the local `main` tmux session. |
| 1 | Ghostty when installed, otherwise `kitty-plain` | Attach to the persistent `devserver` tmux session on `devserver-aks`. |

Workspace number keys only navigate and never launch applications. The explicit
`Super+Shift+Return` shortcut focuses the existing devserver terminal; if it was
closed, `~/.local/bin/devserver-terminal` recreates it on workspace 1.

The terminal runs `~/.local/bin/devserver`, which ensures the laptop's dedicated
browser-harness Chrome listener is running and then calls:

```bash
ts-devserver --browser --session devserver
```

The SSH reverse tunnel makes the laptop browser available to remote agents at
`127.0.0.1:49222`; `browser-harness --doctor` on the server verifies it. The
tunnel follows the terminal connection, while the host-side tmux session and
its jobs persist independently when the laptop disconnects or suspends.

Ghostty is preferred automatically when available. Its Wayland application ID
remains `com.mitchellh.ghostty`, so `devserver-terminal` identifies the window
by both that ID and its `devserver` title. Kitty remains the fallback with
application ID `kitty-plain`. Moonlight is no longer installed or launched by
this laptop configuration.
