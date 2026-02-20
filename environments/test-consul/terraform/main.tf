resource "openstack_compute_servergroup_v2" "consul_server_group" {
  name     = "consul-server-group"
  policies = ["anti-affinity"]
}

module "consul_vpn_secgroup" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_security_group"
    name = "consul-server-secgroup"
    rules = [
        {
            ports = [8301,8302,8600]
            protocol = "udp"
            cidr = "10.1.0.0/24"
        },
        {
            ports = [8201,8300,8301,8302,8500,8600]
            protocol = "tcp"
            cidr = "10.1.0.0/24"
        },
        {
            ports = [22]
            protocol = "tcp"
            cidr = "10.1.0.19/32"
        },
        {
            ports = [8200]
            protocol = "tcp"
            cidr = "0.0.0.0/0"
        }
    ]
}

module "consul_server_instance_01" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-consul-server-01",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.consul_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.consul_vpn_secgroup.this.id
            ]
          }
        ]
    }
}

module "consul_server_instance_02" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-consul-server-02",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.consul_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.consul_vpn_secgroup.this.id
            ]
          }
        ]
    }
}

module "consul_server_instance_03" {
    source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-consul-server-03",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.consul_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.consul_vpn_secgroup.this.id
            ]
          }
        ]
    }
}

# Generate ansible host.ini file
locals {
    consul_instances_list = [
        {
        name          = "${var.environment}-consul-server-01"
        internal_ip   = values(module.consul_server_instance_01.instance_ips)[0]
        },
        {
        name          = "${var.environment}-consul-server-02"
        internal_ip   = values(module.consul_server_instance_02.instance_ips)[0]
        },
        {
        name          = "${var.environment}-consul-server-03"
        internal_ip   = values(module.consul_server_instance_03.instance_ips)[0]
        }
    ]

    consul_host_ini_content = templatefile("${path.module}/../../common/terraform/multi-node-inventory.tpl", {
        instances = local.consul_instances_list
        ansible_user = "rocky"
        bastion_fip = var.bastion_ip
        bastion = true
        freeipa_domain = var.freeipa_domain
        vm_private_key_file = var.local_key_file
        ansible_group_name = "consul_server"
    })
}

resource "local_file" "consul_host_ini" {
    filename = "../inventory/consul"
    content  = "${local.consul_host_ini_content}"
    file_permission = "0644"
}