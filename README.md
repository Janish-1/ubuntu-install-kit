# Ubuntu Installation Kit

This project provides a set of scripts to automate the installation of essential tools on Ubuntu. The scripts check for the existence of each tool and install them if they are not already present.

## Project Structure

```
ubuntu-install-kit
├── scripts
│   ├── install_snapd.sh                # Installs snapd if missing
│   ├── install_gedit.sh                # Installs gedit if missing
│   ├── install_blueman.sh              # Installs blueman if missing
│   ├── install_vscode.sh               # Installs Visual Studio Code via Snap if missing
│   ├── install_android_studio.sh       # Installs Android Studio via Snap if missing
│   ├── install_android_cmdline_tools.sh # Installs Android SDK Command-Line Tools directly
│   ├── setup_android_sdk_path.sh       # Sets up Android SDK tools in PATH
│   ├── install_freefilesync.sh         # Downloads and installs FreeFileSync if missing
│   └── create_freefilesync_shortcut.sh # Creates a desktop shortcut for FreeFileSync
├── uninstall
│   ├── uninstall_snapd.sh              # Uninstalls snapd and all snap packages
│   ├── uninstall_python.sh             # Uninstalls Python and pip packages
│   ├── uninstall_nodejs.sh             # Uninstalls Node.js and npm
│   ├── uninstall_mysql.sh              # Uninstalls MySQL with data backup options
│   └── README.md                       # Documentation for uninstall scripts
├── critical
│   ├── install_system_monitor.sh       # Installs system monitoring tools
│   ├── setup_hdd_mount.sh              # Sets up automatic HDD mounting
│   └── system_metrics                  # System monitoring scripts
├── install_tools.sh                    # Main script to run all installation scripts
├── install_languages.sh                # Installs languages and app-development prerequisites
├── uninstall_tools.sh                  # Main script to run all uninstallation scripts
└── README.md                           # Documentation for the project
```

## Prerequisites

- You need to have `sudo` privileges to install packages.
- Ensure that your system is connected to the internet to download the necessary packages.

## Usage

### Languages and development tools

Run `install_languages.sh` to install Ubuntu's default Python alongside
Python 3.13, Node.js (through nvm),
Java/OpenJDK 17, PHP 8.4, Rust, Tauri build prerequisites, Flutter, and
Android Studio. The PHP installer uses packages.sury.org on Ubuntu Resolute
and the Ondřej PPA on Ubuntu Jammy/Noble. Each component checks whether its
required tools or packages are already present before installing missing
components. Python 3.13 is available explicitly as `python3.13`; the installer
does not replace Ubuntu's default `python3`. Create project environments with
`python3.13 -m venv .venv`. On Ubuntu releases where the configured apt
repositories do not provide Python 3.13, the installer uses the Deadsnakes PPA
for supported Ubuntu releases. Snap is installed if needed for Flutter and
Android Studio.

`install_tools.sh` installs applications, developer tools (Jupyter, Gradle,
and Composer), and databases. The language installer also installs MongoDB
for local MERN development using the existing MongoDB installation script.
That script configures the MongoDB 7.0 Jammy apt repository. React and Express
are normally installed per Node.js project, not globally by this installer.

### Installation

1. Open a terminal.
2. Navigate to the project directory:
   ```bash
   cd /path/to/ubuntu-install-kit
   ```
3. Run the tools-and-applications installer:
   ```bash
   ./install_tools.sh
   ```

To install only the programming languages and runtimes:
```bash
./install_languages.sh
```

To run the available application, language, and database installers in one
ordered pass:
```bash
./install_all.sh
```

Run the read-only install checks with:

```bash
bash tests/run_tests.sh
```

To interactively enable/start installed services, use
`bash tests/enable_services.sh`; it lists installed service units and asks for
one confirmation before enabling and starting them.
See [tests/README.md](tests/README.md) for details.

`install_all.sh` stops and reports the failed step rather than continuing after
an error. It installs official XAMPP under `/opt/lampp`, with the system PHP
8.4 common development extensions (`bcmath`, `bz2`, `curl`, `gd`, `gmp`,
`intl`, `mbstring`, `mysql`, `opcache`, `xml`, and `zip`) installed separately.
XAMPP includes its own PHP and MariaDB; the separate MySQL server installer is
skipped to avoid a database port conflict. Start XAMPP only when needed with
`sudo /opt/lampp/lampp start`.
XAMPP is intended for local development; secure it before exposing it to a network.

