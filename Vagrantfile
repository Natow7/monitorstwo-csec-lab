# -*- mode: ruby -*-
# HTB "MonitorsTwo" style lab
# Ubuntu 20.04 VM + deliberately outdated Docker Engine (CVE-2021-41091)
# running a Cacti 1.2.22 (CVE-2022-46169) + MariaDB docker-compose stack.
#
# ISOLATE THIS. It is intentionally vulnerable. See README.md.

Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/focal64"
  config.vm.hostname = "monitorstwo-lab"

  # Host-only network - NOT bridged, NOT exposed to the internet.
  config.vm.network "private_network", ip: "192.168.56.10"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "monitorstwo-lab"
    vb.memory = 2048
    vb.cpus = 2
  end

  config.vm.provision "shell", path: "provision/01-docker.sh"
  config.vm.provision "shell", path: "provision/02-users.sh"
  config.vm.provision "shell", path: "provision/03-deploy-lab.sh"

  config.vm.post_up_message = <<-MSG
    Lab is up.
    Web app:  http://192.168.56.10/
    SSH:      vagrant ssh   (root on the VM itself)
    Next step: read README.md -> "One-time facilitator setup"
    to seed the marcus user before you present.
  MSG
end
