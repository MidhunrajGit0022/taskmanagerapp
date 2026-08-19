#  Task Manager

A modern Flutter Task Manager application built with **Firebase Cloud Firestore** and **SQLite** local storage, featuring an offline-first architecture with automatic cloud synchronization.


# Features

### Task Management
- **Create** tasks with title, description, priority, and due date
- **Edit** existing tasks with pre-populated form fields
- **Delete** tasks via swipe-to-delete or detail screen actions
- **Toggle completion** status with animated checkboxes
- **View details** in a dedicated detail screen with full task information

### Offline-First Architecture
- All data reads come from **SQLite** for instant UI rendering
- Writes go to SQLite first, then sync to Firestore when online
- Tasks **persist across app restarts** even without internet
- **Automatic synchronization** when connectivity is restored
- Unsynced tasks are visually indicated with a cloud-off icon

### Search & Filter
-  **Search** tasks by title (local, instant results)
-  **Filter** by: All · Completed · Pending
-  **Sort** by: Due Date · Priority
- All filtering happens locally — no unnecessary Firestore requests

### UI / UX
-  Dark GitHub-inspired theme with Poppins typography
-  Priority color-coded task cards (High · Medium · Low)
-  Animated sync indicator (Online / Offline / Syncing)
-  Overdue task highlighting with red accent
-  Shimmer loading skeletons
-  Contextual empty states per filter mode
-  Form validation with error messages
-  Swipe-to-delete with confirmation dialog
-  Pull-to-refresh

---

##  Architecture

```
lib/
├── main.dart                          # App entry point & theme
├── firebase_options.dart              # Firebase configuration
│
├── core/
│   ├── constant/
│   │   └── constants.dart             # Colors, spacing, radius constants
│   ├── global/
│   │   └── global.dart                # Utility functions (logging, text styles)
│   ├── local/
│   │   └── taskdb.dart                # SQLite database helper (CRUD + sync)
│   ├── routes/
│   │   └── pages.dart                 # GetX route definitions
│   ├── services/
│   │   └── connectivity_service.dart  # Network connectivity monitoring
│   └── utils/
│       └── textfield_decoration.dart  # Reusable input decorations
│
└── module/
    ├── model/
    │   └── task_model.dart            # Task data model
    ├── controller/
    │   └── task_controller.dart        # Business logic & state management
    └── view/
        ├── tasklist_screen.dart        # Main task list with search/filter
        ├── addtask.dart               # Create new task form
        ├── updatetask.dart            # Edit existing task form
        ├── task_detail_screen.dart     # Task detail view
        └── widgets/
            ├── task_card.dart         # Reusable task list card
            ├── empty_state.dart       # Empty & error state widgets
            └── sync_indicator.dart    # Animated sync status indicator
```

### Data Flow

```
┌─────────────┐     ┌──────────────┐     ┌───────────────┐
│   UI Layer  │────▶│  Controller  │────▶│    SQLite DB   │
│  (Screens)  │◀────│   (GetX)     │◀────│  (Source of    │
│             │     │              │     │   Truth)       │
└─────────────┘     └──────┬───────┘     └───────────────┘
                           │                     ▲
                           │  sync when online   │
                           ▼                     │
                    ┌──────────────┐              │
                    │   Firebase   │──────────────┘
                    │  Firestore   │  pull remote changes
                    └──────────────┘
```

---

##  Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.12+ |
| State Management | [GetX](https://pub.dev/packages/get) |
| Remote Database | [Cloud Firestore](https://pub.dev/packages/cloud_firestore) |
| Local Database | [sqflite](https://pub.dev/packages/sqflite) |
| Connectivity | [connectivity_plus](https://pub.dev/packages/connectivity_plus) |
| Date Formatting | [intl](https://pub.dev/packages/intl) |
| Typography | [Google Fonts](https://pub.dev/packages/google_fonts) (Poppins) |

---

##  Getting Started

### Prerequisites

- Flutter SDK `>=3.12.1`
- Dart SDK `>=3.12.1`
- Firebase project configured (Android/iOS/Web)
- Android Studio / VS Code with Flutter extension

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/taskmanager.git
   cd taskmanager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   This project uses Firebase Cloud Firestore. The Firebase configuration is already included via `firebase_options.dart`. If you need to reconfigure for your own Firebase project:

   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli

   # Configure Firebase
   flutterfire configure
   ```

4. **Run the app**
   ```bash
   # Android
   flutter run

   # Windows
   flutter run -d windows

   # Web
   flutter run -d chrome
   ```

---

##  Screens

| Screen | Route | Description |
|--------|-------|-------------|
| **Task List** | `/` | Main screen with search, filter, sort, and task cards |
| **Add Task** | `/add` | Form to create a new task with validation |
| **Edit Task** | `/edit` | Pre-populated form to edit an existing task |
| **Task Details** | `/details` | Full task view with status badges and actions |

---

##  Task Model

Each task contains the following fields:

| Field | Type | Description |
|-------|------|-------------|
| `id` | `String` | Local SQLite auto-increment ID |
| `firebaseId` | `String?` | Firestore document ID (null if not yet synced) |
| `title` | `String` | Task title (required, max 100 chars) |
| `description` | `String` | Task description (optional) |
| `priority` | `String` | Priority level: `Low`, `Medium`, `High` |
| `dueDate` | `DateTime?` | Optional due date |
| `isCompleted` | `bool` | Completion status |
| `createdDate` | `DateTime` | Timestamp when task was created |
| `isSynced` | `bool` | Whether the task is synced with Firestore |
| `syncAction` | `String?` | Pending sync action: `create`, `update`, `delete` |

---
##  Sync Strategy

1. **On app launch**: Load tasks from SQLite (instant) → background sync with Firestore
2. **On task create/edit/delete**: Write to SQLite immediately → attempt Firestore push if online
3. **On connectivity restored**: Push all unsynced local changes → pull latest from Firestore
4. **Conflict resolution**: Local unsynced changes take priority; synced tasks are overwritten by remote

---

##  Verification

```bash
# Run static analysis
flutter analyze

# Build for Android
flutter build apk

# Build for iOS
flutter build ios
```

---


