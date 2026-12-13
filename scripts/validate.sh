#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "AWS Bastion Project Validation"

cd "$PROJECT_ROOT/terraform"

echo "[1/6] Checking Terraform formatting..."
terraform fmt -check -recursive

echo "[2/6] Validating Terraform configuration..."
terraform validate

cd "$PROJECT_ROOT"

echo "[3/6] Checking Ansible inventory..."

ansible-inventory --list | python3 -c '
import json
import sys

inventory = json.load(sys.stdin)

assert inventory.get("bastion", {}).get("hosts") == ["bastion-server"], "Invalid bastion inventory"
assert inventory.get("private", {}).get("hosts") == ["private-server"], "Invalid private inventory"

print("[OK] Both inventory groups verified")
'

echo "[4/6] Checking Ansible role files..."

test -f ansible/roles/common/tasks/main.yml
test -f ansible/roles/common/handlers/main.yml
test -f ansible/roles/common/templates/00-assessment-hardening.conf.j2

grep -Fq 'notify: Reload SSH service' \
    ansible/roles/common/tasks/main.yml

grep -Fq 'name: Reload SSH service' \
    ansible/roles/common/handlers/main.yml

echo "[OK] Required role files and handler found"

echo "[5/6] Checking Ansible playbook syntax..."

ansible-playbook ansible/playbooks/configure.yml --syntax-check

echo "[6/6] Checking Bash script syntax..."

for script in scripts/*.sh; do
    bash -n "$script"
    echo "[OK] $script"
done

echo "All validation checks passed."