The installer also installs Docker Engine with Compose and QEMU/KVM with
virt-manager. Docker commands use `sudo` by default; membership in the Docker
group grants root-equivalent privileges. VM acceleration requires CPU
virtualization enabled in firmware, and new `kvm`/`libvirt` group membership
requires logging out and back in. Published Docker ports may bypass UFW rules.
Android Studio's SDK setup may need to be completed interactively after the
installer finishes.

The hardware-specific HDD setup and FTP server configuration are not run
automatically. The HDD setup uses a fixed device and edits `/etc/fstab`;
the FTP setup enables a network service. Review those scripts before running.

After installation, open Android Studio and complete its first-run Android SDK
setup. Then open a new terminal and run `flutter doctor` to check which
additional Android components Flutter needs. Create Tauri projects using the
project-local CLI rather than installing a global Tauri CLI.

For service status and manual startup instructions for XAMPP, Jupyter, Docker,
databases, and virtualization, see [RUNNING_SERVICES.md](RUNNING_SERVICES.md).

Note: `install_tools.sh` still references `scripts/install_vscode.sh`, which
is currently missing and causes that installer to stop at the VS Code step.

To run the critical setup scripts instead:
```bash
bash run_critical.sh
```

This runs `critical/run_first.sh`, `critical/install_system_monitor.sh`, and
`critical/setup_hdd_mount.sh` in that order. The HDD setup script can modify
`/etc/fstab` and mount a configured disk; review it before running.

For a one-time interactive mount that does not change `/etc/fstab`, run:
```bash
bash fix_mounting_hdd.sh
```

It lists detected partitions, lets you choose a mount folder, and uses Ubuntu's
`ntfs3` driver for NTFS disks, with `ntfs-3g` as a fallback if already installed.

To reverse the HDD mount setup:
```bash
bash critical/reverse_hdd_mount.sh
```

After confirmation, this unmounts the configured mount point if it is mounted
and removes the matching UUID entry from `/etc/fstab`, making a backup first.
It does not delete files, remove the mount-point directory, or uninstall
`ntfs-3g`.

### Uninstallation

If you need to remove tools installed by this kit:

1. Make the main uninstallation script executable:
   ```bash
   chmod +x uninstall_tools.sh
   ```
2. Run the uninstallation script:
   ```bash
   ./uninstall_tools.sh
   ```

This will execute all the individual uninstallation scripts in sequence, removing all tools that were installed.

You can also uninstall individual tools:
```bash
./uninstall/uninstall_python.sh  # Uninstall Python
./uninstall/uninstall_vscode.sh  # Uninstall VS Code
```

Each uninstall script will:
- Ask for confirmation before proceeding
- Offer data preservation options when applicable
- Clean up configuration files and dependencies

## Android SDK Command-Line Tools

The repository includes scripts to set up Android SDK Command-Line Tools for global use:

### Option 1: Install Android Studio and SDK Tools

1. Run the main installation script which includes Android Studio installation:
   ```bash
   ./install_tools.sh
   ```

2. When Android Studio launches for the first time, make sure to install:
   - Android SDK Command-Line Tools (latest)
   - Android SDK Platform-Tools
   - Android Emulator
   - Android SDK Build-Tools

3. The setup script will automatically configure your PATH to include these tools.

### Option 2: Install SDK Command-Line Tools Directly (without Android Studio)

If you don't need the full Android Studio IDE, you can install just the command-line tools:

```bash
chmod +x scripts/install_android_cmdline_tools.sh
./scripts/install_android_cmdline_tools.sh
```

This will:
1. Download the latest Android SDK Command-Line Tools
2. Install essential components (platform-tools, emulator, build-tools)
3. Configure your PATH to include all the tools

### Available Android SDK Tools

After installation, the following tools will be available from any terminal:

- `sdkmanager` - Install/update SDK components
- `avdmanager` - Create/manage Android Virtual Devices
- `adb` - Android Debug Bridge for device communication
- `emulator` - Run Android emulators
- Various build tools (aapt, dx, etc.)

## Notes

- Each script is designed to check if the respective tool is already installed before attempting to install it.
- If you encounter any issues, please check the output messages for guidance on what might have gone wrong.
- For Android SDK tools, you may need to restart your terminal or run `source ~/.bashrc` for the PATH changes to take effect.