// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get sellerQuickChat => 'Quick chat';

  @override
  String get sellerDeal => 'Negotiate price';

  @override
  String get sellerPartnerTitle => 'RoundStore partner';

  @override
  String get sellerOfferNote => 'Would you accept this price?';

  @override
  String get sellerActivity => 'Last active';

  @override
  String get sellerSold => 'sold';

  @override
  String get aiWelcome =>
      'Hi, I’m RoundStore, your AI shopping assistant. I can help you find listings, compare prices and narrow down your choices.';

  @override
  String get aiOpeningQuestion =>
      'What are you looking for today? Tell me your budget or preferred area and I’ll help you find it on RoundStore.';

  @override
  String get aiByline => 'Powered by AI';

  @override
  String get aiComposerHint => 'What’s on your mind?';

  @override
  String get aiPhoneShortcut => 'Phones';

  @override
  String get aiLaptopShortcut => 'Laptops';

  @override
  String get aiCameraShortcut => 'Cameras';

  @override
  String get listingSavedLabel => 'Saved';

  @override
  String get listingAsk => 'I\'d like to ask';

  @override
  String get listingAskMore => 'More questions';

  @override
  String get listingMessageHint => 'Write a message…';

  @override
  String get listingSend => 'Send';

  @override
  String get listingAccessories => 'Which accessories are included?';

  @override
  String get listingWarranty => 'Can you share the warranty details?';

  @override
  String get listingRepaired => 'Has it been repaired before?';

  @override
  String get listingService => 'When was the vehicle last serviced?';

  @override
  String get listingVaccines => 'Has the pet been vaccinated?';

  @override
  String get listingPetPurebred => 'Is it purebred or mixed?';

  @override
  String get listingPetPapers => 'Does the pet come with any papers?';

  @override
  String get listingPetSupplies => 'Are any of its supplies included?';

  @override
  String get listingMeet => 'When could we meet?';

  @override
  String get listingExchange => 'What would you like to trade for?';

  @override
  String get listingNegotiate => 'Is the price negotiable?';

  @override
  String get listingPhotos => 'Could you send more photos?';

  @override
  String get feedForYou => 'For you';

  @override
  String get feedFollowing => 'Following';

  @override
  String get feedCompose => 'Share a find or a story…';

  @override
  String get feedSearchHint => 'Search posts…';

  @override
  String get feedSearchEmpty => 'No matching posts found.';

  @override
  String get messagesSearchHint => 'Search conversations…';

  @override
  String get messagesSearchByName => 'Search by name';

  @override
  String get messagesSearchEmpty => 'No matching conversations found.';

  @override
  String get messagesEmpty => 'No conversations yet.';

  @override
  String get messagesLoadError => 'Couldn\'t load messages. Try again';

  @override
  String get feedFollow => 'Follow';

  @override
  String get feedUnfollow => 'Unfollow';

  @override
  String get feedPost => 'Post';

  @override
  String get feedNewPost => 'Create a community post';

  @override
  String get feedTextHint => 'What would you like to share?';

  @override
  String get feedAddPhoto => 'Add photo';

  @override
  String get feedTakePhoto => 'Take photo';

  @override
  String get feedRemovePhoto => 'Remove photo';

  @override
  String get feedComments => 'Comments';

  @override
  String get feedCommentHint => 'Write a comment…';

  @override
  String get feedSend => 'Send comment';

  @override
  String get feedLike => 'Like';

  @override
  String get feedUnlike => 'Unlike';

  @override
  String get feedEmpty => 'No posts yet';

  @override
  String get feedFollowingEmpty => 'Follow an author to see their posts here.';

  @override
  String get feedLoadError => 'Couldn\'t load the feed.';

  @override
  String get feedActionError => 'Something went wrong. Please try again.';

  @override
  String get feedPublishError =>
      'Couldn\'t publish your post. Please try again.';

  @override
  String get feedPhotoError => 'Couldn\'t select a photo. Please try again.';

  @override
  String get feedYourName => 'You';

  @override
  String get feedNoComments => 'Be the first to comment.';

  @override
  String get feedNotifications => 'Notifications are coming soon.';

  @override
  String get feedNow => 'Just now';

  @override
  String feedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String feedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String feedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String feedLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String feedCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get settingsPageTitle => 'Settings';

  @override
  String get settingsLanguage => 'App language';

  @override
  String get settingsLanguageHint =>
      'Choose the interface language. User posts keep their original language.';

  @override
  String get settingsLanguageError =>
      'Couldn\'t save your language preference.';

  @override
  String get feedRequired => 'Add text, a photo or a video before posting.';

  @override
  String get feedDelete => 'Delete post';

  @override
  String get feedDeleteConfirm => 'Delete this post? This can\'t be undone.';

  @override
  String get feedDeleted => 'Post deleted';

  @override
  String get feedReport => 'Report post';

  @override
  String get feedReportTitle => 'Why are you reporting this post?';

  @override
  String get feedReportSpam => 'Spam or advertising';

  @override
  String get feedReportScam => 'Scam or fraud';

  @override
  String get feedReportOffensive => 'Offensive content';

  @override
  String get feedReportOther => 'Something else';

  @override
  String get feedReported => 'Report sent. Thank you!';

  @override
  String get reportUserTitle => 'Why are you reporting this user?';

  @override
  String get feedViewProfile => 'View profile';

  @override
  String get feedLoadMoreError => 'Couldn\'t load more posts.';

  @override
  String get feedDiscardTitle => 'Discard post?';

  @override
  String get feedDiscardBody => 'What you\'ve written will be lost.';

  @override
  String get feedDiscard => 'Discard';

  @override
  String get feedKeepEditing => 'Keep editing';

  @override
  String feedCharCount(int count) {
    return '$count/2,000';
  }

  @override
  String get accEditPage => 'Edit profile';

  @override
  String get accMenu => 'Menu and settings';

  @override
  String get accLoadError => 'Couldn\'t load your profile';

  @override
  String get accLoading => 'Loading…';

  @override
  String get accFollowing => 'Following';

  @override
  String get accFollowers => 'Followers';

  @override
  String get accListings => 'Listings';

  @override
  String get accPosts => 'Posts';

  @override
  String get accAddBio => '＋  Add a bio';

  @override
  String accRating(String rating, int count) {
    return '$rating ($count reviews)';
  }

  @override
  String get accNoRating => 'No reviews yet';

  @override
  String accTabVisible(int count) {
    return 'ACTIVE ($count)';
  }

  @override
  String accTabPending(int count) {
    return 'PENDING ($count)';
  }

  @override
  String accTabHidden(int count) {
    return 'HIDDEN ($count)';
  }

  @override
  String get accEmptyVisible => 'You have no active listings';

  @override
  String get accEmptyPending => 'No listings awaiting review';

  @override
  String get accEmptyHidden => 'No hidden listings';

  @override
  String get accPostListing => 'Post a listing';

  @override
  String accPosted(String time) {
    return 'Posted $time';
  }

  @override
  String accViews(int count) {
    return '$count views';
  }

  @override
  String get accHide => 'Hide';

  @override
  String get accShow => 'Show';

  @override
  String get accBoost => 'Boost';

  @override
  String get accLoadListingsError => 'Couldn\'t load your listings.';

  @override
  String get accUpdateListingError => 'Couldn\'t update the listing.';

  @override
  String get accLogout => 'Log out';

  @override
  String get accLogoutConfirm => 'Log out of RoundStore?';

  @override
  String get accCloseMenu => 'Close menu';

  @override
  String get accEditTitle => 'Edit profile';

  @override
  String get accDisplayName => 'Display name';

  @override
  String get accUsername => 'Username';

  @override
  String get accBio => 'Bio';

  @override
  String get accSave => 'Save';

  @override
  String get accRemoveAvatar => 'Remove photo';

  @override
  String get accNameRequired => 'Enter a display name.';

  @override
  String get accUsernameInvalid =>
      '3–30 characters: lowercase letters, numbers, dots or underscores, with at least one letter. Dots can\'t be first, last or doubled.';

  @override
  String get accUsernameChangeTooSoon =>
      'You can only change your username once every 14 days.';

  @override
  String get accUsernameTaken => 'This username is already taken.';

  @override
  String get accSaveError => 'Couldn\'t save your profile. Please try again.';

  @override
  String get accAvatarUploadError =>
      'Couldn\'t upload the photo. Please try again.';

  @override
  String get accUserNotFound => 'User not found.';

  @override
  String get accFollowListEmpty => 'No one here yet';

  @override
  String get accComingSoon => 'This feature is under development';

  @override
  String get accActivity => 'Activity';

  @override
  String get accProPlan => 'Account plan';

  @override
  String get accCoins => 'RoundStore Points';

  @override
  String get accSaved => 'Saved';

  @override
  String get accSavedSearches => 'Saved searches';

  @override
  String get accRecentlyViewed => 'Recently viewed';

  @override
  String get accMyReviews => 'My reviews';

  @override
  String get accReceivedRatings => 'Ratings';

  @override
  String get accPendingReviews => 'Pending reviews';

  @override
  String get accSubmittedReviews => 'Submitted';

  @override
  String get accNoPendingReviews =>
      'You have no transactions waiting for a review.';

  @override
  String get accNoSubmittedReviews => 'You haven\'t submitted any reviews yet.';

  @override
  String get accNoTransactions => 'You have no completed transactions yet.';

  @override
  String get tradeYouSold => 'You sold';

  @override
  String get tradeYouBought => 'You bought';

  @override
  String get accTransactions => 'Transaction history';

  @override
  String get accHelp => 'Help';

  @override
  String get accPolicies => 'RoundStore policies';

  @override
  String get accFeedback => 'Send feedback';

  @override
  String get accEdit => 'Edit';

  @override
  String get accMoreOptions => 'More options';

  @override
  String get accPagePrev => 'Previous page';

  @override
  String get accPageNext => 'Next page';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get successTitle => 'Success';

  @override
  String get errorTitle => 'Error occurred';

  @override
  String get warningTitle => 'Warning';

  @override
  String get infoTitle => 'Information';

  @override
  String get deviceNotSupported => 'Device not supported';

  @override
  String get verifyOtpTitle => 'Verify OTP';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String otpSentToEmail(String email) {
    return 'An OTP has been sent to $email. Enter the 6 digits to continue.';
  }

  @override
  String otpValidFor(String time) {
    return 'You can resend the code in $time';
  }

  @override
  String get verifyEmailTitle => 'Verify Email';

  @override
  String get enterVerificationCode => 'Enter verification code';

  @override
  String get verifyOtpButton => 'Verify OTP';

  @override
  String get verifyEmailButton => 'Verify email';

  @override
  String get resendOtp => 'Didn\'t receive code? Resend OTP';

  @override
  String get otpExpireInfo =>
      'The code is for one-time use and expires in 5 minutes.';

  @override
  String get emailVerifyInfo =>
      'You can continue browsing after verifying your email.';

  @override
  String get invalidOtpError => 'Invalid OTP. Please check and try again.';

  @override
  String get accountTitle => 'Account';

  @override
  String get myAccount => 'My account';

  @override
  String get savedListings => 'Saved listings';

  @override
  String get reviews => 'Reviews';

  @override
  String get notifications => 'Notifications';

  @override
  String get restoreAi => 'RoundStore AI';

  @override
  String get help => 'Help';

  @override
  String get logout => 'Log out';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get options => 'Options';

  @override
  String get privacy => 'Privacy';

  @override
  String get emptySavedTitle => 'No saved listings yet';

  @override
  String get emptySavedDescription =>
      'Save listings you like to find them faster later.';

  @override
  String get recentlyViewedEmptyTitle => 'No recently viewed listings';

  @override
  String get recentlyViewedEmptyBody =>
      'Listings you open will show up here so you can get back to them.';

  @override
  String get today => 'Today';

  @override
  String get earlier => 'Earlier';

  @override
  String get listingApproved => 'Listing approved';

  @override
  String get sellerTitle => 'Seller';

  @override
  String get sellerName => 'Minh Anh';

  @override
  String ratingCount(int count) {
    return '$count ratings';
  }

  @override
  String get sellingListings => 'Listings for sale';

  @override
  String get chat => 'Chat';

  @override
  String reviewCount(int count) {
    return '$count reviews';
  }

  @override
  String get selected => 'Selected';

  @override
  String get submitReview => 'Submit review';

  @override
  String get reportListing => 'Report listing';

  @override
  String get reportUser => 'Report user';

  @override
  String get report => 'Report';

  @override
  String get aiSampleCameraQuery => 'Find a film camera under 4 million';

  @override
  String get aiSampleIphoneQuery => 'Find an old iPhone under 10 million';

  @override
  String get aiSampleStudentLaptopQuery => 'Find a laptop for students';

  @override
  String get aiRecentChats => 'Recent conversations';

  @override
  String get aiNoRecentChats => 'No saved conversations yet';

  @override
  String get aiRelatedListings => 'Similar items you may also like';

  @override
  String get aiStartOver => 'Start over';

  @override
  String get listing => 'Listing';

  @override
  String get price => 'Price';

  @override
  String get condition => 'Condition';

  @override
  String get area => 'Area';

  @override
  String get posted => 'Posted';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get retry => 'Retry';

  @override
  String get loadErrorTitle => 'Couldn\'t load data';

  @override
  String get loadErrorBody => 'Check your connection and try again.';

  @override
  String get createListing => 'Create listing';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get category => 'Category';

  @override
  String get negotiable => 'Negotiable';

  @override
  String get description => 'Description';

  @override
  String get location => 'Location';

  @override
  String get phone => 'Phone';

  @override
  String get directArrangementNote =>
      'Buyers and sellers arrange delivery and payment themselves.';

  @override
  String get preview => 'Preview';

  @override
  String get publishListing => 'Publish listing';

  @override
  String get boost24Hours => 'Boost for 24 hours';

  @override
  String get boost3Days => 'Boost for 3 days';

  @override
  String get boost7Days => 'Boost for 7 days';

  @override
  String get duration => 'Duration';

  @override
  String get vnpay => 'VNPay';

  @override
  String get amount => 'Amount';

  @override
  String get boostUnavailableDescription =>
      'Only active, approved listings can be boosted.';

  @override
  String get feedsTitle => 'Feeds';

  @override
  String get soldStatus => 'Sold';

  @override
  String get markAsSold => 'Mark as sold';

  @override
  String get soldStatusNote =>
      'Sold listings no longer appear in search results.';

  @override
  String get markSoldTitle => 'Mark listing as sold?';

  @override
  String get cancel => 'Cancel';

  @override
  String get homeTitle => 'Home';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesPickConversation => 'Pick a conversation';

  @override
  String galleryPosition(int current, int total) {
    return '$current / $total';
  }

  @override
  String get productDescription => 'Product description';

  @override
  String get similarListings => 'Similar listings';

  @override
  String get seeMore => 'See more ›';

  @override
  String get makeOffer => 'Make offer';

  @override
  String get chooseCategoryTitle => 'Choose category';

  @override
  String get coverImageHint =>
      'First photo is cover · Tap a photo to set as cover';

  @override
  String get conditionLabel => 'Condition';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String listingPhotosLabel(int max) {
    return 'Photos (up to $max photos)';
  }

  @override
  String photoCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get coverPhotoBadge => 'Cover';

  @override
  String get photosRequiredError => 'Please add at least 1 photo';

  @override
  String get listingTitleLabel => 'Listing title';

  @override
  String listingTitleMinLengthError(int min) {
    return 'Title must be at least $min characters';
  }

  @override
  String get priceRequiredError => 'Please enter a sale price';

  @override
  String get detailedInfoTitle => 'Detailed information';

  @override
  String get fieldRequiredError => 'Please fill in this field';

  @override
  String get fieldSelectRequiredError => 'Please select an option';

  @override
  String get missingRequiredFields => 'Please complete all required fields';

  @override
  String get listingSubmitted =>
      'Your listing has been submitted and is waiting for review';

  @override
  String get previewNotice => 'This is how buyers will see your listing';

  @override
  String get noPhotosYet => 'No photos yet';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String photoLimitReached(int max) {
    return 'You can add up to $max photos';
  }

  @override
  String get photoPickFailed =>
      'Couldn\'t open your photos. Please check the app\'s photo and camera permissions.';

  @override
  String get draftSaveFailed => 'Couldn\'t save the draft, please try again';

  @override
  String get publishFailed => 'Couldn\'t publish the listing, please try again';

  @override
  String get tradeExchangeAccepted => 'Open to exchange';

  @override
  String get exchangeWishLabel => 'Want to exchange for';

  @override
  String get selectAddressHint => 'Choose an area';

  @override
  String stepProgressLabel(int current, int total) {
    return 'Step $current/$total';
  }

  @override
  String get conditionNew => 'Brand new';

  @override
  String get conditionLikeNew => 'Like new';

  @override
  String get conditionUsedGood => 'Lightly used';

  @override
  String get conditionUsedFair => 'Well used';

  @override
  String get conditionForParts => 'Heavily used';

  @override
  String get conditionNewDesc =>
      'Never used. May come with original packaging or tag.';

  @override
  String get conditionLikeNewDesc => 'Used once or twice. As good as new.';

  @override
  String get conditionUsedGoodDesc =>
      'Used with care. Flaws, if any, are barely noticeable.';

  @override
  String get conditionUsedFairDesc => 'Has minor flaws or defects.';

  @override
  String get conditionForPartsDesc => 'Has obvious signs of use or defects.';

  @override
  String get selectOptionHint => 'Select';

  @override
  String numberRangeError(String min, String max) {
    return 'Value must be between $min and $max';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loadCategoriesFailedTitle => 'Couldn\'t load categories';

  @override
  String get addressNearbyHint => 'Helps nearby buyers find your listing';

  @override
  String privateStreetAddress(String street) {
    return '$street (private)';
  }

  @override
  String get addressSheetTitle => 'Item location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get useCurrentLocationHint =>
      'Fill in province and ward automatically';

  @override
  String get locatingLabel => 'Getting your location...';

  @override
  String get locationDetected => 'Location detected';

  @override
  String get orChooseManually => 'or choose manually';

  @override
  String get provinceLabel => 'Province/City';

  @override
  String get selectProvinceHint => 'Select province/city';

  @override
  String get wardLabel => 'Ward/Commune';

  @override
  String get selectWardHint => 'Select ward/commune';

  @override
  String get selectProvinceFirst => 'Select a province first';

  @override
  String get streetAddressLabel => 'House number, street';

  @override
  String get streetAddressHint => 'e.g. 12 Nguyen Hue';

  @override
  String get streetAddressHelper => 'Optional, never shown publicly';

  @override
  String get streetSuggestionsTitle => 'Suggested addresses';

  @override
  String get addressPrivacyNote =>
      'Buyers only see the ward and province. Your location is used to show listings near you.';

  @override
  String get confirmAddress => 'Confirm address';

  @override
  String get loadingLocations => 'Loading...';

  @override
  String get loadLocationsFailed => 'Couldn\'t load the list, tap to retry';

  @override
  String get locationServiceDisabled => 'Turn on location services to continue';

  @override
  String get locationPermissionDenied => 'Location permission was denied';

  @override
  String get locationPermissionDeniedForever =>
      'Location access is blocked, enable it in Settings';

  @override
  String get locationUnavailable =>
      'Couldn\'t get your location, please choose manually';

  @override
  String get locationOutOfCoverage =>
      'Your location didn’t match any ward. Please choose it manually below.';

  @override
  String get searchOptionHint => 'Search';

  @override
  String get noMatchingOptions => 'No matching results';

  @override
  String get locationOutsideVietnamTitle => 'Looks like you’re outside Vietnam';

  @override
  String get locationOutsideVietnamBody =>
      'RoundStore only supports addresses in Vietnam for now. Please pick your province and ward below.';

  @override
  String get locationOutOfCoverageTitle => 'We don’t recognise this area yet';

  @override
  String get aiBubbleTooltip => 'Chat with RoundStore AI';

  @override
  String unreadMessagesCount(int count) {
    return '$count unread messages';
  }

  @override
  String get homeSearchHint => 'Search pre-loved and swap items...';

  @override
  String get searchProductsHint => 'Search products...';

  @override
  String get homeChangeArea => 'Change area';

  @override
  String get homeAreaLocating => 'Locating...';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeExchangeOnly => 'Swap only';

  @override
  String get homeSaveListing => 'Save listing';

  @override
  String get homeUnsaveListing => 'Remove from saved';

  @override
  String get homeLoadErrorTitle => 'Couldn\'t load the home page';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String timeWeekdayDate(String day, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0, $date';
  }

  @override
  String get featureComingSoon => 'This feature is coming soon';

  @override
  String get homeLatestEmpty => 'No listings here yet';

  @override
  String get homeEndOfList => 'You\'re all caught up';

  @override
  String get homeQuickNearby => 'Near me';

  @override
  String get homeQuickNearbyDesc => 'Within 5 km';

  @override
  String get homeQuickWanted => 'Wanted alerts';

  @override
  String get homeQuickWantedDesc => 'Get notified when listed';

  @override
  String get homeQuickFollowing => 'Following';

  @override
  String get homeQuickFollowingDesc => 'Partners and people you follow';

  @override
  String get homeBannerTooltip => 'Promotion banner';

  @override
  String get productLoadErrorTitle => 'Couldn\'t load this listing';

  @override
  String get productLoadErrorBody =>
      'The listing may have been removed, or your connection is unstable. Please try again.';

  @override
  String productViewCount(int count) {
    return '$count views';
  }

  @override
  String get productUnavailableHint => 'This item can no longer be bought.';

  @override
  String get listingStatusDraft => 'Draft';

  @override
  String get listingStatusPending => 'Pending review';

  @override
  String get listingStatusAvailable => 'Available';

  @override
  String get listingStatusReserved => 'Reserved';

  @override
  String get listingStatusSold => 'Sold';

  @override
  String get listingStatusExchanged => 'Exchanged';

  @override
  String get listingStatusExpired => 'Expired';

  @override
  String get listingStatusRejected => 'Rejected';

  @override
  String get listingStatusHidden => 'Hidden';

  @override
  String get productSellerNoReviews => 'No reviews yet';

  @override
  String productSellerJoined(String date) {
    return 'Joined $date';
  }

  @override
  String productSellerListings(int count) {
    return '$count listings';
  }

  @override
  String get productSellerProfile => 'View profile';

  @override
  String get productReadMore => 'Show more';

  @override
  String get productReadLess => 'Show less';

  @override
  String get productSafetyTitle => 'Shop safely';

  @override
  String get productSafetyBody =>
      'Meet in a public place, check the item before paying and never send a deposit to someone you don\'t know.';

  @override
  String get productReport => 'Report listing';

  @override
  String get productChat => 'Chat';

  @override
  String get productMakeOffer => 'Make offer';

  @override
  String get productEditListing => 'Edit listing';

  @override
  String get productBoost => 'Sell faster';

  @override
  String get productOfferTitle => 'Make an offer';

  @override
  String productOfferSubtitle(String price) {
    return 'Listed at $price';
  }

  @override
  String get productOfferAmountLabel => 'Your offer';

  @override
  String get productOfferAmountHint => 'Enter an amount';

  @override
  String get productOfferTooHigh =>
      'Your offer cannot be higher than the asking price';

  @override
  String get productLiveTitle => 'Listing just updated';

  @override
  String productLiveUnavailable(String status) {
    return 'This item is now $status and can no longer be ordered.';
  }

  @override
  String get productLiveAvailable => 'This item is available again.';

  @override
  String productLivePrice(String previous, String current) {
    return 'The seller changed the price from $previous to $current.';
  }

  @override
  String get productLivePriceGeneric =>
      'The seller updated the price, please review before sending.';

  @override
  String get productLiveInfo => 'The seller just edited this listing.';

  @override
  String get productActionFailed => 'Couldn\'t send. Please try again.';

  @override
  String get galleryOpenFullscreen => 'View photos full screen';

  @override
  String get nearbyTitle => 'Near me';

  @override
  String get nearbySubtitle =>
      'Pre-loved finds around you, meet up and grab them';

  @override
  String get nearbyCurrentLocation => 'Current location';

  @override
  String get nearbyLocating => 'Finding your location...';

  @override
  String get nearbyChangeLocation => 'Change';

  @override
  String get nearbyRelocate => 'Update location';

  @override
  String nearbyRadiusChip(String distance) {
    return 'Within $distance';
  }

  @override
  String get nearbyRadiusTitle => 'Search radius';

  @override
  String nearbyRadiusOption(String distance) {
    return 'Within $distance';
  }

  @override
  String get listingDealBuy => 'Buy now';

  @override
  String get listingDealExchange => 'Swap';

  @override
  String get listingSortNearest => 'Nearest';

  @override
  String get listingSortNewest => 'Newest';

  @override
  String get listingSortPriceLow => 'Price: low to high';

  @override
  String get listingSortPriceHigh => 'Price: high to low';

  @override
  String get nearbyFallbackTitle => 'Showing listings around your default area';

  @override
  String get nearbyUseMyLocation => 'Use my location';

  @override
  String get nearbyOpenSettings => 'Open Settings';

  @override
  String get nearbyNoLocationTitle => 'Where should we look?';

  @override
  String get nearbyNoLocationBody =>
      'Turn on location or choose an area to see listings near you.';

  @override
  String get nearbyChooseArea => 'Choose an area';

  @override
  String get nearbyEmptyTitle => 'Nothing nearby yet';

  @override
  String get nearbyEmptyBody => 'Try a wider radius or fewer filters.';

  @override
  String nearbyExpandRadius(String distance) {
    return 'Expand to $distance';
  }

  @override
  String get nearbyLoadErrorTitle => 'Couldn\'t load nearby listings';

  @override
  String get nearbyEndOfList => 'You\'ve seen everything nearby';

  @override
  String distanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get listingSortRelevance => 'Most relevant';

  @override
  String get searchNearMe => 'Near me';

  @override
  String get searchNearMeSubtitle => 'Browse pre-loved items around you';

  @override
  String get searchTipsTitle => 'Quick search ideas';

  @override
  String get searchHistoryTitle => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear all';

  @override
  String get searchRemoveHistory => 'Remove from list';

  @override
  String get searchFillQuery => 'Use in search box';

  @override
  String get searchClearInput => 'Clear';

  @override
  String searchForQuery(String query) {
    return 'Search “$query”';
  }

  @override
  String searchEmptyTitle(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchEmptyBody =>
      'Try a shorter or different keyword, or remove some filters.';

  @override
  String get searchTryAnother => 'Change keyword';

  @override
  String get searchLoadErrorTitle => 'Couldn\'t load results';

  @override
  String get searchEndOfList => 'You\'ve seen all results';

  @override
  String searchUserSubtitle(String username, int listings) {
    return '@$username · $listings listings';
  }

  @override
  String get listingFilterTitle => 'Filters';

  @override
  String get listingFilterCategory => 'Category';

  @override
  String get listingFilterAllCategories => 'All';

  @override
  String get listingFilterCategoryError => 'Couldn\'t load categories';

  @override
  String get listingFilterPrice => 'Price range';

  @override
  String get listingFilterPriceMin => 'Min price';

  @override
  String get listingFilterPriceMax => 'Max price';

  @override
  String get listingFilterPriceAny => 'Any';

  @override
  String get listingFilterPriceHelper =>
      'Exchange-only listings (no price) are hidden when filtering by price.';

  @override
  String get listingFilterPriceInvalid => 'Min price is higher than max price.';

  @override
  String get listingFilterRangeFrom => 'From';

  @override
  String get listingFilterRangeTo => 'To';

  @override
  String get listingFilterRangeInvalid => '\"From\" is higher than \"To\".';

  @override
  String listingFilterPriceUnder(String price) {
    return 'Under $price';
  }

  @override
  String listingFilterPriceOver(String price) {
    return 'Over $price';
  }

  @override
  String listingFilterPriceBetween(String min, String max) {
    return '$min – $max';
  }

  @override
  String get listingFilterCondition => 'Condition';

  @override
  String get listingFilterDistance => 'Distance';

  @override
  String get listingFilterReset => 'Clear all';

  @override
  String get listingFilterApply => 'Apply';

  @override
  String listingFilterApplyCount(int count) {
    return 'Apply ($count)';
  }

  @override
  String priceThousands(String value) {
    return '${value}K';
  }

  @override
  String priceMillions(String value) {
    return '${value}M';
  }

  @override
  String get categoryDetailEmptyTitle => 'No listings in this category yet';

  @override
  String get categoryDetailEmptyBody =>
      'Be the first to post something in this category.';

  @override
  String get categoryDetailPostListing => 'Post a listing';

  @override
  String get categoryDetailFilteredEmptyTitle =>
      'No listings match your filters';

  @override
  String get categoryDetailFilteredEmptyBody =>
      'Try removing some filters to see more listings.';

  @override
  String get categoryDetailLoadErrorTitle => 'Couldn\'t load this category';

  @override
  String get categoryDetailEndOfList =>
      'You\'ve seen every listing in this category';

  @override
  String get wantedAlertTitle => 'Wanted alerts';

  @override
  String get wantedAlertSubtitle =>
      'Reserve what you need, get notified when it is posted';

  @override
  String wantedAlertActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active alerts',
      one: '1 active alert',
    );
    return '$_temp0';
  }

  @override
  String get wantedAlertCreate => 'Create alert';

  @override
  String get wantedAlertNew => 'New alert';

  @override
  String get wantedAlertEmptyTitle => 'No alerts yet';

  @override
  String get wantedAlertEmptyBody =>
      'Tell us what you are looking for and RoundStore will notify you as soon as something similar is posted.';

  @override
  String get wantedAlertLoadErrorTitle => 'Couldn\'t load your alerts';

  @override
  String wantedAlertNewMatches(int count) {
    return '$count new';
  }

  @override
  String wantedAlertMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get wantedAlertNoMatchYet => 'No matches yet';

  @override
  String wantedAlertLastMatched(String time) {
    return 'Last match $time';
  }

  @override
  String wantedAlertCreatedAt(String time) {
    return 'Created $time';
  }

  @override
  String get wantedAlertWatching => 'Watching';

  @override
  String get wantedAlertAnyCategory => 'Any category';

  @override
  String get wantedAlertNationwide => 'Nationwide';

  @override
  String get wantedAlertAnyPrice => 'Any price';

  @override
  String get wantedAlertAnyCondition => 'Any condition';

  @override
  String get wantedAlertAnyDeal => 'Buy or exchange';

  @override
  String wantedAlertPriceFrom(String price) {
    return 'From $price';
  }

  @override
  String wantedAlertPriceUpTo(String price) {
    return 'Up to $price';
  }

  @override
  String wantedAlertPriceRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get wantedAlertDelete => 'Delete alert';

  @override
  String get wantedAlertDeleteTitle => 'Delete this alert?';

  @override
  String wantedAlertDeleteBody(String keywords) {
    return 'RoundStore will stop notifying you about “$keywords”. You can create it again anytime.';
  }

  @override
  String get wantedAlertKeep => 'Keep';

  @override
  String get wantedAlertDeleted =>
      'Alert deleted. You won\'t get new matches for it anymore.';

  @override
  String get wantedAlertDeleteError =>
      'Couldn\'t delete the alert. Please try again.';

  @override
  String get wantedAlertSearchHint => 'What are you looking for?';

  @override
  String get wantedAlertIntroTitle => 'Search first, get alerted later';

  @override
  String get wantedAlertIntroStep1 =>
      'Type what you need and RoundStore shows similar listings right away.';

  @override
  String get wantedAlertIntroStep2 =>
      'Found a good one? Open it now, no need to wait.';

  @override
  String get wantedAlertIntroStep3 =>
      'Nothing yet? Create an alert and get a link as soon as a similar listing appears.';

  @override
  String get wantedAlertSkipToCompose => 'Skip, write the alert';

  @override
  String wantedAlertSuggestionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count similar listings available',
      one: '1 similar listing available',
    );
    return '$_temp0';
  }

  @override
  String get wantedAlertSuggestionsHint =>
      'None of these? Create an alert to hear about new ones.';

  @override
  String get wantedAlertSuggestionsEmptyTitle => 'Nothing similar yet';

  @override
  String get wantedAlertSuggestionsEmptyBody =>
      'Create an alert and RoundStore will tell you as soon as someone posts it.';

  @override
  String get wantedAlertSuggestionsErrorTitle => 'Couldn\'t load suggestions';

  @override
  String get wantedAlertSuggestionsErrorBody =>
      'You can still create the alert now.';

  @override
  String wantedAlertMatchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get wantedAlertNotRightCta => 'Not it? Create an alert';

  @override
  String get wantedAlertComposeTitle => 'Set up your alert';

  @override
  String get wantedAlertComposeSubtitle =>
      'When a similar listing is posted, RoundStore sends you a link to it.';

  @override
  String get wantedAlertKeywordsLabel => 'What you want';

  @override
  String get wantedAlertKeywordsHint => 'e.g. Canon AE-1 film camera';

  @override
  String get wantedAlertKeywordsHelper =>
      'Name, brand or model. It doesn\'t have to be exact, similar listings count too.';

  @override
  String wantedAlertKeywordsError(int min) {
    return 'Enter at least $min characters';
  }

  @override
  String get wantedAlertCriteriaTitle => 'Criteria (optional)';

  @override
  String get wantedAlertCriteriaCategory => 'Category';

  @override
  String get wantedAlertCriteriaPrice => 'Price range';

  @override
  String get wantedAlertCriteriaCondition => 'Condition';

  @override
  String get wantedAlertCriteriaDeal => 'Deal type';

  @override
  String get wantedAlertCriteriaArea => 'Area';

  @override
  String get wantedAlertEditCriteria => 'Edit criteria';

  @override
  String get wantedAlertLevelTitle => 'How close';

  @override
  String get wantedAlertLevelBroad => 'Broad';

  @override
  String get wantedAlertLevelBalanced => 'Balanced';

  @override
  String get wantedAlertLevelStrict => 'Close';

  @override
  String get wantedAlertLevelBroadDesc =>
      'Includes loosely similar listings, so you get more alerts.';

  @override
  String get wantedAlertLevelBalancedDesc =>
      'Most keywords must match, small typos are fine.';

  @override
  String get wantedAlertLevelStrictDesc =>
      'Only listings that are almost exactly what you typed.';

  @override
  String get wantedAlertPreviewTitle => 'Listings matching right now';

  @override
  String get wantedAlertPreviewEmpty =>
      'Nothing matches right now. You\'ll be notified when something is posted.';

  @override
  String get wantedAlertPreviewNeedKeywords =>
      'Enter what you want to preview matching listings.';

  @override
  String get wantedAlertSave => 'Turn on alert';

  @override
  String wantedAlertCreated(String keywords) {
    return 'Alert on for “$keywords”. RoundStore will notify you when something similar is posted.';
  }

  @override
  String get wantedAlertCreateError =>
      'Couldn\'t create the alert. Please try again.';

  @override
  String get wantedAlertNewTag => 'New';

  @override
  String get wantedAlertMatchesTitle => 'Matched listings';

  @override
  String get wantedAlertMatchesEmptyTitle => 'No matches yet';

  @override
  String get wantedAlertMatchesEmptyBody =>
      'When someone posts something similar, RoundStore notifies you and it shows up here.';

  @override
  String get wantedAlertEndOfList => 'You\'ve seen every match';

  @override
  String get wantedAlertPromptTitle => 'Not finding it?';

  @override
  String wantedAlertPromptBody(String query) {
    return 'Set an alert for “$query” and RoundStore will tell you when something similar is posted.';
  }

  @override
  String get areaNationwide => 'Nationwide';

  @override
  String get postingRulesAction => 'View rules';

  @override
  String postingQuotaUsage(int used, int limit) {
    return '$used/$limit submissions used';
  }

  @override
  String postingQuotaFull(int limit) {
    return 'All $limit submissions used';
  }

  @override
  String postingQuotaRemainingInCategory(int remaining, int limit) {
    return '$remaining/$limit submissions left in this group';
  }

  @override
  String get postingLimitTitle => 'Item group allowance used up';

  @override
  String postingLimitMessage(int limit, String category) {
    return 'You have used all $limit free submissions for $category this period. Post more with points or wait for the next allocation.';
  }

  @override
  String get postingLimitWaysTitle => 'How to get more submissions';

  @override
  String get chooseAnotherCategory => 'Other category';

  @override
  String get postingRulesTitle => 'Posting rules';

  @override
  String get postingRulesSubtitle => 'Based on item group and Business plan';

  @override
  String get postingRulePersonalUse =>
      'Both Personal and Professional accounts can buy Business plans. Feeds posts do not use listing allowances.';

  @override
  String get planPersonal => 'Personal';

  @override
  String get planBasic => 'Basic';

  @override
  String get planShop => 'Pro';

  @override
  String get devPlanTag => 'TEST';

  @override
  String get devPlanSwitchTooltip => 'Switch plan to test the UI (in-app only)';

  @override
  String get quickMenuOpen => 'Open quick menu';

  @override
  String get quickMenuClose => 'Close quick menu';

  @override
  String get quickActionPost => 'Post';

  @override
  String get quickActionPoster => 'Poster';

  @override
  String get quickActionBoost => 'Boost';

  @override
  String get quickActionStats => 'Insights';

  @override
  String get authSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get authGoogleContinue => 'Continue with Google';

  @override
  String get authGoogleLoading => 'Signing in with Google…';

  @override
  String get authGooglePopupBlocked =>
      'Your browser blocked the Google sign-in window. Allow pop-ups for this site and try again.';

  @override
  String get authGoogleNetwork =>
      'Couldn\'t reach Google. Check your connection and try again.';

  @override
  String get authGoogleUnavailable =>
      'Google sign-in isn\'t available right now. Please try again later.';

  @override
  String get authGoogleFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get authGoogleAccountDisabled =>
      'This account has been suspended or disabled.';

  @override
  String get authGoogleAccountConflict =>
      'This email is already linked to a different Google account.';

  @override
  String get draftsTitle => 'Drafts';

  @override
  String get draftsBannerTitle => 'Continue a draft';

  @override
  String draftsBannerMessage(String count) {
    return 'Unpublished listings: $count';
  }

  @override
  String get draftsBannerAction => 'View';

  @override
  String get draftUntitled => 'Untitled';

  @override
  String get draftNoCategory => 'No category yet';

  @override
  String draftEditedAt(String time) {
    return 'Edited $time';
  }

  @override
  String draftPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get draftsEmptyTitle => 'No drafts yet';

  @override
  String get draftsEmptyMessage =>
      'While posting, tap Save draft to finish it later.';

  @override
  String get draftsLoadFailedTitle => 'Couldn\'t load drafts';

  @override
  String get draftOpenFailed =>
      'Couldn\'t open this draft. It may have been published or deleted';

  @override
  String get draftDeleteTitle => 'Delete draft?';

  @override
  String get draftDeleteMessage =>
      'The draft and its uploaded photos will be deleted permanently.';

  @override
  String get draftDeleteConfirm => 'Delete draft';

  @override
  String get draftDeleted => 'Draft deleted';

  @override
  String draftDeletedNamed(String title) {
    return 'Deleted draft “$title”';
  }

  @override
  String get draftDeleteFailed =>
      'Couldn\'t delete the draft, please try again';

  @override
  String get leaveDraftTitle => 'Save before leaving?';

  @override
  String get leaveDraftMessage =>
      'You have unsaved changes. Save a draft to finish it later.';

  @override
  String get leaveDraftSave => 'Save draft and leave';

  @override
  String get leaveDraftDiscard => 'Leave without saving';

  @override
  String draftLimitTitle(int limit) {
    return '$limit drafts reached';
  }

  @override
  String get draftLimitTitleUnknown => 'Draft limit reached';

  @override
  String draftLimitMessage(int limit) {
    return 'Your account can keep up to $limit drafts. Publish or delete an old draft to save this one.';
  }

  @override
  String get draftLimitMessageUnknown =>
      'Your account has reached its draft limit. Publish or delete an old draft to save this one.';

  @override
  String get draftLimitViewDrafts => 'View drafts';

  @override
  String draftsQuota(int used, int limit) {
    return '$used/$limit drafts';
  }

  @override
  String get listingImageTooLarge =>
      'A photo is too large (max 5 MB). Remove it or pick another one.';

  @override
  String get listingImageUnsupported =>
      'A photo has an unsupported format (JPEG, PNG or WebP only). Remove it or pick another one.';

  @override
  String listingImageMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos are no longer on this device and were removed',
      one: '1 photo is no longer on this device and was removed',
    );
    return '$_temp0. Pick them again, then save.';
  }

  @override
  String get listingSaveNetworkError =>
      'Couldn\'t reach the server. What was saved is kept, please try again.';

  @override
  String get feedReply => 'Reply';

  @override
  String get feedHideReplies => 'Hide replies';

  @override
  String feedViewReplies(int count) {
    return 'View $count replies';
  }

  @override
  String feedReplyTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get feedCancelReply => 'Cancel reply';

  @override
  String get feedMoreComments => 'Load more comments';

  @override
  String get creditTitle => 'RoundStore Points';

  @override
  String get creditAvailable => 'Available points';

  @override
  String creditPoints(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount points',
      one: '$amount point',
    );
    return '$_temp0';
  }

  @override
  String get creditUnit => 'points';

  @override
  String get creditPaidLabel => 'Purchased';

  @override
  String get creditBonusLabel => 'Bonus';

  @override
  String get creditHeldLabel => 'On hold';

  @override
  String creditBonusExpiry(String date) {
    return 'Bonus points start expiring on $date.';
  }

  @override
  String get creditHeldHint =>
      'Points on hold belong to listings awaiting review and come back if a listing is rejected.';

  @override
  String get creditTopupAction => 'Buy points';

  @override
  String get creditEmptyHistory => 'No point activity yet';

  @override
  String get creditLoadError => 'Couldn\'t load your points';

  @override
  String get creditHistoryTitle => 'Points history';

  @override
  String get creditFilterAll => 'All';

  @override
  String get creditFilterTopup => 'Purchases';

  @override
  String get creditFilterSpend => 'Spent';

  @override
  String get creditFilterRefund => 'Refunds';

  @override
  String get creditTxnTopup => 'Points purchase';

  @override
  String get creditTxnBonus => 'Bonus points';

  @override
  String get creditTxnSpend => 'Points spent';

  @override
  String get creditTxnRefund => 'Points refunded';

  @override
  String get creditTxnExpire => 'Points expired';

  @override
  String get creditTxnAdjust => 'Adjustment';

  @override
  String creditTxnOrder(String code) {
    return 'Order $code';
  }

  @override
  String get creditTopupTitle => 'Choose a pack';

  @override
  String get creditRate =>
      '1 point = 1 VND: top up 20,000 VND to get 20,000 points.';

  @override
  String get creditPopular => 'Popular';

  @override
  String creditBonusTag(String amount) {
    return '+$amount bonus';
  }

  @override
  String get creditNoBonus => 'No bonus';

  @override
  String get creditTerms =>
      'Points can only be used in RoundStore. They can\'t be cashed out or transferred to anyone. Bonus points are used first and expire after 90 days.';

  @override
  String creditContinue(String price) {
    return 'Continue · $price';
  }

  @override
  String get creditConfirmTitle => 'Confirm purchase';

  @override
  String get creditSummaryPack => 'Pack';

  @override
  String get creditSummaryReceive => 'You get';

  @override
  String get creditSummaryTotal => 'Total';

  @override
  String creditReceiveWithBonus(String total, String bonus) {
    return '$total points ($bonus bonus)';
  }

  @override
  String get creditPayMethodTitle => 'Payment method';

  @override
  String get creditMethodVietqr => 'VietQR bank transfer';

  @override
  String get creditMethodVietqrDesc =>
      'Scan with any banking app. Points arrive when the money does.';

  @override
  String get creditSandboxNote =>
      'Test mode (sandbox): no real money is charged.';

  @override
  String get creditAgree =>
      'I agree that points can\'t be exchanged back for cash, unless a payment fails or is charged twice.';

  @override
  String creditPayAction(String price) {
    return 'Pay $price';
  }

  @override
  String get creditPayBankTitle => 'VietQR bank transfer';

  @override
  String get creditOrderCode => 'Order code';

  @override
  String get creditSimulateTitle =>
      'Simulate the payment result (test mode only)';

  @override
  String get creditSimulateSuccess => 'Paid';

  @override
  String get creditSimulateFail => 'Failed';

  @override
  String get creditScanQr => 'Scan with any banking app';

  @override
  String get creditAccountNo => 'Account number';

  @override
  String get creditAccountName => 'Account name';

  @override
  String get creditTransferContent => 'Transfer note';

  @override
  String creditQrCountdown(String time) {
    return 'Code expires in $time';
  }

  @override
  String get creditQrExpired => 'Code expired';

  @override
  String get creditQrExpiredNote =>
      'This code has expired. Please don\'t transfer using it.';

  @override
  String get creditQrRenew => 'Get a new code';

  @override
  String get creditQrReminder =>
      'Transfer the exact amount with this note before the timer runs out. A late transfer is added to your wallet as points.';

  @override
  String get creditWaitingTransfer =>
      'Waiting for your transfer. Keep the transfer note as is so the points arrive automatically.';

  @override
  String get creditVietQrUnavailable =>
      'The receiving bank account isn\'t set up on the server yet.';

  @override
  String get creditCopied => 'Copied';

  @override
  String get creditCopy => 'Copy';

  @override
  String get creditCancelOrder => 'Cancel order';

  @override
  String get creditResultTitle => 'Result';

  @override
  String get creditSuccessTitle => 'Purchase complete';

  @override
  String creditSuccessAmount(String amount) {
    return '+$amount points';
  }

  @override
  String get creditSuccessBody => 'The points are in your wallet.';

  @override
  String get creditPendingTitle => 'Waiting for confirmation';

  @override
  String get creditPendingBody =>
      'Your points will arrive as soon as the payment is confirmed. You can leave this page.';

  @override
  String get creditFailTitle => 'Purchase not completed';

  @override
  String get creditFailBody =>
      'The payment was cancelled or expired. You haven\'t been charged.';

  @override
  String get creditCheckAgain => 'Check again';

  @override
  String get creditTryAgain => 'Try again';

  @override
  String get creditDone => 'Done';

  @override
  String get creditBackToWallet => 'Back to wallet';

  @override
  String get creditErrorTooManyPending =>
      'You have too many unpaid orders. Wait 15 minutes for them to expire or cancel one.';

  @override
  String get creditErrorGeneric => 'Something went wrong, please try again.';

  @override
  String get creditPackagesError => 'Couldn\'t load point packs';

  @override
  String get postingLimitTotalTitle => 'Free submissions used up';

  @override
  String postingLimitTotalMessage(int limit) {
    return 'You have used all $limit free submissions for this period. Check the item group for its next reset date.';
  }

  @override
  String postingLimitRecentMessage(String category, int days) {
    return 'The free allowance for $category has been used this period. Check the next reset date or post more with points.';
  }

  @override
  String postingPayTitle(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Post this listing for $creditsString points';
  }

  @override
  String postingPayBalance(int available) {
    final intl.NumberFormat availableNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String availableString = availableNumberFormat.format(available);

    return 'Your wallet: $availableString points';
  }

  @override
  String get postingPayNote =>
      'Points are held when you submit and only spent once the listing is approved. Rejected listings get their points back.';

  @override
  String postingPayMissing(int missing) {
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'You need $missingString more points.';
  }

  @override
  String postingPayContinue(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Continue · $creditsString points';
  }

  @override
  String postingPayPublish(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Post · $creditsString points';
  }

  @override
  String get postingTopUp => 'Buy points';

  @override
  String get postingFreeWaysTitle => 'Or wait for more free submissions';

  @override
  String postingQuotaPaidHint(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Out of submissions? Post more with points, from $creditsString points per listing.';
  }

  @override
  String get accReactivate => 'Reactivate';

  @override
  String get accReactivated => 'Listing reactivated';

  @override
  String get accExtend => 'Extend listing';

  @override
  String accExtendPay(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Extend · $creditsString points';
  }

  @override
  String postingPayReactivate(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Reactivate · $creditsString points';
  }

  @override
  String get postingLater => 'Later';

  @override
  String get duplicateActiveTitle => 'You already posted this';

  @override
  String get duplicateActiveMessage =>
      'A matching listing of yours is live or waiting for review, so there is no need to post it again.';

  @override
  String get duplicateInactiveTitle => 'Reuse your old listing?';

  @override
  String get duplicateInactiveMessage =>
      'You have a matching listing that is hidden or expired. Reactivate it to keep its views and saves.';

  @override
  String get duplicateOpenOld => 'See old listing';

  @override
  String get duplicatePostNew => 'Post new anyway';

  @override
  String get contentFlagTitle => 'This listing may be rejected';

  @override
  String get contentFlagMessage =>
      'Your listing has content that is often rejected. Edit it to get approved faster: chat through RoundStore messages instead of sharing phone numbers or links.';

  @override
  String get contentFlagContact => 'Phone number / outside contact';

  @override
  String get contentFlagLink => 'Link';

  @override
  String get contentFlagBanned => 'Words about banned goods';

  @override
  String get contentFlagEdit => 'Edit';

  @override
  String get contentFlagSendAnyway => 'Submit anyway';

  @override
  String postingPayReactivateTitle(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Show this listing again for $creditsString points';
  }

  @override
  String get postingPayNowNote =>
      'Points are spent as soon as the listing is shown again, no new review needed.';

  @override
  String get boostSheetMessage =>
      'Your listing moves to the top of the list for 24 hours.';

  @override
  String boostFreeNote(int left, int perMonth) {
    return 'Uses 1 free boost from your plan, $left/$perMonth left this month.';
  }

  @override
  String boostPayNote(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Costs $creditsString points, spent right away.';
  }

  @override
  String boostDiscountNote(int percent) {
    return 'Your plan gets $percent% off.';
  }

  @override
  String get boostUseFree => 'Boost for free';

  @override
  String boostPay(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Boost · $creditsString points';
  }

  @override
  String get boostDone => 'Listing boosted to the top';

  @override
  String boostTooSoon(int hours) {
    return 'This listing was just boosted. You can boost it again in $hours hours.';
  }

  @override
  String get plansTitle => 'Business plans';

  @override
  String get plansSubtitle => 'All categories · Pay with points';

  @override
  String get plansCurrent => 'Current plan';

  @override
  String plansCurrentUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get plansBuy => 'Get this plan';

  @override
  String get plansRenew => 'Renew';

  @override
  String get plansUpgrade => 'Upgrade';

  @override
  String get plansDowngrade => 'Downgrade';

  @override
  String get plansInUse => 'Current';

  @override
  String get plansAutoRenew => 'Auto-renew';

  @override
  String get plansAutoRenewHint =>
      'When the plan ends we deduct points for the next period. Turn it off any time on this page.';

  @override
  String plansRenewalOn(String plan, String date, String price) {
    return '$plan renews on $date for $price';
  }

  @override
  String plansRenewalScheduled(String plan, String date, String price) {
    return 'Next period: $plan from $date for $price';
  }

  @override
  String plansRenewalOff(String date) {
    return 'Ends on $date, then your account moves to the Free plan';
  }

  @override
  String get plansRenewalCancel => 'Keep current plan';

  @override
  String get plansScheduled => 'Scheduled';

  @override
  String plansDowngradeTitle(String plan) {
    return 'Switch to $plan?';
  }

  @override
  String plansDowngradeBody(
    String current,
    String date,
    String plan,
    String price,
  ) {
    return '$current stays active until $date. On that day your account moves to $plan and $price are deducted.';
  }

  @override
  String plansDowngradeFreeBody(String current, String date) {
    return '$current stays active until $date. After that your account moves to the Free plan and no points are deducted.';
  }

  @override
  String get plansRenewalSaved => 'Next period saved';

  @override
  String get plansNote =>
      'Upgrading credits the unused value of your current plan and starts a new period immediately. Renewing the same plan adds time to its existing expiry date. Downgrading takes effect when your current plan ends.';

  @override
  String get plansCheckoutPrice => 'Plan price';

  @override
  String get plansCheckoutCredit => 'Credit for unused days';

  @override
  String get plansCheckoutTotal => 'To pay';

  @override
  String get plansCheckoutUntil => 'Active until';

  @override
  String plansCredits(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString points';
  }

  @override
  String plansPay(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Pay $amountString points';
  }

  @override
  String plansActivated(String name) {
    return '$name plan activated';
  }

  @override
  String get plansLoadError => 'Couldn\'t load plans.';

  @override
  String get plansActionError => 'Something went wrong. Please try again.';

  @override
  String get plansUpgradeAction => 'Upgrade plan';

  @override
  String get postingUpgradeHint => 'Need more listings? Upgrade your plan';

  @override
  String get hotSaleTitle => 'Spotlight';

  @override
  String get homeLikesTitle => 'Likes';

  @override
  String get featureAction => 'Put on Spotlight';

  @override
  String featureDays(int days) {
    return '$days days';
  }

  @override
  String featurePay(int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return 'Buy · $creditsString points';
  }

  @override
  String get featureDone => 'Your listing is on Spotlight';

  @override
  String featureRunning(String date) {
    return 'This listing is on Spotlight until $date.';
  }

  @override
  String get featureNoOptions => 'No Spotlight packages are on sale right now.';

  @override
  String accExpiresOn(String date, int days) {
    return 'Expires $date · $days days left';
  }

  @override
  String accExpiredOn(String date) {
    return 'Expired $date';
  }

  @override
  String get hotSaleSubtitle =>
      'Listings sellers are promoting right now, updated all the time.';

  @override
  String get hotSaleLoadError => 'Couldn\'t load Spotlight listings';

  @override
  String get hotSaleEmptyTitle => 'No Spotlight listings yet';

  @override
  String get hotSaleEmptyBody =>
      'Listings that sellers put on Spotlight will show up here.';

  @override
  String get hotSaleEnd => 'You\'ve seen all Spotlight listings';

  @override
  String get displayDaysTitle => 'Display time';

  @override
  String displayDaysFree(int days) {
    return 'Free · $days days';
  }

  @override
  String displayDaysPlus(int days) {
    return '+$days days';
  }

  @override
  String displayDaysRange(String start, String end, int days) {
    return '$start → $end · $days days';
  }

  @override
  String get displayDaysStart => 'Starts';

  @override
  String get displayDaysEnd => 'Ends';

  @override
  String get displayDaysToday => 'Today, once approved';

  @override
  String displayDaysIncluded(Object free) {
    return 'Your plan shows listings for $free days in every category.';
  }

  @override
  String displayDaysExtraPrice(int days, int credits) {
    final intl.NumberFormat creditsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String creditsString = creditsNumberFormat.format(credits);

    return '$days extra days: $creditsString points';
  }

  @override
  String get displayDaysNoCharge => 'Free';

  @override
  String get displayDaysPayNote =>
      'Points are held when you post, charged on approval and refunded if rejected.';

  @override
  String get displayDaysDone => 'Done';

  @override
  String get displayDaysCardHint => 'Tap to schedule the start date';

  @override
  String displayDaysScheduled(String date) {
    return 'Scheduled from $date';
  }

  @override
  String extendNewEnd(String date) {
    return 'New end date: $date';
  }

  @override
  String extendCurrentEnd(String date) {
    return 'Showing until $date';
  }

  @override
  String get extendChargeNote =>
      'Points are charged now, no new review needed.';

  @override
  String accExtendedDays(int days) {
    return 'Extended by $days days';
  }

  @override
  String get displayDaysTodayShort => 'Today';

  @override
  String get displayDaysShortTitle => 'Not enough points for extra days';

  @override
  String displayDaysShortBody(int missing) {
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'You need $missingString more points for the extra days. Top up, or post with the free days.';
  }

  @override
  String displayDaysUseFree(int days) {
    return 'Post with $days free days';
  }

  @override
  String get promoTitle => 'Promote listing';

  @override
  String get promoNotPromotable =>
      'This listing isn\'t visible, so it can\'t be promoted. Show it again in Manage listings, then come back.';

  @override
  String promoBoostRunning(String date) {
    return 'At the top of the list until $date';
  }

  @override
  String promoBoostAgainAt(String date) {
    return 'Boost again after $date';
  }

  @override
  String get promoRunning => 'Running';

  @override
  String get promoHistoryTitle => 'Recent promotions';

  @override
  String promoHistoryFeature(int days) {
    return 'Spotlight $days days';
  }

  @override
  String get promoFree => 'Free';

  @override
  String get promoEnded => 'Ended';

  @override
  String get promoLoadError => 'Couldn\'t load promotion info';

  @override
  String promoBalanceAfter(int left) {
    final intl.NumberFormat leftNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String leftString = leftNumberFormat.format(left);

    return '$leftString points left in your wallet after paying.';
  }

  @override
  String get promoPickEmpty => 'You have no visible listings yet.';

  @override
  String get hubTitle => 'Promotions';

  @override
  String hubFreeBoosts(int left, int perMonth) {
    return '$left/$perMonth free boosts left';
  }

  @override
  String hubThisMonth(int boosts, int features) {
    return 'This month: $boosts boosts · $features Spotlight';
  }

  @override
  String get hubFilterAll => 'All';

  @override
  String get hubFilterRunning => 'Promoted';

  @override
  String get hubFilterExpiring => 'Expiring soon';

  @override
  String get hubFilterIdle => 'Not promoted';

  @override
  String hubBoostedFor(String time) {
    return 'Boosted · $time left';
  }

  @override
  String hubFeaturedFor(String time) {
    return 'Spotlight · $time left';
  }

  @override
  String hubExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String hubHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String hubDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get hubDetails => 'Details';

  @override
  String get hubEmptyRunning =>
      'No listing is boosted or on Spotlight right now.';

  @override
  String get hubEmptyExpiring => 'No listing expires in the next 7 days.';

  @override
  String get hubEmptyIdle => 'All your listings are being promoted.';

  @override
  String hubExpiringTip(int count) {
    return '$count listings expiring soon: extend them so they stay visible.';
  }

  @override
  String get insTitle => 'Insights';

  @override
  String get insViews => 'Views';

  @override
  String insUp(int percent) {
    return 'Up $percent% vs previous period';
  }

  @override
  String insDown(int percent) {
    return 'Down $percent% vs previous period';
  }

  @override
  String get insSame => 'Same as previous period';

  @override
  String get insChartTitle => 'Views per day';

  @override
  String get insChartHint => 'Tap a bar to see that day';

  @override
  String get insTopTitle => 'Most viewed listings';

  @override
  String get insTopEmpty => 'No visible listings yet.';

  @override
  String get insLoadError => 'Couldn\'t load insights';

  @override
  String get spTitle => 'Partner posters';

  @override
  String get spCreate => 'Book a poster';

  @override
  String get spLoadError => 'Couldn\'t load posters';

  @override
  String get spPartnerTitle => 'Posters are for RoundStore Partners';

  @override
  String get spPartnerBody =>
      'Become a RoundStore Partner to book posters on the home banner. Approved posters run until their end date.';

  @override
  String get spSlots => 'Posters at once';

  @override
  String get spMonthly => 'Booked this month';

  @override
  String spCooldown(String date) {
    return 'You can\'t book posters until $date because posters were rejected several times.';
  }

  @override
  String spRules(int slots) {
    return '1200×600 image (2:1). The home page has $slots poster slots, first come first served. Credits are held when you submit and charged on approval; rejected or cancelled before start is fully refunded.';
  }

  @override
  String spMonthlyFull(int limit) {
    return 'You\'ve booked all $limit posters for this month.';
  }

  @override
  String get spFilterAll => 'All';

  @override
  String get spFilterRunning => 'Running';

  @override
  String get spFilterPending => 'In review';

  @override
  String get spFilterScheduled => 'Scheduled';

  @override
  String get spFilterRejected => 'Rejected';

  @override
  String get spFilterEnded => 'Ended';

  @override
  String get spStateStopped => 'Stopped';

  @override
  String get spEmpty => 'No posters yet';

  @override
  String get spEmptyBody =>
      'Book your first poster to promote your deals on the home page.';

  @override
  String get spEmptyFilter => 'No posters here.';

  @override
  String spDates(String start, String end, int days, int price) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$start – $end · $daysString days · $priceString credits';
  }

  @override
  String spOpensListing(String title) {
    return 'Opens listing: $title';
  }

  @override
  String spRejectedReason(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get spReasonWrongSize => 'Wrong image size';

  @override
  String get spReasonMisleadingPrice => 'Misleading price or offer';

  @override
  String get spReasonBrandMisuse =>
      'Uses a logo or brand the Partner doesn\'t own';

  @override
  String get spReasonProhibited => 'Prohibited content';

  @override
  String get spReasonTooMuchText => 'Too much text on the image';

  @override
  String get spReasonOther => 'Other reason';

  @override
  String get spEdit => 'Edit';

  @override
  String get spStop => 'Stop';

  @override
  String get spCancel => 'Cancel and refund';

  @override
  String get spStopTitle => 'Stop this poster?';

  @override
  String get spStopBody =>
      'The poster stops right away, can\'t be restarted and isn\'t refunded.';

  @override
  String get spCancelTitle => 'Cancel this poster?';

  @override
  String spCancelBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'The poster hasn\'t started, so you get all $priceString credits back and the slot is released.';
  }

  @override
  String get spConfirmStop => 'Stop poster';

  @override
  String get spConfirmCancel => 'Cancel poster';

  @override
  String get spKeep => 'Keep';

  @override
  String get spStopped => 'Poster stopped';

  @override
  String get spNewTitle => 'Book a poster';

  @override
  String get spEditTitle => 'Edit pending poster';

  @override
  String get spImage => 'Poster image';

  @override
  String get spPickImage => 'Choose a 1200×600 image';

  @override
  String get spChangeImage => 'Change image';

  @override
  String get spImageHint =>
      'Pick any image, then drag and zoom it into the 2:1 frame. Put the text in the image itself.';

  @override
  String get spImageRequired => 'Choose a poster image.';

  @override
  String get spName => 'Campaign name';

  @override
  String get spNameHint => 'e.g. Phone week up to 20% off';

  @override
  String get spNameHelper =>
      'Not drawn on the image; used by screen readers and to keep track.';

  @override
  String get spNameRequired => 'Enter a campaign name.';

  @override
  String get spOpens => 'When people tap the poster';

  @override
  String get spOpenListing => 'Open a listing';

  @override
  String get spChooseListing => 'Choose listing';

  @override
  String get spNoListings => 'You have no listings for sale.';

  @override
  String get spListingRequired => 'Choose a listing.';

  @override
  String get spStart => 'Start date';

  @override
  String get spStartNow => 'As soon as approved';

  @override
  String get spStartOn => 'Pick a date';

  @override
  String spEndsOn(String date) {
    return 'Ends around $date';
  }

  @override
  String get spSubmitted =>
      'Poster submitted and credits held; an admin will review it within about 24 hours.';

  @override
  String get spErrSlotFull =>
      'The home banner is full for these dates. Pick another date.';

  @override
  String get spErrMonthly =>
      'You\'ve booked the maximum posters for this month.';

  @override
  String get spErrCooldown => 'Poster booking is temporarily locked for you.';

  @override
  String get spErrPartner =>
      'Only active RoundStore Partners can book posters.';

  @override
  String get spErrListing =>
      'This listing is no longer for sale, pick another one.';

  @override
  String get spErrStartLate => 'The start date can be at most 14 days ahead.';

  @override
  String get spErrImage => 'Couldn\'t upload the image. Try another one.';

  @override
  String get spErrNotEditable =>
      'This poster can no longer be edited or cancelled.';

  @override
  String get spErrGeneric => 'Something went wrong. Please try again.';

  @override
  String get spSchedule => 'Package and schedule';

  @override
  String get spCropTitle => 'Adjust poster';

  @override
  String get spAdjust => 'Adjust again';

  @override
  String get cropDone => 'Use this image';

  @override
  String get cropFill => 'Fill frame';

  @override
  String get cropFit => 'Show whole image';

  @override
  String get cropZoom => 'Zoom';

  @override
  String get cropHint =>
      'Drag to move; pinch or use the slider to zoom. Empty space is filled with the background you pick.';

  @override
  String get cropLowRes =>
      'The image is small for this frame and may look blurry. Zoom out or pick a larger image.';

  @override
  String get cropLoadError => 'Couldn\'t open this image. Try another one.';

  @override
  String get accAvatarCropTitle => 'Adjust profile photo';

  @override
  String get accNotProvided => 'Not provided';

  @override
  String get accDisplayNameHint => 'e.g. Jane Doe';

  @override
  String get accUsernameHelper =>
      '3–30 characters: lowercase letters, numbers, dots or underscores. Can be changed once every 14 days.';

  @override
  String get accBioHint => 'A few lines about yourself';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get cropBackground => 'Background';

  @override
  String get cropBgBlur => 'Blur';

  @override
  String get cropBgAuto => 'Match';

  @override
  String get cropBgWhite => 'White';

  @override
  String get cropBgBlack => 'Black';

  @override
  String get cropTrim => 'Remove plain borders';

  @override
  String get cropTrimOn => 'Plain borders removed';

  @override
  String get msChangeCover => 'Change cover';

  @override
  String get msCoverCropTitle => 'Adjust cover';

  @override
  String get followingHubTitle => 'Following';

  @override
  String get followingHubSubtitle => 'New from partners and people you follow';

  @override
  String get followingHubOnboardSubtitle =>
      'Pick a few partners to get started';

  @override
  String get followingHubManage => 'Manage who you follow';

  @override
  String get followingHubPeopleTitle => 'People you follow';

  @override
  String get followingHubSeeAll => 'See all';

  @override
  String get followingHubFeedTitle => 'New from partners you follow';

  @override
  String get followingHubFeedHint => 'Pick a partner to see only its listings';

  @override
  String get followingHubAll => 'All';

  @override
  String get followingHubOpenProfile => 'View profile';

  @override
  String get followingHubSuggestHint =>
      'Based on categories you browse and save';

  @override
  String get followingHubOnboardTitle =>
      'Follow partners so you never miss new listings';

  @override
  String get followingHubOnboardBody =>
      'Tap Follow on the partners below and their new listings will show up here.';

  @override
  String get followingHubBenefitFeed =>
      'New listings from every partner in one place';

  @override
  String get followingHubBenefitFilter => 'Filter by partner in one tap';

  @override
  String get followingHubBenefitVerified =>
      'Only partners verified by RoundStore';

  @override
  String get followingHubNoSuggestions => 'No partners to suggest yet';

  @override
  String followingHubSeeFeed(int count) {
    return 'See new listings from $count partners';
  }

  @override
  String get followingHubPostsTitle => 'Recent posts';

  @override
  String get followingHubPostsHint => 'New posts from people you follow';

  @override
  String get followingHubForYouTitle => 'Partners for you';

  @override
  String get followingHubPartner => 'Partner';

  @override
  String get editListingTitle => 'Edit listing';

  @override
  String get editSubmit => 'Submit for review';

  @override
  String get editSubmittedLive =>
      'Edit submitted. Buyers keep seeing the current version until it is approved';

  @override
  String get editSubmitted =>
      'Changes saved, your listing is waiting for review again';

  @override
  String get editNoticeLive =>
      'Buyers keep seeing the current version until your edit is approved. Boosts, Spotlight and applied discounts stay as they are.';

  @override
  String get editNoticeCategoryLocked =>
      'The category of an approved listing can\'t be changed.';

  @override
  String get editNoticeReview =>
      'After editing, your listing is reviewed again before it shows.';

  @override
  String editRejectedReason(String reason) {
    return 'Last time it was rejected: $reason';
  }

  @override
  String get editLoadFailed =>
      'Couldn\'t open this listing for editing. Please try again.';

  @override
  String get leaveEditTitle => 'Discard your changes?';

  @override
  String get leaveEditMessage =>
      'What you just edited won\'t be saved. The listing stays as it was.';

  @override
  String get leaveEditDiscard => 'Discard changes';

  @override
  String get leaveEditKeep => 'Keep editing';

  @override
  String get accEditPending => 'Edit waiting for review';

  @override
  String accEditRejected(String reason) {
    return 'Edit rejected: $reason';
  }

  @override
  String get accDiscardEdit => 'Discard edit';

  @override
  String get accEditDiscarded =>
      'Edit discarded, the listing keeps its current version';

  @override
  String get accDiscardEditFailed =>
      'Couldn\'t discard the edit. Please try again.';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsFilterListing => 'Listings';

  @override
  String get notificationsFilterWallet => 'Point wallet';

  @override
  String get notificationsFilterActivity => 'Activity';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'When your listings are reviewed, someone shows interest or your Points change, you\'ll see it here.';

  @override
  String get notificationsEmptyFiltered => 'Nothing in this section';

  @override
  String get notificationsLoadError => 'Couldn\'t load notifications';

  @override
  String get notificationsDelete => 'Delete';

  @override
  String get notificationsDeleted => 'Notification deleted';

  @override
  String get notificationsDeleteFailed =>
      'Couldn\'t delete the notification. Please try again.';

  @override
  String notifReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get notifListingApprovedTitle => 'Listing approved successfully';

  @override
  String notifListingApprovedBody(String title) {
    return '\"$title\" has been approved. Take a look!';
  }

  @override
  String notifListingScheduledBody(String title) {
    return '\"$title\" will go live on its scheduled date.';
  }

  @override
  String get notifListingRejectedTitle => 'Listing rejected';

  @override
  String notifListingRejectedBody(String title) {
    return '\"$title\" was not approved.';
  }

  @override
  String get notifListingChangesTitle => 'Listing needs changes';

  @override
  String notifListingChangesBody(String title) {
    return 'Update \"$title\" to get it approved.';
  }

  @override
  String get notifListingRemovedTitle => 'Listing removed';

  @override
  String notifListingRemovedBody(String title) {
    return '\"$title\" was removed from RoundStore.';
  }

  @override
  String get notifEditApprovedTitle => 'Edit approved';

  @override
  String notifEditApprovedBody(String title) {
    return 'The new version of \"$title\" is now live.';
  }

  @override
  String get notifEditRejectedTitle => 'Edit not approved';

  @override
  String notifEditRejectedBody(String title) {
    return '\"$title\" keeps showing its previous version.';
  }

  @override
  String get notifListingExpiringTitle => 'Listing expiring soon';

  @override
  String notifListingExpiringBody(String title, int days) {
    return '\"$title\" has $days days left.';
  }

  @override
  String get notifListingExpiredTitle => 'Listing expired';

  @override
  String notifListingExpiredBody(String title) {
    return '\"$title\" is no longer shown. Renew it to keep selling.';
  }

  @override
  String get notifTopupSuccessTitle => 'Top-up successful';

  @override
  String notifTopupSuccessBody(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'You received $amountString Points.';
  }

  @override
  String notifTopupSuccessBonusBody(int amount, int bonus) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);
    final intl.NumberFormat bonusNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String bonusString = bonusNumberFormat.format(bonus);

    return 'You received $amountString Points (+$bonusString bonus Points).';
  }

  @override
  String get notifTopupFailedTitle => 'Top-up not completed';

  @override
  String notifTopupFailedBody(String code) {
    return 'Order $code was not paid. Your Points are unchanged.';
  }

  @override
  String get notifRefundTitle => 'Points refunded';

  @override
  String notifRefundBody(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '$amountString Points were refunded to your wallet.';
  }

  @override
  String get notifBonusExpiringTitle => 'Bonus Points expiring';

  @override
  String notifBonusExpiringBody(int amount, int days) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '$amountString bonus Points expire in $days days.';
  }

  @override
  String get notifBoostStartedTitle => 'Listing boosted';

  @override
  String notifBoostStartedBody(String title, int days) {
    return '\"$title\" is pinned to the top for $days days.';
  }

  @override
  String get notifBoostEndedTitle => 'Boost ended';

  @override
  String notifBoostEndedBody(String title) {
    return 'The boost for \"$title\" has ended.';
  }

  @override
  String get notifWantedMatchTitle => 'New match for your wanted alert';

  @override
  String notifWantedMatchBody(String title, String keywords) {
    return '\"$title\" matches \"$keywords\".';
  }

  @override
  String get notifNewFollowerTitle => 'New follower';

  @override
  String notifNewFollowerBody(String name) {
    return '$name started following you.';
  }

  @override
  String get notifFavoritedTitle => 'Someone likes your listing';

  @override
  String notifFavoritedBody(String name, String title) {
    return '$name saved \"$title\".';
  }

  @override
  String get notifListingPublishedTitle => 'Listing is now live';

  @override
  String notifListingPublishedBody(String title) {
    return '\"$title\" reached its scheduled date and is now visible to buyers.';
  }

  @override
  String get notifAutoExtendedTitle => 'Listing auto-renewed';

  @override
  String notifAutoExtendedBody(String title, int days, int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '\"$title\" was renewed for $days more days, $amountString Points deducted.';
  }

  @override
  String get notifAutoExtendFailedTitle => 'Not enough Points to auto-renew';

  @override
  String notifAutoExtendFailedBody(String title) {
    return '\"$title\" is about to expire but your wallet doesn\'t have enough Points to renew it. Top up to keep it visible.';
  }

  @override
  String get notifFeatureStartedTitle => 'Listing is in Spotlight';

  @override
  String notifFeatureStartedBody(String title, int days) {
    return '\"$title\" is in the Spotlight section for $days days.';
  }

  @override
  String get notifFeatureEndedTitle => 'Spotlight has ended';

  @override
  String notifFeatureEndedBody(String title) {
    return '\"$title\" has left the Spotlight section.';
  }

  @override
  String notifRefundIncluded(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '$amountString Points were refunded to your wallet.';
  }

  @override
  String get notifOrderRejectedTitle => 'Order rejected';

  @override
  String notifPlanOrderRejectedBody(String plan) {
    return 'Your order for the $plan plan was not confirmed.';
  }

  @override
  String notifPromotionOrderRejectedBody(String name, String title) {
    return 'Your $name order for \"$title\" was not confirmed.';
  }

  @override
  String get notifPlanActivatedTitle => 'Plan activated';

  @override
  String notifPlanActivatedBody(String plan, String date) {
    return 'The $plan plan is active until $date.';
  }

  @override
  String get notifPlanExpiringTitle => 'Plan expiring soon';

  @override
  String notifPlanExpiringBody(String plan, String date) {
    return 'The $plan plan expires on $date. Renew to keep your posting limits.';
  }

  @override
  String get notifPlanExpiredTitle => 'Plan expired';

  @override
  String notifPlanExpiredBody(String plan) {
    return 'The $plan plan has expired and your account is back on the Personal plan. Renew to get its limits back.';
  }

  @override
  String get notifPlanAutoRenewedTitle => 'Plan renewed automatically';

  @override
  String notifPlanAutoRenewedBody(String plan, String date) {
    return 'The $plan plan renewed automatically and is active until $date.';
  }

  @override
  String notifPlanExpiringAutoBody(String plan, String date) {
    return 'The $plan plan renews automatically on $date. Keep enough points in your wallet.';
  }

  @override
  String get notifPlanRenewFailedTitle => 'Couldn\'t renew your plan';

  @override
  String notifPlanRenewFailedBody(String plan, int missing) {
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'Your wallet was $missingString points short to renew the $plan plan. Your account moved to the Free plan; top up and buy again to continue.';
  }

  @override
  String notifPlanRenewUnavailableBody(String plan) {
    return 'The $plan plan is no longer sold, so it wasn\'t renewed. Your account moved to the Free plan.';
  }

  @override
  String get notifPosterApprovedTitle => 'Poster approved';

  @override
  String notifPosterApprovedBody(String title) {
    return 'Poster \"$title\" was approved and will appear on the home page as scheduled.';
  }

  @override
  String get notifPosterRejectedTitle => 'Poster rejected';

  @override
  String notifPosterRejectedBody(String title) {
    return 'Poster \"$title\" was not approved.';
  }

  @override
  String get notifPartnerApprovedTitle => 'You are now a RoundStore partner';

  @override
  String get notifPartnerApprovedBody =>
      'Your listings now show your partner badge and policy. You can book sponsored posters.';

  @override
  String get notifPartnerRejectedTitle => 'Partner application declined';

  @override
  String get notifPartnerRejectedBody =>
      'Update your documents and submit your partner application again.';

  @override
  String get creditBonusSheetTitle => 'Bonus points and expiry';

  @override
  String get creditBonusSheetHint =>
      'Bonus points are spent before paid points, the ones expiring soonest first. Unused bonus points are removed when they expire.';

  @override
  String get creditBonusFromTopup => 'Top-up bonus';

  @override
  String get creditBonusFromRefund => 'Refunded points';

  @override
  String creditBonusReceived(String date) {
    return 'Received $date';
  }

  @override
  String creditBonusExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String creditBonusDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'expires today',
    );
    return '$_temp0';
  }

  @override
  String get creditBonusNoExpiry => 'No expiry';

  @override
  String get creditBonusEmpty => 'You have no bonus points right now.';

  @override
  String get creditBonusLoadError =>
      'Could not load your bonus points. Please try again.';

  @override
  String get creditBonusTapHint => 'Tap to see expiry dates';

  @override
  String notifFavoritedManyBody(String name, int others, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$others others',
      one: '1 other',
    );
    return '$name and $_temp0 saved \"$title\".';
  }

  @override
  String get notifFollowedListingTitle => 'New listing from someone you follow';

  @override
  String notifFollowedListingBody(String name, String title) {
    return '$name just posted \"$title\".';
  }

  @override
  String get notifPriceDropTitle => 'A saved listing dropped in price';

  @override
  String notifPriceDropBody(String title, String from, String to) {
    return '\"$title\" dropped from $from to $to.';
  }

  @override
  String get notifSavedSoldTitle => 'A saved listing was sold';

  @override
  String notifSavedSoldBody(String title) {
    return '\"$title\" has been sold.';
  }

  @override
  String get notifSavedExchangedTitle => 'A saved listing was exchanged';

  @override
  String notifSavedExchangedBody(String title) {
    return '\"$title\" has been exchanged.';
  }

  @override
  String get notifPostLikedTitle => 'Your post got likes';

  @override
  String notifPostLikedBody(String name, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$name and $others others liked your post.',
      one: '$name and 1 other liked your post.',
      zero: '$name liked your post.',
    );
    return '$_temp0';
  }

  @override
  String get notifCommentLikedTitle => 'Your comment got likes';

  @override
  String notifCommentLikedBody(String name, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$name and $others others liked your comment.',
      one: '$name and 1 other liked your comment.',
      zero: '$name liked your comment.',
    );
    return '$_temp0';
  }

  @override
  String get notifPostCommentedTitle => 'New comment on your post';

  @override
  String notifPostCommentedBody(String name, String text) {
    return '$name commented: \"$text\"';
  }

  @override
  String get notifCommentRepliedTitle => 'New reply to your comment';

  @override
  String notifCommentRepliedBody(String name, String text) {
    return '$name replied: \"$text\"';
  }

  @override
  String notifChatManyTitle(String name, int count) {
    return '$name ($count new messages)';
  }

  @override
  String get feedPostUnavailable => 'This post is no longer available.';

  @override
  String get savedAddressesTitle => 'Saved addresses';

  @override
  String get savedAddressRename => 'Rename address';

  @override
  String get savedAddressDelete => 'Delete address';

  @override
  String get savedAddressLabelHint =>
      'Give it a name so it is easy to spot next time you post';

  @override
  String get savedAddressLabelPlaceholder => 'e.g. Home, Shop';

  @override
  String get savedAddressSaveLabel => 'Save name';

  @override
  String get savedAddressDeleted => 'Address deleted.';

  @override
  String get savedAddressActionFailed =>
      'Something went wrong. Please try again.';

  @override
  String get savedAddressMore => 'Address options';

  @override
  String get aiSearchingListings => 'Searching for products…';

  @override
  String get aiReadingListings => 'Reading product details…';

  @override
  String get aiSearchingKnowledge => 'Looking up documents…';

  @override
  String get aiReadingQuota => 'Checking your limits…';

  @override
  String get aiPreparingDraft => 'Preparing a draft…';

  @override
  String get aiProcessing => 'Working on your request…';

  @override
  String get aiAnswering => 'Writing the answer…';

  @override
  String get reportTitle => 'Report a violation';

  @override
  String get reportQuestion => 'What is wrong with this listing?';

  @override
  String get reportContactHeading =>
      'Contact details for RoundStore to reach you if needed';

  @override
  String get reportPhoneHint => 'Your phone number *';

  @override
  String get reportEmailHint => 'Your email address *';

  @override
  String get reportPhoneInvalid =>
      'Enter a valid phone number with 8–15 digits.';

  @override
  String get reportEmailInvalid => 'Enter a valid email address.';

  @override
  String get reportReasonRequired => 'Please select a reason.';

  @override
  String get reportSubmit => 'SUBMIT REPORT';

  @override
  String get reportSending => 'Submitting report';

  @override
  String get reportSuccess =>
      'RoundStore has received your report and will review it.';

  @override
  String get reportExists =>
      'You already have a pending report for this listing. No need to send another.';

  @override
  String get reportUnavailable =>
      'This listing no longer accepts reports. Please refresh the product page.';

  @override
  String get reportSendFailed =>
      'We could not confirm submission. Your entries are kept; check your connection and try again.';

  @override
  String get reportLoginRequired =>
      'Your session has expired. Please sign in again before submitting.';

  @override
  String get reportServiceUnavailable =>
      'Reporting is being updated. Please try again later.';

  @override
  String get reportClose => 'Close report';

  @override
  String get reportReasonsLoadFailed =>
      'Could not load report reasons. Please try again.';

  @override
  String get reportReasonsEmpty =>
      'No report reasons are currently available. Please try again later.';

  @override
  String get reportRetry => 'Retry';

  @override
  String get tradeBuyerReview => 'Rate buyer';

  @override
  String get tradeSellerReview => 'Rate seller';

  @override
  String get tradeNote => 'Comment (optional)';

  @override
  String get tradeSubmit => 'Submit review';

  @override
  String get tradeAll => 'All';

  @override
  String get tradeFromBuyer => 'From buyers';

  @override
  String get tradeFromSeller => 'From sellers';

  @override
  String get tradeMore => 'Show more';

  @override
  String get tradeFriendly => 'Helpful attitude';

  @override
  String get tradePunctual => 'On time';

  @override
  String get tradeReliable => 'Trustworthy';

  @override
  String get tradeAccurate => 'As described';

  @override
  String get tradeQuality => 'Good product quality';

  @override
  String get tradeFairPrice => 'Fair offer';

  @override
  String get tradeError =>
      'Couldn’t complete this action. Check the transaction and try again.';

  @override
  String offerPendingBuyer(String price) {
    return 'Your offer: $price · waiting for the seller';
  }

  @override
  String offerPendingSeller(String name, String price) {
    return '$name offered $price';
  }

  @override
  String offerExpiresAt(String time) {
    return 'Expires $time';
  }

  @override
  String get offerAccept => 'Accept';

  @override
  String get offerReject => 'Decline';

  @override
  String get offerWithdraw => 'Cancel';

  @override
  String offerAcceptTitle(String price) {
    return 'Accept the $price offer?';
  }

  @override
  String get offerAcceptBody =>
      'RoundStore records the agreement and opens reviews for both of you. The listing stays up; mark it as Sold when you run out.';

  @override
  String offerRejectTitle(String price) {
    return 'Decline the $price offer?';
  }

  @override
  String offerWithdrawTitle(String price) {
    return 'Cancel your $price offer?';
  }

  @override
  String offerStatusRejected(String price) {
    return 'The seller declined $price. You can offer another price.';
  }

  @override
  String offerStatusCancelled(String price) {
    return 'The $price offer was cancelled.';
  }

  @override
  String offerStatusExpired(String price) {
    return 'The $price offer expired.';
  }

  @override
  String get offerAcceptedStatus => 'Offer accepted';

  @override
  String get reviewAfterDealHint => 'Leave a review after your deal.';

  @override
  String get chatMessageSending => 'Sending';

  @override
  String get chatReloadFile => 'Reload file';

  @override
  String get chatReloadImage => 'Reload image';

  @override
  String chatFileTooLarge(int limit) {
    return 'The file is over $limit MB.';
  }

  @override
  String get chatPickFailed =>
      'Couldn\'t open the file or address. Please try again.';

  @override
  String get chatUnsupportedFile =>
      'Choose a JPEG, PNG or WebP image, or an MP4, MOV or WebM video.';

  @override
  String get chatUploadFailed =>
      'Couldn\'t send the file. Tap send to try again.';

  @override
  String get chatSendFailed => 'Couldn\'t send the message. Please try again.';

  @override
  String chatSendError(String reason) {
    return 'Failed · $reason';
  }

  @override
  String get chatTapToRetry => 'Tap to retry';

  @override
  String get chatInfo => 'Conversation info';

  @override
  String get chatLoadFailed => 'Couldn\'t load the conversation. Try again';

  @override
  String get chatOlderFailed => 'Couldn\'t load older messages.';

  @override
  String get chatShowOlder => 'Show earlier messages';

  @override
  String get chatBlockedNotice => 'Messaging is blocked.';

  @override
  String get chatAttach => 'Attach';

  @override
  String get chatAttachMedia => 'Photos and videos';

  @override
  String get chatSendAddress => 'Send address';

  @override
  String get chatInputHint => 'Message...';

  @override
  String get chatSendMessage => 'Send message';

  @override
  String get chatWatchVideo => 'Watch video';

  @override
  String get chatVideoTitle => 'Video';

  @override
  String get chatOpenInPlayer => 'Open in the device player';

  @override
  String get chatVideoOpenFailed => 'This device can\'t open this video.';

  @override
  String get chatVideoPlay => 'Play';

  @override
  String get chatVideoPause => 'Pause';

  @override
  String get errTradeChanged => 'This deal has changed. Reopen the chat.';

  @override
  String get errTradeForbidden => 'You can\'t do this.';

  @override
  String get errReviewClosed => 'The review period for this deal has ended.';

  @override
  String get errReviewLocked =>
      'This review is public and can no longer be edited.';

  @override
  String get errInvalidReview => 'Check the stars, comment and tags.';

  @override
  String get errReplyNotAllowed => 'You can\'t reply to this review.';

  @override
  String get errInvalidReply => 'Replies must be 1–500 characters.';

  @override
  String get errOfferNotFound => 'Offer not found.';

  @override
  String get errOfferExpired => 'This offer has expired.';

  @override
  String get errOfferAgreed =>
      'A price has already been agreed for this listing.';

  @override
  String get errOfferPending =>
      'You already have a pending offer. Cancel it before sending a new price.';

  @override
  String get errOfferLimit =>
      'You\'ve sent too many offers for this listing. Try again in 24 hours.';

  @override
  String get errInvalidOffer => 'Invalid offer price.';

  @override
  String get errOfferOwnListing =>
      'You can\'t make an offer on your own listing.';

  @override
  String get errListingUnavailable => 'This listing is no longer available.';

  @override
  String get errStatusChange =>
      'The listing status can\'t be changed this way.';

  @override
  String get errConversationNotFound => 'Conversation not found.';

  @override
  String get errChatBlocked => 'Messaging is blocked in this conversation.';

  @override
  String get errInvalidMessage => 'Messages must be 1–2000 characters.';

  @override
  String reviewOpenUntil(String date) {
    return 'Review before $date';
  }

  @override
  String reviewOtherDone(String name, String date) {
    return '$name has reviewed you. Send yours before $date to publish both.';
  }

  @override
  String reviewWaiting(String name, String date) {
    return 'Review sent. It goes public when $name reviews or on $date.';
  }

  @override
  String get reviewEdit => 'Edit review';

  @override
  String get reviewPublished => 'Reviews are public';

  @override
  String get reviewClosed => 'The review window has closed';

  @override
  String get reviewPendingPublish => 'Not public yet';

  @override
  String get reviewRemoved => 'Removed for breaking the rules';

  @override
  String get reviewHiddenNote =>
      'Reviews stay hidden until both of you send one, or 7 days after the first. You can edit yours until then.';

  @override
  String reviewDeadline(String date) {
    return 'Due: $date';
  }

  @override
  String get reviewOtherReviewed => 'They have reviewed you';

  @override
  String get reviewTagCommunication => 'Good communication';

  @override
  String get reviewTagAsDescribed => 'Item as described';

  @override
  String get reviewTagKeptDeal => 'Kept the deal';

  @override
  String get reviewTagPaidAsAgreed => 'Paid as agreed';

  @override
  String get reviewTagPolite => 'Polite';

  @override
  String get reviewReply => 'Reply';

  @override
  String get reviewReplyHint => 'Public reply, can only be sent once';

  @override
  String reviewReplyFrom(String name) {
    return 'Reply from $name';
  }

  @override
  String get reviewReport => 'Report review';

  @override
  String get reviewReportFake => 'Fake review or no real trade';

  @override
  String get reviewReportPrivate => 'Shares personal information';

  @override
  String get reportReasonsChanged =>
      'Report reasons have changed. Please review your selection.';

  @override
  String get homeLoadErrorBody => 'Check your connection and try again.';

  @override
  String get categoryDetailLoadErrorBody =>
      'Check your connection and try again.';

  @override
  String listingFilterSubcategory(String category) {
    return 'Type of $category';
  }

  @override
  String get listingFilterAllSubcategories => 'All';

  @override
  String get listingFilterButton => 'Filter';

  @override
  String get listingFilterSeller => 'Posted by';

  @override
  String get listingSellerPersonal => 'Individual';

  @override
  String get listingSellerPro => 'Professional';

  @override
  String get listingSellerPartner => 'Partner';

  @override
  String get listingConditionWarranty => 'Under warranty';

  @override
  String get listingConditionNew => 'New';

  @override
  String get listingConditionUsed => 'Used';

  @override
  String listingFilterAllOf(String category) {
    return 'All $category';
  }

  @override
  String get listingFilterAny => 'All';

  @override
  String get categoryPickerTitle => 'All categories';

  @override
  String get filterClear => 'Clear';

  @override
  String filterSearchHint(String label) {
    return 'Search $label';
  }

  @override
  String filterPlusMax(String value) {
    return '$value+';
  }

  @override
  String get chatSent => 'Sent';

  @override
  String get chatSeen => 'Seen';

  @override
  String get offerSentToast => 'Offer sent';

  @override
  String get offerSentGoToChat => 'Go to chat';

  @override
  String get chatTabAll => 'All';

  @override
  String get chatTabUnread => 'Unread';

  @override
  String get chatNegotiating => 'Negotiating';

  @override
  String get searchCategorySuggestion => 'Category';

  @override
  String searchSubcategorySuggestion(String parent) {
    return 'In $parent';
  }

  @override
  String get profAbout => 'About';

  @override
  String get profOnRestore => 'on RoundStore';

  @override
  String profYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String profMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String profDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get profAccountDetails => 'Account details';

  @override
  String profFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '1 follower',
    );
    return '$_temp0';
  }

  @override
  String profFollowing(int count) {
    return 'Following $count';
  }

  @override
  String profSelling(int listings, int sold) {
    return '$listings for sale · $sold sold';
  }

  @override
  String get itemDetailsTitle => 'Item details';

  @override
  String get previewPublishTitle => 'Preview & publish';

  @override
  String get createListingNext => 'Next';

  @override
  String get categorySearchHint => 'Search for a category';

  @override
  String get categorySearchEmpty => 'No matching category';

  @override
  String get categoryChange => 'Change';

  @override
  String get listingNameHint => 'Name your listing';

  @override
  String get conditionChoose => 'Choose';

  @override
  String get descriptionOptionalLabel => 'Description (Optional)';

  @override
  String get descriptionStoryHint =>
      'Include any other details helpful to buyers. Or share about the story behind this item!';

  @override
  String get multipleUnitsTitle => 'I have more than one of the same item';

  @override
  String get multipleUnitsSubtitle =>
      'Don\'t mark listing as reserved when I accept an offer';

  @override
  String get priceSectionTitle => 'Price';

  @override
  String get priceForSale => 'For Sale';

  @override
  String get priceForFree => 'For Free';

  @override
  String get freeThanks => 'Thank you for reducing waste and sharing joy!';

  @override
  String get fixedPriceTitle => 'Fixed price';

  @override
  String get fixedPriceSubtitle =>
      'Buyers can\'t make offers, they send a buy request at your listed price';

  @override
  String get meetUpTitle => 'Meet-up';

  @override
  String get meetUpLocationCount => '1 location';

  @override
  String get meetUpYourArea => 'Your area';

  @override
  String get meetUpOffNote =>
      'You and the buyer will agree on delivery in chat.';

  @override
  String get meetUpChooseArea => 'Choose your area';

  @override
  String get meetUpEdit => 'Edit';

  @override
  String get priceFree => 'Free';

  @override
  String get multipleUnitsTag => 'Multiple available';

  @override
  String get homeTabPartner => 'Partners';

  @override
  String get homeTabNearMe => 'Near me';

  @override
  String get homeTabFreeItems => 'Free items';

  @override
  String get homeTabFollowing => 'Following';

  @override
  String get homeTabFollowingEmpty =>
      'Follow sellers to see their new listings here';

  @override
  String get vehicleConditionNew => 'New';

  @override
  String get vehicleConditionNewDesc =>
      'Brand new, never ridden or only test-driven.';

  @override
  String get vehicleConditionLikeNew => 'Nearly new';

  @override
  String get vehicleConditionLikeNewDesc =>
      'Very low mileage, runs and looks like new.';

  @override
  String get vehicleConditionUsedGood => 'Used – good';

  @override
  String get vehicleConditionUsedGoodDesc =>
      'Runs reliably with only minor wear.';

  @override
  String get vehicleConditionUsedFair => 'Needs minor repairs';

  @override
  String get vehicleConditionUsedFairDesc =>
      'Still runs; has scratches or parts due for service.';

  @override
  String get vehicleConditionForParts => 'Not running / for parts';

  @override
  String get vehicleConditionForPartsDesc =>
      'Doesn\'t run; for restoration or parts.';

  @override
  String get feedAdminTag => 'Admin RoundStore';

  @override
  String get profSearchListings => 'Search this seller\'s listings';

  @override
  String get profListingsSearchEmpty => 'No listings match your search';

  @override
  String get revOrders => 'Orders';

  @override
  String get revSortNewest => 'Newest';

  @override
  String get revSortOldest => 'Oldest';

  @override
  String get revSortHighest => 'Highest rating';

  @override
  String get revSortLowest => 'Lowest rating';

  @override
  String get revFromBuyer => 'Review from buyer';

  @override
  String get revFromSeller => 'Review from seller';

  @override
  String profAllListings(int count) {
    return 'All listings ($count)';
  }

  @override
  String profActiveListings(int count) {
    return 'Active ($count)';
  }

  @override
  String profSoldListings(int count) {
    return 'Sold ($count)';
  }

  @override
  String get profShare => 'Share';

  @override
  String get profProfileLinkCopied => 'Profile link copied';

  @override
  String postingQuotaGroupRemaining(
    String name,
    int remaining,
    int limit,
    String resetDate,
  ) {
    return '$name: $remaining/$limit submissions left · resets $resetDate';
  }

  @override
  String postingQuotaGroupUsage(int used, int limit) {
    return '$used/$limit submissions used';
  }

  @override
  String postingQuotaGroupReset(String date) {
    return 'Allowance resets on $date';
  }

  @override
  String get postingQuotaGroupsHint =>
      'Submissions are allocated by item group monthly or quarterly. Display time starts when a listing is approved.';

  @override
  String get postingQuotaSelectAttributes =>
      'Select the part type in the next step to see the correct group allowance.';

  @override
  String get postingQuotaCycleTip =>
      'Wait for the next allocation or upgrade your Business plan.';

  @override
  String get postingQuotaRejectedTip =>
      'Rejected listings restore their submission; listings paid with points do not use one.';

  @override
  String get postingQuotaUsagePolicy =>
      'Hiding a listing or marking it sold does not restore a submission. Showing a hidden listing again uses none; reactivating an expired listing counts as a new submission.';

  @override
  String get planGrowing => 'Growing';

  @override
  String get plansMonth => 'Month';

  @override
  String get plansYear => 'Year';

  @override
  String get plansYearValue => 'Pay the price of 10 months';

  @override
  String get plansYearPriceUnit => 'points / year';

  @override
  String get plansMonthPriceUnit => 'points / month';

  @override
  String get plansAllCategories => 'Plans apply to all categories';

  @override
  String plansProfessionalDiscount(int percent) {
    return '$percent% Professional discount';
  }

  @override
  String get plansFreeBusiness => 'Free';

  @override
  String get plansDowngradeError =>
      'You cannot downgrade while a higher plan is active. Choose a lower plan after the current plan expires.';

  @override
  String get plansCheckoutPeriod => 'Billing period';

  @override
  String get plansCheckoutMonthly => '1 month';

  @override
  String get plansCheckoutYearly => '12 months · pay the price of 10';

  @override
  String get plansDiscountApplied => 'Applied';

  @override
  String get plansPeriodUnavailable =>
      'This plan is not available for the selected billing period';

  @override
  String get professionalTitle => 'Professional seller';

  @override
  String professionalPaidUntil(String date) {
    return 'Professional until $date';
  }

  @override
  String get professionalExpiredPersonal =>
      'Professional expired · Badge and benefits are hidden';

  @override
  String get professionalActivate => 'Go Professional';

  @override
  String get professionalRenew => 'Renew Professional';

  @override
  String get professionalManage => 'Manage Professional';

  @override
  String get professionalPersonalAccount => 'You are selling as an individual';

  @override
  String get professionalPrepayTitle => 'Go Professional';

  @override
  String professionalMonthlyPrice(String price) {
    return '$price/month';
  }

  @override
  String get professionalMonthsLabel => 'Prepaid months';

  @override
  String professionalMonthsRange(int min, int max) {
    return 'Choose $min to $max months';
  }

  @override
  String get professionalStartsAt => 'Starts';

  @override
  String get professionalEndsAt => 'Ends';

  @override
  String get professionalLoadError => 'Couldn\'t load Professional.';

  @override
  String get professionalQuoteError =>
      'Could not load the quote. Please try again.';

  @override
  String get professionalPaymentError =>
      'Payment could not be completed. Please try again.';

  @override
  String get professionalInvalidMonths =>
      'The number of months no longer matches the configuration. Please reload.';

  @override
  String get professionalPaymentDone => 'You are now a Professional seller.';

  @override
  String get professionalBusinessSeparate =>
      'Business plans run separately from Professional. Professional sellers get 7% off Business plans, Partners get 10%.';

  @override
  String get professionalQuoteRetry => 'Reload quote';

  @override
  String bumpDuration(int hours) {
    return 'Bump $hours hours';
  }

  @override
  String spotlightExtendDays(int days) {
    return 'Extend by $days days';
  }

  @override
  String get bumpSevenDays => 'Bump 7 days';

  @override
  String get spotlightStartDuration => '24 hours';

  @override
  String get feedProfessionalRequired =>
      'You can browse, like and comment. An active Professional subscription lets you post.';

  @override
  String insPeriod(String start, String end) {
    return 'Period: $start – $end (Vietnam time)';
  }

  @override
  String insPreviousPeriod(String start, String end) {
    return 'Compared with: $start – $end';
  }

  @override
  String get insProfessionalRequired =>
      'Professional includes period analytics, search trends and Feeds performance.';

  @override
  String get insLifetimeViews => 'Lifetime opens per listing';

  @override
  String insOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opens',
      one: '1 open',
    );
    return '$_temp0';
  }

  @override
  String insAbsoluteIncrease(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opens',
      one: '1 open',
    );
    return 'Up $_temp0 from the previous period';
  }

  @override
  String get insNotMeasured =>
      'Not enough measured data to compare both periods.';

  @override
  String get insSearchTrends => 'Popular searches across RoundStore';

  @override
  String insSearchPeople(int count) {
    return '$count searchers';
  }

  @override
  String get insGrowing => 'Growing';

  @override
  String get insFeedPerformance => 'Feed performance';

  @override
  String insFeedMetrics(int reach, int likes, int comments) {
    return '$reach accounts reached · $likes likes · $comments comments';
  }

  @override
  String get insFeedMeasureNote =>
      'Reach: distinct signed-in accounts during the period. Likes and comments: current totals.';

  @override
  String get insPartialPeriod =>
      'This period is partially measured; figures start when collection began.';

  @override
  String get insNoData => 'No data recorded for this period.';

  @override
  String get insAskShop => 'Ask about my sales';

  @override
  String insOpenDay(String date, int views) {
    String _temp0 = intl.Intl.pluralLogic(
      views,
      locale: localeName,
      other: '$views opens',
      one: '1 open',
    );
    return '$date: $_temp0';
  }

  @override
  String get spDisabled =>
      'Poster booking is paused. Approved posters keep running until they end.';

  @override
  String get aiComposeButton => 'Write with AI';

  @override
  String get aiComposeLoading => 'AI is looking at your photo…';

  @override
  String get aiComposeHint =>
      'Your first 3 photos and your note are sent to an AI service (Google Gemini) to suggest the listing details.';

  @override
  String get aiComposeTitle => 'AI suggestion';

  @override
  String get aiComposeNote =>
      'AI can make mistakes. Check and edit the details before posting.';

  @override
  String aiComposeProhibited(String reason) {
    return 'This item may not be allowed on RoundStore: $reason';
  }

  @override
  String get aiComposeApply => 'Use this';

  @override
  String get aiComposeUnavailable =>
      'Writing with AI isn\'t available right now.';

  @override
  String get aiComposeFailed =>
      'AI couldn\'t write a suggestion. Please try again.';

  @override
  String get aiBriefTitle => 'Tell us about your item';

  @override
  String get aiBriefSubtitle =>
      'Optional. Add what the photos can’t show so AI can write a fuller listing.';

  @override
  String get aiBriefHintVehicles =>
      'e.g. Honda Vision 2021, one owner, 12,000 km, new tyres';

  @override
  String get aiBriefHintElectronics =>
      'e.g. iPhone 13 128GB, battery 87%, original parts, light scratches on the frame';

  @override
  String get aiBriefHintPets =>
      'e.g. British Shorthair kitten, 4 months, 2 vaccinations, eats dry food';

  @override
  String get aiBriefHintAppliances =>
      'e.g. Panasonic double-door fridge, bought 2022, runs quietly';

  @override
  String get aiBriefHintFurniture =>
      'e.g. Oak table 1.2 m, used for a year, small scratch on a corner';

  @override
  String get aiBriefHintFashion =>
      'e.g. Uniqlo jacket size M, worn a few times, colour not faded';

  @override
  String get aiBriefHintDefault =>
      'e.g. Bought last year, boxed, lightly used, small scratch';

  @override
  String get aiBriefSubmit => 'Write it';

  @override
  String get aiSourcePhoto => 'from photo';

  @override
  String get aiSourceNote => 'your note';

  @override
  String aiComposeManual(String fields) {
    return 'Fill in yourself: $fields';
  }

  @override
  String get aiComposeReplaceWarning =>
      'This replaces the title and description you wrote.';

  @override
  String get aiComposeNoteIgnored =>
      'AI ignored your note because it looked like an instruction to the AI, and used only the photos.';

  @override
  String get aiComposeMismatch =>
      'The category you chose doesn’t seem to match your photos. Please check it.';

  @override
  String get aiComposeEmpty =>
      'AI couldn’t recognise the item in your photos. Try clearer photos or add a note.';

  @override
  String get aiComposeDisabled => 'Writing with AI is turned off for now.';

  @override
  String postingQuotaLeftShort(int remaining, int limit) {
    return '$remaining/$limit left';
  }

  @override
  String postingQuotaResetShort(String date) {
    return 'Resets $date';
  }

  @override
  String get postingQuotaFreeTitle => 'Free submissions this period';

  @override
  String get offerResultAccepted => 'Offer accepted';

  @override
  String get offerResultRejected => 'Offer declined';

  @override
  String get offerResultCancelled => 'Offer cancelled';

  @override
  String offerResultReviewUntil(String date) {
    return 'You can review each other until $date';
  }

  @override
  String get productBuy => 'Buy';

  @override
  String get buyRequestTitle => 'Send a buy request?';

  @override
  String buyRequestBody(String title, String price) {
    return 'You\'d like to buy \"$title\" for $price. The seller needs to agree before you trade. Once they do, you can review each other.';
  }

  @override
  String get buyRequestSend => 'Send request';

  @override
  String get buyRequestCard => 'I\'d like to buy';

  @override
  String get buyRequestSentToast => 'Buy request sent';

  @override
  String buyRequestPendingBuyer(String price) {
    return 'Buy request: $price · waiting for the seller';
  }

  @override
  String buyRequestPendingSeller(String name, String price) {
    return '$name wants to buy for $price';
  }

  @override
  String buyRequestAcceptTitle(String price) {
    return 'Agree to sell for $price?';
  }

  @override
  String get errFixedPrice =>
      'This listing is fixed price and doesn\'t take offers.';

  @override
  String get reviewNeedsDealHint =>
      'You can review each other once the seller agrees.';

  @override
  String get phoneRequiredTitle => 'Verify your phone number';

  @override
  String get phoneRequiredBody =>
      'Verify your phone number before posting, messaging or making offers. It helps buyers and sellers trust each other.';

  @override
  String get phoneRequiredLater => 'Later';

  @override
  String get phoneRequiredVerify => 'Verify now';

  @override
  String get phoneRequiredUnsupported =>
      'Verify your phone number in the Android app or on the website.';

  @override
  String phoneRequiredDone(String phone) {
    return 'Verified $phone';
  }

  @override
  String get professionalInvite =>
      'Go Professional for the professional seller badge, a cover photo, Feeds posts and Insights.';

  @override
  String get professionalPrepayHint =>
      'Active right after payment, no review needed. Renewing early adds the new period after the current one.';

  @override
  String get professionalBenefitBadge =>
      'Store badge next to your name on listings and your profile';

  @override
  String get professionalBenefitCover => 'Cover photo on your profile';

  @override
  String get professionalBenefitFeeds => 'Post to Feeds';

  @override
  String get professionalBenefitInsights => 'Sales Insights';

  @override
  String get professionalBenefitPartner =>
      'Apply to become a RoundStore Partner';

  @override
  String get professionalContractTitle => 'Professional seller agreement';

  @override
  String get professionalContractTerms =>
      '• Sell items as described, no prohibited or counterfeit goods.\n• Reply to buyers within 24 hours and honour the listed price.\n• Fees are prepaid in points and not refunded if you stop mid-period.\n• When it expires, the badge, cover photo and Feeds posting are hidden until you renew.\n• RoundStore may revoke Professional for violations.';

  @override
  String get professionalAgree =>
      'I have read and agree to the Professional seller agreement';

  @override
  String get professionalTermsRequired =>
      'Please accept the agreement before paying.';

  @override
  String get sellerProfessionalBadge => 'Professional seller';

  @override
  String get sellerPartnerBadge => 'Partner';

  @override
  String spProfessionalUntil(String date) {
    return 'Posters must end before Professional expires ($date).';
  }

  @override
  String get spOpensProfile => 'Opens your profile';

  @override
  String spRefunded(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Poster cancelled, $priceString credits refunded';
  }

  @override
  String get spOpenProfile => 'Open my profile';

  @override
  String get spPackage => 'Package';

  @override
  String spPackagePrice(int days, int price) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$daysString days · $priceString credits';
  }

  @override
  String spScheduleLocked(String start, String end, int days) {
    return '$start – $end · $days days. The schedule and package are reserved and can\'t change; cancel (refunded) and book again to change them.';
  }

  @override
  String get spSlotFree => 'There\'s a home banner slot for these dates.';

  @override
  String spSlotFullNext(String date) {
    return 'The home banner is full for these dates. Earliest free start: $date.';
  }

  @override
  String get spPickNext => 'Use this date';

  @override
  String get spEditPendingNote =>
      'This poster is pending: you can change the image, name and link. The schedule and package stay the same.';

  @override
  String get spSave => 'Save changes';

  @override
  String spSubmitPaid(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Submit · $priceString credits';
  }

  @override
  String get spErrActive =>
      'You already have the maximum posters at once. Pick other dates or cancel one.';

  @override
  String spErrAfterProfessional(String date) {
    return 'Posters must end before Professional expires ($date). Renew Professional or pick a shorter package.';
  }

  @override
  String get spErrAfterProfessionalShort =>
      'Posters must end before Professional expires.';

  @override
  String get spErrCredits =>
      'Not enough credits for this poster. Please top up.';

  @override
  String get sponsoredLabel => 'Sponsored';

  @override
  String get partnerProgramTitle => 'RoundStore Partner';

  @override
  String get partnerIntro =>
      'Partners are Professional sellers with a Business plan (Basic or higher) who sent a business licence and committed to warranty and returns. RoundStore reviews applications within 1-2 business days.';

  @override
  String get partnerBenefitBadge =>
      '\"Partner\" badge on listings and your profile';

  @override
  String get partnerBenefitPolicy =>
      'Your warranty and return policy shown on every listing';

  @override
  String get partnerBenefitDirectory => 'Featured in RoundStore Partners';

  @override
  String get partnerBenefitPosters => 'Book posters on the home banner';

  @override
  String get partnerLoadError => 'Couldn\'t load your Partner status.';

  @override
  String get partnerStateApproved => 'You are a RoundStore Partner';

  @override
  String get partnerStatePending => 'Application under review';

  @override
  String get partnerStateSuspended => 'Partner badge is hidden';

  @override
  String get partnerStateRejected => 'Application not approved';

  @override
  String get partnerStateExpired => 'Partner status expired';

  @override
  String partnerApprovedBody(String date) {
    return 'Approved on $date. Keep your warranty and return commitments to keep the badge.';
  }

  @override
  String partnerPendingBody(String date) {
    return 'Sent on $date. You can still edit your policy while waiting.';
  }

  @override
  String partnerSuspendedBody(Object date) {
    return 'Professional or your Business plan expired, so your Partner badge, policy and posters are hidden. Renew before $date to restore them; after that you will need to apply again.';
  }

  @override
  String partnerRejectedBody(String note) {
    return 'Reason: $note\nPlease fix the details and apply again.';
  }

  @override
  String get partnerResubmitHint => 'Please fix the details and apply again.';

  @override
  String get partnerExpiredBody =>
      'Professional or your Business plan lapsed for more than 14 days, so your Partner status ended. Apply again to return.';

  @override
  String get partnerNeedsProfessionalTitle => 'Professional required';

  @override
  String get partnerNeedsProfessionalBody =>
      'Only active Professional sellers can apply to become RoundStore Partners.';

  @override
  String get partnerApplicationTitle => 'Partner application';

  @override
  String get partnerBusinessName => 'Business name';

  @override
  String get partnerBusinessNameHint => 'Exactly as on your business licence';

  @override
  String get partnerBusinessNameRequired => 'Please enter the business name.';

  @override
  String get partnerTaxCode => 'Tax code';

  @override
  String get partnerTaxCodeHelper => '10 digits, branches add -001';

  @override
  String get partnerTaxCodeInvalid =>
      'Tax code is 10 digits; branches add \"-001\".';

  @override
  String get partnerDocuments => 'Business licence photos';

  @override
  String get partnerDocumentsHint =>
      '1-3 sharp photos showing all four corners. Only admins can see them.';

  @override
  String get partnerDocumentsRequired => 'Add at least one licence photo.';

  @override
  String partnerDocumentN(int index) {
    return 'Photo $index';
  }

  @override
  String get partnerAddDocument => 'Add photo';

  @override
  String get partnerPolicyTitle => 'Warranty and return policy';

  @override
  String get partnerPolicyHint =>
      'Shown on all your listings. Applies to faulty or not-as-described items.';

  @override
  String get partnerWarrantyLabel => 'Warranty (at least 3 months)';

  @override
  String get partnerReturnLabel => 'Returns';

  @override
  String partnerReturnDays(int days) {
    return '$days days';
  }

  @override
  String get partnerPolicySave => 'Save policy';

  @override
  String get partnerPolicySaved => 'Policy saved and applied to all listings.';

  @override
  String get partnerTermsTitle => 'RoundStore Partner commitments';

  @override
  String get partnerTerms =>
      '• Your details and business licence are genuine and valid.\n• Honour the warranty and returns policy you chose.\n• Work with RoundStore when a buyer complains.\n• No counterfeit, fake or prohibited goods.\n• Keep Professional and a Business plan (Basic or higher) active; after 14 days lapsed you must apply again.\n• RoundStore may revoke Partner status for violations.';

  @override
  String get partnerAgree => 'I agree to the RoundStore Partner commitments';

  @override
  String get partnerTermsRequired =>
      'Please accept the commitments before sending.';

  @override
  String get partnerSubmit => 'Send application';

  @override
  String get partnerSubmitted =>
      'Application sent; RoundStore will review it within 1-2 business days.';

  @override
  String get partnerErrProfessional =>
      'You need an active Professional subscription.';

  @override
  String get partnerErrPending => 'Your application is already under review.';

  @override
  String get partnerErrAlready => 'You are already a RoundStore Partner.';

  @override
  String get partnerErrRequired => 'Only Partners can set a policy.';

  @override
  String get partnerErrDocuments =>
      'Couldn\'t upload the document photo, try another one.';

  @override
  String get partnerErrInvalid => 'Some details are invalid, please check.';

  @override
  String get partnerErrGeneric => 'Couldn\'t send, please try again.';

  @override
  String get sellerBadgesTitle => 'Seller badges';

  @override
  String get sellerBadgesSubtitle =>
      'What the badges on listings and profiles mean';

  @override
  String get sellerBadgeVerifiedTitle => 'Verified';

  @override
  String get sellerBadgeVerifiedBody =>
      'The seller confirmed their information.';

  @override
  String get sellerBadgeProfessionalBody =>
      'The seller accepted the Professional contract and pays monthly: profile cover, Feeds posts and listing insights.';

  @override
  String get sellerBadgePartnerBody =>
      'A Professional seller whose business licence and tax code RoundStore approved. Their warranty and return policy shows on every listing.';

  @override
  String get sellerBadgesNote =>
      'When Professional lapses the badges are hidden until the seller renews. RoundStore revokes the Partner badge if the seller breaks their commitments.';

  @override
  String partnerPolicyLine(int months, int days) {
    return '$months-month warranty · $days-day returns';
  }

  @override
  String partnerSinceLabel(String date) {
    return 'Partner since $date';
  }

  @override
  String get partnersTitle => 'RoundStore Partners';

  @override
  String get partnersSubtitle =>
      'Licensed sellers with warranty and return commitments';

  @override
  String get partnersAllCategories => 'All';

  @override
  String get partnersShowcaseTitle => 'Shop by partner';

  @override
  String get partnersShowcaseSubtitle =>
      'Picks from the most followed partners';

  @override
  String get partnersAllProductsTitle => 'All products';

  @override
  String get partnersAllProductsSubtitle => 'From every RoundStore partner';

  @override
  String get partnersEndOfList =>
      'You\'ve seen every product from our partners';

  @override
  String get partnersEmptyTitle => 'No partners yet';

  @override
  String get partnersEmptyBody =>
      'Professional sellers will show up here once they\'re approved as partners.';

  @override
  String get partnersLoadErrorTitle => 'Couldn\'t load RoundStore Partners';

  @override
  String get partnersFamousTitle => 'Top partners';

  @override
  String get partnersFamousSubtitle => 'The most followed and best rated';

  @override
  String get partnersNewReleasesTitle => 'New from partners';

  @override
  String get partnersNewReleasesSubtitle => 'Products partners just listed';

  @override
  String get partnersNewReleaseTag => 'Just listed';

  @override
  String partnersListedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listed $count days ago',
      one: 'Listed yesterday',
      zero: 'Listed today',
    );
    return '$_temp0';
  }

  @override
  String get partnersNewTitle => 'New partners';

  @override
  String get partnersNewSubtitle => 'Recently approved by RoundStore';

  @override
  String get partnersNavFamous => 'Top';

  @override
  String get partnersNavNewReleases => 'New listings';

  @override
  String get partnersNavNew => 'New partners';

  @override
  String get partnersNavShowcases => 'By partner';

  @override
  String get partnersNavAll => 'All products';

  @override
  String get partnersFamousEyebrow => 'Top';

  @override
  String get partnersNewReleasesEyebrow => 'Just listed';

  @override
  String get partnersNewEyebrow => 'Newly approved';

  @override
  String get partnersShowcaseEyebrow => 'By partner';

  @override
  String get partnersAllProductsEyebrow => 'Explore';

  @override
  String get partnerFollow => 'Follow';

  @override
  String get partnerFollowing => 'Following';

  @override
  String partnerFollowerCount(String count) {
    return '$count followers';
  }

  @override
  String partnerListingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get followPartnersTab => 'Partners';

  @override
  String get followPartnersEmpty => 'You\'re not following any partners yet';

  @override
  String get followPartnersEmptyHint =>
      'Follow RoundStore Partners to see their new listings in one place.';

  @override
  String get followPartnersBrowse => 'Explore RoundStore Partners';

  @override
  String followPartnersNewCount(int count) {
    return '$count new';
  }

  @override
  String followPartnersFollowerCount(int count) {
    return '$count followers';
  }

  @override
  String get followPartnersFeedTitle => 'Partners you follow';

  @override
  String get followPartnersFeedCta => 'See new listings';

  @override
  String followPartnersFeedNew(int count) {
    return '$count new listings in the last 7 days';
  }

  @override
  String followPartnersCount(int count) {
    return 'Following $count partners';
  }

  @override
  String get followPartnersStripHint => 'Tap a partner to open their profile';

  @override
  String get followPartnersLatest => 'Latest listings';

  @override
  String get followPartnersLatestHint =>
      'Newly posted by the partners you follow';

  @override
  String get followPartnersListingsEmpty => 'No listings yet';

  @override
  String get followPartnersListingsEmptyHint =>
      'The partners you follow have no active listings.';

  @override
  String get followPartnersEnd => 'You\'re all caught up';

  @override
  String get followPartnersLoadError =>
      'Couldn\'t load the partners you follow';

  @override
  String followPartnersFollowerCountText(String count) {
    return '$count followers';
  }

  @override
  String get partnersViewProfile => 'View profile';

  @override
  String get accBecomePartner => 'Become a partner';

  @override
  String get quickActionPartner => 'Partner';

  @override
  String get homeQuickPartners => 'RoundStore Partners';

  @override
  String get homeQuickPartnersDesc => 'Clear warranty and returns';

  @override
  String get myReviewsWritten => 'Written by me';

  @override
  String get myReviewsReceived => 'Received';

  @override
  String get notifPartnerRevokedTitle => 'Partner status revoked';

  @override
  String get notifPartnerRevokedBody =>
      'Your partner badge was removed and your posters stopped; posters that had not run were refunded. You can apply again.';

  @override
  String get cropHintSimple => 'Drag to move. Pinch or use the slider to zoom.';

  @override
  String get accChangeProfilePhoto => 'Change profile photo';

  @override
  String get accAvatarUpdated => 'Profile photo updated';

  @override
  String get accCoverUpdated => 'Cover photo updated';

  @override
  String get accPhotoRemoved => 'Photo removed';

  @override
  String get plansCompareTitle => 'Plan details';

  @override
  String get plansCompareSubtitle => 'Compare benefits across plans';

  @override
  String get plansRowQuota => 'Listings per category group';

  @override
  String get plansRowDrafts => 'Drafts';

  @override
  String get plansRowDisplayDays => 'Listing display days';

  @override
  String get plansRowPriceMonth => 'Monthly price';

  @override
  String get plansRowPriceYear => 'Yearly price';

  @override
  String get promoPlaceHint => 'Boost to reach the first page and sell faster';

  @override
  String promoHours(int hours) {
    return '$hours hours';
  }

  @override
  String promoExtendShort(int days) {
    return '+$days days';
  }

  @override
  String promoFreeLeft(int left) {
    return '$left free left';
  }

  @override
  String get promoFreePrice => 'Free';

  @override
  String promoDiscount(int percent) {
    return '-$percent%';
  }

  @override
  String get spotlightShort => 'Top of the home page and its category';

  @override
  String get promoPlaceTitle => 'Listing position';

  @override
  String promoPlaceBubble(int page) {
    return 'Page $page';
  }

  @override
  String get promoPlaceFirst => 'First page';

  @override
  String get promoPlaceLast => 'Last page';

  @override
  String promoPlaceSentence(int page, int pages, String category) {
    return 'Your listing is on page $page of $pages in $category.';
  }

  @override
  String accTabSold(int count) {
    return 'SOLD ($count)';
  }

  @override
  String get accEmptySold => 'No sold listings';

  @override
  String get accDesktopSelling => 'Selling';

  @override
  String get accDesktopPromotionsPartners => 'Promotions & partners';

  @override
  String get accDesktopPromotions => 'Promotions';

  @override
  String get accDesktopWalletPlan => 'Wallet & plan';

  @override
  String get accDesktopFollowingSaved => 'Following & saved listings';

  @override
  String get accDesktopSubtitle => 'Manage your profile, listings and posts';

  @override
  String get editProfileCoverProOnlyTitle =>
      'Cover photos are for Professional sellers';

  @override
  String get editProfileCoverProOnlyBody =>
      'Regular accounts use the default cover. Go Professional to set your own.';

  @override
  String get editProfileAddPhone => 'Add number';

  @override
  String get editProfilePhoneVerifiedCaption =>
      'Buyers can call you on this number while you have listings for sale.';

  @override
  String get editProfilePhoneUnverifiedCaption =>
      'Not verified. Verify to get the verified badge.';

  @override
  String get editProfileUpdate => 'Update';

  @override
  String get editProfileVerify => 'Verify';

  @override
  String editProfileEmailChanged(String email) {
    return 'Email changed to $email';
  }

  @override
  String get editProfileProfessionalSellersOnly => 'Professional sellers only';

  @override
  String get editProfileAccountCaption =>
      'This info appears on your public profile';

  @override
  String get editProfilePublicProfile => 'Public profile';

  @override
  String get editProfilePrivateDetails => 'Private details';

  @override
  String get editProfilePrivateCaption => 'Only you can see this';

  @override
  String get editProfileEmailCaption =>
      'Used to sign in. Changing it needs a code sent to the new email.';

  @override
  String get commonActionFailed => 'Something went wrong. Please try again.';

  @override
  String get emailChangeEnterValidEmail => 'Enter a valid email.';

  @override
  String get emailChangeCodeLength => 'The code has 6 digits.';

  @override
  String get emailChangeTitle => 'Change email';

  @override
  String emailChangeCodeSent(String email) {
    return 'Enter the 6-digit code sent to $email. It expires in 5 minutes.';
  }

  @override
  String get emailChangeIntro =>
      'We will send a code to the new email. It changes only after you enter the code.';

  @override
  String get emailChangeNewEmail => 'New email';

  @override
  String get emailChangeCurrentPassword => 'Current password';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get emailChangeSendCode => 'Send code';

  @override
  String get emailChangeUseAnotherEmail => 'Use another email';

  @override
  String commonResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get commonResendCode => 'Resend code';

  @override
  String get phoneVerifyErrInvalidPhone =>
      'This number cannot receive a code. Check the number.';

  @override
  String get phoneVerifyErrTooMany =>
      'Too many attempts. Please try again later.';

  @override
  String get phoneVerifyErrWrongCode => 'Wrong code. Check the message again.';

  @override
  String get phoneVerifyErrExpired => 'The code expired. Tap Resend code.';

  @override
  String get phoneVerifyErrUnavailable =>
      'Verification is not available here. Use the Android app or the website.';

  @override
  String get phoneVerifyErrTimeout =>
      'Sending the code took too long. Please try again.';

  @override
  String get phoneVerifyErrNotAuthorized =>
      'The app is not allowed to send codes yet. Please try again later.';

  @override
  String get phoneVerifyErrSendFailed =>
      'Could not send the code. Please try again.';

  @override
  String get phoneVerifyErrInvalidNumber =>
      'Invalid mobile number (e.g. 901 234 567).';

  @override
  String get phoneVerifyCodeLength => 'The code has 6 digits.';

  @override
  String get phoneVerifyAddMobileNumber => 'Add mobile number';

  @override
  String get phoneVerifyUpdateMobileNumber => 'Update mobile number';

  @override
  String get phoneVerifyMobileNumber => 'Mobile number';

  @override
  String get phoneVerifyReceiveOtpThrough => 'Receive OTP through';

  @override
  String phoneVerifyCodeSent(String phone) {
    return 'We sent a 6-digit code to $phone.';
  }

  @override
  String get phoneVerifyUseAnotherNumber => 'Use another number';

  @override
  String get phoneVerifyGetVerificationCode => 'Get verification code';

  @override
  String get phoneVerifySmsConsent =>
      'By tapping \"Get verification code\", you allow RoundStore to send you an SMS message for verification.';

  @override
  String get phoneVerifyRecaptchaNotice =>
      ' This site is protected by reCAPTCHA and the Google Privacy Policy and Terms of Service apply.';

  @override
  String get authDesktopNeedHelp => 'Need help?';

  @override
  String get authDesktopTagline => 'Pre-loved items, easily passed on';

  @override
  String get authDesktopSubtitle =>
      'Buy, sell and swap second-hand items near you';

  @override
  String get feedsDesktopShareWithCommunity => 'Share with the community';

  @override
  String get feedsDesktopShareHint =>
      'Show off a find, ask for tips or tease something for sale.';

  @override
  String get feedsDesktopWritePost => 'Write a post';

  @override
  String get feedsDesktopPostListing => 'Post a listing';

  @override
  String get commonSaved => 'Saved';

  @override
  String get productDetailShare => 'Share:';

  @override
  String get productDetailCopyLink => 'Copy link';

  @override
  String get productDetailShareListing => 'Share listing';

  @override
  String get productDetailListingLinkCopied => 'Listing link copied';

  @override
  String get notifPanelViewAll => 'View all';

  @override
  String get policiesSubtitle =>
      'How offers, reviews and safe trading work on RoundStore.';

  @override
  String get policiesEffective => 'Effective';

  @override
  String get policiesHelpPrompt =>
      'Questions, or want to appeal a moderation decision?';

  @override
  String get commonHelpCentre => 'Help centre';

  @override
  String chatDockUnread(int count) {
    return '($count unread)';
  }

  @override
  String get chatDockOpenMessagesPage => 'Open messages page';

  @override
  String get chatDockMinimize => 'Minimize';

  @override
  String get chatDockWelcome => 'Welcome to RoundStore chat';

  @override
  String get footerCustomerService => 'Customer service';

  @override
  String get footerTradingSafely => 'Trading safely';

  @override
  String get footerPolicies => 'Policies';

  @override
  String get footerOfferRules => 'Offer rules';

  @override
  String get footerReviewPolicy => 'Review policy';

  @override
  String get footerReporting => 'Reporting';

  @override
  String get footerAboutRoundstore => 'About RoundStore';

  @override
  String get footerMembership => 'Membership';

  @override
  String get footerPayment => 'Payment';

  @override
  String get footerCoins => 'Points';

  @override
  String get footerFollowUs => 'Follow us';

  @override
  String get footerGetApp => 'Get the app';

  @override
  String get footerCopyright =>
      '© 2026 RoundStore. Buy, sell and swap pre-loved items.';

  @override
  String get headerSearch => 'Search';

  @override
  String get areaFilterLoadError =>
      'Could not load this area, please try again.';

  @override
  String get areaFilterChooseProvince => 'Choose a province';

  @override
  String get areaFilterProvinceNoun => 'province';

  @override
  String get areaFilterChooseWard => 'Choose a ward';

  @override
  String get areaFilterWardNoun => 'ward';

  @override
  String get areaFilterSearchNear => 'Search near you';

  @override
  String get areaFilterUseMyCurrentLocation => 'Use my current location';

  @override
  String get areaFilterSearchByArea => 'Search by area';

  @override
  String get areaFilterCouldNotLoad => 'Could not load';

  @override
  String get chipFilterAreaPrefix => 'Area: ';

  @override
  String get chipFilterAreaLabel => 'Area:';

  @override
  String get chipFilterMore => 'More';

  @override
  String get chipFilterListView => 'List view';

  @override
  String get chipFilterGridView => 'Grid view';

  @override
  String get professionalBenefitsTitle => 'Professional account benefits';

  @override
  String get professionalFitHeading => 'A Professional account suits you if:';

  @override
  String get professionalFitResell =>
      'You buy items to resell and want a steady income';

  @override
  String get professionalFitNewItems =>
      'You mostly sell new items, take pre-orders or sell many of the same item';

  @override
  String get professionalFitVolume =>
      'You regularly list items in large numbers';

  @override
  String get professionalFitRegistered =>
      'You are a registered household business or company';

  @override
  String get professionalFitElsewhere =>
      'You also sell elsewhere, online or in your own shop';

  @override
  String get professionalSeeBenefits => 'See Professional benefits';

  @override
  String get professionalPerkBadgeTitle => 'Professional seller badge';

  @override
  String get professionalPerkBadgeBody =>
      'The badge shows on your listings and profile, with your own cover photo so buyers recognise you.';

  @override
  String get professionalPerkInsightsTitle => 'Understand your buyers';

  @override
  String get professionalPerkInsightsBody =>
      'Insights shows daily views, your most-viewed listings and what buyers search for on RoundStore.';

  @override
  String get professionalPerkReachTitle => 'More ways to reach buyers';

  @override
  String get professionalPerkReachBody =>
      'Post 3 Feed posts a day (photo or video) instead of 1.';

  @override
  String get professionalPerkPartnerTitle => 'A path to RoundStore Partner';

  @override
  String get professionalPerkPartnerBody =>
      'Buy a Business plan (Basic or higher), then send your business licence and tax code to apply as a Partner.';

  @override
  String professionalPriceLine(String price, int min) {
    return '$price/month · prepay from $min months';
  }

  @override
  String get professionalPriceNote =>
      'Pay with points. Active right away, no review needed.';

  @override
  String professionalAgreeOnContinue(String contract) {
    return 'By continuing, you agree to the $contract.';
  }

  @override
  String professionalAgreed(String contract) {
    return 'You have agreed to the $contract';
  }

  @override
  String professionalAgreeOnPay(String contract) {
    return 'By paying, you agree to the $contract.';
  }

  @override
  String get professionalAgreeAction => 'Agree';

  @override
  String get professionalReviewContract => 'Review and accept the agreement';

  @override
  String professionalMonthsHint(String price, int min, int max) {
    return '$price/month · choose $min to $max months';
  }

  @override
  String professionalTopUp(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Top up $countString points';
  }

  @override
  String professionalWalletEnough(int available, int left) {
    final intl.NumberFormat availableNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String availableString = availableNumberFormat.format(available);
    final intl.NumberFormat leftNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String leftString = leftNumberFormat.format(left);

    return 'Your wallet: $availableString points · $leftString left after paying';
  }

  @override
  String professionalWalletShort(int available, int missing) {
    final intl.NumberFormat availableNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String availableString = availableNumberFormat.format(available);
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'Your wallet: $availableString points · top up $missingString more';
  }

  @override
  String professionalSuccessBody(String date) {
    return 'Active until $date. Your badge now shows on your profile and listings.';
  }

  @override
  String get professionalStartWith => 'Get started';

  @override
  String get professionalStartCover => 'Add a cover photo to your profile';

  @override
  String get professionalStartInsights => 'View your sales insights';

  @override
  String get professionalStartFeeds => 'Write your first Feeds post';

  @override
  String get professionalDone => 'Done';

  @override
  String get helpCenterTitle => 'Help centre';

  @override
  String get helpBreadcrumbHome => 'Home';

  @override
  String get helpGreeting => 'Hi there, how can RoundStore help?';

  @override
  String get helpMobileGreeting => 'How can RoundStore help?';

  @override
  String get helpHeroSubtitle =>
      'Search the guides, or send a request to our support team.';

  @override
  String get helpSearchHint =>
      'For example: top up points, boost a listing, report a seller';

  @override
  String get helpSearchHintShort => 'Search: top up, boost…';

  @override
  String get helpSearchAction => 'Search';

  @override
  String get helpPopular => 'Popular:';

  @override
  String get helpPopularTopup => 'Top up points';

  @override
  String get helpPopularBoost => 'Boost a listing';

  @override
  String get helpPopularReport => 'Report a violation';

  @override
  String get helpTopicsTitle => 'Guide topics';

  @override
  String get helpTopicsShort => 'Topics';

  @override
  String get helpAllTopics => 'See all topics';

  @override
  String get helpTopicSafety => 'Trading safely';

  @override
  String get helpTopicSafetyBody =>
      'Meet-ups, delivery and scam signs to avoid.';

  @override
  String get helpTopicListings => 'Listing and managing items';

  @override
  String get helpTopicListingsBody =>
      'Post, edit and hide listings, and how long they show.';

  @override
  String get helpTopicOffers => 'Offers';

  @override
  String get helpTopicOffersBody => 'Send, receive and accept price offers.';

  @override
  String get helpTopicReviews => 'Two-way reviews';

  @override
  String get helpTopicReviewsBody =>
      'When you can review and when reviews appear.';

  @override
  String get helpTopicServices => 'Points and paid services';

  @override
  String get helpTopicServicesBody =>
      'Top-ups, boosts, Professional accounts and membership plans.';

  @override
  String get helpTopicReports => 'Reports and moderation';

  @override
  String get helpTopicReportsBody =>
      'Reporting listings and users, and how RoundStore handles it.';

  @override
  String get helpTopicConduct => 'Content rules';

  @override
  String get helpTopicConductBody => 'What you can and cannot post.';

  @override
  String get helpTopicPrivacy => 'Privacy';

  @override
  String get helpTopicPrivacyBody =>
      'Who sees your profile, chats and details.';

  @override
  String get helpTopicTerms => 'Terms and data';

  @override
  String get helpTopicTermsBody => 'Terms of use and the personal data policy.';

  @override
  String get helpNotFoundTitle => 'Can\'t find an answer?';

  @override
  String get helpNotFoundBody =>
      'Send a request to our support team. Replies appear below and in your notifications.';

  @override
  String get helpSendRequest => 'Send a support request';

  @override
  String get helpYourRequests => 'Your requests';

  @override
  String helpRequestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
    );
    return '$_temp0';
  }

  @override
  String get helpNoRequests => 'You haven\'t sent any requests yet.';

  @override
  String get helpTicketsError => 'Couldn\'t load your support requests.';

  @override
  String get helpStatusOpen => 'In progress';

  @override
  String get helpStatusResolved => 'Resolved';

  @override
  String helpTicketReplied(String date) {
    return 'RoundStore replied · $date';
  }

  @override
  String helpTicketSent(String date) {
    return 'Sent · $date';
  }

  @override
  String helpResultsTitle(String query) {
    return 'Results for \"$query\"';
  }

  @override
  String get helpNoResults =>
      'No matching guides. Try other words or send a support request.';

  @override
  String get helpSearchError =>
      'Search isn\'t available right now. Please try again.';

  @override
  String get helpSent =>
      'Request sent. RoundStore will reply under Your requests.';

  @override
  String get helpSendError => 'Couldn\'t send. Please try again.';

  @override
  String get helpSubjectLabel => 'Subject';

  @override
  String helpSubjectRange(int min, int max) {
    return '$min–$max characters';
  }

  @override
  String get helpContentLabel => 'Message';

  @override
  String get helpNoPasswordWarning =>
      'RoundStore will never ask for your password or OTP. Don\'t send them here.';

  @override
  String get helpSendAction => 'Send request';

  @override
  String get helpTicketTitle => 'Support request';

  @override
  String helpTicketSentAt(String time) {
    return 'Sent $time';
  }

  @override
  String get helpTicketMissing => 'This request couldn\'t be found.';

  @override
  String get helpTicketResolvedNote =>
      'This request is resolved. Need more help? Send a new request.';

  @override
  String get helpNewRequest => 'Send a new request';

  @override
  String get helpReplyHint => 'Reply to RoundStore…';

  @override
  String get helpYou => 'You';

  @override
  String get notifSupportRepliedTitle =>
      'RoundStore replied to your support request';

  @override
  String notifSupportRepliedBody(String subject) {
    return 'Your request \"$subject\" has a reply. Tap to view.';
  }

  @override
  String notifSupportResolvedBody(String subject) {
    return 'Your request \"$subject\" has a reply and is marked resolved.';
  }

  @override
  String get legalTitle => 'Terms and data';

  @override
  String get legalTermsTitle => 'Terms of use';

  @override
  String get legalPrivacyTitle => 'Personal data policy';

  @override
  String get legalTermsTab => 'Terms';

  @override
  String get legalPrivacyTab => 'Personal data';

  @override
  String get legalOnThisPage => 'ON THIS PAGE';

  @override
  String get legalDataRequest => 'Send a data request';

  @override
  String get footerTagline =>
      'Buy, sell and swap pre-loved items with people near you.';

  @override
  String get footerSendRequest => 'Send a support request';

  @override
  String get footerPaymentNote =>
      'Top up points via VietQR to use RoundStore services.';

  @override
  String partnerStepOf(int step, int total) {
    return 'Step $step/$total';
  }

  @override
  String get partnerBecomeTitle => 'Become a RoundStore Partner';

  @override
  String get partnerYouNeed => 'You need:';

  @override
  String get partnerNeedProfessional => 'An active Professional account';

  @override
  String partnerProfessionalUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get partnerNeedProfessionalMissing =>
      'You don\'t have an active Professional account yet';

  @override
  String get partnerNeedLicense =>
      'A valid business licence (household business or company)';

  @override
  String get partnerNeedTaxCode => 'Your business tax code';

  @override
  String get partnerNeedPolicy =>
      'A warranty and returns commitment under RoundStore policy';

  @override
  String get partnerSeeBenefits => 'See Partner benefits';

  @override
  String get partnerBenefitsTitle => 'Partner benefits';

  @override
  String get partnerPerkBadgeTitle => 'Partner badge';

  @override
  String get partnerPerkBadgeBody =>
      'An orange badge on all your listings and your profile, in place of the Professional seller badge.';

  @override
  String get partnerPerkPolicyTitle => 'Warranty and returns on every listing';

  @override
  String get partnerPerkPolicyBody =>
      'Buyers see your policy straight away and feel safer. RoundStore helps when there\'s a complaint.';

  @override
  String get partnerPerkDirectoryTitle => 'Listed in RoundStore Partners';

  @override
  String get partnerPerkDirectoryBody =>
      'Buyers can find and follow you in the Partner directory.';

  @override
  String get partnerPerkPosterTitle => 'Home page posters';

  @override
  String get partnerPerkPosterBody =>
      'Rent a home page banner poster for 3, 7 or 14 days, paid with points.';

  @override
  String get partnerFreeReview =>
      'Free to apply · reviewed within 1–2 working days';

  @override
  String get partnerStart => 'Start your application';

  @override
  String get partnerDocumentsStepTitle => 'Business documents';

  @override
  String get partnerContinue => 'Continue';

  @override
  String get partnerPolicyStepHint =>
      'Applies to faulty or not-as-described items, not when the buyer changes their mind.';

  @override
  String get partnerPreviewLabel => 'Buyers will see this on every listing';

  @override
  String get partnerPreviewSupport => 'RoundStore helps resolve complaints';

  @override
  String get partnerSentTitle => 'Partner application sent';

  @override
  String get partnerSentBody =>
      'RoundStore will review it within 1–2 working days and let you know in your notifications.';

  @override
  String get partnerTimelineSent => 'Application sent';

  @override
  String get partnerTimelineReview => 'RoundStore is reviewing';

  @override
  String get partnerTimelineReviewBody => 'Checking your licence and tax code';

  @override
  String get partnerTimelineResult => 'Result';

  @override
  String partnerTimelineExpected(String date) {
    return 'Expected before $date';
  }

  @override
  String get partnerViewApplication => 'View your application';

  @override
  String get partnerResubmit => 'Edit and resubmit';

  @override
  String get partnerStartPoster => 'Rent a home page poster';

  @override
  String get partnerStartDirectory => 'View RoundStore Partners';

  @override
  String get partnerStartPolicy => 'Edit your warranty and returns policy';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authForgotPasswordTitle => 'Forgot password';

  @override
  String get authForgotPasswordLink => 'Forgot password?';

  @override
  String get authLoginWelcome => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Sign in to save listings, chat and sell.';

  @override
  String get authLoginFailed =>
      'Incorrect email or password. Please try again.';

  @override
  String get authEnterVerificationCode => 'Enter verification code';

  @override
  String get authProcessing => 'Processing…';

  @override
  String get authVerifying => 'Verifying…';

  @override
  String get authSending => 'Sending…';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authRememberPassword => 'Remembered your password?';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authOr => 'or';

  @override
  String get authRegisterTitle => 'Create a RoundStore account';

  @override
  String get authRegisterSubtitle => 'One account for buying and selling.';

  @override
  String get authFullName => 'Full name';

  @override
  String get authFullNameHint => 'Your name';

  @override
  String get authUsername => 'Username';

  @override
  String get authUsernameHint => 'e.g. minh_restore';

  @override
  String get authPasswordHint => 'At least 8 characters';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authConfirmPasswordHint => 'Re-enter your password';

  @override
  String get authConfirmNewPasswordHint => 'Re-enter your new password';

  @override
  String get authAgreePrefix => 'I agree to the ';

  @override
  String get authAgreeTerms => 'Terms';

  @override
  String get authAgreeAnd => ' and ';

  @override
  String get authAgreePrivacy => 'Privacy Policy';

  @override
  String get authAcceptTermsRequired =>
      'You need to accept the terms to continue.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String authFieldRequired(String field) {
    return 'Please enter $field.';
  }

  @override
  String get authEmailRequired => 'Please enter your email.';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authFullNameLength => 'Full name must be 2–80 characters.';

  @override
  String get authUsernameInvalid =>
      'Use 3–30 characters: lowercase letters, numbers, dots or underscores, with at least one letter; dots can\'t be first, last or next to each other.';

  @override
  String get authPasswordInvalid =>
      'Password must be 8–72 characters with uppercase, lowercase and a number.';

  @override
  String get authPasswordRequired => 'Please enter your password.';

  @override
  String get authPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get authWelcomeHeadline => 'Good stuff';

  @override
  String get authWelcomeHeadlineAccent => 'finds a new home.';

  @override
  String get authWelcomeSubtitle =>
      'Buy and sell pre-loved items near you. Chat and negotiate directly with sellers.';

  @override
  String get authWelcomeOneAccount => 'One account to both buy and sell.';

  @override
  String get authBrowseWithoutAccount => 'Browse listings without an account ›';

  @override
  String get authHeroElectronics => 'PHONES & ELECTRONICS';

  @override
  String get authHeroFurniture => 'FURNITURE';

  @override
  String get authHeroChair => 'Wooden chair';

  @override
  String get authHeroNegotiating => '1.2 km · Negotiating';

  @override
  String get authResetPasswordTitle => 'Reset password';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your registered email. RoundStore will send you a verification code to create a new password.';

  @override
  String get authSendCode => 'Send verification code';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authCreateNewPassword => 'Create a new password';

  @override
  String get authResetPasswordSubtitle =>
      'Choose a new, secure password for your RoundStore account.';

  @override
  String get authPasswordRule =>
      '• 8–72 characters with uppercase, lowercase and a number';

  @override
  String get authPasswordMatchRule => '• Both passwords must match';

  @override
  String get authEmailVerifiedTitle => 'Email verified';

  @override
  String get authEmailVerifiedBody =>
      'Your RoundStore account is ready. Find great deals, message sellers or post your own listings.';

  @override
  String get authContinueExploring => 'Continue exploring';

  @override
  String get authEmailVerifiedNote => 'One account for buying and selling';

  @override
  String get authPasswordResetTitle => 'Password reset';

  @override
  String get authPasswordResetBody =>
      'You can now sign in to RoundStore with your new password.';

  @override
  String get chatActiveNow => 'Active now';

  @override
  String get chatNoActivity => 'No activity status yet';

  @override
  String get chatActiveJustNow => 'Active just now';

  @override
  String chatActiveMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Active $count minutes ago',
      one: 'Active 1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String chatActiveHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Active $count hours ago',
      one: 'Active 1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String chatActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Active $count days ago',
      one: 'Active 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get chatHideConversation => 'Hide conversation';

  @override
  String get chatBlockUser => 'Block user';

  @override
  String get chatUnblockUser => 'Unblock user';

  @override
  String get chatHideConfirm =>
      'This conversation will be hidden from your inbox and will come back when a new message arrives.';

  @override
  String get chatBlockConfirm =>
      'Neither of you will be able to message the other until you unblock.';

  @override
  String get chatUnblockConfirm => 'Let both of you message each other again?';

  @override
  String get chatSaveFailed => 'Couldn\'t save your changes. Please try again.';

  @override
  String get chatReportSent => 'Report sent to RoundStore.';

  @override
  String get chatReportFailed =>
      'Couldn\'t send the report. Check your connection, or you may already have a report pending.';

  @override
  String get chatReplyAbout => 'Message';

  @override
  String get chatDiscussedListings => 'Listings discussed';

  @override
  String get chatViewProfile => 'View profile';

  @override
  String get chatReloadMedia => 'Reload photos and videos';

  @override
  String get chatNoMediaInConversation =>
      'No photos or videos in this conversation yet.';

  @override
  String get chatReloadListings => 'Reload listings';

  @override
  String get chatNoDiscussedListings =>
      'You haven\'t discussed any listings yet.';

  @override
  String get chatReport => 'Report';

  @override
  String get chatReportUserTitle => 'Report user';

  @override
  String get chatReportDetails => 'Describe what happened';

  @override
  String get chatSendReport => 'Send report';

  @override
  String get chatSeeMore => 'See more';

  @override
  String get chatNoMedia => 'No photos or videos yet.';

  @override
  String get supportTitle => 'Help & FAQ';

  @override
  String get supportSearchLabel => 'Search the help docs for an answer';

  @override
  String get supportSendRequest => 'Send a support request';

  @override
  String get supportNewRequest => 'Support request';

  @override
  String get supportAdmin => 'Admin';

  @override
  String get supportYou => 'You';

  @override
  String get supportSubjectLabel => 'Subject (5–160 characters)';

  @override
  String get supportContentLabel => 'Message';

  @override
  String get supportSend => 'Send';

  @override
  String get supportServerUnreachable => 'Couldn\'t reach the server.';

  @override
  String get supportLoadFailed => 'Couldn\'t load data. Sign in or try again.';

  @override
  String get supportEmpty => 'No data yet.';

  @override
  String get pwChangeTitle => 'Change password';

  @override
  String get pwSetTitle => 'Set a password';

  @override
  String get pwChangeIntro =>
      'After you change it, other devices signed in to your account will be signed out.';

  @override
  String get pwSetIntro =>
      'You sign in with Google. Set a password to also sign in with your email. Other devices will be signed out.';

  @override
  String get pwCurrent => 'Current password';

  @override
  String get pwNew => 'New password';

  @override
  String get pwConfirm => 'Confirm new password';

  @override
  String get pwRules =>
      '8-72 characters with an uppercase letter, a lowercase letter and a number.';

  @override
  String get pwCurrentRequired => 'Enter your current password.';

  @override
  String get pwWeak =>
      'Use 8-72 characters with an uppercase letter, a lowercase letter and a number.';

  @override
  String get pwMismatch => 'The passwords don\'t match.';

  @override
  String get pwSameAsCurrent =>
      'The new password must be different from the current one.';

  @override
  String get pwWrongCurrent => 'The current password is wrong.';

  @override
  String get pwSubmit => 'Save password';

  @override
  String get pwChanged =>
      'Password changed. Other devices have been signed out.';

  @override
  String get pwSetDone =>
      'Password set. You can now sign in with your email and password.';

  @override
  String get pwFailed => 'Couldn\'t change your password. Please try again.';

  @override
  String get pwShow => 'Show password';

  @override
  String get pwHide => 'Hide password';

  @override
  String get pwRowCaption => 'Changing it signs out your other devices.';

  @override
  String get pwRowCaptionGoogle =>
      'You sign in with Google. Set a password to also sign in with your email.';

  @override
  String get pwNotSet => 'Not set';

  @override
  String get pwRowChange => 'Change';

  @override
  String get pwRowSet => 'Set password';

  @override
  String get authErrMissingFields => 'Please fill in all required fields.';

  @override
  String get authErrInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrEmailNotVerified =>
      'Please verify your email before signing in.';

  @override
  String get authErrAccountDisabled => 'This account is suspended or disabled.';

  @override
  String get authErrAccountUnavailable =>
      'This account is no longer available.';

  @override
  String get authErrAccountNotFound => 'No account found with this email.';

  @override
  String get authErrEmailTaken => 'This email is already in use.';

  @override
  String get authErrUsernameTaken => 'This username is already taken.';

  @override
  String get authErrInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrInvalidUsername =>
      'Username must be 3-30 lowercase letters, numbers, dots or underscores, with at least one letter.';

  @override
  String get authErrInvalidFullName => 'Full name must be 2 to 80 characters.';

  @override
  String get authErrWeakPassword =>
      'Password must be 8-72 characters with an uppercase letter, a lowercase letter and a number.';

  @override
  String get authErrPasswordRequired => 'Please enter your password.';

  @override
  String get authErrWrongPassword => 'Your current password is incorrect.';

  @override
  String get authErrSamePassword =>
      'The new password must be different from the current one.';

  @override
  String get authErrOtpExpired =>
      'The code has expired. Please request a new one.';

  @override
  String get authErrOtpAttempts =>
      'Too many wrong attempts. Please request a new code.';

  @override
  String get authErrResetSession =>
      'Your reset session has expired. Please start again.';

  @override
  String get authErrAlreadyVerified => 'This account is already verified.';

  @override
  String get authErrRateLimited => 'Too many attempts. Please try again later.';

  @override
  String get authErrNetwork =>
      'Cannot reach the server. Check your connection and try again.';

  @override
  String get phoneVerifyErrRegionBlocked =>
      'SMS codes cannot be sent to this country yet. Please try again later.';

  @override
  String get phoneVerifyErrPhoneInUse =>
      'This phone number is already verified on another account.';

  @override
  String get phoneVerifyErrServer =>
      'Could not verify the number right now. Please try again later.';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsHint =>
      'Choose which alerts reach this device';

  @override
  String get settingsGroupPreferences => 'Preferences';

  @override
  String get settingsLanguageCurrent => 'English';

  @override
  String get notifSettingsIntro =>
      'Turning a group off only stops alerts on your device. You can still see them in the Notifications tab.';

  @override
  String get notifSettingsDeviceOff =>
      'Notifications are turned off for RoundStore on this device. Turn them on in your device settings to get alerts.';

  @override
  String get notifSettingsSaveFailed =>
      'Could not save your change. Please try again.';

  @override
  String get notifSettingsLoadFailed =>
      'Could not load your notification settings.';

  @override
  String get notifCatChat => 'Messages';

  @override
  String get notifCatChatHint => 'New chat messages from buyers and sellers';

  @override
  String get notifCatListing => 'My listings';

  @override
  String get notifCatListingHint =>
      'Approvals, rejections, expiry and renewals';

  @override
  String get notifCatActivity => 'Activity';

  @override
  String get notifCatActivityHint =>
      'Offers, reviews, saved listings and matching alerts';

  @override
  String get notifCatWallet => 'Coins and plans';

  @override
  String get notifCatWalletHint => 'Top-ups, boosts, plans and Partner status';

  @override
  String get notifCatSystem => 'From RoundStore';

  @override
  String get notifCatSystemHint => 'Support replies and announcements';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get accGroupAccount => 'Account';

  @override
  String get accGroupSaved => 'Saved and reviews';

  @override
  String get accGroupPlan => 'Plan and partners';

  @override
  String get accGroupSupport => 'Support';

  @override
  String get accEditProfileHint => 'Profile, email, phone and password';

  @override
  String get editProfileAddress => 'Address';

  @override
  String get editProfileAddAddress => 'Add address';

  @override
  String get editProfileAddressCaption =>
      'Your home or shop address. Only you can see it.';

  @override
  String get editProfileAddressSaved => 'Address saved';

  @override
  String get accLanguage => 'Language';

  @override
  String get editProfileAddressSheetTitle => 'Your address';

  @override
  String get editProfileAddressPrivacyNote =>
      'Your address is not shown on your public profile or your listings.';

  @override
  String get feedVideoAdd => 'Add video';

  @override
  String get feedVideoRemove => 'Remove video';

  @override
  String get feedVideoPlay => 'Play video';

  @override
  String get feedVideoPause => 'Pause video';

  @override
  String get feedVideoMute => 'Mute';

  @override
  String get feedVideoUnmute => 'Unmute';

  @override
  String feedMediaLimit(int count) {
    return 'Up to $count photos or videos per post.';
  }

  @override
  String get feedVideoUnavailable => 'Could not play video. Retry';

  @override
  String get feedVideoTooLarge => 'Video must be 100 MB or smaller.';

  @override
  String get feedVideoTooLong => 'Video must be no longer than 60 seconds.';

  @override
  String get feedVideoUploadError =>
      'Could not upload the video. Check the MP4, MOV or WebM file and retry.';

  @override
  String get feedVideoNetworkError =>
      'Couldn\'t reach the server. Check your connection and retry.';

  @override
  String get feedVideoPickError =>
      'Could not pick the video. Please try again.';

  @override
  String get feedVideoSelected => 'Selected video';

  @override
  String get feedVideoLimits => 'Up to 60 seconds, 100 MB · MP4, MOV, WebM';

  @override
  String feedDailyLimit(int count) {
    return 'You\'ve posted $count posts today. Come back tomorrow.';
  }

  @override
  String get displayDaysExtendLater =>
      'Need more time? Extend by 15 or 30 days from My listings, as often as you like.';

  @override
  String displayDaysPlanDiscount(int percent) {
    return '$percent% Business plan discount applied';
  }

  @override
  String get extendUnavailable =>
      'This category has no extension price yet. Please try again later.';

  @override
  String get partnerNeedBusiness =>
      'An active paid Business plan (Basic or higher)';

  @override
  String get partnerNeedBusinessMissing =>
      'You don\'t have an active paid Business plan';

  @override
  String get plansRowServiceDiscount =>
      'Discount on extra listings, bumps, extra display days and Spotlight';

  @override
  String accTabExpired(int count) {
    return 'EXPIRED ($count)';
  }

  @override
  String accTabDraft(int count) {
    return 'DRAFTS ($count)';
  }

  @override
  String get accEmptyExpired => 'No expired listings';

  @override
  String get accEmptyDraft => 'No drafts yet';

  @override
  String get accContinueDraft => 'Continue editing';

  @override
  String get plansPayMethod => 'Payment method';

  @override
  String get plansPayWithCredits => 'Points in wallet';

  @override
  String get plansPayWithQr => 'Bank transfer (QR)';

  @override
  String get plansPayWithQrHint =>
      'Scan with your banking app; the plan activates as soon as the payment arrives.';

  @override
  String plansPayQrAction(String amount) {
    return 'Pay $amount';
  }

  @override
  String get plansQrSuccessTitle => 'Plan activated';

  @override
  String get plansQrSuccessBody => 'Payment received, your plan is now active.';

  @override
  String get accMarkedSold => 'Moved to the Sold tab';

  @override
  String get accMarkSoldFailed => 'Couldn\'t mark it as sold, please try again';

  @override
  String get accDeleteListing => 'Delete';

  @override
  String get accDeleteListingTitle => 'Delete this listing?';

  @override
  String get accDeleteListingBody =>
      'The listing disappears from your listings and from search. Chats about it stay. This can\'t be undone.';

  @override
  String get accListingDeleted => 'Listing deleted';

  @override
  String get accDeleteListingFailed =>
      'Couldn\'t delete the listing, please try again';

  @override
  String get promoBoostLead =>
      'Moves your listing back to the top of its category like a new post, so more people see it.';

  @override
  String get promoSpotlightLead =>
      'Keeps your listing in a featured spot on the home page and at the top of its category.';

  @override
  String get promoBoostDesc =>
      'Your listing goes to the top of its category for the time you pick.';

  @override
  String promoFromPrice(String price) {
    return 'From $price';
  }

  @override
  String get promoTotal => 'Total';

  @override
  String promoWalletLeft(String left) {
    return '$left left in your wallet';
  }
}
