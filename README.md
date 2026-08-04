# WalkIn — iOS (SwiftUI + HealthKit)

App de *social walking* gamifiée : tes pas lus dans **Apple Santé** deviennent
des points, les points alimentent un classement hebdomadaire de ligue, et la
régularité alimente un streak. **100 % gratuit, sans pub, sans achat intégré,
sans donnée de localisation.**

Ce dépôt contient l'app iOS native (SwiftUI, iOS 17+) construite à partir du
handoff de design fourni. Le document de design complet est repris dans
[`docs/DESIGN_HANDOFF.md`](docs/DESIGN_HANDOFF.md).

---

## Ouvrir et lancer

1. **Xcode 16 ou plus récent** est requis (le projet utilise les *synchronized
   file groups*, `objectVersion 77`).
2. Ouvre `WalkIn/WalkIn.xcodeproj`.
3. Cible : **iPhone, iOS 17+**. Sélectionne un simulateur iPhone et lance (`⌘R`).
4. Dans **Signing & Capabilities**, choisis ton *Team* (le champ est vide par
   défaut). Les capabilities **HealthKit**, **Sign in with Apple** et **Push
   Notifications** sont déjà déclarées dans `WalkIn/WalkIn.entitlements`.

### Données de démonstration (important)

Le simulateur iOS ne génère aucun pas. L'app le détecte : si HealthKit ne
renvoie rien (simulateur, ou autorisation refusée), elle bascule
automatiquement sur un **jeu de données de démo** calé sur les chiffres des
maquettes (6 240 pas aujourd'hui, ~52 040 points la semaine). C'est aussi ce
qui permet à la review Apple de voir l'app peuplée.

Sur un **appareil réel** avec des pas dans Santé, l'app lit les vraies données.

---

## Ce qui est implémenté

**Onboarding** (flow modal plein écran) : bienvenue (3 diapos) → Sign in with
Apple → explicatif HealthKit *avant* la popup système → objectif quotidien →
première ligue.

**App principale** (3 onglets — Accueil / Ligues / Profil) :
- **Accueil** : header + streak, carte héros (points de la semaine, rang,
  delta, encart ligue), anneau de pas du jour + kcal, carte « Ma semaine »
  (7 barres cliquables), teaser « Comment marcher plus ».
- **Détail du jour** : héros + séances issues de HealthKit (lecture seule).
- **Ligues** : liste des ligues, rejoindre (recherche publique + code à 6
  cases), détail de ligue (bandeau division, podium, zones de montée/relégation,
  classement paginé), création de ligue.
- **Profil** : tuiles de stats, historique de streak sur 12 semaines, badges,
  réglages (objectif, liens légaux, **suppression de compte**, aperçu des états
  annexes).
- **Marcher plus** : recommandations calculées sur les pas seuls, sans
  localisation.

**États annexes** (§5.13 du handoff) : aucune ligue, streak perdu (jamais
culpabilisant), erreur de sync HealthKit, fin de semaine + changement de
division, carte de célébration d'import. Visualisables via *Profil → Réglages →
Aperçu des états annexes*.

**Composant signature** : la flamme de streak à échelle continue (géométrie
`Path` reproduite du handoff, animation de respiration respectant *Reduce
Motion*).

**HealthKit** (lecture seule) : pas, énergie active, distance, séances (walking/
running/hiking). Agrégation via `HKStatisticsCollectionQuery` (dédoublonnage
iPhone + Watch), `HKObserverQuery` + background delivery. **Aucune écriture,
aucune localisation, aucun `HKWorkoutRoute`.**

**Persistance** : SwiftData local (jour, profil). Les données santé ne quittent
jamais l'appareil et ne sont jamais écrites dans iCloud/CloudKit.

---

## Architecture

```
WalkIn/WalkIn/
├── WalkInApp.swift            # entrée @main, ModelContainer SwiftData
├── DesignSystem/              # Palette, Typography (slot polices), Layout
├── Models/                    # modèles métier, règles (1 pas = 1 point…), formatters
├── Store/                     # SwiftData (CachedDay, UserProfile), AppState @Observable
├── HealthKit/                 # HealthKitManager (read-only) + SyncEngine (+ fallback démo)
├── Services/                  # LeagueService (protocole) + mock, DemoData
├── Components/                # flamme, anneau, barres, podium, badges, avatar…
├── Onboarding/                # welcome, auth, health, goal, league start
├── Home/                      # RootView + tab bar, dashboard, détail du jour
├── Leagues/                   # liste, rejoindre, détail, créer
├── Profile/                   # profil, réglages
├── Tips/                      # marcher plus
├── States/                    # états annexes + galerie QA
└── Resources/Fonts/           # slot pour Space Grotesk / Inter (voir README dedans)
```

### Ligues : mock derrière un protocole

Les ligues, le classement et la clôture hebdo nécessitent un backend (le
handoff suggère Supabase ou CloudKit). Cette livraison implémente
`MockLeagueService`, un service **en mémoire** seedé avec les données de
référence du handoff (semaine 32), **derrière le protocole `LeagueServing`**.
Toute l'UI ligues fonctionne. Pour brancher un vrai backend, il suffit d'écrire
un `SupabaseLeagueService: LeagueServing` et de le substituer — aucun écran à
toucher. Le modèle de données cible est documenté au §7.3 du handoff.

### Polices

Space Grotesk et Inter (OFL) ne sont pas versionnées (binaires tiers). Tant
qu'elles sont absentes, l'app utilise un fallback système propre (SF Pro Rounded
pour les scores, SF Pro pour le texte). Pour activer les polices exactes du
design, voir [`WalkIn/WalkIn/Resources/Fonts/README.md`](WalkIn/WalkIn/Resources/Fonts/README.md).

---

## Ce qui reste à faire (hors périmètre de cette livraison)

- **Backend** : auth Apple côté serveur, ligues, agrégats journaliers, snapshot
  quotidien des rangs, job de clôture du dimanche 23 h 59 (winner, montées/
  descentes, sous-groupes 20–30), APNs.
- **Modération UGC** (requis App Store) : signalement, blocage, filtre de mots
  sur pseudos/noms de ligue, CGU à l'inscription. Les entrées légales et la
  suppression de compte sont déjà câblées côté UI.
- **App Icon 1024×1024** et captures d'écran (le slot d'icône est prêt).
- Choix produit ouverts (§10 du handoff) : variante de flamme, règle de
  célébration, podium dense pour les ligues 100+, écran « créer une ligue »
  complet, localisation EN.

La checklist complète de publication App Store est au §8 du handoff.

---

## Principes non négociables (respectés dans le code)

- iOS uniquement, SwiftUI, HealthKit natif, iOS 17+.
- **Aucune donnée de localisation** lue, demandée ou stockée. Aucune clé
  `NSLocation*` dans `Info.plist`, jamais de `CoreLocation` ni `HKWorkoutRoute`.
- Pas de paywall, pas de premium, pas de tracking live dans l'app.
- Ton direct, jamais culpabilisant (voir l'écran « streak perdu »).
- 1 pas = 1 point. L'objectif quotidien n'influence jamais le classement.
