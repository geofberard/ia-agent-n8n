# lf-agent-n8n

> ⚠️ Si vous trouvez `n8n` intéressant, n'hésitez pas à le remonter pour qu'on pérennise son usage chez LF.

## 🛠️ Setup

### 1. Lancer n8n en local

Ce projet permet de démarrer un conteneur `Docker` avec le script présent à la racine du projet : 
```bash
./start.sh
```

Ce script :
- Lance un conteneur Docker avec n8n en mode local
- Monte plusieurs volumes
    - pour la utiliser des fichiers locaux dans les workflows (`workflow_data`)
    - pour la persistance des workflows (`n8n_data`)
- Expose l’interface web sur le port **5678**
- Ajoute les certificats Netskope

ℹ️ Une fois démarré, il est accessible sur l'url : http://localhost:5678

### 2. Configuration de l'utilisateur n8n
Lors du premier lancement, n8n demandera de créer un compte administrateur. Ce compte est requis pour accéder à l’interface.

<img src="./docs/setup-owner-account.png" height="400px">

Il sera possible de modifier les informations plus tard dans les paramètres de l'application.

## 🚀 Premier Wokflow : "Lire un fichier local et notifier sur Slack"

### TL; DR;
Voila une vidéo de la configuration se trouve <a href="docs/workflow-creation.mov">ici</a>


### 🧩 Objectif

Créer un premier workflow automatisé dans n8n qui :
- Lit un fichier CSV des destinataires et des messages
- Envoie le message au destinataire sur slack

### 1. Création d'un nouveau workflow
Cliquer sur le bouton `Create Workflow` 

### 2. Déclencher le workflow manuellement
Cliquer sur le bouton `Add first step...` puis `Trigger manually`. Aucune configuration n'est nécéssaire, cela permettra de lancer le workflow en cliquant sur un bouton.

> ✅ **Vérification** : 
> 1. Cliquer sur le bouton `Execute workflow`
> 2. Une notification `Executed successfully` apparait
> 3. Le nœud Manual Trigger devenir vert

### 3. Lire un fichier CSV local

Ajouter un nœud `Read File(s) From Disk` en précisant 
- File Path : `/data/files/messages.csv` (que vous pourrez compléter).

> ✅ **Vérification** : 
> 1. Cliquer sur le bouton `Execute workflow`
> 2. Une notification `Executed successfully` apparait
> 3. En cliquand sur le noeux on voit dans le champ output les informations sur le fichier.

### 4. Convertir le contenu du CSV en JSON

Ajouter le nœud `Extract From File` avec l'opération `Extract From File`

> ✅ **Vérification** : 
> 1. Cliquer sur le bouton `Execute workflow`
> 2. Une notification `Executed successfully` apparait
> 3. En cliquand sur le noeux on voit dans le champ output les information formatées en json.

### 5. Utiliser ChatGPT pour reformuler le message

#### 🔧 Prérequis

🔐 Clé API OpenAI
1. Se logger à l'interface d'Open AI (https://auth.openai.com/log-in), mettre l'addresse email lf et cliquer sur `Continuer`
2. Aller sur https://platform.openai.com/settings/organization/api-keys
3. Générer une clé API sur le projet lesfurets
4. Dans n8n :
    - Sauvegarder le workflow en cours
    - Retourner dans Overview
    - Aller dans Credentials > New credential
    - Choisir `OpenAI API`
    - Coller la clé API dans le champ API Key
    - Enregistrer

### Dans le workflow

Ajouter un nœud `OpenAI` > `Message a model` et le configurer :
- Choisir votre Credential OpenAI
- Resource : `Text`
- Model : `GPT-4O`
- Prompt : `Réécris ce message dans un ton {{ $json["style"] }} en t'exprimant uniquement en {{ $json["language"] }} : "{{ $json["message"] }}`
- Temperature : 0.7 (optionnel, mais donne plus de variété)

> ✅ **Vérification** : 
> 1. Cliquer sur le bouton `Execute workflow`
> 2. Une notification `Executed successfully` apparait
> 3. En cliquand sur le noeux on voit le retour de ChatGPT.

### 6. Envoyer le message sur Slack

#### 🔧 Prérequis

🔐 Récupérer le token d'un bot installé dans le slack lf

TBD en attendant, demandez à gbe

🔐 Pour créer votre propre bot

1. Aller sur https://api.slack.com/apps
2. Créer une nouvelle app → `From scratch`
3. Donner un nom (ex. : n8n-bot) et sélectionner le Workspace `lesfurets`
4. Aller dans OAuth & Permissions et ajouter les Bot Token Scopes suivants :
    - chat:write (obligatoire pour envoyer des messages)
    - users:read (optionnel pour convertir un nom en ID Slack)
5. Aller dans `Install App` tout en haut de la page → `Request to Install`
6. Attendre la validation manuelle par l'admin (#informations-helpdesk)
7. Aller dans le menu `Features` > `OAuth & Permission`, le token est dans le champ `Bot User OAuth Token`

Dans n8n
    - Sauvegarder le workflow en cours
    - Retourner dans Overview
    - Aller dans Credentials > New credential
    - Choisir `Slack API`
    - Coller le token
    - Enregistrer


### Dans le workflow

Ajouter un nœud `Slack` > `Send a message` et le configurer :
- Choisir votre Credential Slack
- Ressource : `Message`
- Operation : `Send`
- Send Message to : `User`
- User : `From list` (et trouvez vous dans la liste)
- Message Type : `Simple Text Message`
- Message text : `{{ $json.message.content }}`
> ✅ **Vérification** : 
> 1. Cliquer sur le bouton `Execute workflow`
> 2. Une notification Slack apparait

🏁 Normalement tout est bon

<img src="./docs/workflow.png" height="500px">

## 🙋 Besoin d’aide ?

En cas de difficulté ou pour toute question, il est possible de se rapprocher de Jean-Marie qui l'utilise régulièrement. La vidéo de sa démo semble expirée, mais il pourra surement vous aiguiller si vous avez du mal a démarrer. 

Un grand merci à lui pour avoir mis à disposition la configuration Docker qui sert de base à ce projet 🫶



