import '../localized_strings.dart';

/// App-wide words: actions, states, friendly messages, validation.
class CommonStrings extends LocalizedStrings {
  const CommonStrings(super.isNe);

  // Brand
  String get appName => t('Khaja Attariya', 'खाजा अत्तरिया');
  String get tagline =>
      t('Local food, delivered fast', 'स्थानीय खाना, छिटो घरमै');

  // Actions
  String get save => t('Save', 'सेभ गर्नुहोस्');
  String get saveChanges => t('Save changes', 'परिवर्तन सेभ गर्नुहोस्');
  String get cancel => t('Cancel', 'रद्द गर्नुहोस्');
  String get pressBackToExit =>
      t('Press back again to exit', 'बाहिर निस्कन फेरि ब्याक थिच्नुहोस्');
  String get discardChangesTitle =>
      t('Discard your changes?', 'परिवर्तनहरू हटाउने?');
  String get discardChangesBody => t('You have changes that are not saved yet.',
      'तपाईंका केही परिवर्तन अझै सेभ भएका छैनन्।');
  String get discard => t('Discard', 'हटाउनुहोस्');
  String get undo => t('Undo', 'पूर्ववत्');
  String get keepEditing => t('Keep editing', 'सम्पादन जारी राख्नुहोस्');
  String get confirm => t('Confirm', 'पुष्टि गर्नुहोस्');
  String get continueLabel => t('Continue', 'जारी राख्नुहोस्');
  String get done => t('Done', 'सकियो');
  String get retry => t('Try again', 'फेरि प्रयास गर्नुहोस्');
  String get delete => t('Delete', 'मेटाउनुहोस्');
  String get remove => t('Remove', 'हटाउनुहोस्');
  String get edit => t('Edit', 'सम्पादन');
  String get add => t('Add', 'थप्नुहोस्');
  String get close => t('Close', 'बन्द गर्नुहोस्');
  String get back => t('Back', 'पछाडि');
  String get next => t('Next', 'अर्को');
  String get submit => t('Submit', 'पेश गर्नुहोस्');
  String get search => t('Search', 'खोज्नुहोस्');
  String get seeAll => t('See all', 'सबै हेर्नुहोस्');
  String get apply => t('Apply', 'लागू गर्नुहोस्');
  String get clear => t('Clear', 'खाली गर्नुहोस्');
  String get yes => t('Yes', 'हो');
  String get no => t('No', 'होइन');
  String get ok => t('OK', 'ठीक छ');
  String get logout => t('Log out', 'लग आउट');
  String get login => t('Log in', 'लग इन');
  String get signUp => t('Sign up', 'साइन अप');
  String get goHome => t('Go to home', 'गृहपृष्ठमा जानुहोस्');
  String get call => t('Call', 'फोन गर्नुहोस्');

  // Settings
  String get language => t('Language', 'भाषा');
  String get theme => t('Appearance', 'देखावट');
  String get themeLight => t('Light', 'उज्यालो');
  String get themeDark => t('Dark', 'अँध्यारो');
  String get themeSystem => t('Auto', 'स्वतः');
  String get switchLanguage => t('Change language', 'भाषा बदल्नुहोस्');

  // States
  String get loading => t('Loading…', 'लोड हुँदैछ…');
  String get offlineBanner => t("You're offline — showing saved data",
      'तपाईं अफलाइन हुनुहुन्छ — सेभ गरिएको डेटा देखाइँदैछ');
  String get chiyaTitle => t('Pouring your chiya', 'चिया खन्याउँदैछौं');
  String get chiyaBody => t('Still loading. It will be here before it cools.',
      'लोड हुँदैछ। चिया सेलाउनुअघि आइपुग्छ।');
  String get chiyaSlowTitle =>
      t('Taking longer than usual', 'सामान्यभन्दा बढी समय लाग्दैछ');
  String get chiyaSlowBody => t(
      'Your internet may be slow. You can wait, try again or go back.',
      'इन्टरनेट ढिलो हुन सक्छ। पर्खनुहोस्, फेरि प्रयास गर्नुहोस् वा फर्कनुहोस्।');
  String get offlineTitle => t('No internet', 'इन्टरनेट छैन');
  String get offlineBody => t(
      'The line got cut. This page loads by itself when you are back online.',
      'लाइन काटियो। इन्टरनेट आएपछि यो पेज आफैं लोड हुन्छ।');
  String get backOnline => t('You are back online', 'इन्टरनेट फेरि आयो');
  String get errorTitle => t("Something didn't load", 'केही लोड भएन');
  String get notFoundTitle => t('Page not found', 'पृष्ठ फेला परेन');
  String get notFoundBody => t(
      "The page you're looking for doesn't exist or has moved.",
      'तपाईंले खोजेको पृष्ठ छैन वा सारिएको छ।');

