<div align="center">

<img src="docs/logo.png" width="128" height="128" alt="Logo Clipboard" />

# Clipboard

**Un gestionnaire de presse-papier simple, natif et moderne pour macOS.**

[![macOS](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.10-F05138?logo=swift&logoColor=white)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

</div>

---

## Aperçu

Clipboard vit discrètement dans votre barre de menu. Un raccourci, et tout ce que vous avez copié récemment est là — recherchable, épinglable, et reconnu intelligemment selon son type.

## Fonctionnalités

| | |
|---|---|
| 📋 **Historique automatique** | Texte et images, capturés en temps réel |
| 🔍 **Recherche instantanée** | Retrouvez n'importe quel élément en tapant |
| 📌 **Favoris épinglés** | Gardez vos éléments importants à portée de main |
| ⌨️ **100% clavier** | Raccourci global personnalisable, navigation aux flèches |
| 🎯 **Détection automatique** | Liens, emails, couleurs, images reconnus avec icône dédiée |
| 🚀 **Lancement au démarrage** | Activable en un clic, sans permission macOS particulière |
| 🔒 **Respect de la vie privée** | Historique en mémoire uniquement, jamais écrit sur disque |
| 🎨 **Design natif macOS** | Vibrancy, SF Symbols, clair/sombre automatique |

## Installation

### Télécharger (recommandé)

Téléchargez la dernière version depuis l'onglet [Releases](../../releases), ouvrez le `.dmg`, et glissez **Clipboard.app** dans votre dossier `Applications`.

> L'application n'étant pas signée avec un certificat Apple Developer payant, macOS Gatekeeper affichera un avertissement au premier lancement. Faites **clic droit → Ouvrir** plutôt qu'un double-clic.

### Compiler depuis les sources

```bash
git clone https://github.com/<votre-utilisateur>/clipboard.git
cd clipboard
./scripts/build_dmg.sh
```

Le script compile le projet en mode release, génère l'icône, construit un bundle `.app` signé en ad-hoc, et produit un `.dmg` prêt à distribuer dans `build/`.

### Lancer en développement

```bash
swift build
.build/debug/clipboard
```

## Utilisation

- **Clic gauche** sur l'icône dans la barre de menu (ou raccourci clavier) → ouvre l'historique
- **Clic** sur un élément → le recopie dans le presse-papier
- **Survol** d'un élément → épingler ou supprimer
- **Flèches ↑↓ + Entrée** → naviguer et copier au clavier, **Échap** pour fermer
- **Clic droit** sur l'icône → quitter l'application
- **⚙️** dans le popup → changer le raccourci clavier, activer le lancement au démarrage

## Structure du projet

```
Sources/clipboard/
├── main.swift                   # Point d'entrée, verrou d'instance unique
├── AppDelegate.swift            # Barre de menu, popover, raccourcis
├── Models/
│   └── ClipItem.swift           # Modèle d'élément + détection de type
├── Services/
│   ├── ClipboardStore.swift     # État de l'historique, sélection, toasts
│   ├── ClipboardMonitor.swift   # Surveillance du presse-papier système
│   ├── HotkeyManager.swift      # Raccourci clavier global (Carbon)
│   ├── ShortcutStore.swift      # Persistance du raccourci personnalisé
│   └── LoginItemManager.swift   # Lancement automatique (LaunchAgent)
└── Views/
    ├── MenuBarView.swift        # Interface principale du popup
    ├── ClipRowView.swift        # Ligne d'élément d'historique
    ├── SettingsView.swift       # Panneau de préférences
    └── ShortcutRecorderView.swift # Capture d'une combinaison de touches

scripts/
├── build_app.sh                 # Build → bundle .app signé + .zip
├── build_dmg.sh                 # Build → .dmg prêt à distribuer
└── generate_icon.swift          # Génère l'icône de l'app
```

## Licence

Distribué sous licence [MIT](LICENSE).
