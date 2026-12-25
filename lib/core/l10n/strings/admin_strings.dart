import '../localized_strings.dart';

class AdminStrings extends LocalizedStrings {
  const AdminStrings(super.isNe);

  String get refresh => t('Refresh', 'रिफ्रेस गर्नुहोस्');

  String get tabMoney => t('Money', 'पैसा');
  String get tabPeople => t('People', 'मानिस');
  String get tabMore => t('More', 'थप');

  String get navToday => t('Today', 'आज');
  String get navOrders => t('Orders', 'अर्डर');
  String get navRefunds => t('Refunds', 'रिफन्ड');
  String get navRiderCash => t('Rider cash', 'राइडरको नगद');
  String get navCash => t('Cash', 'नगद');
  String get navPayouts => t('Payouts', 'भुक्तानी');
  String get navRestaurants => t('Restaurants', 'रेस्टुरेन्ट');
  String get navRiders => t('Riders', 'राइडर');
  String get navEveryone => t('Everyone', 'सबै जना');
  String get navHelp => t('Customer help', 'ग्राहक सहायता');
  String get navCoupons => t('Coupons', 'कुपन');
  String get navFees => t('Payments and fees', 'भुक्तानी र शुल्क');
  String get navVersion => t('App version and terms', 'एप संस्करण र सर्त');
  String get navAudit => t('Who changed what', 'कसले के बदल्यो');
  String get navAccount => t('Your account', 'तपाईंको खाता');
  String get allAccountSettings =>
      t('Login, help and terms', 'लग इन, सहायता र सर्तहरू');

  String get finished => t('Finished', 'सकिएका');
  String get wantToJoin => t('Want to join', 'जोडिन चाहन्छन्');
  String get onTheApp => t('On the app', 'एपमा भएका');
  String get turnedDown => t('Said no', 'अस्वीकार गरिएका');
  String saidNoAsked(String date) =>
      t('Said no. Asked $date', 'अस्वीकार। $date मा मागिएको');

  String get all => t('All', 'सबै');
  String get unknown => t('Unknown', 'थाहा छैन');
  String get noPhone => t('No phone', 'फोन छैन');
  String get approve => t('Approve', 'स्वीकृत');
  String get reject => t('Say no', 'अस्वीकार');
  String get approved => t('Approved', 'स्वीकृत');
  String get pending => t('Pending', 'बाँकी');
  String get active => t('Active', 'सक्रिय');
  String get inactive => t('Inactive', 'निष्क्रिय');
  String get noResults => t('No matches', 'मिल्दो केही भेटिएन');
  String get noResultsHint => t(
      'Try another search or filter.', 'अर्को खोज वा फिल्टर प्रयास गर्नुहोस्।');
  String get notePrompt => t('Reason', 'कारण');
  String get noteHint => t('Tell them what to fix, e.g. menu photos missing',
      'के सुधार्नुपर्छ लेख्नुहोस्, जस्तै मेनु फोटो छैन');
  String get noteHelper =>
      t('Shared with the applicant.', 'आवेदकलाई देखाइन्छ।');
  String rejectedNote(String note) =>
      t('You said: $note', 'तपाईंको जवाफ: $note');
  String get actionDone => t('Done', 'भयो');

  String numOrders(int n) => t(n == 1 ? 'order' : 'orders', 'अर्डर');
  String get numDelivered => t('delivered', 'डेलिभर');
  String numRestaurants(int n) =>
      t(n == 1 ? 'restaurant' : 'restaurants', 'रेस्टुरेन्ट');
  String numRidersOnline(int n) =>
      t(n == 1 ? 'rider online' : 'riders online', 'राइडर अनलाइन');
  String get waitingForYou => t('Waiting for you', 'तपाईंको निर्णय कुर्दै');
  String get nothingWaiting => t('Nothing is waiting for you right now.',
      'अहिले तपाईंको निर्णय कुर्ने केही छैन।');
  String restaurantsJoining(int n) => t(
      n == 1 ? 'restaurant wants to join' : 'restaurants want to join',
      'रेस्टुरेन्ट जोडिन चाहन्छन्');
  String ridersJoining(int n) => t(
      n == 1 ? 'rider wants to join' : 'riders want to join',
      'राइडर जोडिन चाहन्छन्');
  String refundsToDecide(int n) =>
      t(n == 1 ? 'refund to decide' : 'refunds to decide', 'रिफन्ड निर्णय');
  String cashHandedIn(int n, String amount) => t(
      n == 1 ? 'rider handed in $amount' : 'riders handed in $amount',
      'राइडरले $amount बुझाए');
  String customersNeedHelp(int n) => t(
      n == 1 ? 'customer needs help' : 'customers need help',
      'ग्राहकलाई सहायता चाहियो');
  String get ordersNow => t('Orders right now', 'अहिलेका अर्डर');
  String get noOrdersNow =>
      t('No orders are running.', 'अहिले कुनै अर्डर चलिरहेको छैन।');
  String allRunning(int n) =>
      t('See all $n running orders', 'चलिरहेका सबै $n अर्डर हेर्नुहोस्');

