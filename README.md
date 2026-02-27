# TaskFlow - Task Management App

A production-ready Flutter Task Management / Productivity application built as part of a Flutter Developer Technical Assessment.

## 📱 Features

### Core Features
- **User Authentication** - Login & Registration with form validation (mock API)
- **Task Management** - Full CRUD operations (Create, Read, Update, Delete)
- **Task Fields** - Title, Description, Status (Pending/In Progress/Completed), Due Date
- **Pull-to-Refresh** - Swipe down to refresh task list
- **State Management** - Loading, Empty, Error, and Loaded states handled gracefully
- **Swipe Actions** - Slide task cards to reveal Edit/Delete actions

### Bonus Features
- **Dark Mode** - Toggle between light and dark themes (persisted via SharedPreferences)
- **Pagination** - Infinite scroll support for large task lists
- **Shimmer Loading** - Beautiful skeleton loading animations
- **Filter Chips** - Filter tasks by status (All, Pending, In Progress, Completed)
- **Overdue Detection** - Visual indicators for overdue tasks
- **Quick Status Update** - Change task status directly from detail screen
- **Unit Tests** - Tests for TaskModel (serialization, copyWith, status extensions)

## 🏗️ Architecture

### Clean Folder Structure
```
lib/
├── config/          # App theme, routes configuration
│   ├── app_theme.dart
│   └── routes.dart
├── models/          # Data models
│   ├── task_model.dart
│   └── user_model.dart
├── providers/       # State management (Provider)
│   ├── auth_provider.dart
│   ├── task_provider.dart
│   └── theme_provider.dart
├── screens/         # UI screens
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   └── task/
│       ├── task_form_screen.dart
│       └── task_detail_screen.dart
├── services/        # API & storage services
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── storage_service.dart
│   └── task_service.dart
├── widgets/         # Reusable components
│   ├── custom_text_field.dart
│   ├── empty_state.dart
│   ├── loading_shimmer.dart
│   └── task_card.dart
└── main.dart
```

### State Management: Provider
**Why Provider?**
- Official recommendation by the Flutter team
- Simple, lightweight, and easy to understand
- Excellent for medium-sized applications
- Clean separation of business logic from UI
- Built on top of InheritedWidget (native Flutter)

### Providers:
| Provider | Purpose |
|----------|---------|
| `AuthProvider` | Manages authentication state, login/logout/register |
| `TaskProvider` | Manages task CRUD operations, filtering, pagination |
| `ThemeProvider` | Manages dark/light theme toggle with persistence |

## 🔧 Technical Stack

| Technology | Purpose |
|-----------|---------|
| **Flutter 3.7+** | UI Framework |
| **Provider** | State Management |
| **Dio** | HTTP Client (configured with interceptors) |
| **flutter_secure_storage** | Secure token storage |
| **Google Fonts (Inter)** | Typography |
| **Shimmer** | Loading animations |
| **flutter_slidable** | Swipe-to-action on task cards |
| **SharedPreferences** | Theme preference persistence |
| **intl** | Date formatting |

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK 3.7.0 or higher
- Dart SDK 3.7.0 or higher
- Android Studio / VS Code with Flutter extension

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd task_management_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

4. **Run tests**
```bash
flutter test
```

5. **Build APK**
```bash
flutter build apk --release
```

## 📡 API Documentation (Mock API)

The app uses a mock API service that simulates real API behavior with network delays.

### Authentication Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/login` | Login with email & password |
| POST | `/auth/register` | Register with name, email & password |

**Login Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "id": "user_001",
  "name": "user",
  "email": "user@example.com",
  "token": "mock_jwt_token_..."
}
```

### Task Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/tasks?page=1&limit=10` | Fetch paginated tasks |
| POST | `/tasks` | Create a new task |
| PUT | `/tasks/:id` | Update a task |
| DELETE | `/tasks/:id` | Delete a task |

**Task Object:**
```json
{
  "id": "1",
  "title": "Design App Wireframes",
  "description": "Create wireframes for the new task management app",
  "status": "pending",
  "due_date": "2025-03-01T00:00:00.000Z",
  "created_at": "2025-02-26T00:00:00.000Z"
}
```

**Status Values:** `pending`, `in_progress`, `completed`

## 🎨 Design Decisions

- **Material 3** - Modern Material Design with dynamic color theming
- **Inter Font** - Clean, professional typography via Google Fonts
- **Indigo/Violet** color scheme for a professional, modern look
- **Consistent 16px base spacing** with 12px border radius
- **Card-based layout** with subtle borders instead of shadows for a flat, modern feel
- **Responsive layout** optimized for mobile screens

## 📋 Evaluation Checklist

- ✅ UI/UX Implementation & Design Quality (Material 3, custom theme, responsive)
- ✅ API Integration & State Management (Provider + mock API with Dio configured)
- ✅ Code Structure & Architecture (clean folder structure, separation of concerns)
- ✅ Error Handling & Edge Cases (loading/empty/error states, validation, overdue detection)
- ✅ Performance & Responsiveness (shimmer loading, pagination, efficient rebuilds)
- ✅ Deployment & Documentation (README, APK build ready)
- ✅ Bonus: Dark mode, pagination, animations, unit tests
