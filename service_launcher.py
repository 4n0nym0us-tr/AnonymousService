#!/usr/bin/env python3
"""AnonymousService - Windows launcher (installs/removes the service)."""
import os, sys, ctypes, subprocess

APP = "AnonymousService"
BASE = os.path.dirname(os.path.abspath(__file__)) if not getattr(sys, "frozen", False) else sys._MEIPASS
WIN = os.path.join(BASE, "windows")

def is_admin():
    try:
        return ctypes.windll.shell32.IsUserAnAdmin() != 0
    except Exception:
        return False

def main():
    if sys.platform != "win32":
        print("Windows only.")
        return
    if not is_admin():
        print("Run as Administrator.")
        input("Press Enter to exit...")
        return
    print("1) Install service")
    print("2) Remove service")
    print("3) Exit")
    choice = input("Choice: ").strip()
    if choice == "1":
        subprocess.call([os.path.join(WIN, "install.cmd")], shell=True, cwd=WIN)
    elif choice == "2":
        subprocess.call([os.path.join(WIN, "remove.cmd")], shell=True, cwd=WIN)
    input("Done. Press Enter to exit...")

if __name__ == "__main__":
    main()
