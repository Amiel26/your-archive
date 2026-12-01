# Your Archive mobile app (Flutter)

The customer app for Your Archive. It uses the same Supabase project, accounts and data as the website.

## What's in it

| Tab | What it does |
|---|---|
| Cameras | Catalog, camera page with specs and a booked-days calendar. "Reserve" opens that camera on the website. |
| Reservations | The logged-in customer's bookings (from `my_reservations`). |
| Account | Log in / create account, log out, links to How to Rent, FAQ, Terms, Photography Archive. |

Not in the app yet (done on the website for now): ID upload, contract, payments and receipts, extensions, cancelling.

## Code layout

```
lib/
  main.dart                 starts Supabase, bottom tabs
  config.dart               Supabase URL + publishable key, website address
  theme.dart                colours matching the website
  data/models.dart          Camera, BookedRange, Reservation, Api (all Supabase calls)
  screens/                  one file per screen
test/widget_test.dart       tests for the booked-date parsing
```

Only the publishable key goes in `config.dart`. Never put the service role key in the app.

## Run it

Flutter is installed at `C:\src\flutter`. Add `C:\src\flutter\bin` to your PATH, then from this folder:

```
flutter pub get
flutter run            # pick an Android emulator or a phone with USB debugging on
flutter test
flutter build apk      # installable Android file in build\app\outputs\flutter-apk\
```

iOS builds need a Mac with Xcode.
