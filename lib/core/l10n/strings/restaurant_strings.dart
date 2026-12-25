import '../localized_strings.dart';

/// Restaurant dashboard, menu, hours, analytics, registration.
class RestaurantStrings extends LocalizedStrings {
  const RestaurantStrings(super.isNe);

  // Dashboard shell
  String get dashboardTitle =>
      t('Restaurant dashboard', 'रेस्टुरेन्ट ड्यासबोर्ड');
  String get navOrders => t('Orders', 'अर्डर');
  String get navMenu => t('Menu', 'मेनु');
  String get navSales => t('Sales', 'बिक्री');
  String get navShop => t('Shop', 'पसल');
  String get loginRequiredTitle =>
      t('Log in to your restaurant', 'आफ्नो रेस्टुरेन्टमा लग इन गर्नुहोस्');
  String get loginRequiredBody => t(
      'Use your restaurant owner account to see orders and your menu.',
      'अर्डर र मेनु हेर्न रेस्टुरेन्ट मालिकको खाताबाट लग इन गर्नुहोस्।');

  // Open, busy or closed
  String get open => t('Open', 'खुला');
  String get closed => t('Closed', 'बन्द');
  String busyFor(int minutes) =>
      t('Busy +$minutes min', 'व्यस्त +$minutes मिनेट');
  String get takingOrdersTitle =>
      t('Are you taking orders?', 'अर्डर लिँदै हुनुहुन्छ?');
  String get openHint =>
      t('Orders come in as usual', 'अर्डर सामान्य रूपमा आउँछन्');
  String get openButBusy => t('Open, but busy', 'खुला, तर व्यस्त');
  String get busyHint => t('Customers see a longer time for 2 hours',
      'ग्राहकले 2 घण्टासम्म लामो समय देख्छन्');
  String get closedForNow => t('Closed for now', 'अहिलेका लागि बन्द');
  String get closedHint => t('Nobody can order until you open again',
      'फेरि नखोलेसम्म कसैले अर्डर गर्न सक्दैन');
  String plusMinutes(int n) => t('+$n min', '+$n मिनेट');
  String get nowOpenToast => t("You're open. New orders can come in",
      'पसल खुला छ। नयाँ अर्डर आउन सक्छन्');
  String get nowBusyToast =>
      t('Customers now see a longer time', 'ग्राहकले अब लामो समय देख्छन्');
  String get nowClosedToast =>
      t("You're closed for new orders", 'नयाँ अर्डरका लागि बन्द गरियो');

  // Approval
  String get pendingTitle => t('Submitted — waiting for admin approval',
      'पेश गरियो — एडमिनको स्वीकृतिको प्रतीक्षामा');
  String get pendingBody => t(
      "Customers will see your restaurant once it's approved. Set up your menu and hours meanwhile.",
      'स्वीकृत भएपछि ग्राहकले तपाईंको रेस्टुरेन्ट देख्नेछन्। त्यतिन्जेल मेनु र खुल्ने समय मिलाउनुहोस्।');
  String get rejectedTitle =>
      t('Your restaurant is not live', 'तपाईंको रेस्टुरेन्ट अहिले देखिँदैन');
  String get rejectedBody => t(
      'Update your details in Shop, or contact support if you have questions.',
      'पसल पेजमा विवरण सुधार्नुहोस्, वा प्रश्न भए सहायतामा सम्पर्क गर्नुहोस्।');
  String rejectedNote(String note) =>
      t('Note from the admin: $note', 'एडमिनको नोट: $note');

  String get logoutConfirmMessage => t(
      "You won't see new orders on this device until you log in again.",
      'फेरि लग इन नगरेसम्म यो डिभाइसमा नयाँ अर्डर देखिँदैन।');

