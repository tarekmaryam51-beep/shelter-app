# Shelter 🐾

**Every Paw Deserves a Home.**

Shelter is a mobile app that helps people adopt animals, report strays and volunteer at a local shelter, and follow every request in one place.
This repository is **Phase 2** of the *Professional Training in Mobile Apps* project: the full Flutter UI of the Phase 1 design, running on **mock data only** (no APIs, no Firebase, no database).

## Features

- Splash, Login and Sign Up with form validation
- Home with quick actions (Adopt, Report a Stray, Volunteer) and featured pets
- **Shelter AI**: a chat that asks five questions about your home and lifestyle, then suggests the best matching pets with a match score and reasons. It runs inside the app with simple rules (no API), and a real AI service can replace it later behind `ShelterRepository.recommendPets`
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
│   ├── advisor/             # Matching rules used by Shelter AI
│   ├── models/              # Pet, ShelterRequest, VolunteerOpportunity, AppUser…
│   ├── mock/                # All dummy data (the only place data is written)
│   └── repositories/        # ShelterRepository interface + MockShelterRepository
├── providers/               # State (Provider): auth, pets, requests, theme, navigation, Shelter AI chat
├── screens/                 # One folder per feature / screen
└── widgets/                 # Reusable widgets (buttons, fields, cards, badges, states)
```

**Ready for a backend:** screens only talk to Providers, and Providers only talk to `ShelterRepository`.
To connect a real API later, write an `ApiShelterRepository` that implements the same interface and pass it in `main.dart`; no screen changes.

## Screenshots

| | | |
|:-:|:-:|:-:|
| <img src="screenshots/01_splash.png" width="230" alt="Splash"><br>Splash | <img src="screenshots/02_login.png" width="230" alt="Login"><br>Login | <img src="screenshots/03_signup.png" width="230" alt="Sign Up"><br>Sign Up |
| <img src="screenshots/04_home.png" width="230" alt="Home"><br>Home | <img src="screenshots/05_explore.png" width="230" alt="Explore"><br>Explore | <img src="screenshots/06_details.png" width="230" alt="Animal Details"><br>Animal Details |
| <img src="screenshots/07_adoption.png" width="230" alt="Adoption Application"><br>Adoption Application | <img src="screenshots/08_report.png" width="230" alt="Report a Stray"><br>Report a Stray | <img src="screenshots/09_confirmation.png" width="230" alt="Confirmation"><br>Confirmation |
| <img src="screenshots/10_requests.png" width="230" alt="My Requests"><br>My Requests | <img src="screenshots/11_volunteer.png" width="230" alt="Volunteer"><br>Volunteer | <img src="screenshots/11b_volunteer_form.png" width="230" alt="Volunteer Form"><br>Volunteer Form |
| <img src="screenshots/12_profile.png" width="230" alt="Profile"><br>Profile | <img src="screenshots/13_edit_profile.png" width="230" alt="Edit Profile"><br>Edit Profile | <img src="screenshots/13b_settings_dark.png" width="230" alt="Settings (Dark Mode)"><br>Settings (Dark Mode) |
| <img src="screenshots/15_home_dark.png" width="230" alt="Home (Dark Mode)"><br>Home (Dark Mode) | <img src="screenshots/18_admin.png" width="230" alt="Admin Dashboard"><br>Admin Dashboard | <img src="screenshots/19_add_animal.png" width="230" alt="Add New Animal"><br>Add New Animal |
| <img src="screenshots/20_manage_animals.png" width="230" alt="Manage Animals"><br>Manage Animals | <img src="screenshots/21_manage_requests.png" width="230" alt="Manage Requests"><br>Manage Requests | <img src="screenshots/22_manage_reports.png" width="230" alt="Manage Reports"><br>Manage Reports |
| <img src="screenshots/23_shelter_ai_chat.png" width="230" alt="Shelter AI (Chat)"><br>Shelter AI (Chat) | <img src="screenshots/24_shelter_ai_matches.png" width="230" alt="Shelter AI (Matches)"><br>Shelter AI (Matches) | <img src="screenshots/25_shelter_ai_dark.png" width="230" alt="Shelter AI (Dark Mode)"><br>Shelter AI (Dark Mode) |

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
