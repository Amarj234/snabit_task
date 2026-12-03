# snabit_task

Flutter implementation of the SDE task: login → questionnaire → break timer →
break-ended state.

## What is implemented

- **Login** with email/password validation, loading/error states and a persisted
  session, with sign out available from the break screen.
- **Skills questionnaire** with task checkboxes, phone and Maps choices, a
  conditional phone-access question, date of birth, validation and **debounced
  auto-save** of partial answers.
- **Break screen** stores its start time and duration locally. The countdown
  stays correct after backgrounding or relaunching the app. Resetting or
  completing a timer leaves it stopped at 20 minutes until Start is pressed.
- **End break early** with a required reason; the update is saved locally and
  the UI switches to the ended state.
- **Break ended widget** for completed or ended-early breaks.
- **Flow restoration**: on relaunch the app reads the local session and
  questionnaire state and resumes on the correct screen (e.g. closes on the
  questionnaire → reopens on the questionnaire).
- **Error handling** for validation and local database failures.

## Architecture

```
lib/
├── app.dart                 # app shell + router-driven navigation
├── main.dart                # composition root entry point
├── core/                    # errors, Result<T>, formatting helpers
├── data/
│   ├── datasources/
│   │   └── local/           # sqflite database + table data sources
│   ├── models/              # JSON/DB serializable models
│   └── repositories/        # local repository implementations
├── di/injection.dart        # get_it dependency injection
├── domain/
│   ├── entities/            # User, Questionnaire, BreakSession
│   ├── repositories/        # repository contracts
│   └── usecases/            # single-responsibility use cases
└── presentation/
    ├── app/                 # AppBloc (session + flow restoration)
    ├── login/               # LoginBloc + LoginPage
    ├── questionnaire/       # QuestionnaireBloc + QuestionnairePage
    ├── break_session/       # BreakBloc + BreakPage + BreakEndedWidget
    ├── routes/              # go_router routes
    ├── splash/
    └── theme/
```

Dependencies flow one way: `presentation → domain ← data`. All concrete
implementations are registered in `lib/di/injection.dart`.

## Run

```bash
flutter pub get
flutter run
```

Login, questionnaire answers and the break timer are stored in the local
sqflite database. Login creates a local profile; no server is required.

## Tests

Run the Flutter test suite with:

```bash
flutter test
```

The tests cover questionnaire validation, local persistence behavior, app-flow
restoration, and break timer reset/start/expiry behavior.

## UI reference

The login, Skills questionnaire, break timer and completion state follow the
screens in the provided Figma reference. Shared design tokens live in
`lib/presentation/theme/app_theme.dart`.
