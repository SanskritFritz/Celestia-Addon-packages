set PKGBUILD_template "
# Maintainer: SanskritFritz (gmail)

pkgname=celestia-addon_$pkgname
pkgver=$pkgver
pkgrel=$pkgrel
pkgdesc='Celestia add-on: $title'
arch=('any')
url='https://celestia.mobi/$path'
license=('custom')
depends=('celestia-data')
source=('$pkgname-$pkgver-$pkgrel-addon.zip::https://celestia.mobi/$path/addon.zip')

package() {
    mkdir --parent \"\$pkgdir/usr/share/celestia/extras/$pkgname/\"
    find . -type f ! -name '*.zip' \\
        -exec cp --recursive --parents --target-directory=\"\$pkgdir/usr/share/celestia/extras/$pkgname/\" -- {} \+
}
"