  // Orders page
  String get newOrders => t('New', 'नयाँ');
  String get inKitchen => t('In the kitchen', 'भान्सामा');
  String get waitingForRiderTitle => t('Waiting for the rider', 'राइडर कुर्दै');
  String get accept => t('Accept', 'स्वीकार गर्नुहोस्');
  String get cashPay => t('Cash', 'नगद');
  String get paidKhalti => t('Paid with Khalti', 'खल्तीबाट तिरेको');
  String get paidEsewa => t('Paid with eSewa', 'इसेवाबाट तिरेको');
  String get cantTakeIt => t("Can't take it", 'लिन सक्दिनँ');
  String acceptWithin(int minutes) =>
      t('Accept within $minutes min', '$minutes मिनेटभित्र स्वीकार गर्नुहोस्');
  String get acceptNow =>
      t('Accept now, time is up', 'समय सकियो, अहिले नै स्वीकार गर्नुहोस्');
  String get startCooking => t('Start', 'सुरु');
  String get foodReady => t('Ready', 'तयार भयो');
  String acceptedAgo(String waited) =>
      t('Accepted $waited ago', '$waited अघि स्वीकार');
  String cookingFor(String waited) =>
      t('Cooking for $waited', '$waitedदेखि पाक्दैछ');
  String readyFor(String waited) =>
      t('Ready for $waited, no rider yet', '$waitedदेखि तयार, राइडर छैन');
  String get riderComing =>
      t('A rider is coming to collect', 'राइडर लिन आउँदै हुनुहुन्छ');
  String riderNameComing(String name) =>
      t('$name is coming to collect', '$name लिन आउँदै हुनुहुन्छ');
  String get withRider => t('With the rider', 'राइडरसँग');
  String withRiderName(String name) => t('With $name', '$nameसँग');
  String get acceptedToast => t('Order accepted', 'अर्डर स्वीकार गरियो');
  String get rejectedToast =>
      t('The customer was told', 'ग्राहकलाई जानकारी दिइयो');
  String get cancelledToast => t('Order cancelled', 'अर्डर रद्द गरियो');
  String get preparingToast => t('Cooking started', 'पकाउन सुरु भयो');
  String get readyToast =>
      t('Ready. A rider will collect it', 'तयार भयो। राइडर लिन आउनुहुन्छ');
  String doneToday(int orders, String sales) => t(
      orders == 1
          ? 'Done today: 1 order, $sales'
          : 'Done today: $orders orders, $sales',
      'आज सकिएका: $orders अर्डर, $sales');
  String ordersAndSales(int orders, String sales) => t(
      orders == 1 ? '1 order, $sales' : '$orders orders, $sales',
      '$orders अर्डर, $sales');
  String get doneTodayTitle => t('Done today', 'आज सकिएका');
  String get orderDetailsAndPhones =>
      t('Phone numbers and details', 'फोन नम्बर र विवरण');
  String get openOrderHint =>
      t('Open order details', 'अर्डरको विवरण खोल्नुहोस्');
  String itemsCount(int n) =>
      n == 1 ? t('1 item', '1 परिकार') : t('$n items', '$n परिकार');
  String get emptyOrdersTitle =>
      t('No orders right now', 'अहिले कुनै अर्डर छैन');
  String get emptyOrdersBody => t(
      'New orders show up here by themselves. Keep the app open while you cook.',
      'नयाँ अर्डर यहाँ आफैं देखिन्छन्। पकाउँदा एप खुला राख्नुहोस्।');
  String get emptyClosedTitle => t("You're closed", 'तपाईंको पसल बन्द छ');
  String get emptyClosedBody => t('Nobody can order from you until you open.',
      'नखोलेसम्म कसैले तपाईंबाट अर्डर गर्न सक्दैन।');
  String get openNow => t('Open now', 'अहिले खोल्नुहोस्');
  String get noneNew => t('No new orders', 'नयाँ अर्डर छैन');
  String get noneInKitchen => t('Nothing in the kitchen', 'भान्सामा केही छैन');
  String get noneWaiting => t('Nothing is waiting', 'केही कुरिरहेको छैन');
  String get emptyDoneTitle =>
      t('No finished orders today', 'आज सकिएको अर्डर छैन');
  String get emptyDoneBody => t(
      "Today's delivered and cancelled orders show here.",
      'आजका डेलिभर र रद्द भएका अर्डर यहाँ देखिन्छन्।');

  // Timeline
  String get timelineTitle => t('Kitchen timeline', 'भान्साको टाइमलाइन');
  String get timelineSubtitle => t(
      'Time each active order has spent in every step. Tap a row to open the order.',
      'हरेक सक्रिय अर्डरले प्रत्येक चरणमा लगाएको समय। अर्डर खोल्न लाइनमा थिच्नुहोस्।');
  String get timelineEmptyTitle => t('No active orders', 'सक्रिय अर्डर छैन');
  String get timelineEmptyBody => t(
      'Orders in progress show their prep timeline here.',
      'चलिरहेका अर्डरको तयारी समय यहाँ देखिन्छ।');

