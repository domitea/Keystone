# Keystone

Centralized network device management — MikroTik, Linux, and PFsense routers, multi-site awareness.

Think **The Foreman** meets **UniFi Cloud Key** — but for heterogeneous networks.

## Features

- 🎨 DaisyUI admin panel (light/dark theme)
- 🔐 Multi-user auth (Devise) with multi-tenant organizations
- 📍 Sites — physical locations with device grouping
- 🖥️ Devices — MikroTik (REST API), Linux/PFsense (SSH)
- 🔗 Links — WireGuard, IPSEC, OpenVPN, GRE between sites
- 🌐 Networks — VLAN-aware subnets with IP range overlap detection
- 📊 Live interface monitoring — real-time traffic graphs via SSE
- 🧪 Test VM — MikroTik CHR in QEMU for development
- 🤖 Agent-ready architecture — lightweight CoAP agents for Linux routers

## Quick Start

```bash
# Install dependencies
bundle install
yarn install

# Build assets
yarn build:css
yarn build

# Setup database
rails db:setup

# Start dev server
bin/rails server
```

## Test VM (MikroTik CHR)

```bash
# Download and start
cd vm && ./start.sh

# Port mappings
# localhost:2280 → VM HTTP (REST API)
# localhost:2222 → VM SSH (admin / no password)
```

## Architecture

```
cloud-key/
├── app/
│   ├── models/           # Organization, Site, Device, Credential, Link, Network
│   ├── services/
│   │   ├── mikrotik/     # RouterOS 7 REST API client
│   │   └── ssh/          # Universal SSH client (Linux, FreeBSD)
│   ├── controllers/      # REST + SSE streaming endpoints
│   └── views/            # DaisyUI (Tailwind + daisyUI 4)
├── vm/                   # Test VM scripts
└── db/                   # Database migrations + schema
```

## Device Connectors

| Type | Primary | Fallback |
|------|---------|----------|
| MikroTik | REST API (RouterOS 7) | SSH |
| Linux Router | SSH (`ip`, `iptables`, `wg`) | CoAP agent |
| PFsense | SSH (`pfctl`, `ifconfig`) | — |

## Agent Architecture

This project is designed to eventually run a **lightweight on-prem agent** on Linux routers. The agent handles local network discovery, metric collection, and configuration without requiring centralized polling.

### Why agents?

| Problem | Solution |
|---------|----------|
| Central polling doesn't scale | Agents push data, Keystone pulls from agents |
| NAT/firewall traversal | Agents initiate outbound connection to Keystone |
| Offline resilience | Agents buffer metrics locally, sync when reconnected |
| Auto-discovery | Agents find neighboring devices via LLDP/ARP/subnet scan |

### Protocol

Agents communicate with Keystone over **CoAP** (Constrained Application Protocol) — a lightweight UDP-based protocol ideal for M2M/IoT scenarios:

- **Observe** — agents push state changes (no polling)
- **Low overhead** — binary format, minimal RAM/CPU footprint
- **Built-in discovery** — CoAP resource discovery via `/.well-known/core`

### Roadmap

- [ ] Background auto-polling (Solid Queue)
- [ ] Configuration push (not just read)
- [ ] Linux router agent (CoAP-ready binary)
- [ ] Pseudo-SaaS gateway (on-prem + cloud tunnel)
- [ ] PostgreSQL, Sidekiq, production deploy
- [ ] Network topology visualization
- [ ] Agent auto-registration and key exchange

## Tech Stack

- Ruby 3.1+ / Rails 7.2
- DaisyUI 4 (Tailwind CSS)
- Hotwire (Turbo + Stimulus)
- SQLite (development), PostgreSQL (production)
- net-ssh (Linux/PFsense)
- MikroTik REST API
- CoAP (agent communication)

## License

MIT