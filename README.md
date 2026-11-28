# blockerino: 8x8 grid, break lines!
Web and mobile Block Blast-style puzzle game. Place blocks and break lines for score.

#### In-game screenshot
<img src="./chaos-screenshot.png" width="220" title="hover text"></img>
<img src="./menu-screenshot.png" width="220" title="hover text"></img>

### Installation
1. Clone the repo
```bash
git clone https://github.com/tokaa1/blockerino.git
```
2. Install dependencies
```bash
npm install
```
3. Run the dev server
```bash
npm start
```
blockerino uses Expo - you can use Expo Go, emulators, or the web to run.

## Flutter version

A parallel Flutter implementation is available in [`flutter_app`](./flutter_app).
The Expo app remains the default root application during the migration.

After installing Flutter, run:

```bash
cd flutter_app
flutter pub get
flutter run
```

Run the Flutter board-logic tests with:

```bash
cd flutter_app
flutter test
```