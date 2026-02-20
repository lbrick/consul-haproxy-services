# module "web_secgroup" {
#     source = "../../nesi-modules/terraform/modules/flexi/flexi_security_group"
#     name = "web-server-secgroup"
#     rules = [
#         {
#             ports = [80,443]
#             protocol = "tcp"
#             cidr = "0.0.0.0/0"
#         },
#         {
#             ports = [22]
#             protocol = "tcp"
#             cidr = "10.1.0.19/32"
#         }
#     ]
# }

# module "web_server_instance_01" {
#     source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

#     instance = {
#         name          = "${var.environment}-web-server-01",
#         image_name    = var.image_name,
#         # image_visibility = "private",
#         flavor_name   = var.instance_flavour,
#         volume_size   = 40,
#         assign_fip    = false,
#         keypair       = var.key_pair,
#         # servergroup_id = openstack_compute_servergroup_v2.web_server_group.id,
#         networks = [
#           {
#             name            = var.network,
#             access_network  = true,
#             security_groups = [
#               module.web_secgroup.this.id
#             ]
#           }
#         ]
#     }
# }

# module "web_server_instance_02" {
#     source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

#     instance = {
#         name          = "${var.environment}-web-server-02",
#         image_name    = var.image_name,
#         # image_visibility = "private",
#         flavor_name   = var.instance_flavour,
#         volume_size   = 40,
#         assign_fip    = false,
#         keypair       = var.key_pair,
#         # servergroup_id = openstack_compute_servergroup_v2.web_server_group.id,
#         networks = [
#           {
#             name            = var.network,
#             access_network  = true,
#             security_groups = [
#               module.web_secgroup.this.id
#             ]
#           }
#         ]
#     }
# }

# module "web_server_instance_03" {
#     source = "../../nesi-modules/terraform/modules/flexi/flexi_multi_network_volume_instance"

#     instance = {
#         name          = "${var.environment}-web-server-03",
#         image_name    = var.image_name,
#         # image_visibility = "private",
#         flavor_name   = var.instance_flavour,
#         volume_size   = 40,
#         assign_fip    = false,
#         keypair       = var.key_pair,
#         # servergroup_id = openstack_compute_servergroup_v2.web_server_group.id,
#         networks = [
#           {
#             name            = var.network,
#             access_network  = true,
#             security_groups = [
#               module.web_secgroup.this.id
#             ]
#           }
#         ]
#     }
# }

# # Generate ansible host.ini file
# locals {
#     web_instances_list = [
#         {
#         name          = "${var.environment}-web-server-01"
#         internal_ip   = values(module.web_server_instance_01.instance_ips)[0]
#         },
#         {
#         name          = "${var.environment}-web-server-02"
#         internal_ip   = values(module.web_server_instance_02.instance_ips)[0]
#         },
#         {
#         name          = "${var.environment}-web-server-03"
#         internal_ip   = values(module.web_server_instance_03.instance_ips)[0]
#         }
#     ]

#     web_host_ini_content = templatefile("${path.module}/../../common/terraform/multi-node-inventory.tpl", {
#         instances = local.web_instances_list
#         ansible_user = "rocky"
#         bastion_fip = var.bastion_ip
#         bastion = true
#         freeipa_domain = var.freeipa_domain
#         vm_private_key_file = var.local_key_file
#         ansible_group_name = "web_servers"
#     })
# }

# resource "local_file" "web_host_ini" {
#     filename = "../inventory/web"
#     content  = "${local.web_host_ini_content}"
#     file_permission = "0644"
# }