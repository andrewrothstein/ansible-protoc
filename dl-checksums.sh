#!/usr/bin/env sh
set -e
GHUSER=protocolbuffers
APP=protoc
MIRROR=https://github.com/${GHUSER}/protobuf/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT INT TERM

dl() {
    ver=$1
    platform=$2
    archive_type=${3:-zip}

    file="${APP}-${ver}-${platform}.${archive_type}"
    lfile="$DIR/$file"
    url="$MIRROR/v$ver/$file"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: bad sha256 '$sum' for $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1

    printf "  '%s':\n" "$ver"

    dl "$ver" linux-aarch_64
    dl "$ver" linux-ppcle_64
    dl "$ver" linux-s390_64
    dl "$ver" linux-x86_32
    dl "$ver" linux-x86_64
    dl "$ver" osx-aarch_64
    dl "$ver" osx-x86_64
    dl "$ver" win32
    dl "$ver" win64
}

for v in "${@:-37.0}"; do
    dl_ver "$v"
done
