# Offline-First Task Manager

A Flutter-based Offline-First Task Manager application built as a take-home assignment. The application allows users to create, manage, update, and organize tasks with full offline support using Hive local storage.

---

## Features

### Task Management

* Create Task
* Edit Task
* Delete Task
* Mark Task as Completed

### Task Details

Each task contains:

* Title (Required)
* Description (Optional)
* Due Date (Optional)
* Priority (Low / Medium / High)
* Completion Status

### Filtering

Users can filter tasks by:

* All Tasks
* Completed Tasks
* Pending Tasks

### Offline Support

* Hive Local Database
* Fully Offline Functionality
* Data Persists Between App Launches

### Additional Features

* Swipe to Delete
* Undo Delete using SnackBar
* Empty State UI
* Loading State Handling
* Error State Handling
* Smooth Task List Animations
* Material 3 Design

---

## Architecture

The project follows **Clean Architecture** principles to maintain separation of concerns and improve maintainability.

```text
Presentation Layer
       ↓
Domain Layer
       ↓
Data Layer
```

### Presentation Layer

Responsible for:

* UI Screens
* Reusable Widgets
* State Management (Cubit)

### Domain Layer

Responsible for:

* Business Logic
* Entities
* Repository Contracts
* Use Cases

### Data Layer

Responsible for:

* Hive Local Storage
* Data Sources
* Repository Implementations

---

## State Management

The application uses **Flutter Bloc (Cubit)**.

Benefits:

* Predictable state updates
* Clear separation between UI and business logic
* Scalable project structure
* Reduced boilerplate

---

## Local Storage

Hive is used as the local database.

Reasons for choosing Hive:

* Lightweight
* Fast
* Flutter Friendly
* Excellent for Offline-First Applications
* No Backend Required

---

## Project Structure

```text
lib/
│
├── core
│   └── theme
│
├── features
│   └── task
│       ├── data
│       │   ├── datasources
│       │   ├── models
│       │   └── repositories
│       │
│       ├── domain
│       │   ├── entities
│       │   ├── repositories
│       │   └── usecases
│       │
│       └── presentation
│           ├── cubit
│           ├── pages
│           └── widgets
│
└── main.dart
```

---

## Screens

### Task List Screen

* View all tasks
* Filter tasks
* Mark tasks complete
* Delete tasks
* Undo deletion
* Visual priority indicators

### Add / Edit Task Screen

* Create new task
* Edit existing task
* Form validation
* Due date selection
* Priority selection

---

## Getting Started

### Install Dependencies

```bash
flutter pub get
```

### Generate Hive Files

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Run Application

```bash
flutter run
```

### Analyze Code

```bash
flutter analyze
```

---

## Design Decisions

### Why Clean Architecture?

Clean Architecture helps:

* Separate concerns
* Improve maintainability
* Improve scalability
* Make future enhancements easier

### Why Cubit?

Cubit was chosen because:

* Simpler than Bloc
* Less boilerplate
* Easy state management
* Suitable for small-to-medium sized applications

### Why Hive?

Hive was selected because:

* Fast local storage
* Offline-first support
* Easy integration with Flutter
* No complex database setup required

---

## Assignment Requirements Covered

### Functional Requirements

* Create Task
* Edit Task
* Delete Task
* Mark Task Complete

### Offline Support

* Local Storage using Hive
* Persistent Data

### UI / UX

* Task List Screen
* Add/Edit Task Screen
* Task Filtering
* Priority Indicators
* Empty State
* Form Validation

### Architecture & Code Quality

* Dart Null Safety
* Clean Architecture
* Cubit State Management
* Separation of Concerns
* Meaningful Naming Conventions
* Flutter Lint Rules
* Consistent Formatting

### Bonus Feature Implemented

* Swipe to Delete with Undo (SnackBar)

---

## Future Improvements

Possible future enhancements:

* Search Tasks
* Sort Tasks
* Dark Mode
* Local Notifications
* Cloud Synchronization
* Unit Testing
* Widget Testing

---
## Screenshots

### Task List Screen

![Task List](assets/screenshots/task_list.jpeg)

### Add Task Screen

![Add Task](assets/screenshots/add_task.jpeg)

### Completed Task Screen

![Completed Task](assets/screenshots/completed_task.jpeg)

## Author

**Saurabh Kumar**

Flutter Developer
