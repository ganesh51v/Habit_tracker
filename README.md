# Habit Tracker

Habit Tracker is a complete offline-first Flutter mobile app that helps users
create and maintain daily habits.

## Features

- Add, edit, and delete habits (CRUD)
- Mark habits completed for the current day
- Track completed dates locally
- Habit streak counter (consecutive days)
- Progress indicators (daily and weekly)
- Calendar-based history view
- Category support and filtering (category + completion status)
- Light and dark Material themes
- Works fully offline with local storage (Hive)

## Project Structure

```text
lib/
	models/
		habit.dart
	providers/
		habit_provider.dart
	screens/
		home_screen.dart
		add_edit_habit_screen.dart
		history_screen.dart
	services/
		hive_service.dart
	main.dart
```

## Dependencies

Main dependencies used in this project:

- `provider` for state management
- `hive` and `hive_flutter` for offline local database
- `table_calendar` for calendar history view
- `uuid` for unique habit IDs
- `intl` for date formatting

## Run the App (Step by Step)

1. Make sure Flutter is installed and configured:
	 - `flutter doctor`
2. Open the project folder:
	 - `cd habit_tracker`
3. Install dependencies:
	 - `flutter pub get`
4. Run on a connected device or emulator:
	 - `flutter run`

## Useful Commands

- Static analysis: `flutter analyze`
- Run tests: `flutter test`

## Notes

- All data is stored locally using Hive and persists after app restarts.
- No internet connection is required for app functionality.
