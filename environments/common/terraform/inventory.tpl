[${ansible_group_name}]
%{ if node_floating_ip == "" ~}
${node_hostname} ansible_host=${node_internal_ip} hostname=${node_hostname} node_fqdn=${node_hostname}.${freeipa_domain}
%{ else ~}
${node_hostname} ansible_host=${node_internal_ip} external_ip=${node_floating_ip} hostname=${node_hostname} node_fqdn=${node_hostname}.${freeipa_domain}
%{ endif ~}

[${ansible_group_name}:vars]
ansible_user=${ansible_user}
ansible_ssh_private_key_file=${vm_private_key_file}
%{if bastion == true ~}
ansible_ssh_common_args='-o UserKnownHostsFile=/dev/null -o ProxyCommand="ssh -W %h:%p -q rocky@${bastion_fip} -o StrictHostKeyChecking=no"'
%{ else ~}
ansible_ssh_common_args="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
%{ endif ~}