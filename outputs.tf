output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "jenkins_private_ip" {
  value = aws_instance.jenkins.private_ip
}

output "docker_host_stage_private_ip" {
  value = aws_instance.docker-host-stage.private_ip
}

output "docker_host_prod_private_ip" {
  value = aws_instance.docker-host-prod.private_ip
}

output "nexus_private_ip" {
  value = aws_instance.nexus.private_ip
}

output "sonarqube_private_ip" {
  value = aws_instance.sonarqube.private_ip
}

output "ansible_private_ip" {
  value = aws_instance.ansible.private_ip
}