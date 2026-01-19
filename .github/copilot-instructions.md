# AI Coding Agent Instructions for Mini-SI d'Entreprise

## Project Overview

This is a **containerized enterprise information system** (Mini-SI) built with Docker Desktop. It's an 11-service microservices architecture designed for training, development, and small business deployments. All services are orchestrated via `docker-compose.yml` with environment-based configuration in `.env`.

## Architecture & Service Boundaries

### Core Infrastructure Layer
- **PostgreSQL 15** (`services/postgresql/`): Primary relational database, initialized via `services/postgresql/init/01-init.sql`
- **Redis 7** (`services/redis/`): Distributed cache with RDB persistence at `shared/data/redis/dump.rdb`
- Both services are health-checked before dependents start
- **Data persistence**: All data stored in `shared/data/` (volumes, not lost on container stop)

### Frontend Services
- **Web Intranet** (`services/web-intranet/`): PHP 8.2/Apache2 portal at port 8080
  - Connects to PostgreSQL & Redis via environment variables
  - Entry point: `src/index.php` (displays service status dashboard)
  - Config: Apache in `apache/000-default.conf`, PHP in `apache/php.ini`
- **API Métiers** (`services/api-metiers/`): Node.js 18 REST API on port 3000
  - Uses Express.js with PostgreSQL (`pg` module) and Redis (`redis` module)
  - Dependencies: helmet, morgan, cors, compression
  - Scripts in `package.json`: `start` (prod), `dev` (nodemon), `test` (jest)

### Supporting Services
- **Roundcube Webmail** (port 8081): IMAP/SMTP client, connects to Postfix/Dovecot + PostgreSQL
- **Nextcloud** (port 8082): File sharing with separate PostgreSQL database
- **Nginx** (ports 80, 443): Reverse proxy and static asset caching
- **Postfix/Dovecot** (`services/postfix-dovecot/`): Mail server with init.sh script
- **Bind9** (`services/bind9/`): DNS server with zone file `db.entreprise.local`
- **Kea DHCP** (`services/kea-dhcp/`): Dynamic IP assignment (optional/commented in compose)
- **Asterisk** (`services/asterisk/`): VoIP/telephony on port 5060 (optional/commented)

### Network Topology
All services connected via `minisi-network` bridge (172.20.0.0/16). Service discovery uses container hostnames from `docker-compose.yml` `hostname:` fields. Pattern: `{service}.entreprise.local` → accessible from other containers as `{service}` (e.g., `postgresql`, `redis`).

## Critical Developer Workflows

### Docker Lifecycle
```bash
# Start all services (production config)
docker-compose up -d

# Start minimal config (basic services only)
docker-compose -f docker-compose-basic.yml up -d

# View all services
docker-compose ps
docker stats

# Stop without removing volumes (safe)
docker-compose stop

# Full teardown (⚠️ volumes lost!)
docker-compose down -v

# View logs in follow mode
docker-compose logs -f api-metiers
docker logs -f minisi-postgresql

# Access container shell
docker-compose exec api-metiers bash
docker-compose exec postgresql psql -U admin -d entreprise_db
docker-compose exec redis redis-cli -a RedisPass456!@
```

### Configuration Management
- **Master config**: `.env` file (77 environment variables)
- **Default values** in docker-compose.yml use `${VAR_NAME:-fallback}` syntax
- **Example credentials in `.env`**:
  - PostgreSQL: `admin` / `SecurePass123!@`
  - Redis: password `RedisPass456!@`
  - Nextcloud: `nextadmin` / `NextcloudPass123!@`
  - Domain: `entreprise.local`
- **Override configs**: `docker-compose.override.yml` (git-ignored) for local dev changes only

### Database Initialization
PostgreSQL automatically executes SQL files in `services/postgresql/init/` on first container start. To modify schema:
1. Edit `services/postgresql/init/01-init.sql`
2. Run `docker-compose down -v` (⚠️ destroys old database)
3. Run `docker-compose up -d`

