## Standalone Martin Service

This folder runs Martin independently from the Nest app stack.

### Files
- `Dockerfile` - Martin image wrapper.
- `docker-compose.yml` - standalone Martin service(s).
- `martin.yaml` - wells tile sources (port **3001**).
- `martin-lands.yaml` - PLSS polygons from `public.plssintersected` (port **3002**, compose profile `lands`).
- `sql/plssintersected_geom_gix.sql` - optional GiST index on `geom` for QGIS_DB.
- `.env.example` - required environment variables.

### Run
```bash
cd infra/martin
cp .env.example .env
# update MARTIN_DATABASE_URL in .env

docker compose up -d --build
```

### PLSS land tiles (second Martin)

Set `MARTIN_LANDS_DATABASE_URL` in `.env` (Postgres with `public.plssintersected`; omit `?schema=` from the URL). Apply the GiST index on QGIS_DB once:

```bash
psql "$MARTIN_LANDS_DATABASE_URL" -f sql/plssintersected_geom_gix.sql
```

Start the lands service:

```bash
docker compose --profile lands up -d --build
```

Verify:

```bash
curl http://localhost:3002/catalog
curl -sS -o /dev/null -w "%{http_code}\n" "http://localhost:3002/plss_lands/10/200/200"
```

Nginx (see `infra/nginx`) proxies **`/tiles/plss/{z}/{x}/{y}`** to `plss_lands` on port **3002**. In MapLibre, use source layer id **`plss_lands`**.

### Verify
```bash
curl http://localhost:3001/catalog
docker logs spudwire-martin-standalone --tail 30
```

Startup logs should show `Connected to PostgreSQL` and `Martin has been started on 0.0.0.0:3001`.

### 502 on `/secure/tiles/...` (nginx / dev tunnel)

Nginx proxies tiles to `host.docker.internal:3001`. If Martin used `network_mode: host` on **Docker Desktop**, it often never listens on the host port the bridge network expects, so nginx gets **502**. This compose file publishes **3001:3001** and uses `extra_hosts` so Martin can still reach Postgres on the host via `MARTIN_DATABASE_URL` (`host.docker.internal:5432`).

Ensure `MARTIN_DATABASE_URL` in `.env` is correct (user, password, DB name, port). Postgres must accept connections from Docker (e.g. listen on the host address Docker uses, not only a remote-only bind).

### Production deployment checklist

- Keep Martin private: compose now binds services to `127.0.0.1` only. Publish externally through nginx/API gateway.
- Use strong credentials and inject secrets from your deploy platform (do not commit `.env`).
- Keep TLS/auth/rate-limiting at the reverse proxy layer.
- Health checks are enabled on `/catalog`; monitor container status and restart events.
- Resource limits are set in compose (`deploy.resources`) and should be tuned for your workload.
- For PLSS tiles, ensure `public.plssintersected` has the GiST index from `sql/plssintersected_geom_gix.sql`.

Minimal production flow:

```bash
cp .env.example .env
# set strong DB credentials/hosts
docker compose up -d --build
docker compose --profile lands up -d --build
docker compose ps
```

### Stop
```bash
docker compose down
```
