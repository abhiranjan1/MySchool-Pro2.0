# EduConnect Architecture

## Layers

```
┌─────────────────────────────────────────┐
│ Presentation (Riverpod + Screens)       │
├─────────────────────────────────────────┤
│ Domain (Entities, UseCases, Contracts)  │
├─────────────────────────────────────────┤
│ Data (Models, Datasources, Repos Impl)  │
├─────────────────────────────────────────┤
│ Firebase / Hive / Mock                  │
└─────────────────────────────────────────┘
```

## Auth flow

1. Splash → `checkSession()`
2. Unauthenticated → Login (email / OTP / demo role chip)
3. Authenticated → `homeRouteForRole(role)` via GoRouter redirect
4. Role shells guard nested routes

## Adding a new module

1. Entity in `domain/entities`
2. Repository contract in `domain/repositories`
3. Model + repository impl in `data/`
4. Provider in `presentation/providers`
5. Screen + route in `core/router/app_router.dart`
6. Firestore rules entry in `firebase/firestore.rules`
