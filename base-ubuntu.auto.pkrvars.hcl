// VM Guest OS metadata
vm_guest_os_language  = "en_US"
vm_guest_os_keyboard  = "us"
vm_guest_os_timezone  = "UTC"
vm_guest_os_family    = "linux"
vm_guest_os_name      = "ubuntu"
vm_guest_os_version   = "20.04-lts"
vm_guest_os_type      = "ubuntu64Guest"

// VM hardware config
vm_firmware     = "efi-secure"
vm_cdrom_type   = "sata"
vm_cpu_count    = 4
vm_cpu_cores    = 2
vm_cpu_hot_add  = false
vm_mem_size     = 16384
vm_mem_hot_add  = false
vm_disk_size    = 102400
vm_disk_controller_type   = ["pvscsi"]
vm_disk_thin_provisioned  = true
vm_network_card = "vmxnet3"

// Removable media
iso_datastore      = "ais-nas"
iso_path           = "contentlib-3524e4de-5a42-4f29-afbb-0db14039670b/36df17ff-faf9-4a1c-9333-32c9c0861f5e"
iso_file           = "ubuntu-20.04.5-live-server-amd64.iso"
iso_checksum_type  = "sha256"
iso_checksum_value = "5035be37a7e9abbdc09f0d257f3e33416c1a0fb322ba860d42d74aa75c3468d4"

// Content library config
convert_to_template     = false
content_library_name    = "ais-vm-templates"
content_library_ovf     = true
content_library_destroy = false
content_library_skip_export = false

// Boot config
vm_boot_order = "disk,cdrom"
vm_boot_wait  = "5s"

// SSH config
static_ip_address      = "10.11.1.165/21"
ssh_username           = "tknob"
ssh_password           = "REDACTED"
ssh_password_encrypted = "REDACTED"
ssh_key                = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDYC93Ht24wJdP64weo6OrwI5v79ghlWFJUeMWSDyHCwLzA3v3z3bero6wY2gQx1kBuyX54Ghb1lib6BOwUseFkqoDsB+9NoYoLveGuVlX9zNCiWcVg6jlYw6nsEl+3jew8sAL3Cx7Jiwgr9nYPEU1jsEErxqCDgByQ82Uy1jPYRwbVnRBSXTGCLgimFgsrOeE/PYZDHVq/Uto73DOF8x1VLyRn0khLz3ODd0nEWaYrTSNCgIdK1MEyYgqbLqXo+MPuyvOUzQAeLMDdNknilR26fB+H1U5um+usLbPS2jM5fzlLr31w7y5iV0kYa5MhSH/WO1Ooxd9c4fJ7pv55jxpr tknob@L-TKNOB-3"
communicator_port     = 22
communicator_timeout  = "5m"

// Provisioning config
data_source       = "http"
http_ip           = null
http_port_min     = 8000
http_port_max     = 8099
ip_wait_timeout   = "5m"
shutdown_timeout  = "5m"
