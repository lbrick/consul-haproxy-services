module "le_manager_secgroup" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_security_group"
    name = "le-manager-server-secgroup"
    rules = [
        {
            ports = [9876]
            protocol = "tcp"
            cidr = "10.1.0.0/24"
        },
        {
            ports = [22]
            protocol = "tcp"
            cidr = "10.1.0.19/32"
        }
    ]
}

module "le_manager_server_instance_01" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-le-manager-01",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.le_manager_secgroup.this.id
            ]
          }
        ]
    }
}

# Generate ansible host.ini file
locals {
    le_manager_instances_list = [
        {
        name          = "${var.environment}-le-manager-01"
        internal_ip   = values(module.le_manager_server_instance_01.instance_ips)[0]
        }
    ]

    le_manager_host_ini_content = templatefile("${path.module}/../../common/terraform/multi-node-inventory.tpl", {
        instances = local.le_manager_instances_list
        ansible_user = "rocky"
        bastion_fip = var.bastion_ip
        bastion = true
        freeipa_domain = var.freeipa_domain
        vm_private_key_file = var.local_key_file
        ansible_group_name = "le_manager"
    })
}

resource "local_file" "web_host_ini" {
    filename = "../inventory/le_manager"
    content  = "${local.le_manager_host_ini_content}"
    file_permission = "0644"
}