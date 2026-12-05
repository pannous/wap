#!/usr/bin/env bash
# scripts/cloud-toolchain.sh: wap's toolchain on a Linux x86_64 box (a Claude cloud run): clang and rsync from apt, the
# prebuilt archive of warp (with `wap` beside it), wasmtime and wabt (.github/workflows/cloud-toolchain.yml) unpacked
# under /opt, `cc` as clang (wap's C needs -std=gnu23, which Ubuntu's gcc lacks), PATH set for login shells, then the
# seed wap-seed.lock of the checkout names, beside the native wap, where the tests find it (scripts/refresh-seed.sh).
# usage: scripts/cloud-toolchain.sh [--seed-only] <checkout>   (--seed-only: only the seed again, for a newer lock)
# then, in the current shell: . /etc/profile.d/wap-toolchain.sh
set -euo pipefail
REPOSITORY=pannous/wap
ARCHIVE_URL=https://github.com/$REPOSITORY/releases/download/cloud-toolchain/wap-cloud-toolchain-linux-x86_64.tar.gz
ROOT=/opt/wap-toolchain
PROFILE=/etc/profile.d/wap-toolchain.sh
PACKAGES=(clang rsync)
LOCK=wap-seed.lock
SEED_ASSETS=(wap.wasm wap-seed-beside.tar.gz)
# the folders on PATH, first first: bin/ holds cc, so clang wins over gcc
PATH_FOLDERS=("$ROOT/bin" "$ROOT/warp" "$ROOT/wasmtime" "$ROOT/wabt/bin")

usage() { sed -n '2,7s/^# \{0,1\}//p' "$0"; }
fail() { echo "cloud-toolchain: $*" >&2; exit 1; }
fetched() { curl -fsSL --retry 3 "$1" -o "$2" || fail "the download of $1 failed"; }

# the apt packages missing, installed quietly
packages_installed() {
	local missing=() package
	for package in "${PACKAGES[@]}"; do command -v "$package" >/dev/null || missing+=("$package"); done
	[ ${#missing[@]} -eq 0 ] && return
	(apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${missing[@]}" >/dev/null) ||
		fail "apt-get could not install ${missing[*]}"
}

# the archive unpacked over the root, cc as clang, PATH for every login shell
toolchain_installed() {
	local archive=$ROOT.download.tar.gz
	fetched "$ARCHIVE_URL" "$archive"
	rm -rf "$ROOT" && tar -xzf "$archive" -C / || fail "the archive $ARCHIVE_URL did not unpack into $ROOT"
	rm -f "$archive"
	ln -sf "$(command -v clang)" "$ROOT/bin/cc"
	local IFS=:
	echo "export PATH=\"${PATH_FOLDERS[*]}:\$PATH\"" >"$PROFILE"
}

# the seed the checkout's lock names, its sha256 checked, in a fresh wap-seed/ beside the native wap
seed_installed() {
	local release sha256 folder=$ROOT/warp/wap-seed staged asset
	read -r release sha256 <"$1/$LOCK" || fail "no $LOCK in $1"
	staged=$(mktemp -d "$ROOT/warp/wap-seed.XXXXXX")
	for asset in "${SEED_ASSETS[@]}"; do fetched "https://github.com/$REPOSITORY/releases/download/$release/$asset" "$staged/$asset"; done
	echo "$sha256  $staged/wap.wasm" | sha256sum -c --quiet - || fail "the seed of $release is not the one $LOCK names (sha256 $sha256)"
	tar -xzf "$staged/wap-seed-beside.tar.gz" -C "$staged" && rm "$staged/wap-seed-beside.tar.gz" || fail "the seed's beside archive of $release did not unpack"
	# macOS's ._ files, which a seed packed before refresh-seed.sh set COPYFILE_DISABLE holds
	find "$staged" -name '._*' -delete
	rm -rf "$folder" && mv "$staged" "$folder"
	echo "cloud-toolchain: seed $release in $folder"
}

seed_only=
case ${1-} in
	-h | --help) usage; exit 0 ;;
	--seed-only) seed_only=1; shift ;;
	-*) usage >&2; fail "unknown option $1" ;;
esac
[ $# -eq 1 ] || { usage >&2; fail "one argument: the wap checkout whose $LOCK names the seed"; }
checkout=$(cd "$1" && pwd) || fail "no checkout at $1"
[ "$(id -u)" -eq 0 ] || fail "run as root (sudo): it installs into $ROOT, $PROFILE and apt packages"
[ "$(uname -sm)" = "Linux x86_64" ] || fail "the archive is for Linux x86_64, not $(uname -sm)"
if [ -z "$seed_only" ]; then
	packages_installed
	toolchain_installed
fi
[ -d "$ROOT/warp" ] || fail "no toolchain in $ROOT: run without --seed-only first"
seed_installed "$checkout"
# under sudo, the toolchain belongs to the user it was installed for, who writes machine code beside the seed
[ -z "${SUDO_USER-}" ] || chown -R "$SUDO_USER" "$ROOT"
echo "cloud-toolchain: installed in $ROOT; login shells read $PROFILE, this one runs:"
cat "$PROFILE"