  /// Where a running order is, in one or two words.
  String orderStep(String status) => switch (status) {
        'pending' => t('New', 'नयाँ'),
        'confirmed' => t('Accepted', 'स्वीकार भयो'),
        'preparing' => t('Cooking', 'पाक्दैछ'),
        'ready' => t('No rider yet', 'राइडर छैन'),
        'assigned' => t('Rider is coming', 'राइडर आउँदैछ'),
        _ => t('On the way', 'बाटोमा'),
      };

  String get searchUsers =>
      t('Search by name or phone', 'नाम वा फोनबाट खोज्नुहोस्');
  String get roleCustomer => t('Customer', 'ग्राहक');
  String get roleRestaurant => t('Restaurant', 'रेस्टुरेन्ट');
  String get roleRider => t('Rider', 'राइडर');
  String get roleAdmin => t('Admin', 'एडमिन');
  String get rolesCustomers => t('Customers', 'ग्राहक');
  String get rolesRestaurants => t('Restaurants', 'रेस्टुरेन्ट');
  String get rolesRiders => t('Riders', 'राइडर');
  String get rolesAdmins => t('Admins', 'एडमिन');
  String get banned => t('Banned', 'प्रतिबन्धित');
  String get ban => t('Ban', 'प्रतिबन्ध');
  String get unban => t('Unban', 'प्रतिबन्ध हटाउनुहोस्');
  String get you => t('You', 'तपाईं');
  String banTitle(String name) => t('Ban $name?', '$name लाई प्रतिबन्ध गर्ने?');
  String get banMessage => t(
      'They will be signed out and cannot use the app until you unban them.',
      'उहाँ लग आउट हुनुहुनेछ र प्रतिबन्ध नहटाएसम्म एप चलाउन सक्नुहुने छैन।');
  String unbanTitle(String name) =>
      t('Unban $name?', '$name को प्रतिबन्ध हटाउने?');
  String get unbanMessage => t('They can sign in and use the app again.',
      'उहाँ फेरि लग इन गरेर एप चलाउन सक्नुहुन्छ।');
  String get userBanned => t('User banned', 'प्रयोगकर्ता प्रतिबन्धित भयो');
  String get userUnbanned =>
      t('User can sign in again', 'प्रयोगकर्ता फेरि लग इन गर्न सक्नुहुन्छ');
  String get usersEmpty => t('No users yet', 'अहिलेसम्म प्रयोगकर्ता छैनन्');
  String usersCappedHint(int n) => t(
      'Showing the newest $n. Search by name or phone to find others.',
      'नयाँ $n जना देखाइएको छ। अरूलाई नाम वा फोनले खोज्नुहोस्।');
  String joined(String date) => t('Joined $date', '$date मा जोडिएको');

