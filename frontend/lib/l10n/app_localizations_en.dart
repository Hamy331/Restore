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
  String get sellerPartnerInfo =>
      'This shop is approved by RoundStore. Ask the shop about warranty and returns for this listing.';

  @override
  String get sellerGotIt => 'Got it';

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
  String get listingCall => 'Call';

  @override
  String get listingShowPhone => 'Show phone number';

  @override
  String get listingCallUnavailable => 'Dial this number manually:';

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
  String get feedRequired => 'Add text or a photo before posting.';

  @override
  String get feedDraftLimit => 'Up to 2,000 characters';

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
  String get feedCloseImage => 'Close image';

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
  String get accChangeAvatar => 'Change photo';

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
  String get accCreateStore => 'Become a Shop';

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
  String get accStores => 'Stores / brand pages';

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
  String get appName => 'RoundStore';

  @override
  String get loginTitle => 'Login to your Account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get orSignInWith => 'Or sign in with';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign up';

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
  String get deviceNotSupportedDesc =>
      'The RoundStore application is currently designed and optimized exclusively for mobile handheld experiences.';

  @override
  String get loginSuccessMsg => 'Successfully logged into the system.';

  @override
  String get loginErrorMsg => 'Invalid email or password.';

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
  String get settingsTitle => 'Settings';

  @override
  String memberSince(String year) {
    return 'Member since $year';
  }

  @override
  String get editProfile => 'Edit profile';

  @override
  String get activeListings => 'Active listings';

  @override
  String get soldListings => 'Sold listings';

  @override
  String get myAccount => 'My account';

  @override
  String get savedListings => 'Saved listings';

  @override
  String get reviews => 'Reviews';

  @override
  String get notifications => 'Notifications';

  @override
  String get addressArea => 'Address / Area';

  @override
  String get restoreAi => 'RoundStore AI';

  @override
  String get help => 'Help';

  @override
  String get logout => 'Log out';

  @override
  String newCount(int count) {
    return '$count new';
  }

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get changeAvatar => 'Change profile photo';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get birthday => 'Date of birth';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get district1Hcm => 'District 1, Ho Chi Minh City';

  @override
  String get thuDucHcm => 'Thu Duc, Ho Chi Minh City';

  @override
  String get district3Hcm => 'District 3, Ho Chi Minh City';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get options => 'Options';

  @override
  String get receiveNotifications => 'Receive notifications';

  @override
  String get privacy => 'Privacy';

  @override
  String get changePassword => 'Change password';

  @override
  String get helpSupport => 'Help / Support';

  @override
  String get termsPolicies => 'Terms & policies';

  @override
  String savedCount(int count) {
    return '$count saved listings';
  }

  @override
  String get tapHeartToRemove => 'Tap ♡ to remove';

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
  String get exploreProducts => 'Explore products';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get newMessage => 'New message';

  @override
  String get newMessageDescription =>
      'Minh Anh sent another photo of the Canon AE-1.';

  @override
  String get newOffer => 'New price offer';

  @override
  String get newOfferDescription =>
      'There is a 2,200,000 đ offer for the Canon AE-1 listing.';

  @override
  String get offerResponse => 'Offer response';

  @override
  String get offerResponseDescription =>
      'Minh Anh proposed another price: 2,300,000 đ.';

  @override
  String get listingApproved => 'Listing approved';

  @override
  String get listingApprovedDescription =>
      'The vintage brass desk lamp listing is now visible.';

  @override
  String get listingNeedsEdit => 'Listing needs changes';

  @override
  String get listingNeedsEditDescription =>
      'Please add photos to the oak chair listing.';

  @override
  String get listingSavedNotification => 'Your listing was saved';

  @override
  String get listingSavedDescription =>
      '3 people saved your Canon AE-1 listing.';

  @override
  String get sellerTitle => 'Seller';

  @override
  String get sellerName => 'Minh Anh';

  @override
  String get sellerArea => 'District 1, Ho Chi Minh City';

  @override
  String get sellerMemberSince => 'Member since 2022';

  @override
  String get ratingValue => '★ 4.9';

  @override
  String ratingCount(int count) {
    return '$count ratings';
  }

  @override
  String get sellingListings => 'Listings for sale';

  @override
  String get chat => 'Chat';

  @override
  String get viewListings => 'View listings';

  @override
  String listingCountShort(int count) {
    return '$count listings ›';
  }

  @override
  String get reportSeller => 'Report seller';

  @override
  String get sellerRatingsTitle => 'Seller ratings';

  @override
  String get communityReviews => 'Community reviews';

  @override
  String reviewCount(int count) {
    return '$count reviews';
  }

  @override
  String get writeReview => 'Write a review';

  @override
  String get leaveReviewTitle => 'Write review';

  @override
  String get sellerRoleArea => 'Seller · District 1, HCMC';

  @override
  String get reviewQuestion => 'How would you rate the seller?';

  @override
  String starSelection(int count, String label) {
    return '$count stars · $label';
  }

  @override
  String get veryGood => 'Very good';

  @override
  String get selected => 'Selected';

  @override
  String get optionalReview => 'Review (optional)';

  @override
  String get reviewHint => 'Share your exchange experience...';

  @override
  String get reviewGuidance =>
      'Reviews help the community understand sellers. Please share your exchange experience.';

  @override
  String get submitReview => 'Submit review';

  @override
  String get reportListing => 'Report listing';

  @override
  String get reportUser => 'Report user';

  @override
  String get report => 'Report';

  @override
  String get reportReason => 'Report reason';

  @override
  String get inappropriateContent => 'Inappropriate content';

  @override
  String get suspectedFraud => 'Suspected fraud';

  @override
  String get prohibitedProduct => 'Prohibited product';

  @override
  String get misleadingInformation => 'Misleading information';

  @override
  String get spam => 'Spam';

  @override
  String get otherReason => 'Other reason';

  @override
  String get optionalDescription => 'Additional description (optional)';

  @override
  String get reportDescriptionHint => 'Add information to help us review...';

  @override
  String get submitReport => 'Submit report';

  @override
  String get reportSuccessTitle => 'Report submitted';

  @override
  String get reportSuccessDescription =>
      'Thank you for helping keep RoundStore safe. Our moderation team will review this content.';

  @override
  String get goBack => 'Go back';

  @override
  String get reportedListingTitle => 'Canon AE-1 camera + 50mm lens';

  @override
  String get reportedListingMeta => 'Listing by Minh Anh · District 1';

  @override
  String get aiSampleCameraQuery => 'Find a film camera under 4 million';

  @override
  String get aiSampleGamingQuery => 'Find a gaming laptop under 15 million';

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
  String get aiEmptyStateMenu => 'View empty state';

  @override
  String get aiErrorStateMenu => 'View error state';

  @override
  String get aiInputHint => 'Ask about products, price, area...';

  @override
  String get askRestoreAi => 'Ask RoundStore AI';

  @override
  String get aiIntro =>
      'Describe what you need. AI will find and compare suitable RoundStore listings.';

  @override
  String get quickPrompts => 'Quick prompts';

  @override
  String get sellerOwnsListings => 'Listings belong to sellers';

  @override
  String get sellerOwnsListingsDescription =>
      'Open a listing and contact the seller directly when interested.';

  @override
  String get continueConversation =>
      'You can continue asking in the same conversation';

  @override
  String get continueConversationTips =>
      '• Limit price and area\n• Choose brand or condition\n• Compare listing information';

  @override
  String get aiDefaultQuery => 'Find a film camera under 4 million in HCMC';

  @override
  String get aiResultsMessage =>
      'I found 2 matching film camera listings. Open either listing to see more.';

  @override
  String get aiFilteredMessage =>
      'I updated the results using your new request.';

  @override
  String get matchingListingsDemo => 'MATCHING LISTINGS · DEMO DATA';

  @override
  String get canonListingTitle => 'Canon AE-1 + 50mm lens';

  @override
  String get canonPrice => '2,450,000 đ';

  @override
  String get canonLocationTime => 'District 1 · 2 hours ago';

  @override
  String get nikonListingTitle => 'Nikon FM2 camera';

  @override
  String get nikonPrice => '3,800,000 đ';

  @override
  String get nikonLocationTime => 'District 10 · Yesterday';

  @override
  String get sellerDataCaveat =>
      'Price and condition are based on seller-provided information.';

  @override
  String get youCanAskNext => 'You can ask next:';

  @override
  String get canonOnly => 'Canon only';

  @override
  String get compareTheseTwo => 'Compare these two';

  @override
  String get comparisonMessage =>
      'I compared the information in these two RoundStore listings.';

  @override
  String get canonVsNikon => 'Canon AE-1 and Nikon FM2';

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
  String get goodCondition => 'Good';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get twoHoursAgo => '2 hours ago';

  @override
  String get sellerInfoOnly => 'Based only on information provided by sellers.';

  @override
  String get viewCanon => 'View Canon →';

  @override
  String get viewNikon => 'View Nikon →';

  @override
  String get aiEmptyTitle => 'No matching listings';

  @override
  String get aiEmptyDescription =>
      'Try a wider area, a higher price range, or a shorter product description.';

  @override
  String get adjustRequest => 'Adjust request';

  @override
  String get aiErrorTitle => 'Unable to answer right now';

  @override
  String get aiErrorDescription =>
      'Your conversation is preserved. You can retry without entering it again.';

  @override
  String get retry => 'Retry';

  @override
  String get loadErrorTitle => 'Couldn\'t load data';

  @override
  String get loadErrorBody => 'Check your connection and try again.';

  @override
  String featureApiPending(String action) {
    return '$action will be connected in the API phase.';
  }

  @override
  String get createListing => 'Create listing';

  @override
  String get editListing => 'Edit listing';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String stepCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String productPhotosCount(int count) {
    return 'Product photos · $count/10';
  }

  @override
  String get addPhotos => 'Add photos';

  @override
  String get firstPhotoHint =>
      'The first photo is the cover · Hold and drag to reorder';

  @override
  String get productName => 'Product name';

  @override
  String get category => 'Category';

  @override
  String get electronicsCamera => 'Electronics › Camera';

  @override
  String get newCondition => 'New';

  @override
  String get usedCondition => 'Used';

  @override
  String get photoTip =>
      'Tip: clear photos from multiple angles make your listing more trustworthy.';

  @override
  String get negotiable => 'Negotiable';

  @override
  String get description => 'Description';

  @override
  String get location => 'Location';

  @override
  String get contactPreference => 'Preferred contact';

  @override
  String get phone => 'Phone';

  @override
  String get directArrangementNote =>
      'Buyers and sellers arrange delivery and payment themselves.';

  @override
  String get continueAction => 'Continue';

  @override
  String get preview => 'Preview';

  @override
  String get publishListing => 'Publish listing';

  @override
  String get boostListing => 'Boost listing';

  @override
  String get boostVisibilityTitle => 'Increase visibility';

  @override
  String get boostVisibilityDescription =>
      'Your listing is prioritized during the selected period. This does not guarantee a buyer.';

  @override
  String get selectBoostDuration => 'Choose boost duration';

  @override
  String get boost24Hours => 'Boost for 24 hours';

  @override
  String get boost3Days => 'Boost for 3 days';

  @override
  String get boost7Days => 'Boost for 7 days';

  @override
  String get visible24Hours => 'Priority visibility for 24 hours';

  @override
  String get visible3Days => 'Continuous priority visibility for 3 days';

  @override
  String get visible7Days => 'Continuous priority visibility for 7 days';

  @override
  String get boostPrice24 => '19,000 đ';

  @override
  String get boostPrice3Days => '49,000 đ';

  @override
  String get boostPrice7Days => '99,000 đ';

  @override
  String get boostDemoPriceNote =>
      'Demo service price · official pricing will be confirmed later.';

  @override
  String get confirmPromotionService => 'Confirm promotion service';

  @override
  String get currentListing => 'Current listing';

  @override
  String get listingVisibilityStatus => 'Visible · Current listing';

  @override
  String get boostPackage => 'Boost package';

  @override
  String get duration => 'Duration';

  @override
  String get serviceFee => 'Service fee';

  @override
  String get totalServiceFee => 'Total service fee';

  @override
  String get threeDays => '3 days';

  @override
  String get seventyTwoHours => '72 hours';

  @override
  String get restoreServiceFee => 'RoundStore service fee';

  @override
  String get boostServiceBoundary =>
      'You are paying to promote your listing, not paying for the product. RoundStore does not collect buyer-seller payments.';

  @override
  String get continuePayment => 'Continue to payment';

  @override
  String get servicePayment => 'Service payment';

  @override
  String get vnpay => 'VNPay';

  @override
  String get vnpayDescription => 'Pay the listing promotion fee through VNPay';

  @override
  String get confirmPayment => 'Confirm payment';

  @override
  String get paymentResult => 'Payment result';

  @override
  String get paymentSuccess => 'Payment successful';

  @override
  String get boostActivatedDescription =>
      'Your listing was boosted successfully';

  @override
  String get transactionDetails => 'Transaction details';

  @override
  String get transactionCode => 'Transaction code';

  @override
  String get transactionCodeValue => 'RST-BST-260925-0842';

  @override
  String get amount => 'Amount';

  @override
  String get boostPeriod => 'Boost period';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get viewListing => 'View listing';

  @override
  String get backToManageListings => 'Back to manage listings';

  @override
  String get activeBoost => 'Boost active';

  @override
  String get activeBoostDescription =>
      'This listing is being prioritized until the promotion ends.';

  @override
  String get expiredBoost => 'Boost expired';

  @override
  String get expiredBoostDescription =>
      'The promotion ended. Your listing remains publicly visible.';

  @override
  String get boostUnavailable => 'Boost unavailable';

  @override
  String get boostUnavailableDescription =>
      'Only active, approved listings can be boosted.';

  @override
  String get boostAgain => 'Boost again';

  @override
  String get boostPaymentFailed => 'Payment failed';

  @override
  String get boostPaymentCancelled => 'Payment cancelled';

  @override
  String get boostPaymentPending => 'Payment verification pending';

  @override
  String get tryPaymentAgain => 'Try payment again';

  @override
  String get manageListings => 'Manage listings';

  @override
  String get feedsTitle => 'Feeds';

  @override
  String get feedsComingSoon => 'Feeds are coming soon';

  @override
  String get newListing => 'New listing';

  @override
  String get visibleStatus => 'Visible';

  @override
  String get pendingStatus => 'Pending';

  @override
  String get hiddenStatus => 'Hidden';

  @override
  String get soldStatus => 'Sold';

  @override
  String listingStatusCount(int count, String status) {
    return '$count $status';
  }

  @override
  String get hideListing => 'Hide';

  @override
  String get markAsSold => 'Mark as sold';

  @override
  String get deleteListing => 'Delete';

  @override
  String get showAgain => 'Show again';

  @override
  String get pendingStatusNote =>
      'This listing is being reviewed before it becomes visible.';

  @override
  String get hiddenStatusNote =>
      'This listing is hidden and buyers cannot find it in search results.';

  @override
  String get soldStatusNote =>
      'Sold listings no longer appear in search results.';

  @override
  String get markSoldTitle => 'Mark listing as sold?';

  @override
  String get markSoldDescription =>
      'The listing will no longer be available to buyers.';

  @override
  String get platformNoOrderPayment =>
      'This action does not create an order or transaction. RoundStore does not process payment.';

  @override
  String get cancel => 'Cancel';

  @override
  String get homeTitle => 'Home';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesPickConversation => 'Pick a conversation';

  @override
  String get listingDetailTitle => 'Listing details';

  @override
  String galleryPosition(int current, int total) {
    return '$current / $total';
  }

  @override
  String get listingLocationMeta =>
      '⌖ District 1, Ho Chi Minh City · Posted 2 hours ago';

  @override
  String get usedGoodCondition => 'Used · Good condition';

  @override
  String get productDescription => 'Product description';

  @override
  String get canonDescription =>
      'Canon AE-1 works well with an accurate light meter. Includes an FD 50mm f/1.8 lens, strap, and leather case. Available to inspect in District 1.';

  @override
  String get sellerRatingMeta => '★ 4.9 · 48 ratings · Quick response';

  @override
  String get similarListings => 'Similar listings';

  @override
  String get seeMore => 'See more ›';

  @override
  String get makeOffer => 'Make offer';

  @override
  String get chooseCategoryTitle => 'Choose category';

  @override
  String get categoryElectronicsTitle => 'Electronics';

  @override
  String get categoryElectronicsDesc => 'Laptops, Cameras, Headphones,...';

  @override
  String get categoryVehiclesTitle => 'Vehicles';

  @override
  String get categoryVehiclesDesc => 'Motorbikes, Bicycles, Cars, Parts,...';

  @override
  String get categoryFashionTitle => 'Fashion';

  @override
  String get categoryFashionDesc => 'Clothes, Shoes, Bags,...';

  @override
  String get categoryHomeTitle => 'Household';

  @override
  String get categoryHomeDesc => 'Furniture, Lighting, Kitchenware, Decor,...';

  @override
  String get step1Title => 'Photos & Product';

  @override
  String productPhotosInfo(int count) {
    return 'Product photos · $count/10';
  }

  @override
  String get coverImageHint =>
      'First photo is cover · Tap a photo to set as cover';

  @override
  String get productNameLabel => 'Product name';

  @override
  String get productNameMinLengthError =>
      'Product name must be at least 5 characters';

  @override
  String get categoryLabel => 'Category';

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
  String get sellerPersonal => 'Personal';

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
  String get homeGreeting => 'Hi there 👋';

  @override
  String get homeHeadline => 'What are you hunting for today?';

  @override
  String get homeSearchHint => 'Search pre-loved and swap items...';

  @override
  String get searchProductsHint => 'Search products...';

  @override
  String get homeChangeArea => 'Change area';

  @override
  String get homeAreaLocating => 'Locating...';

  @override
  String get homeForYouTitle => 'Picked for you';

  @override
  String get homeLatestTitle => 'Fresh listings';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeFeaturedTag => 'Hot';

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
  String homeGreetingName(String name) {
    return 'Hi there, $name 👋';
  }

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
  String get homeQuickTrustedShops => 'Trusted shops';

  @override
  String get homeQuickTrustedShopsDesc => 'Verified and top rated';

  @override
  String get homeQuickFollowing => 'Following';

  @override
  String get homeQuickFollowingDesc => 'Shops and people you follow';

  @override
  String get homeBannerTooltip => 'Promotion banner';

  @override
  String get productDetailTitle => 'Product details';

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
  String get productSellerTitle => 'Seller';

  @override
  String get productSellerVerified => 'Verified';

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
  String get productBuyNow => 'Buy now';

  @override
  String get productProposeExchange => 'Propose a swap';

  @override
  String get productEditListing => 'Edit listing';

  @override
  String get productBoost => 'Boost';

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
  String get productOfferInvalid => 'Enter an amount greater than 0';

  @override
  String get productOfferTooHigh =>
      'Your offer cannot be higher than the asking price';

  @override
  String get productOfferSubmit => 'Send offer';

  @override
  String get productOfferSent =>
      'Offer sent. Continue the conversation with the seller here.';

  @override
  String productOfferBelow(String percent, String difference) {
    return '$percent below the asking price (-$difference)';
  }

  @override
  String productOfferAbove(String percent, String difference) {
    return '$percent above the asking price (+$difference)';
  }

  @override
  String get productOfferEqual => 'Same as the asking price';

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
  String get productBuySent =>
      'Purchase request sent. The seller will reply in chat.';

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
  String get nearbyFilters => 'Filters';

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
  String get listingSortTitle => 'Sort by';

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
  String get searchShopsSection => 'Shops';

  @override
  String get searchUsersSection => 'People';

  @override
  String searchShopSubtitle(int followers, int listings) {
    return '$followers followers · $listings listings';
  }

  @override
  String searchUserSubtitle(String username, int listings) {
    return '@$username · $listings listings';
  }

  @override
  String get searchUserHasShop => 'Has a trusted shop';

  @override
  String get searchShopStripTitle => 'Matching shops';

  @override
  String searchShopsEmpty(String query) {
    return 'No shops match “$query”';
  }

  @override
  String searchUsersEmpty(String query) {
    return 'No people match “$query”';
  }

  @override
  String get searchAccountsEmptyBody =>
      'Try the exact name, or type @ before a username.';

  @override
  String get areaSearchHint => 'Search ward or province...';

  @override
  String get areaMyLocationSubtitle => 'Use your current GPS location';

  @override
  String get areaRecentTitle => 'Recently chosen areas';

  @override
  String get areaWholeProvince => 'Whole province / city';

  @override
  String get areaNoResultsTitle => 'No matching area';

  @override
  String get areaNoResultsBody => 'Try another ward or province name.';

  @override
  String get areaSearchErrorTitle => 'Couldn\'t search areas';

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
  String get categoryDetailSearch => 'Search';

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
  String get areaNationwideSubtitle => 'Any area, listings from anywhere';

  @override
  String get trustedShopsTitle => 'Trusted shops';

  @override
  String get trustedShopsSubtitle => 'Genuine stores verified by RoundStore';

  @override
  String get trustedShopsAllCategories => 'All';

  @override
  String get trustedShopsOfficialTitle => 'Official brands';

  @override
  String get trustedShopsCertifiedTitle => 'RoundStore certified';

  @override
  String get trustedShopsShowcaseTitle => 'Shop by brand';

  @override
  String get trustedShopsShowcaseSubtitle =>
      'Picks from the most followed shops';

  @override
  String get trustedShopsViewShop => 'View shop';

  @override
  String get trustedShopsAllProductsTitle => 'All products';

  @override
  String get trustedShopsAllProductsSubtitle => 'From every verified shop';

  @override
  String get trustedShopsEndOfList =>
      'You\'ve seen every product from trusted shops';

  @override
  String get trustedShopsEmptyTitle => 'No trusted shops here yet';

  @override
  String get trustedShopsEmptyBody =>
      'Verified shops in this category will show up here.';

  @override
  String get trustedShopsLoadErrorTitle => 'Couldn\'t load trusted shops';

  @override
  String get trustedShopsFamousTitle => 'Famous brands';

  @override
  String get trustedShopsFamousSubtitle => 'Official stores of big-name brands';

  @override
  String get trustedShopsNewReleasesTitle => 'Hot new releases';

  @override
  String get trustedShopsNewReleasesSubtitle =>
      'Fresh launches from famous brands';

  @override
  String get trustedShopsNewReleaseTag => 'Just launched';

  @override
  String trustedShopsLaunchedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Launched $count days ago',
      one: 'Launched yesterday',
      zero: 'Launched today',
    );
    return '$_temp0';
  }

  @override
  String get trustedShopsNewShopsTitle => 'New stores';

  @override
  String get trustedShopsNewShopsSubtitle =>
      'Shops RoundStore verified recently';

  @override
  String get trustedShopsNavFamous => 'Brands';

  @override
  String get trustedShopsNavNewReleases => 'New releases';

  @override
  String get trustedShopsNavNewShops => 'New stores';

  @override
  String get trustedShopsNavShowcases => 'By brand';

  @override
  String get trustedShopsNavAll => 'All products';

  @override
  String get trustedShopsSeeAll => 'See all';

  @override
  String get shopDetailEventsTitle => 'Shop events';

  @override
  String get shopDetailEventsSubtitle => 'Promotions approved by RoundStore';

  @override
  String get shopVerificationOfficial => 'Official';

  @override
  String get shopVerificationCertified => 'Certified';

  @override
  String get shopVerificationOfficialDesc =>
      'The brand\'s own store or its authorised distributor, selling genuine goods with brand warranty.';

  @override
  String get shopVerificationCertifiedDesc =>
      'RoundStore checked this shop\'s business licence, address and trading history before certifying it.';

  @override
  String get shopVerificationSheetTitle => 'About verified shops';

  @override
  String get shopVerificationSheetSubtitle =>
      'Only shops that pass one of these checks appear in Trusted shops';

  @override
  String get shopVerificationSheetNote =>
      'RoundStore reviews verified shops regularly and removes the badge if a shop breaks the rules or gets repeated complaints.';

  @override
  String get shopCertificateTitle => 'Shop certificate';

  @override
  String get shopCertificateCode => 'Certificate no.';

  @override
  String get shopVerifiedSince => 'Verified on';

  @override
  String shopVerifiedSinceShort(String date) {
    return 'Verified $date';
  }

  @override
  String get shopFollow => 'Follow';

  @override
  String get shopMessage => 'Message the shop';

  @override
  String get shopMessageFailed => 'Couldn\'t open the chat. Please try again.';

  @override
  String get shopFollowing => 'Following';

  @override
  String shopFollowerCount(String count) {
    return '$count followers';
  }

  @override
  String shopListingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String shopRatingCount(String count) {
    return '$count reviews';
  }

  @override
  String get shopFollowersLabel => 'Followers';

  @override
  String get shopProductsLabel => 'Products';

  @override
  String shopWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0';
  }

  @override
  String shopOpenNow(String time) {
    return 'Open now · Closes at $time';
  }

  @override
  String shopOpensToday(String time) {
    return 'Closed · Opens at $time';
  }

  @override
  String shopOpensOn(String time, String day) {
    return 'Closed · Opens $day at $time';
  }

  @override
  String get shopDescriptionMore => 'Show more';

  @override
  String get shopDescriptionLess => 'Show less';

  @override
  String get shopDetailProductsTitle => 'Products for sale';

  @override
  String get shopDetailEmptyTitle => 'No products yet';

  @override
  String get shopDetailEmptyBody =>
      'Follow this shop to hear about new products first.';

  @override
  String get shopDetailEndOfList => 'You\'ve seen every product from this shop';

  @override
  String get shopDetailLoadErrorTitle => 'Couldn\'t load this shop';

  @override
  String get postingQuotaPersonalTitle => 'Posting allowance';

  @override
  String postingQuotaBannerMessage(int min, int max, int days) {
    return 'Each item group has $min to $max free submissions per period. Base display time is $days days, depending on the category.';
  }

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
  String get postingQuotaLastSlot => '1 slot left';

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
  String get postingLimitTipSold =>
      'Marking a listing as sold does not restore a submission.';

  @override
  String get postingLimitTipHide =>
      'Hiding a listing does not restore a submission. Showing it again uses no extra submission.';

  @override
  String postingLimitTipExpire(int days) {
    return 'Listings expire after $days days and are hidden; reactivating one counts as a new submission.';
  }

  @override
  String get manageMyListings => 'Manage my listings';

  @override
  String get chooseAnotherCategory => 'Other category';

  @override
  String get postingRulesTitle => 'Posting rules';

  @override
  String get postingRulesSubtitle => 'Based on item group and Business plan';

  @override
  String postingRuleLimit(int min, int max) {
    return 'Each item group has $min to $max free submissions per period, depending on the Business plan. Allowances reset monthly or quarterly in Vietnam time.';
  }

  @override
  String get postingRuleCounted =>
      'Each submission uses one allowance for the period. Rejected listings restore it; listings paid with points do not use it.';

  @override
  String postingRuleDuration(int days) {
    return 'Base display time is $days days, depending on the category, starting at approval. Scheduled listings start at their scheduled time or approval time, whichever is later.';
  }

  @override
  String get postingRuleFree =>
      'Posting is free within the group allowance; extra listings can be paid with points. Every listing is reviewed before it goes live.';

  @override
  String get postingRulePersonalUse =>
      'Both Personal and Shop Professional accounts can buy Business plans. Feeds posts do not use listing allowances.';

  @override
  String postingRuleBusiness(int limit) {
    return 'Upgrade your Business plan for more submissions in each item group.';
  }

  @override
  String homeGreetingPro(String name) {
    return 'Hello seller $name 👋';
  }

  @override
  String homeGreetingShop(String name) {
    return 'Hi shop owner $name 👋';
  }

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
  String get quickActionPoster => 'Shop poster';

  @override
  String get quickActionBoost => 'Boost';

  @override
  String get quickActionStats => 'Insights';

  @override
  String get quickActionShopManage => 'Manage shop';

  @override
  String get trustedShopsFamousEyebrow => 'Official';

  @override
  String get trustedShopsNewReleasesEyebrow => 'Just launched';

  @override
  String get trustedShopsNewShopsEyebrow => 'Newly verified';

  @override
  String get trustedShopsShowcaseEyebrow => 'By brand';

  @override
  String get trustedShopsAllProductsEyebrow => 'Explore';

  @override
  String get feedsComposePrompt =>
      'What\'s on your mind? Share an item or ask the community';

  @override
  String get postAudienceTitle => 'Who can see this post?';

  @override
  String get postAudienceEveryone => 'Everyone';

  @override
  String get postAudienceEveryoneDesc => 'Anyone on RoundStore can see it';

  @override
  String get postAudienceFollowers => 'Followers';

  @override
  String get postAudienceFollowersDesc => 'Only people who follow you';

  @override
  String get postAudienceOnlyMe => 'Only me';

  @override
  String get postAudienceOnlyMeDesc => 'Saved privately on your page';

  @override
  String get postComposerSubmit => 'Post';

  @override
  String get postComposerHint =>
      'Share an item, a buying tip or ask the community...';

  @override
  String get postComposerRemovePhoto => 'Remove photo';

  @override
  String get postComposerCover => 'Cover';

  @override
  String get postComposerListingTag => 'Your listing';

  @override
  String get postComposerRemoveAttachment => 'Remove';

  @override
  String postComposerWithOne(String name) {
    return 'With $name';
  }

  @override
  String postComposerWithMany(String name, int count) {
    return 'With $name and $count others';
  }

  @override
  String get postComposerBackground => 'Background colour';

  @override
  String get postComposerBackgroundDisabled =>
      'Background colours are for short posts without photos';

  @override
  String get postComposerNoBackground => 'No background';

  @override
  String get postComposerAttachListing => 'Attach listing';

  @override
  String get postComposerAttachListingHint =>
      'Show one of your listings in this post';

  @override
  String get postComposerTopic => 'Topic';

  @override
  String get postComposerTopicHint => 'Helps the right people find your post';

  @override
  String get postComposerTagFriends => 'Tag people';

  @override
  String get postComposerTagFriendsHint => 'People you follow';

  @override
  String postComposerTaggedCount(int count) {
    return '$count tagged';
  }

  @override
  String get postComposerEmoji => 'Emoji';

  @override
  String get postComposerPhoto => 'Photos';

  @override
  String get postComposerVideo => 'Video';

  @override
  String get postComposerLink => 'Link';

  @override
  String get postComposerLinkHint => 'Paste a web link to share';

  @override
  String get postComposerLinkInvalid => 'This link doesn\'t look right';

  @override
  String get postComposerLocation => 'Location';

  @override
  String get postComposerTakePhoto => 'Take photo';

  @override
  String get postComposerOpenGallery => 'Gallery';

  @override
  String get postComposerDone => 'Done';

  @override
  String get postComposerLoadError =>
      'Couldn\'t load post options, trying again';

  @override
  String get postComposerDiscardTitle => 'Discard this post?';

  @override
  String get postComposerDiscardMessage =>
      'What you\'ve written won\'t be saved';

  @override
  String get postComposerKeepEditing => 'Keep writing';

  @override
  String get postComposerDiscard => 'Discard post';

  @override
  String postComposerPhotoLimit(int count) {
    return 'You can add up to $count photos';
  }

  @override
  String get postComposerPhotoPermission =>
      'RoundStore needs photo access. Please allow it in Settings.';

  @override
  String get postComposerNoListings =>
      'You have no active listings to attach yet';

  @override
  String get postComposerError =>
      'Couldn\'t publish your post, please try again';

  @override
  String get postComposerPosted => 'Your post is live on the feed';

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
  String get creditUsesTitle => 'Use points to';

  @override
  String get creditUsePostMore => 'Post more';

  @override
  String get creditUseBoost => 'Boost a listing';

  @override
  String get creditUseUpgrade => 'Upgrade plan';

  @override
  String get creditRecentTitle => 'Recent activity';

  @override
  String get creditSeeAll => 'See all';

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
      '1 point = 1,000 VND. Bigger packs include bonus points.';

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
  String get creditMethodZalopay => 'ZaloPay';

  @override
  String get creditMethodZalopayDesc =>
      'ZaloPay wallet, local ATM card or international card.';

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
  String get creditPayZalopayTitle => 'Pay with ZaloPay';

  @override
  String get creditPayBankTitle => 'Bank transfer';

  @override
  String get creditOrderCode => 'Order code';

  @override
  String get creditGatewayNotConnected =>
      'ZaloPay is skipped (debug mode or no server keys). Use the buttons below to simulate the result.';

  @override
  String get creditOpenGateway => 'Open ZaloPay checkout';

  @override
  String get creditGatewayOpenFailed =>
      'Could not open ZaloPay. Install the ZaloPay app or a web browser, then tap the button to try again.';

  @override
  String get creditGatewayOpening => 'Opening ZaloPay...';

  @override
  String get creditZaloPayNotInstalled =>
      'The ZaloPay app is not installed (test mode: ZaloPay sandbox). Install it and tap Open ZaloPay, or pay on the ZaloPay web page.';

  @override
  String get creditOpenZaloPayApp => 'Open ZaloPay app';

  @override
  String get creditOpenGatewayWeb => 'Pay on the ZaloPay web page';

  @override
  String get creditWaitingGateway =>
      'Finish paying on the ZaloPay page, then come back here. Your points update automatically.';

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
  String creditQrExpires(String time) {
    return 'Code expires at $time';
  }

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
  String get creditErrorCancelUnconfirmed =>
      'Can\'t cancel yet: ZaloPay hasn\'t confirmed whether this order was paid. Try again in a few minutes. If you paid, your points will be added.';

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
    return 'Post this listing for $credits points';
  }

  @override
  String postingPayBalance(int available) {
    return 'Your wallet: $available points';
  }

  @override
  String get postingPayNote =>
      'Points are held when you submit and only spent once the listing is approved. Rejected listings get their points back.';

  @override
  String postingPayMissing(int missing) {
    return 'You need $missing more points.';
  }

  @override
  String postingPayContinue(int credits) {
    return 'Continue · $credits points';
  }

  @override
  String postingPayPublish(int credits) {
    return 'Post · $credits points';
  }

  @override
  String get postingTopUp => 'Buy points';

  @override
  String get postingFreeWaysTitle => 'Or wait for more free submissions';

  @override
  String postingQuotaTotalUsage(int used, int limit) {
    return '$used/$limit free submissions used this period';
  }

  @override
  String postingQuotaPaidHint(int credits) {
    return 'Out of submissions? Post more with points, from $credits points per listing.';
  }

  @override
  String accExpiresIn(int days) {
    return '$days days left';
  }

  @override
  String get accExpired => 'Expired';

  @override
  String get accReactivate => 'Reactivate';

  @override
  String get accReactivated => 'Listing reactivated';

  @override
  String get accExtend => 'Extend listing';

  @override
  String accExtendMessage(int days, int credits) {
    return 'Show this listing for $days more days for $credits points. Points are spent right away, no new review needed.';
  }

  @override
  String accExtendPay(int credits) {
    return 'Extend · $credits points';
  }

  @override
  String accExtendTooEarly(int days) {
    return 'You can extend once $days days or fewer are left.';
  }

  @override
  String get accExtended => 'Listing extended';

  @override
  String postingPayReactivate(int credits) {
    return 'Reactivate · $credits points';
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
    return 'Show this listing again for $credits points';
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
    return 'Costs $credits points, spent right away.';
  }

  @override
  String boostDiscountNote(int percent) {
    return 'Your plan gets $percent% off.';
  }

  @override
  String get boostUseFree => 'Boost for free';

  @override
  String boostPay(int credits) {
    return 'Boost · $credits points';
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
  String get plansFree => 'Free';

  @override
  String get plansPersonalBenefitFree =>
      'Free submissions by item group, allocated monthly or quarterly';

  @override
  String get plansPersonalBenefitPay =>
      'Post extra listings with points when the allowance is used up';

  @override
  String plansPrice(int price) {
    return '$price points / month';
  }

  @override
  String plansBenefitActive(int count) {
    return 'Submissions are allocated by item group monthly or quarterly';
  }

  @override
  String plansBenefitDaily(int count) {
    return 'Up to $count listing submissions per day';
  }

  @override
  String plansBenefitDrafts(int count) {
    return 'Keep $count drafts';
  }

  @override
  String plansBenefitBoosts(int count) {
    return 'Bump pricing follows the category group and Business plan discounts';
  }

  @override
  String plansBenefitBoostDiscount(int percent) {
    return '$percent% off Bump';
  }

  @override
  String get plansBenefitPriority =>
      'Service discounts with your Business plan';

  @override
  String get plansTaglinePersonal => 'Free submissions by item group';

  @override
  String get plansTaglineBasic => 'For regular sellers';

  @override
  String get plansTaglineShop =>
      'The highest Business plan allowances and discounts';

  @override
  String get plansPriceUnit => 'points / month';

  @override
  String get plansFreeForever => 'Free forever';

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
  String get plansLowerLocked => 'Available when your current plan ends';

  @override
  String get plansNote =>
      'Upgrading credits the unused value of your current plan and starts a new period immediately. Renewing the same plan adds time to its existing expiry date. Downgrading is unavailable while a higher plan is active.';

  @override
  String get plansCheckoutPrice => 'Plan price';

  @override
  String get plansCheckoutCredit => 'Credit for unused days';

  @override
  String get plansCheckoutTotal => 'To pay';

  @override
  String get plansCheckoutUntil => 'Active until';

  @override
  String get plansCheckoutCategory => 'Applies to';

  @override
  String get plansCheckoutCategoryHint => 'All categories and item groups.';

  @override
  String plansCredits(int count) {
    return '$count points';
  }

  @override
  String plansPay(int amount) {
    return 'Pay $amount points';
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
  String get featureSheetMessage =>
      'Your listing shows in Spotlight on the home page and at the top of its category, above other listings, for the time you choose.';

  @override
  String featureDays(int days) {
    return '$days days';
  }

  @override
  String featurePay(int credits) {
    return 'Buy · $credits points';
  }

  @override
  String get featureDone => 'Your listing is on Spotlight';

  @override
  String featureRunning(String date) {
    return 'This listing is on Spotlight until $date.';
  }

  @override
  String get featureUnavailable => 'Only visible listings can go on Spotlight.';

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
  String get displayDaysCount => 'Days on display';

  @override
  String get displayDaysExtraCount => 'Extra days';

  @override
  String displayDaysIncluded(int free) {
    return 'Includes $free free days for this category';
  }

  @override
  String displayDaysExtraPrice(int days, int credits) {
    return '$days extra days: $credits points';
  }

  @override
  String get displayDaysNoCharge => 'Free';

  @override
  String displayDaysPackSave(int days, int credits) {
    return '$days-day pack price, you save $credits points';
  }

  @override
  String displayDaysSuggest(int days, int credits) {
    return 'Get $days days for $credits points';
  }

  @override
  String displayDaysMax(int days) {
    return 'This category can be shown for up to $days days.';
  }

  @override
  String get displayDaysPayNote =>
      'Points are held when you post, charged on approval and refunded if rejected.';

  @override
  String get displayDaysDone => 'Done';

  @override
  String get displayDaysCardHint => 'Tap to change the start date or add days';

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
  String extendAddable(int days) {
    return 'You can add up to $days more days';
  }

  @override
  String extendLimitReached(int days) {
    return 'This listing is already at the $days-day maximum.';
  }

  @override
  String get extendChargeNote =>
      'Points are charged now, no new review needed.';

  @override
  String get autoExtendTitle => 'Auto-extend 30 days';

  @override
  String autoExtendBody(int credits) {
    return 'When less than a day is left, $credits points are charged if your wallet has enough.';
  }

  @override
  String get autoExtendOn => 'Auto-extend is on';

  @override
  String get autoExtendOff => 'Auto-extend is off';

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
    return 'You need $missing more points for the extra days. Top up, or post with the free days.';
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
  String get promoHistoryEmpty => 'This listing hasn\'t been promoted yet.';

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
    return '$left points left in your wallet after paying.';
  }

  @override
  String get promoPickTitle => 'Pick a listing to promote';

  @override
  String get promoPickSubtitle =>
      'Only visible listings can be boosted or put on Spotlight';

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
  String get hubAutoExtend => 'Auto-extend';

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
  String insRangeDays(int days) {
    return '$days days';
  }

  @override
  String get insViews => 'Views';

  @override
  String get insSaves => 'Saves';

  @override
  String get insChats => 'People who messaged';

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
  String get insNew => 'None in previous period';

  @override
  String get insChartTitle => 'Views per day';

  @override
  String get insChartEmpty => 'No views in this period yet.';

  @override
  String insChartDay(String date, int views, int saves) {
    return '$date: $views views · $saves saves';
  }

  @override
  String get insChartHint => 'Tap a bar to see that day';

  @override
  String get insListingsTitle => 'Listings';

  @override
  String get insActive => 'Active';

  @override
  String get insPending => 'Pending';

  @override
  String get insHidden => 'Hidden';

  @override
  String get insSold => 'Sold';

  @override
  String get insTopTitle => 'Most viewed listings';

  @override
  String insTopStats(int views, int saves) {
    return '$views views · $saves saves';
  }

  @override
  String get insTopEmpty => 'No visible listings yet.';

  @override
  String get insTipsTitle => 'Tips';

  @override
  String insTipBoost(String title) {
    return '\"$title\" is your most viewed listing. Boost it to stay on top.';
  }

  @override
  String insTipExpiring(int count) {
    return '$count listings expire within 7 days. Extend them so they stay visible.';
  }

  @override
  String get insTipNoViews =>
      'No views yet: clear photos, a specific title and a fair price help people notice your listings.';

  @override
  String insPromotions(int boosts, int features) {
    return 'This period: $boosts boosts · $features Spotlight';
  }

  @override
  String get insLoadError => 'Couldn\'t load insights';

  @override
  String get insViewsNote => 'Daily views are recorded from 11/11/2026.';

  @override
  String get spTitle => 'Shop posters';

  @override
  String get spCreate => 'New poster';

  @override
  String get spLoadError => 'Couldn\'t load posters';

  @override
  String get spNoShopTitle => 'You don\'t have a shop page yet';

  @override
  String get spNoShopBody =>
      'Posters appear on your shop page and on Trusted shops, so you need a shop page first.';

  @override
  String get spPartnerTitle => 'Posters for Shop Professional';

  @override
  String get spPartnerBody =>
      'Activate or renew Shop Professional to submit posters. Approved posters continue until their scheduled end.';

  @override
  String get spSlots => 'Posters at once';

  @override
  String get spMonthly => 'Sent this month';

  @override
  String get spUnverified =>
      'Your shop isn\'t verified yet, so approved posters show on your shop page but not on Trusted shops.';

  @override
  String spCooldown(String date) {
    return 'You can\'t send posters until $date because several were rejected.';
  }

  @override
  String spRules(int min, int max) {
    return '1200×600 image (2:1), runs $min to $max days. Reviewed within about 24 hours.';
  }

  @override
  String spMonthlyFull(int limit) {
    return 'You\'ve sent all $limit posters for this month.';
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
      'Create your first poster to promote a shop campaign.';

  @override
  String get spEmptyFilter => 'No posters here.';

  @override
  String spDates(String start, String end, int days) {
    return '$start – $end · $days days';
  }

  @override
  String get spOpensShop => 'Opens your shop page';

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
  String get spReasonBrandMisuse => 'Uses a brand or logo that isn\'t yours';

  @override
  String get spReasonProhibited => 'Prohibited content';

  @override
  String get spReasonTooMuchText => 'Too much text on the image';

  @override
  String get spReasonOther => 'Other reason';

  @override
  String get spEdit => 'Edit';

  @override
  String get spResubmit => 'Edit and resend';

  @override
  String get spStop => 'Stop';

  @override
  String get spCancel => 'Withdraw';

  @override
  String get spStopTitle => 'Stop this poster?';

  @override
  String get spStopBody =>
      'The poster stops showing right away and can\'t be restarted.';

  @override
  String get spCancelTitle => 'Withdraw this poster?';

  @override
  String get spCancelBody => 'It still counts toward this month\'s posters.';

  @override
  String get spConfirmStop => 'Stop poster';

  @override
  String get spConfirmCancel => 'Withdraw';

  @override
  String get spKeep => 'Keep';

  @override
  String get spStopped => 'Poster stopped';

  @override
  String get spNewTitle => 'New poster';

  @override
  String get spEditTitle => 'Edit poster';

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
  String get spNameHint => 'e.g. Galaxy Week up to 20% off';

  @override
  String get spNameHelper =>
      'Not drawn on the image; used by screen readers and to keep track.';

  @override
  String get spNameRequired => 'Enter a campaign name.';

  @override
  String get spOpens => 'When people tap the poster';

  @override
  String get spOpenShop => 'Open shop page';

  @override
  String get spOpenListing => 'Open a listing';

  @override
  String get spChooseListing => 'Choose listing';

  @override
  String get spNoListings => 'Your shop has no active listings.';

  @override
  String get spListingRequired => 'Choose a listing.';

  @override
  String get spStart => 'Start date';

  @override
  String get spStartNow => 'As soon as approved';

  @override
  String get spStartOn => 'Pick a date';

  @override
  String get spDuration => 'Duration';

  @override
  String spDays(int days) {
    return '$days days';
  }

  @override
  String spEndsOn(String date) {
    return 'Ends around $date';
  }

  @override
  String get spEditRunningNote =>
      'A running poster is hidden until it\'s approved again.';

  @override
  String get spSubmit => 'Send for review';

  @override
  String get spSubmitted =>
      'Poster sent. It\'s usually reviewed within 24 hours.';

  @override
  String get spErrSlotFull =>
      'That time already has the most posters you can run at once. Pick another date or stop a poster.';

  @override
  String get spErrMonthly => 'You\'ve sent all your posters for this month.';

  @override
  String get spErrCooldown => 'Sending posters is paused for your shop.';

  @override
  String get spErrPartner =>
      'An active trial or paid Shop Professional subscription is required to submit posters.';

  @override
  String get spErrShop => 'You need a shop page to run posters.';

  @override
  String get spErrListing =>
      'That listing isn\'t for sale anymore. Choose another.';

  @override
  String get spErrStartLate => 'The start date can be at most 14 days ahead.';

  @override
  String get spErrImage => 'Couldn\'t upload the image. Try another one.';

  @override
  String get spErrNotEditable => 'This poster has ended. Create a new one.';

  @override
  String get spErrGeneric => 'Something went wrong. Please try again.';

  @override
  String get spSchedule => 'Schedule';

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
  String get accAvatarSection => 'Profile photo';

  @override
  String get accAvatarHint =>
      'Shown in a circle on your profile, listings and messages. Tap Adjust to choose which part shows.';

  @override
  String get accAdjustAvatar => 'Adjust';

  @override
  String get accAvatarCropTitle => 'Adjust profile photo';

  @override
  String get accInfoSection => 'Profile details';

  @override
  String get accApplyField => 'Apply';

  @override
  String get accNotProvided => 'Not provided';

  @override
  String get accRegisteredEmailHint => 'Registration email · read only';

  @override
  String get accContactReadOnly => 'Account contact information · read only';

  @override
  String get accShopDetailsHint =>
      'Shop application and Shop Professional status';

  @override
  String get accDisplayNameHint => 'e.g. Jane Doe or your shop name';

  @override
  String get accUsernameHelper =>
      '3–30 characters: lowercase letters, numbers, dots or underscores. Can be changed once every 14 days.';

  @override
  String get accBioHint => 'A few lines about you or your shop';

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
  String get msTitle => 'Manage shop';

  @override
  String get msLoadError => 'Couldn\'t load your shop';

  @override
  String get msCreateTitle => 'Open your shop page';

  @override
  String get msCreateBody =>
      'Name your shop first, then add a logo, cover and description.';

  @override
  String get msCreateAction => 'Open shop';

  @override
  String get msCreated => 'Your shop page is open';

  @override
  String get msName => 'Shop name';

  @override
  String get msNameHint => 'e.g. Cozy Home Decor';

  @override
  String get msNameRequired => 'If you set a name, use 2 to 60 characters.';

  @override
  String get msNameLocked =>
      'Approved shops can\'t change their name. Contact RoundStore if you need to.';

  @override
  String get msTagline => 'Short tagline';

  @override
  String get msTaglineHint => 'e.g. Handmade decor, fast local delivery';

  @override
  String get msDescription => 'About the shop';

  @override
  String get msDescriptionHint =>
      'What you sell, quality promise, return policy...';

  @override
  String get msAddress => 'Display address';

  @override
  String get msAddressHint => 'e.g. District 1, Ho Chi Minh City';

  @override
  String get msInfoSection => 'Shop details';

  @override
  String get msColorSection => 'Brand colour';

  @override
  String get msColorHint =>
      'Used for the letter logo, the default cover and accents on your shop page.';

  @override
  String get msColorAuto => 'Default';

  @override
  String get msChangeCover => 'Change cover';

  @override
  String get msChangeLogo => 'Change logo';

  @override
  String get msImageNew => 'Choose a new image';

  @override
  String get msImageAdjust => 'Adjust again';

  @override
  String get msImageRemove => 'Remove image';

  @override
  String get msCoverCropTitle => 'Adjust cover';

  @override
  String get msLogoCropTitle => 'Adjust logo';

  @override
  String get msStatFollowers => 'Followers';

  @override
  String get msStatListings => 'Listings';

  @override
  String get msStatPostersRunning => 'Posters live';

  @override
  String get msStatPostersPending => 'Posters pending';

  @override
  String get msVerifiedTitle => 'Verified shop';

  @override
  String get msVerifiedBody => 'Your shop appears in Trusted shops.';

  @override
  String msCertificate(String code) {
    return 'Certificate: $code.';
  }

  @override
  String get msUnverifiedTitle => 'Not verified yet';

  @override
  String get msUnverifiedBody =>
      'Your shop isn\'t in Trusted shops yet. Send your business licence below to get verified and add a tick.';

  @override
  String get msPendingTitle => 'Shop under review';

  @override
  String get msPendingBody =>
      'RoundStore is checking your shop name, images and description. Buyers can see your shop page once it is approved.';

  @override
  String get msRejectedTitle => 'Shop not approved';

  @override
  String msRejectedBody(String reason) {
    return 'Reason: $reason. Edit your details and tap Save changes to send it for review again.';
  }

  @override
  String get msHoursSection => 'Opening hours';

  @override
  String get msHoursHint =>
      'Pick the days and hours you are open so buyers can see whether your shop is open. Clear all days to hide opening hours.';

  @override
  String msWeekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String get msHoursOpen => 'Opens';

  @override
  String get msHoursClose => 'Closes';

  @override
  String get msHoursInvalid => 'Opening time must be before closing time.';

  @override
  String get msVerifySection => 'Verify your shop';

  @override
  String get msVerifyBody =>
      'Send your business licence to get the Trusted shop badge and a certificate code. Your shop will then appear in Trusted shops.';

  @override
  String get msVerifyBusinessName => 'Registered business name';

  @override
  String get msVerifyBusinessNameHint => 'Exactly as on the licence';

  @override
  String get msVerifyBusinessNameInvalid => 'Enter 2 to 120 characters.';

  @override
  String get msVerifyTaxCode => 'Tax code';

  @override
  String get msVerifyTaxCodeHint => '10 digits, branches add -001';

  @override
  String get msVerifyTaxCodeInvalid =>
      'A tax code has 10 digits; branches add -001.';

  @override
  String get msVerifyDocs => 'Business licence photos';

  @override
  String get msVerifyDocsHint =>
      '1-3 clear photos showing all four corners. Only RoundStore can see them.';

  @override
  String get msVerifyDocsRequired => 'Add at least one photo of the licence.';

  @override
  String get msVerifyAddDoc => 'Add photo';

  @override
  String get msVerifySubmit => 'Send for verification';

  @override
  String get msVerifySent => 'Verification request sent.';

  @override
  String get msVerifyPendingTitle => 'Verification in review';

  @override
  String get msVerifyPendingBody =>
      'RoundStore is checking your business licence. This usually takes 1-2 working days.';

  @override
  String get msVerifyRejectedTitle => 'Verification not approved';

  @override
  String msVerifyRejectedBody(String reason) {
    return 'Reason: $reason. Add the missing documents and send again below.';
  }

  @override
  String get msViewPublic => 'View shop page';

  @override
  String get msPosters => 'Shop posters';

  @override
  String get msPostersBody =>
      'Promote your shop with posters on your shop page. Verified shops also show on Trusted shops.';

  @override
  String get msSave => 'Save changes';

  @override
  String get msSaved => 'Shop details saved';

  @override
  String get msErrExists => 'You already have a shop page.';

  @override
  String get msErrImage => 'That image is not valid. Try another one.';

  @override
  String get msErrNameNotAllowed =>
      'Shop names can\'t include phone numbers, web links or words like \"No. 1\", \"best\" or \"official\".';

  @override
  String get msErrGeneric => 'Couldn\'t save. Please try again.';

  @override
  String get followShopsTab => 'Shops';

  @override
  String get followShopsEmpty => 'You\'re not following any shops yet';

  @override
  String get followShopsEmptyHint =>
      'Follow trusted shops to see their new listings in one place.';

  @override
  String get followShopsBrowse => 'Explore trusted shops';

  @override
  String followShopsNewCount(int count) {
    return '$count new';
  }

  @override
  String followShopsFollowerCount(int count) {
    return '$count followers';
  }

  @override
  String get followShopsFeedTitle => 'Shops you follow';

  @override
  String get followShopsFeedCta => 'See new listings';

  @override
  String followShopsFeedNew(int count) {
    return '$count new listings in the last 7 days';
  }

  @override
  String followShopsCount(int count) {
    return 'Following $count shops';
  }

  @override
  String get followShopsStripHint => 'Tap a shop to open its page';

  @override
  String get followShopsLatest => 'Latest listings';

  @override
  String get followShopsLatestHint => 'Newly posted by the shops you follow';

  @override
  String get followShopsListingsEmpty => 'No listings yet';

  @override
  String get followShopsListingsEmptyHint =>
      'The shops you follow have no active listings.';

  @override
  String get followShopsEnd => 'You\'re all caught up';

  @override
  String get followShopsLoadError => 'Couldn\'t load the shops you follow';

  @override
  String get msFollowersTitle => 'Shop followers';

  @override
  String msFollowersTitleCount(int count) {
    return 'Followers ($count)';
  }

  @override
  String get msFollowersEmpty => 'No one follows your shop yet';

  @override
  String get msFollowersEmptyHint =>
      'Buyers who follow your shop will show up here.';

  @override
  String msFollowedSince(String date) {
    return 'Since $date';
  }

  @override
  String get followingHubTitle => 'Following';

  @override
  String get followingHubSubtitle => 'New from shops and people you follow';

  @override
  String get followingHubOnboardSubtitle => 'Pick a few shops to get started';

  @override
  String get followingHubManage => 'Manage who you follow';

  @override
  String get followingHubPeopleTitle => 'People you follow';

  @override
  String get followingHubSeeAll => 'See all';

  @override
  String get followingHubFeedTitle => 'New from shops you follow';

  @override
  String get followingHubFeedHint => 'Pick a shop to see only its listings';

  @override
  String get followingHubAll => 'All';

  @override
  String get followingHubOpenShop => 'Visit shop';

  @override
  String get followingHubSuggestHint =>
      'Shops in categories you save and follow, RoundStore partners first';

  @override
  String get followingHubOnboardTitle =>
      'Follow shops so you never miss new listings';

  @override
  String get followingHubOnboardBody =>
      'Tap Follow on the shops below and their new listings will show up here.';

  @override
  String get followingHubBenefitFeed =>
      'New listings from every shop in one place';

  @override
  String get followingHubBenefitFilter => 'Filter by shop in one tap';

  @override
  String get followingHubBenefitVerified => 'Only shops verified by RoundStore';

  @override
  String get followingHubNoSuggestions => 'No shops to suggest yet';

  @override
  String followingHubSeeFeed(int count) {
    return 'See new listings from $count shops';
  }

  @override
  String followShopsFollowerCountText(String count) {
    return '$count followers';
  }

  @override
  String get followingHubPostsTitle => 'Recent posts';

  @override
  String get followingHubPostsHint => 'New posts from people you follow';

  @override
  String get followingHubForYouTitle => 'Shops for you';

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
  String notificationsUnreadCount(int count) {
    return '$count unread';
  }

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
    return 'You received $amount Points.';
  }

  @override
  String notifTopupSuccessBonusBody(int amount, int bonus) {
    return 'You received $amount Points (+$bonus bonus Points).';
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
    return '$amount Points were refunded to your wallet.';
  }

  @override
  String get notifBonusExpiringTitle => 'Bonus Points expiring';

  @override
  String notifBonusExpiringBody(int amount, int days) {
    return '$amount bonus Points expire in $days days.';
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
    return '\"$title\" was renewed for $days more days, $amount Points deducted.';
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
    return '$amount Points were refunded to your wallet.';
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
  String get notifShopApprovedTitle => 'Shop approved';

  @override
  String notifShopApprovedBody(String name) {
    return 'Your shop \"$name\" was approved. Buyers can now see your shop page.';
  }

  @override
  String get notifShopRejectedTitle => 'Shop not approved';

  @override
  String notifShopRejectedBody(String name) {
    return 'Your shop \"$name\" was not approved. Edit your details and save to send it for review again.';
  }

  @override
  String get notifShopVerifiedTitle => 'Your shop is verified';

  @override
  String notifShopVerifiedBody(String name) {
    return '\"$name\" is verified and now appears in Trusted shops.';
  }

  @override
  String get notifShopVerificationRejectedTitle => 'Verification not approved';

  @override
  String notifShopVerificationRejectedBody(String name) {
    return 'The verification request for \"$name\" was not approved. Add the missing documents and send it again.';
  }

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
  String get notifShopFollowerTitle => 'New shop follower';

  @override
  String notifShopFollowerBody(String name, String shop) {
    return '$name started following $shop.';
  }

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
  String notifFollowedShopListingBody(String name, String title) {
    return 'Shop $name just posted \"$title\".';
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
  String get reportDescription => 'Additional details';

  @override
  String get reportDetailsHint => 'Tell RoundStore what happened (optional).';

  @override
  String get reportDescriptionRequired =>
      'Please add a description using at least 5 characters.';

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
  String get reportPrivacy =>
      'Your contact details are used to handle this report. They are not shown to the seller or saved to your profile.';

  @override
  String get reportClose => 'Close report';

  @override
  String get reportDiscardTitle => 'Discard this report?';

  @override
  String get reportDiscardBody =>
      'Your unsent entries will be lost when you close.';

  @override
  String get reportContinue => 'Keep editing';

  @override
  String get reportDiscard => 'Discard';

  @override
  String get reportReasonsLoadFailed =>
      'Could not load report reasons. Please try again.';

  @override
  String get reportReasonsEmpty =>
      'No report reasons are currently available. Please try again later.';

  @override
  String get reportRetry => 'Retry';

  @override
  String get tradeSellToBuyer => 'Sold to this buyer';

  @override
  String get tradeReceive => 'I received the item';

  @override
  String get tradeWait => 'Waiting for the buyer to confirm receipt';

  @override
  String get tradeCancel => 'Cancel request';

  @override
  String get tradeBuyerReview => 'Rate buyer';

  @override
  String get tradeSellerReview => 'Rate seller';

  @override
  String get tradeReviewed => 'Review submitted';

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
  String get tradeConfirm => 'Confirm';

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
  String get offerWithdraw => 'Withdraw';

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
    return 'Withdraw your $price offer?';
  }

  @override
  String offerStatusRejected(String price) {
    return 'The seller declined $price. You can offer another price.';
  }

  @override
  String offerStatusCancelled(String price) {
    return 'The $price offer was withdrawn.';
  }

  @override
  String offerStatusExpired(String price) {
    return 'The $price offer expired.';
  }

  @override
  String offerAgreed(String price) {
    return 'Agreed at $price';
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
      'You already have a pending offer. Withdraw it before sending a new price.';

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
  String get chooseSubcategory => 'Choose a subcategory';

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
  String get listingSellerPro => 'Basic';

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
  String get categoryPickerSeeAll => 'See all categories';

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
  String get bsIntroTitle => 'Apply for Shop Professional';

  @override
  String get bsIntroLead =>
      'Suitable if you want a shop page and Shop Professional features:';

  @override
  String get bsIntroResell =>
      'You buy items to resell them for a regular income or profit';

  @override
  String get bsIntroNew =>
      'You take pre-orders, or mostly sell brand-new or many similar items';

  @override
  String get bsIntroVolume => 'You regularly list or sell large quantities';

  @override
  String get bsIntroService => 'You provide services';

  @override
  String get bsIntroBusiness =>
      'You have a registered household business or company';

  @override
  String get bsIntroStore =>
      'You sell on several platforms or have a physical store';

  @override
  String get bsIntroAction => 'Find out how it works';

  @override
  String get bsBenefitsTitle => 'Shop Professional benefits';

  @override
  String get bsBenefitPageTitle => 'Your own shop page';

  @override
  String get bsBenefitPageBody =>
      'Cover image, logo, address, opening hours and introduction. A shop name is optional.';

  @override
  String get bsBenefitBadgeTitle => 'Partner badge';

  @override
  String get bsBenefitBadgeBody =>
      'The Partner badge appears on your profile and listings while Shop Professional is active. You can submit a business licence for verification.';

  @override
  String get bsBenefitFeedTitle => 'Post on Feeds';

  @override
  String get bsBenefitFeedBody =>
      'Post as your Shop while Professional is active. Feeds posts do not use listing allowances; Personal accounts can still view, like and comment.';

  @override
  String get bsBenefitPosterTitle => 'Spotlight and analytics';

  @override
  String get bsBenefitPosterBody =>
      'Use Spotlight and period analytics while Shop Professional is active. Promotion services are paid separately.';

  @override
  String get bsAgreeLead => 'By proceeding, you agree to the ';

  @override
  String get bsTermsLink => 'Shop Professional Agreement';

  @override
  String get bsAgreeTail => ' of RoundStore.';

  @override
  String get bsSwitchAction => 'Apply for Shop Professional';

  @override
  String get bsRegisterTitle => 'Shop Professional application';

  @override
  String get bsRegisterBody =>
      'You can leave the shop name blank. RoundStore reviews the application before making the shop page public.';

  @override
  String get bsFeeTitle => 'Free application';

  @override
  String bsFeeBody(int fee) {
    return 'Apply for free · Try Shop Professional for 1 month upon approval';
  }

  @override
  String get bsAgree =>
      'I have read and accept the RoundStore Shop Professional Agreement';

  @override
  String get bsAgreeRequired => 'You need to accept the agreement to register.';

  @override
  String bsPayAction(int fee) {
    return 'Submit free application';
  }

  @override
  String bsNotEnoughCredits(int fee) {
    return 'Your application could not be submitted. Applying is free; please try again.';
  }

  @override
  String get bsTopUp => 'Top up';

  @override
  String get bsDoneTitle => 'Shop application submitted!';

  @override
  String get bsDoneBadge => 'Awaiting approval';

  @override
  String get bsDoneFeatures => 'While waiting for approval';

  @override
  String get bsDoneReview =>
      'RoundStore is reviewing your application. Approval starts your 30-day Shop Professional trial if you have not used a trial before.';

  @override
  String get bsDonePage =>
      'Add a cover photo, logo, address and opening hours to your shop page';

  @override
  String get bsDoneSuccess => 'Free application submitted';

  @override
  String get bsVerifyAction => 'Verify your licence to get the tick';

  @override
  String get bsLater => 'Later';

  @override
  String get bsTermsTitle => 'Shop Professional Agreement';

  @override
  String bsTermsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get accSwitchToShop => 'Shop Professional';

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
  String get profPartnerTitle => 'RoundStore Partner';

  @override
  String get profPartnerBody =>
      'A shop registered with and approved by RoundStore';

  @override
  String get profVerifiedTitle => 'Verified shop';

  @override
  String get profOfficialTitle => 'Official brand';

  @override
  String get profVerifiedBody => 'RoundStore has checked the business licence';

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
  String get profMore => 'Read more';

  @override
  String get profLess => 'Show less';

  @override
  String get profNoAbout => 'No introduction yet.';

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
      'Buyers can only make an offer at your listed price';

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
  String get homeTabCertified => 'Certified';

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
  String get bsCategory => 'Shop category';

  @override
  String get bsCategoryHint =>
      'What your shop mainly sells. You can still post listings in any category.';

  @override
  String get bsCategoryRequired => 'Choose a category for your shop';

  @override
  String feedShopTag(String name) {
    return 'Shop · $name';
  }

  @override
  String get feedAdminTag => 'Admin RoundStore';

  @override
  String get profSearchListings => 'Search this seller\'s listings';

  @override
  String get profListingsSearchEmpty => 'No listings match your search';

  @override
  String get profLinkCopied => 'Shop link copied';

  @override
  String get revViewContact => 'View contact details';

  @override
  String get revBackToProfile => 'Back to profile details';

  @override
  String get revVerifiedBusiness => 'Verified business';

  @override
  String get revOrders => 'Orders';

  @override
  String get revTabContact => 'Contact';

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
  String get revShowNumber => 'Show number';

  @override
  String get revCopy => 'Copy';

  @override
  String get revCopied => 'Copied';

  @override
  String get revZalo => 'Chat on Zalo';

  @override
  String get revOpenMap => 'Open map';

  @override
  String get revOpenWebsite => 'Open website';

  @override
  String get revOpenDaily => 'Open every day';

  @override
  String revClosedOn(String days) {
    return 'Closed on $days';
  }

  @override
  String get revNoContact => 'This seller hasn\'t added contact details yet';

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
  String plansBenefitQuota(String multiplier) {
    return '×$multiplier submissions by item group';
  }

  @override
  String plansBenefitExtraListingDiscount(int percent) {
    return '$percent% off extra listings';
  }

  @override
  String plansBenefitSpotlightDiscount(int percent) {
    return '$percent% off Spotlight · requires an active Shop Professional account';
  }

  @override
  String plansBenefitDisplayDays(int percent) {
    return '$percent% extra display days';
  }

  @override
  String plansBenefitExtendDiscount(int percent) {
    return '$percent% off display extensions';
  }

  @override
  String get plansBenefitNoDiscount => 'Standard pricing';

  @override
  String get plansBenefitNoExtraDays => 'Standard display duration';

  @override
  String plansProfessionalDiscount(int percent) {
    return '$percent% Shop Professional discount';
  }

  @override
  String get plansTaglineGrowing => 'For growing sellers';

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
  String get professionalTitle => 'Shop Professional';

  @override
  String professionalTrialRemaining(int days) {
    return 'Trial · $days days left';
  }

  @override
  String professionalPaidUntil(String date) {
    return 'Paid until $date';
  }

  @override
  String get professionalExpiredPersonal =>
      'Shop Professional expired · Your account is now Personal';

  @override
  String get professionalActivate => 'Prepay';

  @override
  String get professionalRenew => 'Renew';

  @override
  String get professionalManage => 'Manage Shop Professional';

  @override
  String get professionalNameOptional => 'Shop name (optional)';

  @override
  String get professionalNameFallbackHint =>
      'Leave blank to use your display name.';

  @override
  String get professionalFreeRegistration =>
      'Apply for free · Try Shop Professional for 1 month upon approval';

  @override
  String get professionalSubmitRegistration => 'Submit free application';

  @override
  String get professionalRegistrationError =>
      'Your application could not be submitted. Please try again.';

  @override
  String get professionalPersonalAccount => 'Personal account';

  @override
  String get professionalPrepayTitle => 'Prepay for Shop Professional';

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
  String get professionalStartsAt => 'Paid period starts';

  @override
  String get professionalEndsAt => 'Paid period ends';

  @override
  String get professionalTrialPrepayHint =>
      'The paid period follows any trial or paid period, as shown in the quote below.';

  @override
  String get professionalApprovalRequired =>
      'Your shop application must be approved before prepaying for Shop Professional.';

  @override
  String get professionalOpenShop => 'Shop application';

  @override
  String get professionalLoadError => 'Could not load Shop Professional.';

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
  String get professionalPaymentDone =>
      'Shop Professional prepayment completed.';

  @override
  String professionalTrialPolicy(int days) {
    return 'Each account receives one $days-day trial when its application is approved.';
  }

  @override
  String get professionalBusinessSeparate =>
      'Business plans have their own expiry dates, separate from Shop Professional.';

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
  String get spotlightProfessionalRequired =>
      'Spotlight requires an active Shop Professional trial or subscription.';

  @override
  String get bumpSevenDays => 'Bump 7 days';

  @override
  String get spotlightStartDuration => '24 hours';

  @override
  String get feedProfessionalRequired =>
      'You can view, like and comment. Posting as a Shop requires active Shop Professional access.';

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
      'Shop Professional includes period analytics, search trends, Feed performance and a Shop assistant.';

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
  String get insAskShop => 'Ask about my Shop';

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
  String get listingVideoTitle => 'Product video';

  @override
  String get listingVideoLimits =>
      '1 video per listing · up to 60 seconds, 100 MB · MP4, MOV, WebM';

  @override
  String get listingVideoCancel => 'Cancel';

  @override
  String get listingVideoRetry => 'Retry';

  @override
  String get listingVideoProfessional =>
      'Video is only for Shop Professional accounts with an approved shop. Upgrade to add a video.';

  @override
  String get listingVideoUpgrade => 'Upgrade';

  @override
  String get listingVideoNetworkError =>
      'Couldn\'t reach the server. Check your connection and retry.';

  @override
  String get listingVideoAdd => 'Add video';

  @override
  String get listingVideoRemove => 'Remove video from listing';

  @override
  String get listingVideoPlay => 'Play video';

  @override
  String get listingVideoPause => 'Pause video';

  @override
  String get listingVideoUnavailable => 'Could not play video. Retry';

  @override
  String get listingVideoTooLarge => 'Video must be 100 MB or smaller.';

  @override
  String get listingVideoTooLong => 'Video must be no longer than 60 seconds.';

  @override
  String get listingVideoUploadError =>
      'Could not upload the video. Check the MP4, MOV or WebM file and retry.';

  @override
  String get spDisabled =>
      'Poster submissions are temporarily unavailable. Approved posters continue until their scheduled end.';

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
  String get offerResultCancelled => 'Offer withdrawn';

  @override
  String offerResultReviewUntil(String date) {
    return 'You can review each other until $date';
  }
}
