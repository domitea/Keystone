# Keystone

Centralized network device management — MikroTik and Linux/PFsense routers, multi-site awareness.

Think **The Foreman** meets **UniFi Cloud Key** — but for heterogeneous networks.

## Features (v0.1)

- 🎨 DaisyUI admin panel (light/dark theme)
- 🔐 Multi-user auth (Devise)
- 📍 Sites — physical locations
- 🖥️ Devices — MikroTik (REST API), Linux/PFsense (SSH)
- 🔗 Links — WireGuard, IPSEC, OpenVPN, GRE between sites
- 🌐 Networks — VLAN awareness
- 🔄 Auto-fallback — MikroTik tries REST, falls back to SSH
- 🧪 Test VM — MikroTik CHR in QEMU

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
│   └── views/            # DaisyUI (Tailwind + daisyUI 4)
├── vm/                   # Test VM scripts
│   ├── start.sh          # Launch CHR via QEMU/KVM
│   └── chr-test.qcow2    # MikroTik CHR 7.15.3 image
└── db/                   # SQLite (MVP), PostgreSQL planned
```

## Device Connectors

| Type | Primary | Fallback |
|------|---------|----------|
| MikroTik | REST API (RouterOS 7) | SSH |
| Linux Router | SSH (`ip`, `iptables`, `wg`) | — |
| PFsense | SSH (`pfctl`, `ifconfig`) | — |

## Tech Stack

- Ruby 3.1+ / Rails 7.2
- DaisyUI 4 (Tailwind CSS)
- Hotwire (Turbo + Stimulus)
- SQLite (development)
- net-ssh (Linux/PFsense)
- MikroTik REST API (native Net::HTTP)

## Roadmap

- [ ] Background auto-polling (Solid Queue)
- [ ] Configuration push (not just read)
- [ ] Linux router agent (CoAP-ready binary)
- [ ] Pseudo-SaaS gateway (on-prem + cloud tunnel)
- [ ] PostgreSQL, Sidekiq, production deploy
- [ ] IP range overlap detection
- [ ] Network topology visualization

## License

MIT