  String get restaurantsPendingEmptyHint => t(
      'New sign-ups will appear here for review.',
      'नयाँ दर्ता समीक्षाका लागि यहाँ देखिन्छन्।');
  String get restaurantsEmpty =>
      t('No restaurants on the app yet', 'एपमा अहिलेसम्म रेस्टुरेन्ट छैन');
  String owner(String name) => t('Owner: $name', 'मालिक: $name');
  String get open => t('Open', 'खुला');
  String get closedNow => t('Closed now', 'अहिले बन्द');
  String get hidden => t('Hidden from customers', 'ग्राहकबाट लुकाइएको');
  String get shownFirst => t('Shown first on Home', 'गृहपृष्ठमा पहिले');
  String get showFirst => t('Show first on Home', 'गृहपृष्ठमा पहिले देखाउने');
  String get customersSeeIt =>
      t('Customers can see it', 'ग्राहकले देख्न सक्छन्');
  String approveRestaurantTitle(String name) =>
      t('Approve $name?', '$name स्वीकृत गर्ने?');
  String get approveRestaurantMessage => t(
      'It will go live for customers right away.',
      'यो तुरुन्तै ग्राहकहरूलाई देखिनेछ।');
  String rejectRestaurantTitle(String name) =>
      t('Say no to $name', '$name लाई अस्वीकार');
  String deactivateTitle(String name) => t('Hide $name?', '$name लुकाउने?');
  String get deactivateMessage => t(
      'It will be hidden from customers and cannot take new orders.',
      'यो ग्राहकबाट लुकाइनेछ र नयाँ अर्डर लिन सक्दैन।');
  String get hide => t('Hide', 'लुकाउनुहोस्');
  String get restaurantApproved =>
      t('Restaurant approved', 'रेस्टुरेन्ट स्वीकृत भयो');
  String get restaurantRejected =>
      t('Your answer was sent to them', 'तपाईंको जवाफ उहाँलाई पठाइयो');
  String get restaurantDeactivated =>
      t('Restaurant hidden', 'रेस्टुरेन्ट लुकाइयो');
  String get restaurantReactivated =>
      t('Customers can see it again', 'ग्राहकले फेरि देख्न सक्छन्');
  String get featuredOn =>
      t('Now shown first on Home', 'अब गृहपृष्ठमा पहिले देखिन्छ');
  String get featuredOff => t('No longer shown first', 'अब पहिले देखिँदैन');

  String get ridersPendingEmptyHint => t(
      'Rider sign-ups will appear here for review.',
      'राइडर दर्ता समीक्षाका लागि यहाँ देखिन्छन्।');
  String get ridersEmpty =>
      t('No riders on the app yet', 'एपमा अहिलेसम्म राइडर छैनन्');
  String get online => t('Online', 'अनलाइन');
  String get offline => t('Offline', 'अफलाइन');
  String deliveries(int n) => t('$n deliveries', '$n डेलिभरी');
  String holds(String amount) => t('Holds $amount', 'हातमा $amount');
  String get cashHeld => t('Cash in hand', 'हातमा नगद');
  String get deliveriesDone => t('Deliveries', 'डेलिभरी');
  String get vehicleLabel => t('Vehicle', 'सवारी');
  String get overCashLimit =>
      t('Holds more cash than allowed', 'सीमाभन्दा बढी नगद छ');
  String vehicle(String type) => switch (type) {
        'motorcycle' => t('Motorcycle', 'मोटरसाइकल'),
        'scooter' => t('Scooter', 'स्कुटर'),
        'bicycle' => t('Bicycle', 'साइकल'),
        'car' => t('Car', 'कार'),
        _ => t('Other vehicle', 'अन्य सवारी'),
      };
  String approveRiderTitle(String name) =>
      t('Approve $name?', '$name स्वीकृत गर्ने?');
  String get approveRiderMessage => t('They can go online and take deliveries.',
      'उहाँ अनलाइन भएर डेलिभरी लिन सक्नुहुन्छ।');
  String rejectRiderTitle(String name) =>
      t('Say no to $name', '$name लाई अस्वीकार');
  String get riderApproved => t('Rider approved', 'राइडर स्वीकृत भयो');
  String get riderRejected =>
      t('Your answer was sent to them', 'तपाईंको जवाफ उहाँलाई पठाइयो');