  // Friendly errors (user_message.dart)
  String get errGeneric => t('Something went wrong. Please try again.',
      'केही गडबड भयो। कृपया फेरि प्रयास गर्नुहोस्।');
  String get errNoInternet => t(
      'No internet connection. Check your network and try again.',
      'इन्टरनेट जडान छैन। नेटवर्क जाँचेर फेरि प्रयास गर्नुहोस्।');
  String get errTimeout => t('This is taking too long. Please try again.',
      'धेरै समय लाग्यो। कृपया फेरि प्रयास गर्नुहोस्।');
  String get errPermission => t(
      "You don't have permission to do that.", 'तपाईंलाई यो गर्ने अनुमति छैन।');
  String get errSessionExpired => t(
      'Your session has expired. Please log in again.',
      'तपाईंको सत्र सकियो। कृपया फेरि लग इन गर्नुहोस्।');
  String get errNotFound => t("We couldn't find that.", 'त्यो फेला परेन।');
  String get errProfileMissing => t(
      'We could not load your profile. Please log in again.',
      'तपाईंको प्रोफाइल लोड भएन। फेरि लग इन गर्नुहोस्।');
  String get errOrderTaken => t('Another rider already took this order.',
      'यो अर्डर अर्को राइडरले लिइसक्नुभयो।');
  String get errDuplicate => t('This already exists.', 'यो पहिले नै छ।');
  String get errInvalidLogin =>
      t('Email or password is incorrect.', 'इमेल वा पासवर्ड मिलेन।');
  String get errEmailNotConfirmed => t(
      'Please confirm your email first — check your inbox.',
      'पहिले आफ्नो इमेल पुष्टि गर्नुहोस् — इनबक्स हेर्नुहोस्।');
  String get errEmailTaken => t(
      'An account with this email already exists. Try logging in.',
      'यो इमेलबाट खाता पहिले नै छ। लग इन गर्नुहोस्।');
  String get errWeakPassword => t(
      'Choose a stronger password (8+ characters with letters and numbers).',
      'अझ बलियो पासवर्ड राख्नुहोस् (८+ अक्षर, अक्षर र अंक सहित)।');
  String get errTooManyAttempts => t(
      'Too many attempts. Please wait a minute and try again.',
      'धेरै प्रयास भयो। एक मिनेट पर्खेर फेरि प्रयास गर्नुहोस्।');
  String get errAccountDisabled => t(
      'This account has been disabled. Contact support for help.',
      'यो खाता बन्द गरिएको छ। सहायताका लागि सम्पर्क गर्नुहोस्।');
  String get errOtpInvalid => t(
      "That code is wrong or has expired. Check it or request a new one.",
      'कोड मिलेन वा म्याद सकियो। जाँच्नुहोस् वा नयाँ कोड माग्नुहोस्।');
  String get errUploadTooLarge => t(
      'That image is too large. Please choose a smaller one.',
      'तस्बिर धेरै ठूलो छ। सानो तस्बिर छान्नुहोस्।');

  // Generic success
  String get savedSuccess => t('Saved', 'सेभ भयो');
  String get updatedSuccess => t('Updated', 'अपडेट भयो');
  String get deletedSuccess => t('Deleted', 'मेटाइयो');

  // Validation
  String required(String field) => t('$field is required', '$field आवश्यक छ');
  String get fieldRequired => t('This field is required', 'यो भर्न आवश्यक छ');
  String get invalidEmail => t('Enter a valid email, e.g. name@example.com',
      'मान्य इमेल लेख्नुहोस्, जस्तै name@example.com');
  String get invalidPhone => t(
      'Enter a valid Nepali mobile number (98XXXXXXXX)',
      'मान्य नेपाली मोबाइल नम्बर लेख्नुहोस् (९८XXXXXXXX)');
  String passwordTooShort(int n) =>
      t('Use at least $n characters', 'कम्तीमा $n अक्षर राख्नुहोस्');
  String get passwordNeedsLetterAndNumber => t(
      'Use at least one letter and one number',
      'कम्तीमा एउटा अक्षर र एउटा अंक राख्नुहोस्');
  String get passwordsDontMatch => t("Passwords don't match", 'पासवर्ड मिलेन');
  String minLength(String field, int n) => t(
      '$field must be at least $n characters',
      '$field कम्तीमा $n अक्षरको हुनुपर्छ');
  String maxLength(String field, int n) => t(
      '$field must be at most $n characters',
      '$field बढीमा $n अक्षरको हुनुपर्छ');
  String maxWords(String field, int n) =>
      t('$field must be at most $n words', '$field बढीमा $n शब्दको हुनुपर्छ');
  String wordCount(int n, int max) => t('$n/$max words', '$n/$max शब्द');
  String letterCount(int n, int max) => t('$n/$max letters', '$n/$max अक्षर');
  String get invalidNumber => t('Enter a valid number', 'मान्य अंक लेख्नुहोस्');
  String get priceMustBePositive =>
      t('Price must be more than 0', 'मूल्य ० भन्दा बढी हुनुपर्छ');
  String priceTooHigh(String max) =>
      t('Price must be at most $max', 'मूल्य बढीमा $max हुनुपर्छ');
  String get mustNotBeNegative => t("Can't be negative", 'ऋणात्मक हुन सक्दैन');
  String get invalidUrl => t('Enter a valid link starting with https://',
      'https:// बाट सुरु हुने मान्य लिङ्क लेख्नुहोस्');
  String get invalidTime =>
      t('Use 24-hour time like 09:30', '०९:३० जस्तो २४-घण्टे समय लेख्नुहोस्');

