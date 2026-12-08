# ToDoApp

A Material 3 task workspace built with Flutter and Cloud Firestore. Capture a
task, organize a busy list, and see what is done without leaving the workspace.
The list, editor, and overview use layouts that stay readable on phones and
larger screens, with light and dark themes.

## Demo gallery

<p align="center">
  <img src="https://github.com/user-attachments/assets/6f5256ee-187a-47b3-812a-d9917bbdf05f" alt="Original ToDoApp demo screenshot 1" width="240" />
  <img src="https://github.com/user-attachments/assets/02a2ab22-8f29-487e-a5e4-84a0fc9db583" alt="Original ToDoApp demo screenshot 2" width="240" />
  <img src="https://github.com/user-attachments/assets/8ee57df5-eeb3-4afc-ac40-92c0777a4460" alt="Original ToDoApp demo screenshot 3" width="240" />
</p>

The screenshots are from the original demo. They are retained as a record of
the project, not presented as captures of the current UI.

## What you can do

- **Capture and edit tasks.** Set a title, category, and priority. A failed save
  keeps the draft available for retry; leaving a changed draft asks before
  discarding it.
- **Find and manage work.** Search titles and categories, filter by status, sort
  by priority, mark tasks complete, and confirm before deleting.
- **See the whole list at a glance.** Overview shows category and completion
  totals from the same live task feed as the task list.

## Architecture

The design takes inspiration from the
[Flutter App Starter](https://github.com/ThanhNg224/flutter-app-starter):
feature-first code, separate presentation/domain/data responsibilities, and
tests at the boundaries. This app keeps its own Flutter version and uses
constructor injection and a small `ChangeNotifier` controller.

| Layer | Responsibility |
| --- | --- |
| [App](lib/app/) | Initializes Firebase, injects a typed `TaskRepository`, and keeps Tasks, Overview, and About in a stable tab shell. |
| [Task domain](lib/features/tasks/domain/) | Defines tasks, draft validation, queries, summaries, and the repository contract without importing Flutter or Firebase. |
| [Task data](lib/features/tasks/data/) | Implements the repository and maps the existing Firestore `tasks` documents without a schema migration. |
| [Task presentation](lib/features/tasks/presentation/) | A single task controller owns one subscription; the list and overview share its data and handle loading, empty, and retry states. |

Firestore document IDs remain the task IDs. The stored fields are still
`title`, `category`, `priority`, and `isCompleted`.

## Run locally

Use **Flutter 3.29.0** with **Dart 3.7**. For Android builds, use **JDK 17**,
**SDK Platform 35**, and **NDK 28.0.12916984**. For iOS builds, use macOS with
Xcode and an appropriate signing setup.

From the repository root:

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
```

The tests above use an injected in-memory fake for the task feed. They do not
need Firebase credentials or a running backend.

To run the app against real data, configure your own disposable Firebase test
project, regenerate the app's local configuration for the target platform, and
set Cloud Firestore rules appropriate to that test project. Follow
[Firebase setup for Flutter](https://firebase.google.com/docs/flutter/setup),
then run:

```sh
flutter run
```

## Verification and scope

The [CI workflow](.github/workflows/flutter-tests.yml) checks the locked
dependencies, runs Flutter analysis and [offline tests](test/), and assembles
an Android debug APK. The tests cover draft retry, editing and delete
confirmation, task filtering, shared overview state, and document mapping.

CI does not test iOS builds, device runtime, or connectivity to a Firebase
project. Messaging integration code is present, but notification delivery and
due-date reminders are not part of the verified task workflow.
