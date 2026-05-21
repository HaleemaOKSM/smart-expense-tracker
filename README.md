# 💰 Smart Expense Tracker

Application Flutter de gestion intelligente des dépenses personnelles.

## ✨ Fonctionnalités

### 🏠 Tableau de bord (Home)
- Résumé des dépenses du mois en cours
- Total du jour
- Top 3 des catégories du mois
- Liste des transactions avec glisser-pour-supprimer
- Navigation par mois

### 📊 Statistiques
- **Camembert interactif** : répartition par catégorie avec pourcentages
- **Graphique linéaire** : évolution cumulée du mois
- **Graphique en barres** : dépenses des 7 derniers jours
- **Histogramme** : comparaison par catégorie

### 🎯 Budgets
- Définir un budget mensuel par catégorie
- Barre de progression colorée (vert/orange/rouge)
- Alertes dépassement de budget
- Résumé global budget vs dépensé

### 📄 Export PDF
- Rapport complet avec en-tête et pied de page
- Tableau de répartition par catégorie
- Liste détaillée de toutes les transactions
- Sélection par mois ou toute l'année
- Partage / impression natif

### ➕ Ajout de dépenses
- Saisie intuitive du montant
- 9 catégories avec icônes colorées
- Sélecteur de date
- Notes optionnelles
- Édition et suppression

## 🚀 Installation

### Prérequis
- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / VS Code
- Android SDK ou Xcode (iOS)

### Étapes

```bash
# 1. Cloner / ouvrir le projet
cd smart_expense_tracker

# 2. Installer les dépendances
flutter pub get

# 3. Lancer sur émulateur ou appareil
flutter run

# 4. Build APK (Android)
flutter build apk --release

# 5. Build iOS
flutter build ios --release
```

## 📁 Structure du projet

```
lib/
├── main.dart                    # Point d'entrée + navigation
├── models/
│   ├── expense.dart             # Modèle Expense + ExpenseCategory
│   └── budget.dart              # Modèle Budget
├── providers/
│   └── expense_provider.dart    # State management (Provider)
├── screens/
│   ├── home_screen.dart         # Tableau de bord
│   ├── statistics_screen.dart   # Graphiques et stats
│   ├── budget_screen.dart       # Gestion des budgets
│   ├── export_screen.dart       # Export PDF + paramètres
│   └── add_expense_screen.dart  # Ajout/édition de dépense
├── services/
│   ├── database_service.dart    # SQLite (CRUD)
│   └── pdf_service.dart         # Génération PDF
├── widgets/
│   ├── expense_card.dart        # Carte de transaction
│   └── month_selector.dart      # Sélecteur de mois
└── utils/
    ├── theme.dart               # Thème sombre personnalisé
    └── formatters.dart          # Formatage dates et montants
```

## 🎨 Design

- **Thème** : Sombre (dark mode) avec accent violet (#6C63FF)
- **Police** : Poppins (Google Fonts)
- **Langage** : Français
- **Devise** : MAD (Dirham marocain) — modifiable dans `formatters.dart`

## 📦 Dépendances principales

| Package | Usage |
|---------|-------|
| `provider` | State management |
| `sqflite` | Base de données locale |
| `fl_chart` | Graphiques (pie, line, bar) |
| `pdf` + `printing` | Génération et export PDF |
| `flutter_slidable` | Swipe-to-delete |
| `google_fonts` | Police Poppins |
| `intl` | Formatage dates/nombres |
| `uuid` | Génération d'IDs uniques |

## 🔧 Personnalisation

### Changer la devise
Dans `lib/utils/formatters.dart` :
```dart
static String currency(double amount, {String symbol = 'MAD'}) {
  // Changer 'MAD' par 'EUR', 'USD', etc.
}
```

### Ajouter une catégorie
Dans `lib/models/expense.dart`, ajouter à l'enum `ExpenseCategory` et compléter les extensions `label`, `icon`, `color`.

### Changer la langue
Modifier les textes dans les fichiers screen, et changer `'fr_FR'` en `'ar'` ou autre locale dans `main.dart`.
