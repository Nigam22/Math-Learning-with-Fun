import 'package:shared_preferences/shared_preferences.dart';

/// Language enumeration
enum Language { en, hi, fr, zh, ja }

/// Complete localization service for multi-language support
class LocalizationService {
  static const String _languageKey = 'app_language';

  // Define all translation strings here
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // Common
      'app_title': 'Math Fun Quiz',
      'play': 'Play',
      'settings': 'Settings',
      'home': 'Home',
      'back': 'Back',
      
      // Mode Selection
      'choose_mode': 'Choose Your Mode',
      'kids_mode': 'Kids Mode',
      'kids_mode_desc': 'Ages 3–7\nFun with emojis!',
      'normal_mode': 'Normal Mode',
      'normal_mode_desc': 'Ages 7+\nMath Challenge',
      
      // Difficulty
      'select_difficulty': 'Select Difficulty',
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      
      // Quiz
      'correct': 'Correct!',
      'wrong': 'Wrong!',
      'score': 'Score',
      'question': 'Question',
      'time': 'Time',
      'next': 'Next',
      'submit': 'Submit',
      
      // Results
      'your_score': 'Your Score',
      'correct_answers': 'Correct Answers',
      'wrong_answers': 'Wrong Answers',
      'accuracy': 'Accuracy',
      'play_again': 'Play Again',
      'play_more': 'Play More',
      'back_to_home': 'Back to Home',
      'amazing': 'Amazing!',
      'great_job': 'Great Job!',
      'good_try': 'Good Try!',
      'keep_practicing': 'Keep Practicing!',
      
      // Settings
      'sound': 'Sound Effects',
      'background_music': 'Background Music',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'change_mode': 'Change Mode',
      'reset_progress': 'Reset Progress',
      'about': 'About',
      'on': 'ON',
      'off': 'OFF',
      'current_mode': 'Current Mode',
      
