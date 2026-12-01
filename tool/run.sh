#!/usr/bin/env bash
set -euo pipefail

APP="${1:-field}"
ENV="${2:-dev}"
MODE="${3:-real}" # real | fake

if [[ "$APP" != "field" && "$APP" != "admin" ]]; then
  echo "Usage: $0 <field|admin> <dev|staging|prod> [real|fake]" >&2
  exit 1
fi

if [[ "$ENV" != "dev" && "$ENV" != "staging" && "$ENV" != "prod" ]]; then
  echo "Usage: $0 <field|admin> <dev|staging|prod> [real|fake]" >&2
  exit 1
fi

ENV_CAP="$(tr '[:lower:]' '[:upper:]' <<< "${ENV:0:1}")${ENV:1}"
FLAVOR="${APP}${ENV_CAP}"

if [[ "$MODE" == "fake" ]]; then
  if [[ "$ENV" != "dev" ]]; then
    echo "Fake mode is only allowed in dev (ADR-009)." >&2
    exit 1
  fi
  TARGET="lib/main_${APP}_fake.dart"
  ENV_FILE="env/dev_fake.json"
else
  TARGET="lib/main_${APP}.dart"
  ENV_FILE="env/${ENV}.json"
fi

exec flutter run --flavor "$FLAVOR" -t "$TARGET" --dart-define-from-file="$ENV_FILE"
