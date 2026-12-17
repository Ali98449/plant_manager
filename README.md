# My Plants

A small Flutter app to keep track of home plants and how often each one needs water. You can add, view, edit and delete plants, mark them as indoor or outdoor, sort them by name or watering days, and switch to dark mode.

## Data option: A (REST API)

The app uses the `http` package with a small server of our own (`server/server.dart`). The server saves plants in `server/plants.json`, so data stays after a restart.

| Operation | Request |
|---|---|
| Create | `POST /plants` |
| Read all | `GET /plants` |
| Read one | `GET /plants/{id}` |
| Update | `PUT /plants/{id}` |
| Delete | `DELETE /plants/{id}` |

## How to run

First time only, inside the project folder:

```bash
flutter create .        # adds the platform folders
flutter pub get
```

Start the server in one terminal and keep it open:

```bash
dart run server/server.dart
```

Run the app in a second terminal:

```bash
flutter run
```

- Chrome, Windows and the Android emulator work with the default address.
- On a real phone (same Wi-Fi), pass the computer's IP:
  `flutter run --dart-define=API_URL=http://192.168.1.10:8080`

## How to run the tests

```bash
flutter test
```

The tests do not need the server.

## Project structure

```
lib/
  models/     Plant (fromJson, toJson)
  services/   PlantRepository (all HTTP requests)
  state/      PlantStore, SettingsStore (ChangeNotifier)
  screens/    list, detail, form, settings, drawer
server/       REST server
test/         tests
```

## Saved settings

Dark mode and sort order are saved with `shared_preferences`.

## Screenshots

| List | Form | Detail |
|---|---|---|
| ![List](screenshots/list.png) | ![Form](screenshots/form.png) | ![Detail](screenshots/detail.png) |

| Loading or error | Empty |
|---|---|
| ![Error](screenshots/error.png) | ![Empty](screenshots/empty.png) |

## Reflection

**Hardest part:** Setting up the development environment. I did not have Flutter installed locally, so I ran the project in GitHub Codespaces. I had to start the REST server and the Flutter web app together, and make the server port public so the app could reach it. Keeping the plant list, detail and form screens consistent after each create, update or delete was also challenging. I solved it with one shared `PlantStore` (ChangeNotifier) that updates its list only after the server confirms the operation.

**What I would improve:** watering reminders, plant photos and offline caching.
