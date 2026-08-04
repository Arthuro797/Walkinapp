# Handoff — WalkIn (iOS, MVP)

> Document unique de passation. Il est conçu pour être lu par Claude Code sans avoir assisté aux échanges de design. Tout ce qui est nécessaire pour coder, tester et publier l'app est ici.

---

## 1. Le produit

**WalkIn** est une app de *social walking* gamifiée, **100 % gratuite, sans pub, sans achat intégré, sans monétisation d'aucune sorte**.

Objectif produit : **encourager les gens à marcher, bouger, se déplacer.** Pas à performer. Quelqu'un qui fait 5 000 pas doit se sentir aussi valorisé que quelqu'un qui en fait 15 000.

Mécanique : les pas lus dans Apple Santé deviennent des points, les points alimentent un classement hebdomadaire de ligue, la régularité alimente un streak. Chaque fin de semaine il y a un **winner** par ligue, et des montées/descentes de division.

**Contraintes produit non négociables**
- iOS uniquement pour le MVP. SwiftUI, HealthKit natif.
- **Aucune donnée de localisation** n'est lue, demandée ou stockée. Pas de GPS, pas de carte, pas de tracé. C'est un argument produit *et* un argument de review Apple.
- Pas d'écran de paywall, pas de notion de compte premium.
- Pas de tracking d'activité live dans l'app : l'utilisateur ne démarre rien. Tout est importé depuis Apple Santé en arrière-plan.
- Ton : direct, jamais culpabilisant. Les erreurs disent quoi faire, pas ce qui a cassé.

---

## 2. À propos des fichiers de design fournis

Le dossier contient **`WalkIn.dc.html`** — un prototype HTML cliquable. C'est une **référence de design**, pas du code à porter.

- Ne convertis pas ce HTML en WebView, ni en composants web.
- La tâche est de **recréer ces écrans en SwiftUI natif**, avec les composants, gestes et transitions Apple (NavigationStack, sheets, ScrollView, `.symbolEffect`, haptics, Dynamic Type).
- Le HTML sert de source de vérité pour : la hiérarchie visuelle, les couleurs exactes, les tailles de typo, les rayons, les espacements, les textes (copy) et les états.

**Fidélité : haute (hi-fi).** Couleurs, typographies, espacements et textes sont définitifs. À reproduire fidèlement.

**Comment ouvrir le prototype** : ouvrir `WalkIn.dc.html` dans un navigateur (les 3 fichiers du dossier doivent rester côte à côte). Le prototype démarre sur l'onboarding ; cliquer les CTA pour parcourir le flow. Le reste de la page présente des variantes de composants et les écrans d'états, annotées `1a`…`1l`.

---

## 3. Design tokens

### Couleurs

| Rôle | Hex | Usage |
|---|---|---|
| Navy (fond) | `#0B1F3F` | fond de toutes les vues |
| Navy steel (carte) | `#122B54` | cartes, lignes de liste, champs |
| Bordure carte | `rgba(255,255,255,0.07)` | 1 px sur toutes les cartes |
| Bleu électrique | `#3D7FFF` | CTA, actions, élément actif, "moi" dans le classement |
| Bleu clair (dégradé) | `#6FA0FF` | fin de dégradé sur les barres de progression |
| Orange flamme | `#FF6B2C` | streak, calories |
| Orange chaud | `#FF3D00` | base du dégradé de flamme |
| Or | `#FFC93C` | rang 1, division, badge débloqué |
| Vert | `#34D399` | delta positif, zone de montée, sync OK, "Public" |
| Rouge | `#F87171` | delta négatif, zone de relégation |
| Texte primaire | `#FFFFFF` | |
| Texte secondaire | `#8FA3C4` | labels, métadonnées |
| Texte secondaire clair | `#94A9CA` | sous-titres d'onboarding |
| Texte tertiaire | `#6E82A3` | mentions légales, tabs inactifs |
| Texte sur navy clair | `#C3D0E4` | corps de texte dans les encarts |
| Surface intérieure | `#0B1F3F` | encart dans une carte (fond sur fond) |
| Avatar neutre | `#1D3A6B` | fond d'avatar des autres membres |
| Argent (rang 2) | `#C0C9D8` | |
| Bronze (rang 3) | `#CD7F45` | |
| Platine (division) | `#9BE8FF` | |
| Barre inactive | `#22406F` | barres de jours non actifs |

Avatar de l'utilisateur : dégradé `linear-gradient(140deg, #3D7FFF, #1D3A6B)`.
Badge division Or : dégradé `linear-gradient(140deg, #FFC93C, #FF6B2C)`.

### Typographie

Deux familles, à embarquer dans le bundle (fichiers `.ttf`/`.otf` sous licence OFL) :
- **Space Grotesk** (500/600/700) — chiffres, titres d'écran, rangs, tout ce qui est "score".
- **Inter** (400/500/600/700/800) — tout le reste.

