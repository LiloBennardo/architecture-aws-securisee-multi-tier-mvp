# 🚀 RAPPORT : Projet AWS - Architecture Cloud Multi-Tier 

**Auteurs :** Lilo 
**Date de Réalisation :** 21/02/2025


---

### Consignes Officielles

Le document de consigne détaillé du projet (incluant les exigences de DevSecOps, de sauvegarde et de documentation) est disponible ici :

[**Lien vers la Consigne du Projet E4 (PDF)**](ConsigneProjetAWS.pdf)

---


<p align="center"><img src="images/0.jpg" alt="image aws"/></p>


## Sommaire
1. Introduction  
2. Partie 1 : Architecture AWS (VPC01)  
   - A. Lancement de l'Instance EC2 et Sécurité  
   - B. Configuration du Réseau et Routage Public  
   - C. Isolation du Serveur de Test et NAT Gateway  
   - D. Base de Données RDS et Déploiement d'Application  
3. Partie 2 : Création d’un 2ème Environnement (VPC02) et Peering  
4. Conclusion  

---

## 1. Introduction
Pour démarrer le projet, nous avons procédé à la création et à l'organisation d'une infrastructure AWS répondant aux exigences du client : sécurité, haute mise à l'échelle (BDD) et optimisation des coûts (MVP).

### Schéma de l'Infra
<p align="center"><img src="images/1.png" alt="Schéma de l'infrastructure VPC01 et VPC02 (Peering)"/></p>

---

## 2. Partie 1 : Architecture AWS (VPC01)

<p align="center"><img src="images/2.png" alt="Schéma de l'infrastructure VPC01 et VPC02 (Peering)"/></p>


Pour assurer une connexion sécurisée à notre instance, nous allons générer 
une paire de clés SSH composée d'une clé privée et d'une clé publique. La 
clé privée restera confidentielle sur notre machine, tandis que la clé publique 
sera ajoutée à l’instance. Cette méthode d’authentification renforce la 
sécurité en éliminant l’utilisation de mots de passe et en réduisant les risques 
d’accès non autorisé.

<p align="center"><img src="images/3.png" alt="paire de clés"/></p>

### A. Lancement de l'Instance EC2 et Sécurité
Nous avons commencé par la création de l’Instance EC2 principale (`server01-team-l`) destinée à héberger l'application web.

<p align="center"><img src="images/4.png" alt="Lancement de l'Instance EC2 server01-team-l"/></p>

Pour une connexion sécurisée, nous avons généré une **paire de clés SSH** (clé privée confidentielle et clé publique ajoutée à l’instance), renforçant l’authentification sans mot de passe.

#### Étapes de Configuration Clés
- **Association du VPC avec le Subnet Public** : le VPC est associé à un subnet public via une Internet Gateway (IGW) pour la connectivité Internet.
- **Attribution d’une Adresse IP Publique** : pour l'accès public à l'application.
- **Création d’un Groupe de Sécurité** : règles strictes, dont le port 22 (SSH) pour l’administration.

L’utilisation de **Cloud-Init** a permis d'automatiser la configuration de l’instance, incluant la préinstallation de **Docker**, les mises à jour et les mises à niveau du système.

<p align="center"><img src="images/5.png" alt="cloudinit"/></p>

### B. Configuration du Réseau et Routage Public
#### Gestion de la Table de Routage
La table de routage associée au subnet public contient deux règles essentielles :
1. `10.0.0.0/16` → `Local` : communication interne au VPC.  
2. `0.0.0.0/0` → `igw-xxxxxxxxxxxxxxx` : trafic sortant vers l’**Internet Gateway (IGW)**.

<p align="center"><img src="images/6.png" alt="Table de Routage du Subnet Public associée à l'Internet Gateway (IGW)"/></p>

<p align="center"><img src="images/7.png" alt="Lancement du Server de Test dans un Subnet Privé (Désactivation de l'IP Publique)"/></p>

### C. Isolation du Serveur de Test et NAT Gateway
#### Déploiement d’un Serveur de Test dans un Subnet Privé
Le serveur de test (`servertest-team-l`) a été déployé dans un **subnet privé** sans IP publique pour empêcher tout accès direct à Internet.

#### Association du VPC avec un Subnet Privé 
- Le serveur de test sera déployé dans un subnet privé, ce qui empêche 
tout accès direct à Internet et limite les risques de compromission. 
- Pour renforcer la sécurité, l’attribution automatique d’une adresse IP 
publique sera désactivée.

<p align="center"><img src="images/8.png" alt="Lancement du Server de Test dans un Subnet Privé (Désactivation de l'IP Publique)"/></p>

