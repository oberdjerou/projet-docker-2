# Troubleshooting Guide

## Common Issues and Solutions

### 1. Docker not running

**Error:**
```
Cannot connect to Docker daemon at unix:///var/run/docker.sock
```

**Solution:**
- Windows/Mac: Start Docker Desktop
- Linux: `sudo systemctl start docker`
- Check: `docker --version`

---

### 2. Port already in use

**Error:**
```
bind: address already in use
```

**On Windows (PowerShell):**
```powershell
# Find process using port 8080
netstat -ano | findstr :8080

# Get process name
tasklist | findstr PID_NUMBER

# Kill process (if not needed)
taskkill /PID PID_NUMBER /F
```

**On Linux/Mac:**
```bash
# Find process
lsof -i :8080

# Kill process
kill -9 PID_NUMBER
```

**Or change port in .env:**
```env
WEB_PORT=8888
API_PORT=3001
```

---

### 3. Service fails to start

**Check logs:**
```bash
docker-compose logs postgresql
docker-compose logs api-metiers
```

**Common causes:**
- Insufficient disk space
- Insufficient RAM
- Missing configuration files
- Wrong permissions

**Solution:**
```bash
# Check resources
docker stats

# Free up disk space
docker system prune -a

# Check permissions
chmod +x scripts/*.sh
chmod 644 .env
```

---

### 4. Database connection refused

**Error:**
```
FATAL: remaining connection slots are reserved for non-replication superuser connections
```

**Solution:**
```bash
# Check PostgreSQL is running
docker-compose exec postgresql pg_isready

# Check credentials in .env
grep POSTGRES .env

# Restart PostgreSQL
docker-compose restart postgresql
```

---

### 5. Redis connection timeout

**Error:**
```
Redis::PhpRedisPool::get: Operation timed out
```

**Solution:**
```bash
# Check Redis is running
docker-compose exec redis redis-cli ping

# Check password is correct
docker-compose exec redis redis-cli -a YOUR_PASSWORD ping

# Restart Redis
docker-compose restart redis

# Check logs
docker-compose logs redis
```

---

### 6. API endpoints not responding

**Error:**
```
curl: (7) Failed to connect
```

**Solution:**
```bash
# Check API container is running
docker-compose ps api-metiers

# Check logs
docker-compose logs api-metiers

# Test directly
docker-compose exec api-metiers curl http://localhost:3000/health

# Restart API
docker-compose restart api-metiers
```

---

### 7. Cannot access services from browser

**Check:**
1. Service is running: `docker-compose ps`
2. Port is correct in .env and browser
3. Firewall allows the port
4. Docker Desktop is running

**Solution:**
```bash
# Test connectivity
curl http://localhost:8080

# If curl works but browser doesn't, try:
# - Clear browser cache
# - Use incognito window
# - Try different browser
```

---

### 8. Out of memory

**Error:**
```
Container exited with code 137
```

**Solution:**
```bash
# Check memory usage
docker stats

# Increase Docker memory limit
# Windows/Mac: Docker Desktop Settings → Resources → Memory
# Minimum: 8GB RAM
# Recommended: 16GB RAM

# Or reduce service count
# Edit docker-compose.yml to disable unused services
```

---

### 9. Disk space full

**Error:**
```
no space left on device
```

**Solution:**
```bash
# Check disk usage
df -h

# Clean Docker
docker system prune -a

# Remove old backups
rm backup/minisi_backup_old_*.tar.gz

# Clean volumes
docker volume prune
```

---

### 10. Network connectivity between containers

**Error:**
```
Cannot resolve hostname 'postgresql'
```

**Solution:**
```bash
# Check network exists
docker network ls

# Verify network configuration
docker network inspect minisi-network

# Test connectivity
docker-compose exec api-metiers ping postgresql

# Check DNS resolution
docker-compose exec api-metiers nslookup postgresql
```

---

## Performance Issues

### Slow API responses

