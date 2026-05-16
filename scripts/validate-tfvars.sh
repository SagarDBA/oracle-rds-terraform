#!/usr/bin/env bash
# =============================================================================
# validate-tfvars.sh
# Pre-flight validation for Oracle RDS tfvars files.
# Run before opening a PR to catch common mistakes early.
#
# Usage:
#   ./scripts/validate-tfvars.sh environments/dev/terraform.tfvars
# =============================================================================

set -euo pipefail

TFVARS_FILE="${1:-}"

if [ -z "$TFVARS_FILE" ]; then
  echo "Usage: $0 <path-to-terraform.tfvars>"
  exit 1
fi

if [ ! -f "$TFVARS_FILE" ]; then
  echo "ERROR: File not found: $TFVARS_FILE"
  exit 1
fi

echo "──────────────────────────────────────────"
echo "  Validating: $TFVARS_FILE"
echo "──────────────────────────────────────────"

ERRORS=0

# Helper
check() {
  local label="$1"
  local result="$2"
  if [ "$result" = "ok" ]; then
    echo "  ✅  $label"
  else
    echo "  ❌  $label — $result"
    ERRORS=$((ERRORS + 1))
  fi
}

# ── Extract values ────────────────────────────────────────────────────────────
get_val() {
  grep -E "^${1}\s*=" "$TFVARS_FILE" | sed 's/.*=\s*"\?\([^"#]*\)"\?.*/\1/' | tr -d ' "' | head -1
}

DB_NAME=$(get_val "db_name")
DB_ID=$(get_val "db_identifier")
ENV=$(get_val "environment")
INSTANCE=$(get_val "instance_class")
STORAGE=$(get_val "storage_gb")
LICENSE=$(get_val "license_model")

# ── Validation Rules ──────────────────────────────────────────────────────────

# db_name must be uppercase, max 8 chars, alphanumeric
if echo "$DB_NAME" | grep -qE '^[A-Z][A-Z0-9]{0,7}$'; then
  check "db_name '$DB_NAME' format (uppercase, max 8 chars)" "ok"
else
  check "db_name '$DB_NAME' format (uppercase, max 8 chars)" "must be uppercase alphanumeric, max 8 chars, start with a letter"
fi

# db_identifier must be lowercase with hyphens only
if echo "$DB_ID" | grep -qE '^[a-z][a-z0-9-]{0,62}$'; then
  check "db_identifier '$DB_ID' format (lowercase, hyphens allowed)" "ok"
else
  check "db_identifier '$DB_ID' format" "must be lowercase, hyphens allowed, max 63 chars"
fi

# environment must be dev, uat, or prod
if echo "$ENV" | grep -qE '^(dev|uat|prod)$'; then
  check "environment '$ENV' is valid" "ok"
else
  check "environment '$ENV'" "must be one of: dev, uat, prod"
fi

# Instance class must start with db.
if echo "$INSTANCE" | grep -qE '^db\.'; then
  check "instance_class '$INSTANCE' format" "ok"
else
  check "instance_class '$INSTANCE'" "must start with 'db.' (e.g. db.t3.medium)"
fi

# Storage must be >= 100 for Oracle
if [ -n "$STORAGE" ] && [ "$STORAGE" -ge 100 ] 2>/dev/null; then
  check "storage_gb $STORAGE >= 100 (Oracle minimum)" "ok"
else
  check "storage_gb $STORAGE" "Oracle requires minimum 100 GB"
fi

# License model
if echo "$LICENSE" | grep -qE '^(license-included|bring-your-own-license)$'; then
  check "license_model '$LICENSE' is valid" "ok"
else
  check "license_model '$LICENSE'" "must be 'license-included' or 'bring-your-own-license'"
fi

# No hardcoded passwords
if grep -qE '(db_password|db_username)\s*=' "$TFVARS_FILE"; then
  check "No credentials in tfvars" "FAIL — db_username or db_password found in tfvars. Use GitHub Secrets instead."
else
  check "No credentials in tfvars" "ok"
fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo "──────────────────────────────────────────"
if [ $ERRORS -eq 0 ]; then
  echo "  ✅  All checks passed. Safe to open a PR."
else
  echo "  ❌  $ERRORS check(s) failed. Fix before opening a PR."
  exit 1
fi
echo "──────────────────────────────────────────"
