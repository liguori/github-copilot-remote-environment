# GitHub Copilot Remote Environment with `wslc`

Create and manage a persistent Linux environment for GitHub Copilot CLI on
Windows using [`wslc`](https://github.com/microsoft/wslc). The environment runs
in a container rather than directly on the host, and can optionally be reached
through a Visual Studio Code Remote Tunnel.

This project is a set of PowerShell scripts and a Dockerfile for creating that
environment. It is not a hosted service, a GitHub Codespaces replacement, or a
way to guarantee that a remote environment will appear in the GitHub Copilot
app.

## Why this project exists

The goal is to provide a repeatable, relatively lightweight Linux workspace
with common development tools and Copilot CLI's host-environment support. The
scripts build one shared image and create named containers from it, so you can
keep separate environments without downloading the much larger Codespaces
universal image.

Each container has its own filesystem and persists when stopped. You decide
when to create, start, and permanently delete it. No Windows folders are mounted
automatically.

## Requirements

- Windows with PowerShell
- [`wslc`](https://github.com/microsoft/wslc) installed and available on `PATH`
- An internet connection to build the image and authenticate Copilot CLI
- A GitHub account with access to Copilot CLI

The image targets Linux x86-64 and is based on the .NET SDK 10 image. It includes
Node.js 24, Python 3, JDK 21, Go, C/C++ build tools, Git, GitHub Copilot CLI,
and the Visual Studio Code CLI. The Copilot CLI version is pinned in the
Dockerfile.

## Quick start

Run these commands from the repository directory in PowerShell. Replace `demo`
with a name of your choice; names may contain lowercase letters, numbers, and
hyphens, must start with a letter or number, and may be up to 41 characters
long.

```powershell
.\create-env.ps1 demo
.\start-env.ps1 demo -Login
```

`create-env.ps1` builds the shared image if needed and creates a stopped
container. The first start with `-Login` runs Copilot CLI's device-code
authentication flow, then starts the Copilot host process in the container.
For later starts, omit `-Login`:

```powershell
.\start-env.ps1 demo
```

Check the host startup log if you are troubleshooting:

```powershell
wslc exec copilot-env-demo cat /home/developer/copilot-host.log
```

The log should show that the host registered successfully; a running process
alone does not confirm registration.

## Connect with a VS Code tunnel

To connect to the same container separately through VS Code Remote - Tunnels:

```powershell
.\start-env.ps1 demo -Tunnel
```

Sign in and accept the VS Code Server license if prompted. The tunnel remains
active while this command is open. In VS Code, connect through Remote - Tunnels
and open `/workspace`.

This optional tunnel does not verify or enable the GitHub Copilot app's
**Open in VS Code** action.

## Manage environments

Create, start, and delete environments with the scripts in this repository:

| Script | Purpose |
| --- | --- |
| `create-env.ps1 <name>` | Build the shared image and create a container |
| `start-env.ps1 <name> [-Login] [-Tunnel]` | Start the container and Copilot host; optionally authenticate or open a VS Code tunnel |
| `delete-env.ps1 <name>` | Permanently delete the container after exact-name confirmation |

Deleting a container removes its files and credentials. It does not remove the
shared image or unregister any remote tunnel. If you used a tunnel, unregister
it before deleting the container:

```powershell
wslc exec -it copilot-env-demo code tunnel unregister
```

## Security and limitations

The container is not a security boundary or a guarantee of isolation. Its risk
depends on its configuration, network access, and the permissions you grant.
Do not expose Docker sockets, host drives, or host credentials to it.

Copilot CLI may ask whether to save an authentication token in plaintext inside
the container if a system credential store is unavailable. Review that prompt
carefully before accepting. Anyone with access to the container or its files
may be able to read stored credentials.

The scripts do not mount a Windows directory into the container. Clone your
repository into `/workspace` after configuring the required access.

Registered environments may not appear in the GitHub Copilot app. See
[github/app#6091](https://github.com/github/app/issues/6091) for a related
reported issue. Availability through other clients can vary; use the VS Code
tunnel or Copilot CLI's `/environments` > **Outgoing connections** as
alternatives where available.
