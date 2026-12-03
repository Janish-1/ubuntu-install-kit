# Install checks and service enabler

Run the read-only installation checks from the repository root:

```bash
bash tests/run_tests.sh
```

The runner invokes `check_installs.sh`, which verifies commands, package
presence, relevant systemd state, and small local smoke tests, including
Python 3.13 and its virtual-environment support. It does not install, start,
stop, or enable anything. Desktop applications are checked for launchers
rather than opened. Services that are deliberately stopped are reported as
failed service checks.

To enable and start all supported, installed systemd services:

```bash
bash tests/enable_services.sh
```

The enabler lists the units it finds, then asks once before changing any
service. Answer `y` to enable them at boot and start them now. It may start
Docker, MongoDB, PostgreSQL, Redis, Snap's socket, and the available libvirt
service/socket. It offers to start XAMPP separately for the current session
and verifies that Apache and MariaDB/MySQL report as running. It does not
configure XAMPP to start at boot. It does not configure FTP, mount SMB shares,
or start Jupyter or virtual machines.
