#!/bin/sh
# Set up (or update) the database, then start the exercise API.
# Safe on every start: already-applied steps are skipped. Run ONE replica only.
set -e
cd "${SMARTMATCH_DB_DIR:-/srv/db}"
alembic upgrade head
cd "$HOME"
# Listen on IPv4 and IPv6: Railway's private network may use either.
exec python -c '
import os, socket, uvicorn
port = int(os.environ.get("PORT", "8080"))
if socket.has_dualstack_ipv6():
    s = socket.create_server(("::", port), family=socket.AF_INET6, dualstack_ipv6=True, backlog=2048)
else:
    s = socket.create_server(("0.0.0.0", port), backlog=2048)
uvicorn.Server(uvicorn.Config("smartmatch_api.main:app")).run(sockets=[s])
'