  // Sales
  String get rangeToday => t('Today', 'आज');
  String get range7 => t('7 days', '7 दिन');
  String get range30 => t('30 days', '30 दिन');
  String ordersToday(int n) =>
      t(n == 1 ? '1 order today' : '$n orders today', 'आज $n अर्डर');
  String ordersInDays(int n, int days) => t(
      '${n == 1 ? '1 order' : '$n orders'} in the last $days days',
      'पछिल्लो $days दिनमा $n अर्डर');
  String get todayShort => t('Today', 'आज');
  String busiestLine(String hour) => t('Last 30 days: busiest around $hour.',
      'पछिल्लो 30 दिन: $hour बजेतिर सबैभन्दा व्यस्त।');
  String repeatLine(int back, int all) => t(
      '$back of $all customers came back.', '$all मध्ये $back ग्राहक फेरि आए।');
  String get bestSellers => t('Best sellers', 'धेरै बिक्ने');
  String get last30Days => t('Last 30 days', 'पछिल्लो 30 दिन');
  String get moreNumbers => t('More numbers', 'थप विवरण');
  String get moreNumbersHint => t(
      'Average order, cancelled, busy hours, cooking time',
      'औसत अर्डर, रद्द, व्यस्त समय, पकाउने समय');
  String get sendAsFile => t('Send as a file', 'फाइल पठाउनुहोस्');
  String exportSubject(String name) =>
      t('$name — sales export', '$name — बिक्री विवरण');
  String get exportNothing => t('Nothing to send yet', 'पठाउने विवरण अझै छैन');
  String salesChartLabel(String total) =>
      t('Sales by day, total $total', 'दिनअनुसार बिक्री, जम्मा $total');
  String get kpiAverageOrder => t('Average order', 'औसत अर्डर');
  String get kpiCancelled => t('Cancelled orders', 'रद्द भएका अर्डर');
  String get kpiCustomers => t('Customers', 'ग्राहक');
  String get kpiCameBack => t('Came back', 'फेरि आएका');
  String get chartRevenue =>
      t('Revenue, last 30 days', 'आम्दानी, पछिल्लो ३० दिन');
  String chartRevenueSemantics(String total) => t(
      'Revenue chart for the last 30 days, total $total',
      'पछिल्लो ३० दिनको आम्दानी चार्ट, जम्मा $total');
  String get chartPeakHours => t('Busiest hours', 'सबैभन्दा व्यस्त समय');
  String get chartPeakHoursHint =>
      t('Orders by hour of the day', 'दिनको घण्टा अनुसार अर्डर');
  String peakHourSemantics(int hour, int orders) => t(
      'Busiest at $hour:00 with $orders orders',
      '$hour:०० बजे सबैभन्दा व्यस्त, $orders अर्डर');
  String get chartOutcomes => t('Order outcomes', 'अर्डरको नतिजा');
  String get outcomeInProgress => t('In progress', 'चलिरहेका');
  String soldCount(int n) => t('$n sold', '$n बिक्री');
  String get noSalesBody => t('Charts fill in as orders are delivered.',
      'अर्डर डेलिभर हुँदै जाँदा चार्ट भरिँदै जान्छ।');
  String get notEnoughHistory => t('Not enough orders yet for deeper insights.',
      'थप विश्लेषणका लागि अझै पर्याप्त अर्डर छैनन्।');

