# IoT Tank Battle Server

IoT Tank Battle is a two-player game for ESP32 tanks on a local Wi-Fi network. The FastAPI server runs matches and relays commands over WebSockets. Tank firmware lives in `tank/`, and the Vue player and control pages live in `web/`.

## Server Layout

```text
server/
├── pyproject.toml      # Package metadata, dependencies, and entry point
├── requirements.lock   # Pinned runtime dependencies
└── app/
    ├── __init__.py     # Python package marker
    ├── __main__.py     # Server startup
    ├── config.toml     # Network and runtime settings
    ├── config.py       # Configuration loading and validation
    ├── main.py         # FastAPI app and WebSocket routing
    ├── frontend.py     # Static hosting for web/dist/
    ├── arena.py        # Connection management, command routing, and broadcasts
    ├── connections.py  # Outbound queues, heartbeats, and send timeouts
    ├── delivery.py     # Internal send results
    ├── protocol.py     # WebSocket message schemas and validation
    ├── constants.py    # Protocol and game constants
    ├── game.py         # Match, scoring, and respawn rules
    └── errors.py       # Application errors sent to clients
```

## Run Locally

### Build the Web UI

For browser play, use a checkout with `web/package.json` and Node.js 22.12 or later. From the repository root, run the following commands. Skip this step if `web/dist/` is already built or you only need WebSocket access.

```sh
cd web
npm ci
npm run build
cd ..
```

If PowerShell blocks `npm`, use `npm.cmd` in the same commands. The server serves `web/dist/` on port 8000 by default.

### Start the Server

Use Python 3.11 or later and run the commands below from the repository root.

Windows PowerShell

```powershell
cd server
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.lock -e .
.\.venv\Scripts\python.exe -m app
```

Linux or macOS

```sh
cd server
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.lock -e .
.venv/bin/python -m app
```

### Open the Game

- [Control console](http://127.0.0.1:8000/control)
- [Player 1](http://127.0.0.1:8000/player/1?name=Alice)
- [Player 2](http://127.0.0.1:8000/player/2?name=Bob)

Start the match from the control console once both players and both tanks are connected.

