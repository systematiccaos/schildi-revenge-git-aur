# Maintainer: systematiccaos
#
# Release build of SchildiChat Revenge for Arch Linux ARM (Raspberry Pi 3/4/5, aarch64).
# pkgver is bumped automatically by .github/workflows/build.yml for every upstream release.

_pkgname=schildichat-revenge
pkgname=schildichat-revenge-alarm
pkgver=26.11.22
pkgrel=1
pkgdesc="Keyboard-driven, multi-account Matrix client (SchildiChat Revenge) - release build"
arch=('aarch64')
url="https://github.com/SchildiChat/schildi-revenge"
license=('AGPL-3.0-only' 'Apache-2.0')
provides=("${_pkgname}=${pkgver}" "schildi-revenge=${pkgver}")
conflicts=('schildichat-revenge' 'schildichat-revenge-git' 'schildichat-revenge-bin' 'schildi-revenge' 'schildi-revenge-git')
depends=(
  'glibc' 'gcc-libs' 'zlib' 'alsa-lib' 'fontconfig' 'freetype2' 'libglvnd'
  'libx11' 'libxext' 'libxi' 'libxrender' 'libxtst' 'hicolor-icon-theme'
)
makedepends=('git' 'cargo' 'java-environment>=21' 'clang' 'cmake' 'protobuf' 'pkgconf' 'openssl')
options=('!lto' '!debug' '!strip')
source=(
  "${_pkgname}::git+https://github.com/SchildiChat/schildi-revenge.git#tag=v${pkgver}"
  "matrix-rust-sdk::git+https://github.com/SchildiChat/matrix-rust-sdk.git"
  "matrix-rust-rtc::git+https://github.com/SchildiChat/matrix-rust-rtc.git"
)
sha256sums=('SKIP' 'SKIP' 'SKIP')

_setup_env() {
  export GRADLE_USER_HOME="${srcdir}/.gradle"
  # Use the newest installed full JDK unless JAVA_HOME is already set.
  if [[ -z "${JAVA_HOME:-}" ]]; then
    local _jdk
    _jdk="$(find /usr/lib/jvm -maxdepth 1 -mindepth 1 -type d -name 'java-*' | sort -V | tail -n1)"
    [[ -n "${_jdk}" && -x "${_jdk}/bin/javac" ]] && export JAVA_HOME="${_jdk}"
  fi
}

prepare() {
  cd "${_pkgname}"
  git submodule init
  git config submodule.matrix-rust-sdk.url "${srcdir}/matrix-rust-sdk"
  git config submodule.matrix-rust-rtc.url "${srcdir}/matrix-rust-rtc"
  git -c protocol.file.allow=always submodule update
}

build() {
  cd "${_pkgname}"
  _setup_env
  ./gradlew --no-daemon --console=plain -PreleaseBuild=true syncReleaseLinuxPackageRoot
}

package() {
  cd "${_pkgname}"
  local _root=composeApp/build/compose/binaries/main-release/linux-package-root

  cp -a "${_root}/opt" "${pkgdir}/"
  install -Dm755 "${_root}/usr/bin/${_pkgname}" "${pkgdir}/usr/bin/${_pkgname}"
  install -Dm644 -t "${pkgdir}/usr/share/applications" "${_root}"/usr/share/applications/*.desktop
  cp -a "${_root}/usr/share/icons" "${pkgdir}/usr/share/"

  install -Dm644 LICENSE "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
  install -Dm644 matrix-rust-sdk/LICENSE "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE.matrix-rust-sdk"
  install -Dm644 README.md "${pkgdir}/usr/share/doc/${pkgname}/README.md"
}