  String get searchOrders =>
      t('Order code, e.g. A1B2C3D4', 'अर्डर कोड, जस्तै A1B2C3D4');
  String get running => t('Running', 'चलिरहेका');
  String get deliveredTab => t('Delivered', 'डेलिभर');
  String get cancelledTab => t('Cancelled', 'रद्द');
  String get ordersEmptyHint => t(
      'Orders appear here as soon as customers check out.',
      'ग्राहकले अर्डर गर्नेबित्तिकै यहाँ देखिन्छ।');
  String get noDelivered =>
      t('No delivered orders yet', 'अहिलेसम्म डेलिभर भएको अर्डर छैन');
  String get noCancelled => t('No cancelled orders', 'रद्द भएको अर्डर छैन');
  String get latestOrdersOnly => t('Only the latest 100 orders are shown here.',
      'यहाँ पछिल्ला १०० अर्डर मात्र देखिन्छन्।');
  String waitingForRider(int n, String waited) => t(
      n == 1
          ? 'One order has no rider yet, $waited after it was placed'
          : '$n orders have no rider yet, the oldest $waited after it was placed',
      n == 1
          ? 'अर्डर भएको $waited भयो, अझै राइडर छैन'
          : '$n अर्डरमा राइडर छैन, सबैभन्दा पुरानो $waited अघिको');
  String ridersOnlineNow(int n) => switch (n) {
        0 => t('No rider is online. Open the riders to call one.',
            'कुनै राइडर अनलाइन छैन। फोन गर्न राइडर खोल्नुहोस्।'),
        1 => t('$n rider is online. Open the riders to call them.',
            '$n राइडर अनलाइन छ। फोन गर्न राइडर खोल्नुहोस्।'),
        _ => t('$n riders are online. Open the riders to call one.',
            '$n राइडर अनलाइन छन्। फोन गर्न राइडर खोल्नुहोस्।'),
      };
  String customerLine(String name) => t('for $name', '$name का लागि');

  String get newCoupon => t('New coupon', 'नयाँ कुपन');
  String get editCoupon => t('Edit coupon', 'कुपन सम्पादन');
  String get couponsEmpty => t('No coupons yet', 'अहिलेसम्म कुपन छैन');
  String get couponsEmptyHint =>
      t('Create a code to run a promotion.', 'प्रचारका लागि कोड बनाउनुहोस्।');
  String percentOff(String v) => t('$v% off', '$v% छुट');
  String amountOff(String v) => t('$v off', '$v छुट');
  String upTo(String v) => t('up to $v', 'बढीमा $v');
  String minOrder(String v) => t('Min order $v', 'न्यूनतम अर्डर $v');
  String usage(int used, int? max) => max == null
      ? t('$used used', '$used पटक प्रयोग')
      : t('$used / $max used', '$used / $max प्रयोग');
  String validUntil(String d) => t('Until $d', '$d सम्म');
  String startsOn(String d) => t('Starts $d', '$d देखि सुरु');
  String get noExpiry => t('No end date', 'अन्तिम मिति छैन');
  String get couponLive => t('Running', 'चलिरहेको');
  String couponsRunning(int n) => n == 0
      ? t('None running', 'कुनै चलिरहेको छैन')
      : t('$n running', '$n चलिरहेका');
  String get couponPaused => t('Paused', 'रोकिएको');
  String get couponExpired => t('Expired', 'म्याद सकियो');
  String get couponScheduled => t('Scheduled', 'तालिकामा');
  String get couponUsedUp => t('Used up', 'सबै प्रयोग भयो');
  String get couponEnabled => t('Coupon is live', 'कुपन चालु भयो');
  String get couponDisabled => t('Coupon paused', 'कुपन रोकियो');
  String get couponSaved => t('Coupon saved', 'कुपन सेभ भयो');
  String get toggleCoupon => t('Coupon on or off', 'कुपन खोल्ने वा बन्द गर्ने');
  String get fieldCode => t('Code', 'कोड');
  String get codeHelper => t('4–20 letters or numbers, e.g. DASHAIN25',
      '४–२० अक्षर वा अंक, जस्तै DASHAIN25');
  String get codeInvalid => t('Use 4–20 capital letters or numbers only',
      '४–२० वटा ठूला अक्षर वा अंक मात्र प्रयोग गर्नुहोस्');
  String get discountType => t('Discount type', 'छुटको प्रकार');
  String get typePercent => t('Percent', 'प्रतिशत');
  String get typeFixed => t('Fixed amount', 'निश्चित रकम');
  String get fieldPercent => t('Discount (%)', 'छुट (%)');
  String get fieldAmount => t('Discount amount (Rs)', 'छुट रकम (रु)');
  String get percentRange => t('Enter 1 to 100', '१ देखि १०० सम्म लेख्नुहोस्');
  String get amountRange => t(
      'Enter more than 0, up to 10,000', '० भन्दा बढी, १०,००० सम्म लेख्नुहोस्');
  String get fieldMinOrder => t('Minimum order (Rs)', 'न्यूनतम अर्डर (रु)');
  String get fieldMaxDiscount => t('Maximum discount (Rs)', 'अधिकतम छुट (रु)');
  String get optionalHelper => t('Optional — leave empty for no limit',
      'ऐच्छिक — सीमा नचाहिए खाली छोड्नुहोस्');
  String get mustBePositive => t('Must be more than 0', '० भन्दा बढी हुनुपर्छ');
  String get fieldMaxUses => t('Total uses', 'जम्मा प्रयोग');
  String get fieldPerCustomer => t('Uses per customer', 'प्रति ग्राहक प्रयोग');
  String get wholeNumberRange => t('Enter a whole number from 1 to 100000',
      '१ देखि १००००० सम्मको पूर्ण अंक लेख्नुहोस्');
  String get perCustomerRange => t('Enter a whole number from 1 to 100',
      '१ देखि १०० सम्मको पूर्ण अंक लेख्नुहोस्');
  String get fieldValidFrom => t('Starts on', 'सुरु मिति');
  String get fieldValidUntil => t('Ends on', 'अन्तिम मिति');
  String get pickDate => t('Pick a date', 'मिति छान्नुहोस्');
  String get clearDate => t('Remove end date', 'अन्तिम मिति हटाउनुहोस्');
  String get untilAfterFrom => t('End date must be after the start date',
      'अन्तिम मिति सुरु मितिपछि हुनुपर्छ');
  String get fieldDescription =>
      t('Note for customers', 'ग्राहकका लागि टिप्पणी');
  String get descriptionHint => t('e.g. Dashain special on all restaurants',
      'जस्तै सबै रेस्टुरेन्टमा दशैं विशेष');
  String get createCoupon => t('Create coupon', 'कुपन बनाउनुहोस्');
  String get codeTaken => t('That code already exists — choose another.',
      'त्यो कोड पहिले नै छ — अर्को छान्नुहोस्।');

