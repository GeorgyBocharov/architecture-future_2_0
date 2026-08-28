variable "cloud_id" {
  type        = string
  description = "Yandex Cloud ID (создаётся вручную в консоли)"
}

variable "folder_id" {
  type        = string
  description = "Folder ID (создаётся вручную в консоли)"
}

variable "zone" {
  type        = string
  description = "Зона доступности"
  default     = "ru-central1-a"
}

variable "subnet_cidr" {
  type        = string
  description = "CIDR подсети кластера"
  default     = "10.10.0.0/24"
}

variable "admin_cidr" {
  type        = string
  description = "Откуда разрешены SSH и Kubernetes API"
  default     = "0.0.0.0/0"
}

variable "node_names" {
  type        = list(string)
  description = "Имена k8s-нод"
  default     = ["k8s-1", "k8s-2", "k8s-3"]
}

variable "stateful_names" {
  type        = list(string)
  description = "VM вне k8s: nginx ЛК, gateway, Redis, PostgreSQL"
  default     = ["patient-nginx", "api-gateway", "redis", "emr-db", "schedule-db"]
}

variable "boot_disk_gb" {
  type    = number
  default = 15
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory_gb" {
  type    = number
  default = 2
}

variable "ssh_public_key_path" {
  type        = string
  description = "Путь к публичному SSH-ключу (ключ создаётся вручную)"
  default     = "~/.ssh/id_rsa.pub"
}
