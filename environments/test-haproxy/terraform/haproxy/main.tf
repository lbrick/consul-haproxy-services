resource "openstack_compute_servergroup_v2" "haproxy_server_group" {
  name     = "haproxy-server-group"
  policies = ["anti-affinity"]
}

module "haproxy_secgroup" {
    source = "../../../nesi-modules/terraform/modules/flexi/flexi_security_group"
    name = "haproxy-server-secgroup"
    rules = [
        {
            ports = [80,443]
            protocol = "tcp"
            cidr = "0.0.0.0/0"
        },
        {
            ports = [22]
            protocol = "tcp"
            cidr = "0.0.0.0/0"
        },
        {
            ports = [2222,8404,8301]
            protocol = "tcp"
            cidr = "10.1.0.19/32"
        }
    ]
}

module "haproxy_server_instance_01" {
    source = "../../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-haproxy-server-01",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.haproxy_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.haproxy_secgroup.this.id
            ]
          }
        ]
    }
}

module "haproxy_server_instance_02" {
    source = "../../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-haproxy-server-02",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.haproxy_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.haproxy_secgroup.this.id
            ]
          }
        ]
    }
}

module "haproxy_server_instance_03" {
    source = "../../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

    instance = {
        name          = "${var.environment}-haproxy-server-03",
        image_name    = var.image_name,
        # image_visibility = "private",
        flavor_name   = var.instance_flavour,
        volume_size   = 40,
        assign_fip    = false,
        keypair       = var.key_pair,
        servergroup_id = openstack_compute_servergroup_v2.haproxy_server_group.id,
        networks = [
          {
            name            = var.network,
            access_network  = true,
            security_groups = [
              module.haproxy_secgroup.this.id
            ]
          }
        ]
    }
}

# Generate ansible host.ini file
locals {
    haproxy_instances_list = [
        {
        name          = "${var.environment}-haproxy-server-01"
        internal_ip   = values(module.haproxy_server_instance_01.instance_ips)[0]
        },
        {
        name          = "${var.environment}-haproxy-server-02"
        internal_ip   = values(module.haproxy_server_instance_02.instance_ips)[0]
        },
        {
        name          = "${var.environment}-haproxy-server-03"
        internal_ip   = values(module.haproxy_server_instance_03.instance_ips)[0]
        }
    ]

    haproxy_host_ini_content = templatefile("${path.module}/../../../common/terraform/multi-node-inventory.tpl", {
        instances = local.haproxy_instances_list
        ansible_user = "rocky"
        bastion_fip = var.bastion_ip
        bastion = true
        freeipa_domain = var.freeipa_domain
        vm_private_key_file = var.local_key_file
        ansible_group_name = "haproxy_server"
    })
}

resource "local_file" "haproxy_host_ini" {
    filename = "../../inventory/haproxy"
    content  = "${local.haproxy_host_ini_content}"
    file_permission = "0644"
}

resource "openstack_lb_member_v2" "haproxy_80_members" {
    for_each = { for inst in local.haproxy_instances_list : inst.name => inst }

    name          = each.value.name
    pool_id       = var.loadbalancer_80_pool_id
    address       = each.value.internal_ip
    protocol_port = 80
    subnet_id     = data.openstack_networking_network_v2.network.subnets[0]
}

resource "openstack_lb_member_v2" "haproxy_443_members" {
    for_each = { for inst in local.haproxy_instances_list : inst.name => inst }

    name          = each.value.name
    pool_id       = var.loadbalancer_443_pool_id
    address       = each.value.internal_ip
    protocol_port = 443
    subnet_id     = data.openstack_networking_network_v2.network.subnets[0]
}

resource "openstack_lb_member_v2" "haproxy_22_members" {
    for_each = { for inst in local.haproxy_instances_list : inst.name => inst }

    name          = each.value.name
    pool_id       = var.loadbalancer_22_pool_id
    address       = each.value.internal_ip
    protocol_port = 22
    subnet_id     = data.openstack_networking_network_v2.network.subnets[0]
}