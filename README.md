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
| `TRANSMISSION_USERNAME` | Web UI username |
| `TRANSMISSION_PASSWORD` | Web UI password |
| `DB_PASSWORD` | PostgreSQL password for Immich |
| `HOST_DATA_ROOT` | Root path for data volumes |

## Usage

### Start all services

```bash
docker compose up -d
```

### Start Immich stack only

```bash
docker compose -f docker-compose-immich.yml up -d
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
| Transmission | 9091 | BitTorrent web UI |
| Navidrome | 4533 | Music streaming |

Access each service at `http://<server-ip>:<port>` after starting.
