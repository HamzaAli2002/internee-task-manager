# Internee Task Manager

A complete Flutter + Firebase task tracking app for **Internee.pk** — enabling admins to assign & review tasks, and interns to track, submit, and monitor their assignments in real time.

---

## 📱 Screenshots Overview

| Splash | Login | Signup |
|--------|-------|--------|
| Admin Dashboard | Create Task | All Tasks |
| Intern Dashboard | Task Detail | Feedback |

---

## ✨ Features

### Admin
- Login / register as Admin
- View all interns
- Create & assign tasks (title, description, deadline, priority, intern)
- Review submitted tasks → Approve or Reject with feedback
- Filter tasks by status and priority
- View per-intern progress report with completion percentage

### Intern
- Login / register as Intern
- View assigned tasks with status filters
- Mark tasks as **In Progress**
- Submit tasks with description + GitHub/live link
- View admin feedback on approved/rejected tasks
- Personal progress dashboard

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x (Dart) |
| Auth | Firebase Authentication |
| Database | Firebase Firestore (real-time streams) |
| Fonts | Google Fonts (Poppins) |
| State | `setState` + `StreamBuilder` |

---

## 📁 Project Structure

```
lib/
├── main.dart                        # App entry point + theme
├── firebase_options.dart            # Firebase config (auto-generated)
├── models/
│   ├── user_model.dart              # UserModel (uid, name, email, role)
│   └── task_model.dart              # TaskModel (all task fields)
├── services/
│   ├── auth_service.dart            # Sign up, sign in, sign out
│   └── firestore_service.dart       # All Firestore CRUD + streams
├── screens/
│   ├── splash_screen.dart           # Animated splash + auto-login
│   ├── auth/
│   │   ├── login_screen.dart        # Email/password login
│   │   └── signup_screen.dart       # Register with role selector
│   ├── admin/
│   │   ├── admin_dashboard.dart     # Stats + quick actions
│   │   ├── intern_list_screen.dart  # All interns list
│   │   ├── create_task_screen.dart  # Create & assign task form
│   │   ├── all_tasks_screen.dart    # Tasks list with filters
│   │   ├── review_task_screen.dart  # Review submission + feedback
│   │   └── progress_report_screen.dart # Per-intern progress
│   └── intern/
│       ├── intern_dashboard.dart    # Stats + active tasks
│       ├── my_tasks_screen.dart     # All assigned tasks + filter
│       ├── task_detail_screen.dart  # Task info + submit form
│       └── feedback_screen.dart     # Reviewed tasks + feedback
├── widgets/
│   ├── custom_button.dart           # Reusable button (solid/outlined)
│   ├── custom_text_field.dart       # Styled input with validation
│   ├── task_card.dart               # Task list item card
│   ├── status_chip.dart             # Status & priority badges
│   └── dashboard_card.dart          # Metric card for dashboards
└── utils/
    ├── app_colors.dart              # Color palette constants
    ├── app_constants.dart           # Strings, padding, status values
    └── validators.dart              # Form validation helpers
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- A Firebase project (free Spark plan works)
- FlutterFire CLI

### 1. Clone & Install

```bash
git clone https://github.com/your-username/internee_task_manager.git
cd internee_task_manager
flutter pub get
```

### 2. Create Firebase Project

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project** → name it `internee-task-manager`
3. Enable **Google Analytics** (optional)

### 3. Enable Firebase Services

In your Firebase project console:

#### Authentication
- Go to **Authentication → Sign-in method**
- Enable **Email/Password**

#### Firestore Database
- Go to **Firestore Database → Create database**
- Start in **test mode** (update rules before production)
- Choose a region close to your users

### 4. Configure FlutterFire

```bash
# Install FlutterFire CLI globally
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure the app (auto-generates firebase_options.dart)
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
```

This replaces the placeholder `firebase_options.dart` with your real credentials.

### 5. Deploy Firestore Rules & Indexes

```bash
# Install Firebase CLI if you haven't
npm install -g firebase-tools

firebase login
firebase init firestore   # select your project

# Copy the rules files, then deploy
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```

### 6. Run the App

```bash
flutter run
```

---

## 🔐 Firestore Data Structure

### `users` collection
```
users/{uid}
  ├── uid: string
  ├── name: string
  ├── email: string
  ├── role: "Admin" | "Intern"
  └── createdAt: timestamp
```

### `tasks` collection
```
tasks/{taskId}
  ├── taskId: string
  ├── title: string
  ├── description: string
  ├── assignedTo: string (intern uid)
  ├── assignedToName: string
  ├── assignedBy: string (admin uid)
  ├── deadline: timestamp
  ├── priority: "Low" | "Medium" | "High"
  ├── status: "Pending" | "In Progress" | "Submitted" | "Approved" | "Rejected"
  ├── submissionText: string
  ├── submissionLink: string
  ├── feedback: string
  ├── createdAt: timestamp
  └── updatedAt: timestamp
```

---

## 🎨 Color Theme

| Purpose | Color |
|---------|-------|
| Primary | `#1565C0` (Blue) |
| Success | `#2E7D32` (Green) |
| Warning | `#E65100` (Orange) |
| Error | `#C62828` (Red) |
| Background | `#F5F7FA` (Light Grey) |

---

## 🔄 App Flow

```
Launch
  └── SplashScreen
        ├── Not logged in  → LoginScreen / SignupScreen
        ├── Role: Admin    → AdminDashboard
        └── Role: Intern   → InternDashboard

Admin Flow:
  AdminDashboard → CreateTaskScreen → (task assigned to intern)
  AdminDashboard → AllTasksScreen → ReviewTaskScreen → (approve/reject)
  AdminDashboard → InternListScreen → ProgressReportScreen

Intern Flow:
  InternDashboard → MyTasksScreen → TaskDetailScreen
    └── Mark In Progress → Submit with link/description
  InternDashboard → FeedbackScreen (view approved/rejected feedback)
```

---

## 🔧 Customization Tips

- **Colors**: Edit `lib/utils/app_colors.dart`
- **App name**: Edit `AppConstants.appName` in `lib/utils/app_constants.dart`
- **Add file uploads**: Integrate `firebase_storage` in `FirestoreService` and add a file picker to `TaskDetailScreen`
- **Push notifications**: Add `firebase_messaging` for task assignment alerts
- **Dark mode**: Wrap the `ThemeData` in `main.dart` with a `darkTheme`

---

## 🐛 Troubleshooting

| Issue | Fix |
|-------|-----|
| `firebase_options.dart` errors | Run `flutterfire configure` |
| Firestore permission denied | Deploy `firestore.rules` or use test mode |
| Missing index errors | Deploy `firestore.indexes.json` or click the link in the error |
| `google_fonts` timeout | Add `--no-sound-null-safety` or check internet connection |

---

## 📄 License

MIT License — free to use for Internee.pk and educational purposes.

---

*Built with ❤️ for Internee.pk*
