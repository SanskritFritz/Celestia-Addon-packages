#!/usr/bin/env fish

# Build all packages in a clean chroot.

# Cache sudo first so it doesn't pollute the output.
sudo -v

# Create chroot if doesn't exist.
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

set count_skipped 0
set count_done 0
set count_failed 0
set failed_packages_list

cd packages/
for dir in */
    printf '%s' "$dir"

    # If a package already exists, skip.
    if ls "$dir" | grep --quiet 'any.pkg.tar.zst'
        echo " ... *Skip*"
        set count_skipped (math $count_skipped + 1)
        continue
    end

    cd "$dir"
    if makechrootpkg -r ~/chroot > /dev/null 2>&1
        echo " ... *Done*"
        set count_done (math $count_done + 1)
    else
        echo " ... ERROR when running 'makechrootpkg -r ~/chroot'"
        set count_failed (math $count_failed + 1)
        set -a failed_packages_list "$dir"
    end
    cd ..
end

echo
echo "Packages skipped: $count_skipped"
echo "Packages created: $count_done"
echo "Packages failed: $count_failed"
if test $count_failed -gt 0
    echo "Failed packages:"
    printf '    %s\n' $failed_packages_list
end

# Finally, the packages can be installed:
# find ./packages -maxdepth 1 -type f -name '*.pkg.tar.zst' -print0 | xargs -0 -r sudo pacman -U
