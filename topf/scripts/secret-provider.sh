#!/usr/bin/env bash

set -euo pipefail

TITLE="talos"
FIELD="secrets.yaml"

CMD="${1:-}"
METHOD="${2:-}"
CLUSTER="${3:-}"

if [[ "$CMD" != "secrets" || -z "$METHOD" || -z "$CLUSTER" ]]; then
  echo "Usage: $0 secrets {get|put} <clusterName>" >&2
  exit 2
fi

VAULT="$CLUSTER"

pass-cli info &> /dev/null || { echo "ProtonPass not authenticated" >&2; exit 1; }

case "$METHOD" in
  get)
    pass-cli item view \
      --vault-name "$VAULT" \
      --item-title "$TITLE" \
      --field "$FIELD" 2> /dev/null || exit 0
    ;;
  put)
    pass-cli item update \
      --vault-name "$VAULT" \
      --item-title "$TITLE" \
      --field-type 'hidden' \
      --field "$FIELD=$(cat)" &> /dev/null
    ;;
  *)
    echo "Unknown subcommand: $METHOD" >&2
    exit 2
    ;;
esac
