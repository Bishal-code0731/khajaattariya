import '../localized_strings.dart';

class OpsStrings extends LocalizedStrings {
  const OpsStrings(super.isNe);

  String get peopleTitle => t('People on this order', 'यो अर्डरका व्यक्तिहरू');
  String get roleCustomer => t('Customer', 'ग्राहक');
  String get roleRestaurant => t('Restaurant', 'रेस्टुरेन्ट');
  String get roleRider => t('Rider', 'राइडर');
  String get noPhone => t('No phone number shared', 'फोन नम्बर दिइएको छैन');
  String get riderNotAssigned => t(
      'A rider will appear here once one picks up the order.',
      'राइडरले अर्डर उठाएपछि यहाँ देखिनेछ।');
  String callPerson(String name) => t('Call $name', '$name लाई फोन गर्नुहोस्');
  String get couldNotCall => t(
      "We couldn't start the call. Please dial the number yourself.",
      'फोन सुरु गर्न सकिएन। कृपया नम्बर आफैं डायल गर्नुहोस्।');
  String vehicleLine(String type, String? number) =>
      number == null || number.trim().isEmpty ? type : '$type · $number';
  String vehicle(String type) => switch (type) {
        'motorcycle' => t('Motorcycle', 'मोटरसाइकल'),
        'scooter' => t('Scooter', 'स्कुटर'),
        'bicycle' => t('Bicycle', 'साइकल'),
        'car' => t('Car', 'कार'),
        _ => t('Vehicle', 'सवारी'),
      };

  String get cancelReasonTitle =>
      t('Why are you cancelling?', 'किन रद्द गर्दै हुनुहुन्छ?');
  String get rejectReasonTitle => t('Why are you declining this order?',
      'यो अर्डर किन अस्वीकार गर्दै हुनुहुन्छ?');
  String get cancelReasonHint =>
      t('The customer will see this reason.', 'ग्राहकले यो कारण देख्नेछन्।');
  String get otherReason => t('Something else', 'अर्को कारण');
  String get otherReasonLabel => t('Tell us briefly', 'छोटकरीमा लेख्नुहोस्');
  String get reasonRequired => t('Please pick or write a reason.',
      'कृपया एउटा कारण छान्नुहोस् वा लेख्नुहोस्।');
  String get reasonTooShort => t(
      'Please write at least 3 letters.', 'कृपया कम्तीमा ३ अक्षर लेख्नुहोस्।');
  List<String> get customerReasons => [
        t('Ordered by mistake', 'गल्तीले अर्डर भयो'),
        t('Want to change items', 'परिकार परिवर्तन गर्न चाहन्छु'),
        t('Delivery address is wrong', 'डेलिभरी ठेगाना गलत छ'),
        t('Taking too long', 'धेरै ढिलो भयो'),
      ];
  List<String> get restaurantReasons => [
        t('An item is out of stock', 'एउटा परिकार सकियो'),
        t('Kitchen is too busy', 'भान्छामा धेरै काम छ'),
        t('Closing soon', 'छिट्टै बन्द हुँदैछ'),
        t('Address is outside our area', 'ठेगाना हाम्रो क्षेत्रबाहिर छ'),
      ];
  List<String> get adminReasons => [
        t('Customer asked to cancel', 'ग्राहकले रद्द गर्न भन्नुभयो'),
        t('Restaurant cannot prepare it', 'रेस्टुरेन्टले बनाउन सक्दैन'),
        t('No rider available', 'राइडर उपलब्ध छैन'),
        t('Customer could not be reached', 'ग्राहकसँग सम्पर्क हुन सकेन'),
      ];
  String get cancelOrderAction => t('Cancel order', 'अर्डर रद्द गर्नुहोस्');
  String get declineOrderAction =>
      t('Decline order', 'अर्डर अस्वीकार गर्नुहोस्');
  String get cancelledByLabel => t('Cancelled by', 'रद्द गर्ने');
  String cancelledBy(String who) => switch (who) {
        'customer' => t('Cancelled by the customer', 'ग्राहकले रद्द गर्नुभयो'),
        'restaurant' =>
          t('Cancelled by the restaurant', 'रेस्टुरेन्टले रद्द गर्‍यो'),
        'admin' => t('Cancelled by Khaja Attariya support',
            'खाजा अत्तरिया सहायताले रद्द गर्‍यो'),
        'system' => t('Cancelled automatically', 'स्वतः रद्द भयो'),
        _ => t('Cancelled', 'रद्द भयो'),
      };

