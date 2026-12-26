# TAU CSC 307 Holiday Practical

**Repository name:** `tau-csc307-holiday-25-10msc136`

**Student:** Akanji Hassan Promise  
**Matric number:** 25/10MSC136  
**Department:** Computer Science  
**Flutter:** 3.50.3 (installed SDK version)

This repository contains the four Flutter applications required for the holiday practical. Open each app directory as its own Flutter project.

## Repository structure

```text
tau-csc307-holiday-25-10msc136/
├── README.md
├── app1_profile_card/
│   └── screenshots/
├── app2_unit_converter/
│   └── screenshots/
├── app3_expense_tracker/
│   └── screenshots/
└── app4_notes_app/
    └── screenshots/
```

## Applications

| App | Project | Features |
| --- | --- | --- |
| 1 | [Student Digital ID](app1_profile_card/) | Responsive profile, contact details, light and dark themes |
| 2 | [Unit & CGPA Calculator](app2_unit_converter/) | Temperature, length and weight conversion, validated GPA course list |
| 3 | [Expense Tracker](app3_expense_tracker/) | Income and expense summaries, category and type filters, dated entries, swipe delete with undo |
| 4 | [Offline Notes & Tasks](app4_notes_app/) | Create, edit, delete, search, pin and complete notes with SharedPreferences persistence |

## Screenshots

Each app has a `screenshots/` folder ready for its runtime captures. Add at least two screenshots per app and link them here before submission.

## Run and test

Use Flutter from inside an app directory.

```sh
flutter pub get
flutter run
flutter test
```

The apps keep independent package configuration and can be run separately.
