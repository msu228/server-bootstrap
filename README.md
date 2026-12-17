# server-bootstrap

Ansible provisioning for Debian and Ubuntu servers with Caddy, 3x-ui and optional UwURay.

[Русская документация](README.ru.md)

## Requirements

- Controller: Ansible Core, OpenSSH and an SSH alias with working key authentication.
- Target: Debian 13 or Ubuntu 26.04, systemd, root SSH access.
- UwURay requires x86-64.
- For HTTPS, point your domain at the server and allow inbound web traffic at the provider firewall.

Tested on Debian 13 and Ubuntu 26.04. Other versions, including Ubuntu 24.04, are not yet validated.

## Usage

```sh
git clone https://github.com/msu228/server-bootstrap.git
cd server-bootstrap
ansible-playbook -i 'myserver,' bootstrap.yml --syntax-check
ansible-playbook -i 'myserver,' bootstrap.yml -e audit_only=true
ansible-playbook -i 'myserver,' bootstrap.yml -e domain=example.com -e ssh_port=6284 -e show_panel_credentials=false
```

Configure `myserver` in `~/.ssh/config` with `User root`, the current port and identity file.
Verify the host key independently. Keep provider console access and a backup before provisioning.

Omit `ssh_port` to retain the current SSH port. Update your SSH alias after a successful migration.
Omit `domain` for an interactive prompt; `domain=''` preserves the Caddyfile.

## Features

- Package installation and optional system upgrade.
- UFW, BBR/fq, root Vim configuration.
- Authenticated SSH port migration, including supported systemd socket activation.
- Fresh SQLite 3x-ui installation with loopback HTTP and disabled subscription server.
- Optional UwURay installation with SHA-256 verification, health checks and rollback.
- Optional systemd updater timer.
- Caddy from its official stable repository, with a static placeholder and XHTTP/gRPC/panel reverse proxy routes.

## Configuration

See `defaults.yml` for all defaults. Override values using `-e`.

| Variable | Default / behavior |
|---|---|
| `ssh_port` | Unset: keep current port |
| `ssh_default_port` | 6284, fallback probe |
| `system_upgrade` | true |
| `allow_reboot` | false |
| `ufw_enabled` | true |
| `ufw_extra_ports` | [] |
| `ufw_extra_tcp_ports`, `ufw_extra_udp_ports` | [] |
| `bbr_enabled` | true |
| `xui_port` | 20655 |
| `disable_new_panel_subscriptions` | true |
| `uwuray_enabled`, `uwuray_auto_update` | true |
| `uwuray_update_interval_days` | 3 |
| `http3_enabled` | true (firewall rule) |
| `force_caddyfile`, `force_vimrc`, `force_site_index` | false |
| `test_updater_service` | false |
| `show_panel_credentials`, `save_panel_credentials` | true |

Credentials are saved locally under `~/.config/server-bootstrap/credentials` by default.
Installation credentials can become stale; never commit them or publish unredacted logs.
Use `-e show_panel_credentials=false -e save_panel_credentials=false` to suppress both outputs.

## Caddy

Edit `Caddyfile.j2` to customize generated routes. Existing custom configurations are preserved unless explicitly forced. An empty domain always preserves the configuration. Managed files are tracked by checksum. The playbook validates the generated file before replacing it and attempts to restore the backup if reload fails.

```sh
ansible-playbook -i 'myserver,' bootstrap.yml -e domain=example.com -e force_caddyfile=true -e show_panel_credentials=false
```

This replaces the entire Caddyfile, not just one site. Review existing sites first.
The template expects XHTTP on 127.0.0.1:8001 and gRPC on 127.0.0.1:8002; it does not create Xray inbounds.

## Safety and limitations

Run against one host at a time. This is a provisioning tool, not a read-only audit unless `audit_only=true` is set. Audit requires Python on the target. Ansible check mode is not supported.
Existing panels are not reinstalled, but UwURay may replace their core and restart the service. Package upgrades may restart services. UFW can affect existing services; review required ports before enabling it. Generic allow rules permit both TCP and UDP. SSH migration removes generic allow rules for the old port after verification; review custom rules separately.
SSH authentication is not changed. The supported connection model uses an OpenSSH alias and key authentication; arbitrary inventory connection overrides are not validated.
Rollback under actual SSH failure, standalone stock-Caddyfile detection and end-to-end XHTTP/gRPC traffic have not yet been tested. Upstream installers and releases are fetched dynamically; review them before production deployment.

## License

GPL-3.0-only. See [LICENSE](LICENSE). External software installed by this project retains its own licenses.
