# Padel League MVP - iOS Application

A complete iOS application for managing individual padel leagues organized by seasons and categories, built with SwiftUI and SwiftData.

## Architecture

- **MVVM (Model-View-ViewModel)** pattern for clean separation of concerns
- **Repository** pattern for data access layer
- **SwiftData** for offline-first persistence
- **No third-party dependencies**

## Project Structure

```
Padel-MVP/
├── Models/
│   ├── Season.swift          # Season model with categories relationship
│   ├── Category.swift        # Category model with season and players relationships
│   └── Player.swift          # Player model with category relationship
├── Repositories/
│   ├── SeasonRepository.swift    # CRUD operations for seasons
│   ├── CategoryRepository.swift  # CRUD operations for categories
│   └── PlayerRepository.swift    # CRUD operations for players
├── ViewModels/
│   ├── SeasonsViewModel.swift           # Manages seasons list logic
│   ├── SeasonDetailViewModel.swift      # Manages single season logic
│   └── CategoryDetailViewModel.swift    # Manages single category logic
├── Views/
│   ├── Seasons/
│   │   ├── SeasonsListView.swift    # Main seasons list screen
│   │   ├── SeasonFormView.swift     # Create/edit season form
│   │   └── SeasonDetailView.swift   # Season detail with categories
│   ├── Categories/
│   │   ├── CategoryFormView.swift    # Create/edit category form
│   │   └── CategoryDetailView.swift  # Category detail with players
│   └── Players/
│       └── PlayerFormView.swift      # Create/edit player form
└── Padel_MVPApp.swift               # App entry point with SwiftData setup
```

## Data Models

### Season
- `id`: UUID
- `name`: String
- `startDate`: Date
- `endDate`: Date? (optional)
- `isActive`: Bool
- `categories`: [Category] (one-to-many relationship)

### Category
- `id`: UUID
- `name`: String
- `level`: String (Beginner, Intermediate, Advanced, Pro)
- `season`: Season? (many-to-one relationship)
- `players`: [Player] (one-to-many relationship)

### Player
- `id`: UUID
- `name`: String
- `email`: String
- `phoneNumber`: String? (optional)
- `ranking`: Int
- `category`: Category? (many-to-one relationship)

## Features

### Navigation Flow
1. **Seasons List** → View all seasons, create/edit/delete seasons
2. **Season Detail** → View categories for a season, create/edit/delete categories
3. **Category Detail** → View players for a category, create/edit/delete players

### Key Capabilities
- ✅ Multiple active seasons support
- ✅ Complete CRUD operations for all entities
- ✅ Automatic seed data on first launch
- ✅ SwiftData relationships with cascade delete
- ✅ Offline-only persistence (no backend)
- ✅ Clean MVVM architecture

## How to Run in Xcode

### Requirements
- macOS with Xcode 15 or later
- iOS 17.0+ deployment target
- No additional dependencies required

### Steps

1. **Open the Project**
   ```bash
   cd /Users/saulurias/Desktop/Padel-MVP
   open Padel-MVP.xcodeproj
   ```

2. **Select Target**
   - In Xcode, select "Padel-MVP" scheme
   - Choose a simulator (iPhone 15 or later recommended)

3. **Build and Run**
   - Press `⌘R` or click the Run button
   - The app will launch with seed data on first run

4. **Clean Build (if needed)**
   - Press `⌘⇧K` to clean
   - Press `⌘B` to build

### Seed Data

On first launch, the app automatically creates:
- 2 seasons (Spring 2025 - Active, Fall 2024 - Inactive)
- 3 categories in Spring 2025 (Category A, B, C)
- 5 sample players distributed across categories

To reset the database:
1. Delete the app from simulator
2. Run again to get fresh seed data

## Testing the App

### Create a New Season
1. Tap "+" in the top-right on Seasons List
2. Enter season name, start date, end date (optional), and status
3. Tap "Save"

### Add Categories to a Season
1. Tap on a season from the list
2. Tap "+" in the top-right
3. Enter category name and select level
4. Tap "Save"

### Add Players to a Category
1. Navigate to a season, then tap a category
2. Tap "+" in the top-right
3. Enter player details (name, email, phone, ranking)
4. Tap "Save"

### Delete Items
- Swipe left on any list item to delete
- Deleting a season cascades to categories and players
- Deleting a category cascades to players

## Implementation Notes

- **@Observable macro**: Used for ViewModels (Swift 5.9+)
- **@MainActor**: Ensures UI updates on main thread
- **SwiftData relationships**: Proper inverse relationships with cascade delete
- **Repository pattern**: Centralized data access with error handling
- **No force unwrapping**: Safe optional handling throughout

## Future Enhancements

- Match scheduling and results
- Player statistics and rankings
- Tournament brackets
- Push notifications
- Export data to CSV/PDF
- iCloud sync

## License

This is an MVP project for demonstration purposes.
