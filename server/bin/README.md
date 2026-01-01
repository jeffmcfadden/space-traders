# Server Binaries

## clock

The universe clock process advances game time by running `Universe.tick` every second.

**Usage:**
```bash
bin/clock
```

**What it does:**
- Runs in a separate process from the Rails server
- Updates all celestial object orbital positions every second
- Logs progress every 10 ticks
- Handles graceful shutdown (Ctrl+C)
- Auto-recovers from errors

**For production:**
You can manage this with a process supervisor like:
- systemd
- supervisord
- Docker container
- Kubernetes pod
- Heroku clock dyno (Procfile: `clock: bin/clock`)

**Example Procfile:**
```
web: bundle exec rails server -p $PORT
clock: bin/clock
```