  String get orderMovedOn => t(
      'This order has already moved on, so it can no longer be cancelled. Pull down to refresh.',
      'यो अर्डर अगाडि बढिसकेकाले अब रद्द गर्न मिल्दैन। रिफ्रेस गर्न तल तान्नुहोस्।');

  String get awaitingPayment =>
      t('Waiting for payment', 'भुक्तानीको प्रतीक्षा');
  String get awaitingPaymentHint => t(
      "The customer hasn't finished paying yet. Accept becomes available once they do.",
      'ग्राहकले अझै भुक्तानी पूरा गर्नुभएको छैन। भुक्तानी भएपछि स्वीकार गर्न मिल्नेछ।');
  String get payCash => t('Cash on delivery', 'क्यास अन डेलिभरी');
  String get paidOnline => t('Paid online', 'अनलाइन भुक्तानी भयो');
  String get refunded => t('Refunded', 'फिर्ता भयो');
  String get cancelConfirmedOrder =>
      t('Cancel this order', 'यो अर्डर रद्द गर्नुहोस्');

  String get adminToolsTitle => t('Support tools', 'सहायता उपकरण');
  String get releaseRider =>
      t('Give to another rider', 'अर्को राइडरलाई दिनुहोस्');
  String get releaseRiderTitle =>
      t('Take this delivery off the rider?', 'यो डेलिभरी राइडरबाट हटाउने?');
  String get releaseRiderBody => t(
      'The order goes back to "Ready" so another online rider can take it. The current rider is told.',
      'अर्डर फेरि "तयार" मा जान्छ र अर्को अनलाइन राइडरले लिन सक्छ। हालको राइडरलाई जानकारी दिइन्छ।');
  String get riderReleased => t('The order is open for other riders again.',
      'अर्डर फेरि अरू राइडरका लागि खुला भयो।');
  String get orderCancelled => t('Order cancelled. Everyone involved was told.',
      'अर्डर रद्द भयो। सम्बन्धित सबैलाई जानकारी दिइयो।');

  String get reorderAdded => t('Added to your cart.', 'तपाईंको कार्टमा थपियो।');
  String reorderPartial(int missing) => t(
      missing == 1
          ? 'Added to your cart. 1 item is no longer available.'
          : 'Added to your cart. $missing items are no longer available.',
      'कार्टमा थपियो। $missing वटा परिकार अहिले उपलब्ध छैनन्।');
  String get reorderNothing => t(
      'None of these items are available right now. Have a look at the menu instead.',
      'यी कुनै पनि परिकार अहिले उपलब्ध छैनन्। कृपया मेनु हेर्नुहोस्।');

