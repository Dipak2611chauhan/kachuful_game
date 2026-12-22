KACHUFUL - full app (built from your design prototype)
=====================================================

What's inside: language picker (6 languages), home with bottom menu, Play Online,
Play with Friends (invite code + WhatsApp share), Play with Computer, lobby,
the card table, lucky spin, daily bonus, free chest, daily missions, shop with
coin packs and table themes, profile, settings, leaderboard, sample video ads,
sounds and vibration. Coins and progress are saved on the device.
Online players and friends who join are still simulated (no server yet).

HOW TO RUN (VS Code)
1. Unzip kachuful.zip, for example to C:\dev\kachuful
2. VS Code: File > Open Folder > choose that kachuful folder
3. Terminal (Ctrl + `):   flutter pub get
4. Bottom right: pick Chrome (or your Android emulator / phone). Press F5.

Tip: on a computer screen the app shows inside a phone frame, so you see the
real phone look. On a phone or emulator it fills the screen.

Main files
  lib/main.dart                    app start
  lib/state/app_state.dart         coins, rewards, settings, lobby, saving
  lib/game/game_controller.dart    game rules, turn timer, computer players
  lib/screens/root.dart            phone frame, toasts, coin burst, confetti, ads
  lib/screens/home_screen.dart     home + bottom menu
  lib/screens/tables_screen.dart   choose table (online / computer)
  lib/screens/friends_screen.dart  create / join room
  lib/screens/lobby_screen.dart    waiting for players
  lib/screens/game_screen.dart     the card table
  lib/screens/modals.dart          spin, daily, chest, missions, shop, profile, settings, rules, ranks
  lib/i18n.dart + i18n_data.dart   all text in 6 languages
  lib/widgets/                     cards, gold buttons, 3D icons
  google_fonts/                    fonts packed in the app (works offline)
  assets/sfx/                      sound effects