  String get ticketOpen => t('Open', 'खुला');
  String get ticketInProgress => t('In progress', 'काम हुँदै');
  String get ticketResolved => t('Resolved', 'समाधान भयो');
  String get ticketClosed => t('Closed', 'बन्द');
  String waitingForAnswer(int n) =>
      t('$n waiting for an answer', '$n जना जवाफ कुर्दै');
  String get ticketsEmpty => t('Inbox is clear', 'इनबक्स खाली छ');
  String get ticketsEmptyHint => t('New customer tickets will show up here.',
      'नयाँ ग्राहक टिकट यहाँ देखिन्छन्।');
  String from(String name) => t('From $name', '$name बाट');
  String get selectTicket => t('Select a ticket to read the conversation',
      'कुराकानी पढ्न टिकट छान्नुहोस्');
  String get replyHint => t('Write a reply…', 'जवाफ लेख्नुहोस्…');
  String get replyLabel => t('Reply', 'जवाफ');
  String get send => t('Send', 'पठाउनुहोस्');
  String get internalNote => t('Internal note (customer won’t see it)',
      'आन्तरिक टिप्पणी (ग्राहकले देख्दैनन्)');
  String get internalTag => t('Internal', 'आन्तरिक');
  String get replySent => t('Reply sent', 'जवाफ पठाइयो');
  String get markResolved =>
      t('Mark resolved', 'समाधान भयो भनी चिन्ह लगाउनुहोस्');
  String get closeTicket => t('Close ticket', 'टिकट बन्द गर्नुहोस्');
  String get reopenTicket => t('Reopen', 'फेरि खोल्नुहोस्');
  String get ticketUpdated => t('Ticket updated', 'टिकट अपडेट भयो');
  String get noReplies => t('No replies yet', 'अहिलेसम्म जवाफ छैन');
  String get priorityHigh => t('High priority', 'उच्च प्राथमिकता');
  String get priorityUrgent => t('Urgent', 'अत्यावश्यक');
  String get linkedOrder => t('Linked order', 'सम्बन्धित अर्डर');
  String get conversation => t('Conversation', 'कुराकानी');

