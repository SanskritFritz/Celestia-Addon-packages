#!/usr/bin/env fish

# Create a clean chroot with 'celestia-data' installed.

# Cache sudo
sudo -v

if not test -d ~/chroot
    mkdir --parents ~/chroot
    sudo mkarchroot ~/chroot/root base-devel
end
# Build and install the 'celestia-data' dependency into a clean chroot.
cd celestia-data-stub
makechrootpkg -c -r ~/chroot
sudo cp celestia-data-1-1-any.pkg.tar.zst ~/chroot/root/
sudo arch-nspawn ~/chroot/root pacman --noconfirm --upgrade /celestia-data-1-1-any.pkg.tar.zst
cd -
