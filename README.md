# AWS Bastion Host with Terraform and Ansible

This project provisions an AWS VPC with a bastion host in a
public subnet and a resource server in a private subnet.
Terraform manages the infrastructure, while Ansible configures
and verifies the private server.

## Architecture

```mermaid
flowchart LR
    A["Administrator"]
    subgraph VPC["VPC: 10.10.0.0/16"]
        subgraph Public["Public subnet: 10.10.1.0/24"]
            B["Bastion EC2"]
        end
        subgraph Private["Private subnet: 10.10.2.0/24"]
            R["Resource EC2"]
        end
    end
    A -->|"SSH: TCP 22"| B
    B -->|"SSH: TCP 22"| R
```

| Component | Configuration |
|---|---|
| AWS region | ap-southeast-2 |
| Availability zone | ap-southeast-2a |
| Operating system | Ubuntu 24.04 LTS |
| EC2 instance type | t3.micro |
| Root volume | 8 GiB encrypted gp3 |

## Security

- The public subnet has a default route through the Internet Gateway.
- Bastion SSH access is restricted to the administrator's public IP.
- The resource server accepts SSH only from the bastion security group.
- Both security groups allow outbound traffic.
- The resource server has no public IP or internet gateway route.
- SSH ProxyJump provides access without copying the private key to the bastion.
- The SSH private key is stored outside the repository.
- Both instances require IMDSv2 and use encrypted root volumes.
- Ansible disables password authentication and root SSH login on the resource server.

The private subnet has no NAT gateway. Internet access from
the resource server is intentionally excluded from this assessment.

## Repository structure

```text
terraform/    AWS infrastructure configuration
ansible/      Inventory, playbook and SSH hardening role
scripts/      Prerequisite checks, validation and planning
docs/         Supporting technical documentation
ansible.cfg   Ansible configuration
```

## Prerequisites

- AWS account with appropriate permissions
- AWS CLI v2
- Terraform 1.6 or later
- Ansible
- OpenSSH
- Git, Python 3 and curl

Verify AWS authentication:

```bash
aws sts get-caller-identity
```

Create the local Terraform variables file:

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Set `admin_cidr` to your current public IPv4 address with a
`/32` prefix.

Create an SSH key if one does not already exist:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/aws-bastion-assessment
```

Use a passphrase and keep the private key on your workstation.
Refer to `ansible/ssh_config.example` when configuring your
local SSH aliases.

## Validation and deployment

Initialize Terraform:

```bash
terraform -chdir=terraform init
```

Run the project checks and generate a deployment plan:

```bash
bash scripts/check-prerequisites.sh
bash scripts/validate.sh
bash scripts/deploy.sh
```

Review the saved plan:

```bash
terraform -chdir=terraform show assessment.tfplan
```

After reviewing the resources, estimated costs and obtaining
account-owner approval, apply the saved plan:

Applying a saved plan does not prompt for confirmation.

```bash
terraform -chdir=terraform apply assessment.tfplan
terraform -chdir=terraform output
```

Update the local SSH aliases using the Terraform outputs.
Verify the server host keys through a trusted source before
establishing SSH connections.

## SSH and Ansible

Test access to both instances:

```bash
ssh assessment-bastion
ssh assessment-private
```

Run Ansible from the repository root:

```bash
ansible private -m ping
ansible-playbook ansible/playbooks/configure.yml
```

The playbook configures SSH authentication settings, validates
the SSH configuration and reports basic server information.

See [Deployment Guide](docs/deployment.md) for detailed instructions.

## Cleanup

Review a destruction plan after testing:

```bash
terraform -chdir=terraform plan -destroy -out=assessment-destroy.tfplan
terraform -chdir=terraform show assessment-destroy.tfplan
```

After approval, remove the infrastructure:

```bash
terraform -chdir=terraform apply assessment-destroy.tfplan
```

EC2 instances, EBS volumes and public IPv4 addresses may incur
AWS charges while provisioned.

## Status

The infrastructure was successfully deployed and tested in AWS
on 13 December 2026.

- Terraform deployed all 13 infrastructure resources successfully.
- Both EC2 instances passed AWS health checks.
- Secure SSH access to the private server through the bastion was verified.
- Ansible successfully applied and validated SSH hardening.
- A fresh SSH connection succeeded after hardening.
- A second Ansible run completed with zero changes and zero failures.

Detailed validation results are available in the
[Deployment Guide](docs/deployment.md#11-current-status).
