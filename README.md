# FixFlow

FixFlow est une application Flutter responsive de gestion d'atelier de réparation. Elle permet à un réparateur de téléphones et d'ordinateurs de suivre ses dossiers depuis la réception de l'appareil jusqu'à sa livraison.

> Tous les clients, appareils, numéros et montants inclus sont fictifs. L'application démarre directement en mode démonstration, sans compte ni clé secrète.

![Tableau de bord FixFlow](docs/screenshots/dashboard-web.png)

## Fonctionnalités

- Tableau de bord : dossiers en cours, prêts, en retard et chiffre d'affaires encaissé
- Création d'une fiche avec client, appareil, série, problème, diagnostic et montants
- Recherche par client, appareil ou numéro et filtres par statut
- Six statuts métier, de `Reçu` à `Livré`
- Historique horodaté de chaque changement de statut
- Gestion des clients avec recherche et nombre de dossiers associés
- Catalogue de stock hiérarchique par marque, modèle et type de pièce
- Création de pièces, entrées, sorties, seuil minimum et alertes
- Calcul automatique du sous-total HT, de la TVA à 20 % et du total TTC
- Génération et impression d'un devis PDF en français
- Persistance locale sur Android et Web avec réinitialisation de la démo
- États de chargement, erreur, recherche vide et validations de formulaires
- Interface Material 3 responsive pour téléphone et écran large

## Technologies

- Flutter et Dart
- Material 3
- `shared_preferences` pour la persistance locale JSON
- `pdf` et `printing` pour les devis
- `intl` pour les dates et montants français

## Architecture

```text
lib/
├── data/
│   ├── app_store.dart          # État, persistance et actions métier
│   └── demo_repairs.dart       # Jeu de données fictif
├── models/
│   ├── client.dart
│   ├── repair.dart
│   └── stock_item.dart
├── screens/
│   └── home_screen.dart        # Navigation et écrans responsive
├── services/
│   └── quote_pdf_service.dart  # Création des devis PDF
└── main.dart                   # Thème et démarrage
```

Le dépôt local peut être remplacé plus tard par Supabase sans modifier les modèles métier ni la présentation.

## Installation

Prérequis : Flutter 3.41 ou plus récent.

```bash
flutter pub get
flutter run -d chrome
```

Pour Android :

```bash
flutter run
```

## Qualité et builds

```bash
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

## Limites assumées de la démonstration

- Les données restent sur l'appareil utilisé et ne sont pas synchronisées entre plusieurs techniciens.
- Le bouton téléphone affiche le contact mais ne lance pas d'appel depuis le Web.
- Les devis sont des documents fictifs, pas des factures comptables certifiées.

## Évolutions possibles pour un client réel

- Authentification, rôles et synchronisation Supabase
- Sauvegardes, journal d'audit et gestion multi-ateliers
- Notifications SMS/e-mail avec consentement
- Signature du client et conditions générales personnalisées

---

## English

FixFlow is a responsive Flutter repair-shop management application. It tracks phone and computer repair jobs from intake to delivery and runs immediately in an account-free demo mode.

### Features

- Business dashboard with active, ready, overdue, and collected-revenue metrics
- Repair creation, search, status filters, diagnosis, quotes, and timestamped history
- Customer directory with linked repair counts
- Inventory movements, minimum thresholds, and low-stock alerts
- Offline local persistence on Android and Web
- French PDF quote generation and printing
- Validated forms, empty/error/loading states, and demo-data reset
- Responsive Material 3 interface

### Run

```bash
flutter pub get
flutter run -d chrome
```

### Verify

```bash
flutter analyze
flutter test
flutter build web
```

For a production customer deployment, the local repository can be replaced with Supabase authentication and synchronization while keeping the domain models and UI structure.
