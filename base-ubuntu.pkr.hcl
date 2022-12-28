// Packer config

packer {
  required_version = ">= 1.8.5"
  required_plugins {
    vsphere = {
      version = ">= v1.1.1"
      source  = "github.com/hashicorp/vsphere"
    }
  }
}

locals {
  build_by          = "Built by: HashiCorp Packer ${packer.version}"
  build_date        = formatdate("YYYY-MM-DD hh:mm ZZZ", timestamp())
  build_description = "Built on: ${local.build_date}\n${local.build_by}"
  iso_paths         = ["[${var.iso_datastore}] ${var.iso_path}/${var.iso_file}"] 
  iso_checksum      = "${var.iso_checksum_type}:${var.iso_checksum_value}"
  manifest_date     = formatdate("YYYY-MM-DD hh:mm:ss", timestamp())
  manifest_path     = "${path.cwd}/manifests/"
  manifest_output   = "${local.manifest_path}${local.manifest_date}.json"
  ovf_export_path   = "${path.cwd}/artifacts/${local.vm_name}"
  data_source_content = {
    "/meta-data" = file("data/meta-data")
    "/user-data" = templatefile("data/user-data.pkrtpl.hcl", {
      static_ip_address      = var.static_ip_address
      ssh_username           = var.ssh_username
      ssh_password           = var.ssh_password
      ssh_password_encrypted = var.ssh_password_encrypted
      vm_guest_os_language   = var.vm_guest_os_language
      vm_guest_os_keyboard   = var.vm_guest_os_keyboard
      vm_guest_os_timezone   = var.vm_guest_os_timezone
    })
  }
  data_source_command = var.data_source == "http" ? "ds=\"nocloud-net;seedfrom=http://{{.HTTPIP}}:{{.HTTPPort}}/\"" : "ds=\"nocloud\""
  vm_name             = "${var.vm_guest_os_family}-${var.vm_guest_os_name}-${var.vm_guest_os_version}"
}

source "vsphere-iso" "ubuntu-host" {

  // vCenter server config
  vcenter_server      = var.vsphere_endpoint
  username            = var.vsphere_username
  password            = var.vsphere_password
  insecure_connection = var.vsphere_insecure_connection

  // vSphere ESXi host config
  datacenter = var.vsphere_datacenter
  host       = var.vsphere_esxhost
  datastore  = var.vsphere_datastore

  // Virtual Machine Settings
  vm_name              = local.vm_name
  guest_os_type        = var.vm_guest_os_type
  firmware             = var.vm_firmware
  CPUs                 = var.vm_cpu_count
  cpu_cores            = var.vm_cpu_cores
  CPU_hot_plug         = var.vm_cpu_hot_add
  RAM                  = var.vm_mem_size
  RAM_hot_plug         = var.vm_mem_hot_add
  cdrom_type           = var.vm_cdrom_type
  disk_controller_type = var.vm_disk_controller_type
  storage {
    disk_size             = var.vm_disk_size
    disk_thin_provisioned = var.vm_disk_thin_provisioned
  }
  network_adapters {
    network      = var.vsphere_network
    network_card = var.vm_network_card
  }
  remove_cdrom         = var.remove_cdrom
  tools_upgrade_policy = var.tools_upgrade_policy

  // Removable Media Settings
  iso_paths    = local.iso_paths
  iso_checksum = local.iso_checksum
  http_content = var.data_source == "http" ? local.data_source_content : null
  cd_content   = var.data_source == "disk" ? local.data_source_content : null
  cd_label     = var.data_source == "disk" ? "cidata" : null

  // Boot and Provisioning Settings
  http_ip       = var.data_source == "http" ? var.http_ip : null
  http_port_min = var.data_source == "http" ? var.http_port_min : null
  http_port_max = var.data_source == "http" ? var.http_port_max : null
  boot_order    = var.vm_boot_order
  boot_wait     = var.vm_boot_wait
  boot_command = [
    "<esc><wait>",
    "linux /casper/vmlinuz --- autoinstall ${local.data_source_command}",
    "<enter><wait>",
    "initrd /casper/initrd",
    "<enter><wait>",
    "boot",
    "<enter>"
  ]
  ip_wait_timeout  = var.ip_wait_timeout
  shutdown_command = "echo '${var.ssh_password}' | sudo -S -E shutdown -P now"
  shutdown_timeout = var.shutdown_timeout

  // SSH config
  communicator       = "ssh"
  ssh_username       = var.ssh_username
  ssh_password       = var.ssh_password
  ssh_port           = var.communicator_port
  ssh_timeout        = var.communicator_timeout

  // Template + content library config
  convert_to_template = var.convert_to_template
  dynamic "content_library_destination" {
    for_each = var.content_library_name != null ? [1] : []
    content {
      library     = var.content_library_name
      description = local.build_description
      ovf         = var.content_library_ovf
      destroy     = var.content_library_destroy
      skip_import = var.content_library_skip_export
    }
  }

  // OVF export config
  dynamic "export" {
    for_each = var.ovf_export_enabled == true ? [1] : []
    content {
      name  = local.vm_name
      force = var.ovf_export_overwrite
      options = [
        "extraconfig"
      ]
      output_directory = local.ovf_export_path
    }
  }
}

// Build + provisioner definitions

build {
  sources = ["source.vsphere-iso.ubuntu-host"]

}