  String get payoutsTitle => t('Payouts', 'भुक्तानी');
  String get payoutsSubtitle => t('What Khaja Attariya owes you',
      'खाजा अत्तरियाले तपाईंलाई तिर्नुपर्ने रकम');
  String get unsettled => t('Not yet paid out', 'अझै नतिरिएको');
  String get grossSales => t('Food sales', 'खाना बिक्री');
  String commission(String pct) => t('Commission $pct', 'कमिसन $pct');
  String get commissionPlain => t('Commission', 'कमिसन');
  String get netAmount => t('You receive', 'तपाईंले पाउने');
  String ordersCount(int n) => t(
      n == 1 ? '1 delivered order' : '$n delivered orders',
      '$n डेलिभर भएका अर्डर');
  String get payoutHistory => t('Past statements', 'पुराना विवरण');
  String get noPayouts => t('No statements yet', 'अहिलेसम्म कुनै विवरण छैन');
  String get noPayoutsHint => t(
      'When the team settles your delivered orders, the statement shows here.',
      'टोलीले डेलिभर भएका अर्डरको हिसाब मिलाएपछि विवरण यहाँ देखिन्छ।');
  String get statusPaid => t('Paid', 'तिरियो');
  String get statusPending => t('Being paid', 'तिर्दैछ');
  String reference(String ref) => t('Ref: $ref', 'सन्दर्भ: $ref');

  String get tabRestaurants => t('Restaurants', 'रेस्टुरेन्ट');
  String get tabRiders => t('Riders', 'राइडर');
  String get tabStatements => t('Statements', 'विवरण');
  String get createStatement => t('Create statement', 'विवरण बनाउनुहोस्');
  String createStatementTitle(String name) =>
      t('Settle $name?', '$name को हिसाब मिलाउने?');
  String createStatementBody(String amount) => t(
      'All delivered, paid orders not yet settled go into one statement of $amount. Mark it paid once you send the money.',
      'नमिलाइएका सबै डेलिभर र भुक्तानी भएका अर्डर $amount को एउटा विवरणमा जानेछन्। पैसा पठाएपछि तिरेको चिन्ह लगाउनुहोस्।');
  String get statementCreated => t('Statement created.', 'विवरण बनाइयो।');
  String get markPaid => t('Mark paid', 'तिरेको चिन्ह लगाउनुहोस्');
  String get payRider => t('Pay rider', 'राइडरलाई तिर्नुहोस्');
  String payRiderTitle(String name, String amount) =>
      t('Pay $name $amount?', '$name लाई $amount तिर्ने?');
  String get payReferenceLabel =>
      t('Payment reference (optional)', 'भुक्तानी सन्दर्भ (ऐच्छिक)');
  String get payReferenceHint => t('e.g. Khalti transfer ID or "cash"',
      'जस्तै Khalti ट्रान्सफर ID वा "नगद"');
  String get markedPaid => t('Marked as paid. They were notified.',
      'तिरेको चिन्ह लगाइयो। उहाँलाई जानकारी दिइयो।');
  String deliveriesCount(int n) =>
      t(n == 1 ? '1 delivery' : '$n deliveries', '$n डेलिभरी');
  String get nothingToSettle => t('Nothing to settle', 'मिलाउनुपर्ने केही छैन');
  String get nothingToSettleHint => t(
      'Delivered, paid orders that are not yet settled show up here.',
      'नमिलाइएका डेलिभर र भुक्तानी भएका अर्डर यहाँ देखिन्छन्।');
  String get noUnpaidRiders =>
      t('All riders are paid', 'सबै राइडरलाई तिरिसकियो');
  String get noUnpaidRidersHint => t(
      'Earnings from new deliveries show up here.',
      'नयाँ डेलिभरीको कमाइ यहाँ देखिन्छ।');

  String get markRefunded => t('Mark refunded', 'फिर्ता गरेको चिन्ह');
  String markRefundedTitle(String amount) =>
      t('Did you send $amount back?', 'के तपाईंले $amount फिर्ता पठाउनुभयो?');
  String get markRefundedBody => t(
      'Only confirm after the money is returned through Khalti or eSewa. The customer is told right away.',
      'Khalti वा eSewa बाट पैसा फिर्ता भएपछि मात्र पुष्टि गर्नुहोस्। ग्राहकलाई तुरुन्तै जानकारी दिइन्छ।');
  String get refundMarkedDone =>
      t('Refund marked as sent.', 'फिर्ता पठाइएको चिन्ह लगाइयो।');

