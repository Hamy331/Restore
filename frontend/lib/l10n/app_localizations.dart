import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @sellerQuickChat.
  ///
  /// In en, this message translates to:
  /// **'Quick chat'**
  String get sellerQuickChat;

  /// No description provided for @sellerDeal.
  ///
  /// In en, this message translates to:
  /// **'Negotiate price'**
  String get sellerDeal;

  /// No description provided for @sellerPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore partner'**
  String get sellerPartnerTitle;

  /// No description provided for @sellerOfferNote.
  ///
  /// In en, this message translates to:
  /// **'Would you accept this price?'**
  String get sellerOfferNote;

  /// No description provided for @sellerActivity.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get sellerActivity;

  /// No description provided for @sellerSold.
  ///
  /// In en, this message translates to:
  /// **'sold'**
  String get sellerSold;

  /// No description provided for @aiWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hi, I’m RoundStore, your AI shopping assistant. I can help you find listings, compare prices and narrow down your choices.'**
  String get aiWelcome;

  /// No description provided for @aiOpeningQuestion.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for today? Tell me your budget or preferred area and I’ll help you find it on RoundStore.'**
  String get aiOpeningQuestion;

  /// No description provided for @aiByline.
  ///
  /// In en, this message translates to:
  /// **'Powered by AI'**
  String get aiByline;

  /// No description provided for @aiComposerHint.
  ///
  /// In en, this message translates to:
  /// **'What’s on your mind?'**
  String get aiComposerHint;

  /// No description provided for @aiPhoneShortcut.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get aiPhoneShortcut;

  /// No description provided for @aiLaptopShortcut.
  ///
  /// In en, this message translates to:
  /// **'Laptops'**
  String get aiLaptopShortcut;

  /// No description provided for @aiCameraShortcut.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get aiCameraShortcut;

  /// No description provided for @listingSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get listingSavedLabel;

  /// No description provided for @listingAsk.
  ///
  /// In en, this message translates to:
  /// **'I\'d like to ask'**
  String get listingAsk;

  /// No description provided for @listingAskMore.
  ///
  /// In en, this message translates to:
  /// **'More questions'**
  String get listingAskMore;

  /// No description provided for @listingMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get listingMessageHint;

  /// No description provided for @listingSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get listingSend;

  /// No description provided for @listingAccessories.
  ///
  /// In en, this message translates to:
  /// **'Which accessories are included?'**
  String get listingAccessories;

  /// No description provided for @listingWarranty.
  ///
  /// In en, this message translates to:
  /// **'Can you share the warranty details?'**
  String get listingWarranty;

  /// No description provided for @listingRepaired.
  ///
  /// In en, this message translates to:
  /// **'Has it been repaired before?'**
  String get listingRepaired;

  /// No description provided for @listingService.
  ///
  /// In en, this message translates to:
  /// **'When was the vehicle last serviced?'**
  String get listingService;

  /// No description provided for @listingVaccines.
  ///
  /// In en, this message translates to:
  /// **'Has the pet been vaccinated?'**
  String get listingVaccines;

  /// No description provided for @listingPetPurebred.
  ///
  /// In en, this message translates to:
  /// **'Is it purebred or mixed?'**
  String get listingPetPurebred;

  /// No description provided for @listingPetPapers.
  ///
  /// In en, this message translates to:
  /// **'Does the pet come with any papers?'**
  String get listingPetPapers;

  /// No description provided for @listingPetSupplies.
  ///
  /// In en, this message translates to:
  /// **'Are any of its supplies included?'**
  String get listingPetSupplies;

  /// No description provided for @listingMeet.
  ///
  /// In en, this message translates to:
  /// **'When could we meet?'**
  String get listingMeet;

  /// No description provided for @listingExchange.
  ///
  /// In en, this message translates to:
  /// **'What would you like to trade for?'**
  String get listingExchange;

  /// No description provided for @listingNegotiate.
  ///
  /// In en, this message translates to:
  /// **'Is the price negotiable?'**
  String get listingNegotiate;

  /// No description provided for @listingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Could you send more photos?'**
  String get listingPhotos;

  /// No description provided for @feedForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedForYou;

  /// No description provided for @feedFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get feedFollowing;

  /// No description provided for @feedCompose.
  ///
  /// In en, this message translates to:
  /// **'Share a find or a story…'**
  String get feedCompose;

  /// No description provided for @feedSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search posts…'**
  String get feedSearchHint;

  /// No description provided for @feedSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching posts found.'**
  String get feedSearchEmpty;

  /// No description provided for @messagesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations…'**
  String get messagesSearchHint;

  /// No description provided for @messagesSearchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get messagesSearchByName;

  /// No description provided for @messagesSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching conversations found.'**
  String get messagesSearchEmpty;

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get messagesEmpty;

  /// No description provided for @messagesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load messages. Try again'**
  String get messagesLoadError;

  /// No description provided for @feedFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get feedFollow;

  /// No description provided for @feedUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get feedUnfollow;

  /// No description provided for @feedPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get feedPost;

  /// No description provided for @feedNewPost.
  ///
  /// In en, this message translates to:
  /// **'Create a community post'**
  String get feedNewPost;

  /// No description provided for @feedTextHint.
  ///
  /// In en, this message translates to:
  /// **'What would you like to share?'**
  String get feedTextHint;

  /// No description provided for @feedAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get feedAddPhoto;

  /// No description provided for @feedTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get feedTakePhoto;

  /// No description provided for @feedRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get feedRemovePhoto;

  /// No description provided for @feedComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get feedComments;

  /// No description provided for @feedCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get feedCommentHint;

  /// No description provided for @feedSend.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get feedSend;

  /// No description provided for @feedLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// No description provided for @feedUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get feedUnlike;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get feedEmpty;

  /// No description provided for @feedFollowingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow an author to see their posts here.'**
  String get feedFollowingEmpty;

  /// No description provided for @feedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the feed.'**
  String get feedLoadError;

  /// No description provided for @feedActionError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get feedActionError;

  /// No description provided for @feedPublishError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t publish your post. Please try again.'**
  String get feedPublishError;

  /// No description provided for @feedPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t select a photo. Please try again.'**
  String get feedPhotoError;

  /// No description provided for @feedYourName.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get feedYourName;

  /// No description provided for @feedNoComments.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment.'**
  String get feedNoComments;

  /// No description provided for @feedNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are coming soon.'**
  String get feedNotifications;

  /// No description provided for @feedNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get feedNow;

  /// No description provided for @feedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String feedMinutes(int count);

  /// No description provided for @feedHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String feedHours(int count);

  /// No description provided for @feedDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String feedDays(int count);

  /// No description provided for @feedLikes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 like} other{{count} likes}}'**
  String feedLikes(int count);

  /// No description provided for @feedCommentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String feedCommentCount(int count);

  /// No description provided for @settingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsPageTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the interface language. User posts keep their original language.'**
  String get settingsLanguageHint;

  /// No description provided for @settingsLanguageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your language preference.'**
  String get settingsLanguageError;

  /// No description provided for @feedRequired.
  ///
  /// In en, this message translates to:
  /// **'Add text, a photo or a video before posting.'**
  String get feedRequired;

  /// No description provided for @feedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get feedDelete;

  /// No description provided for @feedDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this post? This can\'t be undone.'**
  String get feedDeleteConfirm;

  /// No description provided for @feedDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get feedDeleted;

  /// No description provided for @feedReport.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get feedReport;

  /// No description provided for @feedReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this post?'**
  String get feedReportTitle;

  /// No description provided for @feedReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get feedReportSpam;

  /// No description provided for @feedReportScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud'**
  String get feedReportScam;

  /// No description provided for @feedReportOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive content'**
  String get feedReportOffensive;

  /// No description provided for @feedReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get feedReportOther;

  /// No description provided for @feedReported.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thank you!'**
  String get feedReported;

  /// No description provided for @reportUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this user?'**
  String get reportUserTitle;

  /// No description provided for @feedViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get feedViewProfile;

  /// No description provided for @feedLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more posts.'**
  String get feedLoadMoreError;

  /// No description provided for @feedDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard post?'**
  String get feedDiscardTitle;

  /// No description provided for @feedDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you\'ve written will be lost.'**
  String get feedDiscardBody;

  /// No description provided for @feedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get feedDiscard;

  /// No description provided for @feedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get feedKeepEditing;

  /// No description provided for @feedCharCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/2,000'**
  String feedCharCount(int count);

  /// No description provided for @accEditPage.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accEditPage;

  /// No description provided for @accMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu and settings'**
  String get accMenu;

  /// No description provided for @accLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile'**
  String get accLoadError;

  /// No description provided for @accLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get accLoading;

  /// No description provided for @accFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get accFollowing;

  /// No description provided for @accFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get accFollowers;

  /// No description provided for @accListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get accListings;

  /// No description provided for @accPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get accPosts;

  /// No description provided for @accAddBio.
  ///
  /// In en, this message translates to:
  /// **'＋  Add a bio'**
  String get accAddBio;

  /// No description provided for @accRating.
  ///
  /// In en, this message translates to:
  /// **'{rating} ({count} reviews)'**
  String accRating(String rating, int count);

  /// No description provided for @accNoRating.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get accNoRating;

  /// No description provided for @accTabVisible.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE ({count})'**
  String accTabVisible(int count);

  /// No description provided for @accTabPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING ({count})'**
  String accTabPending(int count);

  /// No description provided for @accTabHidden.
  ///
  /// In en, this message translates to:
  /// **'HIDDEN ({count})'**
  String accTabHidden(int count);

  /// No description provided for @accEmptyVisible.
  ///
  /// In en, this message translates to:
  /// **'You have no active listings'**
  String get accEmptyVisible;

  /// No description provided for @accEmptyPending.
  ///
  /// In en, this message translates to:
  /// **'No listings awaiting review'**
  String get accEmptyPending;

  /// No description provided for @accEmptyHidden.
  ///
  /// In en, this message translates to:
  /// **'No hidden listings'**
  String get accEmptyHidden;

  /// No description provided for @accPostListing.
  ///
  /// In en, this message translates to:
  /// **'Post a listing'**
  String get accPostListing;

  /// No description provided for @accPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted {time}'**
  String accPosted(String time);

  /// No description provided for @accViews.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String accViews(int count);

  /// No description provided for @accHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get accHide;

  /// No description provided for @accShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get accShow;

  /// No description provided for @accBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost'**
  String get accBoost;

  /// No description provided for @accLoadListingsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your listings.'**
  String get accLoadListingsError;

  /// No description provided for @accUpdateListingError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the listing.'**
  String get accUpdateListingError;

  /// No description provided for @accLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accLogout;

  /// No description provided for @accLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of RoundStore?'**
  String get accLogoutConfirm;

  /// No description provided for @accCloseMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get accCloseMenu;

  /// No description provided for @accEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accEditTitle;

  /// No description provided for @accDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get accDisplayName;

  /// No description provided for @accUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get accUsername;

  /// No description provided for @accBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get accBio;

  /// No description provided for @accSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get accSave;

  /// No description provided for @accRemoveAvatar.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get accRemoveAvatar;

  /// No description provided for @accNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name.'**
  String get accNameRequired;

  /// No description provided for @accUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters: lowercase letters, numbers, dots or underscores, with at least one letter. Dots can\'t be first, last or doubled.'**
  String get accUsernameInvalid;

  /// No description provided for @accUsernameChangeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'You can only change your username once every 14 days.'**
  String get accUsernameChangeTooSoon;

  /// No description provided for @accUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get accUsernameTaken;

  /// No description provided for @accSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your profile. Please try again.'**
  String get accSaveError;

  /// No description provided for @accAvatarUploadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo. Please try again.'**
  String get accAvatarUploadError;

  /// No description provided for @accUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found.'**
  String get accUserNotFound;

  /// No description provided for @accFollowListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one here yet'**
  String get accFollowListEmpty;

  /// No description provided for @accComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature is under development'**
  String get accComingSoon;

  /// No description provided for @accActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get accActivity;

  /// No description provided for @accProPlan.
  ///
  /// In en, this message translates to:
  /// **'Account plan'**
  String get accProPlan;

  /// No description provided for @accCoins.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Points'**
  String get accCoins;

  /// No description provided for @accSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get accSaved;

  /// No description provided for @accSavedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get accSavedSearches;

  /// No description provided for @accRecentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get accRecentlyViewed;

  /// No description provided for @accMyReviews.
  ///
  /// In en, this message translates to:
  /// **'My reviews'**
  String get accMyReviews;

  /// No description provided for @accReceivedRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get accReceivedRatings;

  /// No description provided for @accPendingReviews.
  ///
  /// In en, this message translates to:
  /// **'Pending reviews'**
  String get accPendingReviews;

  /// No description provided for @accSubmittedReviews.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get accSubmittedReviews;

  /// No description provided for @accNoPendingReviews.
  ///
  /// In en, this message translates to:
  /// **'You have no transactions waiting for a review.'**
  String get accNoPendingReviews;

  /// No description provided for @accNoSubmittedReviews.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t submitted any reviews yet.'**
  String get accNoSubmittedReviews;

  /// No description provided for @accNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'You have no completed transactions yet.'**
  String get accNoTransactions;

  /// No description provided for @tradeYouSold.
  ///
  /// In en, this message translates to:
  /// **'You sold'**
  String get tradeYouSold;

  /// No description provided for @tradeYouBought.
  ///
  /// In en, this message translates to:
  /// **'You bought'**
  String get tradeYouBought;

  /// No description provided for @accTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get accTransactions;

  /// No description provided for @accHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get accHelp;

  /// No description provided for @accPolicies.
  ///
  /// In en, this message translates to:
  /// **'RoundStore policies'**
  String get accPolicies;

  /// No description provided for @accFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get accFeedback;

  /// No description provided for @accEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get accEdit;

  /// No description provided for @accMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get accMoreOptions;

  /// No description provided for @accPagePrev.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get accPagePrev;

  /// No description provided for @accPageNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get accPageNext;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get successTitle;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error occurred'**
  String get errorTitle;

  /// No description provided for @warningTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warningTitle;

  /// No description provided for @infoTitle.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get infoTitle;

  /// No description provided for @deviceNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Device not supported'**
  String get deviceNotSupported;

  /// No description provided for @verifyOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpTitle;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @otpSentToEmail.
  ///
  /// In en, this message translates to:
  /// **'An OTP has been sent to {email}. Enter the 6 digits to continue.'**
  String otpSentToEmail(String email);

  /// No description provided for @otpValidFor.
  ///
  /// In en, this message translates to:
  /// **'You can resend the code in {time}'**
  String otpValidFor(String time);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmailTitle;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterVerificationCode;

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpButton;

  /// No description provided for @verifyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmailButton;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive code? Resend OTP'**
  String get resendOtp;

  /// No description provided for @otpExpireInfo.
  ///
  /// In en, this message translates to:
  /// **'The code is for one-time use and expires in 5 minutes.'**
  String get otpExpireInfo;

  /// No description provided for @emailVerifyInfo.
  ///
  /// In en, this message translates to:
  /// **'You can continue browsing after verifying your email.'**
  String get emailVerifyInfo;

  /// No description provided for @invalidOtpError.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP. Please check and try again.'**
  String get invalidOtpError;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get myAccount;

  /// No description provided for @savedListings.
  ///
  /// In en, this message translates to:
  /// **'Saved listings'**
  String get savedListings;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @restoreAi.
  ///
  /// In en, this message translates to:
  /// **'RoundStore AI'**
  String get restoreAi;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @emptySavedTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved listings yet'**
  String get emptySavedTitle;

  /// No description provided for @emptySavedDescription.
  ///
  /// In en, this message translates to:
  /// **'Save listings you like to find them faster later.'**
  String get emptySavedDescription;

  /// No description provided for @recentlyViewedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recently viewed listings'**
  String get recentlyViewedEmptyTitle;

  /// No description provided for @recentlyViewedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Listings you open will show up here so you can get back to them.'**
  String get recentlyViewedEmptyBody;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @listingApproved.
  ///
  /// In en, this message translates to:
  /// **'Listing approved'**
  String get listingApproved;

  /// No description provided for @sellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerTitle;

  /// No description provided for @sellerName.
  ///
  /// In en, this message translates to:
  /// **'Minh Anh'**
  String get sellerName;

  /// No description provided for @ratingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String ratingCount(int count);

  /// No description provided for @sellingListings.
  ///
  /// In en, this message translates to:
  /// **'Listings for sale'**
  String get sellingListings;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewCount(int count);

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @reportListing.
  ///
  /// In en, this message translates to:
  /// **'Report listing'**
  String get reportListing;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get reportUser;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @aiSampleCameraQuery.
  ///
  /// In en, this message translates to:
  /// **'Find a film camera under 4 million'**
  String get aiSampleCameraQuery;

  /// No description provided for @aiSampleIphoneQuery.
  ///
  /// In en, this message translates to:
  /// **'Find an old iPhone under 10 million'**
  String get aiSampleIphoneQuery;

  /// No description provided for @aiSampleStudentLaptopQuery.
  ///
  /// In en, this message translates to:
  /// **'Find a laptop for students'**
  String get aiSampleStudentLaptopQuery;

  /// No description provided for @aiRecentChats.
  ///
  /// In en, this message translates to:
  /// **'Recent conversations'**
  String get aiRecentChats;

  /// No description provided for @aiNoRecentChats.
  ///
  /// In en, this message translates to:
  /// **'No saved conversations yet'**
  String get aiNoRecentChats;

  /// No description provided for @aiRelatedListings.
  ///
  /// In en, this message translates to:
  /// **'Similar items you may also like'**
  String get aiRelatedListings;

  /// No description provided for @aiStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get aiStartOver;

  /// No description provided for @listing.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get listing;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @posted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get posted;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get loadErrorBody;

  /// No description provided for @createListing.
  ///
  /// In en, this message translates to:
  /// **'Create listing'**
  String get createListing;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @negotiable.
  ///
  /// In en, this message translates to:
  /// **'Negotiable'**
  String get negotiable;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @directArrangementNote.
  ///
  /// In en, this message translates to:
  /// **'Buyers and sellers arrange delivery and payment themselves.'**
  String get directArrangementNote;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @publishListing.
  ///
  /// In en, this message translates to:
  /// **'Publish listing'**
  String get publishListing;

  /// No description provided for @boost24Hours.
  ///
  /// In en, this message translates to:
  /// **'Boost for 24 hours'**
  String get boost24Hours;

  /// No description provided for @boost3Days.
  ///
  /// In en, this message translates to:
  /// **'Boost for 3 days'**
  String get boost3Days;

  /// No description provided for @boost7Days.
  ///
  /// In en, this message translates to:
  /// **'Boost for 7 days'**
  String get boost7Days;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @vnpay.
  ///
  /// In en, this message translates to:
  /// **'VNPay'**
  String get vnpay;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @boostUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Only active, approved listings can be boosted.'**
  String get boostUnavailableDescription;

  /// No description provided for @feedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Feeds'**
  String get feedsTitle;

  /// No description provided for @soldStatus.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldStatus;

  /// No description provided for @markAsSold.
  ///
  /// In en, this message translates to:
  /// **'Mark as sold'**
  String get markAsSold;

  /// No description provided for @soldStatusNote.
  ///
  /// In en, this message translates to:
  /// **'Sold listings no longer appear in search results.'**
  String get soldStatusNote;

  /// No description provided for @markSoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark listing as sold?'**
  String get markSoldTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesPickConversation.
  ///
  /// In en, this message translates to:
  /// **'Pick a conversation'**
  String get messagesPickConversation;

  /// No description provided for @galleryPosition.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String galleryPosition(int current, int total);

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Product description'**
  String get productDescription;

  /// No description provided for @similarListings.
  ///
  /// In en, this message translates to:
  /// **'Similar listings'**
  String get similarListings;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more ›'**
  String get seeMore;

  /// No description provided for @makeOffer.
  ///
  /// In en, this message translates to:
  /// **'Make offer'**
  String get makeOffer;

  /// No description provided for @chooseCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get chooseCategoryTitle;

  /// No description provided for @coverImageHint.
  ///
  /// In en, this message translates to:
  /// **'First photo is cover · Tap a photo to set as cover'**
  String get coverImageHint;

  /// No description provided for @conditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionLabel;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSaved;

  /// No description provided for @listingPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos (up to {max} photos)'**
  String listingPhotosLabel(int max);

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String photoCount(int count, int max);

  /// No description provided for @coverPhotoBadge.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhotoBadge;

  /// No description provided for @photosRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please add at least 1 photo'**
  String get photosRequiredError;

  /// No description provided for @listingTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Listing title'**
  String get listingTitleLabel;

  /// No description provided for @listingTitleMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Title must be at least {min} characters'**
  String listingTitleMinLengthError(int min);

  /// No description provided for @priceRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a sale price'**
  String get priceRequiredError;

  /// No description provided for @detailedInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed information'**
  String get detailedInfoTitle;

  /// No description provided for @fieldRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in this field'**
  String get fieldRequiredError;

  /// No description provided for @fieldSelectRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please select an option'**
  String get fieldSelectRequiredError;

  /// No description provided for @missingRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields'**
  String get missingRequiredFields;

  /// No description provided for @listingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your listing has been submitted and is waiting for review'**
  String get listingSubmitted;

  /// No description provided for @previewNotice.
  ///
  /// In en, this message translates to:
  /// **'This is how buyers will see your listing'**
  String get previewNotice;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noPhotosYet;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} photos'**
  String photoLimitReached(int max);

  /// No description provided for @photoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your photos. Please check the app\'s photo and camera permissions.'**
  String get photoPickFailed;

  /// No description provided for @draftSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the draft, please try again'**
  String get draftSaveFailed;

  /// No description provided for @publishFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t publish the listing, please try again'**
  String get publishFailed;

  /// No description provided for @tradeExchangeAccepted.
  ///
  /// In en, this message translates to:
  /// **'Open to exchange'**
  String get tradeExchangeAccepted;

  /// No description provided for @exchangeWishLabel.
  ///
  /// In en, this message translates to:
  /// **'Want to exchange for'**
  String get exchangeWishLabel;

  /// No description provided for @selectAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an area'**
  String get selectAddressHint;

  /// No description provided for @stepProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current}/{total}'**
  String stepProgressLabel(int current, int total);

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'Brand new'**
  String get conditionNew;

  /// No description provided for @conditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Like new'**
  String get conditionLikeNew;

  /// No description provided for @conditionUsedGood.
  ///
  /// In en, this message translates to:
  /// **'Lightly used'**
  String get conditionUsedGood;

  /// No description provided for @conditionUsedFair.
  ///
  /// In en, this message translates to:
  /// **'Well used'**
  String get conditionUsedFair;

  /// No description provided for @conditionForParts.
  ///
  /// In en, this message translates to:
  /// **'Heavily used'**
  String get conditionForParts;

  /// No description provided for @conditionNewDesc.
  ///
  /// In en, this message translates to:
  /// **'Never used. May come with original packaging or tag.'**
  String get conditionNewDesc;

  /// No description provided for @conditionLikeNewDesc.
  ///
  /// In en, this message translates to:
  /// **'Used once or twice. As good as new.'**
  String get conditionLikeNewDesc;

  /// No description provided for @conditionUsedGoodDesc.
  ///
  /// In en, this message translates to:
  /// **'Used with care. Flaws, if any, are barely noticeable.'**
  String get conditionUsedGoodDesc;

  /// No description provided for @conditionUsedFairDesc.
  ///
  /// In en, this message translates to:
  /// **'Has minor flaws or defects.'**
  String get conditionUsedFairDesc;

  /// No description provided for @conditionForPartsDesc.
  ///
  /// In en, this message translates to:
  /// **'Has obvious signs of use or defects.'**
  String get conditionForPartsDesc;

  /// No description provided for @selectOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectOptionHint;

  /// No description provided for @numberRangeError.
  ///
  /// In en, this message translates to:
  /// **'Value must be between {min} and {max}'**
  String numberRangeError(String min, String max);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loadCategoriesFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load categories'**
  String get loadCategoriesFailedTitle;

  /// No description provided for @addressNearbyHint.
  ///
  /// In en, this message translates to:
  /// **'Helps nearby buyers find your listing'**
  String get addressNearbyHint;

  /// No description provided for @privateStreetAddress.
  ///
  /// In en, this message translates to:
  /// **'{street} (private)'**
  String privateStreetAddress(String street);

  /// No description provided for @addressSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Item location'**
  String get addressSheetTitle;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @useCurrentLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Fill in province and ward automatically'**
  String get useCurrentLocationHint;

  /// No description provided for @locatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Getting your location...'**
  String get locatingLabel;

  /// No description provided for @locationDetected.
  ///
  /// In en, this message translates to:
  /// **'Location detected'**
  String get locationDetected;

  /// No description provided for @orChooseManually.
  ///
  /// In en, this message translates to:
  /// **'or choose manually'**
  String get orChooseManually;

  /// No description provided for @provinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Province/City'**
  String get provinceLabel;

  /// No description provided for @selectProvinceHint.
  ///
  /// In en, this message translates to:
  /// **'Select province/city'**
  String get selectProvinceHint;

  /// No description provided for @wardLabel.
  ///
  /// In en, this message translates to:
  /// **'Ward/Commune'**
  String get wardLabel;

  /// No description provided for @selectWardHint.
  ///
  /// In en, this message translates to:
  /// **'Select ward/commune'**
  String get selectWardHint;

  /// No description provided for @selectProvinceFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a province first'**
  String get selectProvinceFirst;

  /// No description provided for @streetAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'House number, street'**
  String get streetAddressLabel;

  /// No description provided for @streetAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12 Nguyen Hue'**
  String get streetAddressHint;

  /// No description provided for @streetAddressHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional, never shown publicly'**
  String get streetAddressHelper;

  /// No description provided for @streetSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested addresses'**
  String get streetSuggestionsTitle;

  /// No description provided for @addressPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Buyers only see the ward and province. Your location is used to show listings near you.'**
  String get addressPrivacyNote;

  /// No description provided for @confirmAddress.
  ///
  /// In en, this message translates to:
  /// **'Confirm address'**
  String get confirmAddress;

  /// No description provided for @loadingLocations.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingLocations;

  /// No description provided for @loadLocationsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list, tap to retry'**
  String get loadLocationsFailed;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to continue'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location access is blocked, enable it in Settings'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location, please choose manually'**
  String get locationUnavailable;

  /// No description provided for @locationOutOfCoverage.
  ///
  /// In en, this message translates to:
  /// **'Your location didn’t match any ward. Please choose it manually below.'**
  String get locationOutOfCoverage;

  /// No description provided for @searchOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchOptionHint;

  /// No description provided for @noMatchingOptions.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get noMatchingOptions;

  /// No description provided for @locationOutsideVietnamTitle.
  ///
  /// In en, this message translates to:
  /// **'Looks like you’re outside Vietnam'**
  String get locationOutsideVietnamTitle;

  /// No description provided for @locationOutsideVietnamBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore only supports addresses in Vietnam for now. Please pick your province and ward below.'**
  String get locationOutsideVietnamBody;

  /// No description provided for @locationOutOfCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'We don’t recognise this area yet'**
  String get locationOutOfCoverageTitle;

  /// No description provided for @aiBubbleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chat with RoundStore AI'**
  String get aiBubbleTooltip;

  /// No description provided for @unreadMessagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread messages'**
  String unreadMessagesCount(int count);

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search pre-loved and swap items...'**
  String get homeSearchHint;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProductsHint;

  /// No description provided for @homeChangeArea.
  ///
  /// In en, this message translates to:
  /// **'Change area'**
  String get homeChangeArea;

  /// No description provided for @homeAreaLocating.
  ///
  /// In en, this message translates to:
  /// **'Locating...'**
  String get homeAreaLocating;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeExchangeOnly.
  ///
  /// In en, this message translates to:
  /// **'Swap only'**
  String get homeExchangeOnly;

  /// No description provided for @homeSaveListing.
  ///
  /// In en, this message translates to:
  /// **'Save listing'**
  String get homeSaveListing;

  /// No description provided for @homeUnsaveListing.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get homeUnsaveListing;

  /// No description provided for @homeLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the home page'**
  String get homeLoadErrorTitle;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeDaysAgo(int count);

  /// Thông báo 1-7 ngày trước: thứ trong tuần (1 = Thứ 2 ... 7 = Chủ nhật) và ngày
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{Mon} 2{Tue} 3{Wed} 4{Thu} 5{Fri} 6{Sat} other{Sun}}, {date}'**
  String timeWeekdayDate(String day, String date);

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature is coming soon'**
  String get featureComingSoon;

  /// No description provided for @homeLatestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listings here yet'**
  String get homeLatestEmpty;

  /// No description provided for @homeEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get homeEndOfList;

  /// No description provided for @homeQuickNearby.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get homeQuickNearby;

  /// No description provided for @homeQuickNearbyDesc.
  ///
  /// In en, this message translates to:
  /// **'Within 5 km'**
  String get homeQuickNearbyDesc;

  /// No description provided for @homeQuickWanted.
  ///
  /// In en, this message translates to:
  /// **'Wanted alerts'**
  String get homeQuickWanted;

  /// No description provided for @homeQuickWantedDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified when listed'**
  String get homeQuickWantedDesc;

  /// No description provided for @homeQuickFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get homeQuickFollowing;

  /// No description provided for @homeQuickFollowingDesc.
  ///
  /// In en, this message translates to:
  /// **'Partners and people you follow'**
  String get homeQuickFollowingDesc;

  /// No description provided for @homeBannerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Promotion banner'**
  String get homeBannerTooltip;

  /// No description provided for @productLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this listing'**
  String get productLoadErrorTitle;

  /// No description provided for @productLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The listing may have been removed, or your connection is unstable. Please try again.'**
  String get productLoadErrorBody;

  /// No description provided for @productViewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String productViewCount(int count);

  /// No description provided for @productUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'This item can no longer be bought.'**
  String get productUnavailableHint;

  /// No description provided for @listingStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get listingStatusDraft;

  /// No description provided for @listingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get listingStatusPending;

  /// No description provided for @listingStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get listingStatusAvailable;

  /// No description provided for @listingStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get listingStatusReserved;

  /// No description provided for @listingStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get listingStatusSold;

  /// No description provided for @listingStatusExchanged.
  ///
  /// In en, this message translates to:
  /// **'Exchanged'**
  String get listingStatusExchanged;

  /// No description provided for @listingStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get listingStatusExpired;

  /// No description provided for @listingStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get listingStatusRejected;

  /// No description provided for @listingStatusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get listingStatusHidden;

  /// No description provided for @productSellerNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get productSellerNoReviews;

  /// No description provided for @productSellerJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String productSellerJoined(String date);

  /// No description provided for @productSellerListings.
  ///
  /// In en, this message translates to:
  /// **'{count} listings'**
  String productSellerListings(int count);

  /// No description provided for @productSellerProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get productSellerProfile;

  /// No description provided for @productReadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get productReadMore;

  /// No description provided for @productReadLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get productReadLess;

  /// No description provided for @productSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop safely'**
  String get productSafetyTitle;

  /// No description provided for @productSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Meet in a public place, check the item before paying and never send a deposit to someone you don\'t know.'**
  String get productSafetyBody;

  /// No description provided for @productReport.
  ///
  /// In en, this message translates to:
  /// **'Report listing'**
  String get productReport;

  /// No description provided for @productChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get productChat;

  /// No description provided for @productMakeOffer.
  ///
  /// In en, this message translates to:
  /// **'Make offer'**
  String get productMakeOffer;

  /// No description provided for @productEditListing.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get productEditListing;

  /// No description provided for @productBoost.
  ///
  /// In en, this message translates to:
  /// **'Sell faster'**
  String get productBoost;

  /// No description provided for @productOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Make an offer'**
  String get productOfferTitle;

  /// No description provided for @productOfferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listed at {price}'**
  String productOfferSubtitle(String price);

  /// No description provided for @productOfferAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Your offer'**
  String get productOfferAmountLabel;

  /// No description provided for @productOfferAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get productOfferAmountHint;

  /// No description provided for @productOfferTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Your offer cannot be higher than the asking price'**
  String get productOfferTooHigh;

  /// No description provided for @productLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing just updated'**
  String get productLiveTitle;

  /// No description provided for @productLiveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This item is now {status} and can no longer be ordered.'**
  String productLiveUnavailable(String status);

  /// No description provided for @productLiveAvailable.
  ///
  /// In en, this message translates to:
  /// **'This item is available again.'**
  String get productLiveAvailable;

  /// No description provided for @productLivePrice.
  ///
  /// In en, this message translates to:
  /// **'The seller changed the price from {previous} to {current}.'**
  String productLivePrice(String previous, String current);

  /// No description provided for @productLivePriceGeneric.
  ///
  /// In en, this message translates to:
  /// **'The seller updated the price, please review before sending.'**
  String get productLivePriceGeneric;

  /// No description provided for @productLiveInfo.
  ///
  /// In en, this message translates to:
  /// **'The seller just edited this listing.'**
  String get productLiveInfo;

  /// No description provided for @productActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Please try again.'**
  String get productActionFailed;

  /// No description provided for @galleryOpenFullscreen.
  ///
  /// In en, this message translates to:
  /// **'View photos full screen'**
  String get galleryOpenFullscreen;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get nearbyTitle;

  /// No description provided for @nearbySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-loved finds around you, meet up and grab them'**
  String get nearbySubtitle;

  /// No description provided for @nearbyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get nearbyCurrentLocation;

  /// No description provided for @nearbyLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location...'**
  String get nearbyLocating;

  /// No description provided for @nearbyChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get nearbyChangeLocation;

  /// No description provided for @nearbyRelocate.
  ///
  /// In en, this message translates to:
  /// **'Update location'**
  String get nearbyRelocate;

  /// No description provided for @nearbyRadiusChip.
  ///
  /// In en, this message translates to:
  /// **'Within {distance}'**
  String nearbyRadiusChip(String distance);

  /// No description provided for @nearbyRadiusTitle.
  ///
  /// In en, this message translates to:
  /// **'Search radius'**
  String get nearbyRadiusTitle;

  /// No description provided for @nearbyRadiusOption.
  ///
  /// In en, this message translates to:
  /// **'Within {distance}'**
  String nearbyRadiusOption(String distance);

  /// No description provided for @listingDealBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get listingDealBuy;

  /// No description provided for @listingDealExchange.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get listingDealExchange;

  /// No description provided for @listingSortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get listingSortNearest;

  /// No description provided for @listingSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get listingSortNewest;

  /// No description provided for @listingSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get listingSortPriceLow;

  /// No description provided for @listingSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get listingSortPriceHigh;

  /// No description provided for @nearbyFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Showing listings around your default area'**
  String get nearbyFallbackTitle;

  /// No description provided for @nearbyUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get nearbyUseMyLocation;

  /// No description provided for @nearbyOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get nearbyOpenSettings;

  /// No description provided for @nearbyNoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should we look?'**
  String get nearbyNoLocationTitle;

  /// No description provided for @nearbyNoLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on location or choose an area to see listings near you.'**
  String get nearbyNoLocationBody;

  /// No description provided for @nearbyChooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose an area'**
  String get nearbyChooseArea;

  /// No description provided for @nearbyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing nearby yet'**
  String get nearbyEmptyTitle;

  /// No description provided for @nearbyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try a wider radius or fewer filters.'**
  String get nearbyEmptyBody;

  /// No description provided for @nearbyExpandRadius.
  ///
  /// In en, this message translates to:
  /// **'Expand to {distance}'**
  String nearbyExpandRadius(String distance);

  /// No description provided for @nearbyLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load nearby listings'**
  String get nearbyLoadErrorTitle;

  /// No description provided for @nearbyEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen everything nearby'**
  String get nearbyEndOfList;

  /// No description provided for @distanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String distanceMeters(int meters);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @listingSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Most relevant'**
  String get listingSortRelevance;

  /// No description provided for @searchNearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get searchNearMe;

  /// No description provided for @searchNearMeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse pre-loved items around you'**
  String get searchNearMeSubtitle;

  /// No description provided for @searchTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick search ideas'**
  String get searchTipsTitle;

  /// No description provided for @searchHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchHistoryTitle;

  /// No description provided for @searchClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearHistory;

  /// No description provided for @searchRemoveHistory.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get searchRemoveHistory;

  /// No description provided for @searchFillQuery.
  ///
  /// In en, this message translates to:
  /// **'Use in search box'**
  String get searchFillQuery;

  /// No description provided for @searchClearInput.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClearInput;

  /// No description provided for @searchForQuery.
  ///
  /// In en, this message translates to:
  /// **'Search “{query}”'**
  String searchForQuery(String query);

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchEmptyTitle(String query);

  /// No description provided for @searchEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter or different keyword, or remove some filters.'**
  String get searchEmptyBody;

  /// No description provided for @searchTryAnother.
  ///
  /// In en, this message translates to:
  /// **'Change keyword'**
  String get searchTryAnother;

  /// No description provided for @searchLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load results'**
  String get searchLoadErrorTitle;

  /// No description provided for @searchEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen all results'**
  String get searchEndOfList;

  /// No description provided for @searchUserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'@{username} · {listings} listings'**
  String searchUserSubtitle(String username, int listings);

  /// No description provided for @listingFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get listingFilterTitle;

  /// No description provided for @listingFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get listingFilterCategory;

  /// No description provided for @listingFilterAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listingFilterAllCategories;

  /// No description provided for @listingFilterCategoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load categories'**
  String get listingFilterCategoryError;

  /// No description provided for @listingFilterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get listingFilterPrice;

  /// No description provided for @listingFilterPriceMin.
  ///
  /// In en, this message translates to:
  /// **'Min price'**
  String get listingFilterPriceMin;

  /// No description provided for @listingFilterPriceMax.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get listingFilterPriceMax;

  /// No description provided for @listingFilterPriceAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get listingFilterPriceAny;

  /// No description provided for @listingFilterPriceHelper.
  ///
  /// In en, this message translates to:
  /// **'Exchange-only listings (no price) are hidden when filtering by price.'**
  String get listingFilterPriceHelper;

  /// No description provided for @listingFilterPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Min price is higher than max price.'**
  String get listingFilterPriceInvalid;

  /// No description provided for @listingFilterRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get listingFilterRangeFrom;

  /// No description provided for @listingFilterRangeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get listingFilterRangeTo;

  /// No description provided for @listingFilterRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'\"From\" is higher than \"To\".'**
  String get listingFilterRangeInvalid;

  /// No description provided for @listingFilterPriceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {price}'**
  String listingFilterPriceUnder(String price);

  /// No description provided for @listingFilterPriceOver.
  ///
  /// In en, this message translates to:
  /// **'Over {price}'**
  String listingFilterPriceOver(String price);

  /// No description provided for @listingFilterPriceBetween.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}'**
  String listingFilterPriceBetween(String min, String max);

  /// No description provided for @listingFilterCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get listingFilterCondition;

  /// No description provided for @listingFilterDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get listingFilterDistance;

  /// No description provided for @listingFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get listingFilterReset;

  /// No description provided for @listingFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get listingFilterApply;

  /// No description provided for @listingFilterApplyCount.
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String listingFilterApplyCount(int count);

  /// No description provided for @priceThousands.
  ///
  /// In en, this message translates to:
  /// **'{value}K'**
  String priceThousands(String value);

  /// No description provided for @priceMillions.
  ///
  /// In en, this message translates to:
  /// **'{value}M'**
  String priceMillions(String value);

  /// No description provided for @categoryDetailEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No listings in this category yet'**
  String get categoryDetailEmptyTitle;

  /// No description provided for @categoryDetailEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Be the first to post something in this category.'**
  String get categoryDetailEmptyBody;

  /// No description provided for @categoryDetailPostListing.
  ///
  /// In en, this message translates to:
  /// **'Post a listing'**
  String get categoryDetailPostListing;

  /// No description provided for @categoryDetailFilteredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No listings match your filters'**
  String get categoryDetailFilteredEmptyTitle;

  /// No description provided for @categoryDetailFilteredEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try removing some filters to see more listings.'**
  String get categoryDetailFilteredEmptyBody;

  /// No description provided for @categoryDetailLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this category'**
  String get categoryDetailLoadErrorTitle;

  /// No description provided for @categoryDetailEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every listing in this category'**
  String get categoryDetailEndOfList;

  /// No description provided for @wantedAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Wanted alerts'**
  String get wantedAlertTitle;

  /// No description provided for @wantedAlertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reserve what you need, get notified when it is posted'**
  String get wantedAlertSubtitle;

  /// No description provided for @wantedAlertActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active alert} other{{count} active alerts}}'**
  String wantedAlertActiveCount(int count);

  /// No description provided for @wantedAlertCreate.
  ///
  /// In en, this message translates to:
  /// **'Create alert'**
  String get wantedAlertCreate;

  /// No description provided for @wantedAlertNew.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get wantedAlertNew;

  /// No description provided for @wantedAlertEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get wantedAlertEmptyTitle;

  /// No description provided for @wantedAlertEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you are looking for and RoundStore will notify you as soon as something similar is posted.'**
  String get wantedAlertEmptyBody;

  /// No description provided for @wantedAlertLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your alerts'**
  String get wantedAlertLoadErrorTitle;

  /// No description provided for @wantedAlertNewMatches.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String wantedAlertNewMatches(int count);

  /// No description provided for @wantedAlertMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String wantedAlertMatchCount(int count);

  /// No description provided for @wantedAlertNoMatchYet.
  ///
  /// In en, this message translates to:
  /// **'No matches yet'**
  String get wantedAlertNoMatchYet;

  /// No description provided for @wantedAlertLastMatched.
  ///
  /// In en, this message translates to:
  /// **'Last match {time}'**
  String wantedAlertLastMatched(String time);

  /// No description provided for @wantedAlertCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created {time}'**
  String wantedAlertCreatedAt(String time);

  /// No description provided for @wantedAlertWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get wantedAlertWatching;

  /// No description provided for @wantedAlertAnyCategory.
  ///
  /// In en, this message translates to:
  /// **'Any category'**
  String get wantedAlertAnyCategory;

  /// No description provided for @wantedAlertNationwide.
  ///
  /// In en, this message translates to:
  /// **'Nationwide'**
  String get wantedAlertNationwide;

  /// No description provided for @wantedAlertAnyPrice.
  ///
  /// In en, this message translates to:
  /// **'Any price'**
  String get wantedAlertAnyPrice;

  /// No description provided for @wantedAlertAnyCondition.
  ///
  /// In en, this message translates to:
  /// **'Any condition'**
  String get wantedAlertAnyCondition;

  /// No description provided for @wantedAlertAnyDeal.
  ///
  /// In en, this message translates to:
  /// **'Buy or exchange'**
  String get wantedAlertAnyDeal;

  /// No description provided for @wantedAlertPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String wantedAlertPriceFrom(String price);

  /// No description provided for @wantedAlertPriceUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {price}'**
  String wantedAlertPriceUpTo(String price);

  /// No description provided for @wantedAlertPriceRange.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}'**
  String wantedAlertPriceRange(String min, String max);

  /// No description provided for @wantedAlertDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete alert'**
  String get wantedAlertDelete;

  /// No description provided for @wantedAlertDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this alert?'**
  String get wantedAlertDeleteTitle;

  /// No description provided for @wantedAlertDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore will stop notifying you about “{keywords}”. You can create it again anytime.'**
  String wantedAlertDeleteBody(String keywords);

  /// No description provided for @wantedAlertKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get wantedAlertKeep;

  /// No description provided for @wantedAlertDeleted.
  ///
  /// In en, this message translates to:
  /// **'Alert deleted. You won\'t get new matches for it anymore.'**
  String get wantedAlertDeleted;

  /// No description provided for @wantedAlertDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the alert. Please try again.'**
  String get wantedAlertDeleteError;

  /// No description provided for @wantedAlertSearchHint.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get wantedAlertSearchHint;

  /// No description provided for @wantedAlertIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Search first, get alerted later'**
  String get wantedAlertIntroTitle;

  /// No description provided for @wantedAlertIntroStep1.
  ///
  /// In en, this message translates to:
  /// **'Type what you need and RoundStore shows similar listings right away.'**
  String get wantedAlertIntroStep1;

  /// No description provided for @wantedAlertIntroStep2.
  ///
  /// In en, this message translates to:
  /// **'Found a good one? Open it now, no need to wait.'**
  String get wantedAlertIntroStep2;

  /// No description provided for @wantedAlertIntroStep3.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet? Create an alert and get a link as soon as a similar listing appears.'**
  String get wantedAlertIntroStep3;

  /// No description provided for @wantedAlertSkipToCompose.
  ///
  /// In en, this message translates to:
  /// **'Skip, write the alert'**
  String get wantedAlertSkipToCompose;

  /// No description provided for @wantedAlertSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 similar listing available} other{{count} similar listings available}}'**
  String wantedAlertSuggestionsTitle(int count);

  /// No description provided for @wantedAlertSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'None of these? Create an alert to hear about new ones.'**
  String get wantedAlertSuggestionsHint;

  /// No description provided for @wantedAlertSuggestionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing similar yet'**
  String get wantedAlertSuggestionsEmptyTitle;

  /// No description provided for @wantedAlertSuggestionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create an alert and RoundStore will tell you as soon as someone posts it.'**
  String get wantedAlertSuggestionsEmptyBody;

  /// No description provided for @wantedAlertSuggestionsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load suggestions'**
  String get wantedAlertSuggestionsErrorTitle;

  /// No description provided for @wantedAlertSuggestionsErrorBody.
  ///
  /// In en, this message translates to:
  /// **'You can still create the alert now.'**
  String get wantedAlertSuggestionsErrorBody;

  /// No description provided for @wantedAlertMatchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String wantedAlertMatchPercent(int percent);

  /// No description provided for @wantedAlertNotRightCta.
  ///
  /// In en, this message translates to:
  /// **'Not it? Create an alert'**
  String get wantedAlertNotRightCta;

  /// No description provided for @wantedAlertComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your alert'**
  String get wantedAlertComposeTitle;

  /// No description provided for @wantedAlertComposeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When a similar listing is posted, RoundStore sends you a link to it.'**
  String get wantedAlertComposeSubtitle;

  /// No description provided for @wantedAlertKeywordsLabel.
  ///
  /// In en, this message translates to:
  /// **'What you want'**
  String get wantedAlertKeywordsLabel;

  /// No description provided for @wantedAlertKeywordsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Canon AE-1 film camera'**
  String get wantedAlertKeywordsHint;

  /// No description provided for @wantedAlertKeywordsHelper.
  ///
  /// In en, this message translates to:
  /// **'Name, brand or model. It doesn\'t have to be exact, similar listings count too.'**
  String get wantedAlertKeywordsHelper;

  /// No description provided for @wantedAlertKeywordsError.
  ///
  /// In en, this message translates to:
  /// **'Enter at least {min} characters'**
  String wantedAlertKeywordsError(int min);

  /// No description provided for @wantedAlertCriteriaTitle.
  ///
  /// In en, this message translates to:
  /// **'Criteria (optional)'**
  String get wantedAlertCriteriaTitle;

  /// No description provided for @wantedAlertCriteriaCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get wantedAlertCriteriaCategory;

  /// No description provided for @wantedAlertCriteriaPrice.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get wantedAlertCriteriaPrice;

  /// No description provided for @wantedAlertCriteriaCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get wantedAlertCriteriaCondition;

  /// No description provided for @wantedAlertCriteriaDeal.
  ///
  /// In en, this message translates to:
  /// **'Deal type'**
  String get wantedAlertCriteriaDeal;

  /// No description provided for @wantedAlertCriteriaArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get wantedAlertCriteriaArea;

  /// No description provided for @wantedAlertEditCriteria.
  ///
  /// In en, this message translates to:
  /// **'Edit criteria'**
  String get wantedAlertEditCriteria;

  /// No description provided for @wantedAlertLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'How close'**
  String get wantedAlertLevelTitle;

  /// No description provided for @wantedAlertLevelBroad.
  ///
  /// In en, this message translates to:
  /// **'Broad'**
  String get wantedAlertLevelBroad;

  /// No description provided for @wantedAlertLevelBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get wantedAlertLevelBalanced;

  /// No description provided for @wantedAlertLevelStrict.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get wantedAlertLevelStrict;

  /// No description provided for @wantedAlertLevelBroadDesc.
  ///
  /// In en, this message translates to:
  /// **'Includes loosely similar listings, so you get more alerts.'**
  String get wantedAlertLevelBroadDesc;

  /// No description provided for @wantedAlertLevelBalancedDesc.
  ///
  /// In en, this message translates to:
  /// **'Most keywords must match, small typos are fine.'**
  String get wantedAlertLevelBalancedDesc;

  /// No description provided for @wantedAlertLevelStrictDesc.
  ///
  /// In en, this message translates to:
  /// **'Only listings that are almost exactly what you typed.'**
  String get wantedAlertLevelStrictDesc;

  /// No description provided for @wantedAlertPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Listings matching right now'**
  String get wantedAlertPreviewTitle;

  /// No description provided for @wantedAlertPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches right now. You\'ll be notified when something is posted.'**
  String get wantedAlertPreviewEmpty;

  /// No description provided for @wantedAlertPreviewNeedKeywords.
  ///
  /// In en, this message translates to:
  /// **'Enter what you want to preview matching listings.'**
  String get wantedAlertPreviewNeedKeywords;

  /// No description provided for @wantedAlertSave.
  ///
  /// In en, this message translates to:
  /// **'Turn on alert'**
  String get wantedAlertSave;

  /// No description provided for @wantedAlertCreated.
  ///
  /// In en, this message translates to:
  /// **'Alert on for “{keywords}”. RoundStore will notify you when something similar is posted.'**
  String wantedAlertCreated(String keywords);

  /// No description provided for @wantedAlertCreateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the alert. Please try again.'**
  String get wantedAlertCreateError;

  /// No description provided for @wantedAlertNewTag.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get wantedAlertNewTag;

  /// No description provided for @wantedAlertMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Matched listings'**
  String get wantedAlertMatchesTitle;

  /// No description provided for @wantedAlertMatchesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches yet'**
  String get wantedAlertMatchesEmptyTitle;

  /// No description provided for @wantedAlertMatchesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When someone posts something similar, RoundStore notifies you and it shows up here.'**
  String get wantedAlertMatchesEmptyBody;

  /// No description provided for @wantedAlertEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every match'**
  String get wantedAlertEndOfList;

  /// No description provided for @wantedAlertPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Not finding it?'**
  String get wantedAlertPromptTitle;

  /// No description provided for @wantedAlertPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Set an alert for “{query}” and RoundStore will tell you when something similar is posted.'**
  String wantedAlertPromptBody(String query);

  /// No description provided for @areaNationwide.
  ///
  /// In en, this message translates to:
  /// **'Nationwide'**
  String get areaNationwide;

  /// No description provided for @postingRulesAction.
  ///
  /// In en, this message translates to:
  /// **'View rules'**
  String get postingRulesAction;

  /// No description provided for @postingQuotaUsage.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} submissions used'**
  String postingQuotaUsage(int used, int limit);

  /// No description provided for @postingQuotaFull.
  ///
  /// In en, this message translates to:
  /// **'All {limit} submissions used'**
  String postingQuotaFull(int limit);

  /// No description provided for @postingQuotaRemainingInCategory.
  ///
  /// In en, this message translates to:
  /// **'{remaining}/{limit} submissions left in this group'**
  String postingQuotaRemainingInCategory(int remaining, int limit);

  /// No description provided for @postingLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Item group allowance used up'**
  String get postingLimitTitle;

  /// No description provided for @postingLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You have used all {limit} free submissions for {category} this period. Post more with points or wait for the next allocation.'**
  String postingLimitMessage(int limit, String category);

  /// No description provided for @postingLimitWaysTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get more submissions'**
  String get postingLimitWaysTitle;

  /// No description provided for @chooseAnotherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other category'**
  String get chooseAnotherCategory;

  /// No description provided for @postingRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Posting rules'**
  String get postingRulesTitle;

  /// No description provided for @postingRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on item group and Business plan'**
  String get postingRulesSubtitle;

  /// No description provided for @postingRulePersonalUse.
  ///
  /// In en, this message translates to:
  /// **'Both Personal and Professional accounts can buy Business plans. Feeds posts do not use listing allowances.'**
  String get postingRulePersonalUse;

  /// No description provided for @planPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get planPersonal;

  /// No description provided for @planBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get planBasic;

  /// No description provided for @planShop.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planShop;

  /// No description provided for @devPlanTag.
  ///
  /// In en, this message translates to:
  /// **'TEST'**
  String get devPlanTag;

  /// No description provided for @devPlanSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch plan to test the UI (in-app only)'**
  String get devPlanSwitchTooltip;

  /// No description provided for @quickMenuOpen.
  ///
  /// In en, this message translates to:
  /// **'Open quick menu'**
  String get quickMenuOpen;

  /// No description provided for @quickMenuClose.
  ///
  /// In en, this message translates to:
  /// **'Close quick menu'**
  String get quickMenuClose;

  /// No description provided for @quickActionPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get quickActionPost;

  /// No description provided for @quickActionPoster.
  ///
  /// In en, this message translates to:
  /// **'Poster'**
  String get quickActionPoster;

  /// No description provided for @quickActionBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost'**
  String get quickActionBoost;

  /// No description provided for @quickActionStats.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get quickActionStats;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get authSessionExpired;

  /// No description provided for @authGoogleContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogleContinue;

  /// No description provided for @authGoogleLoading.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google…'**
  String get authGoogleLoading;

  /// No description provided for @authGooglePopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your browser blocked the Google sign-in window. Allow pop-ups for this site and try again.'**
  String get authGooglePopupBlocked;

  /// No description provided for @authGoogleNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Google. Check your connection and try again.'**
  String get authGoogleNetwork;

  /// No description provided for @authGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available right now. Please try again later.'**
  String get authGoogleUnavailable;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Please try again.'**
  String get authGoogleFailed;

  /// No description provided for @authGoogleAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been suspended or disabled.'**
  String get authGoogleAccountDisabled;

  /// No description provided for @authGoogleAccountConflict.
  ///
  /// In en, this message translates to:
  /// **'This email is already linked to a different Google account.'**
  String get authGoogleAccountConflict;

  /// No description provided for @draftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get draftsTitle;

  /// No description provided for @draftsBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue a draft'**
  String get draftsBannerTitle;

  /// No description provided for @draftsBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Unpublished listings: {count}'**
  String draftsBannerMessage(String count);

  /// No description provided for @draftsBannerAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get draftsBannerAction;

  /// No description provided for @draftUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get draftUntitled;

  /// No description provided for @draftNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category yet'**
  String get draftNoCategory;

  /// No description provided for @draftEditedAt.
  ///
  /// In en, this message translates to:
  /// **'Edited {time}'**
  String draftEditedAt(String time);

  /// No description provided for @draftPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String draftPhotoCount(int count);

  /// No description provided for @draftsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No drafts yet'**
  String get draftsEmptyTitle;

  /// No description provided for @draftsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'While posting, tap Save draft to finish it later.'**
  String get draftsEmptyMessage;

  /// No description provided for @draftsLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load drafts'**
  String get draftsLoadFailedTitle;

  /// No description provided for @draftOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this draft. It may have been published or deleted'**
  String get draftOpenFailed;

  /// No description provided for @draftDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete draft?'**
  String get draftDeleteTitle;

  /// No description provided for @draftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The draft and its uploaded photos will be deleted permanently.'**
  String get draftDeleteMessage;

  /// No description provided for @draftDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get draftDeleteConfirm;

  /// No description provided for @draftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Draft deleted'**
  String get draftDeleted;

  /// No description provided for @draftDeletedNamed.
  ///
  /// In en, this message translates to:
  /// **'Deleted draft “{title}”'**
  String draftDeletedNamed(String title);

  /// No description provided for @draftDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the draft, please try again'**
  String get draftDeleteFailed;

  /// No description provided for @leaveDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Save before leaving?'**
  String get leaveDraftTitle;

  /// No description provided for @leaveDraftMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Save a draft to finish it later.'**
  String get leaveDraftMessage;

  /// No description provided for @leaveDraftSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft and leave'**
  String get leaveDraftSave;

  /// No description provided for @leaveDraftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving'**
  String get leaveDraftDiscard;

  /// No description provided for @draftLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'{limit} drafts reached'**
  String draftLimitTitle(int limit);

  /// No description provided for @draftLimitTitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Draft limit reached'**
  String get draftLimitTitleUnknown;

  /// No description provided for @draftLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account can keep up to {limit} drafts. Publish or delete an old draft to save this one.'**
  String draftLimitMessage(int limit);

  /// No description provided for @draftLimitMessageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Your account has reached its draft limit. Publish or delete an old draft to save this one.'**
  String get draftLimitMessageUnknown;

  /// No description provided for @draftLimitViewDrafts.
  ///
  /// In en, this message translates to:
  /// **'View drafts'**
  String get draftLimitViewDrafts;

  /// No description provided for @draftsQuota.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} drafts'**
  String draftsQuota(int used, int limit);

  /// No description provided for @listingImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'A photo is too large (max 5 MB). Remove it or pick another one.'**
  String get listingImageTooLarge;

  /// No description provided for @listingImageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'A photo has an unsupported format (JPEG, PNG or WebP only). Remove it or pick another one.'**
  String get listingImageUnsupported;

  /// No description provided for @listingImageMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo is no longer on this device and was removed} other{{count} photos are no longer on this device and were removed}}. Pick them again, then save.'**
  String listingImageMissing(int count);

  /// No description provided for @listingSaveNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. What was saved is kept, please try again.'**
  String get listingSaveNetworkError;

  /// No description provided for @feedReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get feedReply;

  /// No description provided for @feedHideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide replies'**
  String get feedHideReplies;

  /// No description provided for @feedViewReplies.
  ///
  /// In en, this message translates to:
  /// **'View {count} replies'**
  String feedViewReplies(int count);

  /// No description provided for @feedReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String feedReplyTo(String name);

  /// No description provided for @feedCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get feedCancelReply;

  /// No description provided for @feedMoreComments.
  ///
  /// In en, this message translates to:
  /// **'Load more comments'**
  String get feedMoreComments;

  /// No description provided for @creditTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Points'**
  String get creditTitle;

  /// No description provided for @creditAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available points'**
  String get creditAvailable;

  /// No description provided for @creditPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} point} other{{amount} points}}'**
  String creditPoints(int count, String amount);

  /// No description provided for @creditUnit.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get creditUnit;

  /// No description provided for @creditPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get creditPaidLabel;

  /// No description provided for @creditBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get creditBonusLabel;

  /// No description provided for @creditHeldLabel.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get creditHeldLabel;

  /// No description provided for @creditBonusExpiry.
  ///
  /// In en, this message translates to:
  /// **'Bonus points start expiring on {date}.'**
  String creditBonusExpiry(String date);

  /// No description provided for @creditHeldHint.
  ///
  /// In en, this message translates to:
  /// **'Points on hold belong to listings awaiting review and come back if a listing is rejected.'**
  String get creditHeldHint;

  /// No description provided for @creditTopupAction.
  ///
  /// In en, this message translates to:
  /// **'Buy points'**
  String get creditTopupAction;

  /// No description provided for @creditEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No point activity yet'**
  String get creditEmptyHistory;

  /// No description provided for @creditLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your points'**
  String get creditLoadError;

  /// No description provided for @creditHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Points history'**
  String get creditHistoryTitle;

  /// No description provided for @creditFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get creditFilterAll;

  /// No description provided for @creditFilterTopup.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get creditFilterTopup;

  /// No description provided for @creditFilterSpend.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get creditFilterSpend;

  /// No description provided for @creditFilterRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get creditFilterRefund;

  /// No description provided for @creditTxnTopup.
  ///
  /// In en, this message translates to:
  /// **'Points purchase'**
  String get creditTxnTopup;

  /// No description provided for @creditTxnBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus points'**
  String get creditTxnBonus;

  /// No description provided for @creditTxnSpend.
  ///
  /// In en, this message translates to:
  /// **'Points spent'**
  String get creditTxnSpend;

  /// No description provided for @creditTxnRefund.
  ///
  /// In en, this message translates to:
  /// **'Points refunded'**
  String get creditTxnRefund;

  /// No description provided for @creditTxnExpire.
  ///
  /// In en, this message translates to:
  /// **'Points expired'**
  String get creditTxnExpire;

  /// No description provided for @creditTxnAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get creditTxnAdjust;

  /// No description provided for @creditTxnOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {code}'**
  String creditTxnOrder(String code);

  /// No description provided for @creditTopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a pack'**
  String get creditTopupTitle;

  /// No description provided for @creditRate.
  ///
  /// In en, this message translates to:
  /// **'1 point = 1 VND: top up 20,000 VND to get 20,000 points.'**
  String get creditRate;

  /// No description provided for @creditPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get creditPopular;

  /// No description provided for @creditBonusTag.
  ///
  /// In en, this message translates to:
  /// **'+{amount} bonus'**
  String creditBonusTag(String amount);

  /// No description provided for @creditNoBonus.
  ///
  /// In en, this message translates to:
  /// **'No bonus'**
  String get creditNoBonus;

  /// No description provided for @creditTerms.
  ///
  /// In en, this message translates to:
  /// **'Points can only be used in RoundStore. They can\'t be cashed out or transferred to anyone. Bonus points are used first and expire after 90 days.'**
  String get creditTerms;

  /// No description provided for @creditContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue · {price}'**
  String creditContinue(String price);

  /// No description provided for @creditConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm purchase'**
  String get creditConfirmTitle;

  /// No description provided for @creditSummaryPack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get creditSummaryPack;

  /// No description provided for @creditSummaryReceive.
  ///
  /// In en, this message translates to:
  /// **'You get'**
  String get creditSummaryReceive;

  /// No description provided for @creditSummaryTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get creditSummaryTotal;

  /// No description provided for @creditReceiveWithBonus.
  ///
  /// In en, this message translates to:
  /// **'{total} points ({bonus} bonus)'**
  String creditReceiveWithBonus(String total, String bonus);

  /// No description provided for @creditPayMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get creditPayMethodTitle;

  /// No description provided for @creditMethodVietqr.
  ///
  /// In en, this message translates to:
  /// **'VietQR bank transfer'**
  String get creditMethodVietqr;

  /// No description provided for @creditMethodVietqrDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan with any banking app. Points arrive when the money does.'**
  String get creditMethodVietqrDesc;

  /// No description provided for @creditSandboxNote.
  ///
  /// In en, this message translates to:
  /// **'Test mode (sandbox): no real money is charged.'**
  String get creditSandboxNote;

  /// No description provided for @creditAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree that points can\'t be exchanged back for cash, unless a payment fails or is charged twice.'**
  String get creditAgree;

  /// No description provided for @creditPayAction.
  ///
  /// In en, this message translates to:
  /// **'Pay {price}'**
  String creditPayAction(String price);

  /// No description provided for @creditPayBankTitle.
  ///
  /// In en, this message translates to:
  /// **'VietQR bank transfer'**
  String get creditPayBankTitle;

  /// No description provided for @creditOrderCode.
  ///
  /// In en, this message translates to:
  /// **'Order code'**
  String get creditOrderCode;

  /// No description provided for @creditSimulateTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulate the payment result (test mode only)'**
  String get creditSimulateTitle;

  /// No description provided for @creditSimulateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get creditSimulateSuccess;

  /// No description provided for @creditSimulateFail.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get creditSimulateFail;

  /// No description provided for @creditScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan with any banking app'**
  String get creditScanQr;

  /// No description provided for @creditAccountNo.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get creditAccountNo;

  /// No description provided for @creditAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get creditAccountName;

  /// No description provided for @creditTransferContent.
  ///
  /// In en, this message translates to:
  /// **'Transfer note'**
  String get creditTransferContent;

  /// No description provided for @creditQrCountdown.
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String creditQrCountdown(String time);

  /// No description provided for @creditQrExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get creditQrExpired;

  /// No description provided for @creditQrExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Please don\'t transfer using it.'**
  String get creditQrExpiredNote;

  /// No description provided for @creditQrRenew.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get creditQrRenew;

  /// No description provided for @creditQrReminder.
  ///
  /// In en, this message translates to:
  /// **'Transfer the exact amount with this note before the timer runs out. A late transfer is added to your wallet as points.'**
  String get creditQrReminder;

  /// No description provided for @creditWaitingTransfer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your transfer. Keep the transfer note as is so the points arrive automatically.'**
  String get creditWaitingTransfer;

  /// No description provided for @creditVietQrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The receiving bank account isn\'t set up on the server yet.'**
  String get creditVietQrUnavailable;

  /// No description provided for @creditCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get creditCopied;

  /// No description provided for @creditCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get creditCopy;

  /// No description provided for @creditCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get creditCancelOrder;

  /// No description provided for @creditResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get creditResultTitle;

  /// No description provided for @creditSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase complete'**
  String get creditSuccessTitle;

  /// No description provided for @creditSuccessAmount.
  ///
  /// In en, this message translates to:
  /// **'+{amount} points'**
  String creditSuccessAmount(String amount);

  /// No description provided for @creditSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'The points are in your wallet.'**
  String get creditSuccessBody;

  /// No description provided for @creditPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get creditPendingTitle;

  /// No description provided for @creditPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your points will arrive as soon as the payment is confirmed. You can leave this page.'**
  String get creditPendingBody;

  /// No description provided for @creditFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase not completed'**
  String get creditFailTitle;

  /// No description provided for @creditFailBody.
  ///
  /// In en, this message translates to:
  /// **'The payment was cancelled or expired. You haven\'t been charged.'**
  String get creditFailBody;

  /// No description provided for @creditCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get creditCheckAgain;

  /// No description provided for @creditTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get creditTryAgain;

  /// No description provided for @creditDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get creditDone;

  /// No description provided for @creditBackToWallet.
  ///
  /// In en, this message translates to:
  /// **'Back to wallet'**
  String get creditBackToWallet;

  /// No description provided for @creditErrorTooManyPending.
  ///
  /// In en, this message translates to:
  /// **'You have too many unpaid orders. Wait 15 minutes for them to expire or cancel one.'**
  String get creditErrorTooManyPending;

  /// No description provided for @creditErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again.'**
  String get creditErrorGeneric;

  /// No description provided for @creditPackagesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load point packs'**
  String get creditPackagesError;

  /// No description provided for @postingLimitTotalTitle.
  ///
  /// In en, this message translates to:
  /// **'Free submissions used up'**
  String get postingLimitTotalTitle;

  /// No description provided for @postingLimitTotalMessage.
  ///
  /// In en, this message translates to:
  /// **'You have used all {limit} free submissions for this period. Check the item group for its next reset date.'**
  String postingLimitTotalMessage(int limit);

  /// No description provided for @postingLimitRecentMessage.
  ///
  /// In en, this message translates to:
  /// **'The free allowance for {category} has been used this period. Check the next reset date or post more with points.'**
  String postingLimitRecentMessage(String category, int days);

  /// No description provided for @postingPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Post this listing for {credits} points'**
  String postingPayTitle(int credits);

  /// No description provided for @postingPayBalance.
  ///
  /// In en, this message translates to:
  /// **'Your wallet: {available} points'**
  String postingPayBalance(int available);

  /// No description provided for @postingPayNote.
  ///
  /// In en, this message translates to:
  /// **'Points are held when you submit and only spent once the listing is approved. Rejected listings get their points back.'**
  String get postingPayNote;

  /// No description provided for @postingPayMissing.
  ///
  /// In en, this message translates to:
  /// **'You need {missing} more points.'**
  String postingPayMissing(int missing);

  /// No description provided for @postingPayContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue · {credits} points'**
  String postingPayContinue(int credits);

  /// No description provided for @postingPayPublish.
  ///
  /// In en, this message translates to:
  /// **'Post · {credits} points'**
  String postingPayPublish(int credits);

  /// No description provided for @postingTopUp.
  ///
  /// In en, this message translates to:
  /// **'Buy points'**
  String get postingTopUp;

  /// No description provided for @postingFreeWaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Or wait for more free submissions'**
  String get postingFreeWaysTitle;

  /// No description provided for @postingQuotaPaidHint.
  ///
  /// In en, this message translates to:
  /// **'Out of submissions? Post more with points, from {credits} points per listing.'**
  String postingQuotaPaidHint(int credits);

  /// No description provided for @accReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get accReactivate;

  /// No description provided for @accReactivated.
  ///
  /// In en, this message translates to:
  /// **'Listing reactivated'**
  String get accReactivated;

  /// No description provided for @accExtend.
  ///
  /// In en, this message translates to:
  /// **'Extend listing'**
  String get accExtend;

  /// No description provided for @accExtendPay.
  ///
  /// In en, this message translates to:
  /// **'Extend · {credits} points'**
  String accExtendPay(int credits);

  /// No description provided for @postingPayReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate · {credits} points'**
  String postingPayReactivate(int credits);

  /// No description provided for @postingLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get postingLater;

  /// No description provided for @duplicateActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'You already posted this'**
  String get duplicateActiveTitle;

  /// No description provided for @duplicateActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'A matching listing of yours is live or waiting for review, so there is no need to post it again.'**
  String get duplicateActiveMessage;

  /// No description provided for @duplicateInactiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Reuse your old listing?'**
  String get duplicateInactiveTitle;

  /// No description provided for @duplicateInactiveMessage.
  ///
  /// In en, this message translates to:
  /// **'You have a matching listing that is hidden or expired. Reactivate it to keep its views and saves.'**
  String get duplicateInactiveMessage;

  /// No description provided for @duplicateOpenOld.
  ///
  /// In en, this message translates to:
  /// **'See old listing'**
  String get duplicateOpenOld;

  /// No description provided for @duplicatePostNew.
  ///
  /// In en, this message translates to:
  /// **'Post new anyway'**
  String get duplicatePostNew;

  /// No description provided for @contentFlagTitle.
  ///
  /// In en, this message translates to:
  /// **'This listing may be rejected'**
  String get contentFlagTitle;

  /// No description provided for @contentFlagMessage.
  ///
  /// In en, this message translates to:
  /// **'Your listing has content that is often rejected. Edit it to get approved faster: chat through RoundStore messages instead of sharing phone numbers or links.'**
  String get contentFlagMessage;

  /// No description provided for @contentFlagContact.
  ///
  /// In en, this message translates to:
  /// **'Phone number / outside contact'**
  String get contentFlagContact;

  /// No description provided for @contentFlagLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get contentFlagLink;

  /// No description provided for @contentFlagBanned.
  ///
  /// In en, this message translates to:
  /// **'Words about banned goods'**
  String get contentFlagBanned;

  /// No description provided for @contentFlagEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get contentFlagEdit;

  /// No description provided for @contentFlagSendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Submit anyway'**
  String get contentFlagSendAnyway;

  /// No description provided for @postingPayReactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Show this listing again for {credits} points'**
  String postingPayReactivateTitle(int credits);

  /// No description provided for @postingPayNowNote.
  ///
  /// In en, this message translates to:
  /// **'Points are spent as soon as the listing is shown again, no new review needed.'**
  String get postingPayNowNote;

  /// No description provided for @boostSheetMessage.
  ///
  /// In en, this message translates to:
  /// **'Your listing moves to the top of the list for 24 hours.'**
  String get boostSheetMessage;

  /// No description provided for @boostFreeNote.
  ///
  /// In en, this message translates to:
  /// **'Uses 1 free boost from your plan, {left}/{perMonth} left this month.'**
  String boostFreeNote(int left, int perMonth);

  /// No description provided for @boostPayNote.
  ///
  /// In en, this message translates to:
  /// **'Costs {credits} points, spent right away.'**
  String boostPayNote(int credits);

  /// No description provided for @boostDiscountNote.
  ///
  /// In en, this message translates to:
  /// **'Your plan gets {percent}% off.'**
  String boostDiscountNote(int percent);

  /// No description provided for @boostUseFree.
  ///
  /// In en, this message translates to:
  /// **'Boost for free'**
  String get boostUseFree;

  /// No description provided for @boostPay.
  ///
  /// In en, this message translates to:
  /// **'Boost · {credits} points'**
  String boostPay(int credits);

  /// No description provided for @boostDone.
  ///
  /// In en, this message translates to:
  /// **'Listing boosted to the top'**
  String get boostDone;

  /// No description provided for @boostTooSoon.
  ///
  /// In en, this message translates to:
  /// **'This listing was just boosted. You can boost it again in {hours} hours.'**
  String boostTooSoon(int hours);

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Business plans'**
  String get plansTitle;

  /// No description provided for @plansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All categories · Pay with points'**
  String get plansSubtitle;

  /// No description provided for @plansCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get plansCurrent;

  /// No description provided for @plansCurrentUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String plansCurrentUntil(String date);

  /// No description provided for @plansBuy.
  ///
  /// In en, this message translates to:
  /// **'Get this plan'**
  String get plansBuy;

  /// No description provided for @plansRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get plansRenew;

  /// No description provided for @plansUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get plansUpgrade;

  /// No description provided for @plansDowngrade.
  ///
  /// In en, this message translates to:
  /// **'Downgrade'**
  String get plansDowngrade;

  /// No description provided for @plansInUse.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get plansInUse;

  /// No description provided for @plansAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew'**
  String get plansAutoRenew;

  /// No description provided for @plansAutoRenewHint.
  ///
  /// In en, this message translates to:
  /// **'When the plan ends we deduct points for the next period. Turn it off any time on this page.'**
  String get plansAutoRenewHint;

  /// No description provided for @plansRenewalOn.
  ///
  /// In en, this message translates to:
  /// **'{plan} renews on {date} for {price}'**
  String plansRenewalOn(String plan, String date, String price);

  /// No description provided for @plansRenewalScheduled.
  ///
  /// In en, this message translates to:
  /// **'Next period: {plan} from {date} for {price}'**
  String plansRenewalScheduled(String plan, String date, String price);

  /// No description provided for @plansRenewalOff.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}, then your account moves to the Free plan'**
  String plansRenewalOff(String date);

  /// No description provided for @plansRenewalCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep current plan'**
  String get plansRenewalCancel;

  /// No description provided for @plansScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get plansScheduled;

  /// No description provided for @plansDowngradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to {plan}?'**
  String plansDowngradeTitle(String plan);

  /// No description provided for @plansDowngradeBody.
  ///
  /// In en, this message translates to:
  /// **'{current} stays active until {date}. On that day your account moves to {plan} and {price} are deducted.'**
  String plansDowngradeBody(
    String current,
    String date,
    String plan,
    String price,
  );

  /// No description provided for @plansDowngradeFreeBody.
  ///
  /// In en, this message translates to:
  /// **'{current} stays active until {date}. After that your account moves to the Free plan and no points are deducted.'**
  String plansDowngradeFreeBody(String current, String date);

  /// No description provided for @plansRenewalSaved.
  ///
  /// In en, this message translates to:
  /// **'Next period saved'**
  String get plansRenewalSaved;

  /// No description provided for @plansNote.
  ///
  /// In en, this message translates to:
  /// **'Upgrading credits the unused value of your current plan and starts a new period immediately. Renewing the same plan adds time to its existing expiry date. Downgrading takes effect when your current plan ends.'**
  String get plansNote;

  /// No description provided for @plansCheckoutPrice.
  ///
  /// In en, this message translates to:
  /// **'Plan price'**
  String get plansCheckoutPrice;

  /// No description provided for @plansCheckoutCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit for unused days'**
  String get plansCheckoutCredit;

  /// No description provided for @plansCheckoutTotal.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get plansCheckoutTotal;

  /// No description provided for @plansCheckoutUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until'**
  String get plansCheckoutUntil;

  /// No description provided for @plansCredits.
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String plansCredits(int count);

  /// No description provided for @plansPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} points'**
  String plansPay(int amount);

  /// No description provided for @plansActivated.
  ///
  /// In en, this message translates to:
  /// **'{name} plan activated'**
  String plansActivated(String name);

  /// No description provided for @plansLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load plans.'**
  String get plansLoadError;

  /// No description provided for @plansActionError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get plansActionError;

  /// No description provided for @plansUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get plansUpgradeAction;

  /// No description provided for @postingUpgradeHint.
  ///
  /// In en, this message translates to:
  /// **'Need more listings? Upgrade your plan'**
  String get postingUpgradeHint;

  /// No description provided for @hotSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Spotlight'**
  String get hotSaleTitle;

  /// No description provided for @homeLikesTitle.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get homeLikesTitle;

  /// No description provided for @featureAction.
  ///
  /// In en, this message translates to:
  /// **'Put on Spotlight'**
  String get featureAction;

  /// No description provided for @featureDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String featureDays(int days);

  /// No description provided for @featurePay.
  ///
  /// In en, this message translates to:
  /// **'Buy · {credits} points'**
  String featurePay(int credits);

  /// No description provided for @featureDone.
  ///
  /// In en, this message translates to:
  /// **'Your listing is on Spotlight'**
  String get featureDone;

  /// No description provided for @featureRunning.
  ///
  /// In en, this message translates to:
  /// **'This listing is on Spotlight until {date}.'**
  String featureRunning(String date);

  /// No description provided for @featureNoOptions.
  ///
  /// In en, this message translates to:
  /// **'No Spotlight packages are on sale right now.'**
  String get featureNoOptions;

  /// No description provided for @accExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date} · {days} days left'**
  String accExpiresOn(String date, int days);

  /// No description provided for @accExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String accExpiredOn(String date);

  /// No description provided for @hotSaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listings sellers are promoting right now, updated all the time.'**
  String get hotSaleSubtitle;

  /// No description provided for @hotSaleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Spotlight listings'**
  String get hotSaleLoadError;

  /// No description provided for @hotSaleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Spotlight listings yet'**
  String get hotSaleEmptyTitle;

  /// No description provided for @hotSaleEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Listings that sellers put on Spotlight will show up here.'**
  String get hotSaleEmptyBody;

  /// No description provided for @hotSaleEnd.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen all Spotlight listings'**
  String get hotSaleEnd;

  /// No description provided for @displayDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Display time'**
  String get displayDaysTitle;

  /// No description provided for @displayDaysFree.
  ///
  /// In en, this message translates to:
  /// **'Free · {days} days'**
  String displayDaysFree(int days);

  /// No description provided for @displayDaysPlus.
  ///
  /// In en, this message translates to:
  /// **'+{days} days'**
  String displayDaysPlus(int days);

  /// No description provided for @displayDaysRange.
  ///
  /// In en, this message translates to:
  /// **'{start} → {end} · {days} days'**
  String displayDaysRange(String start, String end, int days);

  /// No description provided for @displayDaysStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get displayDaysStart;

  /// No description provided for @displayDaysEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get displayDaysEnd;

  /// No description provided for @displayDaysToday.
  ///
  /// In en, this message translates to:
  /// **'Today, once approved'**
  String get displayDaysToday;

  /// No description provided for @displayDaysIncluded.
  ///
  /// In en, this message translates to:
  /// **'Your plan shows listings for {free} days in every category.'**
  String displayDaysIncluded(Object free);

  /// No description provided for @displayDaysExtraPrice.
  ///
  /// In en, this message translates to:
  /// **'{days} extra days: {credits} points'**
  String displayDaysExtraPrice(int days, int credits);

  /// No description provided for @displayDaysNoCharge.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get displayDaysNoCharge;

  /// No description provided for @displayDaysPayNote.
  ///
  /// In en, this message translates to:
  /// **'Points are held when you post, charged on approval and refunded if rejected.'**
  String get displayDaysPayNote;

  /// No description provided for @displayDaysDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get displayDaysDone;

  /// No description provided for @displayDaysCardHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to schedule the start date'**
  String get displayDaysCardHint;

  /// No description provided for @displayDaysScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled from {date}'**
  String displayDaysScheduled(String date);

  /// No description provided for @extendNewEnd.
  ///
  /// In en, this message translates to:
  /// **'New end date: {date}'**
  String extendNewEnd(String date);

  /// No description provided for @extendCurrentEnd.
  ///
  /// In en, this message translates to:
  /// **'Showing until {date}'**
  String extendCurrentEnd(String date);

  /// No description provided for @extendChargeNote.
  ///
  /// In en, this message translates to:
  /// **'Points are charged now, no new review needed.'**
  String get extendChargeNote;

  /// No description provided for @accExtendedDays.
  ///
  /// In en, this message translates to:
  /// **'Extended by {days} days'**
  String accExtendedDays(int days);

  /// No description provided for @displayDaysTodayShort.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get displayDaysTodayShort;

  /// No description provided for @displayDaysShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough points for extra days'**
  String get displayDaysShortTitle;

  /// No description provided for @displayDaysShortBody.
  ///
  /// In en, this message translates to:
  /// **'You need {missing} more points for the extra days. Top up, or post with the free days.'**
  String displayDaysShortBody(int missing);

  /// No description provided for @displayDaysUseFree.
  ///
  /// In en, this message translates to:
  /// **'Post with {days} free days'**
  String displayDaysUseFree(int days);

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'Promote listing'**
  String get promoTitle;

  /// No description provided for @promoNotPromotable.
  ///
  /// In en, this message translates to:
  /// **'This listing isn\'t visible, so it can\'t be promoted. Show it again in Manage listings, then come back.'**
  String get promoNotPromotable;

  /// No description provided for @promoBoostRunning.
  ///
  /// In en, this message translates to:
  /// **'At the top of the list until {date}'**
  String promoBoostRunning(String date);

  /// No description provided for @promoBoostAgainAt.
  ///
  /// In en, this message translates to:
  /// **'Boost again after {date}'**
  String promoBoostAgainAt(String date);

  /// No description provided for @promoRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get promoRunning;

  /// No description provided for @promoHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent promotions'**
  String get promoHistoryTitle;

  /// No description provided for @promoHistoryFeature.
  ///
  /// In en, this message translates to:
  /// **'Spotlight {days} days'**
  String promoHistoryFeature(int days);

  /// No description provided for @promoFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get promoFree;

  /// No description provided for @promoEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get promoEnded;

  /// No description provided for @promoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load promotion info'**
  String get promoLoadError;

  /// No description provided for @promoBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'{left} points left in your wallet after paying.'**
  String promoBalanceAfter(int left);

  /// No description provided for @promoPickEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no visible listings yet.'**
  String get promoPickEmpty;

  /// No description provided for @hubTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get hubTitle;

  /// No description provided for @hubFreeBoosts.
  ///
  /// In en, this message translates to:
  /// **'{left}/{perMonth} free boosts left'**
  String hubFreeBoosts(int left, int perMonth);

  /// No description provided for @hubThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month: {boosts} boosts · {features} Spotlight'**
  String hubThisMonth(int boosts, int features);

  /// No description provided for @hubFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get hubFilterAll;

  /// No description provided for @hubFilterRunning.
  ///
  /// In en, this message translates to:
  /// **'Promoted'**
  String get hubFilterRunning;

  /// No description provided for @hubFilterExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get hubFilterExpiring;

  /// No description provided for @hubFilterIdle.
  ///
  /// In en, this message translates to:
  /// **'Not promoted'**
  String get hubFilterIdle;

  /// No description provided for @hubBoostedFor.
  ///
  /// In en, this message translates to:
  /// **'Boosted · {time} left'**
  String hubBoostedFor(String time);

  /// No description provided for @hubFeaturedFor.
  ///
  /// In en, this message translates to:
  /// **'Spotlight · {time} left'**
  String hubFeaturedFor(String time);

  /// No description provided for @hubExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String hubExpiresIn(String time);

  /// No description provided for @hubHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hubHours(int count);

  /// No description provided for @hubDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String hubDays(int count);

  /// No description provided for @hubDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get hubDetails;

  /// No description provided for @hubEmptyRunning.
  ///
  /// In en, this message translates to:
  /// **'No listing is boosted or on Spotlight right now.'**
  String get hubEmptyRunning;

  /// No description provided for @hubEmptyExpiring.
  ///
  /// In en, this message translates to:
  /// **'No listing expires in the next 7 days.'**
  String get hubEmptyExpiring;

  /// No description provided for @hubEmptyIdle.
  ///
  /// In en, this message translates to:
  /// **'All your listings are being promoted.'**
  String get hubEmptyIdle;

  /// No description provided for @hubExpiringTip.
  ///
  /// In en, this message translates to:
  /// **'{count} listings expiring soon: extend them so they stay visible.'**
  String hubExpiringTip(int count);

  /// No description provided for @insTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insTitle;

  /// No description provided for @insViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get insViews;

  /// No description provided for @insUp.
  ///
  /// In en, this message translates to:
  /// **'Up {percent}% vs previous period'**
  String insUp(int percent);

  /// No description provided for @insDown.
  ///
  /// In en, this message translates to:
  /// **'Down {percent}% vs previous period'**
  String insDown(int percent);

  /// No description provided for @insSame.
  ///
  /// In en, this message translates to:
  /// **'Same as previous period'**
  String get insSame;

  /// No description provided for @insChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Views per day'**
  String get insChartTitle;

  /// No description provided for @insChartHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar to see that day'**
  String get insChartHint;

  /// No description provided for @insTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Most viewed listings'**
  String get insTopTitle;

  /// No description provided for @insTopEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visible listings yet.'**
  String get insTopEmpty;

  /// No description provided for @insLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load insights'**
  String get insLoadError;

  /// No description provided for @spTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner posters'**
  String get spTitle;

  /// No description provided for @spCreate.
  ///
  /// In en, this message translates to:
  /// **'Book a poster'**
  String get spCreate;

  /// No description provided for @spLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load posters'**
  String get spLoadError;

  /// No description provided for @spPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Posters are for RoundStore Partners'**
  String get spPartnerTitle;

  /// No description provided for @spPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'Become a RoundStore Partner to book posters on the home banner. Approved posters run until their end date.'**
  String get spPartnerBody;

  /// No description provided for @spSlots.
  ///
  /// In en, this message translates to:
  /// **'Posters at once'**
  String get spSlots;

  /// No description provided for @spMonthly.
  ///
  /// In en, this message translates to:
  /// **'Booked this month'**
  String get spMonthly;

  /// No description provided for @spCooldown.
  ///
  /// In en, this message translates to:
  /// **'You can\'t book posters until {date} because posters were rejected several times.'**
  String spCooldown(String date);

  /// No description provided for @spRules.
  ///
  /// In en, this message translates to:
  /// **'1200×600 image (2:1). The home page has {slots} poster slots, first come first served. Credits are held when you submit and charged on approval; rejected or cancelled before start is fully refunded.'**
  String spRules(int slots);

  /// No description provided for @spMonthlyFull.
  ///
  /// In en, this message translates to:
  /// **'You\'ve booked all {limit} posters for this month.'**
  String spMonthlyFull(int limit);

  /// No description provided for @spFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get spFilterAll;

  /// No description provided for @spFilterRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get spFilterRunning;

  /// No description provided for @spFilterPending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get spFilterPending;

  /// No description provided for @spFilterScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get spFilterScheduled;

  /// No description provided for @spFilterRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get spFilterRejected;

  /// No description provided for @spFilterEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get spFilterEnded;

  /// No description provided for @spStateStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get spStateStopped;

  /// No description provided for @spEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posters yet'**
  String get spEmpty;

  /// No description provided for @spEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Book your first poster to promote your deals on the home page.'**
  String get spEmptyBody;

  /// No description provided for @spEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No posters here.'**
  String get spEmptyFilter;

  /// No description provided for @spDates.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} · {days} days · {price} credits'**
  String spDates(String start, String end, int days, int price);

  /// No description provided for @spOpensListing.
  ///
  /// In en, this message translates to:
  /// **'Opens listing: {title}'**
  String spOpensListing(String title);

  /// No description provided for @spRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {reason}'**
  String spRejectedReason(String reason);

  /// No description provided for @spReasonWrongSize.
  ///
  /// In en, this message translates to:
  /// **'Wrong image size'**
  String get spReasonWrongSize;

  /// No description provided for @spReasonMisleadingPrice.
  ///
  /// In en, this message translates to:
  /// **'Misleading price or offer'**
  String get spReasonMisleadingPrice;

  /// No description provided for @spReasonBrandMisuse.
  ///
  /// In en, this message translates to:
  /// **'Uses a logo or brand the Partner doesn\'t own'**
  String get spReasonBrandMisuse;

  /// No description provided for @spReasonProhibited.
  ///
  /// In en, this message translates to:
  /// **'Prohibited content'**
  String get spReasonProhibited;

  /// No description provided for @spReasonTooMuchText.
  ///
  /// In en, this message translates to:
  /// **'Too much text on the image'**
  String get spReasonTooMuchText;

  /// No description provided for @spReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get spReasonOther;

  /// No description provided for @spEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get spEdit;

  /// No description provided for @spStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get spStop;

  /// No description provided for @spCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel and refund'**
  String get spCancel;

  /// No description provided for @spStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this poster?'**
  String get spStopTitle;

  /// No description provided for @spStopBody.
  ///
  /// In en, this message translates to:
  /// **'The poster stops right away, can\'t be restarted and isn\'t refunded.'**
  String get spStopBody;

  /// No description provided for @spCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this poster?'**
  String get spCancelTitle;

  /// No description provided for @spCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The poster hasn\'t started, so you get all {price} credits back and the slot is released.'**
  String spCancelBody(int price);

  /// No description provided for @spConfirmStop.
  ///
  /// In en, this message translates to:
  /// **'Stop poster'**
  String get spConfirmStop;

  /// No description provided for @spConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel poster'**
  String get spConfirmCancel;

  /// No description provided for @spKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get spKeep;

  /// No description provided for @spStopped.
  ///
  /// In en, this message translates to:
  /// **'Poster stopped'**
  String get spStopped;

  /// No description provided for @spNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a poster'**
  String get spNewTitle;

  /// No description provided for @spEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit pending poster'**
  String get spEditTitle;

  /// No description provided for @spImage.
  ///
  /// In en, this message translates to:
  /// **'Poster image'**
  String get spImage;

  /// No description provided for @spPickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a 1200×600 image'**
  String get spPickImage;

  /// No description provided for @spChangeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get spChangeImage;

  /// No description provided for @spImageHint.
  ///
  /// In en, this message translates to:
  /// **'Pick any image, then drag and zoom it into the 2:1 frame. Put the text in the image itself.'**
  String get spImageHint;

  /// No description provided for @spImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a poster image.'**
  String get spImageRequired;

  /// No description provided for @spName.
  ///
  /// In en, this message translates to:
  /// **'Campaign name'**
  String get spName;

  /// No description provided for @spNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Phone week up to 20% off'**
  String get spNameHint;

  /// No description provided for @spNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Not drawn on the image; used by screen readers and to keep track.'**
  String get spNameHelper;

  /// No description provided for @spNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a campaign name.'**
  String get spNameRequired;

  /// No description provided for @spOpens.
  ///
  /// In en, this message translates to:
  /// **'When people tap the poster'**
  String get spOpens;

  /// No description provided for @spOpenListing.
  ///
  /// In en, this message translates to:
  /// **'Open a listing'**
  String get spOpenListing;

  /// No description provided for @spChooseListing.
  ///
  /// In en, this message translates to:
  /// **'Choose listing'**
  String get spChooseListing;

  /// No description provided for @spNoListings.
  ///
  /// In en, this message translates to:
  /// **'You have no listings for sale.'**
  String get spNoListings;

  /// No description provided for @spListingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a listing.'**
  String get spListingRequired;

  /// No description provided for @spStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get spStart;

  /// No description provided for @spStartNow.
  ///
  /// In en, this message translates to:
  /// **'As soon as approved'**
  String get spStartNow;

  /// No description provided for @spStartOn.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get spStartOn;

  /// No description provided for @spEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends around {date}'**
  String spEndsOn(String date);

  /// No description provided for @spSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Poster submitted and credits held; an admin will review it within about 24 hours.'**
  String get spSubmitted;

  /// No description provided for @spErrSlotFull.
  ///
  /// In en, this message translates to:
  /// **'The home banner is full for these dates. Pick another date.'**
  String get spErrSlotFull;

  /// No description provided for @spErrMonthly.
  ///
  /// In en, this message translates to:
  /// **'You\'ve booked the maximum posters for this month.'**
  String get spErrMonthly;

  /// No description provided for @spErrCooldown.
  ///
  /// In en, this message translates to:
  /// **'Poster booking is temporarily locked for you.'**
  String get spErrCooldown;

  /// No description provided for @spErrPartner.
  ///
  /// In en, this message translates to:
  /// **'Only active RoundStore Partners can book posters.'**
  String get spErrPartner;

  /// No description provided for @spErrListing.
  ///
  /// In en, this message translates to:
  /// **'This listing is no longer for sale, pick another one.'**
  String get spErrListing;

  /// No description provided for @spErrStartLate.
  ///
  /// In en, this message translates to:
  /// **'The start date can be at most 14 days ahead.'**
  String get spErrStartLate;

  /// No description provided for @spErrImage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the image. Try another one.'**
  String get spErrImage;

  /// No description provided for @spErrNotEditable.
  ///
  /// In en, this message translates to:
  /// **'This poster can no longer be edited or cancelled.'**
  String get spErrNotEditable;

  /// No description provided for @spErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get spErrGeneric;

  /// No description provided for @spSchedule.
  ///
  /// In en, this message translates to:
  /// **'Package and schedule'**
  String get spSchedule;

  /// No description provided for @spCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust poster'**
  String get spCropTitle;

  /// No description provided for @spAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust again'**
  String get spAdjust;

  /// No description provided for @cropDone.
  ///
  /// In en, this message translates to:
  /// **'Use this image'**
  String get cropDone;

  /// No description provided for @cropFill.
  ///
  /// In en, this message translates to:
  /// **'Fill frame'**
  String get cropFill;

  /// No description provided for @cropFit.
  ///
  /// In en, this message translates to:
  /// **'Show whole image'**
  String get cropFit;

  /// No description provided for @cropZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get cropZoom;

  /// No description provided for @cropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move; pinch or use the slider to zoom. Empty space is filled with the background you pick.'**
  String get cropHint;

  /// No description provided for @cropLowRes.
  ///
  /// In en, this message translates to:
  /// **'The image is small for this frame and may look blurry. Zoom out or pick a larger image.'**
  String get cropLowRes;

  /// No description provided for @cropLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this image. Try another one.'**
  String get cropLoadError;

  /// No description provided for @accAvatarCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust profile photo'**
  String get accAvatarCropTitle;

  /// No description provided for @accNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get accNotProvided;

  /// No description provided for @accDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Jane Doe'**
  String get accDisplayNameHint;

  /// No description provided for @accUsernameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters: lowercase letters, numbers, dots or underscores. Can be changed once every 14 days.'**
  String get accUsernameHelper;

  /// No description provided for @accBioHint.
  ///
  /// In en, this message translates to:
  /// **'A few lines about yourself'**
  String get accBioHint;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @cropBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get cropBackground;

  /// No description provided for @cropBgBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur'**
  String get cropBgBlur;

  /// No description provided for @cropBgAuto.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get cropBgAuto;

  /// No description provided for @cropBgWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get cropBgWhite;

  /// No description provided for @cropBgBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get cropBgBlack;

  /// No description provided for @cropTrim.
  ///
  /// In en, this message translates to:
  /// **'Remove plain borders'**
  String get cropTrim;

  /// No description provided for @cropTrimOn.
  ///
  /// In en, this message translates to:
  /// **'Plain borders removed'**
  String get cropTrimOn;

  /// No description provided for @msChangeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get msChangeCover;

  /// No description provided for @msCoverCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust cover'**
  String get msCoverCropTitle;

  /// No description provided for @followingHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingHubTitle;

  /// No description provided for @followingHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New from partners and people you follow'**
  String get followingHubSubtitle;

  /// No description provided for @followingHubOnboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a few partners to get started'**
  String get followingHubOnboardSubtitle;

  /// No description provided for @followingHubManage.
  ///
  /// In en, this message translates to:
  /// **'Manage who you follow'**
  String get followingHubManage;

  /// No description provided for @followingHubPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People you follow'**
  String get followingHubPeopleTitle;

  /// No description provided for @followingHubSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get followingHubSeeAll;

  /// No description provided for @followingHubFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'New from partners you follow'**
  String get followingHubFeedTitle;

  /// No description provided for @followingHubFeedHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a partner to see only its listings'**
  String get followingHubFeedHint;

  /// No description provided for @followingHubAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get followingHubAll;

  /// No description provided for @followingHubOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get followingHubOpenProfile;

  /// No description provided for @followingHubSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'Based on categories you browse and save'**
  String get followingHubSuggestHint;

  /// No description provided for @followingHubOnboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow partners so you never miss new listings'**
  String get followingHubOnboardTitle;

  /// No description provided for @followingHubOnboardBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Follow on the partners below and their new listings will show up here.'**
  String get followingHubOnboardBody;

  /// No description provided for @followingHubBenefitFeed.
  ///
  /// In en, this message translates to:
  /// **'New listings from every partner in one place'**
  String get followingHubBenefitFeed;

  /// No description provided for @followingHubBenefitFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by partner in one tap'**
  String get followingHubBenefitFilter;

  /// No description provided for @followingHubBenefitVerified.
  ///
  /// In en, this message translates to:
  /// **'Only partners verified by RoundStore'**
  String get followingHubBenefitVerified;

  /// No description provided for @followingHubNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No partners to suggest yet'**
  String get followingHubNoSuggestions;

  /// No description provided for @followingHubSeeFeed.
  ///
  /// In en, this message translates to:
  /// **'See new listings from {count} partners'**
  String followingHubSeeFeed(int count);

  /// No description provided for @followingHubPostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent posts'**
  String get followingHubPostsTitle;

  /// No description provided for @followingHubPostsHint.
  ///
  /// In en, this message translates to:
  /// **'New posts from people you follow'**
  String get followingHubPostsHint;

  /// No description provided for @followingHubForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Partners for you'**
  String get followingHubForYouTitle;

  /// No description provided for @followingHubPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get followingHubPartner;

  /// No description provided for @editListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListingTitle;

  /// No description provided for @editSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get editSubmit;

  /// No description provided for @editSubmittedLive.
  ///
  /// In en, this message translates to:
  /// **'Edit submitted. Buyers keep seeing the current version until it is approved'**
  String get editSubmittedLive;

  /// No description provided for @editSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Changes saved, your listing is waiting for review again'**
  String get editSubmitted;

  /// No description provided for @editNoticeLive.
  ///
  /// In en, this message translates to:
  /// **'Buyers keep seeing the current version until your edit is approved. Boosts, Spotlight and applied discounts stay as they are.'**
  String get editNoticeLive;

  /// No description provided for @editNoticeCategoryLocked.
  ///
  /// In en, this message translates to:
  /// **'The category of an approved listing can\'t be changed.'**
  String get editNoticeCategoryLocked;

  /// No description provided for @editNoticeReview.
  ///
  /// In en, this message translates to:
  /// **'After editing, your listing is reviewed again before it shows.'**
  String get editNoticeReview;

  /// No description provided for @editRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Last time it was rejected: {reason}'**
  String editRejectedReason(String reason);

  /// No description provided for @editLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this listing for editing. Please try again.'**
  String get editLoadFailed;

  /// No description provided for @leaveEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get leaveEditTitle;

  /// No description provided for @leaveEditMessage.
  ///
  /// In en, this message translates to:
  /// **'What you just edited won\'t be saved. The listing stays as it was.'**
  String get leaveEditMessage;

  /// No description provided for @leaveEditDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get leaveEditDiscard;

  /// No description provided for @leaveEditKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get leaveEditKeep;

  /// No description provided for @accEditPending.
  ///
  /// In en, this message translates to:
  /// **'Edit waiting for review'**
  String get accEditPending;

  /// No description provided for @accEditRejected.
  ///
  /// In en, this message translates to:
  /// **'Edit rejected: {reason}'**
  String accEditRejected(String reason);

  /// No description provided for @accDiscardEdit.
  ///
  /// In en, this message translates to:
  /// **'Discard edit'**
  String get accDiscardEdit;

  /// No description provided for @accEditDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Edit discarded, the listing keeps its current version'**
  String get accEditDiscarded;

  /// No description provided for @accDiscardEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t discard the edit. Please try again.'**
  String get accDiscardEditFailed;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsFilterUnread;

  /// No description provided for @notificationsFilterListing.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get notificationsFilterListing;

  /// No description provided for @notificationsFilterWallet.
  ///
  /// In en, this message translates to:
  /// **'Point wallet'**
  String get notificationsFilterWallet;

  /// No description provided for @notificationsFilterActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get notificationsFilterActivity;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When your listings are reviewed, someone shows interest or your Points change, you\'ll see it here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this section'**
  String get notificationsEmptyFiltered;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get notificationsLoadError;

  /// No description provided for @notificationsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationsDelete;

  /// No description provided for @notificationsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationsDeleted;

  /// No description provided for @notificationsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the notification. Please try again.'**
  String get notificationsDeleteFailed;

  /// No description provided for @notifReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String notifReason(String reason);

  /// No description provided for @notifListingApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing approved successfully'**
  String get notifListingApprovedTitle;

  /// No description provided for @notifListingApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" has been approved. Take a look!'**
  String notifListingApprovedBody(String title);

  /// No description provided for @notifListingScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will go live on its scheduled date.'**
  String notifListingScheduledBody(String title);

  /// No description provided for @notifListingRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing rejected'**
  String get notifListingRejectedTitle;

  /// No description provided for @notifListingRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was not approved.'**
  String notifListingRejectedBody(String title);

  /// No description provided for @notifListingChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing needs changes'**
  String get notifListingChangesTitle;

  /// No description provided for @notifListingChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Update \"{title}\" to get it approved.'**
  String notifListingChangesBody(String title);

  /// No description provided for @notifListingRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing removed'**
  String get notifListingRemovedTitle;

  /// No description provided for @notifListingRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was removed from RoundStore.'**
  String notifListingRemovedBody(String title);

  /// No description provided for @notifEditApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit approved'**
  String get notifEditApprovedTitle;

  /// No description provided for @notifEditApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'The new version of \"{title}\" is now live.'**
  String notifEditApprovedBody(String title);

  /// No description provided for @notifEditRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit not approved'**
  String get notifEditRejectedTitle;

  /// No description provided for @notifEditRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" keeps showing its previous version.'**
  String notifEditRejectedBody(String title);

  /// No description provided for @notifListingExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing expiring soon'**
  String get notifListingExpiringTitle;

  /// No description provided for @notifListingExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" has {days} days left.'**
  String notifListingExpiringBody(String title, int days);

  /// No description provided for @notifListingExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing expired'**
  String get notifListingExpiredTitle;

  /// No description provided for @notifListingExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is no longer shown. Renew it to keep selling.'**
  String notifListingExpiredBody(String title);

  /// No description provided for @notifTopupSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Top-up successful'**
  String get notifTopupSuccessTitle;

  /// No description provided for @notifTopupSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You received {amount} Points.'**
  String notifTopupSuccessBody(int amount);

  /// No description provided for @notifTopupSuccessBonusBody.
  ///
  /// In en, this message translates to:
  /// **'You received {amount} Points (+{bonus} bonus Points).'**
  String notifTopupSuccessBonusBody(int amount, int bonus);

  /// No description provided for @notifTopupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Top-up not completed'**
  String get notifTopupFailedTitle;

  /// No description provided for @notifTopupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Order {code} was not paid. Your Points are unchanged.'**
  String notifTopupFailedBody(String code);

  /// No description provided for @notifRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Points refunded'**
  String get notifRefundTitle;

  /// No description provided for @notifRefundBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} Points were refunded to your wallet.'**
  String notifRefundBody(int amount);

  /// No description provided for @notifBonusExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Bonus Points expiring'**
  String get notifBonusExpiringTitle;

  /// No description provided for @notifBonusExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} bonus Points expire in {days} days.'**
  String notifBonusExpiringBody(int amount, int days);

  /// No description provided for @notifBoostStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing boosted'**
  String get notifBoostStartedTitle;

  /// No description provided for @notifBoostStartedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is pinned to the top for {days} days.'**
  String notifBoostStartedBody(String title, int days);

  /// No description provided for @notifBoostEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Boost ended'**
  String get notifBoostEndedTitle;

  /// No description provided for @notifBoostEndedBody.
  ///
  /// In en, this message translates to:
  /// **'The boost for \"{title}\" has ended.'**
  String notifBoostEndedBody(String title);

  /// No description provided for @notifWantedMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'New match for your wanted alert'**
  String get notifWantedMatchTitle;

  /// No description provided for @notifWantedMatchBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" matches \"{keywords}\".'**
  String notifWantedMatchBody(String title, String keywords);

  /// No description provided for @notifNewFollowerTitle.
  ///
  /// In en, this message translates to:
  /// **'New follower'**
  String get notifNewFollowerTitle;

  /// No description provided for @notifNewFollowerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} started following you.'**
  String notifNewFollowerBody(String name);

  /// No description provided for @notifFavoritedTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone likes your listing'**
  String get notifFavoritedTitle;

  /// No description provided for @notifFavoritedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} saved \"{title}\".'**
  String notifFavoritedBody(String name, String title);

  /// No description provided for @notifListingPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing is now live'**
  String get notifListingPublishedTitle;

  /// No description provided for @notifListingPublishedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" reached its scheduled date and is now visible to buyers.'**
  String notifListingPublishedBody(String title);

  /// No description provided for @notifAutoExtendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing auto-renewed'**
  String get notifAutoExtendedTitle;

  /// No description provided for @notifAutoExtendedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was renewed for {days} more days, {amount} Points deducted.'**
  String notifAutoExtendedBody(String title, int days, int amount);

  /// No description provided for @notifAutoExtendFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough Points to auto-renew'**
  String get notifAutoExtendFailedTitle;

  /// No description provided for @notifAutoExtendFailedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is about to expire but your wallet doesn\'t have enough Points to renew it. Top up to keep it visible.'**
  String notifAutoExtendFailedBody(String title);

  /// No description provided for @notifFeatureStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing is in Spotlight'**
  String get notifFeatureStartedTitle;

  /// No description provided for @notifFeatureStartedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is in the Spotlight section for {days} days.'**
  String notifFeatureStartedBody(String title, int days);

  /// No description provided for @notifFeatureEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Spotlight has ended'**
  String get notifFeatureEndedTitle;

  /// No description provided for @notifFeatureEndedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" has left the Spotlight section.'**
  String notifFeatureEndedBody(String title);

  /// No description provided for @notifRefundIncluded.
  ///
  /// In en, this message translates to:
  /// **'{amount} Points were refunded to your wallet.'**
  String notifRefundIncluded(int amount);

  /// No description provided for @notifOrderRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order rejected'**
  String get notifOrderRejectedTitle;

  /// No description provided for @notifPlanOrderRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your order for the {plan} plan was not confirmed.'**
  String notifPlanOrderRejectedBody(String plan);

  /// No description provided for @notifPromotionOrderRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} order for \"{title}\" was not confirmed.'**
  String notifPromotionOrderRejectedBody(String name, String title);

  /// No description provided for @notifPlanActivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan activated'**
  String get notifPlanActivatedTitle;

  /// No description provided for @notifPlanActivatedBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan is active until {date}.'**
  String notifPlanActivatedBody(String plan, String date);

  /// No description provided for @notifPlanExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan expiring soon'**
  String get notifPlanExpiringTitle;

  /// No description provided for @notifPlanExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan expires on {date}. Renew to keep your posting limits.'**
  String notifPlanExpiringBody(String plan, String date);

  /// No description provided for @notifPlanExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan expired'**
  String get notifPlanExpiredTitle;

  /// No description provided for @notifPlanExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan has expired and your account is back on the Personal plan. Renew to get its limits back.'**
  String notifPlanExpiredBody(String plan);

  /// No description provided for @notifPlanAutoRenewedTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan renewed automatically'**
  String get notifPlanAutoRenewedTitle;

  /// No description provided for @notifPlanAutoRenewedBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan renewed automatically and is active until {date}.'**
  String notifPlanAutoRenewedBody(String plan, String date);

  /// No description provided for @notifPlanExpiringAutoBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan renews automatically on {date}. Keep enough points in your wallet.'**
  String notifPlanExpiringAutoBody(String plan, String date);

  /// No description provided for @notifPlanRenewFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t renew your plan'**
  String get notifPlanRenewFailedTitle;

  /// No description provided for @notifPlanRenewFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your wallet was {missing} points short to renew the {plan} plan. Your account moved to the Free plan; top up and buy again to continue.'**
  String notifPlanRenewFailedBody(String plan, int missing);

  /// No description provided for @notifPlanRenewUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'The {plan} plan is no longer sold, so it wasn\'t renewed. Your account moved to the Free plan.'**
  String notifPlanRenewUnavailableBody(String plan);

  /// No description provided for @notifPosterApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Poster approved'**
  String get notifPosterApprovedTitle;

  /// No description provided for @notifPosterApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Poster \"{title}\" was approved and will appear on the home page as scheduled.'**
  String notifPosterApprovedBody(String title);

  /// No description provided for @notifPosterRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Poster rejected'**
  String get notifPosterRejectedTitle;

  /// No description provided for @notifPosterRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Poster \"{title}\" was not approved.'**
  String notifPosterRejectedBody(String title);

  /// No description provided for @notifPartnerApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'You are now a RoundStore partner'**
  String get notifPartnerApprovedTitle;

  /// No description provided for @notifPartnerApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your listings now show your partner badge and policy. You can book sponsored posters.'**
  String get notifPartnerApprovedBody;

  /// No description provided for @notifPartnerRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner application declined'**
  String get notifPartnerRejectedTitle;

  /// No description provided for @notifPartnerRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Update your documents and submit your partner application again.'**
  String get notifPartnerRejectedBody;

  /// No description provided for @creditBonusSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Bonus points and expiry'**
  String get creditBonusSheetTitle;

  /// No description provided for @creditBonusSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Bonus points are spent before paid points, the ones expiring soonest first. Unused bonus points are removed when they expire.'**
  String get creditBonusSheetHint;

  /// No description provided for @creditBonusFromTopup.
  ///
  /// In en, this message translates to:
  /// **'Top-up bonus'**
  String get creditBonusFromTopup;

  /// No description provided for @creditBonusFromRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunded points'**
  String get creditBonusFromRefund;

  /// No description provided for @creditBonusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received {date}'**
  String creditBonusReceived(String date);

  /// No description provided for @creditBonusExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String creditBonusExpiresOn(String date);

  /// No description provided for @creditBonusDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{expires today} =1{1 day left} other{{days} days left}}'**
  String creditBonusDaysLeft(int days);

  /// No description provided for @creditBonusNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get creditBonusNoExpiry;

  /// No description provided for @creditBonusEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no bonus points right now.'**
  String get creditBonusEmpty;

  /// No description provided for @creditBonusLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your bonus points. Please try again.'**
  String get creditBonusLoadError;

  /// No description provided for @creditBonusTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to see expiry dates'**
  String get creditBonusTapHint;

  /// No description provided for @notifFavoritedManyBody.
  ///
  /// In en, this message translates to:
  /// **'{name} and {others, plural, =1{1 other} other{{others} others}} saved \"{title}\".'**
  String notifFavoritedManyBody(String name, int others, String title);

  /// No description provided for @notifFollowedListingTitle.
  ///
  /// In en, this message translates to:
  /// **'New listing from someone you follow'**
  String get notifFollowedListingTitle;

  /// No description provided for @notifFollowedListingBody.
  ///
  /// In en, this message translates to:
  /// **'{name} just posted \"{title}\".'**
  String notifFollowedListingBody(String name, String title);

  /// No description provided for @notifPriceDropTitle.
  ///
  /// In en, this message translates to:
  /// **'A saved listing dropped in price'**
  String get notifPriceDropTitle;

  /// No description provided for @notifPriceDropBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" dropped from {from} to {to}.'**
  String notifPriceDropBody(String title, String from, String to);

  /// No description provided for @notifSavedSoldTitle.
  ///
  /// In en, this message translates to:
  /// **'A saved listing was sold'**
  String get notifSavedSoldTitle;

  /// No description provided for @notifSavedSoldBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" has been sold.'**
  String notifSavedSoldBody(String title);

  /// No description provided for @notifSavedExchangedTitle.
  ///
  /// In en, this message translates to:
  /// **'A saved listing was exchanged'**
  String get notifSavedExchangedTitle;

  /// No description provided for @notifSavedExchangedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" has been exchanged.'**
  String notifSavedExchangedBody(String title);

  /// No description provided for @notifPostLikedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your post got likes'**
  String get notifPostLikedTitle;

  /// No description provided for @notifPostLikedBody.
  ///
  /// In en, this message translates to:
  /// **'{others, plural, =0{{name} liked your post.} =1{{name} and 1 other liked your post.} other{{name} and {others} others liked your post.}}'**
  String notifPostLikedBody(String name, int others);

  /// No description provided for @notifCommentLikedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your comment got likes'**
  String get notifCommentLikedTitle;

  /// No description provided for @notifCommentLikedBody.
  ///
  /// In en, this message translates to:
  /// **'{others, plural, =0{{name} liked your comment.} =1{{name} and 1 other liked your comment.} other{{name} and {others} others liked your comment.}}'**
  String notifCommentLikedBody(String name, int others);

  /// No description provided for @notifPostCommentedTitle.
  ///
  /// In en, this message translates to:
  /// **'New comment on your post'**
  String get notifPostCommentedTitle;

  /// No description provided for @notifPostCommentedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} commented: \"{text}\"'**
  String notifPostCommentedBody(String name, String text);

  /// No description provided for @notifCommentRepliedTitle.
  ///
  /// In en, this message translates to:
  /// **'New reply to your comment'**
  String get notifCommentRepliedTitle;

  /// No description provided for @notifCommentRepliedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} replied: \"{text}\"'**
  String notifCommentRepliedBody(String name, String text);

  /// No description provided for @notifChatManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count} new messages)'**
  String notifChatManyTitle(String name, int count);

  /// No description provided for @feedPostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This post is no longer available.'**
  String get feedPostUnavailable;

  /// No description provided for @savedAddressesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddressesTitle;

  /// No description provided for @savedAddressRename.
  ///
  /// In en, this message translates to:
  /// **'Rename address'**
  String get savedAddressRename;

  /// No description provided for @savedAddressDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete address'**
  String get savedAddressDelete;

  /// No description provided for @savedAddressLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Give it a name so it is easy to spot next time you post'**
  String get savedAddressLabelHint;

  /// No description provided for @savedAddressLabelPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, Shop'**
  String get savedAddressLabelPlaceholder;

  /// No description provided for @savedAddressSaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get savedAddressSaveLabel;

  /// No description provided for @savedAddressDeleted.
  ///
  /// In en, this message translates to:
  /// **'Address deleted.'**
  String get savedAddressDeleted;

  /// No description provided for @savedAddressActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get savedAddressActionFailed;

  /// No description provided for @savedAddressMore.
  ///
  /// In en, this message translates to:
  /// **'Address options'**
  String get savedAddressMore;

  /// No description provided for @aiSearchingListings.
  ///
  /// In en, this message translates to:
  /// **'Searching for products…'**
  String get aiSearchingListings;

  /// No description provided for @aiReadingListings.
  ///
  /// In en, this message translates to:
  /// **'Reading product details…'**
  String get aiReadingListings;

  /// No description provided for @aiSearchingKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Looking up documents…'**
  String get aiSearchingKnowledge;

  /// No description provided for @aiReadingQuota.
  ///
  /// In en, this message translates to:
  /// **'Checking your limits…'**
  String get aiReadingQuota;

  /// No description provided for @aiPreparingDraft.
  ///
  /// In en, this message translates to:
  /// **'Preparing a draft…'**
  String get aiPreparingDraft;

  /// No description provided for @aiProcessing.
  ///
  /// In en, this message translates to:
  /// **'Working on your request…'**
  String get aiProcessing;

  /// No description provided for @aiAnswering.
  ///
  /// In en, this message translates to:
  /// **'Writing the answer…'**
  String get aiAnswering;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a violation'**
  String get reportTitle;

  /// No description provided for @reportQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with this listing?'**
  String get reportQuestion;

  /// No description provided for @reportContactHeading.
  ///
  /// In en, this message translates to:
  /// **'Contact details for RoundStore to reach you if needed'**
  String get reportContactHeading;

  /// No description provided for @reportPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Your phone number *'**
  String get reportPhoneHint;

  /// No description provided for @reportEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Your email address *'**
  String get reportEmailHint;

  /// No description provided for @reportPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number with 8–15 digits.'**
  String get reportPhoneInvalid;

  /// No description provided for @reportEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get reportEmailInvalid;

  /// No description provided for @reportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a reason.'**
  String get reportReasonRequired;

  /// No description provided for @reportSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT REPORT'**
  String get reportSubmit;

  /// No description provided for @reportSending.
  ///
  /// In en, this message translates to:
  /// **'Submitting report'**
  String get reportSending;

  /// No description provided for @reportSuccess.
  ///
  /// In en, this message translates to:
  /// **'RoundStore has received your report and will review it.'**
  String get reportSuccess;

  /// No description provided for @reportExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending report for this listing. No need to send another.'**
  String get reportExists;

  /// No description provided for @reportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This listing no longer accepts reports. Please refresh the product page.'**
  String get reportUnavailable;

  /// No description provided for @reportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm submission. Your entries are kept; check your connection and try again.'**
  String get reportSendFailed;

  /// No description provided for @reportLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again before submitting.'**
  String get reportLoginRequired;

  /// No description provided for @reportServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reporting is being updated. Please try again later.'**
  String get reportServiceUnavailable;

  /// No description provided for @reportClose.
  ///
  /// In en, this message translates to:
  /// **'Close report'**
  String get reportClose;

  /// No description provided for @reportReasonsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load report reasons. Please try again.'**
  String get reportReasonsLoadFailed;

  /// No description provided for @reportReasonsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No report reasons are currently available. Please try again later.'**
  String get reportReasonsEmpty;

  /// No description provided for @reportRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get reportRetry;

  /// No description provided for @tradeBuyerReview.
  ///
  /// In en, this message translates to:
  /// **'Rate buyer'**
  String get tradeBuyerReview;

  /// No description provided for @tradeSellerReview.
  ///
  /// In en, this message translates to:
  /// **'Rate seller'**
  String get tradeSellerReview;

  /// No description provided for @tradeNote.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get tradeNote;

  /// No description provided for @tradeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get tradeSubmit;

  /// No description provided for @tradeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tradeAll;

  /// No description provided for @tradeFromBuyer.
  ///
  /// In en, this message translates to:
  /// **'From buyers'**
  String get tradeFromBuyer;

  /// No description provided for @tradeFromSeller.
  ///
  /// In en, this message translates to:
  /// **'From sellers'**
  String get tradeFromSeller;

  /// No description provided for @tradeMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get tradeMore;

  /// No description provided for @tradeFriendly.
  ///
  /// In en, this message translates to:
  /// **'Helpful attitude'**
  String get tradeFriendly;

  /// No description provided for @tradePunctual.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get tradePunctual;

  /// No description provided for @tradeReliable.
  ///
  /// In en, this message translates to:
  /// **'Trustworthy'**
  String get tradeReliable;

  /// No description provided for @tradeAccurate.
  ///
  /// In en, this message translates to:
  /// **'As described'**
  String get tradeAccurate;

  /// No description provided for @tradeQuality.
  ///
  /// In en, this message translates to:
  /// **'Good product quality'**
  String get tradeQuality;

  /// No description provided for @tradeFairPrice.
  ///
  /// In en, this message translates to:
  /// **'Fair offer'**
  String get tradeFairPrice;

  /// No description provided for @tradeError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t complete this action. Check the transaction and try again.'**
  String get tradeError;

  /// No description provided for @offerPendingBuyer.
  ///
  /// In en, this message translates to:
  /// **'Your offer: {price} · waiting for the seller'**
  String offerPendingBuyer(String price);

  /// No description provided for @offerPendingSeller.
  ///
  /// In en, this message translates to:
  /// **'{name} offered {price}'**
  String offerPendingSeller(String name, String price);

  /// No description provided for @offerExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires {time}'**
  String offerExpiresAt(String time);

  /// No description provided for @offerAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get offerAccept;

  /// No description provided for @offerReject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get offerReject;

  /// No description provided for @offerWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get offerWithdraw;

  /// No description provided for @offerAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept the {price} offer?'**
  String offerAcceptTitle(String price);

  /// No description provided for @offerAcceptBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore records the agreement and opens reviews for both of you. The listing stays up; mark it as Sold when you run out.'**
  String get offerAcceptBody;

  /// No description provided for @offerRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline the {price} offer?'**
  String offerRejectTitle(String price);

  /// No description provided for @offerWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your {price} offer?'**
  String offerWithdrawTitle(String price);

  /// No description provided for @offerStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'The seller declined {price}. You can offer another price.'**
  String offerStatusRejected(String price);

  /// No description provided for @offerStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'The {price} offer was cancelled.'**
  String offerStatusCancelled(String price);

  /// No description provided for @offerStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'The {price} offer expired.'**
  String offerStatusExpired(String price);

  /// No description provided for @offerAcceptedStatus.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted'**
  String get offerAcceptedStatus;

  /// No description provided for @reviewAfterDealHint.
  ///
  /// In en, this message translates to:
  /// **'Leave a review after your deal.'**
  String get reviewAfterDealHint;

  /// No description provided for @chatMessageSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get chatMessageSending;

  /// No description provided for @chatReloadFile.
  ///
  /// In en, this message translates to:
  /// **'Reload file'**
  String get chatReloadFile;

  /// No description provided for @chatReloadImage.
  ///
  /// In en, this message translates to:
  /// **'Reload image'**
  String get chatReloadImage;

  /// No description provided for @chatFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is over {limit} MB.'**
  String chatFileTooLarge(int limit);

  /// No description provided for @chatPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file or address. Please try again.'**
  String get chatPickFailed;

  /// No description provided for @chatUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPEG, PNG or WebP image, or an MP4, MOV or WebM video.'**
  String get chatUnsupportedFile;

  /// No description provided for @chatUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the file. Tap send to try again.'**
  String get chatUploadFailed;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the message. Please try again.'**
  String get chatSendFailed;

  /// No description provided for @chatSendError.
  ///
  /// In en, this message translates to:
  /// **'Failed · {reason}'**
  String chatSendError(String reason);

  /// No description provided for @chatTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get chatTapToRetry;

  /// No description provided for @chatInfo.
  ///
  /// In en, this message translates to:
  /// **'Conversation info'**
  String get chatInfo;

  /// No description provided for @chatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the conversation. Try again'**
  String get chatLoadFailed;

  /// No description provided for @chatOlderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load older messages.'**
  String get chatOlderFailed;

  /// No description provided for @chatShowOlder.
  ///
  /// In en, this message translates to:
  /// **'Show earlier messages'**
  String get chatShowOlder;

  /// No description provided for @chatBlockedNotice.
  ///
  /// In en, this message translates to:
  /// **'Messaging is blocked.'**
  String get chatBlockedNotice;

  /// No description provided for @chatAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get chatAttach;

  /// No description provided for @chatAttachMedia.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos'**
  String get chatAttachMedia;

  /// No description provided for @chatSendAddress.
  ///
  /// In en, this message translates to:
  /// **'Send address'**
  String get chatSendAddress;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Message...'**
  String get chatInputHint;

  /// No description provided for @chatSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSendMessage;

  /// No description provided for @chatWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get chatWatchVideo;

  /// No description provided for @chatVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get chatVideoTitle;

  /// No description provided for @chatOpenInPlayer.
  ///
  /// In en, this message translates to:
  /// **'Open in the device player'**
  String get chatOpenInPlayer;

  /// No description provided for @chatVideoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t open this video.'**
  String get chatVideoOpenFailed;

  /// No description provided for @chatVideoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get chatVideoPlay;

  /// No description provided for @chatVideoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get chatVideoPause;

  /// No description provided for @errTradeChanged.
  ///
  /// In en, this message translates to:
  /// **'This deal has changed. Reopen the chat.'**
  String get errTradeChanged;

  /// No description provided for @errTradeForbidden.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this.'**
  String get errTradeForbidden;

  /// No description provided for @errReviewClosed.
  ///
  /// In en, this message translates to:
  /// **'The review period for this deal has ended.'**
  String get errReviewClosed;

  /// No description provided for @errReviewLocked.
  ///
  /// In en, this message translates to:
  /// **'This review is public and can no longer be edited.'**
  String get errReviewLocked;

  /// No description provided for @errInvalidReview.
  ///
  /// In en, this message translates to:
  /// **'Check the stars, comment and tags.'**
  String get errInvalidReview;

  /// No description provided for @errReplyNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t reply to this review.'**
  String get errReplyNotAllowed;

  /// No description provided for @errInvalidReply.
  ///
  /// In en, this message translates to:
  /// **'Replies must be 1–500 characters.'**
  String get errInvalidReply;

  /// No description provided for @errOfferNotFound.
  ///
  /// In en, this message translates to:
  /// **'Offer not found.'**
  String get errOfferNotFound;

  /// No description provided for @errOfferExpired.
  ///
  /// In en, this message translates to:
  /// **'This offer has expired.'**
  String get errOfferExpired;

  /// No description provided for @errOfferAgreed.
  ///
  /// In en, this message translates to:
  /// **'A price has already been agreed for this listing.'**
  String get errOfferAgreed;

  /// No description provided for @errOfferPending.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending offer. Cancel it before sending a new price.'**
  String get errOfferPending;

  /// No description provided for @errOfferLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent too many offers for this listing. Try again in 24 hours.'**
  String get errOfferLimit;

  /// No description provided for @errInvalidOffer.
  ///
  /// In en, this message translates to:
  /// **'Invalid offer price.'**
  String get errInvalidOffer;

  /// No description provided for @errOfferOwnListing.
  ///
  /// In en, this message translates to:
  /// **'You can\'t make an offer on your own listing.'**
  String get errOfferOwnListing;

  /// No description provided for @errListingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This listing is no longer available.'**
  String get errListingUnavailable;

  /// No description provided for @errStatusChange.
  ///
  /// In en, this message translates to:
  /// **'The listing status can\'t be changed this way.'**
  String get errStatusChange;

  /// No description provided for @errConversationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found.'**
  String get errConversationNotFound;

  /// No description provided for @errChatBlocked.
  ///
  /// In en, this message translates to:
  /// **'Messaging is blocked in this conversation.'**
  String get errChatBlocked;

  /// No description provided for @errInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Messages must be 1–2000 characters.'**
  String get errInvalidMessage;

  /// No description provided for @reviewOpenUntil.
  ///
  /// In en, this message translates to:
  /// **'Review before {date}'**
  String reviewOpenUntil(String date);

  /// No description provided for @reviewOtherDone.
  ///
  /// In en, this message translates to:
  /// **'{name} has reviewed you. Send yours before {date} to publish both.'**
  String reviewOtherDone(String name, String date);

  /// No description provided for @reviewWaiting.
  ///
  /// In en, this message translates to:
  /// **'Review sent. It goes public when {name} reviews or on {date}.'**
  String reviewWaiting(String name, String date);

  /// No description provided for @reviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get reviewEdit;

  /// No description provided for @reviewPublished.
  ///
  /// In en, this message translates to:
  /// **'Reviews are public'**
  String get reviewPublished;

  /// No description provided for @reviewClosed.
  ///
  /// In en, this message translates to:
  /// **'The review window has closed'**
  String get reviewClosed;

  /// No description provided for @reviewPendingPublish.
  ///
  /// In en, this message translates to:
  /// **'Not public yet'**
  String get reviewPendingPublish;

  /// No description provided for @reviewRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed for breaking the rules'**
  String get reviewRemoved;

  /// No description provided for @reviewHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Reviews stay hidden until both of you send one, or 7 days after the first. You can edit yours until then.'**
  String get reviewHiddenNote;

  /// No description provided for @reviewDeadline.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String reviewDeadline(String date);

  /// No description provided for @reviewOtherReviewed.
  ///
  /// In en, this message translates to:
  /// **'They have reviewed you'**
  String get reviewOtherReviewed;

  /// No description provided for @reviewTagCommunication.
  ///
  /// In en, this message translates to:
  /// **'Good communication'**
  String get reviewTagCommunication;

  /// No description provided for @reviewTagAsDescribed.
  ///
  /// In en, this message translates to:
  /// **'Item as described'**
  String get reviewTagAsDescribed;

  /// No description provided for @reviewTagKeptDeal.
  ///
  /// In en, this message translates to:
  /// **'Kept the deal'**
  String get reviewTagKeptDeal;

  /// No description provided for @reviewTagPaidAsAgreed.
  ///
  /// In en, this message translates to:
  /// **'Paid as agreed'**
  String get reviewTagPaidAsAgreed;

  /// No description provided for @reviewTagPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get reviewTagPolite;

  /// No description provided for @reviewReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reviewReply;

  /// No description provided for @reviewReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Public reply, can only be sent once'**
  String get reviewReplyHint;

  /// No description provided for @reviewReplyFrom.
  ///
  /// In en, this message translates to:
  /// **'Reply from {name}'**
  String reviewReplyFrom(String name);

  /// No description provided for @reviewReport.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get reviewReport;

  /// No description provided for @reviewReportFake.
  ///
  /// In en, this message translates to:
  /// **'Fake review or no real trade'**
  String get reviewReportFake;

  /// No description provided for @reviewReportPrivate.
  ///
  /// In en, this message translates to:
  /// **'Shares personal information'**
  String get reviewReportPrivate;

  /// No description provided for @reportReasonsChanged.
  ///
  /// In en, this message translates to:
  /// **'Report reasons have changed. Please review your selection.'**
  String get reportReasonsChanged;

  /// No description provided for @homeLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get homeLoadErrorBody;

  /// No description provided for @categoryDetailLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get categoryDetailLoadErrorBody;

  /// No description provided for @listingFilterSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Type of {category}'**
  String listingFilterSubcategory(String category);

  /// No description provided for @listingFilterAllSubcategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listingFilterAllSubcategories;

  /// No description provided for @listingFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get listingFilterButton;

  /// No description provided for @listingFilterSeller.
  ///
  /// In en, this message translates to:
  /// **'Posted by'**
  String get listingFilterSeller;

  /// No description provided for @listingSellerPersonal.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get listingSellerPersonal;

  /// No description provided for @listingSellerPro.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get listingSellerPro;

  /// No description provided for @listingSellerPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get listingSellerPartner;

  /// No description provided for @listingConditionWarranty.
  ///
  /// In en, this message translates to:
  /// **'Under warranty'**
  String get listingConditionWarranty;

  /// No description provided for @listingConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get listingConditionNew;

  /// No description provided for @listingConditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get listingConditionUsed;

  /// No description provided for @listingFilterAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {category}'**
  String listingFilterAllOf(String category);

  /// No description provided for @listingFilterAny.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listingFilterAny;

  /// No description provided for @categoryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get categoryPickerTitle;

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClear;

  /// No description provided for @filterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {label}'**
  String filterSearchHint(String label);

  /// No description provided for @filterPlusMax.
  ///
  /// In en, this message translates to:
  /// **'{value}+'**
  String filterPlusMax(String value);

  /// No description provided for @chatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatSent;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @offerSentToast.
  ///
  /// In en, this message translates to:
  /// **'Offer sent'**
  String get offerSentToast;

  /// No description provided for @offerSentGoToChat.
  ///
  /// In en, this message translates to:
  /// **'Go to chat'**
  String get offerSentGoToChat;

  /// No description provided for @chatTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chatTabAll;

  /// No description provided for @chatTabUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chatTabUnread;

  /// No description provided for @chatNegotiating.
  ///
  /// In en, this message translates to:
  /// **'Negotiating'**
  String get chatNegotiating;

  /// No description provided for @searchCategorySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchCategorySuggestion;

  /// No description provided for @searchSubcategorySuggestion.
  ///
  /// In en, this message translates to:
  /// **'In {parent}'**
  String searchSubcategorySuggestion(String parent);

  /// No description provided for @profAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profAbout;

  /// No description provided for @profOnRestore.
  ///
  /// In en, this message translates to:
  /// **'on RoundStore'**
  String get profOnRestore;

  /// No description provided for @profYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String profYears(int count);

  /// No description provided for @profMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String profMonths(int count);

  /// No description provided for @profDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String profDays(int count);

  /// No description provided for @profAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get profAccountDetails;

  /// No description provided for @profFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follower} other{{count} followers}}'**
  String profFollowers(int count);

  /// No description provided for @profFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following {count}'**
  String profFollowing(int count);

  /// No description provided for @profSelling.
  ///
  /// In en, this message translates to:
  /// **'{listings} for sale · {sold} sold'**
  String profSelling(int listings, int sold);

  /// No description provided for @itemDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get itemDetailsTitle;

  /// No description provided for @previewPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview & publish'**
  String get previewPublishTitle;

  /// No description provided for @createListingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get createListingNext;

  /// No description provided for @categorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a category'**
  String get categorySearchHint;

  /// No description provided for @categorySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching category'**
  String get categorySearchEmpty;

  /// No description provided for @categoryChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get categoryChange;

  /// No description provided for @listingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name your listing'**
  String get listingNameHint;

  /// No description provided for @conditionChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get conditionChoose;

  /// No description provided for @descriptionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptionalLabel;

  /// No description provided for @descriptionStoryHint.
  ///
  /// In en, this message translates to:
  /// **'Include any other details helpful to buyers. Or share about the story behind this item!'**
  String get descriptionStoryHint;

  /// No description provided for @multipleUnitsTitle.
  ///
  /// In en, this message translates to:
  /// **'I have more than one of the same item'**
  String get multipleUnitsTitle;

  /// No description provided for @multipleUnitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t mark listing as reserved when I accept an offer'**
  String get multipleUnitsSubtitle;

  /// No description provided for @priceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceSectionTitle;

  /// No description provided for @priceForSale.
  ///
  /// In en, this message translates to:
  /// **'For Sale'**
  String get priceForSale;

  /// No description provided for @priceForFree.
  ///
  /// In en, this message translates to:
  /// **'For Free'**
  String get priceForFree;

  /// No description provided for @freeThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for reducing waste and sharing joy!'**
  String get freeThanks;

  /// No description provided for @fixedPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed price'**
  String get fixedPriceTitle;

  /// No description provided for @fixedPriceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buyers can\'t make offers, they send a buy request at your listed price'**
  String get fixedPriceSubtitle;

  /// No description provided for @meetUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet-up'**
  String get meetUpTitle;

  /// No description provided for @meetUpLocationCount.
  ///
  /// In en, this message translates to:
  /// **'1 location'**
  String get meetUpLocationCount;

  /// No description provided for @meetUpYourArea.
  ///
  /// In en, this message translates to:
  /// **'Your area'**
  String get meetUpYourArea;

  /// No description provided for @meetUpOffNote.
  ///
  /// In en, this message translates to:
  /// **'You and the buyer will agree on delivery in chat.'**
  String get meetUpOffNote;

  /// No description provided for @meetUpChooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose your area'**
  String get meetUpChooseArea;

  /// No description provided for @meetUpEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get meetUpEdit;

  /// No description provided for @priceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get priceFree;

  /// No description provided for @multipleUnitsTag.
  ///
  /// In en, this message translates to:
  /// **'Multiple available'**
  String get multipleUnitsTag;

  /// No description provided for @homeTabPartner.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get homeTabPartner;

  /// No description provided for @homeTabNearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get homeTabNearMe;

  /// No description provided for @homeTabFreeItems.
  ///
  /// In en, this message translates to:
  /// **'Free items'**
  String get homeTabFreeItems;

  /// No description provided for @homeTabFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get homeTabFollowing;

  /// No description provided for @homeTabFollowingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow sellers to see their new listings here'**
  String get homeTabFollowingEmpty;

  /// No description provided for @vehicleConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get vehicleConditionNew;

  /// No description provided for @vehicleConditionNewDesc.
  ///
  /// In en, this message translates to:
  /// **'Brand new, never ridden or only test-driven.'**
  String get vehicleConditionNewDesc;

  /// No description provided for @vehicleConditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Nearly new'**
  String get vehicleConditionLikeNew;

  /// No description provided for @vehicleConditionLikeNewDesc.
  ///
  /// In en, this message translates to:
  /// **'Very low mileage, runs and looks like new.'**
  String get vehicleConditionLikeNewDesc;

  /// No description provided for @vehicleConditionUsedGood.
  ///
  /// In en, this message translates to:
  /// **'Used – good'**
  String get vehicleConditionUsedGood;

  /// No description provided for @vehicleConditionUsedGoodDesc.
  ///
  /// In en, this message translates to:
  /// **'Runs reliably with only minor wear.'**
  String get vehicleConditionUsedGoodDesc;

  /// No description provided for @vehicleConditionUsedFair.
  ///
  /// In en, this message translates to:
  /// **'Needs minor repairs'**
  String get vehicleConditionUsedFair;

  /// No description provided for @vehicleConditionUsedFairDesc.
  ///
  /// In en, this message translates to:
  /// **'Still runs; has scratches or parts due for service.'**
  String get vehicleConditionUsedFairDesc;

  /// No description provided for @vehicleConditionForParts.
  ///
  /// In en, this message translates to:
  /// **'Not running / for parts'**
  String get vehicleConditionForParts;

  /// No description provided for @vehicleConditionForPartsDesc.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t run; for restoration or parts.'**
  String get vehicleConditionForPartsDesc;

  /// No description provided for @feedAdminTag.
  ///
  /// In en, this message translates to:
  /// **'Admin RoundStore'**
  String get feedAdminTag;

  /// No description provided for @profSearchListings.
  ///
  /// In en, this message translates to:
  /// **'Search this seller\'s listings'**
  String get profSearchListings;

  /// No description provided for @profListingsSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listings match your search'**
  String get profListingsSearchEmpty;

  /// No description provided for @revOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get revOrders;

  /// No description provided for @revSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get revSortNewest;

  /// No description provided for @revSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get revSortOldest;

  /// No description provided for @revSortHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest rating'**
  String get revSortHighest;

  /// No description provided for @revSortLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest rating'**
  String get revSortLowest;

  /// No description provided for @revFromBuyer.
  ///
  /// In en, this message translates to:
  /// **'Review from buyer'**
  String get revFromBuyer;

  /// No description provided for @revFromSeller.
  ///
  /// In en, this message translates to:
  /// **'Review from seller'**
  String get revFromSeller;

  /// No description provided for @profAllListings.
  ///
  /// In en, this message translates to:
  /// **'All listings ({count})'**
  String profAllListings(int count);

  /// No description provided for @profActiveListings.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String profActiveListings(int count);

  /// No description provided for @profSoldListings.
  ///
  /// In en, this message translates to:
  /// **'Sold ({count})'**
  String profSoldListings(int count);

  /// No description provided for @profShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get profShare;

  /// No description provided for @profProfileLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Profile link copied'**
  String get profProfileLinkCopied;

  /// No description provided for @postingQuotaGroupRemaining.
  ///
  /// In en, this message translates to:
  /// **'{name}: {remaining}/{limit} submissions left · resets {resetDate}'**
  String postingQuotaGroupRemaining(
    String name,
    int remaining,
    int limit,
    String resetDate,
  );

  /// No description provided for @postingQuotaGroupUsage.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} submissions used'**
  String postingQuotaGroupUsage(int used, int limit);

  /// No description provided for @postingQuotaGroupReset.
  ///
  /// In en, this message translates to:
  /// **'Allowance resets on {date}'**
  String postingQuotaGroupReset(String date);

  /// No description provided for @postingQuotaGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'Submissions are allocated by item group monthly or quarterly. Display time starts when a listing is approved.'**
  String get postingQuotaGroupsHint;

  /// No description provided for @postingQuotaSelectAttributes.
  ///
  /// In en, this message translates to:
  /// **'Select the part type in the next step to see the correct group allowance.'**
  String get postingQuotaSelectAttributes;

  /// No description provided for @postingQuotaCycleTip.
  ///
  /// In en, this message translates to:
  /// **'Wait for the next allocation or upgrade your Business plan.'**
  String get postingQuotaCycleTip;

  /// No description provided for @postingQuotaRejectedTip.
  ///
  /// In en, this message translates to:
  /// **'Rejected listings restore their submission; listings paid with points do not use one.'**
  String get postingQuotaRejectedTip;

  /// No description provided for @postingQuotaUsagePolicy.
  ///
  /// In en, this message translates to:
  /// **'Hiding a listing or marking it sold does not restore a submission. Showing a hidden listing again uses none; reactivating an expired listing counts as a new submission.'**
  String get postingQuotaUsagePolicy;

  /// No description provided for @planGrowing.
  ///
  /// In en, this message translates to:
  /// **'Growing'**
  String get planGrowing;

  /// No description provided for @plansMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get plansMonth;

  /// No description provided for @plansYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get plansYear;

  /// No description provided for @plansYearValue.
  ///
  /// In en, this message translates to:
  /// **'Pay the price of 10 months'**
  String get plansYearValue;

  /// No description provided for @plansYearPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'points / year'**
  String get plansYearPriceUnit;

  /// No description provided for @plansMonthPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'points / month'**
  String get plansMonthPriceUnit;

  /// No description provided for @plansAllCategories.
  ///
  /// In en, this message translates to:
  /// **'Plans apply to all categories'**
  String get plansAllCategories;

  /// No description provided for @plansProfessionalDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Professional discount'**
  String plansProfessionalDiscount(int percent);

  /// No description provided for @plansFreeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get plansFreeBusiness;

  /// No description provided for @plansDowngradeError.
  ///
  /// In en, this message translates to:
  /// **'You cannot downgrade while a higher plan is active. Choose a lower plan after the current plan expires.'**
  String get plansDowngradeError;

  /// No description provided for @plansCheckoutPeriod.
  ///
  /// In en, this message translates to:
  /// **'Billing period'**
  String get plansCheckoutPeriod;

  /// No description provided for @plansCheckoutMonthly.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get plansCheckoutMonthly;

  /// No description provided for @plansCheckoutYearly.
  ///
  /// In en, this message translates to:
  /// **'12 months · pay the price of 10'**
  String get plansCheckoutYearly;

  /// No description provided for @plansDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get plansDiscountApplied;

  /// No description provided for @plansPeriodUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan is not available for the selected billing period'**
  String get plansPeriodUnavailable;

  /// No description provided for @professionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional seller'**
  String get professionalTitle;

  /// No description provided for @professionalPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Professional until {date}'**
  String professionalPaidUntil(String date);

  /// No description provided for @professionalExpiredPersonal.
  ///
  /// In en, this message translates to:
  /// **'Professional expired · Badge and benefits are hidden'**
  String get professionalExpiredPersonal;

  /// No description provided for @professionalActivate.
  ///
  /// In en, this message translates to:
  /// **'Go Professional'**
  String get professionalActivate;

  /// No description provided for @professionalRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew Professional'**
  String get professionalRenew;

  /// No description provided for @professionalManage.
  ///
  /// In en, this message translates to:
  /// **'Manage Professional'**
  String get professionalManage;

  /// No description provided for @professionalPersonalAccount.
  ///
  /// In en, this message translates to:
  /// **'You are selling as an individual'**
  String get professionalPersonalAccount;

  /// No description provided for @professionalPrepayTitle.
  ///
  /// In en, this message translates to:
  /// **'Go Professional'**
  String get professionalPrepayTitle;

  /// No description provided for @professionalMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String professionalMonthlyPrice(String price);

  /// No description provided for @professionalMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Prepaid months'**
  String get professionalMonthsLabel;

  /// No description provided for @professionalMonthsRange.
  ///
  /// In en, this message translates to:
  /// **'Choose {min} to {max} months'**
  String professionalMonthsRange(int min, int max);

  /// No description provided for @professionalStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get professionalStartsAt;

  /// No description provided for @professionalEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get professionalEndsAt;

  /// No description provided for @professionalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Professional.'**
  String get professionalLoadError;

  /// No description provided for @professionalQuoteError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the quote. Please try again.'**
  String get professionalQuoteError;

  /// No description provided for @professionalPaymentError.
  ///
  /// In en, this message translates to:
  /// **'Payment could not be completed. Please try again.'**
  String get professionalPaymentError;

  /// No description provided for @professionalInvalidMonths.
  ///
  /// In en, this message translates to:
  /// **'The number of months no longer matches the configuration. Please reload.'**
  String get professionalInvalidMonths;

  /// No description provided for @professionalPaymentDone.
  ///
  /// In en, this message translates to:
  /// **'You are now a Professional seller.'**
  String get professionalPaymentDone;

  /// No description provided for @professionalBusinessSeparate.
  ///
  /// In en, this message translates to:
  /// **'Business plans run separately from Professional. Professional sellers get 7% off Business plans, Partners get 10%.'**
  String get professionalBusinessSeparate;

  /// No description provided for @professionalQuoteRetry.
  ///
  /// In en, this message translates to:
  /// **'Reload quote'**
  String get professionalQuoteRetry;

  /// No description provided for @bumpDuration.
  ///
  /// In en, this message translates to:
  /// **'Bump {hours} hours'**
  String bumpDuration(int hours);

  /// No description provided for @spotlightExtendDays.
  ///
  /// In en, this message translates to:
  /// **'Extend by {days} days'**
  String spotlightExtendDays(int days);

  /// No description provided for @bumpSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Bump 7 days'**
  String get bumpSevenDays;

  /// No description provided for @spotlightStartDuration.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get spotlightStartDuration;

  /// No description provided for @feedProfessionalRequired.
  ///
  /// In en, this message translates to:
  /// **'You can browse, like and comment. An active Professional subscription lets you post.'**
  String get feedProfessionalRequired;

  /// No description provided for @insPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {start} – {end} (Vietnam time)'**
  String insPeriod(String start, String end);

  /// No description provided for @insPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Compared with: {start} – {end}'**
  String insPreviousPeriod(String start, String end);

  /// No description provided for @insProfessionalRequired.
  ///
  /// In en, this message translates to:
  /// **'Professional includes period analytics, search trends and Feeds performance.'**
  String get insProfessionalRequired;

  /// No description provided for @insLifetimeViews.
  ///
  /// In en, this message translates to:
  /// **'Lifetime opens per listing'**
  String get insLifetimeViews;

  /// No description provided for @insOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open} other{{count} opens}}'**
  String insOpenCount(int count);

  /// No description provided for @insAbsoluteIncrease.
  ///
  /// In en, this message translates to:
  /// **'Up {count, plural, =1{1 open} other{{count} opens}} from the previous period'**
  String insAbsoluteIncrease(int count);

  /// No description provided for @insNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not enough measured data to compare both periods.'**
  String get insNotMeasured;

  /// No description provided for @insSearchTrends.
  ///
  /// In en, this message translates to:
  /// **'Popular searches across RoundStore'**
  String get insSearchTrends;

  /// No description provided for @insSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'{count} searchers'**
  String insSearchPeople(int count);

  /// No description provided for @insGrowing.
  ///
  /// In en, this message translates to:
  /// **'Growing'**
  String get insGrowing;

  /// No description provided for @insFeedPerformance.
  ///
  /// In en, this message translates to:
  /// **'Feed performance'**
  String get insFeedPerformance;

  /// No description provided for @insFeedMetrics.
  ///
  /// In en, this message translates to:
  /// **'{reach} accounts reached · {likes} likes · {comments} comments'**
  String insFeedMetrics(int reach, int likes, int comments);

  /// No description provided for @insFeedMeasureNote.
  ///
  /// In en, this message translates to:
  /// **'Reach: distinct signed-in accounts during the period. Likes and comments: current totals.'**
  String get insFeedMeasureNote;

  /// No description provided for @insPartialPeriod.
  ///
  /// In en, this message translates to:
  /// **'This period is partially measured; figures start when collection began.'**
  String get insPartialPeriod;

  /// No description provided for @insNoData.
  ///
  /// In en, this message translates to:
  /// **'No data recorded for this period.'**
  String get insNoData;

  /// No description provided for @insAskShop.
  ///
  /// In en, this message translates to:
  /// **'Ask about my sales'**
  String get insAskShop;

  /// No description provided for @insOpenDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {views, plural, =1{1 open} other{{views} opens}}'**
  String insOpenDay(String date, int views);

  /// No description provided for @spDisabled.
  ///
  /// In en, this message translates to:
  /// **'Poster booking is paused. Approved posters keep running until they end.'**
  String get spDisabled;

  /// No description provided for @aiComposeButton.
  ///
  /// In en, this message translates to:
  /// **'Write with AI'**
  String get aiComposeButton;

  /// No description provided for @aiComposeLoading.
  ///
  /// In en, this message translates to:
  /// **'AI is looking at your photo…'**
  String get aiComposeLoading;

  /// No description provided for @aiComposeHint.
  ///
  /// In en, this message translates to:
  /// **'Your first 3 photos and your note are sent to an AI service (Google Gemini) to suggest the listing details.'**
  String get aiComposeHint;

  /// No description provided for @aiComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get aiComposeTitle;

  /// No description provided for @aiComposeNote.
  ///
  /// In en, this message translates to:
  /// **'AI can make mistakes. Check and edit the details before posting.'**
  String get aiComposeNote;

  /// No description provided for @aiComposeProhibited.
  ///
  /// In en, this message translates to:
  /// **'This item may not be allowed on RoundStore: {reason}'**
  String aiComposeProhibited(String reason);

  /// No description provided for @aiComposeApply.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get aiComposeApply;

  /// No description provided for @aiComposeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Writing with AI isn\'t available right now.'**
  String get aiComposeUnavailable;

  /// No description provided for @aiComposeFailed.
  ///
  /// In en, this message translates to:
  /// **'AI couldn\'t write a suggestion. Please try again.'**
  String get aiComposeFailed;

  /// No description provided for @aiBriefTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your item'**
  String get aiBriefTitle;

  /// No description provided for @aiBriefSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional. Add what the photos can’t show so AI can write a fuller listing.'**
  String get aiBriefSubtitle;

  /// No description provided for @aiBriefHintVehicles.
  ///
  /// In en, this message translates to:
  /// **'e.g. Honda Vision 2021, one owner, 12,000 km, new tyres'**
  String get aiBriefHintVehicles;

  /// No description provided for @aiBriefHintElectronics.
  ///
  /// In en, this message translates to:
  /// **'e.g. iPhone 13 128GB, battery 87%, original parts, light scratches on the frame'**
  String get aiBriefHintElectronics;

  /// No description provided for @aiBriefHintPets.
  ///
  /// In en, this message translates to:
  /// **'e.g. British Shorthair kitten, 4 months, 2 vaccinations, eats dry food'**
  String get aiBriefHintPets;

  /// No description provided for @aiBriefHintAppliances.
  ///
  /// In en, this message translates to:
  /// **'e.g. Panasonic double-door fridge, bought 2022, runs quietly'**
  String get aiBriefHintAppliances;

  /// No description provided for @aiBriefHintFurniture.
  ///
  /// In en, this message translates to:
  /// **'e.g. Oak table 1.2 m, used for a year, small scratch on a corner'**
  String get aiBriefHintFurniture;

  /// No description provided for @aiBriefHintFashion.
  ///
  /// In en, this message translates to:
  /// **'e.g. Uniqlo jacket size M, worn a few times, colour not faded'**
  String get aiBriefHintFashion;

  /// No description provided for @aiBriefHintDefault.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bought last year, boxed, lightly used, small scratch'**
  String get aiBriefHintDefault;

  /// No description provided for @aiBriefSubmit.
  ///
  /// In en, this message translates to:
  /// **'Write it'**
  String get aiBriefSubmit;

  /// No description provided for @aiSourcePhoto.
  ///
  /// In en, this message translates to:
  /// **'from photo'**
  String get aiSourcePhoto;

  /// No description provided for @aiSourceNote.
  ///
  /// In en, this message translates to:
  /// **'your note'**
  String get aiSourceNote;

  /// No description provided for @aiComposeManual.
  ///
  /// In en, this message translates to:
  /// **'Fill in yourself: {fields}'**
  String aiComposeManual(String fields);

  /// No description provided for @aiComposeReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces the title and description you wrote.'**
  String get aiComposeReplaceWarning;

  /// No description provided for @aiComposeNoteIgnored.
  ///
  /// In en, this message translates to:
  /// **'AI ignored your note because it looked like an instruction to the AI, and used only the photos.'**
  String get aiComposeNoteIgnored;

  /// No description provided for @aiComposeMismatch.
  ///
  /// In en, this message translates to:
  /// **'The category you chose doesn’t seem to match your photos. Please check it.'**
  String get aiComposeMismatch;

  /// No description provided for @aiComposeEmpty.
  ///
  /// In en, this message translates to:
  /// **'AI couldn’t recognise the item in your photos. Try clearer photos or add a note.'**
  String get aiComposeEmpty;

  /// No description provided for @aiComposeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Writing with AI is turned off for now.'**
  String get aiComposeDisabled;

  /// No description provided for @postingQuotaLeftShort.
  ///
  /// In en, this message translates to:
  /// **'{remaining}/{limit} left'**
  String postingQuotaLeftShort(int remaining, int limit);

  /// No description provided for @postingQuotaResetShort.
  ///
  /// In en, this message translates to:
  /// **'Resets {date}'**
  String postingQuotaResetShort(String date);

  /// No description provided for @postingQuotaFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free submissions this period'**
  String get postingQuotaFreeTitle;

  /// No description provided for @offerResultAccepted.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted'**
  String get offerResultAccepted;

  /// No description provided for @offerResultRejected.
  ///
  /// In en, this message translates to:
  /// **'Offer declined'**
  String get offerResultRejected;

  /// No description provided for @offerResultCancelled.
  ///
  /// In en, this message translates to:
  /// **'Offer cancelled'**
  String get offerResultCancelled;

  /// No description provided for @offerResultReviewUntil.
  ///
  /// In en, this message translates to:
  /// **'You can review each other until {date}'**
  String offerResultReviewUntil(String date);

  /// No description provided for @productBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get productBuy;

  /// No description provided for @buyRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a buy request?'**
  String get buyRequestTitle;

  /// No description provided for @buyRequestBody.
  ///
  /// In en, this message translates to:
  /// **'You\'d like to buy \"{title}\" for {price}. The seller needs to agree before you trade. Once they do, you can review each other.'**
  String buyRequestBody(String title, String price);

  /// No description provided for @buyRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get buyRequestSend;

  /// No description provided for @buyRequestCard.
  ///
  /// In en, this message translates to:
  /// **'I\'d like to buy'**
  String get buyRequestCard;

  /// No description provided for @buyRequestSentToast.
  ///
  /// In en, this message translates to:
  /// **'Buy request sent'**
  String get buyRequestSentToast;

  /// No description provided for @buyRequestPendingBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buy request: {price} · waiting for the seller'**
  String buyRequestPendingBuyer(String price);

  /// No description provided for @buyRequestPendingSeller.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to buy for {price}'**
  String buyRequestPendingSeller(String name, String price);

  /// No description provided for @buyRequestAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Agree to sell for {price}?'**
  String buyRequestAcceptTitle(String price);

  /// No description provided for @errFixedPrice.
  ///
  /// In en, this message translates to:
  /// **'This listing is fixed price and doesn\'t take offers.'**
  String get errFixedPrice;

  /// No description provided for @reviewNeedsDealHint.
  ///
  /// In en, this message translates to:
  /// **'You can review each other once the seller agrees.'**
  String get reviewNeedsDealHint;

  /// No description provided for @phoneRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number'**
  String get phoneRequiredTitle;

  /// No description provided for @phoneRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number before posting, messaging or making offers. It helps buyers and sellers trust each other.'**
  String get phoneRequiredBody;

  /// No description provided for @phoneRequiredLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get phoneRequiredLater;

  /// No description provided for @phoneRequiredVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get phoneRequiredVerify;

  /// No description provided for @phoneRequiredUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number in the Android app or on the website.'**
  String get phoneRequiredUnsupported;

  /// No description provided for @phoneRequiredDone.
  ///
  /// In en, this message translates to:
  /// **'Verified {phone}'**
  String phoneRequiredDone(String phone);

  /// No description provided for @professionalInvite.
  ///
  /// In en, this message translates to:
  /// **'Go Professional for the professional seller badge, a cover photo, Feeds posts and Insights.'**
  String get professionalInvite;

  /// No description provided for @professionalPrepayHint.
  ///
  /// In en, this message translates to:
  /// **'Active right after payment, no review needed. Renewing early adds the new period after the current one.'**
  String get professionalPrepayHint;

  /// No description provided for @professionalBenefitBadge.
  ///
  /// In en, this message translates to:
  /// **'Store badge next to your name on listings and your profile'**
  String get professionalBenefitBadge;

  /// No description provided for @professionalBenefitCover.
  ///
  /// In en, this message translates to:
  /// **'Cover photo on your profile'**
  String get professionalBenefitCover;

  /// No description provided for @professionalBenefitFeeds.
  ///
  /// In en, this message translates to:
  /// **'Post to Feeds'**
  String get professionalBenefitFeeds;

  /// No description provided for @professionalBenefitInsights.
  ///
  /// In en, this message translates to:
  /// **'Sales Insights'**
  String get professionalBenefitInsights;

  /// No description provided for @professionalBenefitPartner.
  ///
  /// In en, this message translates to:
  /// **'Apply to become a RoundStore Partner'**
  String get professionalBenefitPartner;

  /// No description provided for @professionalContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional seller agreement'**
  String get professionalContractTitle;

  /// No description provided for @professionalContractTerms.
  ///
  /// In en, this message translates to:
  /// **'• Sell items as described, no prohibited or counterfeit goods.\n• Reply to buyers within 24 hours and honour the listed price.\n• Fees are prepaid in points and not refunded if you stop mid-period.\n• When it expires, the badge, cover photo and Feeds posting are hidden until you renew.\n• RoundStore may revoke Professional for violations.'**
  String get professionalContractTerms;

  /// No description provided for @professionalAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Professional seller agreement'**
  String get professionalAgree;

  /// No description provided for @professionalTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the agreement before paying.'**
  String get professionalTermsRequired;

  /// No description provided for @sellerProfessionalBadge.
  ///
  /// In en, this message translates to:
  /// **'Professional seller'**
  String get sellerProfessionalBadge;

  /// No description provided for @sellerPartnerBadge.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get sellerPartnerBadge;

  /// No description provided for @spProfessionalUntil.
  ///
  /// In en, this message translates to:
  /// **'Posters must end before Professional expires ({date}).'**
  String spProfessionalUntil(String date);

  /// No description provided for @spOpensProfile.
  ///
  /// In en, this message translates to:
  /// **'Opens your profile'**
  String get spOpensProfile;

  /// No description provided for @spRefunded.
  ///
  /// In en, this message translates to:
  /// **'Poster cancelled, {price} credits refunded'**
  String spRefunded(int price);

  /// No description provided for @spOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open my profile'**
  String get spOpenProfile;

  /// No description provided for @spPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get spPackage;

  /// No description provided for @spPackagePrice.
  ///
  /// In en, this message translates to:
  /// **'{days} days · {price} credits'**
  String spPackagePrice(int days, int price);

  /// No description provided for @spScheduleLocked.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} · {days} days. The schedule and package are reserved and can\'t change; cancel (refunded) and book again to change them.'**
  String spScheduleLocked(String start, String end, int days);

  /// No description provided for @spSlotFree.
  ///
  /// In en, this message translates to:
  /// **'There\'s a home banner slot for these dates.'**
  String get spSlotFree;

  /// No description provided for @spSlotFullNext.
  ///
  /// In en, this message translates to:
  /// **'The home banner is full for these dates. Earliest free start: {date}.'**
  String spSlotFullNext(String date);

  /// No description provided for @spPickNext.
  ///
  /// In en, this message translates to:
  /// **'Use this date'**
  String get spPickNext;

  /// No description provided for @spEditPendingNote.
  ///
  /// In en, this message translates to:
  /// **'This poster is pending: you can change the image, name and link. The schedule and package stay the same.'**
  String get spEditPendingNote;

  /// No description provided for @spSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get spSave;

  /// No description provided for @spSubmitPaid.
  ///
  /// In en, this message translates to:
  /// **'Submit · {price} credits'**
  String spSubmitPaid(int price);

  /// No description provided for @spErrActive.
  ///
  /// In en, this message translates to:
  /// **'You already have the maximum posters at once. Pick other dates or cancel one.'**
  String get spErrActive;

  /// No description provided for @spErrAfterProfessional.
  ///
  /// In en, this message translates to:
  /// **'Posters must end before Professional expires ({date}). Renew Professional or pick a shorter package.'**
  String spErrAfterProfessional(String date);

  /// No description provided for @spErrAfterProfessionalShort.
  ///
  /// In en, this message translates to:
  /// **'Posters must end before Professional expires.'**
  String get spErrAfterProfessionalShort;

  /// No description provided for @spErrCredits.
  ///
  /// In en, this message translates to:
  /// **'Not enough credits for this poster. Please top up.'**
  String get spErrCredits;

  /// No description provided for @sponsoredLabel.
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get sponsoredLabel;

  /// No description provided for @partnerProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Partner'**
  String get partnerProgramTitle;

  /// No description provided for @partnerIntro.
  ///
  /// In en, this message translates to:
  /// **'Partners are Professional sellers with a Business plan (Basic or higher) who sent a business licence and committed to warranty and returns. RoundStore reviews applications within 1-2 business days.'**
  String get partnerIntro;

  /// No description provided for @partnerBenefitBadge.
  ///
  /// In en, this message translates to:
  /// **'\"Partner\" badge on listings and your profile'**
  String get partnerBenefitBadge;

  /// No description provided for @partnerBenefitPolicy.
  ///
  /// In en, this message translates to:
  /// **'Your warranty and return policy shown on every listing'**
  String get partnerBenefitPolicy;

  /// No description provided for @partnerBenefitDirectory.
  ///
  /// In en, this message translates to:
  /// **'Featured in RoundStore Partners'**
  String get partnerBenefitDirectory;

  /// No description provided for @partnerBenefitPosters.
  ///
  /// In en, this message translates to:
  /// **'Book posters on the home banner'**
  String get partnerBenefitPosters;

  /// No description provided for @partnerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your Partner status.'**
  String get partnerLoadError;

  /// No description provided for @partnerStateApproved.
  ///
  /// In en, this message translates to:
  /// **'You are a RoundStore Partner'**
  String get partnerStateApproved;

  /// No description provided for @partnerStatePending.
  ///
  /// In en, this message translates to:
  /// **'Application under review'**
  String get partnerStatePending;

  /// No description provided for @partnerStateSuspended.
  ///
  /// In en, this message translates to:
  /// **'Partner badge is hidden'**
  String get partnerStateSuspended;

  /// No description provided for @partnerStateRejected.
  ///
  /// In en, this message translates to:
  /// **'Application not approved'**
  String get partnerStateRejected;

  /// No description provided for @partnerStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Partner status expired'**
  String get partnerStateExpired;

  /// No description provided for @partnerApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Approved on {date}. Keep your warranty and return commitments to keep the badge.'**
  String partnerApprovedBody(String date);

  /// No description provided for @partnerPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Sent on {date}. You can still edit your policy while waiting.'**
  String partnerPendingBody(String date);

  /// No description provided for @partnerSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'Professional or your Business plan expired, so your Partner badge, policy and posters are hidden. Renew before {date} to restore them; after that you will need to apply again.'**
  String partnerSuspendedBody(Object date);

  /// No description provided for @partnerRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {note}\nPlease fix the details and apply again.'**
  String partnerRejectedBody(String note);

  /// No description provided for @partnerResubmitHint.
  ///
  /// In en, this message translates to:
  /// **'Please fix the details and apply again.'**
  String get partnerResubmitHint;

  /// No description provided for @partnerExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Professional or your Business plan lapsed for more than 14 days, so your Partner status ended. Apply again to return.'**
  String get partnerExpiredBody;

  /// No description provided for @partnerNeedsProfessionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional required'**
  String get partnerNeedsProfessionalTitle;

  /// No description provided for @partnerNeedsProfessionalBody.
  ///
  /// In en, this message translates to:
  /// **'Only active Professional sellers can apply to become RoundStore Partners.'**
  String get partnerNeedsProfessionalBody;

  /// No description provided for @partnerApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner application'**
  String get partnerApplicationTitle;

  /// No description provided for @partnerBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get partnerBusinessName;

  /// No description provided for @partnerBusinessNameHint.
  ///
  /// In en, this message translates to:
  /// **'Exactly as on your business licence'**
  String get partnerBusinessNameHint;

  /// No description provided for @partnerBusinessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the business name.'**
  String get partnerBusinessNameRequired;

  /// No description provided for @partnerTaxCode.
  ///
  /// In en, this message translates to:
  /// **'Tax code'**
  String get partnerTaxCode;

  /// No description provided for @partnerTaxCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'10 digits, branches add -001'**
  String get partnerTaxCodeHelper;

  /// No description provided for @partnerTaxCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Tax code is 10 digits; branches add \"-001\".'**
  String get partnerTaxCodeInvalid;

  /// No description provided for @partnerDocuments.
  ///
  /// In en, this message translates to:
  /// **'Business licence photos'**
  String get partnerDocuments;

  /// No description provided for @partnerDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'1-3 sharp photos showing all four corners. Only admins can see them.'**
  String get partnerDocumentsHint;

  /// No description provided for @partnerDocumentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one licence photo.'**
  String get partnerDocumentsRequired;

  /// No description provided for @partnerDocumentN.
  ///
  /// In en, this message translates to:
  /// **'Photo {index}'**
  String partnerDocumentN(int index);

  /// No description provided for @partnerAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get partnerAddDocument;

  /// No description provided for @partnerPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty and return policy'**
  String get partnerPolicyTitle;

  /// No description provided for @partnerPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on all your listings. Applies to faulty or not-as-described items.'**
  String get partnerPolicyHint;

  /// No description provided for @partnerWarrantyLabel.
  ///
  /// In en, this message translates to:
  /// **'Warranty (at least 3 months)'**
  String get partnerWarrantyLabel;

  /// No description provided for @partnerReturnLabel.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get partnerReturnLabel;

  /// No description provided for @partnerReturnDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String partnerReturnDays(int days);

  /// No description provided for @partnerPolicySave.
  ///
  /// In en, this message translates to:
  /// **'Save policy'**
  String get partnerPolicySave;

  /// No description provided for @partnerPolicySaved.
  ///
  /// In en, this message translates to:
  /// **'Policy saved and applied to all listings.'**
  String get partnerPolicySaved;

  /// No description provided for @partnerTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Partner commitments'**
  String get partnerTermsTitle;

  /// No description provided for @partnerTerms.
  ///
  /// In en, this message translates to:
  /// **'• Your details and business licence are genuine and valid.\n• Honour the warranty and returns policy you chose.\n• Work with RoundStore when a buyer complains.\n• No counterfeit, fake or prohibited goods.\n• Keep Professional and a Business plan (Basic or higher) active; after 14 days lapsed you must apply again.\n• RoundStore may revoke Partner status for violations.'**
  String get partnerTerms;

  /// No description provided for @partnerAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the RoundStore Partner commitments'**
  String get partnerAgree;

  /// No description provided for @partnerTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the commitments before sending.'**
  String get partnerTermsRequired;

  /// No description provided for @partnerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send application'**
  String get partnerSubmit;

  /// No description provided for @partnerSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application sent; RoundStore will review it within 1-2 business days.'**
  String get partnerSubmitted;

  /// No description provided for @partnerErrProfessional.
  ///
  /// In en, this message translates to:
  /// **'You need an active Professional subscription.'**
  String get partnerErrProfessional;

  /// No description provided for @partnerErrPending.
  ///
  /// In en, this message translates to:
  /// **'Your application is already under review.'**
  String get partnerErrPending;

  /// No description provided for @partnerErrAlready.
  ///
  /// In en, this message translates to:
  /// **'You are already a RoundStore Partner.'**
  String get partnerErrAlready;

  /// No description provided for @partnerErrRequired.
  ///
  /// In en, this message translates to:
  /// **'Only Partners can set a policy.'**
  String get partnerErrRequired;

  /// No description provided for @partnerErrDocuments.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the document photo, try another one.'**
  String get partnerErrDocuments;

  /// No description provided for @partnerErrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some details are invalid, please check.'**
  String get partnerErrInvalid;

  /// No description provided for @partnerErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send, please try again.'**
  String get partnerErrGeneric;

  /// No description provided for @sellerBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller badges'**
  String get sellerBadgesTitle;

  /// No description provided for @sellerBadgesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the badges on listings and profiles mean'**
  String get sellerBadgesSubtitle;

  /// No description provided for @sellerBadgeVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get sellerBadgeVerifiedTitle;

  /// No description provided for @sellerBadgeVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'The seller confirmed their information.'**
  String get sellerBadgeVerifiedBody;

  /// No description provided for @sellerBadgeProfessionalBody.
  ///
  /// In en, this message translates to:
  /// **'The seller accepted the Professional contract and pays monthly: profile cover, Feeds posts and listing insights.'**
  String get sellerBadgeProfessionalBody;

  /// No description provided for @sellerBadgePartnerBody.
  ///
  /// In en, this message translates to:
  /// **'A Professional seller whose business licence and tax code RoundStore approved. Their warranty and return policy shows on every listing.'**
  String get sellerBadgePartnerBody;

  /// No description provided for @sellerBadgesNote.
  ///
  /// In en, this message translates to:
  /// **'When Professional lapses the badges are hidden until the seller renews. RoundStore revokes the Partner badge if the seller breaks their commitments.'**
  String get sellerBadgesNote;

  /// No description provided for @partnerPolicyLine.
  ///
  /// In en, this message translates to:
  /// **'{months}-month warranty · {days}-day returns'**
  String partnerPolicyLine(int months, int days);

  /// No description provided for @partnerSinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Partner since {date}'**
  String partnerSinceLabel(String date);

  /// No description provided for @partnersTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Partners'**
  String get partnersTitle;

  /// No description provided for @partnersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Licensed sellers with warranty and return commitments'**
  String get partnersSubtitle;

  /// No description provided for @partnersAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get partnersAllCategories;

  /// No description provided for @partnersShowcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop by partner'**
  String get partnersShowcaseTitle;

  /// No description provided for @partnersShowcaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Picks from the most followed partners'**
  String get partnersShowcaseSubtitle;

  /// No description provided for @partnersAllProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get partnersAllProductsTitle;

  /// No description provided for @partnersAllProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From every RoundStore partner'**
  String get partnersAllProductsSubtitle;

  /// No description provided for @partnersEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every product from our partners'**
  String get partnersEndOfList;

  /// No description provided for @partnersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No partners yet'**
  String get partnersEmptyTitle;

  /// No description provided for @partnersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Professional sellers will show up here once they\'re approved as partners.'**
  String get partnersEmptyBody;

  /// No description provided for @partnersLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load RoundStore Partners'**
  String get partnersLoadErrorTitle;

  /// No description provided for @partnersFamousTitle.
  ///
  /// In en, this message translates to:
  /// **'Top partners'**
  String get partnersFamousTitle;

  /// No description provided for @partnersFamousSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The most followed and best rated'**
  String get partnersFamousSubtitle;

  /// No description provided for @partnersNewReleasesTitle.
  ///
  /// In en, this message translates to:
  /// **'New from partners'**
  String get partnersNewReleasesTitle;

  /// No description provided for @partnersNewReleasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Products partners just listed'**
  String get partnersNewReleasesSubtitle;

  /// No description provided for @partnersNewReleaseTag.
  ///
  /// In en, this message translates to:
  /// **'Just listed'**
  String get partnersNewReleaseTag;

  /// No description provided for @partnersListedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Listed today} =1{Listed yesterday} other{Listed {count} days ago}}'**
  String partnersListedDaysAgo(int count);

  /// No description provided for @partnersNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New partners'**
  String get partnersNewTitle;

  /// No description provided for @partnersNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recently approved by RoundStore'**
  String get partnersNewSubtitle;

  /// No description provided for @partnersNavFamous.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get partnersNavFamous;

  /// No description provided for @partnersNavNewReleases.
  ///
  /// In en, this message translates to:
  /// **'New listings'**
  String get partnersNavNewReleases;

  /// No description provided for @partnersNavNew.
  ///
  /// In en, this message translates to:
  /// **'New partners'**
  String get partnersNavNew;

  /// No description provided for @partnersNavShowcases.
  ///
  /// In en, this message translates to:
  /// **'By partner'**
  String get partnersNavShowcases;

  /// No description provided for @partnersNavAll.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get partnersNavAll;

  /// No description provided for @partnersFamousEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get partnersFamousEyebrow;

  /// No description provided for @partnersNewReleasesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Just listed'**
  String get partnersNewReleasesEyebrow;

  /// No description provided for @partnersNewEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Newly approved'**
  String get partnersNewEyebrow;

  /// No description provided for @partnersShowcaseEyebrow.
  ///
  /// In en, this message translates to:
  /// **'By partner'**
  String get partnersShowcaseEyebrow;

  /// No description provided for @partnersAllProductsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get partnersAllProductsEyebrow;

  /// No description provided for @partnerFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get partnerFollow;

  /// No description provided for @partnerFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get partnerFollowing;

  /// No description provided for @partnerFollowerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String partnerFollowerCount(String count);

  /// No description provided for @partnerListingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String partnerListingCount(int count);

  /// No description provided for @followPartnersTab.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get followPartnersTab;

  /// No description provided for @followPartnersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re not following any partners yet'**
  String get followPartnersEmpty;

  /// No description provided for @followPartnersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Follow RoundStore Partners to see their new listings in one place.'**
  String get followPartnersEmptyHint;

  /// No description provided for @followPartnersBrowse.
  ///
  /// In en, this message translates to:
  /// **'Explore RoundStore Partners'**
  String get followPartnersBrowse;

  /// No description provided for @followPartnersNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String followPartnersNewCount(int count);

  /// No description provided for @followPartnersFollowerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String followPartnersFollowerCount(int count);

  /// No description provided for @followPartnersFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Partners you follow'**
  String get followPartnersFeedTitle;

  /// No description provided for @followPartnersFeedCta.
  ///
  /// In en, this message translates to:
  /// **'See new listings'**
  String get followPartnersFeedCta;

  /// No description provided for @followPartnersFeedNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new listings in the last 7 days'**
  String followPartnersFeedNew(int count);

  /// No description provided for @followPartnersCount.
  ///
  /// In en, this message translates to:
  /// **'Following {count} partners'**
  String followPartnersCount(int count);

  /// No description provided for @followPartnersStripHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a partner to open their profile'**
  String get followPartnersStripHint;

  /// No description provided for @followPartnersLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest listings'**
  String get followPartnersLatest;

  /// No description provided for @followPartnersLatestHint.
  ///
  /// In en, this message translates to:
  /// **'Newly posted by the partners you follow'**
  String get followPartnersLatestHint;

  /// No description provided for @followPartnersListingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listings yet'**
  String get followPartnersListingsEmpty;

  /// No description provided for @followPartnersListingsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'The partners you follow have no active listings.'**
  String get followPartnersListingsEmptyHint;

  /// No description provided for @followPartnersEnd.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get followPartnersEnd;

  /// No description provided for @followPartnersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the partners you follow'**
  String get followPartnersLoadError;

  /// No description provided for @followPartnersFollowerCountText.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String followPartnersFollowerCountText(String count);

  /// No description provided for @partnersViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get partnersViewProfile;

  /// No description provided for @accBecomePartner.
  ///
  /// In en, this message translates to:
  /// **'Become a partner'**
  String get accBecomePartner;

  /// No description provided for @quickActionPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get quickActionPartner;

  /// No description provided for @homeQuickPartners.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Partners'**
  String get homeQuickPartners;

  /// No description provided for @homeQuickPartnersDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear warranty and returns'**
  String get homeQuickPartnersDesc;

  /// No description provided for @myReviewsWritten.
  ///
  /// In en, this message translates to:
  /// **'Written by me'**
  String get myReviewsWritten;

  /// No description provided for @myReviewsReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get myReviewsReceived;

  /// No description provided for @notifPartnerRevokedTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner status revoked'**
  String get notifPartnerRevokedTitle;

  /// No description provided for @notifPartnerRevokedBody.
  ///
  /// In en, this message translates to:
  /// **'Your partner badge was removed and your posters stopped; posters that had not run were refunded. You can apply again.'**
  String get notifPartnerRevokedBody;

  /// No description provided for @cropHintSimple.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Pinch or use the slider to zoom.'**
  String get cropHintSimple;

  /// No description provided for @accChangeProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get accChangeProfilePhoto;

  /// No description provided for @accAvatarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get accAvatarUpdated;

  /// No description provided for @accCoverUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cover photo updated'**
  String get accCoverUpdated;

  /// No description provided for @accPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get accPhotoRemoved;

  /// No description provided for @plansCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan details'**
  String get plansCompareTitle;

  /// No description provided for @plansCompareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare benefits across plans'**
  String get plansCompareSubtitle;

  /// No description provided for @plansRowQuota.
  ///
  /// In en, this message translates to:
  /// **'Listings per category group'**
  String get plansRowQuota;

  /// No description provided for @plansRowDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get plansRowDrafts;

  /// No description provided for @plansRowDisplayDays.
  ///
  /// In en, this message translates to:
  /// **'Listing display days'**
  String get plansRowDisplayDays;

  /// No description provided for @plansRowPriceMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly price'**
  String get plansRowPriceMonth;

  /// No description provided for @plansRowPriceYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly price'**
  String get plansRowPriceYear;

  /// No description provided for @promoPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Boost to reach the first page and sell faster'**
  String get promoPlaceHint;

  /// No description provided for @promoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String promoHours(int hours);

  /// No description provided for @promoExtendShort.
  ///
  /// In en, this message translates to:
  /// **'+{days} days'**
  String promoExtendShort(int days);

  /// No description provided for @promoFreeLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} free left'**
  String promoFreeLeft(int left);

  /// No description provided for @promoFreePrice.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get promoFreePrice;

  /// No description provided for @promoDiscount.
  ///
  /// In en, this message translates to:
  /// **'-{percent}%'**
  String promoDiscount(int percent);

  /// No description provided for @spotlightShort.
  ///
  /// In en, this message translates to:
  /// **'Top of the home page and its category'**
  String get spotlightShort;

  /// No description provided for @promoPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing position'**
  String get promoPlaceTitle;

  /// No description provided for @promoPlaceBubble.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String promoPlaceBubble(int page);

  /// No description provided for @promoPlaceFirst.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get promoPlaceFirst;

  /// No description provided for @promoPlaceLast.
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get promoPlaceLast;

  /// No description provided for @promoPlaceSentence.
  ///
  /// In en, this message translates to:
  /// **'Your listing is on page {page} of {pages} in {category}.'**
  String promoPlaceSentence(int page, int pages, String category);

  /// No description provided for @accTabSold.
  ///
  /// In en, this message translates to:
  /// **'SOLD ({count})'**
  String accTabSold(int count);

  /// No description provided for @accEmptySold.
  ///
  /// In en, this message translates to:
  /// **'No sold listings'**
  String get accEmptySold;

  /// No description provided for @accDesktopSelling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get accDesktopSelling;

  /// No description provided for @accDesktopPromotionsPartners.
  ///
  /// In en, this message translates to:
  /// **'Promotions & partners'**
  String get accDesktopPromotionsPartners;

  /// No description provided for @accDesktopPromotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get accDesktopPromotions;

  /// No description provided for @accDesktopWalletPlan.
  ///
  /// In en, this message translates to:
  /// **'Wallet & plan'**
  String get accDesktopWalletPlan;

  /// No description provided for @accDesktopFollowingSaved.
  ///
  /// In en, this message translates to:
  /// **'Following & saved listings'**
  String get accDesktopFollowingSaved;

  /// No description provided for @accDesktopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your profile, listings and posts'**
  String get accDesktopSubtitle;

  /// No description provided for @editProfileCoverProOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cover photos are for Professional sellers'**
  String get editProfileCoverProOnlyTitle;

  /// No description provided for @editProfileCoverProOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Regular accounts use the default cover. Go Professional to set your own.'**
  String get editProfileCoverProOnlyBody;

  /// No description provided for @editProfileAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get editProfileAddPhone;

  /// No description provided for @editProfilePhoneVerifiedCaption.
  ///
  /// In en, this message translates to:
  /// **'Buyers can call you on this number while you have listings for sale.'**
  String get editProfilePhoneVerifiedCaption;

  /// No description provided for @editProfilePhoneUnverifiedCaption.
  ///
  /// In en, this message translates to:
  /// **'Not verified. Verify to get the verified badge.'**
  String get editProfilePhoneUnverifiedCaption;

  /// No description provided for @editProfileUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get editProfileUpdate;

  /// No description provided for @editProfileVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get editProfileVerify;

  /// No description provided for @editProfileEmailChanged.
  ///
  /// In en, this message translates to:
  /// **'Email changed to {email}'**
  String editProfileEmailChanged(String email);

  /// No description provided for @editProfileProfessionalSellersOnly.
  ///
  /// In en, this message translates to:
  /// **'Professional sellers only'**
  String get editProfileProfessionalSellersOnly;

  /// No description provided for @editProfileAccountCaption.
  ///
  /// In en, this message translates to:
  /// **'This info appears on your public profile'**
  String get editProfileAccountCaption;

  /// No description provided for @editProfilePublicProfile.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get editProfilePublicProfile;

  /// No description provided for @editProfilePrivateDetails.
  ///
  /// In en, this message translates to:
  /// **'Private details'**
  String get editProfilePrivateDetails;

  /// No description provided for @editProfilePrivateCaption.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this'**
  String get editProfilePrivateCaption;

  /// No description provided for @editProfileEmailCaption.
  ///
  /// In en, this message translates to:
  /// **'Used to sign in. Changing it needs a code sent to the new email.'**
  String get editProfileEmailCaption;

  /// No description provided for @commonActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonActionFailed;

  /// No description provided for @emailChangeEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get emailChangeEnterValidEmail;

  /// No description provided for @emailChangeCodeLength.
  ///
  /// In en, this message translates to:
  /// **'The code has 6 digits.'**
  String get emailChangeCodeLength;

  /// No description provided for @emailChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get emailChangeTitle;

  /// No description provided for @emailChangeCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {email}. It expires in 5 minutes.'**
  String emailChangeCodeSent(String email);

  /// No description provided for @emailChangeIntro.
  ///
  /// In en, this message translates to:
  /// **'We will send a code to the new email. It changes only after you enter the code.'**
  String get emailChangeIntro;

  /// No description provided for @emailChangeNewEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get emailChangeNewEmail;

  /// No description provided for @emailChangeCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get emailChangeCurrentPassword;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @emailChangeSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get emailChangeSendCode;

  /// No description provided for @emailChangeUseAnotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get emailChangeUseAnotherEmail;

  /// No description provided for @commonResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String commonResendIn(int seconds);

  /// No description provided for @commonResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get commonResendCode;

  /// No description provided for @phoneVerifyErrInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'This number cannot receive a code. Check the number.'**
  String get phoneVerifyErrInvalidPhone;

  /// No description provided for @phoneVerifyErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get phoneVerifyErrTooMany;

  /// No description provided for @phoneVerifyErrWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Check the message again.'**
  String get phoneVerifyErrWrongCode;

  /// No description provided for @phoneVerifyErrExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired. Tap Resend code.'**
  String get phoneVerifyErrExpired;

  /// No description provided for @phoneVerifyErrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verification is not available here. Use the Android app or the website.'**
  String get phoneVerifyErrUnavailable;

  /// No description provided for @phoneVerifyErrTimeout.
  ///
  /// In en, this message translates to:
  /// **'Sending the code took too long. Please try again.'**
  String get phoneVerifyErrTimeout;

  /// No description provided for @phoneVerifyErrNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'The app is not allowed to send codes yet. Please try again later.'**
  String get phoneVerifyErrNotAuthorized;

  /// No description provided for @phoneVerifyErrSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code. Please try again.'**
  String get phoneVerifyErrSendFailed;

  /// No description provided for @phoneVerifyErrInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid mobile number (e.g. 901 234 567).'**
  String get phoneVerifyErrInvalidNumber;

  /// No description provided for @phoneVerifyCodeLength.
  ///
  /// In en, this message translates to:
  /// **'The code has 6 digits.'**
  String get phoneVerifyCodeLength;

  /// No description provided for @phoneVerifyAddMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Add mobile number'**
  String get phoneVerifyAddMobileNumber;

  /// No description provided for @phoneVerifyUpdateMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Update mobile number'**
  String get phoneVerifyUpdateMobileNumber;

  /// No description provided for @phoneVerifyMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneVerifyMobileNumber;

  /// No description provided for @phoneVerifyReceiveOtpThrough.
  ///
  /// In en, this message translates to:
  /// **'Receive OTP through'**
  String get phoneVerifyReceiveOtpThrough;

  /// No description provided for @phoneVerifyCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}.'**
  String phoneVerifyCodeSent(String phone);

  /// No description provided for @phoneVerifyUseAnotherNumber.
  ///
  /// In en, this message translates to:
  /// **'Use another number'**
  String get phoneVerifyUseAnotherNumber;

  /// No description provided for @phoneVerifyGetVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Get verification code'**
  String get phoneVerifyGetVerificationCode;

  /// No description provided for @phoneVerifySmsConsent.
  ///
  /// In en, this message translates to:
  /// **'By tapping \"Get verification code\", you allow RoundStore to send you an SMS message for verification.'**
  String get phoneVerifySmsConsent;

  /// No description provided for @phoneVerifyRecaptchaNotice.
  ///
  /// In en, this message translates to:
  /// **' This site is protected by reCAPTCHA and the Google Privacy Policy and Terms of Service apply.'**
  String get phoneVerifyRecaptchaNotice;

  /// No description provided for @authDesktopNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get authDesktopNeedHelp;

  /// No description provided for @authDesktopTagline.
  ///
  /// In en, this message translates to:
  /// **'Pre-loved items, easily passed on'**
  String get authDesktopTagline;

  /// No description provided for @authDesktopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy, sell and swap second-hand items near you'**
  String get authDesktopSubtitle;

  /// No description provided for @feedsDesktopShareWithCommunity.
  ///
  /// In en, this message translates to:
  /// **'Share with the community'**
  String get feedsDesktopShareWithCommunity;

  /// No description provided for @feedsDesktopShareHint.
  ///
  /// In en, this message translates to:
  /// **'Show off a find, ask for tips or tease something for sale.'**
  String get feedsDesktopShareHint;

  /// No description provided for @feedsDesktopWritePost.
  ///
  /// In en, this message translates to:
  /// **'Write a post'**
  String get feedsDesktopWritePost;

  /// No description provided for @feedsDesktopPostListing.
  ///
  /// In en, this message translates to:
  /// **'Post a listing'**
  String get feedsDesktopPostListing;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @productDetailShare.
  ///
  /// In en, this message translates to:
  /// **'Share:'**
  String get productDetailShare;

  /// No description provided for @productDetailCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get productDetailCopyLink;

  /// No description provided for @productDetailShareListing.
  ///
  /// In en, this message translates to:
  /// **'Share listing'**
  String get productDetailShareListing;

  /// No description provided for @productDetailListingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Listing link copied'**
  String get productDetailListingLinkCopied;

  /// No description provided for @notifPanelViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get notifPanelViewAll;

  /// No description provided for @policiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How offers, reviews and safe trading work on RoundStore.'**
  String get policiesSubtitle;

  /// No description provided for @policiesEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get policiesEffective;

  /// No description provided for @policiesHelpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Questions, or want to appeal a moderation decision?'**
  String get policiesHelpPrompt;

  /// No description provided for @commonHelpCentre.
  ///
  /// In en, this message translates to:
  /// **'Help centre'**
  String get commonHelpCentre;

  /// No description provided for @chatDockUnread.
  ///
  /// In en, this message translates to:
  /// **'({count} unread)'**
  String chatDockUnread(int count);

  /// No description provided for @chatDockOpenMessagesPage.
  ///
  /// In en, this message translates to:
  /// **'Open messages page'**
  String get chatDockOpenMessagesPage;

  /// No description provided for @chatDockMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get chatDockMinimize;

  /// No description provided for @chatDockWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to RoundStore chat'**
  String get chatDockWelcome;

  /// No description provided for @footerCustomerService.
  ///
  /// In en, this message translates to:
  /// **'Customer service'**
  String get footerCustomerService;

  /// No description provided for @footerTradingSafely.
  ///
  /// In en, this message translates to:
  /// **'Trading safely'**
  String get footerTradingSafely;

  /// No description provided for @footerPolicies.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get footerPolicies;

  /// No description provided for @footerOfferRules.
  ///
  /// In en, this message translates to:
  /// **'Offer rules'**
  String get footerOfferRules;

  /// No description provided for @footerReviewPolicy.
  ///
  /// In en, this message translates to:
  /// **'Review policy'**
  String get footerReviewPolicy;

  /// No description provided for @footerReporting.
  ///
  /// In en, this message translates to:
  /// **'Reporting'**
  String get footerReporting;

  /// No description provided for @footerAboutRoundstore.
  ///
  /// In en, this message translates to:
  /// **'About RoundStore'**
  String get footerAboutRoundstore;

  /// No description provided for @footerMembership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get footerMembership;

  /// No description provided for @footerPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get footerPayment;

  /// No description provided for @footerCoins.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get footerCoins;

  /// No description provided for @footerFollowUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get footerFollowUs;

  /// No description provided for @footerGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get footerGetApp;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 RoundStore. Buy, sell and swap pre-loved items.'**
  String get footerCopyright;

  /// No description provided for @headerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get headerSearch;

  /// No description provided for @areaFilterLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this area, please try again.'**
  String get areaFilterLoadError;

  /// No description provided for @areaFilterChooseProvince.
  ///
  /// In en, this message translates to:
  /// **'Choose a province'**
  String get areaFilterChooseProvince;

  /// No description provided for @areaFilterProvinceNoun.
  ///
  /// In en, this message translates to:
  /// **'province'**
  String get areaFilterProvinceNoun;

  /// No description provided for @areaFilterChooseWard.
  ///
  /// In en, this message translates to:
  /// **'Choose a ward'**
  String get areaFilterChooseWard;

  /// No description provided for @areaFilterWardNoun.
  ///
  /// In en, this message translates to:
  /// **'ward'**
  String get areaFilterWardNoun;

  /// No description provided for @areaFilterSearchNear.
  ///
  /// In en, this message translates to:
  /// **'Search near you'**
  String get areaFilterSearchNear;

  /// No description provided for @areaFilterUseMyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get areaFilterUseMyCurrentLocation;

  /// No description provided for @areaFilterSearchByArea.
  ///
  /// In en, this message translates to:
  /// **'Search by area'**
  String get areaFilterSearchByArea;

  /// No description provided for @areaFilterCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get areaFilterCouldNotLoad;

  /// No description provided for @chipFilterAreaPrefix.
  ///
  /// In en, this message translates to:
  /// **'Area: '**
  String get chipFilterAreaPrefix;

  /// No description provided for @chipFilterAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area:'**
  String get chipFilterAreaLabel;

  /// No description provided for @chipFilterMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get chipFilterMore;

  /// No description provided for @chipFilterListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get chipFilterListView;

  /// No description provided for @chipFilterGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get chipFilterGridView;

  /// No description provided for @professionalBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional account benefits'**
  String get professionalBenefitsTitle;

  /// No description provided for @professionalFitHeading.
  ///
  /// In en, this message translates to:
  /// **'A Professional account suits you if:'**
  String get professionalFitHeading;

  /// No description provided for @professionalFitResell.
  ///
  /// In en, this message translates to:
  /// **'You buy items to resell and want a steady income'**
  String get professionalFitResell;

  /// No description provided for @professionalFitNewItems.
  ///
  /// In en, this message translates to:
  /// **'You mostly sell new items, take pre-orders or sell many of the same item'**
  String get professionalFitNewItems;

  /// No description provided for @professionalFitVolume.
  ///
  /// In en, this message translates to:
  /// **'You regularly list items in large numbers'**
  String get professionalFitVolume;

  /// No description provided for @professionalFitRegistered.
  ///
  /// In en, this message translates to:
  /// **'You are a registered household business or company'**
  String get professionalFitRegistered;

  /// No description provided for @professionalFitElsewhere.
  ///
  /// In en, this message translates to:
  /// **'You also sell elsewhere, online or in your own shop'**
  String get professionalFitElsewhere;

  /// No description provided for @professionalSeeBenefits.
  ///
  /// In en, this message translates to:
  /// **'See Professional benefits'**
  String get professionalSeeBenefits;

  /// No description provided for @professionalPerkBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional seller badge'**
  String get professionalPerkBadgeTitle;

  /// No description provided for @professionalPerkBadgeBody.
  ///
  /// In en, this message translates to:
  /// **'The badge shows on your listings and profile, with your own cover photo so buyers recognise you.'**
  String get professionalPerkBadgeBody;

  /// No description provided for @professionalPerkInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Understand your buyers'**
  String get professionalPerkInsightsTitle;

  /// No description provided for @professionalPerkInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'Insights shows daily views, your most-viewed listings and what buyers search for on RoundStore.'**
  String get professionalPerkInsightsBody;

  /// No description provided for @professionalPerkReachTitle.
  ///
  /// In en, this message translates to:
  /// **'More ways to reach buyers'**
  String get professionalPerkReachTitle;

  /// No description provided for @professionalPerkReachBody.
  ///
  /// In en, this message translates to:
  /// **'Post 3 Feed posts a day (photo or video) instead of 1.'**
  String get professionalPerkReachBody;

  /// No description provided for @professionalPerkPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'A path to RoundStore Partner'**
  String get professionalPerkPartnerTitle;

  /// No description provided for @professionalPerkPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'Buy a Business plan (Basic or higher), then send your business licence and tax code to apply as a Partner.'**
  String get professionalPerkPartnerBody;

  /// No description provided for @professionalPriceLine.
  ///
  /// In en, this message translates to:
  /// **'{price}/month · prepay from {min} months'**
  String professionalPriceLine(String price, int min);

  /// No description provided for @professionalPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Pay with points. Active right away, no review needed.'**
  String get professionalPriceNote;

  /// No description provided for @professionalAgreeOnContinue.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to the {contract}.'**
  String professionalAgreeOnContinue(String contract);

  /// No description provided for @professionalAgreed.
  ///
  /// In en, this message translates to:
  /// **'You have agreed to the {contract}'**
  String professionalAgreed(String contract);

  /// No description provided for @professionalAgreeOnPay.
  ///
  /// In en, this message translates to:
  /// **'By paying, you agree to the {contract}.'**
  String professionalAgreeOnPay(String contract);

  /// No description provided for @professionalAgreeAction.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get professionalAgreeAction;

  /// No description provided for @professionalReviewContract.
  ///
  /// In en, this message translates to:
  /// **'Review and accept the agreement'**
  String get professionalReviewContract;

  /// No description provided for @professionalMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'{price}/month · choose {min} to {max} months'**
  String professionalMonthsHint(String price, int min, int max);

  /// No description provided for @professionalTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up {count} points'**
  String professionalTopUp(int count);

  /// No description provided for @professionalWalletEnough.
  ///
  /// In en, this message translates to:
  /// **'Your wallet: {available} points · {left} left after paying'**
  String professionalWalletEnough(int available, int left);

  /// No description provided for @professionalWalletShort.
  ///
  /// In en, this message translates to:
  /// **'Your wallet: {available} points · top up {missing} more'**
  String professionalWalletShort(int available, int missing);

  /// No description provided for @professionalSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}. Your badge now shows on your profile and listings.'**
  String professionalSuccessBody(String date);

  /// No description provided for @professionalStartWith.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get professionalStartWith;

  /// No description provided for @professionalStartCover.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo to your profile'**
  String get professionalStartCover;

  /// No description provided for @professionalStartInsights.
  ///
  /// In en, this message translates to:
  /// **'View your sales insights'**
  String get professionalStartInsights;

  /// No description provided for @professionalStartFeeds.
  ///
  /// In en, this message translates to:
  /// **'Write your first Feeds post'**
  String get professionalStartFeeds;

  /// No description provided for @professionalDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get professionalDone;

  /// No description provided for @helpCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Help centre'**
  String get helpCenterTitle;

  /// No description provided for @helpBreadcrumbHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get helpBreadcrumbHome;

  /// No description provided for @helpGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi there, how can RoundStore help?'**
  String get helpGreeting;

  /// No description provided for @helpMobileGreeting.
  ///
  /// In en, this message translates to:
  /// **'How can RoundStore help?'**
  String get helpMobileGreeting;

  /// No description provided for @helpHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search the guides, or send a request to our support team.'**
  String get helpHeroSubtitle;

  /// No description provided for @helpSearchHint.
  ///
  /// In en, this message translates to:
  /// **'For example: top up points, boost a listing, report a seller'**
  String get helpSearchHint;

  /// No description provided for @helpSearchHintShort.
  ///
  /// In en, this message translates to:
  /// **'Search: top up, boost…'**
  String get helpSearchHintShort;

  /// No description provided for @helpSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get helpSearchAction;

  /// No description provided for @helpPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular:'**
  String get helpPopular;

  /// No description provided for @helpPopularTopup.
  ///
  /// In en, this message translates to:
  /// **'Top up points'**
  String get helpPopularTopup;

  /// No description provided for @helpPopularBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost a listing'**
  String get helpPopularBoost;

  /// No description provided for @helpPopularReport.
  ///
  /// In en, this message translates to:
  /// **'Report a violation'**
  String get helpPopularReport;

  /// No description provided for @helpTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guide topics'**
  String get helpTopicsTitle;

  /// No description provided for @helpTopicsShort.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get helpTopicsShort;

  /// No description provided for @helpAllTopics.
  ///
  /// In en, this message translates to:
  /// **'See all topics'**
  String get helpAllTopics;

  /// No description provided for @helpTopicSafety.
  ///
  /// In en, this message translates to:
  /// **'Trading safely'**
  String get helpTopicSafety;

  /// No description provided for @helpTopicSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Meet-ups, delivery and scam signs to avoid.'**
  String get helpTopicSafetyBody;

  /// No description provided for @helpTopicListings.
  ///
  /// In en, this message translates to:
  /// **'Listing and managing items'**
  String get helpTopicListings;

  /// No description provided for @helpTopicListingsBody.
  ///
  /// In en, this message translates to:
  /// **'Post, edit and hide listings, and how long they show.'**
  String get helpTopicListingsBody;

  /// No description provided for @helpTopicOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get helpTopicOffers;

  /// No description provided for @helpTopicOffersBody.
  ///
  /// In en, this message translates to:
  /// **'Send, receive and accept price offers.'**
  String get helpTopicOffersBody;

  /// No description provided for @helpTopicReviews.
  ///
  /// In en, this message translates to:
  /// **'Two-way reviews'**
  String get helpTopicReviews;

  /// No description provided for @helpTopicReviewsBody.
  ///
  /// In en, this message translates to:
  /// **'When you can review and when reviews appear.'**
  String get helpTopicReviewsBody;

  /// No description provided for @helpTopicServices.
  ///
  /// In en, this message translates to:
  /// **'Points and paid services'**
  String get helpTopicServices;

  /// No description provided for @helpTopicServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Top-ups, boosts, Professional accounts and membership plans.'**
  String get helpTopicServicesBody;

  /// No description provided for @helpTopicReports.
  ///
  /// In en, this message translates to:
  /// **'Reports and moderation'**
  String get helpTopicReports;

  /// No description provided for @helpTopicReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Reporting listings and users, and how RoundStore handles it.'**
  String get helpTopicReportsBody;

  /// No description provided for @helpTopicConduct.
  ///
  /// In en, this message translates to:
  /// **'Content rules'**
  String get helpTopicConduct;

  /// No description provided for @helpTopicConductBody.
  ///
  /// In en, this message translates to:
  /// **'What you can and cannot post.'**
  String get helpTopicConductBody;

  /// No description provided for @helpTopicPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get helpTopicPrivacy;

  /// No description provided for @helpTopicPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Who sees your profile, chats and details.'**
  String get helpTopicPrivacyBody;

  /// No description provided for @helpTopicTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and data'**
  String get helpTopicTerms;

  /// No description provided for @helpTopicTermsBody.
  ///
  /// In en, this message translates to:
  /// **'Terms of use and the personal data policy.'**
  String get helpTopicTermsBody;

  /// No description provided for @helpNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find an answer?'**
  String get helpNotFoundTitle;

  /// No description provided for @helpNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Send a request to our support team. Replies appear below and in your notifications.'**
  String get helpNotFoundBody;

  /// No description provided for @helpSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a support request'**
  String get helpSendRequest;

  /// No description provided for @helpYourRequests.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get helpYourRequests;

  /// No description provided for @helpRequestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request} other{{count} requests}}'**
  String helpRequestCount(int count);

  /// No description provided for @helpNoRequests.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any requests yet.'**
  String get helpNoRequests;

  /// No description provided for @helpTicketsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your support requests.'**
  String get helpTicketsError;

  /// No description provided for @helpStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get helpStatusOpen;

  /// No description provided for @helpStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get helpStatusResolved;

  /// No description provided for @helpTicketReplied.
  ///
  /// In en, this message translates to:
  /// **'RoundStore replied · {date}'**
  String helpTicketReplied(String date);

  /// No description provided for @helpTicketSent.
  ///
  /// In en, this message translates to:
  /// **'Sent · {date}'**
  String helpTicketSent(String date);

  /// No description provided for @helpResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results for \"{query}\"'**
  String helpResultsTitle(String query);

  /// No description provided for @helpNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching guides. Try other words or send a support request.'**
  String get helpNoResults;

  /// No description provided for @helpSearchError.
  ///
  /// In en, this message translates to:
  /// **'Search isn\'t available right now. Please try again.'**
  String get helpSearchError;

  /// No description provided for @helpSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. RoundStore will reply under Your requests.'**
  String get helpSent;

  /// No description provided for @helpSendError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Please try again.'**
  String get helpSendError;

  /// No description provided for @helpSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get helpSubjectLabel;

  /// No description provided for @helpSubjectRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} characters'**
  String helpSubjectRange(int min, int max);

  /// No description provided for @helpContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get helpContentLabel;

  /// No description provided for @helpNoPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'RoundStore will never ask for your password or OTP. Don\'t send them here.'**
  String get helpNoPasswordWarning;

  /// No description provided for @helpSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get helpSendAction;

  /// No description provided for @helpTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Support request'**
  String get helpTicketTitle;

  /// No description provided for @helpTicketSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {time}'**
  String helpTicketSentAt(String time);

  /// No description provided for @helpTicketMissing.
  ///
  /// In en, this message translates to:
  /// **'This request couldn\'t be found.'**
  String get helpTicketMissing;

  /// No description provided for @helpTicketResolvedNote.
  ///
  /// In en, this message translates to:
  /// **'This request is resolved. Need more help? Send a new request.'**
  String get helpTicketResolvedNote;

  /// No description provided for @helpNewRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a new request'**
  String get helpNewRequest;

  /// No description provided for @helpReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Reply to RoundStore…'**
  String get helpReplyHint;

  /// No description provided for @helpYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get helpYou;

  /// No description provided for @notifSupportRepliedTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore replied to your support request'**
  String get notifSupportRepliedTitle;

  /// No description provided for @notifSupportRepliedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request \"{subject}\" has a reply. Tap to view.'**
  String notifSupportRepliedBody(String subject);

  /// No description provided for @notifSupportResolvedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request \"{subject}\" has a reply and is marked resolved.'**
  String notifSupportResolvedBody(String subject);

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and data'**
  String get legalTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTermsTitle;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal data policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsTab.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalTermsTab;

  /// No description provided for @legalPrivacyTab.
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get legalPrivacyTab;

  /// No description provided for @legalOnThisPage.
  ///
  /// In en, this message translates to:
  /// **'ON THIS PAGE'**
  String get legalOnThisPage;

  /// No description provided for @legalDataRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a data request'**
  String get legalDataRequest;

  /// No description provided for @footerTagline.
  ///
  /// In en, this message translates to:
  /// **'Buy, sell and swap pre-loved items with people near you.'**
  String get footerTagline;

  /// No description provided for @footerSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a support request'**
  String get footerSendRequest;

  /// No description provided for @footerPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Top up points via VietQR to use RoundStore services.'**
  String get footerPaymentNote;

  /// No description provided for @partnerStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step}/{total}'**
  String partnerStepOf(int step, int total);

  /// No description provided for @partnerBecomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a RoundStore Partner'**
  String get partnerBecomeTitle;

  /// No description provided for @partnerYouNeed.
  ///
  /// In en, this message translates to:
  /// **'You need:'**
  String get partnerYouNeed;

  /// No description provided for @partnerNeedProfessional.
  ///
  /// In en, this message translates to:
  /// **'An active Professional account'**
  String get partnerNeedProfessional;

  /// No description provided for @partnerProfessionalUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String partnerProfessionalUntil(String date);

  /// No description provided for @partnerNeedProfessionalMissing.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have an active Professional account yet'**
  String get partnerNeedProfessionalMissing;

  /// No description provided for @partnerNeedLicense.
  ///
  /// In en, this message translates to:
  /// **'A valid business licence (household business or company)'**
  String get partnerNeedLicense;

  /// No description provided for @partnerNeedTaxCode.
  ///
  /// In en, this message translates to:
  /// **'Your business tax code'**
  String get partnerNeedTaxCode;

  /// No description provided for @partnerNeedPolicy.
  ///
  /// In en, this message translates to:
  /// **'A warranty and returns commitment under RoundStore policy'**
  String get partnerNeedPolicy;

  /// No description provided for @partnerSeeBenefits.
  ///
  /// In en, this message translates to:
  /// **'See Partner benefits'**
  String get partnerSeeBenefits;

  /// No description provided for @partnerBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner benefits'**
  String get partnerBenefitsTitle;

  /// No description provided for @partnerPerkBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner badge'**
  String get partnerPerkBadgeTitle;

  /// No description provided for @partnerPerkBadgeBody.
  ///
  /// In en, this message translates to:
  /// **'An orange badge on all your listings and your profile, in place of the Professional seller badge.'**
  String get partnerPerkBadgeBody;

  /// No description provided for @partnerPerkPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty and returns on every listing'**
  String get partnerPerkPolicyTitle;

  /// No description provided for @partnerPerkPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Buyers see your policy straight away and feel safer. RoundStore helps when there\'s a complaint.'**
  String get partnerPerkPolicyBody;

  /// No description provided for @partnerPerkDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Listed in RoundStore Partners'**
  String get partnerPerkDirectoryTitle;

  /// No description provided for @partnerPerkDirectoryBody.
  ///
  /// In en, this message translates to:
  /// **'Buyers can find and follow you in the Partner directory.'**
  String get partnerPerkDirectoryBody;

  /// No description provided for @partnerPerkPosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Home page posters'**
  String get partnerPerkPosterTitle;

  /// No description provided for @partnerPerkPosterBody.
  ///
  /// In en, this message translates to:
  /// **'Rent a home page banner poster for 3, 7 or 14 days, paid with points.'**
  String get partnerPerkPosterBody;

  /// No description provided for @partnerFreeReview.
  ///
  /// In en, this message translates to:
  /// **'Free to apply · reviewed within 1–2 working days'**
  String get partnerFreeReview;

  /// No description provided for @partnerStart.
  ///
  /// In en, this message translates to:
  /// **'Start your application'**
  String get partnerStart;

  /// No description provided for @partnerDocumentsStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Business documents'**
  String get partnerDocumentsStepTitle;

  /// No description provided for @partnerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get partnerContinue;

  /// No description provided for @partnerPolicyStepHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to faulty or not-as-described items, not when the buyer changes their mind.'**
  String get partnerPolicyStepHint;

  /// No description provided for @partnerPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Buyers will see this on every listing'**
  String get partnerPreviewLabel;

  /// No description provided for @partnerPreviewSupport.
  ///
  /// In en, this message translates to:
  /// **'RoundStore helps resolve complaints'**
  String get partnerPreviewSupport;

  /// No description provided for @partnerSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner application sent'**
  String get partnerSentTitle;

  /// No description provided for @partnerSentBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore will review it within 1–2 working days and let you know in your notifications.'**
  String get partnerSentBody;

  /// No description provided for @partnerTimelineSent.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get partnerTimelineSent;

  /// No description provided for @partnerTimelineReview.
  ///
  /// In en, this message translates to:
  /// **'RoundStore is reviewing'**
  String get partnerTimelineReview;

  /// No description provided for @partnerTimelineReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Checking your licence and tax code'**
  String get partnerTimelineReviewBody;

  /// No description provided for @partnerTimelineResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get partnerTimelineResult;

  /// No description provided for @partnerTimelineExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected before {date}'**
  String partnerTimelineExpected(String date);

  /// No description provided for @partnerViewApplication.
  ///
  /// In en, this message translates to:
  /// **'View your application'**
  String get partnerViewApplication;

  /// No description provided for @partnerResubmit.
  ///
  /// In en, this message translates to:
  /// **'Edit and resubmit'**
  String get partnerResubmit;

  /// No description provided for @partnerStartPoster.
  ///
  /// In en, this message translates to:
  /// **'Rent a home page poster'**
  String get partnerStartPoster;

  /// No description provided for @partnerStartDirectory.
  ///
  /// In en, this message translates to:
  /// **'View RoundStore Partners'**
  String get partnerStartDirectory;

  /// No description provided for @partnerStartPolicy.
  ///
  /// In en, this message translates to:
  /// **'Edit your warranty and returns policy'**
  String get partnerStartPolicy;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authLoginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLoginWelcome;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save listings, chat and sell.'**
  String get authLoginSubtitle;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get authLoginFailed;

  /// No description provided for @authEnterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get authEnterVerificationCode;

  /// No description provided for @authProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get authProcessing;

  /// No description provided for @authVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get authVerifying;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authSending;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authRememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remembered your password?'**
  String get authRememberPassword;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a RoundStore account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One account for buying and selling.'**
  String get authRegisterSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authFullNameHint;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. minh_restore'**
  String get authUsernameHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordHint;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authConfirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your new password'**
  String get authConfirmNewPasswordHint;

  /// No description provided for @authAgreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get authAgreePrefix;

  /// No description provided for @authAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get authAgreeTerms;

  /// No description provided for @authAgreeAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get authAgreeAnd;

  /// No description provided for @authAgreePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authAgreePrivacy;

  /// No description provided for @authAcceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You need to accept the terms to continue.'**
  String get authAcceptTermsRequired;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}.'**
  String authFieldRequired(String field);

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authFullNameLength.
  ///
  /// In en, this message translates to:
  /// **'Full name must be 2–80 characters.'**
  String get authFullNameLength;

  /// No description provided for @authUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 3–30 characters: lowercase letters, numbers, dots or underscores, with at least one letter; dots can\'t be first, last or next to each other.'**
  String get authUsernameInvalid;

  /// No description provided for @authPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password must be 8–72 characters with uppercase, lowercase and a number.'**
  String get authPasswordInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get authPasswordMismatch;

  /// No description provided for @authWelcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Good stuff'**
  String get authWelcomeHeadline;

  /// No description provided for @authWelcomeHeadlineAccent.
  ///
  /// In en, this message translates to:
  /// **'finds a new home.'**
  String get authWelcomeHeadlineAccent;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy and sell pre-loved items near you. Chat and negotiate directly with sellers.'**
  String get authWelcomeSubtitle;

  /// No description provided for @authWelcomeOneAccount.
  ///
  /// In en, this message translates to:
  /// **'One account to both buy and sell.'**
  String get authWelcomeOneAccount;

  /// No description provided for @authBrowseWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Browse listings without an account ›'**
  String get authBrowseWithoutAccount;

  /// No description provided for @authHeroElectronics.
  ///
  /// In en, this message translates to:
  /// **'PHONES & ELECTRONICS'**
  String get authHeroElectronics;

  /// No description provided for @authHeroFurniture.
  ///
  /// In en, this message translates to:
  /// **'FURNITURE'**
  String get authHeroFurniture;

  /// No description provided for @authHeroChair.
  ///
  /// In en, this message translates to:
  /// **'Wooden chair'**
  String get authHeroChair;

  /// No description provided for @authHeroNegotiating.
  ///
  /// In en, this message translates to:
  /// **'1.2 km · Negotiating'**
  String get authHeroNegotiating;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email. RoundStore will send you a verification code to create a new password.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get authSendCode;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authCreateNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get authCreateNewPassword;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new, secure password for your RoundStore account.'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'• 8–72 characters with uppercase, lowercase and a number'**
  String get authPasswordRule;

  /// No description provided for @authPasswordMatchRule.
  ///
  /// In en, this message translates to:
  /// **'• Both passwords must match'**
  String get authPasswordMatchRule;

  /// No description provided for @authEmailVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get authEmailVerifiedTitle;

  /// No description provided for @authEmailVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your RoundStore account is ready. Find great deals, message sellers or post your own listings.'**
  String get authEmailVerifiedBody;

  /// No description provided for @authContinueExploring.
  ///
  /// In en, this message translates to:
  /// **'Continue exploring'**
  String get authContinueExploring;

  /// No description provided for @authEmailVerifiedNote.
  ///
  /// In en, this message translates to:
  /// **'One account for buying and selling'**
  String get authEmailVerifiedNote;

  /// No description provided for @authPasswordResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get authPasswordResetTitle;

  /// No description provided for @authPasswordResetBody.
  ///
  /// In en, this message translates to:
  /// **'You can now sign in to RoundStore with your new password.'**
  String get authPasswordResetBody;

  /// No description provided for @chatActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get chatActiveNow;

  /// No description provided for @chatNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity status yet'**
  String get chatNoActivity;

  /// No description provided for @chatActiveJustNow.
  ///
  /// In en, this message translates to:
  /// **'Active just now'**
  String get chatActiveJustNow;

  /// No description provided for @chatActiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Active 1 minute ago} other{Active {count} minutes ago}}'**
  String chatActiveMinutes(int count);

  /// No description provided for @chatActiveHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Active 1 hour ago} other{Active {count} hours ago}}'**
  String chatActiveHours(int count);

  /// No description provided for @chatActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Active 1 day ago} other{Active {count} days ago}}'**
  String chatActiveDays(int count);

  /// No description provided for @chatHideConversation.
  ///
  /// In en, this message translates to:
  /// **'Hide conversation'**
  String get chatHideConversation;

  /// No description provided for @chatBlockUser.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get chatBlockUser;

  /// No description provided for @chatUnblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock user'**
  String get chatUnblockUser;

  /// No description provided for @chatHideConfirm.
  ///
  /// In en, this message translates to:
  /// **'This conversation will be hidden from your inbox and will come back when a new message arrives.'**
  String get chatHideConfirm;

  /// No description provided for @chatBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Neither of you will be able to message the other until you unblock.'**
  String get chatBlockConfirm;

  /// No description provided for @chatUnblockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Let both of you message each other again?'**
  String get chatUnblockConfirm;

  /// No description provided for @chatSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes. Please try again.'**
  String get chatSaveFailed;

  /// No description provided for @chatReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent to RoundStore.'**
  String get chatReportSent;

  /// No description provided for @chatReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report. Check your connection, or you may already have a report pending.'**
  String get chatReportFailed;

  /// No description provided for @chatReplyAbout.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatReplyAbout;

  /// No description provided for @chatDiscussedListings.
  ///
  /// In en, this message translates to:
  /// **'Listings discussed'**
  String get chatDiscussedListings;

  /// No description provided for @chatViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get chatViewProfile;

  /// No description provided for @chatReloadMedia.
  ///
  /// In en, this message translates to:
  /// **'Reload photos and videos'**
  String get chatReloadMedia;

  /// No description provided for @chatNoMediaInConversation.
  ///
  /// In en, this message translates to:
  /// **'No photos or videos in this conversation yet.'**
  String get chatNoMediaInConversation;

  /// No description provided for @chatReloadListings.
  ///
  /// In en, this message translates to:
  /// **'Reload listings'**
  String get chatReloadListings;

  /// No description provided for @chatNoDiscussedListings.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t discussed any listings yet.'**
  String get chatNoDiscussedListings;

  /// No description provided for @chatReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatReport;

  /// No description provided for @chatReportUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get chatReportUserTitle;

  /// No description provided for @chatReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened'**
  String get chatReportDetails;

  /// No description provided for @chatSendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get chatSendReport;

  /// No description provided for @chatSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get chatSeeMore;

  /// No description provided for @chatNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No photos or videos yet.'**
  String get chatNoMedia;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQ'**
  String get supportTitle;

  /// No description provided for @supportSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search the help docs for an answer'**
  String get supportSearchLabel;

  /// No description provided for @supportSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a support request'**
  String get supportSendRequest;

  /// No description provided for @supportNewRequest.
  ///
  /// In en, this message translates to:
  /// **'Support request'**
  String get supportNewRequest;

  /// No description provided for @supportAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get supportAdmin;

  /// No description provided for @supportYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supportYou;

  /// No description provided for @supportSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject (5–160 characters)'**
  String get supportSubjectLabel;

  /// No description provided for @supportContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get supportContentLabel;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server.'**
  String get supportServerUnreachable;

  /// No description provided for @supportLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data. Sign in or try again.'**
  String get supportLoadFailed;

  /// No description provided for @supportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get supportEmpty;

  /// No description provided for @pwChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get pwChangeTitle;

  /// No description provided for @pwSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get pwSetTitle;

  /// No description provided for @pwChangeIntro.
  ///
  /// In en, this message translates to:
  /// **'After you change it, other devices signed in to your account will be signed out.'**
  String get pwChangeIntro;

  /// No description provided for @pwSetIntro.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google. Set a password to also sign in with your email. Other devices will be signed out.'**
  String get pwSetIntro;

  /// No description provided for @pwCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get pwCurrent;

  /// No description provided for @pwNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get pwNew;

  /// No description provided for @pwConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get pwConfirm;

  /// No description provided for @pwRules.
  ///
  /// In en, this message translates to:
  /// **'8-72 characters with an uppercase letter, a lowercase letter and a number.'**
  String get pwRules;

  /// No description provided for @pwCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get pwCurrentRequired;

  /// No description provided for @pwWeak.
  ///
  /// In en, this message translates to:
  /// **'Use 8-72 characters with an uppercase letter, a lowercase letter and a number.'**
  String get pwWeak;

  /// No description provided for @pwMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get pwMismatch;

  /// No description provided for @pwSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'The new password must be different from the current one.'**
  String get pwSameAsCurrent;

  /// No description provided for @pwWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong.'**
  String get pwWrongCurrent;

  /// No description provided for @pwSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get pwSubmit;

  /// No description provided for @pwChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices have been signed out.'**
  String get pwChanged;

  /// No description provided for @pwSetDone.
  ///
  /// In en, this message translates to:
  /// **'Password set. You can now sign in with your email and password.'**
  String get pwSetDone;

  /// No description provided for @pwFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change your password. Please try again.'**
  String get pwFailed;

  /// No description provided for @pwShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get pwShow;

  /// No description provided for @pwHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get pwHide;

  /// No description provided for @pwRowCaption.
  ///
  /// In en, this message translates to:
  /// **'Changing it signs out your other devices.'**
  String get pwRowCaption;

  /// No description provided for @pwRowCaptionGoogle.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google. Set a password to also sign in with your email.'**
  String get pwRowCaptionGoogle;

  /// No description provided for @pwNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get pwNotSet;

  /// No description provided for @pwRowChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get pwRowChange;

  /// No description provided for @pwRowSet.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get pwRowSet;

  /// No description provided for @authErrMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get authErrMissingFields;

  /// No description provided for @authErrInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrInvalidCredentials;

  /// No description provided for @authErrEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email before signing in.'**
  String get authErrEmailNotVerified;

  /// No description provided for @authErrAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended or disabled.'**
  String get authErrAccountDisabled;

  /// No description provided for @authErrAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available.'**
  String get authErrAccountUnavailable;

  /// No description provided for @authErrAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email.'**
  String get authErrAccountNotFound;

  /// No description provided for @authErrEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get authErrEmailTaken;

  /// No description provided for @authErrUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get authErrUsernameTaken;

  /// No description provided for @authErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrInvalidEmail;

  /// No description provided for @authErrInvalidUsername.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3-30 lowercase letters, numbers, dots or underscores, with at least one letter.'**
  String get authErrInvalidUsername;

  /// No description provided for @authErrInvalidFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name must be 2 to 80 characters.'**
  String get authErrInvalidFullName;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be 8-72 characters with an uppercase letter, a lowercase letter and a number.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get authErrPasswordRequired;

  /// No description provided for @authErrWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get authErrWrongPassword;

  /// No description provided for @authErrSamePassword.
  ///
  /// In en, this message translates to:
  /// **'The new password must be different from the current one.'**
  String get authErrSamePassword;

  /// No description provided for @authErrOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Please request a new one.'**
  String get authErrOtpExpired;

  /// No description provided for @authErrOtpAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Please request a new code.'**
  String get authErrOtpAttempts;

  /// No description provided for @authErrResetSession.
  ///
  /// In en, this message translates to:
  /// **'Your reset session has expired. Please start again.'**
  String get authErrResetSession;

  /// No description provided for @authErrAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'This account is already verified.'**
  String get authErrAlreadyVerified;

  /// No description provided for @authErrRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authErrRateLimited;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get authErrNetwork;

  /// No description provided for @phoneVerifyErrRegionBlocked.
  ///
  /// In en, this message translates to:
  /// **'SMS codes cannot be sent to this country yet. Please try again later.'**
  String get phoneVerifyErrRegionBlocked;

  /// No description provided for @phoneVerifyErrPhoneInUse.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already verified on another account.'**
  String get phoneVerifyErrPhoneInUse;

  /// No description provided for @phoneVerifyErrServer.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the number right now. Please try again later.'**
  String get phoneVerifyErrServer;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which alerts reach this device'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsGroupPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsGroupPreferences;

  /// No description provided for @settingsLanguageCurrent.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageCurrent;

  /// No description provided for @notifSettingsIntro.
  ///
  /// In en, this message translates to:
  /// **'Turning a group off only stops alerts on your device. You can still see them in the Notifications tab.'**
  String get notifSettingsIntro;

  /// No description provided for @notifSettingsDeviceOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for RoundStore on this device. Turn them on in your device settings to get alerts.'**
  String get notifSettingsDeviceOff;

  /// No description provided for @notifSettingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your change. Please try again.'**
  String get notifSettingsSaveFailed;

  /// No description provided for @notifSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your notification settings.'**
  String get notifSettingsLoadFailed;

  /// No description provided for @notifCatChat.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notifCatChat;

  /// No description provided for @notifCatChatHint.
  ///
  /// In en, this message translates to:
  /// **'New chat messages from buyers and sellers'**
  String get notifCatChatHint;

  /// No description provided for @notifCatListing.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get notifCatListing;

  /// No description provided for @notifCatListingHint.
  ///
  /// In en, this message translates to:
  /// **'Approvals, rejections, expiry and renewals'**
  String get notifCatListingHint;

  /// No description provided for @notifCatActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get notifCatActivity;

  /// No description provided for @notifCatActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Offers, reviews, saved listings and matching alerts'**
  String get notifCatActivityHint;

  /// No description provided for @notifCatWallet.
  ///
  /// In en, this message translates to:
  /// **'Coins and plans'**
  String get notifCatWallet;

  /// No description provided for @notifCatWalletHint.
  ///
  /// In en, this message translates to:
  /// **'Top-ups, boosts, plans and Partner status'**
  String get notifCatWalletHint;

  /// No description provided for @notifCatSystem.
  ///
  /// In en, this message translates to:
  /// **'From RoundStore'**
  String get notifCatSystem;

  /// No description provided for @notifCatSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Support replies and announcements'**
  String get notifCatSystemHint;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @accGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accGroupAccount;

  /// No description provided for @accGroupSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved and reviews'**
  String get accGroupSaved;

  /// No description provided for @accGroupPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan and partners'**
  String get accGroupPlan;

  /// No description provided for @accGroupSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get accGroupSupport;

  /// No description provided for @accEditProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Profile, email, phone and password'**
  String get accEditProfileHint;

  /// No description provided for @editProfileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get editProfileAddress;

  /// No description provided for @editProfileAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get editProfileAddAddress;

  /// No description provided for @editProfileAddressCaption.
  ///
  /// In en, this message translates to:
  /// **'Your home or shop address. Only you can see it.'**
  String get editProfileAddressCaption;

  /// No description provided for @editProfileAddressSaved.
  ///
  /// In en, this message translates to:
  /// **'Address saved'**
  String get editProfileAddressSaved;

  /// No description provided for @accLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accLanguage;

  /// No description provided for @editProfileAddressSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your address'**
  String get editProfileAddressSheetTitle;

  /// No description provided for @editProfileAddressPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your address is not shown on your public profile or your listings.'**
  String get editProfileAddressPrivacyNote;

  /// No description provided for @feedVideoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add video'**
  String get feedVideoAdd;

  /// No description provided for @feedVideoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get feedVideoRemove;

  /// No description provided for @feedVideoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get feedVideoPlay;

  /// No description provided for @feedVideoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get feedVideoPause;

  /// No description provided for @feedVideoMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get feedVideoMute;

  /// No description provided for @feedVideoUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get feedVideoUnmute;

  /// No description provided for @feedMediaLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} photos or videos per post.'**
  String feedMediaLimit(int count);

  /// No description provided for @feedVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not play video. Retry'**
  String get feedVideoUnavailable;

  /// No description provided for @feedVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Video must be 100 MB or smaller.'**
  String get feedVideoTooLarge;

  /// No description provided for @feedVideoTooLong.
  ///
  /// In en, this message translates to:
  /// **'Video must be no longer than 60 seconds.'**
  String get feedVideoTooLong;

  /// No description provided for @feedVideoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the video. Check the MP4, MOV or WebM file and retry.'**
  String get feedVideoUploadError;

  /// No description provided for @feedVideoNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and retry.'**
  String get feedVideoNetworkError;

  /// No description provided for @feedVideoPickError.
  ///
  /// In en, this message translates to:
  /// **'Could not pick the video. Please try again.'**
  String get feedVideoPickError;

  /// No description provided for @feedVideoSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected video'**
  String get feedVideoSelected;

  /// No description provided for @feedVideoLimits.
  ///
  /// In en, this message translates to:
  /// **'Up to 60 seconds, 100 MB · MP4, MOV, WebM'**
  String get feedVideoLimits;

  /// No description provided for @feedDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve posted {count} posts today. Come back tomorrow.'**
  String feedDailyLimit(int count);

  /// No description provided for @displayDaysExtendLater.
  ///
  /// In en, this message translates to:
  /// **'Need more time? Extend by 15 or 30 days from My listings, as often as you like.'**
  String get displayDaysExtendLater;

  /// No description provided for @displayDaysPlanDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Business plan discount applied'**
  String displayDaysPlanDiscount(int percent);

  /// No description provided for @extendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This category has no extension price yet. Please try again later.'**
  String get extendUnavailable;

  /// No description provided for @partnerNeedBusiness.
  ///
  /// In en, this message translates to:
  /// **'An active paid Business plan (Basic or higher)'**
  String get partnerNeedBusiness;

  /// No description provided for @partnerNeedBusinessMissing.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have an active paid Business plan'**
  String get partnerNeedBusinessMissing;

  /// No description provided for @plansRowServiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount on extra listings, bumps, extra display days and Spotlight'**
  String get plansRowServiceDiscount;

  /// No description provided for @accTabExpired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED ({count})'**
  String accTabExpired(int count);

  /// No description provided for @accTabDraft.
  ///
  /// In en, this message translates to:
  /// **'DRAFTS ({count})'**
  String accTabDraft(int count);

  /// No description provided for @accEmptyExpired.
  ///
  /// In en, this message translates to:
  /// **'No expired listings'**
  String get accEmptyExpired;

  /// No description provided for @accEmptyDraft.
  ///
  /// In en, this message translates to:
  /// **'No drafts yet'**
  String get accEmptyDraft;

  /// No description provided for @accContinueDraft.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get accContinueDraft;

  /// No description provided for @plansPayMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get plansPayMethod;

  /// No description provided for @plansPayWithCredits.
  ///
  /// In en, this message translates to:
  /// **'Points in wallet'**
  String get plansPayWithCredits;

  /// No description provided for @plansPayWithQr.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer (QR)'**
  String get plansPayWithQr;

  /// No description provided for @plansPayWithQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan with your banking app; the plan activates as soon as the payment arrives.'**
  String get plansPayWithQrHint;

  /// No description provided for @plansPayQrAction.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String plansPayQrAction(String amount);

  /// No description provided for @plansQrSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan activated'**
  String get plansQrSuccessTitle;

  /// No description provided for @plansQrSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Payment received, your plan is now active.'**
  String get plansQrSuccessBody;

  /// No description provided for @accMarkedSold.
  ///
  /// In en, this message translates to:
  /// **'Moved to the Sold tab'**
  String get accMarkedSold;

  /// No description provided for @accMarkSoldFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark it as sold, please try again'**
  String get accMarkSoldFailed;

  /// No description provided for @accDeleteListing.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accDeleteListing;

  /// No description provided for @accDeleteListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this listing?'**
  String get accDeleteListingTitle;

  /// No description provided for @accDeleteListingBody.
  ///
  /// In en, this message translates to:
  /// **'The listing disappears from your listings and from search. Chats about it stay. This can\'t be undone.'**
  String get accDeleteListingBody;

  /// No description provided for @accListingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Listing deleted'**
  String get accListingDeleted;

  /// No description provided for @accDeleteListingFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the listing, please try again'**
  String get accDeleteListingFailed;

  /// No description provided for @promoBoostLead.
  ///
  /// In en, this message translates to:
  /// **'Moves your listing back to the top of its category like a new post, so more people see it.'**
  String get promoBoostLead;

  /// No description provided for @promoSpotlightLead.
  ///
  /// In en, this message translates to:
  /// **'Keeps your listing in a featured spot on the home page and at the top of its category.'**
  String get promoSpotlightLead;

  /// No description provided for @promoBoostDesc.
  ///
  /// In en, this message translates to:
  /// **'Your listing goes to the top of its category for the time you pick.'**
  String get promoBoostDesc;

  /// No description provided for @promoFromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String promoFromPrice(String price);

  /// No description provided for @promoTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get promoTotal;

  /// No description provided for @promoWalletLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} left in your wallet'**
  String promoWalletLeft(String left);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
