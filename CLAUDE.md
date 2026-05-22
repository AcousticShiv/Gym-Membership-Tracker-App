# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Gym Member Manager** - A Flutter mobile app for gym owners to manage memberships, track expiry dates, and receive renewal reminders. Offline-first with Hive local storage.

## Common Commands

```bash
# Run the app
flutter run

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release

# Generate Hive adapters after modifying models
flutter pub run build_runner build --delete-conflicting-outputs

# Lint
flutter analyze
```

## Architecture

**Clean Architecture** with three layers:

```
lib/
├── domain/entities/     # Business logic (Member entity, MemberStatus enum)
├── data/                # Data layer (Hive models, repository)
├── presentation/        # UI layer (screens, widgets, providers)
├── core/                # App-wide (constants, routes)
├── services/            # Services (notifications)
└── main.dart            # App entry point
```

**Data Flow**: Entity → MemberModel (Hive) → MemberRepository → MemberProvider (state) → Screens/Widgets

## Key Concepts

### Member Status Calculation (`lib/domain/entities/member.dart:35`)
- `onTrial`: `isOnTrial=true` and trial hasn't expired
- `expiringSoon`: Not on trial, expiry within 7 days
- `expired`: Past expiry date or trial expired
- `active`: All other paid members

### Membership Plans (`lib/core/constants.dart`)
Plans and their durations: Monthly (30), Quarterly (90), Half-Yearly (180), Yearly (365), Custom (user-defined)

### Hive Model Registration (`lib/main.dart`)
`MemberModelAdapter` must be registered before opening the Hive box. Run `build_runner` if the `.g.dart` file is missing.

## Navigation

GoRouter declarative routing (`lib/core/routes.dart`):
- `/` → HomeScreen (bottom nav container)
- `/add-member` → AddMemberScreen (create)
- `/edit-member/:id` → AddMemberScreen (edit mode)
- `/member/:id` → MemberDetailScreen

## State Management

`MemberProvider` (`lib/presentation/providers/member_provider.dart`) manages all member state:
- CRUD operations
- Search filtering
- Stats (total, active, expiringSoon, expired, onTrial counts)
- Trial-to-paid conversion
- Membership renewal