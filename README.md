# ToDoApp

A Flutter task tracker with a live Cloud Firestore task list and a dashboard for seeing how work is distributed and what is complete.

## What it does

- Add or edit tasks with a category and priority. Search and filter by status, sort by priority, mark tasks complete, and confirm before deleting.
- Follow Firestore updates in the task list and view category and completion totals in Overview. A failed save keeps your form values so you can retry; leaving a changed draft asks before discarding.
- Exercise the Firebase Messaging and local-notification integration in a configured test project. The demo does not include a verified due-date reminder flow.

## Run locally

Use **Flutter 3.29.0** with **Dart 3.7**. For Android builds, install **JDK 17**, **SDK Platform 35**, and **NDK 28.0.12916984**. For iOS builds, use macOS with Xcode and an appropriate signing setup.

```sh
flutter pub get --enforce-lockfile
flutter test
```

The offline tests exercise draft retry, the task list and dashboard with one injected feed, task document mapping, and feature boundaries.

To run the app, configure your own disposable Firebase test project for the Android and/or iOS app, regenerate the local Firebase configuration, and provision Cloud Firestore with rules suitable for that test project. See [Firebase setup for Flutter](https://firebase.google.com/docs/flutter/setup).

```sh
flutter run
```

Use test data only. The [CI workflow](.github/workflows/flutter-tests.yml) checks the locked dependencies, Flutter analysis and offline tests, plus an Android debug build. It does not exercise iOS, install the app on a device, or contact Firestore or messaging services.

## Repository map

| Location | What to find |
| --- | --- |
| [App](lib/app/) | Firebase composition and stable task, dashboard, and settings tabs |
| [Task domain](lib/features/tasks/domain/) | Typed entries, creation drafts, queries, summaries, and repository interface |
| [Task data](lib/features/tasks/data/) | Firestore adapter and document mapping; only this layer knows the task collection schema |
| [Task presentation](lib/features/tasks/presentation/) | One task controller and the screens listening to it |
| [Tests](test/) | Offline domain, screen, and architecture checks |

## Screenshots

<details>
<summary>View three screenshots from the original demo</summary>

<img src="https://github.com/user-attachments/assets/6f5256ee-187a-47b3-812a-d9917bbdf05f" alt="Original ToDoApp demo screenshot 1" width="240" />
<img src="https://github.com/user-attachments/assets/02a2ab22-8f29-487e-a5e4-84a0fc9db583" alt="Original ToDoApp demo screenshot 2" width="240" />
<img src="https://github.com/user-attachments/assets/8ee57df5-eeb3-4afc-ac40-92c0777a4460" alt="Original ToDoApp demo screenshot 3" width="240" />

</details>
