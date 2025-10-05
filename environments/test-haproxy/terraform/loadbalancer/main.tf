resource "openstack_lb_loadbalancer_v2" "haproxy_lb" {
    name = "${var.environment}-haproxy-lb"
    vip_subnet_id = data.openstack_networking_network_v2.network.subnets[0]
    loadbalancer_provider = "ovn"
}

resource "openstack_lb_listener_v2" "haproxy_port_80_listener" {
    name            = "80 Listener"
    protocol        = "TCP"
    protocol_port   = 80
    loadbalancer_id = resource.openstack_lb_loadbalancer_v2.haproxy_lb.id
}

resource "openstack_lb_pool_v2" "haproxy_port_80_pool" {
    name        = "80 Pool"
    protocol    = "TCP"
    lb_method   = "SOURCE_IP_PORT"
    listener_id = resource.openstack_lb_listener_v2.haproxy_port_80_listener.id
}

resource "openstack_lb_monitor_v2" "haproxy_port_80_monitor" {
    name        = "haproxy 80 port Monitor"
    pool_id     = resource.openstack_lb_pool_v2.haproxy_port_80_pool.id
    type        = "TCP"
    delay       = 20
    timeout     = 10
    max_retries = 5
}

resource "local_file" "haproxy_lb_80_pool" {
    content  = resource.openstack_lb_pool_v2.haproxy_port_80_pool.id
    filename = "../haproxy_80_pool_id.txt"
}

resource "openstack_lb_listener_v2" "haproxy_port_443_listener" {
    name            = "443 Listener"
    protocol        = "TCP"
    protocol_port   = 443
    loadbalancer_id = resource.openstack_lb_loadbalancer_v2.haproxy_lb.id
}

resource "openstack_lb_pool_v2" "haproxy_port_443_pool" {
    name        = "443 Pool"
    protocol    = "TCP"
    lb_method   = "SOURCE_IP_PORT"
    listener_id = resource.openstack_lb_listener_v2.haproxy_port_443_listener.id
}

resource "openstack_lb_monitor_v2" "haproxy_port_443_monitor" {
    name        = "haproxy 443 port Monitor"
    pool_id     = resource.openstack_lb_pool_v2.haproxy_port_443_pool.id
    type        = "TCP"
    delay       = 20
    timeout     = 10
    max_retries = 5
}

resource "local_file" "haproxy_lb_443_pool" {
    content  = resource.openstack_lb_pool_v2.haproxy_port_443_pool.id
    filename = "../haproxy_443_pool_id.txt"
}

resource "openstack_lb_listener_v2" "haproxy_port_22_listener" {
    name            = "22 Listener"
    protocol        = "TCP"
    protocol_port   = 22
    loadbalancer_id = resource.openstack_lb_loadbalancer_v2.haproxy_lb.id
}

resource "openstack_lb_pool_v2" "haproxy_port_22_pool" {
    name        = "22 Pool"
    protocol    = "TCP"
    lb_method   = "SOURCE_IP_PORT"
    listener_id = resource.openstack_lb_listener_v2.haproxy_port_22_listener.id
}

resource "openstack_lb_monitor_v2" "haproxy_port_22_monitor" {
    name        = "haproxy 22 port Monitor"
    pool_id     = resource.openstack_lb_pool_v2.haproxy_port_22_pool.id
    type        = "TCP"
    delay       = 20
    timeout     = 10
    max_retries = 5
}

resource "local_file" "haproxy_lb_22_pool" {
    content  = resource.openstack_lb_pool_v2.haproxy_port_22_pool.id
    filename = "../haproxy_22_pool_id.txt"
}