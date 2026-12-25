/// Part of the day, with the food people usually order then.
enum DayPart {
  morning([
    'tea', 'chiya', 'coffee', 'puri', 'paratha', 'omelet', 'egg', 'toast', //
    'bread', 'sel', 'jeri', 'haluwa', 'halwa', 'lassi',
    'चिया', 'कफी', 'पुरी', 'पराठा', 'अमलेट', 'अण्डा', 'सेल', 'जेरी', 'हलुवा',
    'लस्सी',
  ]),
  lunch([
    'thali', 'bhat', 'khana', 'rice', 'chowmein', 'noodle', 'thukpa', //
    'biryani', 'pulao', 'dhido',
    'थाली', 'भात', 'खाना', 'राइस', 'चाउ', 'थुक्पा', 'बिरयानी', 'पुलाउ', 'ढिँडो',
  ]),
  tea([
    'tea', 'chiya', 'coffee', 'momo', 'samosa', 'pakoda', 'pakauda', 'chat', //
    'chaat', 'pani puri', 'fries', 'burger', 'sandwich', 'roll', 'cake',
    'चिया', 'कफी', 'मःम', 'मोमो', 'समोसा', 'पकौडा', 'चटपटे', 'पानीपुरी',
    'बर्गर', 'केक',
  ]),
  dinner([
    'thali', 'bhat', 'khana', 'roti', 'naan', 'curry', 'paneer', 'sekuwa', //
    'pizza', 'biryani', 'jhol', 'chicken', 'mutton', 'fish',
    'थाली', 'भात', 'खाना', 'रोटी', 'नान', 'पनिर', 'सेकुवा', 'पिज्जा',
    'बिरयानी', 'झोल', 'चिकेन', 'मटन', 'माछा',
  ]);

  const DayPart(this.words);

  /// Words in English and Nepali dish names.
  final List<String> words;

  factory DayPart.at(DateTime time) {
    final minutes = time.hour * 60 + time.minute;
    if (minutes >= 4 * 60 && minutes < 10 * 60 + 30) return morning;
    if (minutes >= 10 * 60 + 30 && minutes < 15 * 60) return lunch;
    if (minutes >= 15 * 60 && minutes < 18 * 60) return tea;
    return dinner;
  }

  /// English words count from their start only: "tea" is not in "Steam Momo".
  bool suits(String dish) {
    final name = dish.toLowerCase();
    return words.any((word) => RegExp('(^|[^a-z])$word').hasMatch(name));
  }
}