  // Shop page
  String get willPayYou =>
      t('Khaja Attariya will pay you', 'खाजा अत्तरियाले तपाईंलाई दिनेछ');
  String payoutLine(int orders, String commission) => t(
      '${orders == 1 ? '1 order' : '$orders orders'}, after $commission commission',
      '$orders अर्डर, $commission कमिसन कटाएर');
  String get nothingToPay => t('Paid out up to today', 'आजसम्मको भुक्तानी भयो');
  String get offerPageHint => t(
      'One short line that customers see on your restaurant.',
      'ग्राहकले तपाईंको रेस्टुरेन्टमा देख्ने एउटा छोटो लाइन।');
  String get offerSaved => t('Offer saved', 'अफर सेभ भयो');
  String get offerRemoved => t('Offer removed', 'अफर हटाइयो');
  String get removeOffer => t('Remove the offer', 'अफर हटाउनुहोस्');
  String get payoutsPage => t('Your payouts', 'तपाईंको भुक्तानी');
  String get help => t('Help', 'सहायता');
  String get offerNone => t('No offer now', 'अहिले अफर छैन');
  String get yourAccount => t('Your account', 'तपाईंको खाता');
  String get yourAccountHint => t('Your name, phone and fingerprint login',
      'तपाईंको नाम, फोन र फिंगरप्रिन्ट लग इन');
  String hoursToday(String from, String to) =>
      t('Today $from to $to', 'आज $from देखि $to');
  String clock(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final time = minute == 0 ? '$h' : '$h:${minute.toString().padLeft(2, '0')}';
    final part = switch (hour) {
      >= 4 && < 12 => 'बिहान',
      >= 12 && < 17 => 'दिउँसो',
      >= 17 && < 20 => 'साँझ',
      _ => 'राति',
    };
    return t('$time ${hour < 12 ? 'AM' : 'PM'}', '$part $time');
  }

  String get hoursClosedToday => t('Closed today', 'आज बन्द');
  String get hoursUnset =>
      t('Not set, open at any time', 'राखिएको छैन, जुनसुकै बेला खुला');

  // Restaurant details form
  String get detailsTitle => t('Name, photo and address', 'नाम, फोटो र ठेगाना');
  String get detailsSubtitle => t('What customers see', 'ग्राहकले देख्ने कुरा');
  String get fieldRestaurantName => t('Restaurant name', 'रेस्टुरेन्टको नाम');
  String get hintRestaurantName => t('e.g. Khaja Ghar', 'जस्तै: खाजा घर');
  String get fieldCuisine => t('Cuisine', 'खानाको प्रकार');
  String get hintCuisine => t('e.g. Nepali, Momo', 'जस्तै: नेपाली, मम');
  String get cuisineHelper => t('Tap a suggestion or type your own',
      'सुझाव छान्नुहोस् वा आफैं लेख्नुहोस्');
  String get hintAddress => t('Street, tole, Attariya', 'सडक, टोल, अत्तरिया');
  String get fieldDeliveryTime =>
      t('Usual delivery time (minutes)', 'सामान्य डेलिभरी समय (मिनेट)');
  String get deliveryTimeHelper =>
      t('Between 5 and 240 minutes', '५ देखि २४० मिनेटसम्म');
  String get fieldOffer => t('Offer line (optional)', 'अफर (ऐच्छिक)');
  String get hintOffer =>
      t('e.g. 10% off momo on Fridays', 'जस्तै: शुक्रबार ममोमा १०% छुट');
  String get detailsSaved =>
      t('Restaurant details saved', 'रेस्टुरेन्टको विवरण सेभ भयो');

  /// Suggestions are stored in English so data stays consistent.
  static const cuisineSuggestions = [
    'Nepali',
    'Thakali',
    'Newari',
    'Momo',
    'Indian',
    'Chinese',
    'Fast food',
    'Bakery',
    'Sweets',
    'Cafe',
  ];

  String cuisineLabel(String key) => switch (key) {
        'Nepali' => t('Nepali', 'नेपाली'),
        'Thakali' => t('Thakali', 'थकाली'),
        'Newari' => t('Newari', 'नेवारी'),
        'Momo' => t('Momo', 'मम'),
        'Indian' => t('Indian', 'भारतीय'),
        'Chinese' => t('Chinese', 'चाइनिज'),
        'Fast food' => t('Fast food', 'फास्ट फुड'),
        'Bakery' => t('Bakery', 'बेकरी'),
        'Sweets' => t('Sweets', 'मिठाई'),
        'Cafe' => t('Cafe', 'क्याफे'),
        _ => key,
      };

  // Photo upload
  String get logoLabel => t('Logo or cover photo', 'लोगो वा कभर फोटो');
  String get photoHelper =>
      t('JPG, PNG or WebP, up to 1 MB', 'JPG, PNG वा WebP, बढीमा १ MB');
  String get uploadPhoto => t('Upload photo', 'फोटो अपलोड गर्नुहोस्');
  String get changePhoto => t('Change photo', 'फोटो बदल्नुहोस्');
  String get removePhoto => t('Remove photo', 'फोटो हटाउनुहोस्');
  String get photoUploaded => t('Photo uploaded', 'फोटो अपलोड भयो');

