# Sway workspace management

The workspace system uses one canonical map across Sway, Waybar, and the helper
commands:

| Workspace | Name | Purpose |
|---:|---|---|
| 1 | `terminal` | Local tmux session |
| 2 | `remote` | `devserver-aks` remote tmux |
| 3 | `ai` | Telisky AI/Codex workflow |
| 4 | `files` | Thunar/Yazi |
| 5 | `code` | Editors and coding tools |
| 6 | `ops` | Nexus, logs, and monitoring |
| 7 | `web` | Browser work |
| 8 | `notes` | Zettlr and research notes |
| 9 | `flex` | Temporary work |

## Commands

```bash
workspace open remote       # focus workspace 2 only
workspace open notes        # focus workspace 8 only
workspace status            # show window counts
workspace overview          # interactive Rofi workspace picker
workspace reset code        # confirm, close every window on workspace 5
workspace reset code --yes  # non-interactive reset, leaving it empty
```

`ws-launch NUMBER` remains as a compatibility wrapper for existing scripts.

## Keyboard shortcuts

### Long-running commands

Use `watchdone npm test` or `watchdone make build` in a tmux pane, then keep
working elsewhere. When the command exits, a desktop notification reports its
command, result, and elapsed seconds. Its tmux window shows `[OK]` or
`[FAIL:exit-code]`. Press `Ctrl+a`, then `g` to return to the most recently
completed command's pane in your current session and clear that window's marker.
Each window shows its latest completion; this is not a queue of every result.
An older window's marker is replaced by its next completion.

Input/output stay in the original terminal, and the command's exit code is
preserved. For pipelines, use `watchdone bash -c 'make build && make test'`.
Outside tmux, terminal output and desktop notifications still work. On a remote
host the helper must be installed there; desktop notifications require a usable
desktop notification service on that host and are not forwarded over SSH.

### Desktop navigation

- `Super+1…9`: switch to a workspace without launching applications
- `Super+Shift+Return`: focus or recreate the workspace-1 devserver terminal
- `Super+Shift+Space`: open the workspace overview
- `Super+Tab`: search every open window

## Navigation behavior

Workspace keys are destinations only. `Super+1…9`, `workspace open`, and the
Rofi overview switch to the requested workspace without starting terminals,
browsers, file managers, editors, or tmux sessions. Applications are launched
through their explicit shortcuts or the application menu. To move a window
deliberately, use `Super+Shift+1…9`.

Workspace 1 is the one intentional login-time exception: Sway starts the local
`main` tmux terminal and a Ghostty login to the persistent `devserver` tmux
session side by side. `Super+Shift+Return` focuses that devserver terminal and
recreates it on workspace 1 if it was closed. Merely visiting workspace 1 does
not launch either terminal again.

## Remote sessions and lid-close behavior

Long-running agents, builds, and development servers must run inside a tmux
session on the remote host—not in a local terminal or an unwrapped SSH command.
The `devserver` shortcut attaches to the `devserver` tmux session on `devserver-aks`.
Sway opens that terminal automatically on workspace 1; `Super+Shift+Return`
returns to it or recreates it there. Its SSH reverse forwarding lets server-side
`browser-harness` control the dedicated Chrome instance on the laptop. Losing
the interactive SSH connection removes that browser tunnel but does not stop
processes running in remote tmux; recreating the terminal restores it.

This laptop is expected to suspend when its lid closes. Do not disable lid
suspend just to keep remote work running: the server-side tmux session continues
while the laptop sleeps, and sleeping saves power. Work running only in a local
shell, local tmux, or an SSH command without remote tmux is not protected from
client disconnects.

SSH uses a short-lived connection-sharing socket for repeated remote commands.
Tailscale may still relay traffic through DERP when it cannot negotiate a direct
peer path; SSH multiplexing reduces repeated connection setup but does not fix
that network path. A direct Tailscale route depends on both peers' networks and
firewalls.

## Tailscale direct path

`devserver-aks` has a direct Tailscale path through the pfSense UDP `41641`
forward to its reserved address. The host firewall allows that port; SSH/TCP 22
is not exposed to WAN. Verify with `tailscale ping devserver-aks`; direct paths
can fall back to DERP when the network changes or direct UDP is unavailable.

The remote tmux server has Continuum boot/restore enabled and saves every five
minutes. That protects session layout across tmux/server restarts where commands
can be relaunched, but a server reboot cannot preserve an arbitrary in-flight
process; use the server's own service manager for workloads that must survive
server reboots.
