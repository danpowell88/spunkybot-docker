#!/bin/sh
# Copy Spunky Bot into /data (it keeps its database, config and log next to spunky.py), write settings.conf, run it.
set -eu
[ -r "$RCON_PASSWORD_FILE" ] || { echo "RCON password file $RCON_PASSWORD_FILE not readable." >&2; exit 1; }
[ -r "$LOG_FILE" ] || { echo "games.log not readable at $LOG_FILE (mount the server's q3ut4 log)." >&2; exit 1; }
cd /data
# Code is refreshed from the image on every start; conf/ and data.sqlite are kept.
cp -f /opt/spunkybot/spunky.py ./
rm -rf lib && cp -r /opt/spunkybot/lib ./
mkdir -p conf
[ -e conf/rules.conf ] || cp /opt/spunkybot/conf/rules.conf conf/rules.conf
[ -e conf/settings.conf ] || cp /opt/spunkybot/conf/settings.conf conf/settings.conf
# Server connection settings always come from the environment / secret file.
RCON=$(head -n1 "$RCON_PASSWORD_FILE" | tr -d '\r\n')
pypy - "$SERVER_IP" "$SERVER_PORT" "$LOG_FILE" "$RCON" <<'PY'
import sys, re
ip, port, log, rcon = sys.argv[1:5]
p = 'conf/settings.conf'
lines = open(p).read().splitlines()
out, sec = [], None
for l in lines:
    m = re.match(r'\s*\[(\w+)\]', l)
    if m: sec = m.group(1)
    if sec == 'server':
        for k, v in (('server_ip', ip), ('server_port', port), ('rcon_password', rcon), ('log_file', log)):
            if re.match(r'\s*%s\s*=' % k, l): l = '%s = %s' % (k, v)
    out.append(l)
open(p, 'w').write('\n'.join(out) + '\n')
PY
chmod 600 conf/settings.conf
# Spunky grants Head Admin to whoever types !iamgod first while no head admin exists. On a public server that is a
# takeover risk, so by default a placeholder head admin is registered (nobody can match its GUID).
if [ "$LOCK_IAMGOD" = "true" ]; then
pypy - <<'PY'
import sqlite3
c = sqlite3.connect('data.sqlite'); k = c.cursor()
k.execute('CREATE TABLE IF NOT EXISTS xlrstats (id INTEGER PRIMARY KEY NOT NULL, guid TEXT NOT NULL, name TEXT NOT NULL, ip_address TEXT NOT NULL, first_seen DATETIME, last_played DATETIME, num_played INTEGER DEFAULT 1, kills INTEGER DEFAULT 0, deaths INTEGER DEFAULT 0, headshots INTEGER DEFAULT 0, team_kills INTEGER DEFAULT 0, team_death INTEGER DEFAULT 0, max_kill_streak INTEGER DEFAULT 0, suicides INTEGER DEFAULT 0, ratio REAL DEFAULT 0, rounds INTEGER DEFAULT 0, admin_role INTEGER DEFAULT 1)')
k.execute("SELECT COUNT(*) FROM xlrstats WHERE admin_role = 100")
if k.fetchone()[0] == 0:
    k.execute("INSERT INTO xlrstats (guid, name, ip_address, admin_role) VALUES ('IAMGOD-LOCKED', 'iamgod-locked', '0.0.0.0', 100)")
    print('!iamgod locked with a placeholder head admin')
c.commit()
PY
fi
exec pypy spunky.py
