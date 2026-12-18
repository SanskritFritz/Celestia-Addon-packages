#!/usr/bin/env fish

# Scrape all titles and their urls
# argv[1]: URL
# argv[2]: parent title name
function scrape_titles
    set --local parent_title ""
    curl --silent "$argv[1]" | awk -f "titles.awk" |
    while read --local path title
        test -n "$argv[2]";  and set parent_title "$argv[2]: ";
        echo "$path $parent_title$title"
        set --local url "https://celestia.mobi/$path"
        # Scrape subpage for more titles, except for "Scripts"
        if not string match --quiet "Scripts" "$title" # and
        if string match --quiet --regex "/(category|categories)/" "$path"
            scrape_titles "$url" "$parent_title$title"
        end
        end
    end
end

scrape_titles 'https://celestia.mobi/resources/categories'
