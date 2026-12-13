# AWS Bastion Host Deployment Guide

## 1. Prerequisites

- AWS CLI v2 with authorized AWS access
- Terraform
- Ansible
- Git
- OpenSSH
- Python 3 and curl
- Local passphrase-protected Ed25519 SSH key pair
- Account-owner approval before resource creation

## 2. Local Configuration

Use terraform/terraform.tfvars.example as a reference
when creating terraform/terraform.tfvars.

Configure the approved administrator public IPv4 /32.

The AWS deployment region is ap-southeast-2.

Use ansible/ssh_config.example as a reference for
the local ~/.ssh/config file. Preserve existing
unrelated SSH configuration.

Keep private keys outside the repository.

## 3. Pre-deployment Validation

From the project root:

    terraform -chdir=terraform init

    bash scripts/check-prerequisites.sh
    bash scripts/validate.sh

Verify AWS identity, AMI availability, administrator
public IP, expected resources and estimated costs.

## 4. Terraform Planning

Generate a fresh saved plan:

    bash scripts/deploy.sh

Review the saved plan:

    terraform -chdir=terraform show assessment.tfplan

The planning script does not deploy infrastructure.

## 5. Approved Deployment

Only after explicit account-owner approval, cost review,
and rechecking AWS identity and administrator public IP:

    terraform -chdir=terraform apply assessment.tfplan

Saved-plan application does not prompt for confirmation.

If configuration, administrator IP or relevant AWS
conditions change, regenerate and review the plan.

## 6. Infrastructure Outputs

    terraform -chdir=terraform output

Retrieve bastion_public_ip and resource_private_ip.

Update the HostName values in ~/.ssh/config.

The Ansible inventory uses SSH aliases and does not
require deployed IP addresses.

## 7. SSH Connectivity

Independently verify the SSH host-key fingerprints
using trusted AWS instance console information.

Compare the presented keys with trusted fingerprints
before adding them to the local known_hosts file.

Keep strict host-key checking enabled.

Connect to the bastion:

    ssh assessment-bastion

Connect to the private server through ProxyJump:

    ssh assessment-private

The private SSH key must remain on the workstation.

## 8. Ansible Configuration

Verify the inventory and syntax:

    ansible-inventory --graph
    ansible-playbook ansible/playbooks/configure.yml --syntax-check

After trusted SSH connectivity is established:

    ansible private -m ping

Before executing SSH hardening, establish a recovery
procedure and retain a working administrative session.

After reviewing the role and approving execution:

    ansible-playbook ansible/playbooks/configure.yml

The role manages private-server SSH security settings,
validates the configuration, reloads SSH when required
and collects system information.

Verify fresh SSH connectivity after hardening.

Repeat the playbook to verify idempotency.

## 9. Live Infrastructure Validation

Verify:

- Bastion access from the approved administrator IP
- Private EC2 has no public IPv4 address
- Private EC2 is reachable through the bastion
- Security group restrictions
- Private subnet has no general internet route
- IMDSv2 is required
- EBS root volumes are encrypted
- Effective SSH security settings
- Ansible execution and idempotency

Record actual results and screenshots.

## 10. Approved Infrastructure Cleanup

Generate and review a destruction plan:

    terraform -chdir=terraform plan -destroy -out=assessment-destroy.tfplan
    terraform -chdir=terraform show assessment-destroy.tfplan

Only after explicit cleanup approval:

    terraform -chdir=terraform apply assessment-destroy.tfplan

Verify that assessment resources have been removed.

Review the AWS billing dashboard for remaining charges.

## 11. Current Status

Local implementation and syntax validation completed.

Final deployment plan, account-owner approval,
live deployment and runtime verification remain pending.
