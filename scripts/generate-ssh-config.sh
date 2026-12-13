#!/usr/bin/env bash
set -euo pipefail
umask 077

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$HOME/.ssh/aws-bastion-assessment.config"

BASTION_IP="$(terraform -chdir="$PROJECT_ROOT/terraform" output -raw bastion_public_ip)"
PRIVATE_IP="$(terraform -chdir="$PROJECT_ROOT/terraform" output -raw resource_private_ip)"

python3 - "$BASTION_IP" "$PRIVATE_IP" <<'PY'
import ipaddress
import sys

for address in sys.argv[1:]:
    ipaddress.IPv4Address(address)
PY

mkdir -p "$HOME/.ssh"

sed \
  -e "s/BASTION_PUBLIC_IP/$BASTION_IP/g" \
  -e "s/PRIVATE_EC2_PRIVATE_IP/$PRIVATE_IP/g" \
  "$PROJECT_ROOT/ansible/ssh_config.example" > "$CONFIG_FILE"

chmod 600 "$CONFIG_FILE"

echo "SSH configuration generated: $CONFIG_FILE"
echo "Verify server host keys before connecting."
