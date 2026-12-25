import '../localized_strings.dart';

/// Rider pages: deliveries, money and account.
class RiderStrings extends LocalizedStrings {
  const RiderStrings(super.isNe);

  String get dashboardTitle => t('Rider', 'राइडर');
  String get tabDeliver => t('Deliver', 'डेलिभरी');
  String get tabMoney => t('Money', 'पैसा');
  String get loginRequiredTitle => t('Please log in', 'कृपया लग इन गर्नुहोस्');
  String get loginRequiredBody => t(
      'Log in with your rider account to see deliveries.',
      'डेलिभरी हेर्न राइडर खाताबाट लग इन गर्नुहोस्।');
  String get profileLoadError =>
      t("Couldn't load your rider profile", 'तपाईंको राइडर प्रोफाइल लोड भएन');

  // Online switch
  String get statusOnline => t('Online', 'अनलाइन');
  String get statusOffline => t('Offline', 'अफलाइन');
  String get onlineTitle => t("You're online", 'अहिले अनलाइन');
  String get onlineSubtitle =>
      t('New deliveries show up here', 'नयाँ डेलिभरी यहाँ आउँछ');
  String get offlineTitle => t("You're offline", 'अहिले अफलाइन');
  String get offlineSubtitle => t(
      'Go online to start getting deliveries', 'डेलिभरी पाउन अनलाइन हुनुहोस्');
  String get lockedSubtitle => t(
      'You can go online once your account is approved',
      'खाता स्वीकृत भएपछि अनलाइन हुन सक्नुहुन्छ');
  String get goOnline => t('Go online', 'अनलाइन हुनुहोस्');
  String get wentOnline => t("You're online. Ride safe.",
      'तपाईं अनलाइन हुनुभयो। सुरक्षित चलाउनुहोस्।');
  String get wentOffline =>
      t("You're offline. See you soon.", 'तपाईं अफलाइन हुनुभयो। फेरि भेटौँला।');

  // Approval
  String get approvalPendingTitle =>
      t('Waiting for approval', 'स्वीकृतिको प्रतीक्षामा');
  String get approvalPendingBody => t(
      'Our team is checking your details. You can go online once approved.',
      'हाम्रो टोलीले तपाईंको विवरण जाँच गर्दैछ। स्वीकृत भएपछि अनलाइन हुन सक्नुहुन्छ।');
  String get approvalRejectedTitle => t('Changes needed', 'सुधार आवश्यक');
  String get approvalRejectedBody => t(
      'Please update your vehicle details and our team will check again.',
      'कृपया सवारीको विवरण सुधार गर्नुहोस्, हाम्रो टोलीले फेरि जाँच गर्नेछ।');
  String get adminNote => t('Note from the team', 'टोलीको टिप्पणी');
  String get approvedTitle => t('Approved', 'स्वीकृत');
  String get approvedBody => t('You can go online and take deliveries.',
      'तपाईं अनलाइन भएर डेलिभरी लिन सक्नुहुन्छ।');
  String get notRegisteredTitle =>
      t('Register your vehicle', 'आफ्नो सवारी दर्ता गर्नुहोस्');
  String get notRegisteredBody => t(
      'Add your vehicle details to start delivering.',
      'डेलिभरी सुरु गर्न सवारीको विवरण थप्नुहोस्।');
  String get registerNow => t('Register now', 'अहिले दर्ता गर्नुहोस्');
  String get viewDetails => t('View details', 'विवरण हेर्नुहोस्');

  // Waiting for work
  String get readyToCollect => t('Ready to collect', 'लैजान तयार');
  String itemsCount(int n) => t(n == 1 ? '1 item' : '$n items', '$n परिकार');
  String itemsReady(int n, String waited) {
    final time = waited.replaceAll(' ', '\u00A0');
    return t('${itemsCount(n)}, ready $time ago', '$n परिकार, $timeअघि तयार');
  }

  String get youEarn => t('you earn', 'तपाईंको कमाइ');
  String collectCash(String amount) =>
      t('Collect $amount cash', '$amount नगद लिनुहोस्');
  String get alreadyPaid => t('Already paid', 'तिरिसकेको');
  String get takeDelivery => t('Take this delivery', 'यो डेलिभरी लिनुहोस्');
  String get takenSuccess => t('This one is yours. Go to the restaurant.',
      'यो डेलिभरी तपाईंको भयो। रेस्टुरेन्टतर्फ जानुहोस्।');
  String get alreadyTaken => t('Another rider just took this order.',
      'अर्को राइडरले भर्खरै यो अर्डर लिनुभयो।');
  String cashLimitReached(String limit) => t(
      "You'd go over your $limit cash limit. Hand over cash first.",
      'यसले तपाईंको $limit नगद सीमा नाघ्छ। पहिले नगद बुझाउनुहोस्।');
  String get noOrdersTitle => t('Nothing to collect yet', 'अहिले डेलिभरी छैन');
  String get noOrdersBody => t(
      'New deliveries show up on their own. Keep the app open.',
      'नयाँ डेलिभरी आफैँ देखिन्छ। एप खुला राख्नुहोस्।');
  String get noAddress => t('Address not given', 'ठेगाना दिइएको छैन');

