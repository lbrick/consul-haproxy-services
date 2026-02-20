resource "openstack_lb_loadbalancer_v2" "vault_lb" {
    name = "${var.environment}-vault-lb"
    vip_subnet_id = data.openstack_networking_network_v2.network.subnets[0]
    loadbalancer_provider = "ovn"
}

resource "openstack_lb_listener_v2" "vault_port_8200_listener" {
    name            = "8200 Listener"
    protocol        = "TCP"
    protocol_port   = 8200
    loadbalancer_id = resource.openstack_lb_loadbalancer_v2.vault_lb.id
}

resource "openstack_lb_pool_v2" "vault_port_8200_pool" {
    name        = "8200 Pool"
    protocol    = "TCP"
    lb_method   = "SOURCE_IP_PORT"
    listener_id = resource.openstack_lb_listener_v2.vault_port_8200_listener.id
}

resource "openstack_lb_monitor_v2" "vault_port_8200_monitor" {
    name        = "vault 8200 port Monitor"
    pool_id     = resource.openstack_lb_pool_v2.vault_port_8200_pool.id
    type        = "TCP"
    delay       = 20
    timeout     = 10
    max_retries = 5
}

resource "openstack_lb_member_v2" "vault_8200_members" {
    for_each = { for inst in local.consul_instances_list : inst.name => inst }

    name          = each.value.name
    pool_id       = openstack_lb_pool_v2.vault_port_8200_pool.id
    address       = each.value.internal_ip
    protocol_port = 8200
    subnet_id     = data.openstack_networking_network_v2.network.subnets[0]
}

resource "openstack_networking_floatingip_v2" "floatip_1" {
    pool = "external"
    description = "Created for Vault loadbalancer"
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
    floating_ip = openstack_networking_floatingip_v2.floatip_1.address
    port_id     = openstack_lb_loadbalancer_v2.vault_lb.vip_port_id
}