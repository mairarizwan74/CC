#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
INVENTORY="${PROJECT_ROOT}/ansible/inventory.ini"
SSH_KEY="${HOME}/.ssh/project9_aws"

cd "${TERRAFORM_DIR}"

if [[ ! -f terraform.tfstate ]]; then
    echo "ERROR: Terraform state not found."
    exit 1
fi

if [[ ! -f "${SSH_KEY}" ]]; then
    echo "ERROR: SSH private key not found: ${SSH_KEY}"
    exit 1
fi

GATEWAY_PUBLIC_IP="$(terraform output -raw gateway_public_ip)"
BACKEND_1_IP="$(terraform output -json backend_private_ips | jq -r '.[0]')"
BACKEND_2_IP="$(terraform output -json backend_private_ips | jq -r '.[1]')"

if [[ -z "${GATEWAY_PUBLIC_IP}" || "${GATEWAY_PUBLIC_IP}" == "null" ]]; then
    echo "ERROR: Gateway public IP is unavailable."
    exit 1
fi

mkdir -p "$(dirname "${INVENTORY}")"

cat > "${INVENTORY}" <<INVENTORY_EOF
[gateway]
project9-gateway ansible_host=${GATEWAY_PUBLIC_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${SSH_KEY}

[backends]
project9-backend-1 ansible_host=${BACKEND_1_IP} private_ip=${BACKEND_1_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${SSH_KEY}
project9-backend-2 ansible_host=${BACKEND_2_IP} private_ip=${BACKEND_2_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${SSH_KEY}

[backends:vars]
ansible_ssh_common_args='-o ProxyCommand="ssh -i ${SSH_KEY} -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -W %h:%p ubuntu@${GATEWAY_PUBLIC_IP}" -o IdentitiesOnly=yes'

[all:vars]
ansible_python_interpreter=/usr/bin/python3
INVENTORY_EOF

chmod 600 "${INVENTORY}"

echo "Ansible inventory generated successfully."
echo "Gateway public IP: ${GATEWAY_PUBLIC_IP}"
echo "Backend private IPs: ${BACKEND_1_IP}, ${BACKEND_2_IP}"
echo "Inventory: ${INVENTORY}"