  String get refundsEmpty => t('No refund requests', 'रिफन्ड अनुरोध छैन');
  String get refundsEmptyHint => t(
      'Requests from customers will wait here for review.',
      'ग्राहकका अनुरोध समीक्षाका लागि यहाँ आउँछन्।');
  String get noRefundsWaiting =>
      t('No refund is waiting for you.', 'कुनै रिफन्ड कुरिरहेको छैन।');
  String get approvedSendBack => t(
      'Approved. Send the money back in Khalti, then tap the button.',
      'स्वीकृत भयो। खल्तीबाट पैसा फिर्ता पठाएर बटन थिच्नुहोस्।');
  String get sentItBack => t('I sent it back', 'फिर्ता पठाएँ');
  String sentBack(String date) =>
      t('Sent back $date', '$date मा फिर्ता पठाइयो');
  String get noReason => t('No reason given', 'कारण दिइएको छैन');
  String refundOrder(String code) => t('Order $code', 'अर्डर $code');
  String ofAmount(String v) => t('of $v', 'जम्मा $v');
  String approveRefundTitle(String amount) =>
      t('Approve refund of $amount?', '$amount फिर्ता स्वीकृत गर्ने?');
  String get approveRefundMessage => t(
      'The customer will be refunded through their original payment method.',
      'ग्राहकलाई उहाँकै भुक्तानी माध्यमबाट फिर्ता गरिनेछ।');
  String rejectRefundTitle(String amount) => t(
      'Say no to this refund of $amount?', '$amount को रिफन्ड अस्वीकार गर्ने?');
  String get rejectRefundMessage => t(
      'The customer keeps the order as charged.',
      'ग्राहकको अर्डर रकम जस्ताको तस्तै रहन्छ।');
  String get refundApproved => t('Refund approved', 'फिर्ता स्वीकृत भयो');
  String get refundRejected =>
      t('You said no to the refund', 'रिफन्ड अस्वीकार भयो');

  String cashTogether(String amount) =>
      t('$amount in all, waiting to be counted', 'जम्मा $amount गन्न बाँकी');
  String get noCashWaiting =>
      t('No rider cash is waiting for you.', 'राइडरको कुनै नगद कुरिरहेको छैन।');
  String get settlementsEmpty => t('No cash to confirm', 'पुष्टि गर्न नगद छैन');
  String get settlementsEmptyHint => t(
      'When a rider hands over cash, their request appears here.',
      'राइडरले नगद बुझाउँदा अनुरोध यहाँ देखिन्छ।');
  String nowHolds(String amount) =>
      t('holds $amount now', 'अहिले हातमा $amount');
  String get confirmReceived => t('I got the cash', 'नगद पाएँ');
  String confirmSettlementTitle(String amount, String name) =>
      t('Did you get $amount from $name?', '$name बाट $amount पाउनुभयो?');
  String get confirmSettlementMessage => t(
      'Only confirm once the cash is counted and in hand. Their cash balance will go down.',
      'नगद गनेर हातमा आएपछि मात्र पुष्टि गर्नुहोस्। उहाँको नगद बाँकी घट्नेछ।');
  String rejectSettlementTitle(String amount, String name) =>
      t('Say no to $amount from $name?', '$name को $amount अस्वीकार गर्ने?');
  String get rejectSettlementMessage => t('Their cash balance stays the same.',
      'उहाँको नगद बाँकी जस्ताको तस्तै रहन्छ।');
  String get settlementConfirmed => t('Cash confirmed', 'नगद पुष्टि भयो');
  String get settlementTooHigh =>
      t('More than the rider holds', 'राइडरसँग भएभन्दा बढी');
  String get settlementRejected =>
      t('You said no to this cash', 'यो नगद अस्वीकार भयो');
  String cashReceived(String date) => t('Received $date', '$date मा पाइयो');
  String cashRefused(String date) => t('Said no $date', '$date मा अस्वीकार');

  String get payRestaurants => t('Pay restaurants', 'रेस्टुरेन्टलाई तिर्ने');
  String get payRiders => t('Pay riders', 'राइडरलाई तिर्ने');
  String paidOn(String date) => t('Paid $date', '$date मा तिरियो');