Database name: `entreprise_db` (set via `POSTGRES_DB` env var).

### Build & Deployment
Custom Dockerfiles exist for: `services/web-intranet/`, `services/api-metiers/`, `services/postfix-dovecot/`, `services/asterisk/`
```bash
# Rebuild specific service after code changes
docker-compose build api-metiers
docker-compose up -d api-metiers

# Full rebuild without cache
docker-compose build --no-cache
```

Deployment script: `scripts/deploy.sh` — checks Docker, .env, builds, starts, health checks.

## Project-Specific Conventions & Patterns

### Environment Variable Convention
All services read from `.env` at startup. No hardcoded credentials ever.
```yaml
environment:
  DB_HOST: postgresql        # Service hostname, not localhost
  DB_USER: ${POSTGRES_USER}  # Always from .env
  DB_PASSWORD: ${POSTGRES_PASSWORD}
  REDIS_HOST: redis          # Container network hostname
```

### Logging & Monitoring
- No centralized logging system; use `docker logs` and `docker-compose logs`
- Health checks: PostgreSQL and Redis use 10s interval, 5 retries
- Container status: `docker-compose ps` shows "Up (healthy)" or "Up"
- Service availability: Check health logs with `docker logs minisi-postgresql`

### Service Dependencies
**Critical**: Always use `condition: service_healthy`, not `condition: service_started`
```yaml
depends_on:
  postgresql:
    condition: service_healthy  # Wait for DB readiness
  redis:
    condition: service_healthy
```
Without this, services may crash connecting to databases still initializing.

### Volume Mounts
- **Data persistence**: `./shared/data/{postgresql,redis}` → `/var/lib/postgresql/data`, `/data`
- **Code volumes**: `./services/{service}/src` → `/app/src` or `/var/www/html` (live reload on edit)
- **Config volumes**: `./services/{service}/config` → `/etc/postfix/`, `/etc/bind/` (read-only `:ro`)

### File Organization
```
services/{service}/
├── Dockerfile              # Build definition
├── package.json           # Node.js dependencies (if applicable)
├── src/                   # Source code (mounted into container)
└── config/                # Configuration files (mail, DNS, etc.)

shared/
├── data/                  # Persistent volumes (git-ignored)
│   ├── postgresql/
│   ├── redis/
│   ├── bind9/
│   └── asterisk/
├── files/                 # Shared file storage
└── mail/                  # Mail user directories

scripts/
├── deploy.sh              # Automated deployment
├── backup.sh              # Database + files backup
└── maintenance.sh         # Interactive maintenance menu
```

## Integration Points & External Dependencies

### Database Connections
All services connect to PostgreSQL using pattern:
```
postgresql://{user}:{password}@postgresql:5432/entreprise_db
```
- **Host**: Use `postgresql` (Docker Compose service name), not `localhost`
- **Port**: 5432 (internal)
- **Default credentials**: `admin` / `SecurePass123!@`
- **Database**: `entreprise_db`

### Redis Caching
Used by web intranet, API, and Nextcloud:
```
redis://redis:6379 with AUTH {password}
```
- **Host**: `redis` (service name)
- **Password**: `${REDIS_PASSWORD}` from .env
- **Persistence**: RDB snapshot at `shared/data/redis/dump.rdb`
- **Expiry**: Configure per service

### Mail Services
**Postfix/Dovecot integration:**
- IMAP/POP3: port 143 (internal), 993 (TLS)
- SMTP: port 25 (internal), 587 (TLS)
- Config files: `services/postfix-dovecot/config/{main.cf, dovecot.conf, master.cf}`
- Mailboxes: `shared/mail/` (persistent volume)

### DNS & Domain
- **Zone file**: `services/bind9/db.entreprise.local`
- **Service access**: `{service}.entreprise.local` (configured via `hostname:` in compose)
- **External access**: Use localhost + port (e.g., `localhost:8080`, `localhost:3000`)
- **DNS config**: `services/bind9/named.conf`

