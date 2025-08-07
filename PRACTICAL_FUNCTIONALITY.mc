How the Build Works in Practice — A Walk‑Through
Below is a “plain‑English” tour of what we’ve designed, focusing on what happens at run‑time, what a developer actually builds, and why each piece is there.

1. Big‑Picture Flow (Player’s Eyes)
Step	What the player sees	What’s happening under the hood
1 · Open the launcher	A desktop window with five retro game icons	Godot boots, loads Launcher.tscn
2 · Click a game	A QR code pops up asking for 100 sats	LNbitsClient HTTP‑POSTs for a Lightning invoice, draws the QR
3 · Pay the invoice	QR closes automatically	LNbits WebSocket pushes a settled event → invoice_settled signal
4 · Short “Fetching assets…” splash	(1–2 s)	OrdinalLoader downloads sprite/tile PNG + metadata from ordinals.com
5 · Game starts	Retro Mario (or Zelda, etc.) boots with familiar art	Texture2D + JSON injected into the game scene; main loop begins
6 · Exit	Back to launcher	Scene returns, player can pick a new module

The entire pay‑to‑play round‑trip is usually under 5 seconds on a fast Lightning wallet.

2. Developer’s View—Folder by Folder
bash
Copy
Edit
multi-retro-engine/
│
├─ engine/               # Godot project root
│   ├─ project.godot
│   ├─ addons/insert-coins/     ← ready‑made Lightning paywall UI
│   ├─ bitcoin/
│   │    ├─ lnbits_client.gd    ← invoice + WS logic
│   │    └─ ordinal_loader.gd   ← fetch & decode Ordinals PNG/JSON
│   └─ modules/                 ← one subfolder per mini‑game
│        ├─ mario/              ← Mario clone scenes + scripts
│        ├─ zelda/
│        ├─ paperboy/
│        ├─ contra/
│        └─ tekken/             ← Castagne fighter sub‑project
└─ infra/
     └─ docker‑compose.yml      ← spins LNbits + LND for dev/test
Godot does everything visual & input; you stay in GDScript or drop‑in C# if you like.

LNbits & LND run in Docker so you can develop/testing without touching Mainnet Bitcoin.

Each module can be upgraded in isolation—swap sprites, patch physics, whatever—because they’re loaded dynamically by path.

3. Key Runtime Components
LNbitsClient.gd
Single source of truth for Lightning.

Creates invoices (/api/v1/payments)

Opens a persistent WebSocket (/api/v1/ws) to know when the invoice is paid

Emits invoice_settled(checking_id)—the launcher waits for this before doing anything else.

OrdinalLoader.gd
Grabs art directly from the blockchain.

GETs https://ordinals.com/content/<inscription>

JSON includes data (base‑64 PNG) and any frame metadata

Decodes to Texture2D, emits sprite_ready(tex, meta)

This lets you ship new level packs or skins simply by inscribing new PNGs on Bitcoin—the desktop client will pull them live.

insert‑coins add‑on
Autogenerates the QR modal & invoice parsing.
We still wrap it with our own logic so we can plug LNbits behind the scenes.

4. Why This Is Scalable & Upgrade‑Friendly
Modular file layout → drop in a new module folder and register its Ordinal ID in GameConfig; no launcher changes.

Remote assets → skin updates are as cheap as a new inscription; binaries stay the same.

Lightning paywall → price change = edit one sats number, no code rebuild.

Dockerised infra → spin multiple LNbits instances for staging, production, or tournaments.

Godot headless exporter in CI → nightly Win/Linux builds auto‑produce.