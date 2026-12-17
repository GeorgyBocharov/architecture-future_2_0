output "k8s_external_ips" {
  description = "Публичные IP k8s-нод"
  value = {
    for name in var.node_names :
    name => yandex_compute_instance.vm[name].network_interface[0].nat_ip_address
  }
}

output "stateful_external_ips" {
  description = "Публичные IP nginx, gateway, redis, emr-db, schedule-db"
  value = {
    for name in var.stateful_names :
    name => yandex_compute_instance.vm[name].network_interface[0].nat_ip_address
  }
}

output "network_id" {
  value = yandex_vpc_network.med.id
}

output "subnet_id" {
  value = yandex_vpc_subnet.med.id
}

output "security_group_id" {
  value = yandex_vpc_security_group.med.id
}

output "boot_disk_ids" {
  value = {
    for name, disk in yandex_compute_disk.boot : name => disk.id
  }
}