  String get auditEmpty => t('No activity yet', 'अहिलेसम्म गतिविधि छैन');
  String get auditEmptyHint => t('Every admin change is recorded here.',
      'एडमिनका सबै परिवर्तन यहाँ रेकर्ड हुन्छन्।');
  String get system => t('System', 'प्रणाली');
  String lastChange(String who, String action) {
    final did = auditAction(action);
    return t('Last: $who ${did[0].toLowerCase()}${did.substring(1)}',
        'पछिल्लो: $did ($who)');
  }

  String auditAction(String action) => switch (action) {
        'approve_restaurant' =>
          t('Approved a restaurant', 'रेस्टुरेन्ट स्वीकृत गरियो'),
        'reject_restaurant' =>
          t('Said no to a restaurant', 'रेस्टुरेन्ट अस्वीकार गरियो'),
        'activate_restaurant' =>
          t('Showed a restaurant again', 'रेस्टुरेन्ट फेरि देखाइयो'),
        'deactivate_restaurant' => t('Hid a restaurant', 'रेस्टुरेन्ट लुकाइयो'),
        'feature_restaurant' => t('Put a restaurant first on Home',
            'रेस्टुरेन्ट गृहपृष्ठमा पहिले राखियो'),
        'unfeature_restaurant' => t('Stopped showing a restaurant first',
            'रेस्टुरेन्ट पहिले देखाउन बन्द गरियो'),
        'approve_rider' => t('Approved a rider', 'राइडर स्वीकृत गरियो'),
        'reject_rider' => t('Said no to a rider', 'राइडर अस्वीकार गरियो'),
        'ban_user' => t('Banned a user', 'प्रयोगकर्ता प्रतिबन्धित गरियो'),
        'unban_user' => t('Unbanned a user', 'प्रयोगकर्ताको प्रतिबन्ध हटाइयो'),
        'create_coupon' => t('Created a coupon', 'कुपन बनाइयो'),
        'update_coupon' => t('Edited a coupon', 'कुपन सम्पादन गरियो'),
        'enable_coupon' => t('Turned a coupon on', 'कुपन चालु गरियो'),
        'disable_coupon' => t('Paused a coupon', 'कुपन रोकियो'),
        'reply_ticket' => t('Replied to a ticket', 'टिकटमा जवाफ दिइयो'),
        'update_ticket_status' =>
          t('Changed a ticket status', 'टिकटको स्थिति बदलियो'),
        'approve_refund' => t('Approved a refund', 'फिर्ता स्वीकृत गरियो'),
        'reject_refund' => t('Said no to a refund', 'रिफन्ड अस्वीकार गरियो'),
        'process_refund' => t('Sent a refund back', 'रिफन्ड फिर्ता पठाइयो'),
        'confirm_settlement' => t('Received rider cash', 'राइडरको नगद पाइयो'),
        'reject_settlement' =>
          t('Said no to rider cash', 'राइडरको नगद अस्वीकार गरियो'),
        'update_setting' => t('Changed a setting', 'सेटिङ परिवर्तन गरियो'),
        _ => action.replaceAll('_', ' '),
      };
  String auditTarget(String? table) => switch (table) {
        'restaurants' => t('Restaurant', 'रेस्टुरेन्ट'),
        'riders' => t('Rider', 'राइडर'),
        'profiles' => t('User', 'प्रयोगकर्ता'),
        'coupons' => t('Coupon', 'कुपन'),
        'support_tickets' => t('Ticket', 'टिकट'),
        'refunds' => t('Refund', 'फिर्ता'),
        'rider_cash_ledger' => t('Cash settlement', 'नगद मिलान'),
        'platform_settings' => t('Setting', 'सेटिङ'),
        _ => table ?? '',
      };

  String settingName(String key) => switch (key) {
        'cash_enabled' => setCash,
        'khalti_enabled' => setKhalti,
        'esewa_enabled' => setEsewa,
        'default_delivery_fee' => setDeliveryFee,
        'commission_percent' => setCommission,
        'rider_share_percent' => setRiderShare,
        'cod_cash_limit' => setCodLimit,
        'min_app_version' => setMinVersion,
        'latest_app_version' => setLatestVersion,
        'terms_version' => setTermsVersion,
        'app_update_url' => setUpdateUrl,
        _ => key,
      };

