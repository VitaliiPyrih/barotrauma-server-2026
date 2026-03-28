# 🌊 Barotrauma Dedicated Server

Docker-based dedicated server for Barotrauma with support for mods, Lua, and persistent saves.

---

## 📁 Project Structure

```
barotrauma-server/
├── barotrauma-test-folder/     # Persistent data (volume)
│   ├── config/                 # Server config files
│   │   ├── serversettings.xml
│   │   ├── config_player.xml
│   │   └── clientpermissions.xml
│   ├── mods/                   # Installed mods
│   ├── saves/                  # Campaign saves
│   └── submarines/             # Custom submarines
├── scripts/
│   ├── init.sh                         # Main startup script
│   ├── mods.txt                        # List of mod IDs to install
│   ├── serversettings_template.xml     # Server settings template
│   ├── clientpermissions_template.xml  # Client permissions template
│   └── config_player_template.xml      # Player config template
├── .env                        # Environment variables (not in git)
├── .env.example                # Example environment variables
├── docker-compose.yml
└── Dockerfile
```

---

## ⚙️ Setup

### 1. Clone the repository

```bash
git clone <repo-url> barotrauma-server
cd barotrauma-server
```

### 2. Create `.env` file

```bash
cp .env.example .env
```

Edit `.env`:

```env
SERVERNAME=MyServer
PASSWORD=mypassword
PUBLICITY=true
LANGUAGE=English
OWNER_STEAMNAME=YourSteamName
OWNER_STEAMID=STEAM_1:0:12345678
MAX_PLAYERS=10
PORT=27018
QUERYPORT=27019
INSTALL_LUA=true
```

> **OWNER_STEAMID** can be found at https://steamid.io/

### 3. Add mods (optional)

Edit `scripts/mods.txt` — add Steam Workshop mod IDs:

```
# EK Armory
# https://steamcommunity.com/sharedfiles/filedetails/?id=1769403760
1769403760

# Shipwrecks Extended
# https://steamcommunity.com/sharedfiles/filedetails/?id=2095211492
2095211492
```

Then register mods in `barotrauma-test-folder/config/config_player.xml`:

```xml
<contentpackages>
    <corepackage path="Content/ContentPackages/Vanilla.xml" />
    <regularpackages>
        <package path="LocalMods/1769403760/filelist.xml" />
        <package path="LocalMods/2095211492/filelist.xml" />
    </regularpackages>
</contentpackages>
```

> ⚠️ The order of mods matters — it must match the order in which the campaign was saved.

### 4. Build and start

```bash
docker compose up -d --build
```

---

## 🚀 Usage

### Start
```bash
docker compose up -d
```

### Stop
```bash
docker compose down
```

### Restart
```bash
docker compose restart
```

### View logs
```bash
docker logs barotrauma-server -f
```

### Rebuild image
```bash
docker compose build --no-cache
docker compose up -d --force-recreate
```

---

## 🗺️ Connecting to the server

Since Steam Networking doesn't work in Docker, players connect via **direct IP**:

1. In game: `Play` → `Online` → `Join Server` → `Direct IP`
2. Enter: `your_server_ip:27018`

Check your server IP:
```bash
curl ifconfig.me
```

Make sure ports are open:
```bash
ufw allow 27018/udp
ufw allow 27019/udp
```

---

## 💾 Campaign Saves

To upload a save from your local game:

**Windows:** `%LocalAppData%\Daedalic Entertainment GmbH\Barotrauma\Multiplayer`

**Linux:** `~/.local/share/Daedalic Entertainment GmbH/Barotrauma/Multiplayer`

Copy the campaign folder to `barotrauma-test-folder/saves/` via SFTP or scp:

```bash
scp -r "MyCampaign" user@your_ip:~/barotrauma-server/barotrauma-test-folder/saves/
```

Then restart the server:
```bash
docker compose restart
```

---

## 🧩 Mods

Mods are downloaded automatically on first start via Steam Workshop.

On subsequent restarts, already installed mods are skipped.

To add a new mod:
1. Add its ID to `scripts/mods.txt`
2. Add the path to `barotrauma-test-folder/config/config_player.xml`
3. Restart the server

To disable a mod — comment out the line in `mods.txt` with `#`:
```
# 1769403760
```

---

## 🌙 Lua (LuaCsForBarotrauma)

To enable server-side Lua set in `.env`:

```env
INSTALL_LUA=true
```

Lua is installed automatically on first start and skipped on subsequent restarts.

---

## 🔧 Environment Variables

| Variable | Default | Description |
|---|---|---|
| `SERVERNAME` | — | Server name |
| `PASSWORD` | — | Server password |
| `PUBLICITY` | `true` | Public server |
| `LANGUAGE` | `English` | Server language |
| `PORT` | `27018` | Game port |
| `QUERYPORT` | `27019` | Query port |
| `MAX_PLAYERS` | `10` | Max players |
| `OWNER_STEAMNAME` | — | Owner Steam name |
| `OWNER_STEAMID` | — | Owner Steam ID |
| `INSTALL_LUA` | — | Install Lua (`true`/empty) |