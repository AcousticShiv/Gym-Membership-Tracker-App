# Gym Member Manager - Specification

## 1. Project Overview

- **Project Name**: Gym Member Manager
- **Project Type**: Flutter Mobile App (Android)
- **Core Functionality**: A lightweight offline-first app for gym owners to manage member memberships, track expiry dates, and receive renewal reminders.

## 2. Technology Stack & Choices

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Local Storage**: Hive (lightweight, offline-first NoSQL database)
- **State Management**: Provider (simple, easy to understand for beginners)
- **Architecture**: Clean Architecture (Data → Domain → Presentation layers)
- **Navigation**: GoRouter (declarative routing)
- **Notifications**: flutter_local_notifications (for membership expiry reminders)

## 3. Feature List

### Member Management
- Add new gym members (name, phone, join date, membership plan, expiry date)
- Edit existing member details
- Delete members
- View member list with search/filter

### Membership Plans
- Support plans: Monthly, Quarterly, Half-Yearly, Yearly, Custom
- Auto-calculate expiry date based on plan
- Track membership status: Active, Expiring Soon (within 7 days), Expired, On Trial

### Trial Members
- Mark members as "On Trial"
- Trial members shown separately
- Convert trial to paid membership

### Dashboard
- Quick stats: Total members, Active, Expiring Soon, Expired, On Trial
- List members by status tabs

### Reminders
- Automatic notifications for expiring memberships (3 days before expiry)
- Configurable reminder settings

### Data Management
- All data stored locally (offline-first)
- No cloud sync required

## 4. UI/UX Design Direction

- **Visual Style**: Material Design 3, clean and minimal
- **Color Scheme**: Primary blue (#1976D2), accent orange for warnings (#FF9800)
- **Layout**: Bottom navigation with 3 tabs (Dashboard, Members, Settings)
- **Typography**: Simple, readable fonts
- **Icons**: Material icons
- **User Experience**: Fast, intuitive, minimal taps to get things done