# Shelter 🐾

**Every Paw Deserves a Home.**

Shelter is a mobile app that helps people adopt animals, report strays and volunteer at a local shelter, and follow every request in one place. The shelter staff manage the animals and answer the requests from their own dashboard.

This is the final project of the course *Professional Training in Mobile Apps* (Group 6). All data is saved in a **SQLite database on the phone**, so it is still there after the app is closed.

## Features

**Customers**
- Sign up, log in and stay logged in after a restart
- Browse pets, search by name, filter by type, age, location and saved pets
- Animal details, and an adoption application that is saved with all of its answers
- Report a stray animal with a photo from the camera or gallery
- Apply for volunteer activities
- My Requests: status of every request, all of its details, a "New update" mark, and cancelling while it is pending
- Shelter AI: five questions about your home, then the best matching pets. It uses rules inside the app, not an online service
- Edit profile, favourites and dark mode

**Shelter staff**
- Dashboard with numbers counted from the database
- Add, edit and delete animals, and change their status
- Read every adoption, volunteer and stray request and change its status
- Approving an adoption marks the pet as adopted and rejects the other applications for it

## How to run

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer and an Android emulator or phone.

```bash
git clone https://github.com/tarekmaryam51-beep/shelter-app.git
cd shelter-app
flutter pub get
flutter run
```

The app is made for Android (and iOS). It does not run in a browser, because SQLite is not available there.

- **Customer:** create an account from *Sign Up*.
- **Staff:** a new installation contains one staff account, `admin@shelter.com`. Its password is in the project report. The repository contains only a salted hash of it.

```bash
flutter analyze              # static checks
flutter test                 # unit and widget tests on a real SQLite database
flutter build apk --release  # installable file
```



## Packages

| Package | Used for |
|---|---|
| [provider](https://pub.dev/packages/provider) | State management |
| [sqflite](https://pub.dev/packages/sqflite) | SQLite database |
| [path](https://pub.dev/packages/path), [path_provider](https://pub.dev/packages/path_provider) | Where the database and photos are saved |
| [image_picker](https://pub.dev/packages/image_picker) | Camera and gallery |
| [crypto](https://pub.dev/packages/crypto) | Password hashing (PBKDF2 with SHA-256) |
| [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) | SQLite in the tests |

## Architecture

```
Screens and widgets  →  Providers  →  ShelterRepository  →  SQLite
      (UI)               (logic)       (interface + local version)   (data)
```

```
lib/
├── main.dart              # Opens the database and starts the app
├── app_providers.dart     # Creates every provider
├── app.dart               # MaterialApp: themes and routes
├── core/                  # Theme, routes, validators, password hashing, errors
├── data/
│   ├── database/          # Tables and the first rows
│   ├── models/            # Pet, ShelterRequest, AppUser…
│   ├── repositories/      # ShelterRepository and LocalShelterRepository
│   ├── services/          # PhotoService
│   └── advisor/           # Rules of Shelter AI
├── providers/             # Auth, pets, requests, settings, navigation, chat
├── screens/               # One folder per feature
└── widgets/               # Reusable widgets
```

Database tables: `users`, `pets`, `favorites`, `opportunities`, `requests`, `settings`.

## Screenshots

| | | | |
|:-:|:-:|:-:|:-:|
| <img src="screenshots/01_splash.png" width="190" alt="Splash"><br>Splash | <img src="screenshots/02_login.png" width="190" alt="Login"><br>Login | <img src="screenshots/03_signup.png" width="190" alt="Sign Up"><br>Sign Up | <img src="screenshots/04_home.png" width="190" alt="Home"><br>Home |
| <img src="screenshots/05_explore.png" width="190" alt="Explore"><br>Explore | <img src="screenshots/06_details.png" width="190" alt="Animal Details"><br>Animal Details | <img src="screenshots/07_adoption.png" width="190" alt="Adoption Application"><br>Adoption Application | <img src="screenshots/08_confirmation.png" width="190" alt="Confirmation"><br>Confirmation |
| <img src="screenshots/09_report_source.png" width="190" alt="Report: add a photo"><br>Report: add a photo | <img src="screenshots/10_report.png" width="190" alt="Report a Stray"><br>Report a Stray | <img src="screenshots/11_volunteer.png" width="190" alt="Volunteer"><br>Volunteer | <img src="screenshots/12_volunteer_form.png" width="190" alt="Volunteer Form"><br>Volunteer Form |
| <img src="screenshots/13_requests.png" width="190" alt="My Requests"><br>My Requests | <img src="screenshots/14_request_details.png" width="190" alt="Request details"><br>Request details | <img src="screenshots/15_profile.png" width="190" alt="Profile"><br>Profile | <img src="screenshots/16_edit_profile.png" width="190" alt="Edit Profile"><br>Edit Profile |
| <img src="screenshots/17_settings.png" width="190" alt="Settings"><br>Settings | <img src="screenshots/18_ai_result.png" width="190" alt="Shelter AI"><br>Shelter AI | <img src="screenshots/19_admin.png" width="190" alt="Admin Dashboard"><br>Admin Dashboard | <img src="screenshots/20_manage_animals.png" width="190" alt="Manage Animals"><br>Manage Animals |
| <img src="screenshots/21_edit_animal.png" width="190" alt="Edit Animal"><br>Edit Animal | <img src="screenshots/22_manage_requests.png" width="190" alt="Manage Requests"><br>Manage Requests | <img src="screenshots/23_review.png" width="190" alt="Review a request"><br>Review a request | <img src="screenshots/24_manage_reports.png" width="190" alt="Manage Reports"><br>Manage Reports |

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
