# health

Host health checks that Beszel alerts on.

| Check | How | Beszel alert |
|---|---|---|
| Disk health | `smartd` self-tests (short daily, long weekly); Beszel reads SMART | SMART (WARNING/FAILED) |
| Data disk | `homelab-storage-check.timer` every 5 min: mounted, read-write, writable, no kernel I/O errors | Systemd services failed |

The check unit fails (exit 1) when something is wrong and recovers on the next good run.

```bash
make host ARGS="--tags health"
systemctl list-timers 'homelab-*'
journalctl -u homelab-storage-check -n 20
```

Values: `health_storage_mount_point`, `health_storage_interval`, `health_smartd_schedule`, `health_smartd_temperature`.