| Rôle | Font | Taille | Poids | Notes |
|---|---|---|---|---|
| Titre d'onboarding | Space Grotesk | 30–36 | 700 | `letter-spacing: -0.03em`, `line-height: 1.04–1.12` |
| Titre d'écran | Space Grotesk | 21–26 | 700 | `letter-spacing: -0.02em` |
| Chiffre héros | Space Grotesk | 46 | 700 | points de la semaine |
| Chiffre XXL (célébration) | Space Grotesk | 78 | 700 | `letter-spacing: -0.04em` |
| Chiffre de carte | Space Grotesk | 19–30 | 700 | |
| Chiffre de liste | Space Grotesk | 14.5 | 700 | points dans le classement |
| Titre de section | Inter | 15.5 | 800 | |
| Titre de carte | Inter | 15–17 | 800 | |
| Titre de ligne | Inter | 14–14.5 | 700 | |
| Corps | Inter | 14–15 | 400–600 | `line-height: 1.55` |
| Métadonnée | Inter | 11.5–12.5 | 500–600 | couleur `#8FA3C4` |
| Micro-label | Inter | 10–11 | 700 | majuscules, `letter-spacing: 0.1–0.16em` |
| Label de tab | Inter | 10.5 | 700 | |

Toutes les tailles sont des **points iOS** (le prototype est à l'échelle 1:1 d'un iPhone 402 pt de large). Prévoir Dynamic Type : les tailles listées correspondent à la taille système par défaut.

### Espacements, rayons, formes

- Marge d'écran : **20 pt** (26 pt sur les écrans d'onboarding).
- Gouttière entre cartes : **12 pt** ; entre blocs de section : **14–22 pt**.
- Padding interne carte : **16–20 pt** (17 pt le plus courant).
- Rayons : bouton principal **16**, carte **20**, carte héros **24**, encart intérieur **14–15**, pastille d'icône **11–13**, chip/pill **999** (capsule), marche de podium **14 14 0 0**.
- Hauteur bouton principal : **52–54 pt**, pleine largeur.
- Bouton secondaire : texte seul, `#8FA3C4`, hauteur 46 pt.
- Avatars : 32 (liste), 34 (classement), 42 (header), 50–52 (podium 2/3), 62–64 (podium 1), 62 (profil). Bordure 2–3 pt colorée selon le rang.
- Barre de progression : hauteur **8 pt**, rayon 5, fond `#0B1F3F`, remplissage en dégradé bleu.
- Tab bar : fond `rgba(11,31,63,0.92)` + flou d'arrière-plan 18, bordure haute `rgba(255,255,255,0.07)`, padding `9 pt` haut / `26 pt` bas (safe area).

---

## 4. Règles métier (à implémenter exactement)

### 4.1 Points
- **1 pas = 1 point.** Rien d'autre. Aucun bonus, aucun multiplicateur, aucune pondération d'activité sportive.
- Les points d'une semaine = somme des pas du lundi 00 h 00 au dimanche 23 h 59 (fuseau local de l'utilisateur).
- Les points totaux (profil) = somme de tous les pas depuis l'inscription.

### 4.2 Calories
- Affichées partout à côté des pas (jour, semaine, séance, classement).
- **Source prioritaire : HealthKit `HKQuantityTypeIdentifier.activeEnergyBurned`**, filtré sur les mêmes fenêtres temporelles que les pas. C'est la valeur juste, elle tient compte du poids et de l'allure de l'utilisateur.
- **Fallback** si la donnée est absente : `kcal = pas × 0.04 × (poids_kg / 70)`, et `0.04 kcal/pas` si le poids est inconnu. Arrondi à l'entier.
- Les calories sont **informatives** : elles n'entrent jamais dans le calcul du classement.
- Valeurs de référence utilisées dans les maquettes : 6 240 pas → 248 kcal ; 52 040 pas → 2 080 kcal ; 1,42 M pas → 56 800 kcal.

### 4.3 Streak
- Un jour compte comme actif à partir de **2 000 pas** (constante serveur, ajustable).
- Streak = nombre de jours actifs consécutifs, jour courant inclus dès le seuil atteint.
- Le streak est **visible en permanence** : pastille dans le header de l'accueil, jamais enfouie dans un sous-menu.
- La flamme change de taille et de couleur selon la longueur (voir §6, composant signature).
- Perte de streak : on ne notifie **jamais** avec culpabilisation. Écran de relance (§5.13).