#### Mise en Place des Règles de Sécurité
- Accès limité aux ressources internes du VPC (Instance d'Application uniquement).  
- Blocage des connexions SSH directes depuis Internet.  
- Autorisation du trafic interne ciblé pour un cloisonnement efficace.  



<p align="center"><img src="images/9.png" alt="Configuration des Règles de Sécurité du Serveur de Test (Trafic Entrant/Sortant)"/></p>

#### Ajout d’une Passerelle NAT (NAT Gateway)
Une **NAT Gateway** a été déployée dans un subnet public, associée à une IP publique, permettant aux instances privées d'accéder à Internet.

<p align="center"><img src="images/10.jpg" alt="Création et configuration de la NAT Gateway"/></p>

**Mise à Jour de la Table de Routage du Subnet Privé :** redirection de tout le trafic sortant (`0.0.0.0/0`) vers la NAT Gateway afin de permettre les mises à jour système depuis les subnets privés.  

<p align="center"><img src="images/11.png" alt="Mise à jour de la Table de Routage Privée vers la NAT Gateway"/></p>

#### Validation de la Connectivité
1. **Test de Connexion SSH** à `server01-team-l` via son IP publique (port 22).  
2. **Connexion à l'Instance 02 (Privée)** via l’instance 01 (bastion) en IP privée.  

<p align="center"><img src="images/12.png" alt="connectivite"/></p>

3. **Test d’Accès à Internet (Ping)** depuis le serveur de test via la NAT Gateway.  



<p align="center"><img src="images/13.png" alt="connectivite"/></p>

```bash
# Exemple de test de ping depuis le serveur privé
servertest-team-l:~$ ping 8.8.8.8
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
...
```

### D. Base de Données RDS et Déploiement d'Application
**Base de Données RDS**  
- Déploiement en subnet privé, accessible uniquement depuis les instances du VPC.  
- Scalabilité et sauvegardes automatiques activées.  
- SG RDS : trafic autorisé uniquement depuis le SG de l’instance d’application (`server01-team-l`). 

<p align="center"><img src="images/14.png" alt="connectivite"/></p>

<p align="center"><img src="images/15.png" alt="connectivite"/></p>

**Déploiement de l'Application (Docker)**  
- Fichier `.env` : variables pour l’endpoint privé RDS et les identifiants. 

<p align="center"><img src="images/16.png" alt="env"/></p>


- Fichier `Dockerfile` : inclut `RUN flask db init`, `migrate`, `upgrade` pour initialiser le schéma.  

<p align="center"><img src="images/17.png" alt="run"/></p>

<p align="center"><img src="images/18.png" alt="dockercompose"/></p>

- L’accès à l’application

<p align="center"><img src="images/19.png" alt="webapp"/></p>

- Vérification : accès appli et tables MySQL créées.  

<p align="center"><img src="images/20.png" alt="webapp"/></p>



---

## 3. Partie 2 : Création d’un 2ème Environnement (VPC02) et Peering
### Introduction
Un VPC02 (public + privé) a été créé pour l’équipe IA, avec connectivité privée vers VPC01.

<p align="center"><img src="images/21.png" alt="vpc01-vpc02"/></p>

### A. Connexion d’Appairage (VPC Peering)
- Établissement d’un peering non transitoire entre VPC01 et VPC02 pour trafic privé.  
- Objectifs : sécurité, isolation, faible latence.  

<p align="center"><img src="images/22.png" alt="connexion"/></p>


### B. Mise à Jour des Tables de Routage
- **VPC01** : route vers le CIDR de VPC02 (ex. `192.x.x.x/xx`) via le peering.  

<p align="center"><img src="images/23.png" alt="tablevpc01"/></p>

- **VPC02** : route vers le CIDR de VPC01 (ex. `10.x.x.x/xx`) via le peering.  

<p align="center"><img src="images/24.png" alt="tablevpc02"/></p>

### C. NAT Gateway dans VPC02
Une NAT Gateway a été ajoutée dans VPC02 pour permettre aux instances du subnet privé d’accéder à Internet pour les mises à jour.

<p align="center"><img src="images/25.png" alt="nat"/></p>

### D. Connexion Inter-VPC
Test SSH réussi entre une instance du VPC01 et une instance du VPC02, confirmant le bon fonctionnement du peering.

<p align="center"><img src="images/26.png" alt="test ssh instance vpc01-vpc02"/></p>

---

## 4. Conclusion
Ce projet a permis de déployer une architecture cloud robuste et sécurisée sur AWS.

Compétences acquises :
- Architecture et sécurité réseau : VPC, routage, subnets privés, NAT Gateway, SG.  
- DevSecOps : automatisation (Cloud-Init), conteneurisation (Docker).  
- Scalabilité/évolutivité : VPC Peering pour séparer et connecter des environnements.  
- Optimisation : respect des contraintes MVP et de coûts.

---

