[${ansible_group_name}]
%{ for instance in instances ~}
${instance.name} ansible_host=${instance.internal_ip} hostname=${instance.name} node_fqdn=${instance.name}.${freeipa_domain}
%{ endfor ~}

[${ansible_group_name}:vars]
ansible_user=${ansible_user}
ansible_ssh_private_key_file=${vm_private_key_file}
%{if bastion == true ~}
ansible_ssh_common_args='-o UserKnownHostsFile=/dev/null -o ProxyCommand="ssh -W %h:%p -q ${ansible_user}@${bastion_fip} -o StrictHostKeyChecking=no"'
%{ else ~}
ansible_ssh_common_args="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
%{ endif ~}
