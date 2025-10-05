# Consul Cluster

This repository contains Infrastructure-as-Code (IaC) for deploying a secure, highly available Consul service mesh cluster on OpenStack infrastructure. The deployment includes Consul servers, HAProxy load balancers with service discovery integration, automated Let's Encrypt certificate management, and example web services.

## Features

- **Consul Cluster**: 3-node server cluster with TLS encryption using custom certificates.
- **HAProxy Load Balancers**: Configured with Consul watchers for dynamic service discovery and load balancing.
- **Let's Encrypt Manager**: Automated certificate issuance and renewal for secure communications.
- **Web Services**: Sample web applications that register with Consul for service discovery.
- **Infrastructure Provisioning**: Terraform modules for OpenStack VM and network setup.
- **Configuration Management**: Ansible playbooks and roles for software installation and configuration.

## Prerequisites

- Terraform >= 1.0.0
- Ansible >= 2.9
- OpenStack CLI or Terraform OpenStack provider configured with appropriate credentials
- Access to the `super-secret/` directory containing TLS certificates (not included in this repository)
- SSH key pair for accessing instances

## Project Structure

- `ansible/`: Ansible playbooks, roles, and collections for configuration management
- `environments/`: Environment-specific configurations
  - `test-consul/`: Consul cluster deployment
  - `test-haproxy/`: HAProxy load balancer deployment
  - `test-le-manager/`: Let's Encrypt certificate manager deployment
  - `test-services/`: Web and SSH service deployments
- `requirements.yml`: Ansible collection dependencies

## Setup and Deployment

1. **Clone the repository**:
   ```bash
   git clone <repo-url>
   cd consul-cluster
   ```

2. **Install Ansible dependencies**:
   ```bash
   ansible-galaxy install -r requirements.yml
   ```

3. **Provision infrastructure for each environment**:
   - Navigate to the desired environment's Terraform directory (e.g., `environments/test-consul/terraform/consul/`)
   - Initialize Terraform:
     ```bash
     terraform init
     ```
   - Apply the configuration (provide necessary variables via `-var` flags or `terraform.tfvars`):
     ```bash
     terraform apply
     ```

4. **Configure services with Ansible**:
   - Use the generated inventory files in `environments/<env>/inventory/`
   - Run the appropriate playbook:
     ```bash
     ansible-playbook -i environments/test-consul/inventory/consul ansible/setup-consul-cluster.yml
     ```

   Repeat for other components (haproxy, le-manager, services).

## Usage

- **Access Consul UI**: Connect to the HAProxy load balancer on port 8500 to access the Consul web interface.
- **Service Discovery**: Deploy applications that register with Consul. Services will be automatically discovered and load-balanced by HAProxy.
- **Certificate Management**: The Let's Encrypt manager handles certificate renewal automatically.

## Security Notes

- TLS certificates are expected in the `super-secret/` directory.
- SSH ports are changed to 2222 on HAProxy servers.
- SELinux is disabled on HAProxy nodes as required by HAProxy.

## License

This project is licensed under the MIT License.