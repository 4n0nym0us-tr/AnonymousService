AnonymousService - Bundled Python installers

These files allow offline installation of the Python runtime required by the
installer launchers (install.py / uninstall.py).

- windows/python-3.12.7-amd64.exe : Windows installer (run as Administrator)
- linux/Python-3.12.7.tgz         : CPython source tarball (build with ./configure && make)

Minimum required version: Python 3.6+
Recommended version: Python 3.12.7

On Windows, run the installer and enable "Add python.exe to PATH".
On Linux, most distributions already ship Python 3; use the tarball only if
you need to build from source (requires gcc, make, and -dev packages).