```bash
# Check PostgreSQL query performance
docker-compose exec postgresql psql -U admin -d entreprise_db
\d+           # Show tables with size
EXPLAIN ANALYZE SELECT * FROM employees;

# Add indexes
docker-compose exec postgresql psql -U admin -d entreprise_db << EOF
CREATE INDEX idx_employees_dept ON employees(department_id);
CREATE INDEX idx_tasks_project ON tasks(project_id);
EOF
```

### High CPU usage

```bash
# Check which container uses CPU
docker stats

# Check container logs
docker-compose logs container-name

# Profile code
docker-compose exec api-metiers node --prof server.js
```

### High memory usage

```bash
# Check memory by container
docker stats

# Adjust limits in docker-compose.yml
deploy:
  resources:
    limits:
      memory: 512M
```

---

## Debugging

### Enable debug mode

```bash
# Update .env
DEBUG_MODE=true
LOG_LEVEL=debug

# Restart services
docker-compose restart
```

### Verbose logs

```bash
# API Node.js
docker-compose logs -f api-metiers | grep -E "ERROR|WARN|DEBUG"

# PostgreSQL
docker-compose logs -f postgresql | grep -E "ERROR|FATAL"

# All containers
docker-compose logs --timestamps -f
```

### Interactive debugging

```bash
# PostgreSQL
docker-compose exec postgresql psql -U admin -d entreprise_db

# Node.js shell
docker-compose exec api-metiers node

# Bash shell
docker-compose exec api-metiers bash
docker-compose exec postgresql bash
```

---

## Configuration Issues

### Wrong domain

**Solution:**
```env
# Update .env
DOMAIN=mydomain.local

# Restart all
docker-compose restart
```

### SSL certificate errors

**Solution:**
```bash
# Generate self-signed certificate
openssl req -x509 -newkey rsa:4096 -nodes \
    -out services/nginx/ssl/cert.pem \
    -keyout services/nginx/ssl/key.pem \
    -days 365

# Set permissions
chmod 600 services/nginx/ssl/key.pem
chmod 644 services/nginx/ssl/cert.pem

# Restart Nginx
docker-compose restart nginx
```

### DNS resolution issues

**Check Bind9:**
```bash
# Test DNS
nslookup entreprise.local 127.0.0.1

# Or
dig @127.0.0.1 entreprise.local

# Inside container
docker-compose exec api-metiers nslookup postgresql.entreprise.local bind9
```

---

## Backup and Restore

### Backup failed

```bash
# Manual backup
docker-compose exec -T postgresql pg_dump -U admin entreprise_db > backup.sql
docker cp minisi-redis:/data/dump.rdb backup/redis.rdb
```

### Restore from backup

```bash
# Stop services
docker-compose down

# Restore PostgreSQL
docker-compose exec postgresql psql -U admin < backup.sql

# Restore files
cp -r backup/files/* shared/files/

# Restart
docker-compose up -d
```

---

## Getting Help

### Collect diagnostic information

```bash
#!/bin/bash
echo "=== Docker Info ==="
docker version
docker-compose version

echo "=== Docker Images ==="
docker images | grep minisi

echo "=== Running Containers ==="
docker-compose ps

echo "=== Services Status ==="
docker-compose ps

echo "=== Disk Space ==="
df -h

echo "=== Memory Usage ==="
docker stats --no-stream

echo "=== System Logs ==="
docker-compose logs --tail=100 > logs.txt

echo "Diagnostics saved to logs.txt"
```

### When reporting issues

Include:
1. Output of diagnostic script above
2. `.env` file (without passwords)
3. `docker-compose.ps` output
4. Service logs (last 100 lines)
5. Error messages (complete)
6. Steps to reproduce

---

## Getting Support

- 📖 Read [README.md](README.md)
- 🔍 Search [Issues](https://github.com/yourproject/issues)
- 💬 Create detailed issue report
- 📧 Contact project maintainers

---

Last updated: 2024-01-18
