# firewall

ufw with incoming denied by default. Open:

| Port | From | For |
|---|---|---|
| 22/tcp | any | SSH |
| 80, 443/tcp | any | Traefik |
| 6443/tcp | LAN, tailnet | k3s API |
| 41641/udp | any | Tailscale |
| 5353, 1900/udp | LAN | Home Assistant discovery |
| all | 10.42.0.0/16, 10.43.0.0/16 | k3s pods/services |

Add more with `firewall_extra_rules`.
