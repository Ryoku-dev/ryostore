# Local Models

A service-only plugin for the models that run on hardware you own. `Models.qml` follows what `omarchy-models` writes to `~/.local/state/omarchy/agent-local/` (this machine's models in `status.json`, the catalog's recipes in `list.json`, the models other machines share on the tailnet in `network.json`) and runs the setups the agents panel starts, so they carry on while it's closed.

It has no panel of its own. Coding models are managed from the agents panel, which draws a line for each one added and offers the rest under +; see the [agents README](../agents/README.md). Image, video and music models have no shell UI, as in Omarchy.

On Ryoku the engine, `omarchy-local-ai`, is Omarchy's own package and isn't shipped with Nomarchy. Until it is installed the service runs nothing: it checks for the engine once, when its state files exist or the agents panel opens, and the panel shows no local model lines or offers.

What it does beyond following the files:

- **Setups** — `setUp(recipe)` runs `omarchy-models use --detach`, which installs Podman (and the NVIDIA container toolkit on an NVIDIA machine) through Ryoku's package helper, asking for the password through polkit, on a machine without it. One runs at a time; others chosen meanwhile wait their turn. Until `status.json` lists a setup, `setupRows()` stands in for it: starting, installing, waiting, or failed with the reason the command gave.
- **Ready to code** — a coding model set up here sends a notification once it has downloaded and loaded, whose Open action opens an agent on it.
- **Launchers** — every model set up gets an app launcher, drawn by `omarchy-models-launchers`, run again when a setup finishes in the background or a model goes.
- **Memory** — `readMemory()` asks `omarchy-models memory --json` what each running model holds now, into `modelMemory`; nothing reads it until a panel showing memory calls it.
- **Tailnet** — `refreshNetwork()` surveys the models paired machines share, which the agents panel runs as it opens; `shareClients` counts the machines using each model this one shares. Sharing needs this machine's SSH server, which Ryoku manages: without one, sharing says so and opens Ryoku Settings' VPN page.
