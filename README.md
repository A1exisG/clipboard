# Clipboard

Un gestionnaire de presse-papier simple, natif et moderne pour macOS. Application de barre de menu, légère, sans fenêtre encombrante.

## Fonctionnalités

- Historique automatique du presse-papier (texte et images)
- Recherche instantanée
- Favoris épinglés
- Copie en un clic avec confirmation visuelle
- Raccourci clavier global, personnalisable (par défaut `Cmd+Shift+V`)
- Navigation complète au clavier (flèches, Entrée, Échap)
- Détection automatique du type de contenu (liens, emails, couleurs, images)
- Lancement automatique au démarrage (activable/désactivable)
- Historique en mémoire uniquement, jamais sauvegardé sur disque
- Design natif macOS, suit le mode clair/sombre du système
- Icône discrète dans la barre de menu

## Prérequis

- macOS 13 ou supérieur
- Xcode Command Line Tools (`xcode-select --install`)

## Installation

### Compiler depuis les sources

```bash
git clone https://github.com/<votre-utilisateur>/clipboard.git
cd clipboard
./scripts/build_app.sh
```

Le script compile le projet en mode release, construit un bundle `.app` signé en ad-hoc, et génère une archive prête à partager.

L'application se trouve ensuite dans `build/Clipboard.app`. Glissez-la dans votre dossier `Applications`.

> Comme l'application n'est pas signée avec un certificat Apple Developer, macOS Gatekeeper affichera un avertissement au premier lancement. Faites **clic droit → Ouvrir** plutôt qu'un double-clic.

### Lancer en développement

```bash
swift build
.build/debug/clipboard
```

## Utilisation

- Cliquez sur l'icône presse-papier dans la barre de menu (ou utilisez le raccourci clavier) pour ouvrir l'historique
- Cliquez sur un élément pour le recopier dans le presse-papier
- Survolez un élément pour l'épingler ou le supprimer
- Clic droit sur l'icône pour quitter l'application
- Accédez aux préférences via l'icône ⚙️ dans le popup pour changer le raccourci clavier ou activer le lancement au démarrage

## Structure du projet

```
Sources/clipboard/
├── main.swift              # Point d'entrée, verrou d'instance unique
├── AppDelegate.swift        # Barre de menu, popover, raccourcis
├── Models/
│   └── ClipItem.swift       # Modèle d'élément du presse-papier + détection de type
├── Services/
│   ├── ClipboardStore.swift     # État de l'historique (recherche, sélection, toasts)
│   ├── ClipboardMonitor.swift   # Surveillance du presse-papier système
│   ├── HotkeyManager.swift      # Raccourci clavier global (Carbon)
│   ├── ShortcutStore.swift      # Persistance du raccourci personnalisé
│   └── LoginItemManager.swift   # Lancement automatique au démarrage (LaunchAgent)
└── Views/
    ├── MenuBarView.swift        # Interface principale du popup
    ├── ClipRowView.swift        # Ligne d'élément d'historique
    ├── SettingsView.swift       # Panneau de préférences
    └── ShortcutRecorderView.swift # Capture d'une combinaison de touches
```

## Licence

MIT
