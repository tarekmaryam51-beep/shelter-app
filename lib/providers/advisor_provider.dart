import 'package:flutter/foundation.dart';

import '../data/models/pet.dart';
import '../data/models/pet_match.dart';
import '../data/repositories/shelter_repository.dart';

/// One message in the Shelter AI chat.
class ChatMessage {
  const ChatMessage({required this.text, this.fromUser = false, this.matches = const []});

  final String text;
  final bool fromUser;

  /// Recommended pets, shown as cards under the message.
  final List<PetMatch> matches;
}

/// A question Shelter AI asks, with its quick-reply answers.
class AdvisorQuestion {
  const AdvisorQuestion(this.text, this.options);

  final String text;
  final List<AdvisorOption> options;
}

/// A quick-reply answer. [keywords] let the user type the answer instead.
class AdvisorOption {
  const AdvisorOption(this.label, this.keywords);

  final String label;
  final List<String> keywords;
}

/// Runs the Shelter AI conversation: asks five questions, then shows the
/// best pets from [ShelterRepository.recommendPets].
class AdvisorProvider extends ChangeNotifier {
  AdvisorProvider(this._repository, this._pets, {this.typingDelay = const Duration(milliseconds: 700)});

  final ShelterRepository _repository;
  final List<Pet> _pets;

  /// How long the "typing…" dots show before each answer.
  final Duration typingDelay;

  static const questions = [
    AdvisorQuestion('Where do you live?', [
      AdvisorOption('Small apartment', ['small', 'tiny', 'studio', 'صغير', 'صغيرة']),
      AdvisorOption('Large apartment', ['large', 'big', 'spacious', 'كبير', 'كبيرة', 'واسعة']),
      AdvisorOption('House with a garden', ['garden', 'house', 'villa', 'yard', 'جنينة', 'فيلا', 'بيت']),
    ]),
    AdvisorQuestion('What is the area around your home like?', [
      AdvisorOption('Quiet area', ['quiet', 'calm', 'suburb', 'village', 'هادي', 'هادية', 'ريف']),
      AdvisorOption('Busy city', ['busy', 'city', 'noisy', 'crowded', 'downtown', 'زحمة', 'دوشة', 'مدينة']),
    ]),
    AdvisorQuestion('How much time are you at home on a normal day?', [
      AdvisorOption('Most of the day', ['most', 'all day', 'always', 'work from home', 'طول اليوم', 'معظم']),
      AdvisorOption('Half the day', ['half', 'part', 'some', 'نص', 'شوية']),
      AdvisorOption('Rarely', ['rarely', 'work', 'busy', 'long hours', 'never', 'out', 'قليل', 'برا', 'بره']),
    ]),
    AdvisorQuestion('What kind of energy would you like your pet to have?', [
      AdvisorOption('Calm & cuddly', ['calm', 'cuddly', 'quiet', 'lazy', 'relaxed', 'هادي', 'هادئ']),
      AdvisorOption('Playful', ['playful', 'play', 'fun', 'لعب', 'بيلعب']),
      AdvisorOption('Very active', ['active', 'energetic', 'sport', 'run', 'نشيط', 'رياضة']),
    ]),
    AdvisorQuestion('Do you prefer a cat or a dog?', [
      AdvisorOption('Cat', ['cat', 'kitten', 'قطة', 'قط']),
      AdvisorOption('Dog', ['dog', 'puppy', 'كلب']),
      AdvisorOption('No preference', ['any', 'either', 'both', 'no preference', 'مش فارق', 'أي', 'اي']),
    ]),
  ];

  final List<ChatMessage> _messages = [];
  final List<int> _answers = [];
  bool _isTyping = false;
  bool _disposed = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  /// True after the recommendations are shown.
  bool get isDone => _answers.length == questions.length && !_isTyping;

  /// The question waiting for an answer, or null.
  AdvisorQuestion? get currentQuestion =>
      _isTyping || _answers.length >= questions.length ? null : questions[_answers.length];

  /// Starts (or restarts) the conversation.
  Future<void> start() async {
    _messages.clear();
    _answers.clear();
    await _botSays("Hi! I'm Shelter AI 🐾 Answer 5 quick questions about your home and "
        "lifestyle, and I'll suggest the pets that fit you best.");
    await _botSays(questions.first.text);
  }

  /// The user tapped a quick reply.
  Future<void> answer(int optionIndex) async {
    final question = currentQuestion;
    if (question == null) return;
    _messages.add(ChatMessage(text: question.options[optionIndex].label, fromUser: true));
    _answers.add(optionIndex);
    notifyListeners();

    if (_answers.length < questions.length) {
      await _botSays(questions[_answers.length].text);
    } else {
      await _recommend();
    }
  }

  /// The user typed an answer. Returns false if it was not understood.
  Future<bool> answerText(String text) async {
    final question = currentQuestion;
    if (question == null || text.trim().isEmpty) return false;
    final index = matchOption(question, text);
    if (index == null) {
      _messages.add(ChatMessage(text: text.trim(), fromUser: true));
      notifyListeners();
      await _botSays("Sorry, I didn't get that. Please pick one of the answers below.");
      return false;
    }
    await answer(index);
    return true;
  }

  /// Finds the option whose keyword best matches [text] (the longest match wins).
  static int? matchOption(AdvisorQuestion question, String text) {
    final input = text.toLowerCase();
    int? best;
    var bestLength = 0;
    for (var i = 0; i < question.options.length; i++) {
      final option = question.options[i];
      for (final keyword in [option.label.toLowerCase(), ...option.keywords]) {
        if (input.contains(keyword) && keyword.length > bestLength) {
          best = i;
          bestLength = keyword.length;
        }
      }
    }
    return best;
  }

  Future<void> _recommend() async {
    final prefs = PetPreferences(
      space: HomeSpace.values[_answers[0]],
      neighbourhood: Neighbourhood.values[_answers[1]],
      time: TimeAtHome.values[_answers[2]],
      energy: PetEnergy.values[_answers[3]],
      preference: PetPreference.values[_answers[4]],
    );
    _setTyping(true);
    final matches = await _repository.recommendPets(prefs, _pets);
    if (_disposed) return;
    _messages.add(ChatMessage(
      text: matches.isEmpty
          ? 'There are no pets available right now. Please check again soon!'
          : 'Here are your best matches:',
      matches: matches,
    ));
    _setTyping(false);
  }

  Future<void> _botSays(String text) async {
    _setTyping(true);
    await Future<void>.delayed(typingDelay);
    if (_disposed) return;
    _messages.add(ChatMessage(text: text));
    _setTyping(false);
  }

  void _setTyping(bool value) {
    if (_disposed) return;
    _isTyping = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
