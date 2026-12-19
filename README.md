# Generate Archlinux packages for Celestia add-ons.

Usage:

`./scrape_all_titles.fish | ./process_items.fish`

or simply edit the file `full_list.txt` to narrow the list of items and then

`cat full_list.txt | ./process_items.fish`

Dependencies: `Fish-shell`, `curl`, `sed`, `awk`.

Packages are generated in the `./packages/` folder.


`scrape_all_titles.fish`:
- Walks through all [Celestia add-on categories](https://celestia.mobi/resources/categories) for item url's.
- Generates package descriptions with parent categories included, for example: *Solar System: Asteroids and NEOs: Main Belt: 4 Vesta*.

`process_items.fish`:
- Only processes the `/resources/item/` rows.
- Sanitizes descriptions into package names.
- Fetches Release or Updated dates for use as `$pkgver`.
- Creates a PKGBUILD from template.
- Updates the sha256sums using `updpkgsums` (this downloads the `addon.zip` file for each package).


<br>
<br>
<br>
<br>

*Note to self* - Vscode extensions used for `awk` and embedded `sed` syntax highighting:
- `edwinkofler.vscode-assorted-languages`
- `0xp.sh-inline-syntax`