  // On a delivery
  String get pickUpTitle => t('Pick up', 'खाना लिनुहोस्');
  String get deliverTitle => t('Deliver', 'पुर्‍याउनुहोस्');
  String get roadToShop =>
      t('On the way to the restaurant', 'रेस्टुरेन्टतर्फ जाँदै');
  String get roadToCustomer =>
      t('On the way to the customer', 'ग्राहककहाँ जाँदै');
  String get roadAtDoor => t("At the customer's door", 'ग्राहकको ढोकामा');
  String get map => t('Map', 'नक्सा');
  String get call => t('Call', 'फोन');
  String get checkFood => t('Check the food', 'खाना जाँच्नुहोस्');
  String orderLabel(String code) => t('Order $code', 'अर्डर $code');
  String get haveFood => t('I have the food', 'खाना लिएँ');
  String get confirmPickupTitle => t('Collected the food?', 'खाना लिनुभयो?');
  String get confirmPickupMessage => t(
      'Check every item is in the bag. The customer will see you are on the way.',
      'सबै सामान झोलामा छ कि हेर्नुहोस्। ग्राहकले तपाईं बाटोमा हुनुहुन्छ भनेर देख्नेछन्।');
  String get pickedUpSuccess =>
      t('On the way — drive safe', 'बाटोमा — सुरक्षित चलाउनुहोस्');
  String get collectCashTitle => t('Collect cash', 'नगद लिनुहोस्');
  String get nothingToCollect =>
      t('Nothing to collect at the door.', 'ढोकामा केही लिनु पर्दैन।');
  String get atTheDoor => t("I'm at the door", 'ढोकामा पुगेँ');
  String comingOut(String name) =>
      t('$name is coming out', '$name बाहिर आउँदै हुनुहुन्छ');
  String toldYouAreHere(String name) => t(
      "We told $name you're here", 'तपाईं आइपुग्नुभएको $nameलाई जानकारी दियौँ');
  String get theCustomer => t('the customer', 'ग्राहक');
  String get theCustomerStart => t('The customer', 'ग्राहक');
  String youArrivedAt(String time) =>
      t('You arrived at $time', 'तपाईं $time मा पुग्नुभयो');
  String cantReachIn(String name, int minutes) => t(
      "Can't reach $name? You can report it after $minutes more ${minutes == 1 ? 'minute' : 'minutes'}.",
      '$nameलाई भेट्न सकिएन? $minutes मिनेटपछि जानकारी दिन सक्नुहुन्छ।');
  String cantReach(String name) =>
      t("Can't reach $name?", '$nameलाई भेट्न सकिएन?');
  String get reportIt => t('Report it', 'जानकारी दिनुहोस्');
  String get foodGivenCash =>
      t('Food given, cash taken', 'खाना दिएँ, नगद लिएँ');
  String get foodGiven => t('Food given', 'खाना दिएँ');
  String get confirmDeliveredTitle =>
      t('Mark this order delivered?', 'यो अर्डर डेलिभर भयो?');
  String confirmDeliveredCash(String amount) => t(
      "Only confirm after you've handed over the food and collected $amount in cash.",
      'खाना बुझाएर $amount नगद लिइसकेपछि मात्र पुष्टि गर्नुहोस्।');
  String get confirmDeliveredOnline => t(
      "Only confirm after you've handed over the food.",
      'खाना बुझाइसकेपछि मात्र पुष्टि गर्नुहोस्।');
  String get markDelivered => t('Yes, delivered', 'हो, दिएँ');
  String get deliveredSuccess =>
      t('Delivered. Nice work!', 'डेलिभर भयो। राम्रो काम!');
  String get couldNotOpenMaps =>
      t("Couldn't open maps on this device.", 'यो उपकरणमा नक्सा खुलेन।');

