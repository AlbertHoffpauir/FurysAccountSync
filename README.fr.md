![Fury's Account Sync](docs/images/banner.png)

# Fury's Account Sync

[English](README.md) | [Deutsch](README.de.md) | **Français** | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Site web :** guides, vidéos et nouveautés. [toolset.furyous.me](https://toolset.furyous.me/addons/accountsync.html) (en anglais)

*Traduction automatique du README anglais. En cas de différence, l'original anglais fait foi. L'addon affiche ses textes dans la langue de votre client de jeu.*

**À propos de l'IA :** le code de cet addon a été écrit avec l'aide d'un assistant de programmation IA (Claude d'Anthropic), à partir de mes conceptions et de mes instructions. Je teste chaque version en jeu sur mes propres comptes avant sa sortie, et je la maintiens. Signalez tout problème dans les commentaires.

<!-- md-only -->
**Configurez un seul compte. Les autres le copient.**
<!-- /md-only -->

Régler le jeu de la même façon encore et encore prend un temps fou. Account Sync le fait pour vous. Il a trois tâches, et vous utilisez celles dont vous avez besoin :

- **Plusieurs comptes sur ce PC.** Réglez un compte comme vous l'aimez. Vos autres comptes le copient : réglages du jeu, raccourcis clavier, apparence de la discussion, réglages des addons et position de vos fenêtres. Vous choisissez quoi.
- **Plusieurs personnages sur un compte.** Le jeu garde les touches, les réglages et la position de la fenêtre de discussion pour chaque personnage séparément. Trois interrupteurs donnent les mêmes à tous vos personnages. Cela marche aussi avec un seul compte.
- **Profils de réglages.** Enregistrez les réglages du jeu sous un nom, comme Enregistrement, passez-y, et revenez à la normale en un clic.

Rien ne change sur aucun compte tant que vous ne le dites pas sur ce compte.

**Vidéo tutoriel :** voyez comment tout fonctionne dans ma vidéo. [La regarder sur YouTube](https://youtube.com/live/HGjhkhiogR4) (en anglais).

## Ce qu'il vous faut

Il vous faut deux petites bibliothèques. Elles sont gratuites, et l'addon ne se charge pas sans elles. Cherchez chacune dans Minion et installez-la.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (version 43 ou plus récente). Elle crée la page de paramètres.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.29.08 ou plus récente). Elle contient l'apparence, les fenêtres contextuelles et les fenêtres de réglages que partagent tous les addons Fury.

L'addon est conçu pour le clavier et la souris. Il n'est ni conçu ni testé pour le mode manette.

## Vos dix premières minutes

1. Installez l'addon et les deux bibliothèques sur ce PC. Tous les comptes de ce PC utilisent le même dossier d'addons, vous ne le faites donc qu'une fois.
2. Connectez-vous sur votre **compte principal** : celui auquel les autres doivent ressembler.
3. Tapez `/fas` et appuyez sur Entrée. La fenêtre s'ouvre, et la première fois le guide **Commencer ici** s'ouvre aussi. Suivez-le.
4. Appuyez sur **Faire de ce compte le principal**, puis sur **Prendre un instantané**. Un instantané est une copie enregistrée de la configuration du principal.
5. Déconnectez-vous. Connectez-vous sur un autre compte et tapez `/fas`. La fenêtre liste exactement ce qui changerait (**Voir les changements** recalcule la liste). Rien n'a encore changé.
6. La liste vous convient ? Appuyez sur **Appliquer à ce personnage**.

C'est tout. Pour que les changements suivants suivent tout seuls, cliquez sur **À la connexion** sur ce compte jusqu'à ce qu'il indique **Me demander** ou **Automatique**.

## Le guide « Commencer ici »

Commencer ici est un petit guide avec les vrais interrupteurs de l'addon. Ce que vous réglez dans le guide est vraiment réglé. Il a 7 étapes et prend environ 2 minutes.

- Il s'ouvre tout seul la première fois que vous ouvrez la fenêtre `/fas`.
- **Retour**, **Suivant** et **Passer** sont en bas. **Passer** ferme le guide pour de bon, le X seulement pour l'instant. Cliquez sur un point pour aller à une étape.
- Rien ne change sur aucun compte tant que vous ne l'avez pas décidé sur ce compte. L'instantané automatique est marqué **(suggéré)** comme bon premier essai ; il reste désactivé tant que vous ne cliquez pas dessus. Seuls les éléments sûrs à copier sont cochés au départ : les pages de réglages du jeu, les raccourcis et l'apparence du chat.
- La dernière étape montre ce qui est activé et ce qui ne l'est pas.
- La première et la dernière étape ont un bouton pour la vidéo d'introduction.
- Le revoir ? Cliquez sur **Commencer ici** dans la barre de titre de la fenêtre, ou tapez `/fas start`.

Les 7 étapes :

1. **Bienvenue dans Fury's Account Sync** : Plusieurs comptes sur ce PC ? Configurez-en un comme vous l'aimez. Les autres le copient.
2. **Choisissez le principal et prenez un instantané** : Le compte principal est celui auquel les autres doivent ressembler.
3. **Que copier** : Cochez ce que vos autres comptes copient du principal. Ceux-ci sont sans risque.
4. **Les deux à manier avec soin** : Ces deux-là peuvent faire plus, elles sont donc décochées au départ. Chacune finit par un rechargement, et une fenêtre demande d'abord.
5. **Copiez-le sur un autre compte** : Connectez-vous sur un autre compte. Regardez ce qui changerait. Puis copiez.
6. **En cas de problème** : Pas de panique. Vous pouvez revenir en arrière.
7. **C'est prêt** : Bon travail. Voici où vous en êtes.

## Comment ça marche

Tous les comptes du même PC partagent le fichier de sauvegarde de cet addon. Votre compte principal prend un instantané de sa configuration. Vos autres comptes le copient quand ils se connectent.

- Sur le principal, la fenêtre vous indique quand quelque chose a changé depuis le dernier instantané, pour que vous sachiez quand en prendre un nouveau. Ou activez **Prendre un instantané automatiquement** et n'y pensez plus. Il en prend un nouveau chaque fois que vous vous déconnectez, rechargez l'interface ou changez de zone.
- Sur le principal, la fenêtre liste aussi vos autres comptes et indique s'ils ont le dernier instantané.
- Le jeu garde les réglages, les raccourcis et les couleurs du chat **par personnage**. Chaque personnage copie donc une fois. Avec **Automatique**, cela se fait tout seul la première fois que chaque personnage se connecte après un nouvel instantané.
- Le jeu garde les réglages, les raccourcis et les couleurs de discussion **par personnage**. Chaque personnage copie donc une fois. Avec **Automatique**, cela se fait tout seul la première fois que chaque personnage se connecte après un nouvel instantané.
- Après la copie, la fenêtre liste ce qui a été copié, et tout ce que le jeu n'a pas accepté.
- Quand le mode furtif est activé (un seul interrupteur pour tous les addons de Fury, dans Fury's Command Center), les comptes que vous avez choisi de cacher s'affichent comme « Masqué » dans la fenêtre.

**À la connexion** (sur chacun de vos autres comptes) :

- **Désactivé :** rien ne se passe tout seul. Ouvrez `/fas` et appuyez sur Appliquer quand vous voulez.
- **Me demander :** à la connexion, la fenêtre s'ouvre, montre ce qui changerait et attend votre décision.
- **Automatique :** à la connexion, il copie tout seul, une fois pour chaque personnage.

## Ce qu'il peut copier

Cochez ce qu'il faut copier dans les réglages d'Account Sync > 3. Que copier.

- **Les pages de réglages du jeu :** Gameplay, Caméra, Interface, Plaques de nom, Social, Combat et Accessibilité. Chaque page peut être cochée séparément.
- **Raccourcis**, raccourcis d'addons compris. Le raccourci d'un addon est copié dès que cet addon est activé pour le compte.
- **Apparence du chat :** couleurs du chat, taille du texte du chat et degré de fondu de la fenêtre de chat.
- **Réglages des addons** (désactivé au départ) : les réglages du principal pour chaque addon coché qui est activé pour le compte. Par exemple les options, les couleurs et l'emplacement des fenêtres. Les statistiques, journaux et données collectées d'un addon restent tels que chaque compte les a. Les addons qui ne contiennent que des données (inventaires, connaissances, historique de guilde et autres) ne sont jamais touchés.
- **Fenêtre de chat, compteurs, suivi de quêtes et HUD** (désactivé au départ) : l'emplacement de la fenêtre de chat du jeu, des compteurs d'images par seconde et de latence et du suivi de quêtes, ainsi que les fenêtres du HUD que vous avez déplacées dans l'éditeur de HUD du jeu (la barre de compétences, les barres de vie, les effets, les cadres de groupe et autres).

Les graphismes et le son ne sont pas copiés, car tous les comptes du même PC les partagent déjà.

Copier les réglages des addons ou l'emplacement des fenêtres se termine par un rechargement de l'interface. C'est ce qui fait que les addons les chargent. Une fenêtre demande d'abord. Si vous appuyez sur Annuler, ils se chargent à votre prochain rechargement ou à votre prochaine connexion.

**HarvestMap** est copié aussi : quels marqueurs s'affichent, les filtres, les tailles et les couleurs. Il faut que les « réglages pour tout le compte » (account-wide settings) soient activés dans HarvestMap sur le principal. Les emplacements de récolte enregistrés ne sont pas touchés.

## Attention avec les réglages des addons

**Copier les réglages des addons peut casser un addon.** Certains addons gardent avec leurs réglages des choses qui appartiennent à un seul compte ou à un seul personnage. Allez donc doucement :

1. Dans les réglages d'Account Sync > 4. Quels addons, cochez un addon.
2. Copiez-le, puis vérifiez cet addon en jeu.
3. Tout va bien ? Cochez le suivant.

Seul un petit ensemble d'addons connus est coché au départ. **Cocher la sélection de départ** revient à cet ensemble. **Tout décocher** décoche tout.

Un addon absent de la liste n'est pas touché. Dans les réglages d'Account Sync > **Addons absents de la liste**, vous pouvez en ajouter un par le nom sous lequel il enregistre ses réglages. Alors tout ce qu'il garde pour tout le compte est copié, données comprises : n'ajoutez donc que des addons qui contiennent des réglages.

**Fury's Guild Toolset** est dans la liste (sous FuryGMT_SV) et coché dès le départ. Ses réglages sont copiés : interrupteurs, annonces, messages, limites et places des fenêtres. Chaque compte garde ses propres données de guilde (historique, tombolas, candidatures, alertes de banque), sa propre liste de guildes avec alertes (sauf si vous activez sa copie sous Que copier), les règles des guildes dont votre compte principal ne fait pas partie, son propre choix d'ouvrir ou non un rapport à la connexion et son propre choix pour ce qui agit tout seul : rétrogradation automatique, mails de confirmation de tombola envoyés automatiquement et mails de bienvenue envoyés sans clic. Les autres addons de Fury n'ont pas besoin de copie : ils gardent déjà un seul jeu de réglages pour tous les comptes du PC. Seule la copie en jeu fait cela ; l'outil Windows laisse les addons de Fury tranquilles.

## Les personnages de votre compte principal

Le jeu garde les raccourcis, les réglages du jeu et l'emplacement de la fenêtre de chat séparément pour chaque personnage. Une touche ou un réglage que vous changez sur un personnage manque donc sur vos autres. Trois interrupteurs dans les réglages d'Account Sync > 1. Compte principal règlent cela sur votre compte principal. Tous sont désactivés au départ. Ils sont utiles même avec un seul compte : faites-en le principal et prenez d'abord un instantané.

- **Mêmes raccourcis sur tous les personnages de ce compte :** chaque autre personnage du compte principal reçoit les raccourcis du personnage principal quand vous vous connectez dessus, touches du jeu et des addons. Réglez vos touches sur le personnage principal. `/fas keys` les copie tout de suite.
- **Chat et compteurs au même endroit sur tous les personnages :** chaque autre personnage du compte principal reçoit l'emplacement et la taille de la fenêtre de chat, le compteur d'images par seconde et de latence et le suivi de quêtes du personnage principal quand vous vous connectez dessus. Une fenêtre demande de recharger l'interface pour qu'ils s'affichent. `/fas windows` les copie tout de suite.
- **Mêmes réglages du jeu sur tous les personnages de ce compte :** chaque autre personnage du compte principal reçoit les réglages du jeu et les couleurs, la taille du texte et le fondu du chat du personnage principal quand vous vous connectez dessus (Historique de butin, par exemple). Il suit les pages cochées sous 3. Que copier. Aucun rechargement nécessaire. Le bouton **Copier les réglages ici** ou `/fas game` les copie tout de suite.

Le personnage principal est celui sur lequel vous avez appuyé en dernier sur **Prendre un instantané**. Les instantanés automatiques ne viennent que de lui.

## Profils de réglages

Vous voulez une config pour jouer et une autre pour enregistrer des vidéos ? Enregistrez les réglages du jeu sous un nom et passez de l'un à l'autre. Cela marche aussi avec un seul compte, et aucun compte principal n'est nécessaire.

1. Tapez `/fas` et cliquez sur l'onglet **Profils**.
2. Tapez un nom, cochez ce que le profil enregistre et appuyez sur **Enregistrer et activer**. La configuration à ce moment-là reste votre config normale. Réglez ensuite le jeu comme vous le voulez et appuyez sur **Mettre à jour** pour le garder dans le profil.
3. Plus tard, choisissez le profil et appuyez sur **Changer**. **Retour à la normale** remet ce personnage exactement comme avant le premier changement.

- **Ce qu'un profil peut contenir :** réglages du jeu, raccourcis, apparence du chat, position des fenêtres et son. La position des fenêtres et le son ne sont pas cochés au départ. Les réglages vidéo n'en font pas partie. Les réglages des autres addons ne sont pas touchés.
- **Ce qui est différent** montre, réglage par réglage, ce qui change entre deux profils ou entre un profil et votre config normale. La colonne **Change pour** dit si un réglage change pour ce personnage, pour tous les personnages du compte ou pour tout le PC. Les réglages de la souris, de la caméra et du son, par exemple, sont partagés par tous les comptes du PC.
- Un changement agit sur le personnage actuel. **Mettre à jour** enregistre la configuration actuelle du jeu dans le profil choisi. Une question avec le nom du profil s'affiche d'abord.
- **La synchronisation attend** sur tous les comptes de ce PC tant qu'un personnage utilise un profil. Une config d'enregistrement n'arrive donc jamais sur vos autres comptes. Elle reprend après **Retour à la normale**. Vos autres personnages reçoivent une ligne de chat à la connexion, s'ils auraient copié ou enregistré quelque chose.
- **Une seule fenêtre de jeu tant qu'un profil est actif.** Le jeu garde en mémoire les données des addons et les réécrit en entier. Une deuxième fenêtre ouverte avant le changement peut donc écraser votre config normale enregistrée.
- Si la position des fenêtres est différente, un changement se termine par un rechargement de l'interface. Une fenêtre demande d'abord. Les fenêtres de chat et l'historique de butin de **Fury's Quality of Life** bougent tout de suite, pour tous les comptes de ce PC.

## En cas de problème

- **Annuler les copies d'addons** (réglages d'Account Sync, ou `/fas undo`) remet les réglages des addons et l'emplacement des fenêtres que ce compte avait avant sa première copie. Cela fonctionne pendant une semaine après cette première copie.
- **Annuler un addon :** tapez son nom dans le champ au même endroit, ou `/fas undo NAME`. Seul cet addon revient en arrière, et il est décoché.
- **Créer une ligne de rapport** (réglages d'Account Sync > En cas de problème, ou `/fas report`) : une ligne à copier et coller dans un commentaire sur ESOUI, avec ce qui n'a pas marché. Elle ne contient aucun nom de compte ni de personnage.
- L'**outil Windows** peut aussi restaurer une sauvegarde.

## Si vous utilisez déjà un addon de synchronisation des réglages

Vous avez un autre addon qui synchronise les réglages entre comptes ? Désactivez-le pour que les deux n'entrent pas en conflit.

**Note de compatibilité.** Si vous avez une autre extension qui synchronise les réglages du compte, désactivez-la ou coupez sa synchronisation. Une telle extension remet ses propres réglages et raccourcis enregistrés après chaque connexion. Sur le principal, cela peut effacer un changement avant la prise de l'instantané, et cet addon vous en avertit là. Sur un compte qui copie le principal, elle annule la copie : cet addon n'y copie donc rien tant qu'elle est activée, et le dit.

## Builds de personnage (déplacés vers Fury's Armory Toolset)

Les archétypes de personnage passent à [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html), qui gère mieux les archétypes. Avec Fury's Armory Toolset activé, vos archétypes y sont transférés comme archétypes partagés et cette partie s'efface. Vos archétypes enregistrés ici ne sont jamais modifiés.

Sans Fury's Armory Toolset, activez **Archétypes de personnage** dans les réglages d'Account Sync pour avoir une section d'archétypes dans `/fas` :

- **Enregistrer l'archétype** enregistre sous un nom les barres de compétences principale et secondaire, les étoiles de champion, la roue des raccourcis et l'équipement porté de ce personnage.
- **Charger l'archétype** met un archétype enregistré sur le personnage où vous êtes, hors combat. Tous les comptes de ce PC peuvent le charger.
- Des cases à cocher choisissent ce qui est chargé : barres de compétences, étoiles de champion, raccourcis, équipement. L'équipement est désactivé au départ. Il est pris dans le sac du personnage. Une pièce du même objet, du même trait et de la même qualité compte.
- **Afficher en texte** transforme un archétype en une ligne de texte à copier avec Ctrl+C. **Ajouter depuis un texte** ajoute un archétype collé dans le même champ.
- Tout ce qui ne convient pas est ignoré et listé : compétences d'une autre classe, compétences pas encore débloquées, étoiles de champion non débloquées, objets absents du sac, mémentos ou montures non possédés. Si le personnage a une autre transformation d'une compétence, c'est sa propre transformation qui est placée. Les points dépensés en compétences et dans les arbres de champion ne sont pas modifiés.

## L'outil Windows (facultatif)

Un outil Windows à part copie les réglages d'addons jeu fermé. Utilisez-le pour les addons qui ne sont pas activés pour un compte ou qui ne sont pas sur la liste de cet addon, et quand vous voulez d'abord une sauvegarde complète. Obtenez-le avec **Obtenir les outils Windows** dans les réglages d'Account Sync > Outils Windows, ou par le lien sur la page ESOUI. Il fait d'abord une sauvegarde, montre exactement ce qui va changer, ne copie jamais les données des addons (inventaires, connaissances, historique de guilde et autres), et peut annuler.

## Il ne change que ce que vous lui demandez

La copie des réglages des addons est désactivée au départ. Une fois activée, elle copie quand vous appuyez sur **Appliquer**, ou toute seule à la connexion, uniquement sur un compte où vous avez vous-même réglé **À la connexion** sur **Automatique**. Il ne change jamais que les réglages enregistrés des autres addons, jamais leur code. L'outil Windows ne fait rien tant que vous ne le lancez pas.

## Réglages

Ouvrez-les avec l'engrenage dans la fenêtre, ou Réglages > Extensions > Fury's Account Sync, ou `/fas settings`. Chaque partie a son propre cadre. Cliquez sur un cadre pour l'ouvrir. Les quatre premiers sont dans l'ordre où vous les configurez.

- **1. Compte principal :** faire de ce compte le principal, instantané automatique, mêmes raccourcis, chat et compteurs au même endroit et mêmes réglages du jeu sur tous les personnages.
- **2. Ce compte :** ce qui se passe à la connexion quand le principal a un instantané plus récent.
- **3. Que copier :** pages de réglages du jeu, raccourcis, apparence du chat, réglages des addons, emplacement des fenêtres.
- **4. Quels addons :** une case à cocher pour chaque addon dont les réglages peuvent être copiés.
- **Annuler les copies d'addons**, **Addons absents de la liste**, **Archétypes de personnage**, **En cas de problème**, **Outils Windows**, **Messages du chat** et **Thème** (thème Fury ou thème ESO).

## Commandes

- `/fas` ouvrir la fenêtre
- `/fas start` le guide Commencer ici
- `/fas guide` comment ça marche, sur une seule page
- `/fas snapshot` prendre un instantané (compte principal)
- `/fas apply` copier l'instantané du principal sur ce personnage
- `/fas keys` sur le compte principal : donner à ce personnage les raccourcis du personnage principal
- `/fas windows` sur le compte principal : donner à ce personnage l'emplacement de la fenêtre de chat et des compteurs du personnage principal
- `/fas game` sur le compte principal : donner à ce personnage les réglages du jeu et l'apparence du chat du personnage principal
- `/fas profile NAME` passe ce personnage à un profil de réglages
- `/fas normal` quitter le profil et revenir à votre config normale
- `/fas undo` remettre les réglages des addons et l'emplacement des fenêtres que le compte avait avant de copier
- `/fas undo NAME` remettre les réglages d'un seul addon et le décocher
- `/fas report` une ligne à coller dans un commentaire en cas de problème
- `/fas settings` ou `/fassettings` ouvrir les réglages
- `/fas help` lister les commandes

**Touche :** appuyez sur Échap, cliquez sur **Commandes**, puis sur **Fury's Account Sync**. Vous pouvez y définir une touche pour ouvrir la fenêtre. Au départ, aucune touche n'est attribuée.

## Facultatif : Fury's Command Center

Avec [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) installé, cet addon ajoute deux tuiles à la barre de Command Center : les comptes désynchronisés (activée dès le départ), et la date de votre dernière synchro.

## Données enregistrées

`SavedVariables\FurysAccountSync.lua`. Un seul fichier partagé par tous les comptes de ce PC. Rien ne quitte votre PC.

## Plus de Fury

- [Fury's Addon Test Bench](https://www.esoui.com/downloads/info5329-FurysAddonTestBench.html) (alpha) : pour les auteurs d'addons et les curieux : quel addon provoque des erreurs, et lequel coûte du temps.
- [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html) : plus de builds que l'arsenal n'a d'emplacements : des variations illimitées de compétences, barres, attributs, équipement et points de champion, chargées avec une liste de contrôle pas à pas.
- [Fury's Character Toolset](https://www.esoui.com/downloads/info5078.html) : chaque personnage sur un seul tableau : lignes de compétences, artisanat, recherche, commandes quotidiennes, bourse et équipement.
- [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) : une petite bande de compteurs en direct venant de tous vos addons Fury (candidatures, alertes de banque, commandes, place dans le sac et plus), et une fenêtre avec une carte pour chacun.
- [Fury's DPS Toolset](https://www.esoui.com/downloads/info5271-FurysDPSToolset.html) (bêta) : pour les DPS : une barre de rotation qui montre votre prochaine compétence, une relecture de votre rotation après chaque combat, et deux feuilles qui disent quoi corriger en premier.
- [Fury's Guild Toolset](https://www.esoui.com/downloads/info5063.html) : la boîte à outils d'un officier : alertes de banque, rapports sur les membres et l'inactivité, totaux hebdomadaires du marchand, tombolas, inscriptions aux événements et recrutement.
- [Fury's Healer Toolset](https://www.esoui.com/downloads/info5265.html) (bêta) : pour les soigneurs : les bonus de groupe d'un coup d'œil, des alertes pour ce dont le groupe a besoin, et une analyse de chaque combat et de chaque mort.
- [Fury's Inventory Toolset](https://www.esoui.com/downloads/info5099.html) : chaque objet que vous possédez dans une seule liste, sur tous vos personnages, la banque et vos maisons, avec export vers Excel.
- [Fury's Quality of Life](https://www.esoui.com/downloads/info5115.html) : un addon plein de petites aides : des corvées faites pour vous, des alertes à temps, moins de fenêtres de confirmation, vos propres barres et fenêtres, et un chat qui a de la mémoire.
- [Fury's Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html) : pour les tanks : un avertissement quand votre cible n'est pas provoquée, une liste de provocations avec minuteurs, une jauge, votre atténuation face aux plafonds, et un bilan complet de chaque combat enregistré.

Tous gratuits sur ESOUI et dans Minion.

<!-- md-only -->
## Téléchargements

- L'addon : [ESOUI](https://www.esoui.com/downloads/info5106.html) ou Minion.
- L'outil Windows : [FurysAccountSync-WindowsTool-0.2.12.zip](https://github.com/AlbertHoffpauir/FurysAccountSync/raw/main/downloads/FurysAccountSync-WindowsTool-0.2.12.zip). Décompressez-le n'importe où hors du dossier AddOns du jeu et double-cliquez sur **Fury's Account Sync.cmd**.

## Licence

Licence : libre d'utilisation et de partage à des fins non commerciales sous la [PolyForm Noncommercial License 1.0.0](LICENSE). Le vendre, ou tout autre usage commercial, nécessite une licence séparée de ma part : ouvrez une issue ici sur GitHub ou envoyez-moi un message privé sur ESOUI.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
