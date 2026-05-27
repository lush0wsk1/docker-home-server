# Docker Home Server

Docker Compose setup for a home server running:

- [Immich](https://immich.app/) — Self-hosted photo/video backup
- [Transmission](https://transmissionbt.com/) — BitTorrent client
- [Navidrome](https://www.navidrome.org/) — Self-hosted music streaming

## Prerequisites

- [Docker](https://docs.docker.com/engine/install/)
- [Docker Compose](https://docs.docker.com/compose/install/) (V2, included with Docker Desktop)

## Setup

```bash
# Clone the repo
git clone git@github.com:lush0wsk1/docker-home-server.git
cd docker-home-server

# Create environment file from template
cp .env.example .env

# Edit .env with your settings
nano .env
```

### Minimum required changes in `.env`

| Variable | Description |
|---|---|
| `TRANSMISSION_USERNAME` | Transmission Web UI username |
| `TRANSMISSION_PASSWORD` | Transmission Web UI password |
| `IMMICH_DB_PASSWORD` | PostgreSQL password for Immich |
| `TRANSMISSION_DATA_ROOT` | Root path for Transmission data volumes |
| `IMMICH_API_KEYS` | Comma-separated `api_key:subfolder` entries for Google Takeout import — one per Immich user |
| `IMMICH_TAKEOUT_SOURCE` | Path to Google Takeout folder (zip or extracted) for auto-import |

## Usage

### Start all services

```bash
docker compose up -d
```

### Start Immich stack only

```bash
docker compose -f docker-compose-immich.yml up -d
```

This starts Immich server, ML, Redis, and PostgreSQL. It also starts the `immich-go-cron` service, which automatically imports Google Takeout files on a configurable schedule (default: every minute for testing, change `CRON_SCHEDULE` in `docker-compose-immich.yml` to `0 */12 * * *` for production).

### Build and start immich-go-cron separately

```bash
docker compose -f docker-compose-immich.yml up -d --build immich-go-cron
```

### Stop services

```bash
docker compose down
```

### View logs

```bash
docker compose logs -f
```

## Services

| Service | Port | Description |
|---|---|---|
| Immich | 2283 | Photo/video backup |
| Immich-go-cron | — | Cron-based Google Takeout auto-import into Immich |
| Transmission | 9091 | BitTorrent web UI |
| Navidrome | 4533 | Music streaming |

Access each service at `http://<server-ip>:<port>` after starting.

## Google Takeout Import

The `immich-go-cron` service periodically scans a Google Takeout folder (zips or extracted) and imports new media into your Immich server, preserving albums, metadata, and dates. Duplicate files are automatically skipped.

### How it works

1. The container runs `immich-go upload from-google-photos` on the configured schedule
2. It connects to the Immich server via the internal Docker network (`http://immich-server:2283`)
3. Google Takeout JSON metadata is parsed → albums, dates, descriptions, and people tags are preserved
4. Already-imported files (matching by hash) are skipped automatically
5. The cron schedule can be changed via the `CRON_SCHEDULE` env var in `docker-compose-immich.yml`

### Configuration

Set these in `.env`:

| Variable | Description |
|---|---|
| `IMMICH_API_KEYS` | Comma-separated `api_key:subfolder` entries — one per Immich user. See [Multi-User Import](#multi-user-import) below. |
| `IMMICH_TAKEOUT_SOURCE` | Host path to your Google Takeout folder (e.g., `./data/takeout` or `/mnt/usb_disk/takeout`) |

### Multi-User Import

To import Google Takeout data for multiple Immich users, set `IMMICH_API_KEYS` in `.env` with `api_key:subfolder` entries:

```
IMMICH_API_KEYS=key_for_user1:lushowski,key_for_user2:another_user
```

Each entry runs `immich-go` against `$IMMICH_TAKEOUT_SOURCE/<subfolder>`. Organize your takeout data as:

```
./data/takeout/
  lushowski/       <-- Google Takeout data for user 1
  another_user/    <-- Google Takeout data for user 2
```
