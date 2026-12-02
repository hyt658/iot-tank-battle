# IoT Tank Battle

Two ESP32-S3 tanks shoot each other with IR. Players drive them from a browser, and a Python server connects everything over WebSocket and runs the match.

| Path | What it is |
|---|---|
| `tank/` | Tank firmware (ESP-IDF 5.5, C++) |
| `server/` | Arena server (Python 3.11+, FastAPI) |
| `web/` | Player and console pages (Vue 3, Vite) |
| `tank_body.scad` | 3D-printed tank body (OpenSCAD) |

## Game rules

- Each tank has 5 HP and 10 ammo, and can fire once per second. Ammo refills by 1 every 3 s.
- A tank at 0 HP respawns after 5s with 3s of protection.
- A match lasts 3 minutes after a 3s countdown. The first to 5 kills or the tank with more kills at the end wins.
- In the lobby, tanks can drive and shoot for practice. Hits only give feedback.

## Getting started

All devices join the same Wi-Fi network.

### Server and web pages

```bash
cd web
npm ci && npm run build      # Node 22.12+, builds web/dist

cd ../server
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.lock -e .
.venv/bin/python -m app      # serves the pages and WebSockets on port 8000
```

The listen address and port are in `server/app/config.toml`.

Open `http://<server-ip>:8000/` and pick a station:

- `/player/1`, `/player/2`: drive a tank
- `/control`: start and reset matches, and show the scoreboard

### Tank

With ESP-IDF 5.5 set up:

```bash
cd tank
idf.py menuconfig            # Tank Config: Wi-Fi SSID and password, server host:port, tank ID
idf.py -p <port> flash monitor
```

Give the two tanks ID 1 and 2.

### Controls

| Input | Action |
|---|---|
| W / S or ↑ / ↓ | Forward / reverse |
| A / D or ← / → | Turn |
| Shift | Slow gear |
| Mouse | Aim the turret |
| Space or click | Fire |

## Protocol

Each client opens one WebSocket to the server and sends JSON text messages. The URL tells the server who the client is (`id` is 1 or 2):

| Client | URL |
|---|---|
| Tank | `ws://<server>:8000/ws/tank/{id}` |
| Player | `ws://<server>:8000/ws/player/{id}?name=<name>` |
| Console | `ws://<server>:8000/ws/control` |

The server sends `{"type":"ping","ts":...}` every second, and the client answers `{"type":"pong","ts":...}` with the same `ts`. A connection that stays silent for 3 s is closed.

| Direction | Message | Meaning |
|---|---|---|
| player → server → tank | `{"type":"drive","left":-100..100,"right":-100..100,"turret":-90..90}` | Track speeds and turret angle. The tank stops if no drive arrives for 300 ms. |
| player → server | `{"type":"fire"}` | Ask to fire |
| server → tank | `{"type":"fire","shot":0..15}` | Fire, numbering the shot |
| tank → server | `{"type":"hit","shooter":1..2,"shot":0..15}` | The tank was hit by this shot |
| server → tank | `{"type":"state","enable":true}` | Whether the tank may drive and fire |
| server → tank | `{"type":"hurt"}`, `death`, `respawn` | Feedback, not used by the current firmware |
| console → server | `{"type":"start"}`, `{"type":"reset"}` | Start a match, or go back to the lobby |
| server → web | `{"type":"state",...}` | Full snapshot: phase, time left, winner, and each tank's HP, ammo and score |
| server → web | `{"type":"hit","shooter":1,"target":2}`, `kill` | Hit and kill feedback |
| server → client | `{"type":"error","message":"..."}` | A rejected message |

Over infrared, a shot is an NEC frame at 38 kHz with address `0x54` and command `shooter << 4 | shot`, sent three times.

## Hardware

Each tank uses:

| Part | Model | Qty |
|---|---|---|
| MCU | Waveshare ESP32-S3-DEV-KIT-N8R8-M | 1 |
| Chassis | DFRobot Black Gladiator (ROB0153) | 1 |
| Motor driver | Cytron MDD3A | 1 |
| Turret servo | MG90S micro servo | 1 |
| IR LED | Vishay TSAL6100 (940 nm) | 1 |
| IR receiver | Vishay TSOP38238 (38 kHz) | 4 |
| Buck converter | DFRobot DFR0831 (5 V, 4 A) | 1 |
| Battery | Tenergy 9.6 V 2000 mAh NiMH, Tamiya plug | 1 |

The IR LED driver and the receiver boards are built on perfboard with a PN2222A transistor, resistors and capacitors. The body is 3D-printed from `tank_body.scad`.

## Wiring (ESP32-S3)

| Part | GPIO |
|---|---|
| IR receivers (front, back, left, right) | 5, 6, 7, 15 |
| IR LED | 4 |
| Turret servo | 16 |
| MDD3A left motor (M1A, M1B) | 1, 2 |
| MDD3A right motor (M2A, M2B) | 42, 41 |

## Circuit

![Complete tank circuit](images/circuit.png)

![Main board perfboard layout](images/main-board.png)

![IR receiver board perfboard layout](images/receiver-board.png)