### 4.4 Ligues
- Une ligue est **privée** (code d'invitation à 6 caractères + lien universel) ou **publique** (recherche par nom / ville / thème).
- Un utilisateur peut appartenir à **plusieurs ligues**. Ses points comptent dans toutes.
- Classement **hebdomadaire**, remis à zéro le lundi à 00 h 00 (fuseau de la ligue).
- **Winner** : le 1er du classement à la clôture (dimanche 23 h 59). Un winner par ligue et par semaine, historisé.
- **Divisions** nommées, dans l'ordre : Bronze → Argent → Or → Platine → Diamant.
  - Top 5 montent d'une division, 3 derniers descendent. Le reste conserve sa division.
  - Une division est un *niveau*, pas un groupe : après clôture, les membres sont réaffectés à un groupe de leur nouvelle division.
- **Ligues publiques de 100+ membres** : découpage en **sous-groupes de 20 à 30** membres, affectation aléatoire équilibrée à l'entrée et à chaque clôture. Le classement affiché est celui du sous-groupe (`sous-groupe 3/6`).
- **Deltas de position** : chaque ligne affiche ▲n / ▼n / – par rapport au classement de la veille (snapshot quotidien à minuit). Toujours affiché — c'est le moteur de tension compétitive.

### 4.5 Objectif quotidien
- Choisi à l'onboarding parmi 5 000 / 8 000 / 12 000, modifiable à tout moment.
- **N'influence pas le classement.** Il ne sert qu'à l'anneau de progression et aux messages personnels.

---

## 5. Écrans

13 écrans. Les 11 premiers sont dans le prototype cliquable (`1a`), les états annexes sont maquettés séparément (`1i` à `1l`).

### 5.1 Bienvenue (`welcome`)
**But** : dire la valeur en 3 diapos, pas plus.
**Layout** : plein écran, fond navy, padding `78 / 26 / 34`. Logotype "WalkIn" (Space Grotesk 19/700) en haut à gauche. Bloc central centré verticalement : visuel + titre + sous-titre. En bas : 3 indicateurs de page (22 × 5 pt, rayon 3, actif `#3D7FFF`, inactif `rgba(255,255,255,0.18)`) puis le CTA pleine largeur.
**Diapos** (swipe horizontal + CTA) :
1. Flamme XL (98 × 126) avec halo radial orange pulsant. Titre `Marche.\nCumule.\nGrimpe.` — sous-titre « 1 pas = 1 point. Tes points font le classement. Chaque lundi, tout repart. »
2. Podium miniature (3 marches). Titre `Des ligues\navec tes potes` — « Ligue privée entre amis ou ligue publique de ta ville. Montée, descente, et le classement en direct. »
3. Deux barres égales `5 000` = `15 000`. Titre `Ton rythme\ncompte autant` — « Le streak récompense la régularité, pas la performance. Tu choisis ton objectif, WalkIn s'y adapte. »
**CTA** : « Continuer » sur 1 et 2, « Créer mon compte » sur 3 → écran auth.

### 5.2 Connexion (`auth`)
**But** : un compte sans friction.
Titre `Un compte\nen un geste`, sous-titre « Pas de mot de passe, pas de formulaire. Ton pseudo se choisit juste après. »
Bouton **Sign in with Apple** natif (fond blanc, texte noir, logo Apple, hauteur 54, rayon 16). Utiliser `ASAuthorizationAppleIDButton` ou un bouton conforme aux guidelines Apple.
Mention sous le bouton : « WalkIn est gratuit, sans pub et sans revente de données. »
→ écran HealthKit.

### 5.3 Autorisation HealthKit (`health`)
**But** : expliquer *avant* de déclencher la popup système. Écran obligatoire — c'est ce qui fait passer la review.
Icône cœur (32 pt, trait `#FF6B2C`) dans une pastille 66 × 66 rayon 20.
Titre `WalkIn lit tes pas\ndans Santé`, sous-titre « Voilà exactement ce qu'on demande, et pourquoi. »
Trois cartes (rayon 16, padding 15/16, pastille d'icône 34 × 34 rayon 11) :
1. 👟 **Pas quotidiens** — « La base de tes points. 1 pas = 1 point. »
2. 🏃 **Séances de marche et de sport** — « Pour détailler ta journée séance par séance. »
3. 🔒 **Et rien de plus** — « Pas de localisation, pas de fréquence cardiaque. »
CTA « Autoriser l'accès » (déclenche `requestAuthorization`), secondaire « Plus tard » (l'app doit rester utilisable).

### 5.4 Objectif quotidien (`goal`)
Titre `Ton objectif\nquotidien`, sous-titre « Il sert à toi seul. Le classement compte les points, pas l'objectif. »
Encart 🔒 **Aucune localisation** — « WalkIn lit tes pas, jamais tes trajets ni ta position. »
Trois options sélectionnables (rayon 18, padding 16/17, bordure 2 pt) : chiffre Space Grotesk 22 à gauche (largeur min 66), titre + description à droite.
- `5 000` **Tranquille** — « Une vie active normale »
- `8 000` **Régulier** — « Le plus choisi » *(sélection par défaut)*
- `12 000` **Ambitieux** — « Tu marches déjà beaucoup »
État sélectionné : bordure `#3D7FFF`, fond `rgba(61,127,255,0.13)`. Non sélectionné : bordure `rgba(255,255,255,0.09)`, fond `#122B54`.
Mention « Modifiable à tout moment dans ton profil. » puis CTA « Continuer ».

### 5.5 Première ligue (`leagueStart`)
Titre `Dernière étape :\nune ligue`, sous-titre « C'est là que la marche devient un jeu. Tu peux en rejoindre plusieurs. »
Deux grandes cartes (rayon 20, padding 20, icône 38 × 38) :
- 🔍 **Rejoindre une ligue** — « Avec un code d'invitation, ou parmi les ligues publiques. » (bordure bleue accentuée)
- ➕ **Créer ma ligue** — « Tu invites qui tu veux avec un lien. »
Lien bas : « Explorer l'app d'abord » → accueil en état vide.

### 5.6 Accueil / Dashboard (`home`)
L'écran le plus important. Ordre vertical strict :

1. **Header** — avatar 42 (dégradé bleu), pseudo (Inter 16.5/800), date + numéro de semaine (12.5, `#8FA3C4`), et à droite la **pastille de streak** : capsule `rgba(255,107,44,0.13)` bordure `rgba(255,107,44,0.3)`, mini-flamme 14 × 18 + nombre en Space Grotesk 14.5 or.
2. **Carte héros** (rayon 24, padding 20) :
   - Label « POINTS CETTE SEMAINE » (12.5/600, majuscules, `#8FA3C4`).
   - Chiffre Space Grotesk 46/700 — ex. `52 040`.
   - À droite : chip delta `▲ 2` (fond `rgba(52,211,153,0.14)`, texte `#34D399`) au-dessus du rang `3e` (Space Grotesk 26, exposant 14).
   - Barre de progression vers le rang supérieur + légende « 6 080 pts pour passer devant Emilio » / rang cible à droite.
   - Encart cliquable ligue : pastille 🏆 dégradé or, nom de ligue, « Division Or · fin dans 2j 14h », chevron. → détail de ligue.
3. **Ligne de deux cartes** (gap 12) :
   - Gauche (flex) : anneau de pas du jour — SVG/`Circle` trace 52 pt, épaisseur 7, fond `#0B1F3F`, remplissage `#3D7FFF`, extrémité arrondie, départ à −90°. À droite du cercle : `6 240` (Space Grotesk 19) et `/ 8 000 pas`.
   - Droite (118 pt) : `248` en `#FF6B2C` + label « kcal brûlées ».
4. **Carte « Ma semaine »** (rayon 20, padding 17) : titre + mention « 1 pas = 1 point » ; 7 barres verticales cliquables (hauteur de zone 82, gap 7, rayon 6) avec le total au-dessus (9,5/700) et l'initiale du jour en dessous ; jour courant en `#3D7FFF`, les autres en `#22406F`. Pied de carte séparé par un filet : point vert + « 2 080 kcal cette semaine · Apple Santé, sync il y a 4 min ». Tap sur une barre → détail du jour.
5. **Carte « Comment marcher plus »** — pastille 💡, titre, « 3 occasions calibrées sur ta journée. +2 400 pas sans rien changer d'autre. », chevron. → écran recommandations.
6. **Tab bar** : Accueil / Ligues / Profil (icônes trait 2.1, actif `#3D7FFF`, inactif `#6E82A3`).

> Il n'y a **ni liste d'activités récentes, ni bouton d'import** : tout arrive automatiquement de Santé. C'est un choix produit explicite.

### 5.7 Détail du jour (`activity`)
Ouvert depuis une barre de la carte « Ma semaine ».
Header : bouton retour circulaire 36 + titre du jour (« Dimanche 3 août »).
**Carte héros** : label « Pas du jour = points », chiffre 44 (`6 240`), chip « 78 % de ton objectif », barre de progression, puis 3 métriques en grille : `4,9 km` distance / `1 h 12` en mouvement / `248` kcal (en orange).
**Liste des séances** (carte rayon 20, lignes séparées par filet) — vient de HealthKit, l'utilisateur n'a rien saisi :
- 🚶 Trajet bureau · 08 h 15 · 21 min → `2 140`
- 👟 Marche du midi · 12 h 40 · 38 min → `3 180`
- 🏠 Le reste de la journée · Pas isolés → `920`
Mention finale : point vert + « Tout vient d'Apple Santé — rien à enregistrer à la main. »

### 5.8 Mes ligues (`leagues`)
Titre `Mes ligues` (Space Grotesk 26) + bouton `+` circulaire 38 bleu → rejoindre.
**Carte de ligue active** (bordure or `rgba(255,201,60,0.28)`) : pastille 🏆, nom, « Division Or · 28 membres · fin dans 2j », rang `3e` + delta `▲ 2` à droite ; puis aperçu du top 3 dans un encart `#0B1F3F` rayon 14, la ligne de l'utilisateur surlignée en bleu avec le libellé « Toi ».
**Deuxième carte** (ligue publique) : pastille 🌳, « Marcheurs de Nantes », « Publique · 142 membres · groupe 3/6 », rang `11e` delta `▼ 4`.
**Encart pointillé** bleu : « Deux ligues, c'est déjà bien » / « Tes points comptent dans toutes celles que tu rejoins. » + bouton « En rejoindre une autre ».

### 5.9 Rejoindre une ligue (`join`)
Header retour + titre `Rejoindre une ligue`.
Champ de recherche (carte rayon 14, loupe + placeholder « Nom, ville ou thème »).
Chips de filtre capsule : « Près de moi » (actif, bleu), « Débutants », « Boulot ».
Section **Ligues publiques** — lignes cliquables (pastille 40 × 40 colorée, nom, méta, lien « Rejoindre ») :
- 🌳 Marcheurs de Nantes — « 142 membres · 6 sous-groupes »
- 🌱 Premiers pas — « 38 membres · objectif 5 000 »
- 💼 Pause déj — « 87 membres · lun-ven »
Filet séparateur, puis section **J'ai un code** : 6 cases 56 pt de haut (rayon 14), la case active bordée `#3D7FFF`, les autres `rgba(255,255,255,0.1)` avec un point `#3B537D`. CTA « Valider le code ».
*Note :* « Créer ma ligue » (nom, type privée/publique, génération du code + lien d'invitation) reste **à concevoir** — non maquetté, voir §10.

### 5.10 Détail de ligue (`league`)
Header : retour + nom `Ligue Plug'Heur` + sous-titre « Privée · 28 membres · sous-groupe 1/1 » + bouton `⋯`.
**Bandeau de division** (dégradé or translucide, bordure `rgba(255,201,60,0.3)`, rayon 16) : pastille 🏆, « Division Or », « 1 winner dimanche 23 h 59 · top 5 montent, 3 derniers descendent », et à droite le compte à rebours `2j 14h` / « restants ».
**Podium** : 3 colonnes alignées en bas. Rang 1 au centre — avatar 64 bordure 3 pt or + halo radial, pseudo or, score or Space Grotesk 16, marche 86 × 88 en dégradé `rgba(255,201,60,0.18)` → `#152F5C` avec bord haut or et le chiffre `1` en 30. Rang 2 à gauche (argent, avatar 52, marche 78 × 56, chiffre 22), rang 3 à droite (bronze, marche 78 × 44).
**Séparateur de zone de montée** : point vert + « ZONE DE MONTÉE » (11/700, majuscules, `letter-spacing 0.1em`) + filet + libellé de colonne à droite « pas · kcal de la semaine ».
**Lignes de classement** (padding `10 / 20`, bordure gauche 3 pt) — colonnes : rang (22 pt, or si top 3, bleu si moi), delta (15 pt, vert/rouge/gris), avatar 34, pseudo + sous-titre, puis à droite points (Space Grotesk 14.5) au-dessus des kcal (10.5, `#6E82A3`).
Ligne de l'utilisateur : fond `rgba(61,127,255,0.13)`, bordure gauche `#3D7FFF`, pseudo en 800.
Données de référence (semaine 32, `pas = points`) :

| # | Pseudo | Points | kcal | Delta | Sous-titre |
|---|---|---|---|---|---|
| 1 | LouisElMejor | 68 940 | 2 758 | ▲1 | Winner en cours · 3 j en tête |
| 2 | Emilio | 58 120 | 2 325 | ▼1 | 6 080 pas d'avance sur toi |
| 3 | **Arthuro** | 52 040 | 2 082 | ▲2 | Toi · streak 12 j |
| 4 | Simphiwe | 50 880 | 2 035 | ▼1 | 1 160 pas derrière toi |
| 5 | Nadia | 47 310 | 1 892 | ▲3 | Dernière place qui monte |
| 6 | Théo | 44 620 | 1 785 | – | |
| 7 | Marion | 41 050 | 1 642 | ▼2 | |
| 8 | Yacine | 36 480 | 1 459 | ▲1 | Zone de relégation |
| 9 | Clara | 32 190 | 1 288 | ▼3 | |
| 10 | Ibrahim | 27 850 | 1 114 | – | |

**Séparateur de zone de relégation** (point + libellé rouges) puis bouton « Charger les 18 suivants » — pagination par lots de 20, à prévoir dès le départ pour les ligues 100+.
Tab bar présente, onglet Ligues actif.

### 5.11 Profil (`profile`)
Avatar 62 + pseudo (Space Grotesk 22) + « Membre depuis mars 2026 ».
**Trois tuiles** (flex, rayon 18, padding 14) : `1,42 M` points totaux · `28` meilleur streak (en `#FF6B2C`) · `56 800` kcal au total.
**Carte historique du streak** : titre + « 12 semaines », 12 barres verticales (hauteur de zone 74, gap 5, rayon 4) colorées par intensité — `#FFC93C` > 85 %, `#FF6B2C` > 60 %, `#A5461F` sinon, `#1D3A6B` pour une semaine cassée.
**Carte « Comment marcher plus »** (💡, « Des occasions, pas un programme. ») → recommandations.
**Badges** — « 5 / 24 », grille 4 colonnes, tuiles carrées rayon 18. Débloqué : fond `rgba(255,201,60,0.12)`, bordure `rgba(255,201,60,0.35)`, opacité 1. Verrouillé : fond `#122B54`, bordure `rgba(255,255,255,0.07)`, opacité 0.32.
Débloqués : 🔥 Streak 7 j · 👟 10 k pas · 🌅 Avant 8 h · 🏆 Podium · 🔁 4 semaines pleines. Verrouillés : 🔥 Streak 30 j · 💎 Platine · 🌙 Marche du soir.
Mention finale (11.5, `#6E82A3`) : « WalkIn est gratuit et sans pub. Aucune donnée de localisation n'est lue ni stockée. »
> Les badges portent sur la **régularité et l'effort**, jamais sur des lieux ou des trajets.

### 5.12 Comment marcher plus (`tips`)
Écran de recommandations — c'est le levier « encourager à bouger ».
Header retour + titre `Marcher plus`. Intro : « Pas de programme d'entraînement. Des occasions à prendre dans la journée que tu as déjà. »
**Carte « Pour aujourd'hui »** (bordure bleue) — titre + « +2 400 pas possibles » en bleu ; 3 lignes sur fond `#0B1F3F` rayon 15, chacune avec pastille d'icône, titre, précision, et à droite le gain en pas (Space Grotesk 14) au-dessus des kcal (orange) :
- 🚏 Descends un arrêt plus tôt · « 7 min de plus sur ton trajet du soir » → **+900** / 36 kcal
- 📞 Ton appel de 15 h, debout · « 20 min au téléphone en marchant » → **+2 000** / 80 kcal
- 🥗 Boucle de 10 min après manger · « Le meilleur moment pour la digestion » → **+1 300** / 52 kcal
**Section « Au bureau »** (carte, 3 lignes à filet) : 🪜 Les escaliers, deux étages max — « Au-delà, l'ascenseur, sans culpabilité » · 🚰 La fontaine la plus loin — « 6 allers-retours par jour ≈ 700 pas » · 🧍 Réunion de 15 min en marchant — « À deux, ça passe mieux qu'en visio ».
**Section « Les jours creux »** : 🌅 10 minutes avant 9 h — « Ton streak est sécurisé pour la journée » · 🎧 Un épisode = une marche — « 30 min de podcast ≈ 3 500 pas » · 🛒 Les courses à pied, en deux fois — « Moins lourd, deux fois plus de pas ».
**Encart vert** 🎯 « Bouger, pas performer » — « 3 000 pas de plus par jour, c'est déjà 120 kcal et un streak qui tient. Le reste suit tout seul. »
Mention : « Ces suggestions sont calculées sur tes pas seuls. WalkIn n'utilise aucune donnée de localisation et reste gratuit. »
**Logique de personnalisation (v1, locale, sans localisation)** : classer les créneaux de la journée par déficit de pas sur les 14 derniers jours, et proposer les 3 suggestions dont le créneau est le plus creux. Aucun appel réseau, aucune inférence de lieu.

### 5.13 États annexes
Chacun est un écran complet, au même niveau de finition.

**Aucune ligue (`1i`)** — podium fantôme à 50 % d'opacité. Titre `Ton podium est vide`, corps « Tes 6 240 pas et tes 248 kcal d'aujourd'hui ne comptent nulle part. Une ligue et ça change. » CTA « Rejoindre une ligue », secondaire « Créer la mienne ».

**Streak perdu (`1j`)** — flamme éteinte (gris `#25406F` / `#2E4C80`) + deux volutes de fumée. Titre `Streak remis à zéro`, corps « 14 jours d'affilée, c'était ton deuxième meilleur. Tes points de la semaine sont intacts. » Encart : `1` en orange + « 2 400 pas aujourd'hui et la flamme repart. Tu es à 62 % de ton objectif. » CTA « Relancer aujourd'hui ». **Aucune formulation culpabilisante, aucun emoji triste.**

**Erreur de sync HealthKit (`1k`)** — bandeau or (`rgba(255,201,60,0.09)`, bordure `rgba(255,201,60,0.32)`) : « Pas de nouveaux pas depuis 6 h » + « WalkIn n'a plus accès à Santé. Réactive « Pas » et « Entraînements » dans Réglages → Santé → Accès aux données. » Deux boutons : **Ouvrir Réglages** (fond or, texte navy) et **Réessayer** (contour). En dessous, la carte héros à 55 % d'opacité avec « dernière sync 07 h 12 ». Mention : « Le classement reste consultable avec les dernières données connues — on n'efface rien et on ne bloque pas l'app. »

**Fin de semaine (`1l`)** — « SEMAINE 32 · TERMINÉE », transition de division (badge Or à 45 % → flèche bleue → badge Platine 💎 dégradé `#9BE8FF`→`#3D7FFF`), titre `3e — tu montes`, corps « 18 240 points, ta meilleure semaine depuis juin. Nouvelle ligue lundi 6 h. » Récap des 3 premiers avec leur mouvement `▲ Platine`. CTA « Revoir ma semaine », secondaire « Continuer ».
> À l'implémentation, aligner le chiffre du récap sur les points réels de la semaine (52 040 dans le jeu de données de référence).

**Célébration d'import (`1g` / `1h`)** — deux options, **à trancher avec le designer** :
- `1g` plein écran : « MARCHE ENREGISTRÉE », `+4 820` en 78 pt, « pas · 4 820 points · 193 kcal », encart vert « Tu passes 3e dans Plug'Heur / 6 080 pts derrière Emilio », ligne « Streak porté à 12 jours », CTA « Voir le classement ».
- `1h` carte non bloquante sur l'accueil (recommandé pour les imports quotidiens répétés) : carte remontant du bas avec ombre `0 -14px 40px rgba(0,0,0,0.45)`, deux boutons « Classement » / « Détail ».
Règle de déclenchement suggérée : `1g` seulement pour un changement de rang ou un palier de streak, `1h` sinon. Ne jamais célébrer deux fois la même journée.

---

## 6. Composant signature — la flamme de streak

Trois variantes ont été explorées, **la variante d'échelle continue est celle du prototype**. À confirmer avec le designer avant implémentation (voir §10).

**Géométrie** (viewBox `0 0 44 56`, à reproduire en `Path` SwiftUI) :
- Contour : `M22 1 C31 14 40 20 40 33 C40 45 31 55 22 55 C13 55 4 45 4 33 C4 22 14 15 22 1 Z`
- Cœur : `M22 21 C27 29 31 32 31 39 C31 46 27 50 22 50 C17 50 13 46 13 39 C13 34 18 28 22 21 Z`

**Échelle par palier** (dégradé vertical bas → haut) :

| Streak | Taille | Contour | Cœur | Halo |
|---|---|---|---|---|
| 0 (perdu) | 56 × 72 | `#25406F` | `#2E4C80` | aucun, + 2 volutes de fumée |
| 1–3 | 26 × 34 | `#4A6491` uni | aucun | aucun |
| 4–7 | 34 × 44 | `#C4562A` → `#FF6B2C` | aucun | aucun |
| 8–29 | 46 × 58 | `#FF3D00` → `#FF9B2C` | `#FFDE8A` 90 % | aucun |
| 30+ | 60 × 76 | `#FF3D00` → `#FFC93C` → `#FFF3C4` | `#FFFFFF` 85 % | radial `rgba(255,201,60,0.35)` |

**Animations** : respiration `scale 1 → 1.045` + `translateY -1.5 pt`, 2.2–2.6 s, aller-retour infini, easing `easeInOut`. Halo : opacité `0.45 → 0.8`, 3 s, aller-retour. Sur iOS, préférer `.symbolEffect`/`TimelineView` et **respecter `accessibilityReduceMotion`**.

Variantes alternatives disponibles dans le prototype : `1c` flamme dans un anneau segmenté de 7 jours ; `1d` barres de braise sans flamme (plus dense, plus sobre).

---

## 7. Architecture technique suggérée

### 7.1 Stack
- **SwiftUI**, iOS 17+ (`NavigationStack`, `Observation`, `ContentUnavailableView`, `.sensoryFeedback`).
- **HealthKit** en lecture seule.
- **Sign in with Apple** (`AuthenticationServices`).
- Persistance locale : **SwiftData** (cache des jours, séances, classements) pour que l'app s'ouvre instantanément et fonctionne hors ligne.
- Backend : au choix, mais il en faut un pour les ligues. Le plus rapide : **Supabase** (Postgres + Row Level Security + Edge Functions pour la clôture hebdo) ou **CloudKit** si tu veux rester 100 % Apple — attention, **les données santé ne doivent pas être stockées dans iCloud/CloudKit** (règle Apple), donc si CloudKit, n'y écris que des points agrégés, jamais de données HealthKit brutes.
- Push : APNs via le backend (fin de semaine, changement de rang, streak en danger).

### 7.2 HealthKit — points d'attention
```
Types lus :
  HKQuantityType(.stepCount)
  HKQuantityType(.activeEnergyBurned)
  HKQuantityType(.distanceWalkingRunning)
  HKObjectType.workoutType()          // pour découper la journée en séances
```
- Aucune écriture → pas besoin de `NSHealthUpdateUsageDescription`.
- Utiliser `HKStatisticsCollectionQuery` (intervalle 1 jour) pour les totaux, et `HKAnchoredObjectQuery` + `HKObserverQuery` + `enableBackgroundDelivery` pour les mises à jour en arrière-plan.
- **Dédoublonner** : plusieurs sources (iPhone + Apple Watch) déclarent les mêmes pas. Se fier aux statistiques agrégées de HealthKit, ne pas sommer les échantillons à la main.
- Le simulateur ne génère pas de pas : prévoir un mode de données de démonstration (utile aussi pour la review Apple).
- Ne **jamais** demander `CoreLocation`. Ne pas lire `HKWorkoutRoute`.
- Gérer les 3 états d'autorisation : accordée, refusée, partielle (l'app doit fonctionner dans les trois — écran `1k`).

### 7.3 Modèle de données (backend)
```
user            id, apple_user_id, pseudo, avatar_color, daily_goal, created_at, timezone
daily_entry     user_id, date, steps, kcal, is_active_day        (unique: user_id + date)
league          id, name, kind(private|public), invite_code, theme, city, created_by, created_at
league_member   league_id, user_id, subgroup_id, division, joined_at
subgroup        id, league_id, division, week_start, member_count (20–30)
weekly_score    subgroup_id, user_id, week_start, points, kcal, rank, previous_rank
weekly_result   subgroup_id, week_start, winner_user_id, promoted[], relegated[]
streak          user_id, current, best, last_active_date
badge_unlock    user_id, badge_key, unlocked_at
```
- Le client envoie des **agrégats journaliers** (`steps`, `kcal`), jamais d'échantillons HealthKit bruts.
- Snapshot des rangs chaque nuit → alimente les deltas ▲▼.
- Job de clôture le dimanche 23 h 59 (fuseau de la ligue) : désigne le winner, calcule montées/descentes, réaffecte les sous-groupes, remet les scores à zéro, envoie les notifications.

### 7.4 État côté app
```
AppState        currentUser, authState, healthAuthState, lastSyncDate
TodayState      steps, kcal, goal, ringProgress, sessions[]
WeekState       dailySteps[7], weeklyPoints, weeklyKcal
StreakState     current, best, history[12], lostAt?
LeaguesState    leagues[], selectedLeagueId
LeagueDetail    division, endsAt, podium[3], standings[], page, hasMore, subgroupLabel
TipsState       suggestions[3], sections[]
```
Navigation : `NavigationStack` par onglet, 3 onglets (Accueil, Ligues, Profil). L'onboarding est un flow modal plein écran présenté tant que `authState != .authenticated`.

---

## 8. Publication sur l'App Store — checklist

**Compte et configuration**
- [ ] Apple Developer Program (99 $/an). Compte Organisation → numéro DUNS requis (comptez 1 à 2 semaines de délai).
- [ ] Bundle ID + App ID avec les capabilities **HealthKit**, **Sign in with Apple**, **Push Notifications**.
- [ ] `NSHealthShareUsageDescription` rédigée précisément — pas de formule vague. Exemple : « WalkIn lit vos pas et vos calories actives pour calculer vos points et votre classement de ligue. Aucune autre donnée de santé n'est lue, et aucune donnée de localisation n'est utilisée. »
- [ ] `Info.plist` : ne déclarer **aucune** clé de localisation.

**Règles HealthKit (motifs de rejet fréquents)**
- [ ] Aucune donnée santé stockée dans iCloud/CloudKit.
- [ ] Aucune donnée santé utilisée pour de la publicité, du marketing ou revendue à des tiers — même agrégée.
- [ ] L'app reste fonctionnelle si l'utilisateur refuse HealthKit.
- [ ] L'usage principal de l'app est cohérent avec la santé/le fitness.

**Confidentialité et conformité**
- [ ] URL de politique de confidentialité en ligne (obligatoire dès qu'on lit des données santé).
- [ ] App Privacy « nutrition label » : Health & Fitness (lié à l'identité), Identifiers, User Content.
- [ ] **Suppression de compte accessible dans l'app** (obligatoire).
- [ ] RGPD : export et suppression des données sur demande.

**Contenu généré par les utilisateurs** (pseudos, noms de ligues, ligues publiques) — sinon rejet Guideline 1.2 :
- [ ] CGU / EULA acceptées à l'inscription.
- [ ] Signalement d'un utilisateur ou d'une ligue.
- [ ] Blocage d'un utilisateur.
- [ ] Filtre de mots interdits sur les pseudos et noms de ligue.
- [ ] Moyen de contact pour la modération, réponse sous 24 h.

**Fiche produit**
- [ ] Icône 1024 × 1024 (sans transparence, sans coins arrondis).
- [ ] Captures d'écran 6.9" et 6.5" (les autres tailles sont dérivées).
- [ ] Nom (30 car.), sous-titre (30 car.), description, mots-clés (100 car.).
- [ ] Classification d'âge : 4+ (aucun contenu sensible), mais déclarer l'interaction sociale.
- [ ] Politique de confidentialité + URL de support.

**Review**
- [ ] Compte de démonstration fourni + note expliquant **comment simuler des pas** (le simulateur n'en produit pas) — sinon rejet pour « impossible à tester ».
- [ ] Build via Xcode Cloud ou Xcode → TestFlight, test interne, puis soumission.
- [ ] Délai typique 24–48 h. Prévoir 1 à 2 aller-retours sur la justification HealthKit.

---

## 9. Estimation d'effort

| Chantier | Solo expérimenté |
|---|---|
| HealthKit (pas, kcal, séances, background delivery, dédoublonnage) | 1–2 sem. |
| Backend (auth Apple, ligues, agrégation, clôture hebdo, divisions, sous-groupes) | 3–4 sem. |
| 13 écrans SwiftUI + animations (flamme, podium, transitions) | 3–4 sem. |
| Recommandations + badges + historique streak | 1 sem. |
| Push, états d'erreur, réglages, suppression de compte, CGU/modération | 1–2 sem. |
| QA, TestFlight, corrections de review | 1–2 sem. |
| **Total** | **10–14 semaines** (6–8 à deux développeurs) |

---

## 10. Points ouverts (à trancher avant ou pendant le dev)

1. **Variante de flamme** : échelle continue (celle du prototype), anneau de 7 jours (`1c`), ou barres de braise (`1d`) ?
2. **Célébration** : plein écran `1g` ou carte non bloquante `1h` ? (recommandation : `1h` par défaut, `1g` sur changement de rang ou palier de streak)
3. **Podium** : marches (`1e`, actuel) ou bandeau rang 1 + liste dense (`1f`) ? `1f` est plus efficace sur les ligues 100+.
4. **Écran « Créer une ligue »** non maquetté : nom, type privée/publique, génération du code et du lien d'invitation.
5. **Choix du pseudo** : mentionné à l'écran de connexion mais pas encore maquetté.
6. **Seuil de jour actif** (2 000 pas) et **liste complète des 24 badges** à valider.
7. Localisation FR/EN : le prototype est en français, prévoir les chaînes localisées dès le départ.

---

## 11. Fichiers du bundle

| Fichier | Rôle |
|---|---|
| `README.md` | ce document — se suffit à lui-même |
| `WalkIn.dc.html` | prototype cliquable + variantes de composants + états annexes |
| `ios-frame.jsx` | cadre d'iPhone utilisé par le prototype (référence de design uniquement) |
| `support.js` | runtime du prototype — nécessaire pour l'ouvrir, sans intérêt pour l'app |

Les trois fichiers doivent rester dans le même dossier pour que le prototype s'ouvre. **Aucun n'est destiné à être porté tel quel dans l'app.**