  // Field names
  String get fieldEmail => t('Email', 'इमेल');
  String get fieldPassword => t('Password', 'पासवर्ड');
  String get fieldName => t('Name', 'नाम');
  String get fieldFullName => t('Full name', 'पूरा नाम');
  String get fieldPhone => t('Phone number', 'फोन नम्बर');
  String get fieldAddress => t('Address', 'ठेगाना');
  String get fieldPrice => t('Price', 'मूल्य');

  // Order status (shared by every role)
  String get statusPending =>
      t('Waiting for restaurant', 'रेस्टुरेन्टको प्रतीक्षामा');
  String get statusConfirmed => t('Accepted', 'स्वीकार गरियो');
  String get statusPreparing => t('Preparing', 'तयार हुँदैछ');
  String get statusReady => t('Ready for pickup', 'लैजान तयार');
  String get statusAssigned => t('Rider assigned', 'राइडर तोकियो');
  String get statusPickedUp => t('On the way', 'बाटोमा');
  String get statusDelivered => t('Delivered', 'डेलिभर भयो');
  String get statusCancelled => t('Cancelled', 'रद्द भयो');

  // Time
  String get justNow => t('Just now', 'भर्खरै');
  String minutesAgo(int n) => t('${n}m ago', '$n मिनेट अघि');
  String hoursAgo(int n) => t('${n}h ago', '$n घण्टा अघि');
  String get yesterday => t('Yesterday', 'हिजो');
  String daysAgo(int n) => t('${n}d ago', '$n दिन अघि');
  String minutesShort(int n) => t('$n min', '$n मिनेट');
  String hoursMinutes(int h, int m) =>
      m == 0 ? t('$h hr', '$h घण्टा') : t('$h hr $m min', '$h घण्टा $m मिनेट');
  String daysShort(int n) => t(n == 1 ? '1 day' : '$n days', '$n दिन');
  String get currency => t('Rs', 'रु');

  String get mapPin => t('Map pin', 'नक्सामा पिन');
  String get mapPinHint => t('Optional — helps the rider find the exact spot.',
      'ऐच्छिक — राइडरलाई ठ्याक्कै ठाउँ भेट्टाउन मद्दत गर्छ।');
  String get addMapPin => t('Pin on map', 'नक्सामा पिन गर्नुहोस्');
  String get changeMapPin => t('Change pin', 'पिन बदल्नुहोस्');
  String get pickerTitle => t('Set the pin', 'पिन राख्नुहोस्');
  String get pickerHint => t('Move the map until the pin sits on the spot.',
      'पिन ठीक ठाउँमा नपरेसम्म नक्सा सार्नुहोस्।');
  String get useMyLocation =>
      t('Use my location', 'मेरो लोकेसन प्रयोग गर्नुहोस्');
  String get confirmMapPin => t('Use this spot', 'यही ठाउँ राख्नुहोस्');
  String get searchPlace => t('Search a place', 'ठाउँ खोज्नुहोस्');
  String get searchPlaceHint =>
      t('Shop, school, tole or landmark', 'पसल, स्कूल, टोल वा चिनिने ठाउँ');
  String get clearSearch => t('Clear search', 'खोज हटाउनुहोस्');
  String get noPlacesFound => t(
      'No places found. Try another name or move the map.',
      'कुनै ठाउँ भेटिएन। अर्को नाम खोज्नुहोस् वा नक्सा सार्नुहोस्।');
  String get placeSearchFailed => t(
      "Search isn't working right now. Move the map instead.",
      'अहिले खोज चलेन। नक्सा आफैं सार्नुहोस्।');
  String get locationUnavailable => t(
      'Turn on location and allow access, or move the map yourself.',
      'लोकेसन खोलेर अनुमति दिनुहोस्, वा नक्सा आफैं सार्नुहोस्।');

  String get updateTitle => t('Update needed', 'अपडेट आवश्यक छ');
  String get updateBody => t(
      'This version of Khaja Attariya is no longer supported. Install the latest version to keep ordering.',
      'Khaja Attariya को यो संस्करण अब चल्दैन। अर्डर गरिरहन नयाँ संस्करण इन्स्टल गर्नुहोस्।');
  String updateVersions(String current, String required) => t(
      'Your version $current · needed $required or newer',
      'तपाईंको संस्करण $current · $required वा नयाँ चाहिन्छ');
  String get updateButton => t('Download update', 'अपडेट डाउनलोड गर्नुहोस्');
  String get updateNoLink => t(
      'Ask the Khaja Attariya team for the latest version.',
      'नयाँ संस्करणका लागि Khaja Attariya टिमलाई सोध्नुहोस्।');
}