## When Making Code Changes

### Modifying Services
1. **Edit source code**: Changes in `services/{service}/src/` reflect on container restart
2. **Update dependencies** (Node.js): Modify `package.json`, then `docker-compose build api-metiers`
3. **Database schema**: Add SQL to `services/postgresql/init/01-init.sql`, then `docker-compose down -v && docker-compose up -d`
4. **Configuration**: Update `.env`, then `docker-compose restart` or `docker-compose up -d`

### Testing & Debugging
- **Unit tests**: `docker-compose exec api-metiers npm test`
- **Service logs**: `docker-compose logs -f {service-name}` or `docker logs -f minisi-{service}`
- **Container shell**: `docker-compose exec {service} bash`
- **Database inspection**: `docker-compose exec postgresql psql -U admin -d entreprise_db`
- **Redis inspection**: `docker-compose exec redis redis-cli -a RedisPass456!@`

### Common Pitfalls
- ❌ **Modifying `shared/data/` directly**: Use `docker-compose exec` or clients instead
- ❌ **Using `localhost` for inter-service communication**: Use container hostnames (e.g., `postgresql`, not `localhost:5432`)
- ❌ **Forgetting `service_healthy` condition**: Services will crash on startup
- ❌ **Hardcoding credentials**: Always use `${VAR_NAME}` from `.env`
- ❌ **Port conflicts**: Check `netstat -ano | findstr :8080` on Windows; adjust `*_PORT` in `.env`

## Files to Know

### Primary Documentation
- **[README.md](../README.md)** — Comprehensive guide with architecture diagrams
- **[docker-compose.yml](../docker-compose.yml)** — Source of truth for service config, volumes, networks
- **[.env](../.env)** — All credentials and port mappings (77 variables)

### Quick Reference
- **[QUICK_REFERENCE.md](../QUICK_REFERENCE.md)** — Command cheat sheet
- **[TROUBLESHOOTING.md](../TROUBLESHOOTING.md)** — Solutions for port conflicts, Docker issues, connectivity
- **[IMPLEMENTATION_GUIDE.md](../IMPLEMENTATION_GUIDE.md)** — Deployment and integration walkthrough
- **[API-USAGE.md](../API-USAGE.md)** — REST API examples and endpoint documentation

## Workspace Organization

### Documentation Files (40+)
**Use only the files listed above.** Ignore iteration artifacts:
- `DEMARRAGE_*.md`, `VALIDATION_*.md`, `STATUS_*.md`, `SESSION_*.md` — these are superseded versions
- Multiple `docker-compose-*.yml` variants exist (`basic`, `min`, `minimal`, `simple`, `working`) — use main `docker-compose.yml` unless specifically needing minimal setup

### Git-Ignored Paths (never commit)
```
shared/data/                  # PostgreSQL, Redis data
shared/mail/                  # User mailboxes
backup/                       # Backup archives
.env                          # Environment overrides
docker-compose.override.yml   # Local dev overrides
```

### Development vs. Production
- **Local Development**: Use `docker-compose.override.yml` for changes, not `.env`
- **Production**: Configure via `.env` only; never use overrides
- **Testing Changes**: Create `.override.yml` instead of modifying `.env`

### Critical Patterns to Always Follow
1. **Service discovery**: Use container hostname (e.g., `postgresql`), never `localhost:port`
2. **Health checks**: Always use `condition: service_healthy` for dependencies
3. **Credentials**: All via `${VAR_NAME}` from `.env`; never hardcoded
4. **Volume access**: Use `docker-compose exec`; never modify `shared/data/` directly
5. **Compose files**: Don't mix multiple files (except `.override.yml`)

### Common Mistakes to Avoid
- ❌ Assuming standard Docker networking (services use custom hostnames)
- ❌ Modifying persistent data on the host filesystem
- ❌ Using `service_started` instead of `service_healthy` for dependencies
- ❌ Running multiple docker-compose files without override pattern
- ❌ Debugging network issues without checking service hostnames first