  // Registration
  String get registerTitle =>
      t('Set up your restaurant', 'आफ्नो रेस्टुरेन्ट सेटअप गर्नुहोस्');
  String get registerSubtitle => t(
      'Tell us about your place. Our team checks every restaurant before customers can see it.',
      'आफ्नो ठाउँबारे बताउनुहोस्। ग्राहकले देख्नुअघि हाम्रो टोलीले हरेक रेस्टुरेन्ट जाँच गर्छ।');
  String get registerSubmit =>
      t('Submit for approval', 'स्वीकृतिका लागि पेश गर्नुहोस्');
  String get nextStepsTitle => t('What happens next', 'अब के हुन्छ');
  String get nextStep1 =>
      t('You submit your details', 'तपाईं विवरण पेश गर्नुहुन्छ');
  String get nextStep2 =>
      t('An admin reviews and approves', 'एडमिनले जाँचेर स्वीकृत गर्छन्');
  String get nextStep3 => t('You add your menu and start taking orders',
      'मेनु थपेर अर्डर लिन सुरु गर्नुहुन्छ');
  String get registerSubmitted => t('Submitted — waiting for admin approval',
      'पेश गरियो — एडमिनको स्वीकृतिको प्रतीक्षामा');

  // Menu management
  String get menuTitle => t('Menu', 'मेनु');
  String get searchDishes => t('Search your dishes', 'आफ्ना परिकार खोज्नुहोस्');
  String get addDish => t('Add dish', 'परिकार थप्नुहोस्');
  String get emptyMenuTitle =>
      t('Add your first dish', 'पहिलो परिकार थप्नुहोस्');
  String get emptyMenuBody => t(
      'Start with your bestsellers. Good photos and clear prices help customers decide.',
      'धेरै बिक्ने परिकारबाट सुरु गर्नुहोस्। राम्रो फोटो र स्पष्ट मूल्यले ग्राहकलाई छान्न सजिलो हुन्छ।');
  String noSearchResults(String q) =>
      t('No dishes match "$q"', '"$q" सँग मिल्ने परिकार छैन');
  String get otherDishes => t('Other dishes', 'अन्य परिकार');
  String get hiddenFromCustomers =>
      t('Hidden from customers', 'ग्राहकले देख्दैनन्');
  String availabilitySemantics(String name, bool isAvailable) => isAvailable
      ? t('$name is available. Double tap to hide it.',
          '$name उपलब्ध छ। लुकाउन दुई पटक थिच्नुहोस्।')
      : t('$name is hidden. Double tap to show it.',
          '$name लुकाइएको छ। देखाउन दुई पटक थिच्नुहोस्।');
  String nowAvailable(String name) =>
      t('$name is back on the menu', '$name फेरि मेनुमा छ');
  String nowHidden(String name) =>
      t('$name is hidden from customers', '$name ग्राहकबाट लुकाइयो');
  String get veg => t('Veg', 'शाकाहारी');
  String get nonVeg => t('Non-veg', 'मांसाहारी');
  String get editDish => t('Edit dish', 'परिकार सम्पादन');
  String get deleteDish => t('Delete dish', 'परिकार मेटाउनुहोस्');
  String deleteDishTitle(String name) => t('Delete $name?', '$name मेटाउने?');
  String get deleteDishMessage => t(
      'It will be removed from your menu for good. To take it off for a while, hide it instead.',
      'यो मेनुबाट सधैंका लागि हट्नेछ। केही समयका लागि मात्र हटाउन लुकाउनुहोस्।');
  String get dishDeleted => t('Dish deleted', 'परिकार मेटाइयो');
  String get dishInUseTitle =>
      t("This dish can't be deleted", 'यो परिकार मेटाउन मिल्दैन');
  String get dishInUseMessage => t(
      'It is part of past orders. Hide it from the menu instead — customers will no longer see it.',
      'यो पुराना अर्डरमा समावेश छ। बरु मेनुबाट लुकाउनुहोस् — ग्राहकले अब देख्ने छैनन्।');
  String get hideFromMenu => t('Hide from menu', 'मेनुबाट लुकाउनुहोस्');

