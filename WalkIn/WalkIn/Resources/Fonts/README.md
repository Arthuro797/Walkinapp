# Polices — à déposer ici

Le design WalkIn utilise deux familles sous licence **OFL** (libres, gratuites,
redistribuables) :

- **Space Grotesk** — chiffres, titres d'écran, tout ce qui est « score ».
- **Inter** — tout le reste.

Ces fichiers `.ttf` sont des binaires tiers et ne sont **pas** versionnés dans ce
dépôt. Tant qu'ils sont absents, l'app tombe proprement sur des polices système
équivalentes (SF Pro Rounded pour les chiffres, SF Pro pour le texte) — voir
`DesignSystem/Typography.swift`.

## Pour activer les polices exactes du design

1. Télécharge les fichiers (Google Fonts, licence OFL) :
   - Space Grotesk : `Medium`, `SemiBold`, `Bold`
   - Inter : `Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`
2. Renomme-les **exactement** ainsi, puis dépose-les dans ce dossier :
   ```
   SpaceGrotesk-Medium.ttf
   SpaceGrotesk-SemiBold.ttf
   SpaceGrotesk-Bold.ttf
   Inter-Regular.ttf
   Inter-Medium.ttf
   Inter-SemiBold.ttf
   Inter-Bold.ttf
   Inter-ExtraBold.ttf
   ```
3. Ces noms sont déjà déclarés dans `Info.plist` (`UIAppFonts`) et attendus par
   `AppFont` — rien d'autre à faire, la détection est automatique au lancement.

> Vérifie que le **nom PostScript** correspond (par ex. `SpaceGrotesk-Bold`).
> Si un fichier a un nom PostScript différent, ajuste le mapping dans
> `Typography.swift`.
