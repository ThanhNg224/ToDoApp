# ToDoApp

A Flutter task tracker with a live Cloud Firestore task list and a dashboard for seeing how work is distributed and what is complete.

## What it does

- Add tasks with a category and priority, search the list, sort by priority, mark tasks complete, and remove entries.
- Follow Firestore updates in the task list and view category and completion breakdowns in the dashboard.
- Exercise the Firebase Messaging and local-notification integration in a configured test project. The demo does not include a verified due-date reminder flow.

## Run locally

Use **Flutter 3.29.0** with **Dart 3.7**. For Android builds, install **JDK 17**, **SDK Platform 35**, and **NDK 28.0.12916984**. For iOS builds, use macOS with Xcode and an appropriate signing setup.

```sh
flutter pub get --enforce-lockfile
flutter test
```

The tests cover task decoding, including missing or mismatched Firestore values, without contacting Firebase.

To run the app, configure your own disposable Firebase test project for the Android and/or iOS app, regenerate the local Firebase configuration, and provision Cloud Firestore with rules suitable for that test project. See [Firebase setup for Flutter](https://firebase.google.com/docs/flutter/setup).

```sh
flutter run
```

Use test data only. Android/iOS build and live Firestore or push delivery are separate checks from the [Flutter test workflow](.github/workflows/flutter-tests.yml).

## Repository map

| Location | What to find |
| --- | --- |
| [Pages](lib/pages/) | Task list, dashboard, settings, and tab navigation |
| [Task model](lib/models/task.dart) | Mapping between task fields and Firestore data |
| [Firebase/API layer](lib/api/) and [services](lib/services/) | Cloud data access and notification setup |
| [Tests](test/) | Firebase-independent task model coverage |

## Screenshots

<details>
<summary>View three screenshots from the original demo</summary>

<img src="https://github.com/user-attachments/assets/6f5256ee-187a-47b3-812a-d9917bbdf05f" alt="Original ToDoApp demo screenshot 1" width="240" />
<img src="https://github.com/user-attachments/assets/02a2ab22-8f29-487e-a5e4-84a0fc9db583" alt="Original ToDoApp demo screenshot 2" width="240" />
<img src="https://github.com/user-attachments/assets/8ee57df5-eeb3-4afc-ac40-92c0777a4460" alt="Original ToDoApp demo screenshot 3" width="240" />

</details>
