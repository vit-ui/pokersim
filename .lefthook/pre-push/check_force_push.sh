#!/usr/bin/env bash

set -euo pipefail

while read -r _ local_oid remote_ref remote_oid; do
  [[ "$remote_ref" == refs/heads/master ]] || continue

  if [[ "$local_oid" =~ ^0+$ ]]; then
    printf '%s\n' 'Bloqueado: apagar a master está desabilitado.' >&2
    exit 1
  fi

  [[ "$remote_oid" =~ ^0+$ ]] && continue

  if ! git cat-file -e "$remote_oid^{commit}" 2>/dev/null; then
    printf '%s\n' 'Bloqueado: rode git fetch para atualizar a master remota antes do push.' >&2
    exit 1
  fi

  if ! git merge-base --is-ancestor "$remote_oid" "$local_oid"; then
    printf '%s\n' 'Bloqueado: isso seria um force-push na master.' >&2
    exit 1
  fi
done
