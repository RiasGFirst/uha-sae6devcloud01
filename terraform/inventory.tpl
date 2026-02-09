[all]
%{ for vm in hosts ~}
${vm.name} ansible_host=${vm.ip_addr}
%{ endfor ~}

[main_srv]
%{ for vm in hosts ~}
%{ if vm.type == "main-srv" ~}
${vm.name} ansible_host=${vm.ip_addr}
%{ endif ~}
%{ endfor ~}

[k3s]
%{ for vm in hosts ~}
%{ if vm.type == "k3s" ~}
${vm.name} ansible_host=${vm.ip_addr}
%{ endif ~}
%{ endfor ~}

[all:vars]
ansible_user=${user}
ansible_ssh_pass=${ssh_pass}