  // Help
  String get callOffice => t('Call the office', 'अफिसमा फोन गर्नुहोस्');
  String get sendMessage => t('Send a message', 'सन्देश पठाउनुहोस्');
  String get callOrMessage =>
      t('Call the office or send a message', 'अफिसमा फोन वा सन्देश पठाउनुहोस्');
  String get messageOffice =>
      t('Send a message to the office', 'अफिसमा सन्देश पठाउनुहोस्');
  String get whatsInTheBag => t("What's in the bag", 'झोलामा के छ');
  String get giveBack =>
      t('Give this delivery back', 'यो डेलिभरी फिर्ता दिनुहोस्');
  String get giveBackHint =>
      t('Another rider can take it', 'अर्को राइडरले लिन सक्नुहुन्छ');
  String get releaseTitle =>
      t('Give this delivery back?', 'यो डेलिभरी फिर्ता दिने?');
  String get releaseMessage => t(
      'Another rider will be able to take it. Only do this before you collect the food.',
      'अर्को राइडरले लिन सक्नेछन्। खाना लिनुअघि मात्र यसो गर्नुहोस्।');
  String get releaseConfirm => t('Give back', 'फिर्ता दिनुहोस्');
  String get releasedSuccess =>
      t('Delivery given back', 'डेलिभरी फिर्ता दिइयो');

  // Location notification (tracking)
  String get sharingLocationTitle =>
      t('Sharing your location', 'तपाईंको लोकेसन सेयर हुँदैछ');
  String get sharingLocationText => t(
      'The customer can follow this delivery. Stops when it is done.',
      'ग्राहकले यो डेलिभरी हेर्न सक्छन्। सकिएपछि रोकिन्छ।');
  String get sharingLocationChannel => t('Delivery location', 'डेलिभरी लोकेसन');

  // Money
  String get earnedToday => t('You earned today', 'आजको कमाइ');
  String deliveriesCount(int n) =>
      t(n == 1 ? '1 delivery' : '$n deliveries', '$n डेलिभरी');
  String earnedLine(int today, String week) => t(
      '${today == 0 ? 'No deliveries yet' : deliveriesCount(today)}. $week in the last 7 days.',
      '${today == 0 ? 'अहिलेसम्म डेलिभरी छैन' : '$today डेलिभरी'}। पछिल्लो 7 दिनमा $week।');
  String get today => t('Today', 'आज');
  String get cashYouHold => t('Cash you are holding', 'तपाईंसँग भएको नगद');
  String get handItIn => t('Hand it in', 'बुझाउनुहोस्');
  String holdUpTo(String limit) =>
      t('You can hold up to $limit.', 'बढीमा $limit राख्न सक्नुहुन्छ।');
  String get cashLimitHit => t(
      'Limit reached. Hand over cash to take cash orders again.',
      'सीमा पुग्यो। नगद अर्डर फेरि लिन नगद बुझाउनुहोस्।');
  String get cashNearLimit => t('Close to your limit. Hand over cash soon.',
      'सीमा नजिक छ। छिट्टै नगद बुझाउनुहोस्।');
  String pendingSettlement(String amount) =>
      t('$amount waiting for confirmation', '$amount पुष्टिको प्रतीक्षामा');
  String get settleTitle => t('Hand over cash', 'नगद बुझाउनुहोस्');
  String get settleBody => t(
      'Give the cash to the Khaja Attariya office, then send a request here. The team confirms it.',
      'खाजा अत्तरियाको कार्यालयमा नगद बुझाएर यहाँबाट अनुरोध पठाउनुहोस्। टोलीले पुष्टि गर्नेछ।');
  String get settleAmount => t('Amount', 'रकम');
  String settleAmountHelper(String max) =>
      t('You can hand over up to $max', 'तपाईं बढीमा $max बुझाउन सक्नुहुन्छ');
  String get settleNote => t('Note (optional)', 'टिप्पणी (ऐच्छिक)');
  String get settleNoteField => t('Note', 'टिप्पणी');
  String get settleNoteHint =>
      t('e.g. Handed to office on Monday', 'जस्तै: सोमबार कार्यालयमा बुझाएँ');
  String get settleSubmit => t('Send request', 'अनुरोध पठाउनुहोस्');
  String get settleSuccess => t(
      'Request sent. It counts once the team confirms it.',
      'अनुरोध पठाइयो। टोलीले पुष्टि गरेपछि गनिन्छ।');
  String get amountMustBePositive =>
      t('Enter an amount above 0', '० भन्दा बढी रकम लेख्नुहोस्');
  String get nothingToSettle =>
      t('No cash to hand over right now.', 'अहिले बुझाउनुपर्ने नगद छैन।');
  String get noDeliveriesToday => t('Each delivery you finish shows here.',
      'तपाईंले सकेको हरेक डेलिभरी यहाँ देखिन्छ।');

