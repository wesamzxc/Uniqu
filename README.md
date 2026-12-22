<p align="center">
  <img src="assets/images/app_icon.png" width="84" alt="Uniqu">
</p>

<h1 align="center">Uniqu · سوق الطلاب</h1>

<p align="center">
  An Arabic marketplace for Umm Al-Qura University students<br>
  <a href="#run-on-android">Run on Android</a> · <a href="#inside-the-project">Explore the code</a> · <a href="https://www.figma.com/proto/4CpNns2Qde0ex1SInPJKzG/Uniqu---App-Design?page-id=0%3A1&amp;node-id=480-279&amp;starting-point-node-id=480%3A279">Figma prototype</a>
</p>

<p align="center">
  <img src="docs/images/login.png" width="29%" alt="Sign in with a university email">
  &nbsp;
  <img src="docs/images/market.png" width="29%" alt="Browse student listings by branch and category">
  &nbsp;
  <img src="docs/images/gallery.png" width="29%" alt="Inspect a calculator listing in dark mode">
</p>

<p align="center"><sub>Sign in · Student market · Listing details &nbsp; / &nbsp; Flutter screens with sample data</sub></p>

## From one semester to the next

A student finishes a lab course with an Arduino kit they no longer need. They post photos, set a price in riyals and choose a pickup point. Another student searches for Arduino, checks the photos and copies the seller’s number to arrange a handover on campus.

- **Access** requires a verified `@uqu.edu.sa` email address.
- **Buyers** can filter by branch and category, search titles and zoom in on photos. The two students arrange payment and pickup directly.
- **Sellers** can attach up to four photos and manage their ads from **إعلاناتي**. Once an item sells, the seller removes the listing.

## Run on Android

Use a Flutter SDK that supports the [Dart constraint in pubspec.yaml](pubspec.yaml), the Android SDK and a connected phone or running emulator.

```sh
git clone https://github.com/wesamzxc/Uniqu.git
cd Uniqu
flutter pub get
flutter run
```

The included [Firebase configuration](lib/firebase_options.dart) connects to the team project. For an independent deployment, configure your own Android app with FlutterFire, enable email/password sign-in, Firestore and Storage, then deploy the [Firestore rules](firestore.rules), [indexes](firestore.indexes.json) and [Storage rules](storage.rules) to that project.

## Inside the project

| Start here | What you’ll find |
| --- | --- |
| [main.dart](lib/main.dart) · [core](lib/core) | Startup, account routing, light and dark themes |
| [screens](lib/screens) · [widgets](lib/widgets) | Arabic screens, shared form controls, gallery and feedback |
| [models](lib/models) | Listing data and input validation |
| [data](lib/data) | The marketplace interface and its Firebase implementation |

## Check a change

```sh
flutter analyze
flutter test
```

The [test backend](test/support/test_backend.dart) lets the widget tests publish, edit and remove sample listings without writing to the team database.

## Team

| Student | University ID |
| --- | --- |
| Abdulwahid Ammar Ghaleb | 446017073 |
| Tamim Masoud W Alqurash | 446001818 |
| Abdulrahman Jehad Zoabi | 446017088 |
| WESAM HAMED ALORABI | 446004798 |
