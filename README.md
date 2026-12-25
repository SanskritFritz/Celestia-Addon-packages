# Generate Archlinux packages for Celestia add-ons.

## Usage

**Generate PKGBUILDs:**

```
./scrape_all_titles.fish > full_list.txt
```
Simply edit the file `full_list.txt` to narrow the list of items and then
```
cat full_list.txt | ./process_items.fish
```
This will also download the source `addon.zip` for each package to calculate the `sha256sums`.

**Next, create the packages in a clean `~/chroot`:**

```
./clean_chroot.fish
./makepkg_all.fish
```

**Finally, the packages can be installed:**
```
sudo find ./packages -maxdepth 2 -type f -name '*.pkg.tar.zst' -print0 |
xargs -0 -r sudo pacman --upgrade --noconfirm
```
Packages are generated in the `./packages/` folder.

<br>

#### Some technical details:
Dependencies: `fish`, `curl`, `sed`, `awk`.

`scrape_all_titles.fish`:
- Walks through all [Celestia add-on categories](https://celestia.mobi/resources/categories) for items. Uses `titles.awk` to gather package titles and URLs.
- Generates package descriptions with parent categories included, for example: *Solar System: Asteroids and NEOs: Main Belt: 4 Vesta*.

`process_items.fish`:
- Only processes the `/resources/item/` rows.
- Sanitizes descriptions into package names.
- Fetches Release or Updated dates from the item webpage.
- Creates a PKGBUILD from template using the date as version.
- Updates the sha256sums (this downloads the `addon.zip` file for each package).

`clean_chroot.fish`:
- Creates a `~/chroot` if doesn't exist.
- Cleans the chroot and installs the `celestia-data` stub package.

`makepkg_all.fish`:
- Builds all packages using the chroot.

<br>
<br>
<br>
<br>

*Note to self* - VS Code extensions used for `awk` and embedded `sed` syntax highighting:
- `edwinkofler.vscode-assorted-languages`
- `0xp.sh-inline-syntax`
