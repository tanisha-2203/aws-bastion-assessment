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

No manual SSH configuration is required before deployment.
The SSH configuration is generated after Terraform deployment.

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

Generate the SSH configuration:

    bash scripts/generate-ssh-config.sh

The generated file is ~/.ssh/aws-bastion-assessment.config
with permissions set to 600. Existing SSH configuration
is left unchanged.

The Ansible inventory uses SSH aliases and does not
require deployed IP addresses.

## 7. SSH Connectivity

Independently verify the SSH host-key fingerprints
using trusted AWS instance console information.

Compare the presented keys with trusted fingerprints
before adding them to the local known_hosts file.

Keep strict host-key checking enabled.

Connect to the bastion:

    ssh -F ~/.ssh/aws-bastion-assessment.config assessment-bastion

Connect to the private server through ProxyJump:

    ssh -F ~/.ssh/aws-bastion-assessment.config assessment-private

The private SSH key must remain on the workstation.

## 8. Ansible Configuration

Verify the inventory and syntax:

    ansible-inventory --graph
    ansible-playbook ansible/playbooks/configure.yml --syntax-check

After trusted SSH connectivity is established:

    ansible all -m ping

Before executing SSH hardening, establish a recovery
procedure and retain a working administrative session.

After reviewing the role and approving execution:

    ansible-playbook ansible/playbooks/configure.yml

The role manages SSH security settings on both servers,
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


## 10. Approved Infrastructure Cleanup

Generate and review a destruction plan:

    terraform -chdir=terraform plan -destroy -out=assessment-destroy.tfplan
    terraform -chdir=terraform show assessment-destroy.tfplan

Only after explicit cleanup approval:

    terraform -chdir=terraform apply assessment-destroy.tfplan

Verify that assessment resources have been removed.

Review the AWS billing dashboard for remaining charges.

## 11. Current Status

Initial deployment and runtime validation completed on 13 December 2026
in the AWS ap-southeast-2 region. Subsequent security and SSH automation
improvements were applied and tested.

### Infrastructure validation

| Check | Result |
| --- | --- |
| Terraform deployment | 13 resources added |
| EC2 health checks | Both instances healthy |
| Public and private subnet assignments | Verified |
| Route tables and security groups | Verified |
| Private server public IPv4 address | None |
| SSH access through bastion | Verified |
| IMDSv2 | Required on both instances |
| EBS encryption | Enabled on both instances |
| SSH host-key verification | Passed |
| Ansible connectivity | Successful on both servers |
| Security group update | 0 added, 2 changed, 0 destroyed |
| Generated SSH configuration | Verified with SSH and Ansible |

### Ansible execution

The following results apply to each server during the hardening
and repeat validation runs.

| Metric | First run | Second run |
| --- | ---: | ---: |
| Successful tasks | 16 | 15 |
| Changed | 3 | 0 |
| Unreachable | 0 | 0 |
| Failed | 0 | 0 |
| Rescued | 0 | 0 |

The second run confirmed idempotency. A fresh SSH connection
through the bastion also succeeded after hardening.

### Effective SSH configuration

- Root login disabled.
- Password authentication disabled.
- Empty passwords disabled.
- Keyboard-interactive authentication disabled.
- Public-key authentication enabled.
- Agent forwarding disabled.
- X11 forwarding disabled.
- Maximum authentication attempts set to three.
- Login grace period set to 30 seconds.
- TCP forwarding restricted to local forwarding on the bastion.
- TCP forwarding disabled on the private server.

### Positive tests

| ID | What I tested | Result | Status |
| -- | ------------- | ------ | ------ |
| PT-01 | Workstation to github.com:22 (baseline) | Exit code 0 | Pass |
| PT-02 | Bastion outbound HTTPS to GitHub | HTTP/2 200 | Pass |
| PT-03 | SSH to bastion with my key | Hostname returned, user `ubuntu` | Pass |
| PT-04 | SSH to private server via bastion | Hostname returned, user `ubuntu` | Pass |
| PT-05 | Source of the private-server SSH connection | Bastion private IP | Pass |
| PT-06 | Ansible ping to bastion | pong | Pass |
| PT-07 | Ansible ping to private server | pong | Pass |

### Negative security tests

| ID | What I tried | Expected | Actual result | Status |
| -- | ------------ | -------- | ------------- | ------ |
| NT-01 | Direct SSH to the private server without the bastion | Blocked | Connection timed out | Pass |
| NT-02 | Password login on the bastion | Denied | Permission denied (publickey) | Pass |
| NT-03 | Password login on the private server | Denied | Permission denied (publickey) | Pass |
| NT-04 | Root login on the bastion | Denied | Permission denied (publickey) | Pass |
| NT-05 | Root login on the private server | Denied | Permission denied (publickey) | Pass |
| NT-06 | Unauthorised SSH key on the bastion | Rejected | Permission denied (publickey) | Pass |
| NT-07 | Unauthorised SSH key on the private server via the bastion | Rejected | Permission denied (publickey) | Pass |
| NT-08 | Private server outbound HTTPS to 1.1.1.1:443 | Blocked | Timed out (curl exit code 28) | Pass |
| NT-09 | Bastion outbound SSH to github.com:22 | Blocked | Timed out (exit code 124) | Pass |
| NT-10 | TCP forwarding through the private server | Denied | Administratively prohibited | Pass |

### Design decisions and scope

- The private subnet has no NAT Gateway by design. The resource server needs no internet access for this assessment, which reduces both attack surface and cost.
- Bastion outbound rules allow TCP 22 to the private subnet and TCP 80/443 for package updates. The resource server's outbound traffic is limited to the VPC CIDR. CIDR-based rules avoid circular security group dependencies.
- Single availability zone and a single bastion, appropriate for a basic assessment.
- Possible enhancements: VPC Flow Logs, a remote Terraform backend and SSM Session Manager.
