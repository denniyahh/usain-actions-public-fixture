#!/bin/bash
set -euo pipefail

write_identity() {
    [[ -n ${USAIN_TEST_IDENTITIES:-} ]]
    mkdir -p -- "${USAIN_TEST_IDENTITIES%/*}"
    printf '%s\0' "$1" >> "$USAIN_TEST_IDENTITIES"
}

case ${1:-} in
    list)
        printf 'fixture::alpha\0fixture::beta\0fixture::fail\0fixture::omega\0' > "${USAIN_TEST_IDENTITIES:?}"
        ;;
    shard|shard-fail)
        case ${USAIN_SHARD_INDEX:?}/${USAIN_SHARD_COUNT:?} in
            0/2) write_identity fixture::alpha; write_identity fixture::beta ;;
            1/2)
                write_identity fixture::fail
                write_identity fixture::omega
                if [[ $1 == shard-fail ]]; then
                    exit 42
                fi
                ;;
            *) exit 64 ;;
        esac
        ;;
    cache-save)
        marker=${USAIN_CACHE:-/usain-cache}/phase05-marker
        printf '%s\n' 'USAIN-INERT-CACHE-MARKER-PHASE05-REPAIR-50' > "$marker"
        printf 'phase05-cache-marker saved %s\n' "$(sha256sum < "$marker" | cut -d' ' -f1)"
        ;;
    cache-require)
        marker=${USAIN_CACHE:-/usain-cache}/phase05-marker
        grep -Fxq 'USAIN-INERT-CACHE-MARKER-PHASE05-REPAIR-50' "$marker"
        printf 'phase05-cache-marker restored %s\n' "$(sha256sum < "$marker" | cut -d' ' -f1)"
        ;;
    cache-refuse)
        marker=${USAIN_CACHE:-/usain-cache}/phase05-marker
        [[ ! -e $marker && ! -L $marker ]]
        printf 'phase05-cache-marker absent\n'
        ;;
    *) exit 64 ;;
esac