      // Messages
      'sound_on': 'Sound ON',
      'sound_off': 'Sound OFF',
      'dark_mode_on': 'Dark Mode ON',
      'dark_mode_off': 'Light Mode ON',
      'mode_changed': 'Mode changed!',
      'reset_confirmation': 'Reset Progress?',
      'reset_message': 'This will clear all your scores and progress. Continue?',
      'cancel': 'Cancel',
      'reset': 'Reset',
    },
    'hi': {
      // Common
      'app_title': 'मैथ फन क्विज़',
      'play': 'खेलो',
      'settings': 'सेटिंग्स',
      'home': 'होम',
      'back': 'वापस',
      
      // Mode Selection
      'choose_mode': 'अपना मोड चुनो',
      'kids_mode': 'बच्चों का मोड',
      'kids_mode_desc': 'आयु 3–7\nइमोजी के साथ मजा!',
      'normal_mode': 'सामान्य मोड',
      'normal_mode_desc': 'आयु 7+\nगणित चुनौती',
      
      // Difficulty
      'select_difficulty': 'कठिनाई चुनो',
      'easy': 'आसान',
      'medium': 'मध्यम',
      'hard': 'कठिन',
      
      // Quiz
      'correct': 'सही!',
      'wrong': 'गलत!',
      'score': 'स्कोर',
      'question': 'सवाल',
      'time': 'समय',
      'next': 'अगला',
      'submit': 'सबमिट करो',
      
      // Results
      'your_score': 'तुम्हारा स्कोर',
      'correct_answers': 'सही उत्तर',
      'wrong_answers': 'गलत उत्तर',
      'accuracy': 'सटीकता',
      'play_again': 'फिर से खेलो',
      'play_more': 'और खेलो',
      'back_to_home': 'होम पर वापस जाओ',
      'amazing': 'बहुत बढ़िया!',
      'great_job': 'शानदार काम!',
      'good_try': 'अच्छी कोशिश!',
      'keep_practicing': 'अभ्यास करते रहो!',
      
      // Settings
      'sound': 'ध्वनि प्रभाव',
      'background_music': 'पृष्ठभूमि संगीत',
      'dark_mode': 'डार्क मोड',
      'language': 'भाषा',
      'change_mode': 'मोड बदलो',
      'reset_progress': 'प्रगति रीसेट करो',
      'about': 'बारे में',
      'on': 'चालू',
      'off': 'बंद',
      'current_mode': 'वर्तमान मोड',
      
      // Messages
      'sound_on': 'ध्वनि चालू',
      'sound_off': 'ध्वनि बंद',
      'dark_mode_on': 'डार्क मोड चालू',
      'dark_mode_off': 'लाइट मोड चालू',
      'mode_changed': 'मोड बदल गया!',
      'reset_confirmation': 'प्रगति रीसेट करो?',
      'reset_message': 'यह आपके सभी स्कोर और प्रगति को साफ कर देगा। जारी रखें?',
      'cancel': 'रद्द करो',
      'reset': 'रीसेट करो',
    },
    'fr': {
      // Common
      'app_title': 'Quiz Amusant Mathématique',
      'play': 'Jouer',
      'settings': 'Paramètres',
      'home': 'Accueil',
      'back': 'Retour',
      
      // Mode Selection
      'choose_mode': 'Choisissez votre mode',
      'kids_mode': 'Mode Enfants',
      'kids_mode_desc': 'Âges 3–7\nAmusement avec emojis!',
      'normal_mode': 'Mode Normal',
      'normal_mode_desc': 'Âges 7+\nDéfi Mathématique',
      
      // Difficulty
      'select_difficulty': 'Sélectionnez la difficulté',
      'easy': 'Facile',
      'medium': 'Moyen',
      'hard': 'Difficile',
      
      // Quiz
      'correct': 'Correct!',
      'wrong': 'Incorrect!',
      'score': 'Score',
      'question': 'Question',
      'time': 'Temps',
      'next': 'Suivant',
      'submit': 'Soumettre',
      
      // Results
      'your_score': 'Votre Score',
      'correct_answers': 'Bonnes réponses',
      'wrong_answers': 'Mauvaises réponses',
      'accuracy': 'Précision',
      'play_again': 'Rejouer',
      'play_more': 'Jouer Plus',
      'back_to_home': 'Retour à l\'accueil',
      'amazing': 'Incroyable!',
      'great_job': 'Excellent!',
      'good_try': 'Bon essai!',
      'keep_practicing': 'Continuez à pratiquer!',
      
      // Settings
      'sound': 'Effets sonores',
      'background_music': 'Musique de fond',
      'dark_mode': 'Mode sombre',
      'language': 'Langue',
      'change_mode': 'Changer de mode',
      'reset_progress': 'Réinitialiser la progression',
      'about': 'À propos',
      'on': 'ACTIVÉ',
      'off': 'DÉSACTIVÉ',
      'current_mode': 'Mode actuel',
      
      // Messages
      'sound_on': 'Son ACTIVÉ',
      'sound_off': 'Son DÉSACTIVÉ',
      'dark_mode_on': 'Mode sombre ACTIVÉ',
      'dark_mode_off': 'Mode clair ACTIVÉ',
      'mode_changed': 'Mode changé!',
      'reset_confirmation': 'Réinitialiser la progression?',
      'reset_message': 'Cela effacera tous vos scores et progrès. Continuer?',
      'cancel': 'Annuler',
      'reset': 'Réinitialiser',
    },
    'zh': {
      // Common
      'app_title': '数学趣味测验',
      'play': '玩游戏',
      'settings': '设置',
      'home': '首页',
      'back': '返回',
      
      // Mode Selection
      'choose_mode': '选择您的模式',
      'kids_mode': '儿童模式',
      'kids_mode_desc': '年龄 3–7\n用表情符号玩得开心!',
      'normal_mode': '普通模式',
      'normal_mode_desc': '年龄 7+\n数学挑战',
      
      // Difficulty
      'select_difficulty': '选择难度',
      'easy': '简单',
      'medium': '中等',
      'hard': '困难',
      
      // Quiz
      'correct': '正确!',
      'wrong': '错误!',
      'score': '分数',
      'question': '问题',
      'time': '时间',
      'next': '下一个',
      'submit': '提交',
      
      // Results
      'your_score': '您的分数',
      'correct_answers': '正确答案',
      'wrong_answers': '错误答案',
      'accuracy': '准确度',
      'play_again': '再玩一次',
      'play_more': '继续玩',
      'back_to_home': '返回首页',
      'amazing': '太棒了!',
      'great_job': '做得好!',
      'good_try': '不错!',
      'keep_practicing': '继续练习!',
      
      // Settings
      'sound': '音效',
      'background_music': '背景音乐',
      'dark_mode': '深色模式',
      'language': '语言',
      'change_mode': '更改模式',
      'reset_progress': '重置进度',
      'about': '关于',
      'on': '开启',
      'off': '关闭',
      'current_mode': '当前模式',
      
      // Messages
      'sound_on': '音效开启',
      'sound_off': '音效关闭',
      'dark_mode_on': '深色模式开启',
      'dark_mode_off': '浅色模式开启',
      'mode_changed': '模式已更改!',
      'reset_confirmation': '重置进度?',
      'reset_message': '这将清除您的所有分数和进度。继续?',
      'cancel': '取消',
      'reset': '重置',
    },
    'ja': {
      // Common
      'app_title': '数学楽しいクイズ',
      'play': 'プレイ',
      'settings': '設定',
      'home': 'ホーム',
      'back': '戻る',
      
      // Mode Selection
      'choose_mode': 'モードを選択してください',
      'kids_mode': 'キッズモード',
      'kids_mode_desc': '年齢 3–7\n絵文字で楽しい!',
      'normal_mode': '通常モード',
      'normal_mode_desc': '年齢 7+\n数学チャレンジ',
      
      // Difficulty
      'select_difficulty': '難易度を選択',
      'easy': '簡単',
      'medium': '中程度',
      'hard': '難しい',
      
      // Quiz
      'correct': '正解!',
      'wrong': '不正解!',
      'score': 'スコア',
      'question': '問題',
      'time': '時間',
      'next': '次へ',
      'submit': '送信',
      
      // Results
      'your_score': 'あなたのスコア',
      'correct_answers': '正解数',
      'wrong_answers': '不正解数',
      'accuracy': '正確さ',
      'play_again': 'もう一度プレイ',
      'play_more': 'もっとプレイ',
      'back_to_home': 'ホームに戻る',
      'amazing': '素晴らしい!',
      'great_job': 'よくできました!',
      'good_try': 'よく頑張りました!',
      'keep_practicing': '練習を続けてください!',
      
      // Settings
      'sound': '音声効果',
      'background_music': 'BGM',
      'dark_mode': 'ダークモード',
      'language': '言語',
      'change_mode': 'モードを変更',
      'reset_progress': '進度をリセット',
      'about': 'について',
      'on': 'オン',
      'off': 'オフ',
      
      // Messages
      'sound_on': '音声効果オン',
      'sound_off': '音声効果オフ',
      'dark_mode_on': 'ダークモードオン',
      'dark_mode_off': 'ライトモードオン',
      'mode_changed': 'モードが変更されました!',
      'reset_confirmation': '進度をリセット?',
      'reset_message': 'これはあなたのすべてのスコアと進捗をクリアします。続けますか?',
      'cancel': 'キャンセル',
      'reset': 'リセット',
    },
  };

  /// Get current language from preferences
  static Future<Language> getCurrentLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_languageKey) ?? 'en';
    return _languageFromString(langCode);
  }

  /// Set language preference
  static Future<void> setLanguage(Language language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, _languageToString(language));
  }

  /// Get translated string
  static String t(String key, {Language? language}) {
    language ??= _lastLanguage ?? Language.en;
    final langCode = _languageToString(language);
    return _translations[langCode]?[key] ?? key;
  }

  static Language? _lastLanguage;

  /// Set current language for t() function
  static void setCurrentLanguage(Language language) {
    _lastLanguage = language;
  }

  /// Convert Language enum to string
  static String _languageToString(Language lang) {
    return lang.toString().split('.').last;
  }

  /// Convert string to Language enum
  static Language _languageFromString(String str) {
    return Language.values.firstWhere(
      (lang) => _languageToString(lang) == str,
      orElse: () => Language.en,
    );
  }

  /// Get all supported languages
  static List<Language> getSupportedLanguages() {
    return Language.values;
  }

  /// Get language name in English
  static String getLanguageName(Language language) {
    switch (language) {
      case Language.en:
        return 'English';
      case Language.hi:
        return 'हिन्दी';
      case Language.fr:
        return 'Français';
      case Language.zh:
        return '中文';
      case Language.ja:
        return '日本語';
    }
  }

  /// Get language flag emoji
  static String getLanguageFlag(Language language) {
    switch (language) {
      case Language.en:
        return '🇺🇸';
      case Language.hi:
        return '🇮🇳';
      case Language.fr:
        return '🇫🇷';
      case Language.zh:
        return '🇨🇳';
      case Language.ja:
        return '🇯🇵';
    }
  }
}
