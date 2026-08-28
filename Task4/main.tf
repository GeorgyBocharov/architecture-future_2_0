terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

provider "yandex" {
  zone      = var.zone
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

locals {
  all_vm_names = toset(concat(var.node_names, var.stateful_names))
}

resource "yandex_vpc_network" "med" {
  name = "med-net"
}

resource "yandex_vpc_subnet" "med" {
  name           = "med-subnet-a"
  zone           = var.zone
  network_id     = yandex_vpc_network.med.id
  v4_cidr_blocks = [var.subnet_cidr]
}

resource "yandex_vpc_security_group" "med" {
  name       = "med-k8s-sg"
  network_id = yandex_vpc_network.med.id

  ingress {
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  ingress {
    protocol       = "TCP"
    port           = 6443
    v4_cidr_blocks = [var.admin_cidr]
  }

  ingress {
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    port           = 5432
    v4_cidr_blocks = [var.subnet_cidr]
  }

  ingress {
    protocol       = "TCP"
    port           = 6379
    v4_cidr_blocks = [var.subnet_cidr]
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_disk" "boot" {
  for_each = local.all_vm_names

  name     = "${each.key}-boot"
  type     = "network-ssd"
  zone     = var.zone
  image_id = data.yandex_compute_image.ubuntu.image_id
  size     = var.boot_disk_gb
}

resource "yandex_compute_instance" "vm" {
  for_each = local.all_vm_names

  name = each.key
  zone = var.zone

  resources {
    cores  = var.cores
    memory = var.memory_gb
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot[each.key].id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.med.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.med.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }
}
