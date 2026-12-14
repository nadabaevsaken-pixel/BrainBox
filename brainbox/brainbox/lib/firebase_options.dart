// ВАЖНО: Бұл файл — уақытша толтырғыш.
// Терминалда `flutterfire configure` командасын орындасаңыз, ол осы файлды
// өз Firebase жобаңыздың нақты баптауларымен ауыстырады.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase бапталмаған. `flutterfire configure` командасын орындаңыз.',
    );
  }
}
