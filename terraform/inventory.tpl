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

[k3s:children]
k3s_master
k3s_worker

[k3s_master]
%{ for vm in hosts ~}
%{ if vm.type == "k3s" && strcontains(vm.name, "master") ~}
${vm.name} ansible_host=${vm.ip_addr}
%{ endif ~}
%{ endfor ~}

[k3s_worker]
%{ for vm in hosts ~}
%{ if vm.type == "k3s" && !strcontains(vm.name, "master") ~}
${vm.name} ansible_host=${vm.ip_addr}
%{ endif ~}
%{ endfor ~}

[all:vars]
ansible_user=${user}