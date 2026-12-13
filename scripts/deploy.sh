#!/usr/bin/env bash
set -euo pipefail
umask 077

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="$PROJECT_ROOT/terraform"
PLAN_FILE="$TERRAFORM_DIR/assessment.tfplan"

# Remove any outdated deployment plan.
rm -f "$PLAN_FILE"

echo "AWS Bastion Deployment Planning"

echo "[1/5] Checking prerequisites..."

bash "$PROJECT_ROOT/scripts/check-prerequisites.sh"

echo "[2/5] Validating project..."

bash "$PROJECT_ROOT/scripts/validate.sh"

echo "[3/5] Checking AWS identity..."

aws sts get-caller-identity

echo "[4/5] Checking administrator public IP..."

CURRENT_IP="$(curl -4 -fsS --max-time 15 https://checkip.amazonaws.com)"
CURRENT_CIDR="${CURRENT_IP}/32"

CONFIGURED_CIDR="$(sed -nE \
    's/^[[:space:]]*admin_cidr[[:space:]]*=[[:space:]]*"([^"]+)".*$/\1/p' \
    "$TERRAFORM_DIR/terraform.tfvars")"

echo "Current administrator CIDR: $CURRENT_CIDR"
echo "Configured administrator CIDR: $CONFIGURED_CIDR"

if [[ "$CURRENT_CIDR" != "$CONFIGURED_CIDR" ]]; then
    echo "[ERROR] Administrator IP has changed."
    echo "Review and update terraform.tfvars before planning."
    exit 1
fi

echo "[OK] Administrator IP matches"

echo "[5/5] Generating fresh Terraform plan..."

cd "$TERRAFORM_DIR"

terraform plan -input=false -var="admin_cidr=$CURRENT_CIDR" -out="$PLAN_FILE"

chmod 600 "$PLAN_FILE"

echo
echo "Plan saved to: $PLAN_FILE"
echo "Review using: terraform show assessment.tfplan"
echo "No apply command has been executed."
echo "Account-owner approval and cost review are required."
