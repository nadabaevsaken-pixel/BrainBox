# BrainBox

Қазақ тіліндегі жасанды интеллект көмекшісі. Flutter жобасы: бір кодтан **Android** және **веб** нұсқасы шығады.

- **Кіру/тіркелу:** Firebase Authentication (пошта + құпиясөз, телефон SMS, Google, Facebook)
- **AI чат:** Claude API (`claude-sonnet-5-5`), жауаптар қазақша
- **Чат тарихы:** құрылғыда сақталады (`shared_preferences`)

## 1. Бастапқы дайындық (бір рет)

PowerShell-де жоба папкасында:

```powershell
cd brainbox
flutter create . --platforms=android,web --org kz.brainbox
del test\widget_test.dart
flutter pub get
```

> `flutter create .` Android мен веб папкаларын жасайды. `lib/` ішіндегі кодты өшірмейді.

## 2. Firebase баптау

1. https://console.firebase.google.com ашып, жаңа жоба жасаңыз.
2. **Authentication → Sign-in method** бөлімінде қосыңыз: *Email/Password*, *Phone*, *Google*. (*Facebook* үшін Facebook Developers-те қосымша жасап, кілттерін енгізу керек. Қаламасаңыз, өткізіп жіберіңіз.)
3. Терминалда:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

Ол `lib/firebase_options.dart` файлын нақты баптаулармен ауыстырады.

4. Android-та телефон арқылы кіру үшін Firebase жоба баптауына SHA-1 және SHA-256 қолтаңбаларын қосыңыз:
   `cd android; ./gradlew signingReport`

## 3. Іске қосу

Claude API кілтін https://console.anthropic.com бөлімінен алыңыз. Кілтті кодқа жазбай, іске қосқанда беріңіз:


```powershell
# Веб (Chrome)
flutter run -d chrome --dart-define=ANTHROPIC_API_KEY=sk-ant-...

# Android (телефон не эмулятор)
flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-...

# Веб нұсқаны жинау
flutter build web --dart-define=ANTHROPIC_API_KEY=sk-ant-...
```

Firebase бапталмаса да қосымша ашылады: Welcome экранында **«Қонақ ретінде жалғастыру»** батырмасы шығады.

## Қауіпсіздік туралы

`--dart-define` арқылы берілген кілт қосымшаның ішіне кіреді, оны веб нұсқадан көріп алуға болады. Оқу жобасын көрсету үшін бұл жеткілікті, бірақ **жиналған веб нұсқаны немесе APK-ны кілтімен бірге ашық жарияламаңыз**. Нақты өнім үшін AI сұрауларын өз серверіңіз (мысалы, Firebase Cloud Functions) арқылы жіберіңіз. Кілтті Anthropic консолінде шығын лимитімен шектеп қойған дұрыс.

## Figma экрандары қай файлда

| Figma экрандары | Файл |
|---|---|
| Іске қосылу, жүктелу | `lib/screens/auth.dart` → `SplashScreen` |
| Онбординг (3 экран) | `auth.dart` → `OnboardingScreen` |
| Қош келдіңіз | `auth.dart` → `WelcomeScreen` |
| Тіркелу (бос / толтырылған / қате) | `auth.dart` → `SignUpScreen` |
| Кіру | `auth.dart` → `LoginScreen` |
| Телефон + SMS код | `auth.dart` → `PhoneEnterScreen`, `PhoneVerifyScreen` |
| Құпиясөзді қалпына келтіру | `auth.dart` → `ForgotScreen`, `EmailSentScreen`, `NewPasswordScreen` |
| Басты бет | `lib/screens/home.dart` |
| Чат (бос, жауап, қайта құру, өңдеу, жою, бөлісу) | `lib/screens/chat.dart` |
| ЖИ көмекшілері (TikTok, Telegram, Денсаулық, Спорт...) | `lib/screens/assistants.dart` |
| Тарих + жою диалогы | `lib/screens/history.dart` |
| Жазылым, Профиль, Баптаулар, Көмек, Достарды шақыру | `lib/screens/profile.dart` |
| Төлем карталары, карта баптаулары, карта қосу | `lib/screens/cards.dart` |

## Дизайннан айырмашылықтар (диплом/есепте айтуға болады)

- **Пошта коды:** Firebase поштаға 4 таңбалы код жібермейді. Орнына құпиясөзді қалпына келтіру **сілтемесі** жіберіледі.
- **SMS коды** 6 таңбалы (Firebase стандарты), дизайнда 4 еді.
- **Онбордингтегі суреттер:** робот фотолары орнына градиент пен белгіше тұр. `assets/` папкасына сурет салып, `Image.asset` қоюға болады.
- **Төлем карталары мен жазылым:** тек интерфейс (демо деректер). Нақты төлем жүйесі қосылмаған.
- **Қолдау қызметі:** автожауап беретін қарапайым чат, нақты оператор жоқ.
- **Веб нұсқа:** экран 480 px енде ортада тұрады. Үлкен экранға арналған бөлек (компьютер) дизайн жасалмаған.
