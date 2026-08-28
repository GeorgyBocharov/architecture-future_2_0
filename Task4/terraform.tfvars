cloud_id  = "b1gxxxxxxxxxxxxxxxxxxxx"
folder_id = "b1gxxxxxxxxxxxxxxxxxxxx"
zone      = "ru-central1-a"

subnet_cidr = "10.10.0.0/24"
admin_cidr  = "0.0.0.0/0"

node_names     = ["k8s-1", "k8s-2", "k8s-3"]
stateful_names = ["patient-nginx", "api-gateway", "redis", "emr-db", "schedule-db"]
boot_disk_gb = 15
cores        = 2
memory_gb    = 2

ssh_public_key_path = "~/.ssh/id_rsa.pub"
