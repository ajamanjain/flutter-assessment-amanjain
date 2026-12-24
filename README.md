# User Directory

A Flutter app that lists users from a public API, lets you search them by name, and shows the details of each user.

**Live demo:** https://ajamanjain.github.io/flutter-assessment-amanjain/

Built for the UNVII Flutter Developer assessment (Round 1).

## Features

- Loads users from `https://jsonplaceholder.typicode.com/users`
- Shows each user's name, email and phone number
- Search by name, with a "No users found" message
- Details screen with contact, address and company information
- Loading indicator while data is being fetched
- Error screen with a Retry button for network, server, timeout and bad response errors
- Pull to refresh
- Responsive layout: one column on phones, more on wider screens
- Light and dark theme, based on the device setting

## Run the app

Tested with Flutter 3.47 (iOS simulator) and 3.50 (web). Check your setup with `flutter doctor`.

```bash
git clone https://github.com/ajamanjain/flutter-assessment-amanjain.git
cd flutter-assessment-amanjain
flutter pub get
flutter run
```

The project has Android, iOS and web targets. No API key is needed.

## Run the tests

```bash
flutter test
```

The tests use a fake HTTP client, so they work without internet.

## Project structure

```
lib/
  main.dart       App setup, theme and provider
  models/         User, Address and Company, parsed from JSON
  services/       API call and error handling
  providers/      App state: loading status, users and search text
  screens/        User list and user details
  widgets/        Reusable UI: user card, avatar, search bar, info section, message view
test/             Widget and service tests
```

## How it works

State is managed with [`provider`](https://pub.dev/packages/provider), and requests use [`http`](https://pub.dev/packages/http).

1. `UserService` calls the API and turns the JSON into `User` objects. Any failure becomes an `ApiException` with a readable message.
2. `UserProvider` keeps the status (loading, success or error), the users and the search text. It filters the loaded list, so searching makes no extra API calls.
3. The screens listen to `UserProvider` and show the matching view.

## Deployment

The live demo is hosted on GitHub Pages from the `gh-pages` branch, which holds the output of:

```bash
flutter build web --no-web-resources-cdn --base-href /flutter-assessment-amanjain/
```