  // Dish form
  String get newDishTitle => t('New dish', 'नयाँ परिकार');
  String get editDishTitle => t('Edit dish', 'परिकार सम्पादन');
  String get dishPhoto => t('Dish photo', 'परिकारको फोटो');
  String get dishPhotoHelper => t(
      'A clear, well-lit photo sells more. JPG, PNG or WebP, up to 1 MB.',
      'सफा, उज्यालो फोटोले बढी बिक्री हुन्छ। JPG, PNG वा WebP, बढीमा १ MB।');
  String get fieldDishName => t('Dish name', 'परिकारको नाम');
  String get hintDishName =>
      t('e.g. Chicken steam momo', 'जस्तै: चिकेन स्टिम मम');
  String get fieldDescription => t('Description (optional)', 'विवरण (ऐच्छिक)');
  String get fieldDescriptionShort => t('Description', 'विवरण');
  String get hintDescription => t('What is in it, portion size, spice level',
      'के-के छ, कति मात्रा, कति पिरो');
  String get fieldPriceRs => t('Price (Rs)', 'मूल्य (रु)');
  String get fieldCategory => t('Category', 'वर्ग');
  String get noCategory => t('No category', 'वर्ग छैन');
  String get fieldVeg => t('Vegetarian', 'शाकाहारी');
  String get vegHelper => t('Shows a green veg mark to customers',
      'ग्राहकलाई हरियो शाकाहारी चिनो देखिन्छ');
  String get fieldDishOffer => t('Offer tag (optional)', 'अफर ट्याग (ऐच्छिक)');
  String get fieldDishOfferShort => t('Offer tag', 'अफर ट्याग');
  String get hintDishOffer =>
      t('e.g. Bestseller, 10% off', 'जस्तै: बेस्टसेलर, १०% छुट');
  String get addToMenu => t('Add to menu', 'मेनुमा थप्नुहोस्');
  String get dishAdded => t('Dish added to your menu', 'परिकार मेनुमा थपियो');
  String get dishUpdated => t('Dish updated', 'परिकार अपडेट भयो');
  String get offerField => t('Offer', 'अफर');

  // Opening hours
  String get hoursTitle => t('Opening hours', 'खुल्ने समय');
  String get hoursSubtitle => t('Customers see these times on your page',
      'ग्राहकले यो समय तपाईंको पेजमा देख्छन्');
  String weekday(int weekday) => switch (weekday) {
        1 => t('Monday', 'सोमबार'),
        2 => t('Tuesday', 'मंगलबार'),
        3 => t('Wednesday', 'बुधबार'),
        4 => t('Thursday', 'बिहीबार'),
        5 => t('Friday', 'शुक्रबार'),
        6 => t('Saturday', 'शनिबार'),
        _ => t('Sunday', 'आइतबार'),
      };
  String get opensAt => t('Opens', 'खुल्छ');
  String get closesAt => t('Closes', 'बन्द हुन्छ');
  String get closedAllDay => t('Closed all day', 'दिनभर बन्द');
  String get copyMondayToAll =>
      t('Copy Monday to all days', 'सोमबारको समय सबै दिनमा राख्नुहोस्');
  String get mondayCopied =>
      t("Monday's hours copied to every day", 'सोमबारको समय सबै दिनमा राखियो');
  String closeBeforeOpen(String day) => t(
      '$day: opening and closing time cannot be the same',
      '$day: खुल्ने र बन्द हुने समय एउटै हुन सक्दैन');
  String get closeBeforeOpenShort => t(
      'Opening and closing time cannot be the same',
      'खुल्ने र बन्द हुने समय एउटै हुन सक्दैन');
  String get hoursSaved => t('Opening hours saved', 'खुल्ने समय सेभ भयो');
  String get hoursNotSaved => t(
      'These hours are not saved yet, so customers can order at any time. Check them and tap Save hours.',
      'यो समय अझै सेभ भएको छैन, त्यसैले ग्राहकले जुनसुकै बेला अर्डर गर्न सक्छन्। जाँचेर समय सेभ गर्नुहोस्।');
  String get saveHours => t('Save hours', 'समय सेभ गर्नुहोस्');
  String changeOpenTime(String day) =>
      t('Change opening time for $day', '$day को खुल्ने समय बदल्नुहोस्');
  String changeCloseTime(String day) =>
      t('Change closing time for $day', '$day को बन्द हुने समय बदल्नुहोस्');
  String dayOpenSwitch(String day) => t('$day open', '$day खुला');
  String get unsavedChanges =>
      t('You have unsaved changes', 'सेभ नगरिएका परिवर्तन छन्');
}
