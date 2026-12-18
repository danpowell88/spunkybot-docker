# spunkybot-docker

Docker image for [Spunky Bot](https://github.com/SpunkyBot/spunkybot) 1.13.0, the Urban Terror 4.x administration bot (stats, admin levels, bans, team balance, rule messages). Spunky Bot is Python 2 only, so the image uses **PyPy 2.7** (`pypy:2.7-slim`, current Debian) instead of the end-of-life `python:2.7` images.

- Runs as an unprivileged user, needs no capabilities, works with a read-only root filesystem.
- The RCON password is read from a file (`RCON_PASSWORD_FILE`, default `/run/secrets/rcon`), never from an environment variable.
- `/data` keeps `conf/settings.conf`, `conf/rules.conf`, `data.sqlite` and `devel.log`. The `[server]` section is rewritten from the environment on every start; edit everything else freely.
- **`!iamgod` is locked by default** (`LOCK_IAMGOD=true`): Spunky gives Head Admin to whoever types it first while no head admin exists, which on a public server means a stranger. A placeholder head admin is registered instead. To make yourself admin, stop the bot and set `admin_role = 100` for your GUID in `data.sqlite` (table `xlrstats`), or start once with `LOCK_IAMGOD=false` while you are the only player, type `!iamgod`, then turn it back on.

The game server needs `g_logsync 1` and `g_loghits 1` and an RCON password.

```sh
docker run -d --name spunkybot --read-only --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e SERVER_IP=10.0.0.5 -e SERVER_PORT=27960 \
  -v /path/to/q3ut4/games.log:/log/games.log:ro -v /path/to/rcon.txt:/run/secrets/rcon:ro \
  -v /path/to/spunky-data:/data ghcr.io/danpowell88/spunkybot-docker:latest
```

GitHub Actions builds `ghcr.io/danpowell88/spunkybot-docker:latest` on every push and weekly.
