#!/usr/bin/env python3
"""AnonymousService - cross-platform uninstaller launcher."""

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
    remove_cmd = os.path.join(BASE_DIR, "windows", "remove.cmd")
    if not os.path.exists(remove_cmd):
        print(f"[{APP_NAME}] remove.cmd not found in {BASE_DIR}")
        return 1
    if not is_admin_windows():
        print(f"[{APP_NAME}] Administrator privileges required.")
        return 1
    print(f"[{APP_NAME}] Launching Windows uninstaller...")
    return subprocess.call([remove_cmd], shell=True, cwd=os.path.join(BASE_DIR, "windows"))


def run_linux():
    remove_sh = os.path.join(BASE_DIR, "linux", "remove.sh")
    if not os.path.exists(remove_sh):
        print(f"[{APP_NAME}] linux/remove.sh not found in {BASE_DIR}")
        return 1
    if not is_root_linux():
        sudo = shutil.which("sudo")
        if sudo:
            print(f"[{APP_NAME}] Not root; re-running with sudo...")
            return subprocess.call([sudo, "bash", remove_sh])
        print(f"[{APP_NAME}] Root privileges required. Run: sudo python3 uninstall.py")
        return 1
    bash = shutil.which("bash") or "/bin/bash"
    print(f"[{APP_NAME}] Launching Linux uninstaller...")
    os.chmod(remove_sh, 0o755)
    return subprocess.call([bash, remove_sh])


def main():
    print(f"=== {APP_NAME} uninstaller launcher ===")
    print(f"OS: {platform.system()} {platform.release()}")
    print(f"Architecture: {platform.machine()}")
    print()

    if is_windows():
        return run_windows()
    if is_linux():
        return run_linux()

    print(f"[{APP_NAME}] Unsupported operating system: {platform.system()}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
