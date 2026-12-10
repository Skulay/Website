# Portfolio

[![Deploy](https://github.com/Skulay/Website/actions/workflows/deploy.yml/badge.svg?branch=master)](https://github.com/Skulay/Website/actions/workflows/deploy.yml)

C'est le code de mon portfolio, en ligne sur **[alexandre-hamad.fr](https://alexandre-hamad.fr)**.

Mais ce repo, c'est surtout l'endroit où j'apprends ce qui entoure le code : héberger un site, l'automatiser, le maintenir. J'y gère tout moi-même, du serveur à la pipeline de déploiement, avec une IA comme assistant.

Ce README ne parle donc pas vraiment du site, mais de ce que j'ai appris en le construisant.

---

## La pipeline CI/CD

Chaque `git push` lance GitHub Actions :

```
git push
   │
   ├─ check     le HTML est valide ? les liens internes fonctionnent ?
   │               sinon, on s'arrête : rien ne part en ligne
   │
   ├─ deploy    envoi en FTP sur OVH, uniquement des fichiers modifiés
   │
   ├─ verify    le site en ligne est-il identique au repo ?
   │
   └─ rollback  si deploy ou verify échoue, la version précédente est remise en ligne
```

Je pensais qu'une pipeline était réservée aux grosses équipes. En vrai, c'est une suite d'étapes dont chacune peut bloquer la suivante. La mienne est petite, mais elle fait le vrai travail : vérifier, déployer, contrôler, et revenir en arrière en cas de problème.

Ce que j'en retiens :

- **Tester en local avant d'automatiser.** J'ai lancé les outils de vérification sur ma machine avant de les intégrer. Ils ont trouvé de vraies erreurs (des `<` et `>` non échappés, un numéro de téléphone qui pouvait se couper en fin de ligne). Sans ça, la pipeline aurait échoué dès le premier push.
- **Les mots de passe n'ont rien à faire dans le code.** Ils sont stockés dans les secrets GitHub.
- **Une action GitHub, c'est du code tiers à qui on confie ses secrets.** Avant d'en utiliser une, je regarde qui la maintient et si elle est à jour.
- **Le shell a des pièges.** Avec `set -e`, une ligne comme `[ test ] && echo ok` ne fait pas échouer le script quand le test est faux. Mes vérifications auraient pu passer alors que le site était cassé.
- **Composer avec les limites de l'hébergement.** J'ai voulu chiffrer l'envoi en FTPS, mais OVH a répondu `500 This security scheme is not implemented` : mon offre ne le propose pas. C'est une limite connue et documentée.

## Comment j'en suis arrivé là

Au départ, je mettais le site en ligne à la main, en FTP. Puis mon dossier local a été perdu : la seule copie complète était sur le serveur. Je l'ai récupérée et versionnée dans ce repo.

Une fois le code sous Git, l'étape logique était d'automatiser le déploiement. C'est comme ça que j'ai découvert le CI/CD.

## Gérer un site en production

- hébergement OVH, nom de domaine, DNS et HTTPS
- configuration Apache (`.htaccess`) : redirection de `http` et `www` vers une seule adresse, anciens liens conservés après la réorganisation des fichiers, page 404, fichier interne au déploiement masqué
- référencement : `sitemap.xml`, `robots.txt`, Google Search Console, version anglaise déclarée
- cache navigateur : le CSS porte un numéro de version, changé à chaque modification

## Le code

Du HTML et du CSS, sans framework, pour comprendre chaque ligne de ce qui est en ligne. Le site est bilingue (FR/EN) et s'adapte au mobile, à la tablette et à l'ordinateur.

Une règle que je me suis fixée : les sorties de terminal affichées sur les projets sont de vraies sorties de mes programmes.

## Travailler avec une IA

J'utilise **Claude Code** surtout comme assistant de relecture : j'écris, puis je lui fais vérifier ce que j'ai fait pour repérer les erreurs, les oublis ou ce qui pourrait être mieux. Quand il propose un changement, je lui demande pourquoi, et je ne garde que ce que je comprends et qui me convient.

L'objectif n'est pas d'aller plus vite, mais d'apprendre de ses retours, comme dans une code review.

---

## Le repo

```
.
├── index.html, a-propos.html, cv.html, 404.html   pages en français
├── en/                                            pages en anglais
├── assets/                                        CSS, images, icônes, CV en PDF
├── .htaccess, robots.txt, sitemap.xml             serveur et référencement
├── .htmlvalidate.json                             règles de validation HTML
└── .github/
    ├── workflows/deploy.yml                       la pipeline
    └── scripts/verify.sh                          vérification du site en ligne
```

Vérifier le site en local, comme la pipeline :

```sh
npx html-validate@9 '**/*.html'
docker run --rm -v "$PWD":/site -w /site lycheeverse/lychee:latest \
  --offline --root-dir /site --no-progress '**/*.html'
```

## Pour la suite
- refaire le design du site quand j'aurai une idée convenable
- travailler par branches et pull requests, avec `master` protégée -> rien n'est fusionné sans que `check` passe
- figer les actions GitHub sur un commit précis et laisser Dependabot proposer les mises à jour
- ajouter des en-têtes de sécurité HTTP (HSTS, CSP…) et les mesurer avec Mozilla Observatory
- déployer chaque pull request sur une préproduction avant la production
- à terme, quitter l'hébergement mutualisé pour un VPS : SSH, nginx, Let's Encrypt, déploiement par `rsync` ou Docker
