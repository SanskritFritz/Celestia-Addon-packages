#!/usr/bin/env fish

# Build all packages in a clean chroot.

# Cache sudo first so it doesn't pollute the output.
sudo -v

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
    if makechrootpkg -r ~/chroot > makechrootpkg.log 2>&1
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
