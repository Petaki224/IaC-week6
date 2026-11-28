# IaC week 6 - Hybrid cloud

Lab 6. Ik gebruik Proxmox in mijn homelab in plaats van ESXi.

## Wat zet deze code op

- **2 VM's op Proxmox:** wp-1 en wp-2, allebei met WordPress in Docker
- **2 VM's in Azure:** db-1 met MariaDB in Docker, en vm-2 met alleen de basis (user en ssh key)
- **De connectie:** WordPress op Proxmox gebruikt de database op db-1 in Azure
- De firewall in Azure laat alleen mijn thuis IP toe op poort 22 (ssh) en 3306 (database)

Alles wordt uitgerold met GitHub Actions bij een push.

## Pipeline

1. **check:** terraform fmt, terraform validate, tflint en een syntax check van het playbook
2. **infra:** terraform maakt de 4 VM's aan
3. **config:** ansible installeert docker en start de containers, met mijn eigen roles van Ansible Galaxy
4. **test:** kijkt of WordPress werkt (dat lukt alleen als de database in Azure bereikbaar is)

Opruimen gaat met de workflow **Destroy**, die start je met de hand.

## Waarom een linter

Ik gebruik tflint in de check stap. Die vindt fouten en dingen die tegen de best practices van Terraform ingaan, voordat er iets wordt uitgerold. Als het fout gaat stopt de pipeline meteen en worden er geen VM's gemaakt.

## Waarom Terraform de inventory en cloud-init maakt

De IP adressen zijn pas bekend als de VM's er zijn. Proxmox krijgt ze via DHCP en Azure geeft bij elke deploy een nieuw publiek IP. Daarom maakt Terraform zelf de Ansible inventory. Ook de cloud-init bestanden zijn templates waar Terraform de hostname, user en ssh key in zet.

Het kon ook anders, bijvoorbeeld een inventory met de hand bijhouden. Maar bij programmeren heb ik geleerd om zo weinig mogelijk hardcoded te doen. In week 4 liet ik Terraform al een inventory maken en dat werkte goed, dus dat heb ik hier ook gedaan. Zo hoef ik na een nieuwe deploy niks met de hand aan te passen.

## SSH keys

- **Proxmox:** de public key ~/.ssh/homelab.pub komt via cloud-init op de VM's
- **Azure:** de ssh key "azure" die ik eerder naar Azure heb geüpload
- Ansible logt in met de private keys, die staan alleen op mijn beheer machine (mini02)
- Inloggen met een wachtwoord kan niet, alleen met een key

## Best practices

- **Geen secrets in de code:** tokens, het database wachtwoord en de Azure login staan in GitHub Secrets
- **Service principal voor Azure:** die mag alleen in de resource group rg-iac en niet meer
- **Firewall:** alleen mijn eigen IP mag bij ssh en de database
- **Variabelen** in plaats van vaste waardes
- **Eigen roles op Ansible Galaxy:** petaki224.role_docker en petaki224.role_compose
- **Eerst testen, dan uitrollen:** fmt, validate, tflint en syntax check
- **Terraform state** staat niet in git
- **Destroy workflow** zodat Azure geen geld blijft kosten

## Tot slot

Alvast bedankt voor het nakijken van deze opdracht. Dit vak heeft mijn interesse in DevOps en IaC aangewakkerd en ik wil hier na mijn afstuderen ook verder in.
