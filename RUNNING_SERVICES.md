# Running installed services

This guide covers background services and interactive tools installed by
`install_all.sh`. It describes what the installer configures; it does not
confirm which services are currently installed or running on a particular
machine.

## Services configured to start automatically

The installers enable and start these services when they install them:

| Service | Unit | Notes |
| --- | --- | --- |
| Docker Engine | `docker.service` | Docker commands use `sudo` unless Docker group access is deliberately configured. |
| MongoDB | `mongod.service` | The MongoDB server; MongoDB Compass is a separate desktop client. |
| PostgreSQL | `postgresql.service` | Local PostgreSQL server. |
| Redis | `redis-server.service` | Local Redis server. |
| Virtualization | `libvirtd.service`, or `virtqemud.socket` and optionally `virtnetworkd.socket` | The installer enables the unit(s) available on the system. Virtual machines themselves do not automatically start. |
| Snap | `snapd.socket` | Socket-activated Snap support, rather than a service you normally start manually. |

These are configured to start at boot when the installer actually installs
them. Some installers skip setup when they detect an existing installation, so
check the service state if one is not running or enabled.

Check a service without changing its state:

```bash
systemctl is-active docker
systemctl is-enabled docker
```

Replace `docker` with `mongod`, `postgresql`, or `redis-server` to check the
other services. `inactive` means it is not running now; `disabled` means it is
not configured to start automatically. If you want to start one for the
current session:

```bash
sudo systemctl start docker
```

To enable it at boot and start it now:

```bash
sudo systemctl enable --now docker
```

Replace `docker` with the relevant unit name. For virtualization, use the unit
available on your system: `libvirtd.service` on some systems, or
`virtqemud.socket` (and, if needed, `virtnetworkd.socket`) on others. Check
virtualization readiness with:

```bash
test -e /dev/kvm && echo "KVM device available" || echo "KVM device unavailable"
virt-manager
```

If the installer added your user to the `kvm` or `libvirt` group, log out and
back in before expecting the new group membership to apply. CPU virtualization
must also be enabled in firmware or the host environment.

## Start manually when needed

### XAMPP (Apache and MariaDB)

XAMPP is not configured as an automatically starting system service. Start its
stack only when needed:

```bash
sudo /opt/lampp/lampp start
sudo /opt/lampp/lampp status
sudo /opt/lampp/lampp stop
```

XAMPP includes MariaDB; the separate MySQL server installer is not run by
`install_all.sh`. Starting XAMPP may conflict with another web server using
ports 80/443 or a MySQL-compatible server using port 3306.

### Jupyter Notebook

Jupyter is a user-run application, not a background service configured by this
installer. Start it in a terminal:

```bash
jupyter-notebook
```

Keep that terminal open while using it; press `Ctrl+C` there to stop it.

### Virtual machines

The libvirt service/socket is enabled, but individual virtual machines are not
configured to start automatically. Open the manager when you want to use VMs:

```bash
virt-manager
```

Configure VM autostart separately in the manager if desired.

## Other items that are not services

- SQLite is a database library/CLI; it does not run as a server daemon.
- MongoDB Compass, Android Studio, qBittorrent, and the other desktop
  applications are launched from the applications menu (or their documented
  command), not started as system services.
- SMB packages provide tools to access and mount Windows/Samba shares. They do
  not configure a Samba file server or automatically mount a share.
- Docker starts its engine, but individual containers only restart
  automatically if their container restart policy is configured.
- The FTP setup and hardware-specific HDD mounting scripts are not run by
  `install_all.sh`.