  String get contactSupport => t('Contact support', 'सहायतामा सम्पर्क');
  String get resubmitHint => t(
      'Update your details as asked and save. We will review it again automatically.',
      'भनिएअनुसार विवरण सच्याएर सेभ गर्नुहोस्। हामी फेरि स्वतः जाँच गर्नेछौं।');

  String get pushView => t('View', 'हेर्नुहोस्');

  String get iveArrived => t("I've arrived", 'म आइपुगें');
  String get arrivedSent => t('The customer was told you are here.',
      'ग्राहकलाई तपाईं आइपुग्नुभएको जानकारी दिइयो।');
  String arrivedAtLine(String time) => t(
      'Arrived at $time. Try calling the customer.',
      '$time मा आइपुग्नुभयो। ग्राहकलाई फोन गरेर हेर्नुहोस्।');
  String waitMore(int minutes) => t(
      minutes == 1
          ? 'If they still do not answer, you can report it in 1 minute.'
          : 'If they still do not answer, you can report it in $minutes minutes.',
      'जवाफ नआए $minutes मिनेटपछि रिपोर्ट गर्न सक्नुहुन्छ।');
  String get cantReach => t("Can't reach customer", 'ग्राहकसँग सम्पर्क भएन');
  String get failedTitle =>
      t('What went wrong at the door?', 'ढोकामा के समस्या भयो?');
  String get failedHint => t(
      'The order will be closed and the team will tell you what to do with the food. You still earn your delivery share.',
      'अर्डर बन्द हुनेछ र खानाबारे टोलीले जानकारी दिनेछ। तपाईंले डेलिभरी कमाइ पाउनुहुन्छ।');
  List<String> get failedReasons => [
        t('Customer not answering', 'ग्राहकले फोन उठाउनुभएन'),
        t('Customer refused the order', 'ग्राहकले अर्डर लिन अस्वीकार गर्नुभयो'),
        t('Address could not be found', 'ठेगाना भेटिएन'),
      ];
  String get reportFailed =>
      t('Report failed delivery', 'असफल डेलिभरी रिपोर्ट');
  String failedConfirm(String reason) => t(
      '"$reason" — this closes the order and cannot be undone.',
      '"$reason" — यसले अर्डर बन्द गर्छ र फिर्ता गर्न सकिँदैन।');
  String get failedDone => t(
      'Reported. Support has been told and will contact you about the food.',
      'रिपोर्ट भयो। खानाबारे सहायताले सम्पर्क गर्नेछ।');
  String failedDeliveriesTag(int n) => t(
      n == 1 ? '1 failed delivery' : '$n failed deliveries', '$n असफल डेलिभरी');

  String get busyOff => t('Normal pace', 'सामान्य गति');
  String busyOn(int minutes) =>
      t('Busy: +$minutes min', 'व्यस्त: +$minutes मिनेट');
  String busyOption(int minutes) => t('Add $minutes min to new orders',
      'नयाँ अर्डरमा $minutes मिनेट थप्नुहोस्');
  String get busyHint => t('Customers see a longer delivery time for 2 hours.',
      'ग्राहकले २ घण्टासम्म लामो डेलिभरी समय देख्नेछन्।');
  String get busyMenuTitle => t('Kitchen pace', 'भान्छाको गति');
  String get busySaved =>
      t('Kitchen pace updated.', 'भान्छाको गति अद्यावधिक भयो।');

  String get chooseRequired => t('Required', 'आवश्यक');
  String chooseUpTo(int n) => t('Choose up to $n', 'बढीमा $n छान्नुहोस्');
  String get chooseOne => t('Choose one', 'एउटा छान्नुहोस्');
  String chooseBetween(int min, int max) =>
      t('Choose $min to $max', '$min देखि $max छान्नुहोस्');
  String pickOptionFor(String group) =>
      t('Please choose your $group.', 'कृपया $group छान्नुहोस्।');
  String addToCartFor(String price) =>
      t('Add to cart · $price', 'कार्टमा थप्नुहोस् · $price');
  String get soldOutTag => t('Sold out', 'सकियो');
  String get optionsAvailable => t('Customisable', 'आफ्नो रोजाइ');

