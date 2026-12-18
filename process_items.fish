#!/usr/bin/env fish

function sanitize
    set --local name "$argv[1]"

    set name (string lower "$name")

    printf '%s' "$name" | sed --regexp-extended '
        # Some special char replacements
        s|₁|1|g; s|₀|0|g; s|₂|2|g; s|₃|3|g; s|₄|4|g; s|₅|5|g; s|₆|6|g; s|₇|7|g; s|₈|8|g; s|₉|9|g;
        s|⁰|0|g; s|¹|1|g; s|²|2|g; s|³|3|g; s|⁴|4|g; s|⁵|5|g; s|⁶|6|g; s|⁷|7|g; s|⁸|8|g; s|⁹|9|g;
        s|á|a|g; s|ä|a|g; s|à|a|g; s|é|e|g; s|í|i|g; s|ö|oe|g; s|ő|oe|g; s|ú|u|g; s|ü|ue|g; s|ű|ue|g;
        s|ß|ss|g; s|ǁ|ll|g; s|ò|o|g;
        s|&amp;|and|g;
        # Titles separated by ": " will be "_"
        s|: |_|g;
        # Remove leading non alpha
        s|^[^a-z]+||g;
        # Remove trailing non alphanum
        s|[^a-z0-9]+$||g;
        # Replace anything else with "-"
        s|[^a-z0-9_]+|-|g;
        '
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
    printf '%s' "$date_pkgver"
end

# Create PKGBUILD
# argv[1]: pkgname
# argv[2]: item URL
function create_package
    set --local pkgpath "./packages/$pkgname"

    mkdir --parents "$pkgpath"
    set pkgver (scrape_dates "$argv[2]")
    set pkgrel "1"
    source PKGBUILD_template.fish

    cd "$pkgpath"
    echo $PKGBUILD_template > PKGBUILD
    makepkg --printsrcinfo > .SRCINFO
    updpkgsums

    cd -
end


# Main
while read path title
    set pkgname "celestia-addon_"(sanitize "$title")
    create_package "$pkgname" "https://celestia.mobi/$path"
end
