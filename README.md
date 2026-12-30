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

Each app is a separate Flutter project. From the repository root, enter the app you want to run first. For the Student Digital ID app, use:

```powershell
cd app1_profile_card
flutter pub get
flutter run
```

To run its tests, stay in that app directory and use:

```powershell
flutter test
```

For another app, replace `app1_profile_card` with `app2_unit_converter`, `app3_expense_tracker`, or `app4_notes_app`. Run Flutter commands from the selected app directory, where its `pubspec.yaml` is located.

### Student Digital ID screenshots

![Student Digital ID light theme](app1_profile_card/screenshots/student_profile.png)

![Student Digital ID dark theme](app1_profile_card/screenshots/student_profile_dark.png)

### Unit & CGPA Calculator screenshots

![Temperature conversion](app2_unit_converter/screenshots/unit_converter_temperature.png)

![Length conversion](app2_unit_converter/screenshots/unit_converter_length.png)

![Weight conversion](app2_unit_converter/screenshots/unit_converter_weight.png)

![CGPA calculator](app2_unit_converter/screenshots/cgpa_calculator.png)

### Expense tracker screenshots

![Budget overview](app3_expense_tracker/screenshots/budget_overview_empty.png)

![Add transaction form](app3_expense_tracker/screenshots/transaction_form.png)

![Balance and transactions](app3_expense_tracker/screenshots/budget_balance_transactions.png)

### Notes & Tasks screenshot

![Notes and tasks dashboard](app4_notes_app/screenshots/notes_tasks_dashboard.png)
