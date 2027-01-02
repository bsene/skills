# Vérifier sans tout relire, soigner le contexte

Synthèse de conférences et d'entretiens de la chaîne
[Aviator](https://www.youtube.com/@Aviator-Co) (podcast Hangar DX, 2026), sauf mention. Aviator vend une
plateforme de vérification du code généré : ses chiffres et son « la revue est morte » sont à
lire avec ce biais. Les seuils cités sont des retours d'expérience, pas des normes.

## Contraintes mécaniques (Robert C. Martin)

Trois contraintes ([entretien](https://www.youtube.com/watch?v=5kCISBJwoZo)) :

1. **Tests unitaires** : comptabilité en partie double, l'agent doit tout dire deux fois.
2. **CRAP** : combine complexité cyclomatique et couverture ; explose quand une fonction
   complexe n'est pas testée. Il est passé d'un seuil de 4 à 6, puis environ 12 ; son skill
   publié fixe **moins de 10**. À couverture complète, le score égale le nombre de chemins : une
   fonction de 10 chemins ou plus doit donc être découpée, aucun test ne la rattrape.
3. **Mutation testing** : la couverture dit ce qui est exécuté, pas ce qui est vérifié. L'agent
   tue les mutants survivants, sauf ceux qui ne peuvent ou ne doivent pas l'être.

Son skill pour Claude Code ajoute un contrôle de **duplication** : supprimer tout couple de blocs
dont la similarité atteint 0,8, même après renommage
([présentation par Bitwise AI](https://www.youtube.com/watch?v=s6f5mX4pC7Y)). Un score élevé
signale un candidat : garder la règle de trois avant d'extraire. Aucun gain mesuré n'est publié, et
ces outils relancent souvent les tests (temps, tokens). Lire le skill avant de l'installer : selon
la vidéo, il demande à l'agent de pousser sur la branche principale, à retirer ici.

- **Régler un seuil sur la confusion de l'agent** : quand il casse des tests ou une autre partie
  du système, resserrer ; sinon, on peut relâcher. Contrepartie assumée : du code pensé pour des
  agents, plus difficile à lire pour un humain.
- **Contrôler juste au-dessus du code** : partitionnement, sens des dépendances, isolation de ce
  qui change souvent. Martin inspecte un diagramme généré depuis le code et fait déplacer les
  éléments par l'agent.
- **Un outil, pas une consigne** : une règle placée dans le prompt s'efface quand le contexte grossit ou que
  l'agent se concentre. Un programme qui répond oui ou non, lui, ne s'oublie pas. Prompt initial minimal,
  contrôles après coup ([Martin et Pocock](https://www.youtube.com/watch?v=zcLPGC-tvgk)).
- **Dépendances déclarées** : un petit fichier dit quel module peut dépendre de quel autre ; un outil échoue
  avec un diagnostic, et l'agent inverse la dépendance ou coupe le module
  ([Martin](https://www.youtube.com/watch?v=rNdfQ6mRXAQ)).
- **Un seuil respecté n'est pas une bonne conception** : pour faire baisser la complexité, l'agent extrait des
  méthodes privées et laisse la classe énorme. Contrôler aussi la taille des modules.
- **Interroger au lieu de lire** : demander les modules, leurs dépendances, le trajet des données, puis
  contester. L'agent critique bien son code quand on le lui demande, jamais de lui-même
  ([Martin](https://www.youtube.com/watch?v=RxxxGkFIUJ0)).
- **La discipline est une décision d'équipe** : on suit les règles jusqu'à décider ensemble d'en
  changer. L'agent n'est responsable de rien ; un humain signe.

## Le harness doit gagner sa place

Martin a construit pendant des mois une chaîne d'agents (spec, code, revue, architecture), puis
s'en est détourné : inefficace, et il ne s'en était pas servi pour construire la chaîne elle-même.
Un seul agent bien contraint lui suffisait.

À l'automne 2026, il précise : un agent seul finit en un tiers du temps, sans différence de qualité visible
([septembre](https://www.youtube.com/watch?v=DGMhbBfbkFE)) ; sa chaîne prenait une à deux heures là où un
modèle récent rendait mieux en cinq minutes ([octobre](https://www.youtube.com/watch?v=506-GpafMko)). Il
s'agit de petits projets personnels, sans mesure publiée.

- Comparer la chaîne à **un seul agent avec les mêmes capteurs** avant de l'adopter.
- Retester à chaque nouveau modèle : une contrainte utile hier peut être un frein aujourd'hui.
- Garder les capteurs (tests, mutation, archi) même quand on simplifie l'orchestration.

Contre-exemple : Cate Huston garde un second agent, dédié à la file de merge, parce qu'il
attrape des défauts que l'orchestrateur laissait passer (ci-dessous). À retenir : séparer **qui
produit** et **qui valide** avant de multiplier les rôles de production.

## La même boucle en local et en CI (Dagger)

[Dagger](https://github.com/dagger/dagger) exécute les vérifications dans des conteneurs, avec cache, à
l'identique sur le poste et en CI : l'agent lance ce que la CI lancera. Utile quand « ça passe chez moi »
casse la boucle ; si un `Makefile` et le job CI lancent déjà la même chose, ne rien ajouter. Il faut un
runtime de conteneurs Linux.

Commandes de la [doc 1.0](https://docs.dagger.io/getting-started/quickstart), depuis la racine du dépôt :

```bash
dagger init               # configuration dans dagger.toml, à committer
dagger module recommend   # modules officiels selon les outils détectés
dagger check -l           # lister les vérifications
dagger check              # tout lancer en parallèle, code de sortie non nul si échec
```

- Vérifier `dagger version` : en 0.x, les commandes et la configuration (`dagger.json`) diffèrent
  ([migration](https://docs.dagger.io/migrate-to-v1)).
- **Secrets** : passer une référence (`env://`, `file://`, `op://`, `vault://`), jamais la valeur
  ([doc](https://docs.dagger.io/config/secrets)). Le fournisseur `cmd://` exécute une commande : relire
  `dagger.toml` comme de la config d'agent.
- **Cache** : un fichier absent de la clé de cache peut donner un résultat périmé
  ([checks](https://docs.dagger.io/using/checking)).
- En CI, la doc propose [Cloud Checks](https://docs.dagger.io/cloud-checks) (service Dagger Cloud,
  déclenché par les événements Git, sans fichier de workflow).

## Usine logicielle : ce qui la rend fiable (Cate Huston)

Équipe de deux personnes, 800 à 900 PR par mois
([entretien](https://www.youtube.com/watch?v=E0tAxM2V6Nc)).

- **Environ 30 % de la production est du garde-fou**, et la CI coûte plus que l'IA.
- **Il n'y a pas de bug, seulement des classes de bugs** : corriger, puis rendre toute la classe
  impossible (ex. erreurs 500 dues aux valeurs nulles en base → migration de tous les handlers,
  avec gardes).
- **Le validateur final n'est pas le producteur** : l'agent prouve ses tests par mutation, puis
  l'agent de la file de merge refait les contrôles et vérifie que la description de la PR
  correspond à ce qu'elle fait.
- **Garde-fous surtout mécaniques** : seule la revue repose sur un LLM.
- **L'humain débat la spec et l'architecture**, puis juge la sortie : que dit-elle de l'usine ?
- **Goulots restants** : durée de la CI et attention humaine. Compter les epics terminés, pas
  les PR.
- **Codebase existante** : bien plus dur, et pas résolu. Les classes de bugs se cumulent et le
  retard de garde-fous est grand. Augmenter le débit à qualité constante, pas du jour au lendemain.

## Livrer une partie des commits sans validation humaine (Jade Rubick)

Traiter le sujet comme le déploiement continu : quelles pratiques faut-il pour que ce soit sûr ?
([entretien](https://www.youtube.com/watch?v=YH3OnNd0TNk))

1. Commencer par viser **1 % des commits**, pas tous.
2. Écrire la **liste des changements autorisés** (faible risque, couverts par des capteurs).
   Tout le reste demande un humain.
3. Élargir la liste seulement si les incidents restent stables.

La liste appartient à l'équipe : l'agent ne s'accorde jamais ce droit lui-même. Placer les tests
les plus rapides au plus près de l'agent. Un expert de la vérification travaille **dans** l'équipe,
pas en aval : la qualité reste l'affaire de tous.

## Jusqu'où arrêter de lire ? Le désaccord

| Position                                                                                                                  | Argument                                                                                                                                    |
| ------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| [Martin](https://www.youtube.com/watch?v=5kCISBJwoZo) : 95 % du code jamais lu                                            | L'humain est trop lent ; il supervise structure et métriques. Contexte surtout solo.                                                        |
| [Farley](https://www.youtube.com/watch?v=PkITOx9lIT8) : regarder l'architecture                                           | Spécifier et vérifier le résultat compte plus que le détail de la solution.                                                                 |
| [Poll](https://www.youtube.com/watch?v=nMIWS42B0k8) : diriger l'attention                                                 | La question n'est pas lire ou non, mais où le jugement est utile.                                                                           |
| [Myers](https://www.youtube.com/watch?v=5TvlVFZkJ1o) : lire par défaut                                                    | On règle ses garde-fous en lisant. Ne plus rien lire fait perdre la compréhension.                                                          |
| [Troughton-Smith](https://www.highcaffeinecontent.com/blog/20261224-End-Of-An-Era) : ne rien lire sur ses projets d'agent | Le code se réécrit en quelques secondes et l'agent le teste mieux que lui. Projets solo ; ses apps en production restent écrites à la main. |

Règle praticable : **lire par défaut, s'éloigner zone par zone**, quand on peut dire ce qui a
réduit le risque (architecture stable, tests éprouvés, changement répétitif). Une PR de 50 000
lignes est un symptôme du processus, pas un besoin métier. Pour une grosse migration mécanique,
valider la **procédure** (en binôme ou en vidéo) plutôt que chaque ligne (Myers).

## Code jetable, logiciel pilotable (Steve Troughton-Smith)

Développeur d'apps Apple, il raconte une année de projets menés avec Codex : émulateurs, portages, jeux
([billet de décembre 2026](https://www.highcaffeinecontent.com/blog/20261224-End-Of-An-Era)). Témoignage solo et tranché, sans mesure ni
taux d'échec : ses prédictions (fin des IDE, du middleware, de l'open source) ne sont pas des faits. À retenir :

- **Une référence exécutable sert d'oracle** : pour ses portages et ses émulateurs, l'original
  montre le résultat attendu. Notre lecture : sans original (ses jeux inédits, par exemple), il faut écrire cet oracle (spec, tests d'acceptation).
- **Contraintes posées d'emblée** : avertissements traités en erreurs, langage à mémoire sûre, aucune dépendance
  tierce, aucune image générée. Il choisit aussi un langage qu'il accepterait de relire s'il devait reprendre le code.
- **Préférer une source éditable à une sortie figée** : des scènes Blender produites par l'agent se corrigent plus
  tard ; une image générée se refait. Vaut aussi pour les diagrammes et les documents.
- **Rendre le produit pilotable sans interface** : CLI, API ou MCP. L'agent peut alors s'en servir et le vérifier
  lui-même. Garder les contrôles d'accès : un agent reste un client non fiable.
- **Retester les limites** : une tâche ratée par un modèle peut passer quelques semaines plus tard. Garder les échecs
  comme cas d'essai.
- **Réécrire n'est pas gratuit en production** (notre réserve) : données, contrats d'API, conformité et utilisateurs ne se régénèrent
  pas. « Jetable » vaut pour un prototype. Se passer de dépendances aussi : garder les bibliothèques éprouvées pour la
  cryptographie, l'authentification et les paiements.
- **Techniquement possible ne veut pas dire permis** (notre réserve) : vérifier licence et droits avant de décompiler, porter ou
  redistribuer le logiciel d'un autre.

## Que déléguer : rituels, tactiques, valeurs (Dave Thomas)

Grille de sa conférence à [GOTO Copenhagen 2026](https://www.youtube.com/watch?v=qIHmC_hohSY) :

| Niveau       | Nature                                     | Qui                                                   |
| ------------ | ------------------------------------------ | ----------------------------------------------------- |
| **Rituel**   | Procédure toujours identique               | L'agent, avec un second agent critique                |
| **Tactique** | Approche choisie pour un problème          | L'humain et l'agent ensemble                          |
| **Valeur**   | Jugement : pourquoi, pour qui, à quel prix | L'humain seul ; l'agent ne subit pas les conséquences |

- **Classer par « pourquoi ? »** : répéter la question jusqu'à ce qu'une personne apparaisse dans la réponse.
  Avant, c'est une tactique ; là, c'est une valeur. Le niveau dépend de l'expérience de chacun.
- **Interrompre à l'intuition** : quand quelque chose cloche dans le flux, arrêter, puis chercher pourquoi. Si
  la raison revient, elle devient une règle ou un contrôle.
- **Cette intuition s'acquiert en écrivant du code.** Martin propose de traiter un débutant comme un agent
  pendant quelques mois (mêmes tâches, mêmes outils de contrôle) avant de lui en confier un
  ([entretien](https://www.youtube.com/watch?v=zcLPGC-tvgk)). Piste non éprouvée, de son propre aveu.
- **Écrire pour le prochain agent** : lors d'essais de Thomas avec Claude, fonctions courtes et noms longs et
  parlants aidaient, comme pour un humain ; un commentaire par fonction et par module aussi, ce qu'il juge
  inutile pour un humain ([entretien](https://www.youtube.com/watch?v=-rGMJdbH-yA)). Expérience
  personnelle, non publiée.

## Donner prise à l'agent (José Valim)

Du créateur d'Elixir ([GOTO 2025](https://www.youtube.com/watch?v=VZcDxkFj_9E)). Il vend Tidewave, un agent intégré
au navigateur : sa préférence pour les environnements intégrés est à lire avec ce biais.

- **AGENTS.md par l'observation** : noter l'erreur vue deux fois, et ce que le modèle ignore de la version utilisée.
  Ne pas lui expliquer un framework qu'il connaît. L'équipe Phoenix a généré une centaine d'applications pour
  repérer les erreurs récurrentes avant d'écrire le sien.
- **Une seule commande de fin de tâche**, pour les humains comme pour l'agent : format corrigé
  automatiquement, lint, tests, sécurité.
- **L'agent vérifie là où le résultat se voit** : navigateur, base de données, REPL, logs. Sinon il annonce « fini »
  et c'est l'humain qui découvre l'exception.
- **Moins de MCP, plus de code** : une CLI, la doc et les sources déjà installées donnent la bonne version sans
  nouvelle couche.
- **Trois accès à ne jamais réunir** (« lethal trifecta », Simon Willison) : données privées, contenu non fiable,
  communication vers l'extérieur. Un message d'erreur ou un identifiant saisi par un utilisateur est déjà du contenu
  non fiable. Retirer au moins un des trois, par exemple le réseau avec un bac à sable.
- **Ce qui aide l'humain aide l'agent** : messages d'erreur clairs, doc accessible par commande, état explicite,
  API stables ([entretien](https://www.youtube.com/watch?v=2zkDtgLeU14)). Son avis, pas une mesure : il précise que
  personne ne sait vraiment pourquoi un langage réussit mieux qu'un autre.
- **Tout ne se délègue pas** : plus de 80 % de son code pour une application web, presque rien sur le système de
  types. Sur une petite bibliothèque, il a fini avant l'agent, avec quatre fois moins de code
  ([ElixirConf EU 2026](https://www.youtube.com/watch?v=Ay-gnCqDw9o)).

## Outil ou automatisation ? (Rich Hickey)

Dans un [texte d'octobre 2026](https://gist.github.com/richhickey/a2e19ef3f6f69ca0cca617a8a0da2268), le créateur de
Clojure soutient qu'un LLM n'est pas un outil. Un outil se manie avec contrôle et retour immédiat, et ce retour
construit l'expertise. Une automatisation sert à **éviter** le travail. La position est tranchée et contestée, mais elle
donne deux questions utiles avant de déléguer :

1. Est-ce un travail que je veux éviter, ou un travail qui m'apprend quelque chose ? Garder le second.
2. Qui contrôle le résultat, puisque je ne contrôle plus le geste ? Sans réponse, ne pas déléguer.

Il rappelle aussi que le temps passé avec un robot est pris sur les échanges entre personnes, qui forment les moins
expérimentés comme celui qui explique
([Clojure/Conj 2025](https://www.youtube.com/watch?v=MLDwbhuNvZo)).

## Qualité du contexte : CAFE(S)

Grille présentée par Brian Houck et Max Kanat-Alexander
([session](https://www.youtube.com/watch?v=3ljvIANwS0w)) :

| Propriété         | Question                                     | Échec typique                                      |
| ----------------- | -------------------------------------------- | -------------------------------------------------- |
| **Clarity**       | L'agent comprend-il ce que je voulais dire ? | Il choisit une interprétation sans le signaler     |
| **Actionability** | Sait-il quoi faire et quand c'est fini ?     | Il tourne tout le week-end et vide le quota        |
| **Fidelity**      | Est-ce exact et à jour ?                     | Doc périmée prise pour vraie                       |
| **Efficiency**    | Le rapport signal/bruit est-il bon ?         | Tout le repo ou tous les logs pour une seule cause |
| **Security**      | Est-ce sûr et conforme ?                     | Commande injectée, secret en dur                   |

- **D'abord l'accès** : l'information est-elle écrite, accessible, trouvable ? Avec dix outils MCP
  nommés « search », l'agent renonce souvent à chercher.
- **Sources primaires** plutôt que leurs transformations.
- **Relire le contexte partagé comme du code** (skills, AGENTS.md), selon ses conséquences.
- **Taille minimale** : donner le document à un sous-agent neuf, supprimer du texte tant que la
  tâche réussit. Coûteux : réserver au contexte durable et très utilisé.
- Les propriétés se compensent : trop préciser coûte des tokens et peut empêcher le modèle de
  proposer mieux.

Dans l'analyse de sessions de Houck, l'échec d'une seule propriété doublait en moyenne les tokens
et baissait l'exactitude de 30 %. Résultat annoncé à l'oral, à prendre comme ordre de grandeur.

## Dette cognitive et dette d'intention (Margaret-Anne Storey)

Deux dettes que le code ne montre pas ([entretien](https://www.youtube.com/watch?v=tIPbqipc88U)) :

- **Dette cognitive** : l'équipe ne sait plus ce que fait le système, ni qui sait quoi. Signe : « on
  ne peut pas changer ça » alors que le code n'est pas en cause.
- **Dette d'intention** : on ne sait plus pourquoi on construit ceci, pour qui, et ce qu'on a
  choisi de ne pas faire. L'agent explique le code actuel, pas une raison jamais écrite.

L'agent aide à rembourser la première, à condition de savoir quelles questions poser. En
rétrospective, demander :

1. Quel nom met-on à côté de chaque composant ? Où n'y en a-t-il aucun ?
2. À quel besoin utilisateur correspond chaque fonctionnalité ?
3. Quand a-t-on vérifié ce lien pour la dernière fois ?

Chercher des signaux, pas un score : peu de questions posées peut aussi vouloir dire que personne
ne voit le problème.