  // Before today
  String get beforeToday => t('Everything before today', 'आजभन्दा अघिका सबै');
  String get beforeTodayShort => t('Before today', 'आजभन्दा अघि');
  String get beforeTodayHint => t(
      'Deliveries, earnings and cash handed in', 'डेलिभरी, कमाइ र बुझाएको नगद');
  String get earnings => t('Earnings', 'कमाइ');
  String get cash => t('Cash', 'नगद');
  String earnedInAll(String amount, int deliveries) => t(
      '$amount from ${deliveriesCount(deliveries)} in all',
      'जम्मा $deliveries डेलिभरीबाट $amount');
  String get paid => t('Paid', 'भुक्तानी भयो');
  String get pending => t('Pending', 'बाँकी');
  String get noEarningsTitle => t('No earnings yet', 'अहिलेसम्म कमाइ छैन');
  String get noEarningsBody => t(
      'Deliveries you finished before today show up here.',
      'आजभन्दा अघि सकेका डेलिभरी यहाँ देखिन्छन्।');
  String get entryCollected => t('Cash collected', 'नगद उठाइयो');
  String get entrySettlement => t('Handed over', 'नगद बुझाइयो');
  String get statusConfirmed => t('Confirmed', 'पुष्टि भयो');
  String get statusRejected => t('Rejected', 'अस्वीकृत');
  String get noLedgerTitle => t('No cash yet', 'अहिलेसम्म नगद छैन');
  String get noLedgerBody => t(
      'Cash from cash-on-delivery orders shows up here.',
      'नगद भुक्तानी अर्डरको नगद यहाँ देखिन्छ।');

  // Account and vehicle
  String get yourAccount => t('Your account', 'तपाईंको खाता');
  String get yourAccountHint => t('Login and about this app', 'लग इन र एपबारे');
  String get vehicleTitle => t('Your vehicle', 'तपाईंको सवारी');
  String get vehicleType => t('Vehicle type', 'सवारीको प्रकार');
  String get vehicleNumber => t('Vehicle number', 'सवारी नम्बर');
  String get vehicleNumberOptional =>
      t('Vehicle number (optional)', 'सवारी नम्बर (ऐच्छिक)');
  String get vehicleNumberHint => t('e.g. SE 1 PA 2345', 'जस्तै: से १ प २३४५');
  String get vehicleNumberBicycleHelper =>
      t('Not needed for a bicycle', 'साइकलका लागि आवश्यक छैन');
  String get vehicleMotorcycle => t('Motorcycle', 'मोटरसाइकल');
  String get vehicleScooter => t('Scooter', 'स्कुटर');
  String get vehicleBicycle => t('Bicycle', 'साइकल');
  String get vehicleCar => t('Car', 'कार');
  String get vehicleOther => t('Other', 'अन्य');
  String vehicleTypeLabel(String type) => switch (type) {
        'motorcycle' => vehicleMotorcycle,
        'scooter' => vehicleScooter,
        'bicycle' => vehicleBicycle,
        'car' => vehicleCar,
        _ => vehicleOther,
      };
  String get registerTitle =>
      t('Deliver with Khaja Attariya', 'खाजा अत्तरियासँग डेलिभरी गर्नुहोस्');
  String get registerBody => t(
      'Tell us about your vehicle. Our team approves new riders before their first delivery.',
      'आफ्नो सवारीबारे बताउनुहोस्। पहिलो डेलिभरीअघि हाम्रो टोलीले नयाँ राइडर स्वीकृत गर्छ।');
  String get submitForApproval =>
      t('Submit for approval', 'स्वीकृतिका लागि पेश गर्नुहोस्');
  String get updateDetails => t('Update details', 'विवरण अपडेट गर्नुहोस्');
  String get editVehicle => t('Edit vehicle', 'सवारी सम्पादन');
  String get registeredSuccess => t(
      "Submitted. You can go online once you're approved.",
      'पेश भयो। स्वीकृत भएपछि अनलाइन हुन सक्नुहुन्छ।');
  String get vehicleUpdated =>
      t('Vehicle details updated', 'सवारीको विवरण अपडेट भयो');
  String get notAdded => t('Not added', 'थपिएको छैन');
  String get logoutConfirmBody => t(
      "You won't get deliveries until you log in again.",
      'फेरि लग इन नगरेसम्म डेलिभरी पाउनुहुने छैन।');
}
