# Shelter 🐾

**Every Paw Deserves a Home.**

Shelter is a mobile app that helps people adopt animals, report strays and volunteer at a local shelter, and follow every request in one place.
This repository is **Phase 2** of the *Professional Training in Mobile Apps* project: the full Flutter UI of the Phase 1 design, running on **mock data only** (no APIs, no Firebase, no database).

## Features

- Splash, Login and Sign Up with form validation
- Home with quick actions (Adopt, Report a Stray, Volunteer) and featured pets
- Explore: search, filter by type / age / location, pet grid, favourites
- Animal Details with a Hero image transition and **Apply for Adoption**
- Adoption Application, Report a Stray and Volunteer Form with validation
- Confirmation screen, then **My Requests** (Adoption / Rescue / Volunteer tabs with status badges)
- Profile, Edit Profile and Settings with **dark mode**
- Admin (log in with any email containing `admin`): Shelter Dashboard, Manage Animals (availability), Add New Animal, Manage Requests and Manage Reports (change a status and the customer sees it in My Requests)
- Loading, empty and error states; custom page transitions; custom app icon

## How to run

```bash
flutter pub get
flutter run
```

Built and tested with Flutter 3.47 (Android and web). Test accounts: any valid email with a 6+ character password.
Use `admin@shelter.com` to open the admin dashboard.

```bash
flutter analyze   # static checks
flutter test      # widget + unit tests, including a small-screen overflow check
```

## Project structure

```
lib/
├── main.dart                # Creates the repository and Providers, runs the app
├── app.dart                 # MaterialApp: themes, routes
├── core/
│   ├── constants/           # Asset paths and shared strings
│   ├── routes/              # Named routes + custom page transition
│   ├── theme/               # Colours, spacing, light & dark ThemeData (Poppins)
│   └── utils/               # Form validators
├── data/
│   ├── models/              # Pet, ShelterRequest, VolunteerOpportunity, AppUser…
│   ├── mock/                # All dummy data (the only place data is written)
│   └── repositories/        # ShelterRepository interface + MockShelterRepository
├── providers/               # State (Provider): auth, pets, requests, theme, navigation
├── screens/                 # One folder per feature / screen
└── widgets/                 # Reusable widgets (buttons, fields, cards, badges, states)
```

**Ready for a backend:** screens only talk to Providers, and Providers only talk to `ShelterRepository`.
To connect a real API later, write an `ApiShelterRepository` that implements the same interface and pass it in `main.dart`; no screen changes.

## Screenshots

See the `screenshots/` folder.

## Team

| Name |
|------|
| Manar Mohammed |
| Rola Atef |
| Aya Mossa |
| Tasneem Ramadan |
| Anas Ashraf Abdelaziz |
| Maryam Tarek |
| Mawada Montaser |
| Youssef Reda Abd Elshafi |
| Hassan Mahmoud Hassan |
