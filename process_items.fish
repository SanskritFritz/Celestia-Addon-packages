#!/usr/bin/env fish

# Sanitize title for pkgname.
# argv[1]: Title
function sanitize
    set --local name "$argv[1]"

    # Some special unicode char replacements
    set name (printf '%s' "$name" | sed --regexp-extended '
        s|₁|1|g; s|₀|0|g; s|₂|2|g; s|₃|3|g; s|₄|4|g; s|₅|5|g; s|₆|6|g; s|₇|7|g; s|₈|8|g; s|₉|9|g;
        s|⁰|0|g; s|¹|1|g; s|²|2|g; s|³|3|g; s|⁴|4|g; s|⁵|5|g; s|⁶|6|g; s|⁷|7|g; s|⁸|8|g; s|⁹|9|g;
        s|á|a|g; s|ä|a|g; s|à|a|g; s|é|e|g; s|í|i|g; s|ö|oe|g; s|ő|oe|g; s|ú|u|g; s|ü|ue|g; s|ű|ue|g;
        s|ß|ss|g; s|ǁ|ll|g; s|ò|o|g; s|ō|o|g;
        s|&amp;|and|g;
        ')
    # The remainder can only be ASCII characters, so `sed` must work in LC_ALL=C locale,
    # otherwise, depending on locale settings, [a-z] can contain unicode characters.
    set name (printf '%s' "$name" | env LC_ALL=C sed --regexp-extended '
        # Titles separated by ": " will be "_"
        s|: |_|g;
        # Remove leading non alpha
        s|^[^A-Za-z]+||g;
        # Remove trailing non alphanum
        s|[^a-zA-Z0-9]+$||g;
        # Replace anything else with "-"
        s|[^a-zA-Z0-9_]+|-|g;
        ')
    # Finally lowercase all
    set name (string lower "$name")

    printf '%s' "$name"

end

# Scrape an item page for Release date or Updated date.
# The latest will be used for $pkgver
# argv[1]: URL
function scrape_dates
    # I'm taking advantage of the order of those dates:
    #   Release date
    #   Last updated
    # If there is no Last updated, the Release date will remain
    curl --silent "$argv[1]" |
    sed --silent --regexp-extended '
        s#.*(Release date|Last updated): <script>let date[12] = new Date\(([0-9]+)\);.*#\2#p
        ' |
    while read --local epoch_milli
        set --local epoch_sec (string sub --end -3 -- $epoch_milli)
        set date_pkgver (date --date=@$epoch_sec +'%Y.%m.%d')
    end
    if test -z $date_pkgver
        # If there was not even a Release date
        set date_pkgver "1.0.noversioninfo"
    end

    printf '%s' "$date_pkgver"
end


# Main
set count_skipped 0
set count_done 0
set count_failed 0
set failed_items_list

while read path title
    if not string match --quiet --regex "/resources/item/" "$path"
        # Only process items, not categories
        continue
    end
    # Escape "'"s for $pkgdesc (PKGBUILD is bash)
    set title (string replace --all "'" "'\''" -- "$title")
    # Expand &amp;
    set title (string replace --all "&amp;" "&" -- "$title")
    printf '%s' "$title"

    set pkgname "celestia-addon_"(sanitize "$title")
    printf '%s' " ... $pkgname"
    set pkgpath "./packages/$pkgname"

    # Check if a package is already completed by
    # - examining .SRCINFO (PKGBUILD is valid)
    # - PKGBUILD contains the 'sha256sums=' line
    if test -s "$pkgpath/.SRCINFO"; and grep --quiet 'sha256sums=' "$pkgpath/PKGBUILD"
        # TODO: implement --force
        echo " ... *Skip*"
        set count_skipped (math $count_skipped + 1)
        continue 
    end

    set pkgver (scrape_dates "https://celestia.mobi/$path")
    printf " ... $pkgver"
    set pkgrel "1"
    source PKGBUILD_template.fish

    mkdir --parents "$pkgpath"
    echo $PKGBUILD_template > "$pkgpath/PKGBUILD"
    if not makepkg --dir "$pkgpath" --printsrcinfo > "$pkgpath/.SRCINFO"
        echo " ... ERROR when running makepkg"
        set count_failed (math $count_failed + 1)
        set -a failed_items_list "$pkgname"
        continue
    end

    # WARNING
    # Downloading the addon.zip file for ALL packages takes long
    if updpkgsums "$pkgpath/PKGBUILD" > "$pkgpath/updpkgsums.log" 2>&1
        echo " ... *Done*"
        set count_done (math $count_done + 1)
    else
        echo " ... ERROR when running updpkgsums"
        set count_failed (math $count_failed + 1)
        set -a failed_items_list "$pkgname"
    end

end

echo
echo "Items skipped: $count_skipped"
echo "Items created: $count_done"
echo "Items failed: $count_failed"
if test $count_failed -gt 0
    echo "Failed items:"
    printf '    %s\n' $failed_items_list
end
