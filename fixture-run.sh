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
    shard)
        case ${USAIN_SHARD_INDEX:?}/${USAIN_SHARD_COUNT:?} in
            0/2) write_identity fixture::alpha; write_identity fixture::beta ;;
            1/2) write_identity fixture::fail; write_identity fixture::omega; exit 42 ;;
            *) exit 64 ;;
        esac
        ;;
    cache-save)
        printf '%s\n' 'USAIN-INERT-CACHE-MARKER-PHASE05' > "${USAIN_CACHE:?}/phase05-marker"
        ;;
    cache-require)
        grep -Fx 'USAIN-INERT-CACHE-MARKER-PHASE05' "${USAIN_CACHE:?}/phase05-marker"
        ;;
    cache-refuse)
        [[ ! -e ${USAIN_CACHE:?}/phase05-marker ]]
        ;;
    *) exit 64 ;;
esac
