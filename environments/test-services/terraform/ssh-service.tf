module "ssh_secgroup" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_security_group"
    name = "ssh-server-secgroup"
    rules = [
        {
            ports = [22]
            protocol = "tcp"
            cidr = "10.1.0.0/24"
        }
    ]
}

module "ssh_server_instance_01" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-ssh-server-01",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        # servergroup_id = openstack_compute_servergroup_v2.ssh_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.ssh_secgroup.this.id
            ]
          }
        ]
    }
}

module "ssh_server_instance_02" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-ssh-server-02",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        # servergroup_id = openstack_compute_servergroup_v2.ssh_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.ssh_secgroup.this.id
            ]
          }
        ]
    }
}

# Generate ansible host.ini file
locals {
    ssh_instances_list = [
        {
        name          = "${var.environment}-ssh-server-01"
        internal_ip   = values(module.ssh_server_instance_01.instance_ips)[0]
        },
        {
        name          = "${var.environment}-ssh-server-02"
        internal_ip   = values(module.ssh_server_instance_02.instance_ips)[0]
        }
    ]

    ssh_host_ini_content = templatefile("${path.module}/../../common/terraform/multi-node-inventory.tpl", {
        instances = local.ssh_instances_list
        ansible_user = "rocky"
        bastion_fip = var.bastion_ip
        bastion = true
        freeipa_domain = var.freeipa_domain
        vm_private_key_file = var.local_key_file
        ansible_group_name = "ssh_servers"
    })
}

resource "local_file" "ssh_host_ini" {
    filename = "../inventory/ssh"
    content  = "${local.ssh_host_ini_content}"
    file_permission = "0644"
}