  String get groupPayments => t('Payment methods', 'भुक्तानी माध्यम');
  String get groupMoney => t('Fees and cash', 'शुल्क र नगद');
  String get groupAppHint =>
      t('Older apps are asked to update', 'पुराना एपलाई अपडेट गर्न भनिन्छ');
  String methodsOn(List<String> names) {
    if (names.isEmpty) return t('No payment method on', 'भुक्तानी माध्यम बन्द');
    final last = names.last;
    final list = names.length == 1
        ? last
        : t('${names.sublist(0, names.length - 1).join(', ')} and $last',
            '${names.sublist(0, names.length - 1).join(', ')} र $last');
    return t('$list on', '$list खुला');
  }

  String deliveryFeeOf(String amount) =>
      t('Delivery $amount', 'डेलिभरी $amount');
  String get on => t('on', 'खुला');
  String get off => t('off', 'बन्द');
  String get setCash => t('Cash on delivery', 'डेलिभरीमा नगद');
  String get setKhalti => t('Khalti', 'खल्ती');
  String get setEsewa => t('eSewa', 'इसेवा');
  String get setDeliveryFee =>
      t('Default delivery fee (Rs)', 'पूर्वनिर्धारित डेलिभरी शुल्क (रु)');
  String get setDeliveryFeeHelper => t('0 to 500', '० देखि ५००');
  String get setCommission =>
      t('Platform commission (%)', 'प्लेटफर्म कमिसन (%)');
  String get setRiderShare => t(
      'Rider share of delivery fee (%)', 'डेलिभरी शुल्कमा राइडरको हिस्सा (%)');
  String get percentHelper => t('0 to 100', '० देखि १००');
  String get setCodLimit =>
      t('Cash a rider may hold (Rs)', 'राइडरले राख्न पाउने नगद (रु)');
  String get setCodLimitHelper => t(
      'Riders over this cannot take new cash orders',
      'यो नाघेका राइडरले नयाँ नगद अर्डर लिन पाउँदैनन्');
  String get setMinVersion => t('Minimum app version', 'न्यूनतम एप संस्करण');
  String get setLatestVersion => t('Latest app version', 'नयाँ एप संस्करण');
  String get versionHelper => t('Format 1.4.0', 'ढाँचा 1.4.0');
  String get setTermsVersion => t('Terms version', 'सर्त संस्करण');
  String get setTermsHelper => t(
      'Changing this asks everyone to accept the terms again',
      'यो बदल्दा सबैलाई फेरि सर्त स्वीकार गर्न भनिन्छ');
  String get setUpdateUrl => t('Update download link', 'अपडेट डाउनलोड लिङ्क');
  String get setUpdateUrlHelper => t(
      'Shown on the update screen. Leave empty if there is none.',
      'अपडेट स्क्रिनमा देखिन्छ। छैन भने खाली छोड्नुहोस्।');
  String get updateUrlInvalid => t('Use a link starting with https://',
      'https:// बाट सुरु हुने लिङ्क राख्नुहोस्');
  String get versionInvalid =>
      t('Use the format 1.4.0', '1.4.0 ढाँचा प्रयोग गर्नुहोस्');
  String get latestBelowMin => t(
      'Latest version must be the same as or newer than the minimum',
      'नयाँ संस्करण न्यूनतम जत्तिकै वा नयाँ हुनुपर्छ');
  String rangeError(String min, String max) =>
      t('Enter $min to $max', '$min देखि $max सम्म लेख्नुहोस्');
  String get atLeastOnePayment => t('Keep at least one payment method on',
      'कम्तीमा एउटा भुक्तानी माध्यम खुला राख्नुहोस्');
  String get saveSettingsTitle => t('Save these changes for every user?',
      'यी परिवर्तन सबै प्रयोगकर्ताका लागि सेभ गर्ने?');
  String get saveSettingsConfirm => t('Save changes', 'सेभ गर्नुहोस्');
  String settingsSaved(int n) => t('$n settings saved', '$n सेटिङ सेभ भयो');
  String get discard => t('Discard', 'हटाउनुहोस्');
}