  String get dishOptions => t('Sizes & extras', 'साइज र थप');
  String dishOptionsTitle(String dish) =>
      t('Sizes & extras · $dish', 'साइज र थप · $dish');
  String get dishOptionsHint => t(
      'Add a group like "Size" (customer must pick one) or "Extras" (optional). Extra prices are added to the dish price.',
      '"साइज" (एउटा छान्नैपर्ने) वा "थप" (ऐच्छिक) जस्तो समूह थप्नुहोस्। थप मूल्य परिकारको मूल्यमा जोडिन्छ।');
  String get noOptionGroups =>
      t('No sizes or extras yet.', 'अहिलेसम्म साइज वा थप छैन।');
  String get addGroup => t('Add group', 'समूह थप्नुहोस्');
  String get groupName => t('Group name', 'समूहको नाम');
  String get groupNameHint =>
      t('e.g. Size, Extras, Spice level', 'जस्तै साइज, थप, पिरो');
  String get groupRequired => t('Customer must choose', 'ग्राहकले छान्नैपर्छ');
  String get groupMax => t('Most choices allowed', 'बढीमा छान्न मिल्ने');
  String get addChoice => t('Add choice', 'रोजाइ थप्नुहोस्');
  String get choiceName => t('Choice', 'रोजाइ');
  String get choiceNameHint => t('e.g. Large, Cheese', 'जस्तै ठूलो, चिज');
  String get extraPrice => t('Extra price (Rs)', 'थप मूल्य (रु)');
  String get groupEmpty => t('Add at least one choice to show this group.',
      'यो समूह देखाउन कम्तीमा एउटा रोजाइ थप्नुहोस्।');
  String get deleteGroupTitle =>
      t('Delete this group and its choices?', 'यो समूह र रोजाइहरू मेटाउने?');
  String deleteChoiceTitle(String name) =>
      t('Delete the choice "$name"?', '"$name" रोजाइ मेटाउने?');
  String get nameNeeded => t('Please enter a name.', 'कृपया नाम लेख्नुहोस्।');
  String get priceInvalid => t('Enter an amount from 0 to 10,000.',
      '० देखि १०,००० सम्मको रकम लेख्नुहोस्।');
  String get saved => t('Saved.', 'सेभ भयो।');

  String get whichItems =>
      t('Which items had a problem?', 'कुन परिकारमा समस्या भयो?');
  String refundAmountLine(String amount) =>
      t('You are asking for $amount', 'तपाईंले $amount माग्दै हुनुहुन्छ');
  String get pickRefundItems => t('Please tick at least one item.',
      'कृपया कम्तीमा एउटा परिकार छान्नुहोस्।');
  String get refundAmountLabel => t('Amount to refund (Rs)', 'फिर्ता रकम (रु)');
  String refundAmountRange(String max) => t(
      'Enter an amount from Rs 1 to $max.',
      'रु १ देखि $max सम्मको रकम लेख्नुहोस्।');

  String get showMoreReviews => t('Show more reviews', 'थप समीक्षा हेर्नुहोस्');
  String get termsTitle => t('Terms of Service', 'सेवाका सर्तहरू');
  String get privacyTitle => t('Privacy Policy', 'गोपनीयता नीति');
  String get legalSub => t('How the service works and how we use your data',
      'सेवा कसरी चल्छ र तपाईंको जानकारी कसरी प्रयोग हुन्छ');
  String get legalEnglishOnly =>
      t('', 'यो कागजात हाल अंग्रेजीमा मात्र उपलब्ध छ।');
  String get legalLoadFailed => t(
      "We couldn't open this page. Please try again.",
      'यो पृष्ठ खोल्न सकिएन। फेरि प्रयास गर्नुहोस्।');
}
