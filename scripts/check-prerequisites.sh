#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Checking project prerequisites..."

required_commands=(
    aws terraform ansible ansible-inventory
    ansible-playbook git ssh ssh-keygen curl python3
)

for command_name in "${required_commands[@]}"; do
    if command -v "$command_name" >/dev/null 2>&1; then
        echo "[OK] $command_name"
    else
        echo "[ERROR] Missing command: $command_name"
        exit 1
    fi
done

echo "Checking AWS authentication..."

aws sts get-caller-identity >/dev/null

echo "[OK] AWS authentication is working"

test -f "$PROJECT_ROOT/terraform/providers.tf"
test -f "$PROJECT_ROOT/terraform/terraform.tfvars"

echo "[OK] Terraform configuration found"

KEY="$HOME/.ssh/aws-bastion-assessment"

test -f "$KEY"
test -f "$KEY.pub"

echo "[OK] SSH key pair found"

if [[ "$(stat -c '%a' "$KEY")" != "600" ]]; then
    echo "[ERROR] Private SSH key permissions must be 600"
    exit 1
fi

echo "[OK] Private SSH key permissions"

ssh-keygen -lf "$KEY.pub"

test -f "$HOME/.ssh/config"

echo "[OK] SSH configuration found"

echo "All prerequisite checks passed."
