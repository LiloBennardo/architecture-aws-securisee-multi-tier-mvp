#!/bin/bash
# cloud-init user-data script pour initialiser l'instance applicative (page 5 du rapport).
# Adapté à partir du rapport fourni. Ajustez selon vos besoins réseau/SG.

cat > /tmp/cloud-config.yml <<'EOF'
#cloud-config
timezone: Europe/Paris

package_update: true
package_upgrade: true

packages:
  - apt-transport-https
  - bash-completion
  - ca-certificates
  - curl
  - git
  - uidmap
  - awscli

runcmd:
  # Installer Docker
  - curl -fsSL https://get.docker.com -o get-docker.sh && sudo sh get-docker.sh
  # Ajouter l'utilisateur ubuntu au groupe docker
  - sudo usermod -aG docker ubuntu
  # Activer Docker au démarrage
  - sudo systemctl enable docker && sudo systemctl start docker
  # Cloner le dépôt de l'application
  - git clone https://github.com/app-generator/flask-datta-able.git /home/ubuntu/flask-datta-able
  # (Optionnel) Construire et lancer le container
  - |
    cd /home/ubuntu/flask-datta-able
    sudo docker build -t flask-datta-able:latest .
    sudo docker run -d -p 80:5000 --name flask-app flask-datta-able:latest
EOF

# Appliquer la configuration cloud-config générée
cloud-init single --file /tmp/cloud-config.yml --name init-aws-projet-e4 || true


