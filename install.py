#!/usr/bin/env python3
"""AnonymousService - cross-platform installer launcher.

Detects the operating system and CPU architecture, then delegates to the
native installer (install.cmd on Windows, linux/install.sh on Linux).

Usage:
    python install.py
"""

import os
import sys
import platform
import subprocess
import shutil

APP_NAME = "AnonymousService"
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

MIN_PYTHON = (3, 6)
if sys.version_info < MIN_PYTHON:
    print(f"[{APP_NAME}] Python {MIN_PYTHON[0]}.{MIN_PYTHON[1]}+ is required (found {sys.version.split()[0]}).")
    sys.exit(1)


def is_windows():
    return platform.system().lower() == "windows"


def is_linux():
    return platform.system().lower() == "linux"


def is_admin_windows():
    try:
        import ctypes
        return ctypes.windll.shell32.IsUserAnAdmin() != 0
    except Exception:
        return False


def is_root_linux():
    return hasattr(os, "geteuid") and os.geteuid() == 0


def run_windows():
    install_cmd = os.path.join(BASE_DIR, "windows", "install.cmd")
    if not os.path.exists(install_cmd):
        print(f"[{APP_NAME}] install.cmd not found in {BASE_DIR}")
        return 1
    if not is_admin_windows():
        print(f"[{APP_NAME}] Administrator privileges required.")
        print(f"[{APP_NAME}] Please re-run this script from an elevated (Administrator) terminal,")
        print(f"[{APP_NAME}] or run install.cmd directly as Administrator.")
        return 1
    print(f"[{APP_NAME}] Launching Windows installer...")
    return subprocess.call([install_cmd], shell=True, cwd=os.path.join(BASE_DIR, "windows"))


def run_linux():
    install_sh = os.path.join(BASE_DIR, "linux", "install.sh")
    if not os.path.exists(install_sh):
        print(f"[{APP_NAME}] linux/install.sh not found in {BASE_DIR}")
        return 1
    if not is_root_linux():
        # Try to re-exec with sudo if available
        sudo = shutil.which("sudo")
        if sudo:
            print(f"[{APP_NAME}] Not root; re-running with sudo...")
            return subprocess.call([sudo, "bash", install_sh])
        print(f"[{APP_NAME}] Root privileges required. Run: sudo python3 install.py")
        return 1
    # Ensure bash is available
    bash = shutil.which("bash") or "/bin/bash"
    print(f"[{APP_NAME}] Launching Linux installer...")
    os.chmod(install_sh, 0o755)
    return subprocess.call([bash, install_sh])


def main():
    print(f"=== {APP_NAME} installer launcher ===")
    print(f"OS: {platform.system()} {platform.release()}")
    print(f"Architecture: {platform.machine()}")
    print(f"Base directory: {BASE_DIR}")
    print()

    if is_windows():
        return run_windows()
    if is_linux():
        return run_linux()

    print(f"[{APP_NAME}] Unsupported operating system: {platform.system()}")
    print(f"[{APP_NAME}] Supported: Windows, Linux")
    return 1


if __name__ == "__main__":
    sys.exit(main())
