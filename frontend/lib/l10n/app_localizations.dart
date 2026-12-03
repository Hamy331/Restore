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

  /// No description provided for @sellerPartnerInfo.
  ///
  /// In en, this message translates to:
  /// **'This shop is approved by RoundStore. Ask the shop about warranty and returns for this listing.'**
  String get sellerPartnerInfo;

  /// No description provided for @sellerGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get sellerGotIt;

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

  /// No description provided for @listingCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get listingCall;

  /// No description provided for @listingShowPhone.
  ///
  /// In en, this message translates to:
  /// **'Show phone number'**
  String get listingShowPhone;

  /// No description provided for @listingCallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dial this number manually:'**
  String get listingCallUnavailable;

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
  /// **'Add text or a photo before posting.'**
  String get feedRequired;

  /// No description provided for @feedDraftLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to 2,000 characters'**
  String get feedDraftLimit;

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

  /// No description provided for @feedCloseImage.
  ///
  /// In en, this message translates to:
  /// **'Close image'**
  String get feedCloseImage;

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

  /// No description provided for @accChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get accChangeAvatar;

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

  /// No description provided for @accCreateStore.
  ///
  /// In en, this message translates to:
  /// **'Become a Shop'**
  String get accCreateStore;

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

  /// No description provided for @accStores.
  ///
  /// In en, this message translates to:
  /// **'Stores / brand pages'**
  String get accStores;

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

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'RoundStore'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login to your Account'**
  String get loginTitle;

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

  /// No description provided for @orSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Or sign in with'**
  String get orSignInWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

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

  /// No description provided for @deviceNotSupportedDesc.
  ///
  /// In en, this message translates to:
  /// **'The RoundStore application is currently designed and optimized exclusively for mobile handheld experiences.'**
  String get deviceNotSupportedDesc;

  /// No description provided for @loginSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Successfully logged into the system.'**
  String get loginSuccessMsg;

  /// No description provided for @loginErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get loginErrorMsg;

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

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {year}'**
  String memberSince(String year);

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @activeListings.
  ///
  /// In en, this message translates to:
  /// **'Active listings'**
  String get activeListings;

  /// No description provided for @soldListings.
  ///
  /// In en, this message translates to:
  /// **'Sold listings'**
  String get soldListings;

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

  /// No description provided for @addressArea.
  ///
  /// In en, this message translates to:
  /// **'Address / Area'**
  String get addressArea;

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

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String newCount(int count);

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @changeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get changeAvatar;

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

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthday;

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

  /// No description provided for @district1Hcm.
  ///
  /// In en, this message translates to:
  /// **'District 1, Ho Chi Minh City'**
  String get district1Hcm;

  /// No description provided for @thuDucHcm.
  ///
  /// In en, this message translates to:
  /// **'Thu Duc, Ho Chi Minh City'**
  String get thuDucHcm;

  /// No description provided for @district3Hcm.
  ///
  /// In en, this message translates to:
  /// **'District 3, Ho Chi Minh City'**
  String get district3Hcm;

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

  /// No description provided for @receiveNotifications.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications'**
  String get receiveNotifications;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help / Support'**
  String get helpSupport;

  /// No description provided for @termsPolicies.
  ///
  /// In en, this message translates to:
  /// **'Terms & policies'**
  String get termsPolicies;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved listings'**
  String savedCount(int count);

  /// No description provided for @tapHeartToRemove.
  ///
  /// In en, this message translates to:
  /// **'Tap ♡ to remove'**
  String get tapHeartToRemove;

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

  /// No description provided for @exploreProducts.
  ///
  /// In en, this message translates to:
  /// **'Explore products'**
  String get exploreProducts;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @newMessageDescription.
  ///
  /// In en, this message translates to:
  /// **'Minh Anh sent another photo of the Canon AE-1.'**
  String get newMessageDescription;

  /// No description provided for @newOffer.
  ///
  /// In en, this message translates to:
  /// **'New price offer'**
  String get newOffer;

  /// No description provided for @newOfferDescription.
  ///
  /// In en, this message translates to:
  /// **'There is a 2,200,000 đ offer for the Canon AE-1 listing.'**
  String get newOfferDescription;

  /// No description provided for @offerResponse.
  ///
  /// In en, this message translates to:
  /// **'Offer response'**
  String get offerResponse;

  /// No description provided for @offerResponseDescription.
  ///
  /// In en, this message translates to:
  /// **'Minh Anh proposed another price: 2,300,000 đ.'**
  String get offerResponseDescription;

  /// No description provided for @listingApproved.
  ///
  /// In en, this message translates to:
  /// **'Listing approved'**
  String get listingApproved;

  /// No description provided for @listingApprovedDescription.
  ///
  /// In en, this message translates to:
  /// **'The vintage brass desk lamp listing is now visible.'**
  String get listingApprovedDescription;

  /// No description provided for @listingNeedsEdit.
  ///
  /// In en, this message translates to:
  /// **'Listing needs changes'**
  String get listingNeedsEdit;

  /// No description provided for @listingNeedsEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Please add photos to the oak chair listing.'**
  String get listingNeedsEditDescription;

  /// No description provided for @listingSavedNotification.
  ///
  /// In en, this message translates to:
  /// **'Your listing was saved'**
  String get listingSavedNotification;

  /// No description provided for @listingSavedDescription.
  ///
  /// In en, this message translates to:
  /// **'3 people saved your Canon AE-1 listing.'**
  String get listingSavedDescription;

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

  /// No description provided for @sellerArea.
  ///
  /// In en, this message translates to:
  /// **'District 1, Ho Chi Minh City'**
  String get sellerArea;

  /// No description provided for @sellerMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since 2022'**
  String get sellerMemberSince;

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'★ 4.9'**
  String get ratingValue;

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

  /// No description provided for @viewListings.
  ///
  /// In en, this message translates to:
  /// **'View listings'**
  String get viewListings;

  /// No description provided for @listingCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} listings ›'**
  String listingCountShort(int count);

  /// No description provided for @reportSeller.
  ///
  /// In en, this message translates to:
  /// **'Report seller'**
  String get reportSeller;

  /// No description provided for @sellerRatingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller ratings'**
  String get sellerRatingsTitle;

  /// No description provided for @communityReviews.
  ///
  /// In en, this message translates to:
  /// **'Community reviews'**
  String get communityReviews;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewCount(int count);

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @leaveReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Write review'**
  String get leaveReviewTitle;

  /// No description provided for @sellerRoleArea.
  ///
  /// In en, this message translates to:
  /// **'Seller · District 1, HCMC'**
  String get sellerRoleArea;

  /// No description provided for @reviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'How would you rate the seller?'**
  String get reviewQuestion;

  /// No description provided for @starSelection.
  ///
  /// In en, this message translates to:
  /// **'{count} stars · {label}'**
  String starSelection(int count, String label);

  /// No description provided for @veryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get veryGood;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @optionalReview.
  ///
  /// In en, this message translates to:
  /// **'Review (optional)'**
  String get optionalReview;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Share your exchange experience...'**
  String get reviewHint;

  /// No description provided for @reviewGuidance.
  ///
  /// In en, this message translates to:
  /// **'Reviews help the community understand sellers. Please share your exchange experience.'**
  String get reviewGuidance;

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

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'Report reason'**
  String get reportReason;

  /// No description provided for @inappropriateContent.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get inappropriateContent;

  /// No description provided for @suspectedFraud.
  ///
  /// In en, this message translates to:
  /// **'Suspected fraud'**
  String get suspectedFraud;

  /// No description provided for @prohibitedProduct.
  ///
  /// In en, this message translates to:
  /// **'Prohibited product'**
  String get prohibitedProduct;

  /// No description provided for @misleadingInformation.
  ///
  /// In en, this message translates to:
  /// **'Misleading information'**
  String get misleadingInformation;

  /// No description provided for @spam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get spam;

  /// No description provided for @otherReason.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get otherReason;

  /// No description provided for @optionalDescription.
  ///
  /// In en, this message translates to:
  /// **'Additional description (optional)'**
  String get optionalDescription;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add information to help us review...'**
  String get reportDescriptionHint;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @reportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get reportSuccessTitle;

  /// No description provided for @reportSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Thank you for helping keep RoundStore safe. Our moderation team will review this content.'**
  String get reportSuccessDescription;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @reportedListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Canon AE-1 camera + 50mm lens'**
  String get reportedListingTitle;

  /// No description provided for @reportedListingMeta.
  ///
  /// In en, this message translates to:
  /// **'Listing by Minh Anh · District 1'**
  String get reportedListingMeta;

  /// No description provided for @aiSampleCameraQuery.
  ///
  /// In en, this message translates to:
  /// **'Find a film camera under 4 million'**
  String get aiSampleCameraQuery;

  /// No description provided for @aiSampleGamingQuery.
  ///
  /// In en, this message translates to:
  /// **'Find a gaming laptop under 15 million'**
  String get aiSampleGamingQuery;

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

  /// No description provided for @aiEmptyStateMenu.
  ///
  /// In en, this message translates to:
  /// **'View empty state'**
  String get aiEmptyStateMenu;

  /// No description provided for @aiErrorStateMenu.
  ///
  /// In en, this message translates to:
  /// **'View error state'**
  String get aiErrorStateMenu;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about products, price, area...'**
  String get aiInputHint;

  /// No description provided for @askRestoreAi.
  ///
  /// In en, this message translates to:
  /// **'Ask RoundStore AI'**
  String get askRestoreAi;

  /// No description provided for @aiIntro.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need. AI will find and compare suitable RoundStore listings.'**
  String get aiIntro;

  /// No description provided for @quickPrompts.
  ///
  /// In en, this message translates to:
  /// **'Quick prompts'**
  String get quickPrompts;

  /// No description provided for @sellerOwnsListings.
  ///
  /// In en, this message translates to:
  /// **'Listings belong to sellers'**
  String get sellerOwnsListings;

  /// No description provided for @sellerOwnsListingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Open a listing and contact the seller directly when interested.'**
  String get sellerOwnsListingsDescription;

  /// No description provided for @continueConversation.
  ///
  /// In en, this message translates to:
  /// **'You can continue asking in the same conversation'**
  String get continueConversation;

  /// No description provided for @continueConversationTips.
  ///
  /// In en, this message translates to:
  /// **'• Limit price and area\n• Choose brand or condition\n• Compare listing information'**
  String get continueConversationTips;

  /// No description provided for @aiDefaultQuery.
  ///
  /// In en, this message translates to:
  /// **'Find a film camera under 4 million in HCMC'**
  String get aiDefaultQuery;

  /// No description provided for @aiResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'I found 2 matching film camera listings. Open either listing to see more.'**
  String get aiResultsMessage;

  /// No description provided for @aiFilteredMessage.
  ///
  /// In en, this message translates to:
  /// **'I updated the results using your new request.'**
  String get aiFilteredMessage;

  /// No description provided for @matchingListingsDemo.
  ///
  /// In en, this message translates to:
  /// **'MATCHING LISTINGS · DEMO DATA'**
  String get matchingListingsDemo;

  /// No description provided for @canonListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Canon AE-1 + 50mm lens'**
  String get canonListingTitle;

  /// No description provided for @canonPrice.
  ///
  /// In en, this message translates to:
  /// **'2,450,000 đ'**
  String get canonPrice;

  /// No description provided for @canonLocationTime.
  ///
  /// In en, this message translates to:
  /// **'District 1 · 2 hours ago'**
  String get canonLocationTime;

  /// No description provided for @nikonListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nikon FM2 camera'**
  String get nikonListingTitle;

  /// No description provided for @nikonPrice.
  ///
  /// In en, this message translates to:
  /// **'3,800,000 đ'**
  String get nikonPrice;

  /// No description provided for @nikonLocationTime.
  ///
  /// In en, this message translates to:
  /// **'District 10 · Yesterday'**
  String get nikonLocationTime;

  /// No description provided for @sellerDataCaveat.
  ///
  /// In en, this message translates to:
  /// **'Price and condition are based on seller-provided information.'**
  String get sellerDataCaveat;

  /// No description provided for @youCanAskNext.
  ///
  /// In en, this message translates to:
  /// **'You can ask next:'**
  String get youCanAskNext;

  /// No description provided for @canonOnly.
  ///
  /// In en, this message translates to:
  /// **'Canon only'**
  String get canonOnly;

  /// No description provided for @compareTheseTwo.
  ///
  /// In en, this message translates to:
  /// **'Compare these two'**
  String get compareTheseTwo;

  /// No description provided for @comparisonMessage.
  ///
  /// In en, this message translates to:
  /// **'I compared the information in these two RoundStore listings.'**
  String get comparisonMessage;

  /// No description provided for @canonVsNikon.
  ///
  /// In en, this message translates to:
  /// **'Canon AE-1 and Nikon FM2'**
  String get canonVsNikon;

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

  /// No description provided for @goodCondition.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get goodCondition;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @twoHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'2 hours ago'**
  String get twoHoursAgo;

  /// No description provided for @sellerInfoOnly.
  ///
  /// In en, this message translates to:
  /// **'Based only on information provided by sellers.'**
  String get sellerInfoOnly;

  /// No description provided for @viewCanon.
  ///
  /// In en, this message translates to:
  /// **'View Canon →'**
  String get viewCanon;

  /// No description provided for @viewNikon.
  ///
  /// In en, this message translates to:
  /// **'View Nikon →'**
  String get viewNikon;

  /// No description provided for @aiEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching listings'**
  String get aiEmptyTitle;

  /// No description provided for @aiEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try a wider area, a higher price range, or a shorter product description.'**
  String get aiEmptyDescription;

  /// No description provided for @adjustRequest.
  ///
  /// In en, this message translates to:
  /// **'Adjust request'**
  String get adjustRequest;

  /// No description provided for @aiErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to answer right now'**
  String get aiErrorTitle;

  /// No description provided for @aiErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Your conversation is preserved. You can retry without entering it again.'**
  String get aiErrorDescription;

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

  /// No description provided for @featureApiPending.
  ///
  /// In en, this message translates to:
  /// **'{action} will be connected in the API phase.'**
  String featureApiPending(String action);

  /// No description provided for @createListing.
  ///
  /// In en, this message translates to:
  /// **'Create listing'**
  String get createListing;

  /// No description provided for @editListing.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListing;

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

  /// No description provided for @stepCount.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String stepCount(int current, int total);

  /// No description provided for @productPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'Product photos · {count}/10'**
  String productPhotosCount(int count);

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @firstPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'The first photo is the cover · Hold and drag to reorder'**
  String get firstPhotoHint;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @electronicsCamera.
  ///
  /// In en, this message translates to:
  /// **'Electronics › Camera'**
  String get electronicsCamera;

  /// No description provided for @newCondition.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newCondition;

  /// No description provided for @usedCondition.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get usedCondition;

  /// No description provided for @photoTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: clear photos from multiple angles make your listing more trustworthy.'**
  String get photoTip;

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

  /// No description provided for @contactPreference.
  ///
  /// In en, this message translates to:
  /// **'Preferred contact'**
  String get contactPreference;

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

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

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

  /// No description provided for @boostListing.
  ///
  /// In en, this message translates to:
  /// **'Boost listing'**
  String get boostListing;

  /// No description provided for @boostVisibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Increase visibility'**
  String get boostVisibilityTitle;

  /// No description provided for @boostVisibilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Your listing is prioritized during the selected period. This does not guarantee a buyer.'**
  String get boostVisibilityDescription;

  /// No description provided for @selectBoostDuration.
  ///
  /// In en, this message translates to:
  /// **'Choose boost duration'**
  String get selectBoostDuration;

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

  /// No description provided for @visible24Hours.
  ///
  /// In en, this message translates to:
  /// **'Priority visibility for 24 hours'**
  String get visible24Hours;

  /// No description provided for @visible3Days.
  ///
  /// In en, this message translates to:
  /// **'Continuous priority visibility for 3 days'**
  String get visible3Days;

  /// No description provided for @visible7Days.
  ///
  /// In en, this message translates to:
  /// **'Continuous priority visibility for 7 days'**
  String get visible7Days;

  /// No description provided for @boostPrice24.
  ///
  /// In en, this message translates to:
  /// **'19,000 đ'**
  String get boostPrice24;

  /// No description provided for @boostPrice3Days.
  ///
  /// In en, this message translates to:
  /// **'49,000 đ'**
  String get boostPrice3Days;

  /// No description provided for @boostPrice7Days.
  ///
  /// In en, this message translates to:
  /// **'99,000 đ'**
  String get boostPrice7Days;

  /// No description provided for @boostDemoPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Demo service price · official pricing will be confirmed later.'**
  String get boostDemoPriceNote;

  /// No description provided for @confirmPromotionService.
  ///
  /// In en, this message translates to:
  /// **'Confirm promotion service'**
  String get confirmPromotionService;

  /// No description provided for @currentListing.
  ///
  /// In en, this message translates to:
  /// **'Current listing'**
  String get currentListing;

  /// No description provided for @listingVisibilityStatus.
  ///
  /// In en, this message translates to:
  /// **'Visible · Current listing'**
  String get listingVisibilityStatus;

  /// No description provided for @boostPackage.
  ///
  /// In en, this message translates to:
  /// **'Boost package'**
  String get boostPackage;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get serviceFee;

  /// No description provided for @totalServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Total service fee'**
  String get totalServiceFee;

  /// No description provided for @threeDays.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get threeDays;

  /// No description provided for @seventyTwoHours.
  ///
  /// In en, this message translates to:
  /// **'72 hours'**
  String get seventyTwoHours;

  /// No description provided for @restoreServiceFee.
  ///
  /// In en, this message translates to:
  /// **'RoundStore service fee'**
  String get restoreServiceFee;

  /// No description provided for @boostServiceBoundary.
  ///
  /// In en, this message translates to:
  /// **'You are paying to promote your listing, not paying for the product. RoundStore does not collect buyer-seller payments.'**
  String get boostServiceBoundary;

  /// No description provided for @continuePayment.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get continuePayment;

  /// No description provided for @servicePayment.
  ///
  /// In en, this message translates to:
  /// **'Service payment'**
  String get servicePayment;

  /// No description provided for @vnpay.
  ///
  /// In en, this message translates to:
  /// **'VNPay'**
  String get vnpay;

  /// No description provided for @vnpayDescription.
  ///
  /// In en, this message translates to:
  /// **'Pay the listing promotion fee through VNPay'**
  String get vnpayDescription;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get confirmPayment;

  /// No description provided for @paymentResult.
  ///
  /// In en, this message translates to:
  /// **'Payment result'**
  String get paymentResult;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paymentSuccess;

  /// No description provided for @boostActivatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your listing was boosted successfully'**
  String get boostActivatedDescription;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get transactionDetails;

  /// No description provided for @transactionCode.
  ///
  /// In en, this message translates to:
  /// **'Transaction code'**
  String get transactionCode;

  /// No description provided for @transactionCodeValue.
  ///
  /// In en, this message translates to:
  /// **'RST-BST-260925-0842'**
  String get transactionCodeValue;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @boostPeriod.
  ///
  /// In en, this message translates to:
  /// **'Boost period'**
  String get boostPeriod;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @viewListing.
  ///
  /// In en, this message translates to:
  /// **'View listing'**
  String get viewListing;

  /// No description provided for @backToManageListings.
  ///
  /// In en, this message translates to:
  /// **'Back to manage listings'**
  String get backToManageListings;

  /// No description provided for @activeBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost active'**
  String get activeBoost;

  /// No description provided for @activeBoostDescription.
  ///
  /// In en, this message translates to:
  /// **'This listing is being prioritized until the promotion ends.'**
  String get activeBoostDescription;

  /// No description provided for @expiredBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost expired'**
  String get expiredBoost;

  /// No description provided for @expiredBoostDescription.
  ///
  /// In en, this message translates to:
  /// **'The promotion ended. Your listing remains publicly visible.'**
  String get expiredBoostDescription;

  /// No description provided for @boostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Boost unavailable'**
  String get boostUnavailable;

  /// No description provided for @boostUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Only active, approved listings can be boosted.'**
  String get boostUnavailableDescription;

  /// No description provided for @boostAgain.
  ///
  /// In en, this message translates to:
  /// **'Boost again'**
  String get boostAgain;

  /// No description provided for @boostPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get boostPaymentFailed;

  /// No description provided for @boostPaymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled'**
  String get boostPaymentCancelled;

  /// No description provided for @boostPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment verification pending'**
  String get boostPaymentPending;

  /// No description provided for @tryPaymentAgain.
  ///
  /// In en, this message translates to:
  /// **'Try payment again'**
  String get tryPaymentAgain;

  /// No description provided for @manageListings.
  ///
  /// In en, this message translates to:
  /// **'Manage listings'**
  String get manageListings;

  /// No description provided for @feedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Feeds'**
  String get feedsTitle;

  /// No description provided for @feedsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Feeds are coming soon'**
  String get feedsComingSoon;

  /// No description provided for @newListing.
  ///
  /// In en, this message translates to:
  /// **'New listing'**
  String get newListing;

  /// No description provided for @visibleStatus.
  ///
  /// In en, this message translates to:
  /// **'Visible'**
  String get visibleStatus;

  /// No description provided for @pendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingStatus;

  /// No description provided for @hiddenStatus.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenStatus;

  /// No description provided for @soldStatus.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldStatus;

  /// No description provided for @listingStatusCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {status}'**
  String listingStatusCount(int count, String status);

  /// No description provided for @hideListing.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideListing;

  /// No description provided for @markAsSold.
  ///
  /// In en, this message translates to:
  /// **'Mark as sold'**
  String get markAsSold;

  /// No description provided for @deleteListing.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteListing;

  /// No description provided for @showAgain.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get showAgain;

  /// No description provided for @pendingStatusNote.
  ///
  /// In en, this message translates to:
  /// **'This listing is being reviewed before it becomes visible.'**
  String get pendingStatusNote;

  /// No description provided for @hiddenStatusNote.
  ///
  /// In en, this message translates to:
  /// **'This listing is hidden and buyers cannot find it in search results.'**
  String get hiddenStatusNote;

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

  /// No description provided for @markSoldDescription.
  ///
  /// In en, this message translates to:
  /// **'The listing will no longer be available to buyers.'**
  String get markSoldDescription;

  /// No description provided for @platformNoOrderPayment.
  ///
  /// In en, this message translates to:
  /// **'This action does not create an order or transaction. RoundStore does not process payment.'**
  String get platformNoOrderPayment;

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

  /// No description provided for @listingDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing details'**
  String get listingDetailTitle;

  /// No description provided for @galleryPosition.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String galleryPosition(int current, int total);

  /// No description provided for @listingLocationMeta.
  ///
  /// In en, this message translates to:
  /// **'⌖ District 1, Ho Chi Minh City · Posted 2 hours ago'**
  String get listingLocationMeta;

  /// No description provided for @usedGoodCondition.
  ///
  /// In en, this message translates to:
  /// **'Used · Good condition'**
  String get usedGoodCondition;

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Product description'**
  String get productDescription;

  /// No description provided for @canonDescription.
  ///
  /// In en, this message translates to:
  /// **'Canon AE-1 works well with an accurate light meter. Includes an FD 50mm f/1.8 lens, strap, and leather case. Available to inspect in District 1.'**
  String get canonDescription;

  /// No description provided for @sellerRatingMeta.
  ///
  /// In en, this message translates to:
  /// **'★ 4.9 · 48 ratings · Quick response'**
  String get sellerRatingMeta;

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

  /// No description provided for @categoryElectronicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronicsTitle;

  /// No description provided for @categoryElectronicsDesc.
  ///
  /// In en, this message translates to:
  /// **'Laptops, Cameras, Headphones,...'**
  String get categoryElectronicsDesc;

  /// No description provided for @categoryVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get categoryVehiclesTitle;

  /// No description provided for @categoryVehiclesDesc.
  ///
  /// In en, this message translates to:
  /// **'Motorbikes, Bicycles, Cars, Parts,...'**
  String get categoryVehiclesDesc;

  /// No description provided for @categoryFashionTitle.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get categoryFashionTitle;

  /// No description provided for @categoryFashionDesc.
  ///
  /// In en, this message translates to:
  /// **'Clothes, Shoes, Bags,...'**
  String get categoryFashionDesc;

  /// No description provided for @categoryHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get categoryHomeTitle;

  /// No description provided for @categoryHomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Furniture, Lighting, Kitchenware, Decor,...'**
  String get categoryHomeDesc;

  /// No description provided for @step1Title.
  ///
  /// In en, this message translates to:
  /// **'Photos & Product'**
  String get step1Title;

  /// No description provided for @productPhotosInfo.
  ///
  /// In en, this message translates to:
  /// **'Product photos · {count}/10'**
  String productPhotosInfo(int count);

  /// No description provided for @coverImageHint.
  ///
  /// In en, this message translates to:
  /// **'First photo is cover · Tap a photo to set as cover'**
  String get coverImageHint;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productNameLabel;

  /// No description provided for @productNameMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Product name must be at least 5 characters'**
  String get productNameMinLengthError;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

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

  /// No description provided for @sellerPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get sellerPersonal;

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

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi there 👋'**
  String get homeGreeting;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'What are you hunting for today?'**
  String get homeHeadline;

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

  /// No description provided for @homeForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get homeForYouTitle;

  /// No description provided for @homeLatestTitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh listings'**
  String get homeLatestTitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeFeaturedTag.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get homeFeaturedTag;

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

  /// No description provided for @homeGreetingName.
  ///
  /// In en, this message translates to:
  /// **'Hi there, {name} 👋'**
  String homeGreetingName(String name);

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

  /// No description provided for @homeQuickTrustedShops.
  ///
  /// In en, this message translates to:
  /// **'Trusted shops'**
  String get homeQuickTrustedShops;

  /// No description provided for @homeQuickTrustedShopsDesc.
  ///
  /// In en, this message translates to:
  /// **'Verified and top rated'**
  String get homeQuickTrustedShopsDesc;

  /// No description provided for @homeQuickFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get homeQuickFollowing;

  /// No description provided for @homeQuickFollowingDesc.
  ///
  /// In en, this message translates to:
  /// **'Shops and people you follow'**
  String get homeQuickFollowingDesc;

  /// No description provided for @homeBannerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Promotion banner'**
  String get homeBannerTooltip;

  /// No description provided for @productDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetailTitle;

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

  /// No description provided for @productSellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get productSellerTitle;

  /// No description provided for @productSellerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get productSellerVerified;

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

  /// No description provided for @productBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get productBuyNow;

  /// No description provided for @productProposeExchange.
  ///
  /// In en, this message translates to:
  /// **'Propose a swap'**
  String get productProposeExchange;

  /// No description provided for @productEditListing.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get productEditListing;

  /// No description provided for @productBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost'**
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

  /// No description provided for @productOfferInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get productOfferInvalid;

  /// No description provided for @productOfferTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Your offer cannot be higher than the asking price'**
  String get productOfferTooHigh;

  /// No description provided for @productOfferSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send offer'**
  String get productOfferSubmit;

  /// No description provided for @productOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Offer sent. Continue the conversation with the seller here.'**
  String get productOfferSent;

  /// No description provided for @productOfferBelow.
  ///
  /// In en, this message translates to:
  /// **'{percent} below the asking price (-{difference})'**
  String productOfferBelow(String percent, String difference);

  /// No description provided for @productOfferAbove.
  ///
  /// In en, this message translates to:
  /// **'{percent} above the asking price (+{difference})'**
  String productOfferAbove(String percent, String difference);

  /// No description provided for @productOfferEqual.
  ///
  /// In en, this message translates to:
  /// **'Same as the asking price'**
  String get productOfferEqual;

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

  /// No description provided for @productBuySent.
  ///
  /// In en, this message translates to:
  /// **'Purchase request sent. The seller will reply in chat.'**
  String get productBuySent;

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

  /// No description provided for @nearbyFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get nearbyFilters;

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

  /// No description provided for @listingSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get listingSortTitle;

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

  /// No description provided for @searchShopsSection.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get searchShopsSection;

  /// No description provided for @searchUsersSection.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchUsersSection;

  /// No description provided for @searchShopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{followers} followers · {listings} listings'**
  String searchShopSubtitle(int followers, int listings);

  /// No description provided for @searchUserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'@{username} · {listings} listings'**
  String searchUserSubtitle(String username, int listings);

  /// No description provided for @searchUserHasShop.
  ///
  /// In en, this message translates to:
  /// **'Has a trusted shop'**
  String get searchUserHasShop;

  /// No description provided for @searchShopStripTitle.
  ///
  /// In en, this message translates to:
  /// **'Matching shops'**
  String get searchShopStripTitle;

  /// No description provided for @searchShopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shops match “{query}”'**
  String searchShopsEmpty(String query);

  /// No description provided for @searchUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No people match “{query}”'**
  String searchUsersEmpty(String query);

  /// No description provided for @searchAccountsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try the exact name, or type @ before a username.'**
  String get searchAccountsEmptyBody;

  /// No description provided for @areaSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search ward or province...'**
  String get areaSearchHint;

  /// No description provided for @areaMyLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your current GPS location'**
  String get areaMyLocationSubtitle;

  /// No description provided for @areaRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently chosen areas'**
  String get areaRecentTitle;

  /// No description provided for @areaWholeProvince.
  ///
  /// In en, this message translates to:
  /// **'Whole province / city'**
  String get areaWholeProvince;

  /// No description provided for @areaNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching area'**
  String get areaNoResultsTitle;

  /// No description provided for @areaNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another ward or province name.'**
  String get areaNoResultsBody;

  /// No description provided for @areaSearchErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search areas'**
  String get areaSearchErrorTitle;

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

  /// No description provided for @categoryDetailSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get categoryDetailSearch;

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

  /// No description provided for @areaNationwideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Any area, listings from anywhere'**
  String get areaNationwideSubtitle;

  /// No description provided for @trustedShopsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted shops'**
  String get trustedShopsTitle;

  /// No description provided for @trustedShopsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Genuine stores verified by RoundStore'**
  String get trustedShopsSubtitle;

  /// No description provided for @trustedShopsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get trustedShopsAllCategories;

  /// No description provided for @trustedShopsOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'Official brands'**
  String get trustedShopsOfficialTitle;

  /// No description provided for @trustedShopsCertifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore certified'**
  String get trustedShopsCertifiedTitle;

  /// No description provided for @trustedShopsShowcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop by brand'**
  String get trustedShopsShowcaseTitle;

  /// No description provided for @trustedShopsShowcaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Picks from the most followed shops'**
  String get trustedShopsShowcaseSubtitle;

  /// No description provided for @trustedShopsViewShop.
  ///
  /// In en, this message translates to:
  /// **'View shop'**
  String get trustedShopsViewShop;

  /// No description provided for @trustedShopsAllProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get trustedShopsAllProductsTitle;

  /// No description provided for @trustedShopsAllProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From every verified shop'**
  String get trustedShopsAllProductsSubtitle;

  /// No description provided for @trustedShopsEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every product from trusted shops'**
  String get trustedShopsEndOfList;

  /// No description provided for @trustedShopsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trusted shops here yet'**
  String get trustedShopsEmptyTitle;

  /// No description provided for @trustedShopsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Verified shops in this category will show up here.'**
  String get trustedShopsEmptyBody;

  /// No description provided for @trustedShopsLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load trusted shops'**
  String get trustedShopsLoadErrorTitle;

  /// No description provided for @trustedShopsFamousTitle.
  ///
  /// In en, this message translates to:
  /// **'Famous brands'**
  String get trustedShopsFamousTitle;

  /// No description provided for @trustedShopsFamousSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official stores of big-name brands'**
  String get trustedShopsFamousSubtitle;

  /// No description provided for @trustedShopsNewReleasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hot new releases'**
  String get trustedShopsNewReleasesTitle;

  /// No description provided for @trustedShopsNewReleasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh launches from famous brands'**
  String get trustedShopsNewReleasesSubtitle;

  /// No description provided for @trustedShopsNewReleaseTag.
  ///
  /// In en, this message translates to:
  /// **'Just launched'**
  String get trustedShopsNewReleaseTag;

  /// No description provided for @trustedShopsLaunchedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Launched today} =1{Launched yesterday} other{Launched {count} days ago}}'**
  String trustedShopsLaunchedDaysAgo(int count);

  /// No description provided for @trustedShopsNewShopsTitle.
  ///
  /// In en, this message translates to:
  /// **'New stores'**
  String get trustedShopsNewShopsTitle;

  /// No description provided for @trustedShopsNewShopsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shops RoundStore verified recently'**
  String get trustedShopsNewShopsSubtitle;

  /// No description provided for @trustedShopsNavFamous.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get trustedShopsNavFamous;

  /// No description provided for @trustedShopsNavNewReleases.
  ///
  /// In en, this message translates to:
  /// **'New releases'**
  String get trustedShopsNavNewReleases;

  /// No description provided for @trustedShopsNavNewShops.
  ///
  /// In en, this message translates to:
  /// **'New stores'**
  String get trustedShopsNavNewShops;

  /// No description provided for @trustedShopsNavShowcases.
  ///
  /// In en, this message translates to:
  /// **'By brand'**
  String get trustedShopsNavShowcases;

  /// No description provided for @trustedShopsNavAll.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get trustedShopsNavAll;

  /// No description provided for @trustedShopsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get trustedShopsSeeAll;

  /// No description provided for @shopDetailEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop events'**
  String get shopDetailEventsTitle;

  /// No description provided for @shopDetailEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Promotions approved by RoundStore'**
  String get shopDetailEventsSubtitle;

  /// No description provided for @shopVerificationOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get shopVerificationOfficial;

  /// No description provided for @shopVerificationCertified.
  ///
  /// In en, this message translates to:
  /// **'Certified'**
  String get shopVerificationCertified;

  /// No description provided for @shopVerificationOfficialDesc.
  ///
  /// In en, this message translates to:
  /// **'The brand\'s own store or its authorised distributor, selling genuine goods with brand warranty.'**
  String get shopVerificationOfficialDesc;

  /// No description provided for @shopVerificationCertifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'RoundStore checked this shop\'s business licence, address and trading history before certifying it.'**
  String get shopVerificationCertifiedDesc;

  /// No description provided for @shopVerificationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'About verified shops'**
  String get shopVerificationSheetTitle;

  /// No description provided for @shopVerificationSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only shops that pass one of these checks appear in Trusted shops'**
  String get shopVerificationSheetSubtitle;

  /// No description provided for @shopVerificationSheetNote.
  ///
  /// In en, this message translates to:
  /// **'RoundStore reviews verified shops regularly and removes the badge if a shop breaks the rules or gets repeated complaints.'**
  String get shopVerificationSheetNote;

  /// No description provided for @shopCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop certificate'**
  String get shopCertificateTitle;

  /// No description provided for @shopCertificateCode.
  ///
  /// In en, this message translates to:
  /// **'Certificate no.'**
  String get shopCertificateCode;

  /// No description provided for @shopVerifiedSince.
  ///
  /// In en, this message translates to:
  /// **'Verified on'**
  String get shopVerifiedSince;

  /// No description provided for @shopVerifiedSinceShort.
  ///
  /// In en, this message translates to:
  /// **'Verified {date}'**
  String shopVerifiedSinceShort(String date);

  /// No description provided for @shopFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get shopFollow;

  /// No description provided for @shopMessage.
  ///
  /// In en, this message translates to:
  /// **'Message the shop'**
  String get shopMessage;

  /// No description provided for @shopMessageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the chat. Please try again.'**
  String get shopMessageFailed;

  /// No description provided for @shopFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get shopFollowing;

  /// No description provided for @shopFollowerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String shopFollowerCount(String count);

  /// No description provided for @shopListingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String shopListingCount(int count);

  /// No description provided for @shopRatingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String shopRatingCount(String count);

  /// No description provided for @shopFollowersLabel.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get shopFollowersLabel;

  /// No description provided for @shopProductsLabel.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get shopProductsLabel;

  /// No description provided for @shopWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{Monday} 2{Tuesday} 3{Wednesday} 4{Thursday} 5{Friday} 6{Saturday} other{Sunday}}'**
  String shopWeekday(String day);

  /// No description provided for @shopOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now · Closes at {time}'**
  String shopOpenNow(String time);

  /// No description provided for @shopOpensToday.
  ///
  /// In en, this message translates to:
  /// **'Closed · Opens at {time}'**
  String shopOpensToday(String time);

  /// No description provided for @shopOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Closed · Opens {day} at {time}'**
  String shopOpensOn(String time, String day);

  /// No description provided for @shopDescriptionMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get shopDescriptionMore;

  /// No description provided for @shopDescriptionLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get shopDescriptionLess;

  /// No description provided for @shopDetailProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products for sale'**
  String get shopDetailProductsTitle;

  /// No description provided for @shopDetailEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get shopDetailEmptyTitle;

  /// No description provided for @shopDetailEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Follow this shop to hear about new products first.'**
  String get shopDetailEmptyBody;

  /// No description provided for @shopDetailEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every product from this shop'**
  String get shopDetailEndOfList;

  /// No description provided for @shopDetailLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this shop'**
  String get shopDetailLoadErrorTitle;

  /// No description provided for @postingQuotaPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Posting allowance'**
  String get postingQuotaPersonalTitle;

  /// No description provided for @postingQuotaBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Each item group has {min} to {max} free submissions per period. Base display time is {days} days, depending on the category.'**
  String postingQuotaBannerMessage(int min, int max, int days);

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

  /// No description provided for @postingQuotaLastSlot.
  ///
  /// In en, this message translates to:
  /// **'1 slot left'**
  String get postingQuotaLastSlot;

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

  /// No description provided for @postingLimitTipSold.
  ///
  /// In en, this message translates to:
  /// **'Marking a listing as sold does not restore a submission.'**
  String get postingLimitTipSold;

  /// No description provided for @postingLimitTipHide.
  ///
  /// In en, this message translates to:
  /// **'Hiding a listing does not restore a submission. Showing it again uses no extra submission.'**
  String get postingLimitTipHide;

  /// No description provided for @postingLimitTipExpire.
  ///
  /// In en, this message translates to:
  /// **'Listings expire after {days} days and are hidden; reactivating one counts as a new submission.'**
  String postingLimitTipExpire(int days);

  /// No description provided for @manageMyListings.
  ///
  /// In en, this message translates to:
  /// **'Manage my listings'**
  String get manageMyListings;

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

  /// No description provided for @postingRuleLimit.
  ///
  /// In en, this message translates to:
  /// **'Each item group has {min} to {max} free submissions per period, depending on the Business plan. Allowances reset monthly or quarterly in Vietnam time.'**
  String postingRuleLimit(int min, int max);

  /// No description provided for @postingRuleCounted.
  ///
  /// In en, this message translates to:
  /// **'Each submission uses one allowance for the period. Rejected listings restore it; listings paid with points do not use it.'**
  String get postingRuleCounted;

  /// No description provided for @postingRuleDuration.
  ///
  /// In en, this message translates to:
  /// **'Base display time is {days} days, depending on the category, starting at approval. Scheduled listings start at their scheduled time or approval time, whichever is later.'**
  String postingRuleDuration(int days);

  /// No description provided for @postingRuleFree.
  ///
  /// In en, this message translates to:
  /// **'Posting is free within the group allowance; extra listings can be paid with points. Every listing is reviewed before it goes live.'**
  String get postingRuleFree;

  /// No description provided for @postingRulePersonalUse.
  ///
  /// In en, this message translates to:
  /// **'Both Personal and Shop Professional accounts can buy Business plans. Feeds posts do not use listing allowances.'**
  String get postingRulePersonalUse;

  /// No description provided for @postingRuleBusiness.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your Business plan for more submissions in each item group.'**
  String postingRuleBusiness(int limit);

  /// No description provided for @homeGreetingPro.
  ///
  /// In en, this message translates to:
  /// **'Hello seller {name} 👋'**
  String homeGreetingPro(String name);

  /// No description provided for @homeGreetingShop.
  ///
  /// In en, this message translates to:
  /// **'Hi shop owner {name} 👋'**
  String homeGreetingShop(String name);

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
  /// **'Shop poster'**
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

  /// No description provided for @quickActionShopManage.
  ///
  /// In en, this message translates to:
  /// **'Manage shop'**
  String get quickActionShopManage;

  /// No description provided for @trustedShopsFamousEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get trustedShopsFamousEyebrow;

  /// No description provided for @trustedShopsNewReleasesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Just launched'**
  String get trustedShopsNewReleasesEyebrow;

  /// No description provided for @trustedShopsNewShopsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Newly verified'**
  String get trustedShopsNewShopsEyebrow;

  /// No description provided for @trustedShopsShowcaseEyebrow.
  ///
  /// In en, this message translates to:
  /// **'By brand'**
  String get trustedShopsShowcaseEyebrow;

  /// No description provided for @trustedShopsAllProductsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get trustedShopsAllProductsEyebrow;

  /// No description provided for @feedsComposePrompt.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind? Share an item or ask the community'**
  String get feedsComposePrompt;

  /// No description provided for @postAudienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see this post?'**
  String get postAudienceTitle;

  /// No description provided for @postAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get postAudienceEveryone;

  /// No description provided for @postAudienceEveryoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone on RoundStore can see it'**
  String get postAudienceEveryoneDesc;

  /// No description provided for @postAudienceFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get postAudienceFollowers;

  /// No description provided for @postAudienceFollowersDesc.
  ///
  /// In en, this message translates to:
  /// **'Only people who follow you'**
  String get postAudienceFollowersDesc;

  /// No description provided for @postAudienceOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get postAudienceOnlyMe;

  /// No description provided for @postAudienceOnlyMeDesc.
  ///
  /// In en, this message translates to:
  /// **'Saved privately on your page'**
  String get postAudienceOnlyMeDesc;

  /// No description provided for @postComposerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postComposerSubmit;

  /// No description provided for @postComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Share an item, a buying tip or ask the community...'**
  String get postComposerHint;

  /// No description provided for @postComposerRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get postComposerRemovePhoto;

  /// No description provided for @postComposerCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get postComposerCover;

  /// No description provided for @postComposerListingTag.
  ///
  /// In en, this message translates to:
  /// **'Your listing'**
  String get postComposerListingTag;

  /// No description provided for @postComposerRemoveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get postComposerRemoveAttachment;

  /// No description provided for @postComposerWithOne.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String postComposerWithOne(String name);

  /// No description provided for @postComposerWithMany.
  ///
  /// In en, this message translates to:
  /// **'With {name} and {count} others'**
  String postComposerWithMany(String name, int count);

  /// No description provided for @postComposerBackground.
  ///
  /// In en, this message translates to:
  /// **'Background colour'**
  String get postComposerBackground;

  /// No description provided for @postComposerBackgroundDisabled.
  ///
  /// In en, this message translates to:
  /// **'Background colours are for short posts without photos'**
  String get postComposerBackgroundDisabled;

  /// No description provided for @postComposerNoBackground.
  ///
  /// In en, this message translates to:
  /// **'No background'**
  String get postComposerNoBackground;

  /// No description provided for @postComposerAttachListing.
  ///
  /// In en, this message translates to:
  /// **'Attach listing'**
  String get postComposerAttachListing;

  /// No description provided for @postComposerAttachListingHint.
  ///
  /// In en, this message translates to:
  /// **'Show one of your listings in this post'**
  String get postComposerAttachListingHint;

  /// No description provided for @postComposerTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get postComposerTopic;

  /// No description provided for @postComposerTopicHint.
  ///
  /// In en, this message translates to:
  /// **'Helps the right people find your post'**
  String get postComposerTopicHint;

  /// No description provided for @postComposerTagFriends.
  ///
  /// In en, this message translates to:
  /// **'Tag people'**
  String get postComposerTagFriends;

  /// No description provided for @postComposerTagFriendsHint.
  ///
  /// In en, this message translates to:
  /// **'People you follow'**
  String get postComposerTagFriendsHint;

  /// No description provided for @postComposerTaggedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tagged'**
  String postComposerTaggedCount(int count);

  /// No description provided for @postComposerEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get postComposerEmoji;

  /// No description provided for @postComposerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get postComposerPhoto;

  /// No description provided for @postComposerVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get postComposerVideo;

  /// No description provided for @postComposerLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get postComposerLink;

  /// No description provided for @postComposerLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a web link to share'**
  String get postComposerLinkHint;

  /// No description provided for @postComposerLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link doesn\'t look right'**
  String get postComposerLinkInvalid;

  /// No description provided for @postComposerLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get postComposerLocation;

  /// No description provided for @postComposerTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get postComposerTakePhoto;

  /// No description provided for @postComposerOpenGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get postComposerOpenGallery;

  /// No description provided for @postComposerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get postComposerDone;

  /// No description provided for @postComposerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load post options, trying again'**
  String get postComposerLoadError;

  /// No description provided for @postComposerDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this post?'**
  String get postComposerDiscardTitle;

  /// No description provided for @postComposerDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you\'ve written won\'t be saved'**
  String get postComposerDiscardMessage;

  /// No description provided for @postComposerKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get postComposerKeepEditing;

  /// No description provided for @postComposerDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard post'**
  String get postComposerDiscard;

  /// No description provided for @postComposerPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {count} photos'**
  String postComposerPhotoLimit(int count);

  /// No description provided for @postComposerPhotoPermission.
  ///
  /// In en, this message translates to:
  /// **'RoundStore needs photo access. Please allow it in Settings.'**
  String get postComposerPhotoPermission;

  /// No description provided for @postComposerNoListings.
  ///
  /// In en, this message translates to:
  /// **'You have no active listings to attach yet'**
  String get postComposerNoListings;

  /// No description provided for @postComposerError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t publish your post, please try again'**
  String get postComposerError;

  /// No description provided for @postComposerPosted.
  ///
  /// In en, this message translates to:
  /// **'Your post is live on the feed'**
  String get postComposerPosted;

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

  /// No description provided for @creditUsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Use points to'**
  String get creditUsesTitle;

  /// No description provided for @creditUsePostMore.
  ///
  /// In en, this message translates to:
  /// **'Post more'**
  String get creditUsePostMore;

  /// No description provided for @creditUseBoost.
  ///
  /// In en, this message translates to:
  /// **'Boost a listing'**
  String get creditUseBoost;

  /// No description provided for @creditUseUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get creditUseUpgrade;

  /// No description provided for @creditRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get creditRecentTitle;

  /// No description provided for @creditSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get creditSeeAll;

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
  /// **'1 point = 1,000 VND. Bigger packs include bonus points.'**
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

  /// No description provided for @creditMethodZalopay.
  ///
  /// In en, this message translates to:
  /// **'ZaloPay'**
  String get creditMethodZalopay;

  /// No description provided for @creditMethodZalopayDesc.
  ///
  /// In en, this message translates to:
  /// **'ZaloPay wallet, local ATM card or international card.'**
  String get creditMethodZalopayDesc;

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

  /// No description provided for @creditPayZalopayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with ZaloPay'**
  String get creditPayZalopayTitle;

  /// No description provided for @creditPayBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get creditPayBankTitle;

  /// No description provided for @creditOrderCode.
  ///
  /// In en, this message translates to:
  /// **'Order code'**
  String get creditOrderCode;

  /// No description provided for @creditGatewayNotConnected.
  ///
  /// In en, this message translates to:
  /// **'ZaloPay is skipped (debug mode or no server keys). Use the buttons below to simulate the result.'**
  String get creditGatewayNotConnected;

  /// No description provided for @creditOpenGateway.
  ///
  /// In en, this message translates to:
  /// **'Open ZaloPay checkout'**
  String get creditOpenGateway;

  /// No description provided for @creditGatewayOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open ZaloPay. Install the ZaloPay app or a web browser, then tap the button to try again.'**
  String get creditGatewayOpenFailed;

  /// No description provided for @creditGatewayOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening ZaloPay...'**
  String get creditGatewayOpening;

  /// No description provided for @creditZaloPayNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'The ZaloPay app is not installed (test mode: ZaloPay sandbox). Install it and tap Open ZaloPay, or pay on the ZaloPay web page.'**
  String get creditZaloPayNotInstalled;

  /// No description provided for @creditOpenZaloPayApp.
  ///
  /// In en, this message translates to:
  /// **'Open ZaloPay app'**
  String get creditOpenZaloPayApp;

  /// No description provided for @creditOpenGatewayWeb.
  ///
  /// In en, this message translates to:
  /// **'Pay on the ZaloPay web page'**
  String get creditOpenGatewayWeb;

  /// No description provided for @creditWaitingGateway.
  ///
  /// In en, this message translates to:
  /// **'Finish paying on the ZaloPay page, then come back here. Your points update automatically.'**
  String get creditWaitingGateway;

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

  /// No description provided for @creditQrExpires.
  ///
  /// In en, this message translates to:
  /// **'Code expires at {time}'**
  String creditQrExpires(String time);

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

  /// No description provided for @creditErrorCancelUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t cancel yet: ZaloPay hasn\'t confirmed whether this order was paid. Try again in a few minutes. If you paid, your points will be added.'**
  String get creditErrorCancelUnconfirmed;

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

  /// No description provided for @postingQuotaTotalUsage.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} free submissions used this period'**
  String postingQuotaTotalUsage(int used, int limit);

  /// No description provided for @postingQuotaPaidHint.
  ///
  /// In en, this message translates to:
  /// **'Out of submissions? Post more with points, from {credits} points per listing.'**
  String postingQuotaPaidHint(int credits);

  /// No description provided for @accExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String accExpiresIn(int days);

  /// No description provided for @accExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get accExpired;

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

  /// No description provided for @accExtendMessage.
  ///
  /// In en, this message translates to:
  /// **'Show this listing for {days} more days for {credits} points. Points are spent right away, no new review needed.'**
  String accExtendMessage(int days, int credits);

  /// No description provided for @accExtendPay.
  ///
  /// In en, this message translates to:
  /// **'Extend · {credits} points'**
  String accExtendPay(int credits);

  /// No description provided for @accExtendTooEarly.
  ///
  /// In en, this message translates to:
  /// **'You can extend once {days} days or fewer are left.'**
  String accExtendTooEarly(int days);

  /// No description provided for @accExtended.
  ///
  /// In en, this message translates to:
  /// **'Listing extended'**
  String get accExtended;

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

  /// No description provided for @plansFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get plansFree;

  /// No description provided for @plansPersonalBenefitFree.
  ///
  /// In en, this message translates to:
  /// **'Free submissions by item group, allocated monthly or quarterly'**
  String get plansPersonalBenefitFree;

  /// No description provided for @plansPersonalBenefitPay.
  ///
  /// In en, this message translates to:
  /// **'Post extra listings with points when the allowance is used up'**
  String get plansPersonalBenefitPay;

  /// No description provided for @plansPrice.
  ///
  /// In en, this message translates to:
  /// **'{price} points / month'**
  String plansPrice(int price);

  /// No description provided for @plansBenefitActive.
  ///
  /// In en, this message translates to:
  /// **'Submissions are allocated by item group monthly or quarterly'**
  String plansBenefitActive(int count);

  /// No description provided for @plansBenefitDaily.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} listing submissions per day'**
  String plansBenefitDaily(int count);

  /// No description provided for @plansBenefitDrafts.
  ///
  /// In en, this message translates to:
  /// **'Keep {count} drafts'**
  String plansBenefitDrafts(int count);

  /// No description provided for @plansBenefitBoosts.
  ///
  /// In en, this message translates to:
  /// **'Bump pricing follows the category group and Business plan discounts'**
  String plansBenefitBoosts(int count);

  /// No description provided for @plansBenefitBoostDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off Bump'**
  String plansBenefitBoostDiscount(int percent);

  /// No description provided for @plansBenefitPriority.
  ///
  /// In en, this message translates to:
  /// **'Service discounts with your Business plan'**
  String get plansBenefitPriority;

  /// No description provided for @plansTaglinePersonal.
  ///
  /// In en, this message translates to:
  /// **'Free submissions by item group'**
  String get plansTaglinePersonal;

  /// No description provided for @plansTaglineBasic.
  ///
  /// In en, this message translates to:
  /// **'For regular sellers'**
  String get plansTaglineBasic;

  /// No description provided for @plansTaglineShop.
  ///
  /// In en, this message translates to:
  /// **'The highest Business plan allowances and discounts'**
  String get plansTaglineShop;

  /// No description provided for @plansPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'points / month'**
  String get plansPriceUnit;

  /// No description provided for @plansFreeForever.
  ///
  /// In en, this message translates to:
  /// **'Free forever'**
  String get plansFreeForever;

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

  /// No description provided for @plansLowerLocked.
  ///
  /// In en, this message translates to:
  /// **'Available when your current plan ends'**
  String get plansLowerLocked;

  /// No description provided for @plansNote.
  ///
  /// In en, this message translates to:
  /// **'Upgrading credits the unused value of your current plan and starts a new period immediately. Renewing the same plan adds time to its existing expiry date. Downgrading is unavailable while a higher plan is active.'**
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

  /// No description provided for @plansCheckoutCategory.
  ///
  /// In en, this message translates to:
  /// **'Applies to'**
  String get plansCheckoutCategory;

  /// No description provided for @plansCheckoutCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'All categories and item groups.'**
  String get plansCheckoutCategoryHint;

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

  /// No description provided for @featureSheetMessage.
  ///
  /// In en, this message translates to:
  /// **'Your listing shows in Spotlight on the home page and at the top of its category, above other listings, for the time you choose.'**
  String get featureSheetMessage;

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

  /// No description provided for @featureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Only visible listings can go on Spotlight.'**
  String get featureUnavailable;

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

  /// No description provided for @displayDaysCount.
  ///
  /// In en, this message translates to:
  /// **'Days on display'**
  String get displayDaysCount;

  /// No description provided for @displayDaysExtraCount.
  ///
  /// In en, this message translates to:
  /// **'Extra days'**
  String get displayDaysExtraCount;

  /// No description provided for @displayDaysIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes {free} free days for this category'**
  String displayDaysIncluded(int free);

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

  /// No description provided for @displayDaysPackSave.
  ///
  /// In en, this message translates to:
  /// **'{days}-day pack price, you save {credits} points'**
  String displayDaysPackSave(int days, int credits);

  /// No description provided for @displayDaysSuggest.
  ///
  /// In en, this message translates to:
  /// **'Get {days} days for {credits} points'**
  String displayDaysSuggest(int days, int credits);

  /// No description provided for @displayDaysMax.
  ///
  /// In en, this message translates to:
  /// **'This category can be shown for up to {days} days.'**
  String displayDaysMax(int days);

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
  /// **'Tap to change the start date or add days'**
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

  /// No description provided for @extendAddable.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {days} more days'**
  String extendAddable(int days);

  /// No description provided for @extendLimitReached.
  ///
  /// In en, this message translates to:
  /// **'This listing is already at the {days}-day maximum.'**
  String extendLimitReached(int days);

  /// No description provided for @extendChargeNote.
  ///
  /// In en, this message translates to:
  /// **'Points are charged now, no new review needed.'**
  String get extendChargeNote;

  /// No description provided for @autoExtendTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-extend 30 days'**
  String get autoExtendTitle;

  /// No description provided for @autoExtendBody.
  ///
  /// In en, this message translates to:
  /// **'When less than a day is left, {credits} points are charged if your wallet has enough.'**
  String autoExtendBody(int credits);

  /// No description provided for @autoExtendOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-extend is on'**
  String get autoExtendOn;

  /// No description provided for @autoExtendOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-extend is off'**
  String get autoExtendOff;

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

  /// No description provided for @promoHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This listing hasn\'t been promoted yet.'**
  String get promoHistoryEmpty;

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

  /// No description provided for @promoPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a listing to promote'**
  String get promoPickTitle;

  /// No description provided for @promoPickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only visible listings can be boosted or put on Spotlight'**
  String get promoPickSubtitle;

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

  /// No description provided for @hubAutoExtend.
  ///
  /// In en, this message translates to:
  /// **'Auto-extend'**
  String get hubAutoExtend;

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

  /// No description provided for @insRangeDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String insRangeDays(int days);

  /// No description provided for @insViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get insViews;

  /// No description provided for @insSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get insSaves;

  /// No description provided for @insChats.
  ///
  /// In en, this message translates to:
  /// **'People who messaged'**
  String get insChats;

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

  /// No description provided for @insNew.
  ///
  /// In en, this message translates to:
  /// **'None in previous period'**
  String get insNew;

  /// No description provided for @insChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Views per day'**
  String get insChartTitle;

  /// No description provided for @insChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No views in this period yet.'**
  String get insChartEmpty;

  /// No description provided for @insChartDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {views} views · {saves} saves'**
  String insChartDay(String date, int views, int saves);

  /// No description provided for @insChartHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar to see that day'**
  String get insChartHint;

  /// No description provided for @insListingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get insListingsTitle;

  /// No description provided for @insActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get insActive;

  /// No description provided for @insPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get insPending;

  /// No description provided for @insHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get insHidden;

  /// No description provided for @insSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get insSold;

  /// No description provided for @insTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Most viewed listings'**
  String get insTopTitle;

  /// No description provided for @insTopStats.
  ///
  /// In en, this message translates to:
  /// **'{views} views · {saves} saves'**
  String insTopStats(int views, int saves);

  /// No description provided for @insTopEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visible listings yet.'**
  String get insTopEmpty;

  /// No description provided for @insTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get insTipsTitle;

  /// No description provided for @insTipBoost.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is your most viewed listing. Boost it to stay on top.'**
  String insTipBoost(String title);

  /// No description provided for @insTipExpiring.
  ///
  /// In en, this message translates to:
  /// **'{count} listings expire within 7 days. Extend them so they stay visible.'**
  String insTipExpiring(int count);

  /// No description provided for @insTipNoViews.
  ///
  /// In en, this message translates to:
  /// **'No views yet: clear photos, a specific title and a fair price help people notice your listings.'**
  String get insTipNoViews;

  /// No description provided for @insPromotions.
  ///
  /// In en, this message translates to:
  /// **'This period: {boosts} boosts · {features} Spotlight'**
  String insPromotions(int boosts, int features);

  /// No description provided for @insLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load insights'**
  String get insLoadError;

  /// No description provided for @insViewsNote.
  ///
  /// In en, this message translates to:
  /// **'Daily views are recorded from 11/11/2026.'**
  String get insViewsNote;

  /// No description provided for @spTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop posters'**
  String get spTitle;

  /// No description provided for @spCreate.
  ///
  /// In en, this message translates to:
  /// **'New poster'**
  String get spCreate;

  /// No description provided for @spLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load posters'**
  String get spLoadError;

  /// No description provided for @spNoShopTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a shop page yet'**
  String get spNoShopTitle;

  /// No description provided for @spNoShopBody.
  ///
  /// In en, this message translates to:
  /// **'Posters appear on your shop page and on Trusted shops, so you need a shop page first.'**
  String get spNoShopBody;

  /// No description provided for @spPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Posters for Shop Professional'**
  String get spPartnerTitle;

  /// No description provided for @spPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'Activate or renew Shop Professional to submit posters. Approved posters continue until their scheduled end.'**
  String get spPartnerBody;

  /// No description provided for @spSlots.
  ///
  /// In en, this message translates to:
  /// **'Posters at once'**
  String get spSlots;

  /// No description provided for @spMonthly.
  ///
  /// In en, this message translates to:
  /// **'Sent this month'**
  String get spMonthly;

  /// No description provided for @spUnverified.
  ///
  /// In en, this message translates to:
  /// **'Your shop isn\'t verified yet, so approved posters show on your shop page but not on Trusted shops.'**
  String get spUnverified;

  /// No description provided for @spCooldown.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send posters until {date} because several were rejected.'**
  String spCooldown(String date);

  /// No description provided for @spRules.
  ///
  /// In en, this message translates to:
  /// **'1200×600 image (2:1), runs {min} to {max} days. Reviewed within about 24 hours.'**
  String spRules(int min, int max);

  /// No description provided for @spMonthlyFull.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent all {limit} posters for this month.'**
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
  /// **'Create your first poster to promote a shop campaign.'**
  String get spEmptyBody;

  /// No description provided for @spEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No posters here.'**
  String get spEmptyFilter;

  /// No description provided for @spDates.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} · {days} days'**
  String spDates(String start, String end, int days);

  /// No description provided for @spOpensShop.
  ///
  /// In en, this message translates to:
  /// **'Opens your shop page'**
  String get spOpensShop;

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
  /// **'Uses a brand or logo that isn\'t yours'**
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

  /// No description provided for @spResubmit.
  ///
  /// In en, this message translates to:
  /// **'Edit and resend'**
  String get spResubmit;

  /// No description provided for @spStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get spStop;

  /// No description provided for @spCancel.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get spCancel;

  /// No description provided for @spStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this poster?'**
  String get spStopTitle;

  /// No description provided for @spStopBody.
  ///
  /// In en, this message translates to:
  /// **'The poster stops showing right away and can\'t be restarted.'**
  String get spStopBody;

  /// No description provided for @spCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this poster?'**
  String get spCancelTitle;

  /// No description provided for @spCancelBody.
  ///
  /// In en, this message translates to:
  /// **'It still counts toward this month\'s posters.'**
  String get spCancelBody;

  /// No description provided for @spConfirmStop.
  ///
  /// In en, this message translates to:
  /// **'Stop poster'**
  String get spConfirmStop;

  /// No description provided for @spConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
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
  /// **'New poster'**
  String get spNewTitle;

  /// No description provided for @spEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit poster'**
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
  /// **'e.g. Galaxy Week up to 20% off'**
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

  /// No description provided for @spOpenShop.
  ///
  /// In en, this message translates to:
  /// **'Open shop page'**
  String get spOpenShop;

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
  /// **'Your shop has no active listings.'**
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

  /// No description provided for @spDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get spDuration;

  /// No description provided for @spDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String spDays(int days);

  /// No description provided for @spEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends around {date}'**
  String spEndsOn(String date);

  /// No description provided for @spEditRunningNote.
  ///
  /// In en, this message translates to:
  /// **'A running poster is hidden until it\'s approved again.'**
  String get spEditRunningNote;

  /// No description provided for @spSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get spSubmit;

  /// No description provided for @spSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Poster sent. It\'s usually reviewed within 24 hours.'**
  String get spSubmitted;

  /// No description provided for @spErrSlotFull.
  ///
  /// In en, this message translates to:
  /// **'That time already has the most posters you can run at once. Pick another date or stop a poster.'**
  String get spErrSlotFull;

  /// No description provided for @spErrMonthly.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent all your posters for this month.'**
  String get spErrMonthly;

  /// No description provided for @spErrCooldown.
  ///
  /// In en, this message translates to:
  /// **'Sending posters is paused for your shop.'**
  String get spErrCooldown;

  /// No description provided for @spErrPartner.
  ///
  /// In en, this message translates to:
  /// **'An active trial or paid Shop Professional subscription is required to submit posters.'**
  String get spErrPartner;

  /// No description provided for @spErrShop.
  ///
  /// In en, this message translates to:
  /// **'You need a shop page to run posters.'**
  String get spErrShop;

  /// No description provided for @spErrListing.
  ///
  /// In en, this message translates to:
  /// **'That listing isn\'t for sale anymore. Choose another.'**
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
  /// **'This poster has ended. Create a new one.'**
  String get spErrNotEditable;

  /// No description provided for @spErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get spErrGeneric;

  /// No description provided for @spSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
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

  /// No description provided for @accAvatarSection.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get accAvatarSection;

  /// No description provided for @accAvatarHint.
  ///
  /// In en, this message translates to:
  /// **'Shown in a circle on your profile, listings and messages. Tap Adjust to choose which part shows.'**
  String get accAvatarHint;

  /// No description provided for @accAdjustAvatar.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get accAdjustAvatar;

  /// No description provided for @accAvatarCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust profile photo'**
  String get accAvatarCropTitle;

  /// No description provided for @accInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Profile details'**
  String get accInfoSection;

  /// No description provided for @accApplyField.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get accApplyField;

  /// No description provided for @accNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get accNotProvided;

  /// No description provided for @accRegisteredEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Registration email · read only'**
  String get accRegisteredEmailHint;

  /// No description provided for @accContactReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Account contact information · read only'**
  String get accContactReadOnly;

  /// No description provided for @accShopDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Shop application and Shop Professional status'**
  String get accShopDetailsHint;

  /// No description provided for @accDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Jane Doe or your shop name'**
  String get accDisplayNameHint;

  /// No description provided for @accUsernameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters: lowercase letters, numbers, dots or underscores. Can be changed once every 14 days.'**
  String get accUsernameHelper;

  /// No description provided for @accBioHint.
  ///
  /// In en, this message translates to:
  /// **'A few lines about you or your shop'**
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

  /// No description provided for @msTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage shop'**
  String get msTitle;

  /// No description provided for @msLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your shop'**
  String get msLoadError;

  /// No description provided for @msCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Open your shop page'**
  String get msCreateTitle;

  /// No description provided for @msCreateBody.
  ///
  /// In en, this message translates to:
  /// **'Name your shop first, then add a logo, cover and description.'**
  String get msCreateBody;

  /// No description provided for @msCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Open shop'**
  String get msCreateAction;

  /// No description provided for @msCreated.
  ///
  /// In en, this message translates to:
  /// **'Your shop page is open'**
  String get msCreated;

  /// No description provided for @msName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get msName;

  /// No description provided for @msNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cozy Home Decor'**
  String get msNameHint;

  /// No description provided for @msNameRequired.
  ///
  /// In en, this message translates to:
  /// **'If you set a name, use 2 to 60 characters.'**
  String get msNameRequired;

  /// No description provided for @msNameLocked.
  ///
  /// In en, this message translates to:
  /// **'Approved shops can\'t change their name. Contact RoundStore if you need to.'**
  String get msNameLocked;

  /// No description provided for @msTagline.
  ///
  /// In en, this message translates to:
  /// **'Short tagline'**
  String get msTagline;

  /// No description provided for @msTaglineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Handmade decor, fast local delivery'**
  String get msTaglineHint;

  /// No description provided for @msDescription.
  ///
  /// In en, this message translates to:
  /// **'About the shop'**
  String get msDescription;

  /// No description provided for @msDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What you sell, quality promise, return policy...'**
  String get msDescriptionHint;

  /// No description provided for @msAddress.
  ///
  /// In en, this message translates to:
  /// **'Display address'**
  String get msAddress;

  /// No description provided for @msAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. District 1, Ho Chi Minh City'**
  String get msAddressHint;

  /// No description provided for @msInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Shop details'**
  String get msInfoSection;

  /// No description provided for @msColorSection.
  ///
  /// In en, this message translates to:
  /// **'Brand colour'**
  String get msColorSection;

  /// No description provided for @msColorHint.
  ///
  /// In en, this message translates to:
  /// **'Used for the letter logo, the default cover and accents on your shop page.'**
  String get msColorHint;

  /// No description provided for @msColorAuto.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get msColorAuto;

  /// No description provided for @msChangeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get msChangeCover;

  /// No description provided for @msChangeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get msChangeLogo;

  /// No description provided for @msImageNew.
  ///
  /// In en, this message translates to:
  /// **'Choose a new image'**
  String get msImageNew;

  /// No description provided for @msImageAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust again'**
  String get msImageAdjust;

  /// No description provided for @msImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get msImageRemove;

  /// No description provided for @msCoverCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust cover'**
  String get msCoverCropTitle;

  /// No description provided for @msLogoCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust logo'**
  String get msLogoCropTitle;

  /// No description provided for @msStatFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get msStatFollowers;

  /// No description provided for @msStatListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get msStatListings;

  /// No description provided for @msStatPostersRunning.
  ///
  /// In en, this message translates to:
  /// **'Posters live'**
  String get msStatPostersRunning;

  /// No description provided for @msStatPostersPending.
  ///
  /// In en, this message translates to:
  /// **'Posters pending'**
  String get msStatPostersPending;

  /// No description provided for @msVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified shop'**
  String get msVerifiedTitle;

  /// No description provided for @msVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your shop appears in Trusted shops.'**
  String get msVerifiedBody;

  /// No description provided for @msCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate: {code}.'**
  String msCertificate(String code);

  /// No description provided for @msUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get msUnverifiedTitle;

  /// No description provided for @msUnverifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your shop isn\'t in Trusted shops yet. Send your business licence below to get verified and add a tick.'**
  String get msUnverifiedBody;

  /// No description provided for @msPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop under review'**
  String get msPendingTitle;

  /// No description provided for @msPendingBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore is checking your shop name, images and description. Buyers can see your shop page once it is approved.'**
  String get msPendingBody;

  /// No description provided for @msRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop not approved'**
  String get msRejectedTitle;

  /// No description provided for @msRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}. Edit your details and tap Save changes to send it for review again.'**
  String msRejectedBody(String reason);

  /// No description provided for @msHoursSection.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get msHoursSection;

  /// No description provided for @msHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the days and hours you are open so buyers can see whether your shop is open. Clear all days to hide opening hours.'**
  String get msHoursHint;

  /// No description provided for @msWeekdayShort.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{Mon} 2{Tue} 3{Wed} 4{Thu} 5{Fri} 6{Sat} other{Sun}}'**
  String msWeekdayShort(String day);

  /// No description provided for @msHoursOpen.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get msHoursOpen;

  /// No description provided for @msHoursClose.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get msHoursClose;

  /// No description provided for @msHoursInvalid.
  ///
  /// In en, this message translates to:
  /// **'Opening time must be before closing time.'**
  String get msHoursInvalid;

  /// No description provided for @msVerifySection.
  ///
  /// In en, this message translates to:
  /// **'Verify your shop'**
  String get msVerifySection;

  /// No description provided for @msVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'Send your business licence to get the Trusted shop badge and a certificate code. Your shop will then appear in Trusted shops.'**
  String get msVerifyBody;

  /// No description provided for @msVerifyBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Registered business name'**
  String get msVerifyBusinessName;

  /// No description provided for @msVerifyBusinessNameHint.
  ///
  /// In en, this message translates to:
  /// **'Exactly as on the licence'**
  String get msVerifyBusinessNameHint;

  /// No description provided for @msVerifyBusinessNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 2 to 120 characters.'**
  String get msVerifyBusinessNameInvalid;

  /// No description provided for @msVerifyTaxCode.
  ///
  /// In en, this message translates to:
  /// **'Tax code'**
  String get msVerifyTaxCode;

  /// No description provided for @msVerifyTaxCodeHint.
  ///
  /// In en, this message translates to:
  /// **'10 digits, branches add -001'**
  String get msVerifyTaxCodeHint;

  /// No description provided for @msVerifyTaxCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'A tax code has 10 digits; branches add -001.'**
  String get msVerifyTaxCodeInvalid;

  /// No description provided for @msVerifyDocs.
  ///
  /// In en, this message translates to:
  /// **'Business licence photos'**
  String get msVerifyDocs;

  /// No description provided for @msVerifyDocsHint.
  ///
  /// In en, this message translates to:
  /// **'1-3 clear photos showing all four corners. Only RoundStore can see them.'**
  String get msVerifyDocsHint;

  /// No description provided for @msVerifyDocsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo of the licence.'**
  String get msVerifyDocsRequired;

  /// No description provided for @msVerifyAddDoc.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get msVerifyAddDoc;

  /// No description provided for @msVerifySubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for verification'**
  String get msVerifySubmit;

  /// No description provided for @msVerifySent.
  ///
  /// In en, this message translates to:
  /// **'Verification request sent.'**
  String get msVerifySent;

  /// No description provided for @msVerifyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification in review'**
  String get msVerifyPendingTitle;

  /// No description provided for @msVerifyPendingBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore is checking your business licence. This usually takes 1-2 working days.'**
  String get msVerifyPendingBody;

  /// No description provided for @msVerifyRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification not approved'**
  String get msVerifyRejectedTitle;

  /// No description provided for @msVerifyRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}. Add the missing documents and send again below.'**
  String msVerifyRejectedBody(String reason);

  /// No description provided for @msViewPublic.
  ///
  /// In en, this message translates to:
  /// **'View shop page'**
  String get msViewPublic;

  /// No description provided for @msPosters.
  ///
  /// In en, this message translates to:
  /// **'Shop posters'**
  String get msPosters;

  /// No description provided for @msPostersBody.
  ///
  /// In en, this message translates to:
  /// **'Promote your shop with posters on your shop page. Verified shops also show on Trusted shops.'**
  String get msPostersBody;

  /// No description provided for @msSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get msSave;

  /// No description provided for @msSaved.
  ///
  /// In en, this message translates to:
  /// **'Shop details saved'**
  String get msSaved;

  /// No description provided for @msErrExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a shop page.'**
  String get msErrExists;

  /// No description provided for @msErrImage.
  ///
  /// In en, this message translates to:
  /// **'That image is not valid. Try another one.'**
  String get msErrImage;

  /// No description provided for @msErrNameNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Shop names can\'t include phone numbers, web links or words like \"No. 1\", \"best\" or \"official\".'**
  String get msErrNameNotAllowed;

  /// No description provided for @msErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get msErrGeneric;

  /// No description provided for @followShopsTab.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get followShopsTab;

  /// No description provided for @followShopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re not following any shops yet'**
  String get followShopsEmpty;

  /// No description provided for @followShopsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Follow trusted shops to see their new listings in one place.'**
  String get followShopsEmptyHint;

  /// No description provided for @followShopsBrowse.
  ///
  /// In en, this message translates to:
  /// **'Explore trusted shops'**
  String get followShopsBrowse;

  /// No description provided for @followShopsNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String followShopsNewCount(int count);

  /// No description provided for @followShopsFollowerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String followShopsFollowerCount(int count);

  /// No description provided for @followShopsFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shops you follow'**
  String get followShopsFeedTitle;

  /// No description provided for @followShopsFeedCta.
  ///
  /// In en, this message translates to:
  /// **'See new listings'**
  String get followShopsFeedCta;

  /// No description provided for @followShopsFeedNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new listings in the last 7 days'**
  String followShopsFeedNew(int count);

  /// No description provided for @followShopsCount.
  ///
  /// In en, this message translates to:
  /// **'Following {count} shops'**
  String followShopsCount(int count);

  /// No description provided for @followShopsStripHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a shop to open its page'**
  String get followShopsStripHint;

  /// No description provided for @followShopsLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest listings'**
  String get followShopsLatest;

  /// No description provided for @followShopsLatestHint.
  ///
  /// In en, this message translates to:
  /// **'Newly posted by the shops you follow'**
  String get followShopsLatestHint;

  /// No description provided for @followShopsListingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listings yet'**
  String get followShopsListingsEmpty;

  /// No description provided for @followShopsListingsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'The shops you follow have no active listings.'**
  String get followShopsListingsEmptyHint;

  /// No description provided for @followShopsEnd.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get followShopsEnd;

  /// No description provided for @followShopsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the shops you follow'**
  String get followShopsLoadError;

  /// No description provided for @msFollowersTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop followers'**
  String get msFollowersTitle;

  /// No description provided for @msFollowersTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Followers ({count})'**
  String msFollowersTitleCount(int count);

  /// No description provided for @msFollowersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one follows your shop yet'**
  String get msFollowersEmpty;

  /// No description provided for @msFollowersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Buyers who follow your shop will show up here.'**
  String get msFollowersEmptyHint;

  /// No description provided for @msFollowedSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String msFollowedSince(String date);

  /// No description provided for @followingHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingHubTitle;

  /// No description provided for @followingHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New from shops and people you follow'**
  String get followingHubSubtitle;

  /// No description provided for @followingHubOnboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a few shops to get started'**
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
  /// **'New from shops you follow'**
  String get followingHubFeedTitle;

  /// No description provided for @followingHubFeedHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a shop to see only its listings'**
  String get followingHubFeedHint;

  /// No description provided for @followingHubAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get followingHubAll;

  /// No description provided for @followingHubOpenShop.
  ///
  /// In en, this message translates to:
  /// **'Visit shop'**
  String get followingHubOpenShop;

  /// No description provided for @followingHubSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'Shops in categories you save and follow, RoundStore partners first'**
  String get followingHubSuggestHint;

  /// No description provided for @followingHubOnboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow shops so you never miss new listings'**
  String get followingHubOnboardTitle;

  /// No description provided for @followingHubOnboardBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Follow on the shops below and their new listings will show up here.'**
  String get followingHubOnboardBody;

  /// No description provided for @followingHubBenefitFeed.
  ///
  /// In en, this message translates to:
  /// **'New listings from every shop in one place'**
  String get followingHubBenefitFeed;

  /// No description provided for @followingHubBenefitFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by shop in one tap'**
  String get followingHubBenefitFilter;

  /// No description provided for @followingHubBenefitVerified.
  ///
  /// In en, this message translates to:
  /// **'Only shops verified by RoundStore'**
  String get followingHubBenefitVerified;

  /// No description provided for @followingHubNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No shops to suggest yet'**
  String get followingHubNoSuggestions;

  /// No description provided for @followingHubSeeFeed.
  ///
  /// In en, this message translates to:
  /// **'See new listings from {count} shops'**
  String followingHubSeeFeed(int count);

  /// No description provided for @followShopsFollowerCountText.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String followShopsFollowerCountText(String count);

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
  /// **'Shops for you'**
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

  /// No description provided for @notificationsUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnreadCount(int count);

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

  /// No description provided for @notifShopApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop approved'**
  String get notifShopApprovedTitle;

  /// No description provided for @notifShopApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your shop \"{name}\" was approved. Buyers can now see your shop page.'**
  String notifShopApprovedBody(String name);

  /// No description provided for @notifShopRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop not approved'**
  String get notifShopRejectedTitle;

  /// No description provided for @notifShopRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your shop \"{name}\" was not approved. Edit your details and save to send it for review again.'**
  String notifShopRejectedBody(String name);

  /// No description provided for @notifShopVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shop is verified'**
  String get notifShopVerifiedTitle;

  /// No description provided for @notifShopVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is verified and now appears in Trusted shops.'**
  String notifShopVerifiedBody(String name);

  /// No description provided for @notifShopVerificationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification not approved'**
  String get notifShopVerificationRejectedTitle;

  /// No description provided for @notifShopVerificationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The verification request for \"{name}\" was not approved. Add the missing documents and send it again.'**
  String notifShopVerificationRejectedBody(String name);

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

  /// No description provided for @notifShopFollowerTitle.
  ///
  /// In en, this message translates to:
  /// **'New shop follower'**
  String get notifShopFollowerTitle;

  /// No description provided for @notifShopFollowerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} started following {shop}.'**
  String notifShopFollowerBody(String name, String shop);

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

  /// No description provided for @notifFollowedShopListingBody.
  ///
  /// In en, this message translates to:
  /// **'Shop {name} just posted \"{title}\".'**
  String notifFollowedShopListingBody(String name, String title);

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

  /// No description provided for @reportDescription.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get reportDescription;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Tell RoundStore what happened (optional).'**
  String get reportDetailsHint;

  /// No description provided for @reportDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add a description using at least 5 characters.'**
  String get reportDescriptionRequired;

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

  /// No description provided for @reportPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your contact details are used to handle this report. They are not shown to the seller or saved to your profile.'**
  String get reportPrivacy;

  /// No description provided for @reportClose.
  ///
  /// In en, this message translates to:
  /// **'Close report'**
  String get reportClose;

  /// No description provided for @reportDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this report?'**
  String get reportDiscardTitle;

  /// No description provided for @reportDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your unsent entries will be lost when you close.'**
  String get reportDiscardBody;

  /// No description provided for @reportContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get reportContinue;

  /// No description provided for @reportDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get reportDiscard;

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

  /// No description provided for @tradeSellToBuyer.
  ///
  /// In en, this message translates to:
  /// **'Sold to this buyer'**
  String get tradeSellToBuyer;

  /// No description provided for @tradeReceive.
  ///
  /// In en, this message translates to:
  /// **'I received the item'**
  String get tradeReceive;

  /// No description provided for @tradeWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the buyer to confirm receipt'**
  String get tradeWait;

  /// No description provided for @tradeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get tradeCancel;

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

  /// No description provided for @tradeReviewed.
  ///
  /// In en, this message translates to:
  /// **'Review submitted'**
  String get tradeReviewed;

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

  /// No description provided for @tradeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get tradeConfirm;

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
  /// **'Withdraw'**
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
  /// **'Withdraw your {price} offer?'**
  String offerWithdrawTitle(String price);

  /// No description provided for @offerStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'The seller declined {price}. You can offer another price.'**
  String offerStatusRejected(String price);

  /// No description provided for @offerStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'The {price} offer was withdrawn.'**
  String offerStatusCancelled(String price);

  /// No description provided for @offerStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'The {price} offer expired.'**
  String offerStatusExpired(String price);

  /// No description provided for @offerAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed at {price}'**
  String offerAgreed(String price);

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
  /// **'You already have a pending offer. Withdraw it before sending a new price.'**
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

  /// No description provided for @chooseSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a subcategory'**
  String get chooseSubcategory;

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
  /// **'Basic'**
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

  /// No description provided for @categoryPickerSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all categories'**
  String get categoryPickerSeeAll;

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

  /// No description provided for @bsIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply for Shop Professional'**
  String get bsIntroTitle;

  /// No description provided for @bsIntroLead.
  ///
  /// In en, this message translates to:
  /// **'Suitable if you want a shop page and Shop Professional features:'**
  String get bsIntroLead;

  /// No description provided for @bsIntroResell.
  ///
  /// In en, this message translates to:
  /// **'You buy items to resell them for a regular income or profit'**
  String get bsIntroResell;

  /// No description provided for @bsIntroNew.
  ///
  /// In en, this message translates to:
  /// **'You take pre-orders, or mostly sell brand-new or many similar items'**
  String get bsIntroNew;

  /// No description provided for @bsIntroVolume.
  ///
  /// In en, this message translates to:
  /// **'You regularly list or sell large quantities'**
  String get bsIntroVolume;

  /// No description provided for @bsIntroService.
  ///
  /// In en, this message translates to:
  /// **'You provide services'**
  String get bsIntroService;

  /// No description provided for @bsIntroBusiness.
  ///
  /// In en, this message translates to:
  /// **'You have a registered household business or company'**
  String get bsIntroBusiness;

  /// No description provided for @bsIntroStore.
  ///
  /// In en, this message translates to:
  /// **'You sell on several platforms or have a physical store'**
  String get bsIntroStore;

  /// No description provided for @bsIntroAction.
  ///
  /// In en, this message translates to:
  /// **'Find out how it works'**
  String get bsIntroAction;

  /// No description provided for @bsBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional benefits'**
  String get bsBenefitsTitle;

  /// No description provided for @bsBenefitPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own shop page'**
  String get bsBenefitPageTitle;

  /// No description provided for @bsBenefitPageBody.
  ///
  /// In en, this message translates to:
  /// **'Cover image, logo, address, opening hours and introduction. A shop name is optional.'**
  String get bsBenefitPageBody;

  /// No description provided for @bsBenefitBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner badge'**
  String get bsBenefitBadgeTitle;

  /// No description provided for @bsBenefitBadgeBody.
  ///
  /// In en, this message translates to:
  /// **'The Partner badge appears on your profile and listings while Shop Professional is active. You can submit a business licence for verification.'**
  String get bsBenefitBadgeBody;

  /// No description provided for @bsBenefitFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Post on Feeds'**
  String get bsBenefitFeedTitle;

  /// No description provided for @bsBenefitFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Post as your Shop while Professional is active. Feeds posts do not use listing allowances; Personal accounts can still view, like and comment.'**
  String get bsBenefitFeedBody;

  /// No description provided for @bsBenefitPosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Spotlight and analytics'**
  String get bsBenefitPosterTitle;

  /// No description provided for @bsBenefitPosterBody.
  ///
  /// In en, this message translates to:
  /// **'Use Spotlight and period analytics while Shop Professional is active. Promotion services are paid separately.'**
  String get bsBenefitPosterBody;

  /// No description provided for @bsAgreeLead.
  ///
  /// In en, this message translates to:
  /// **'By proceeding, you agree to the '**
  String get bsAgreeLead;

  /// No description provided for @bsTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional Agreement'**
  String get bsTermsLink;

  /// No description provided for @bsAgreeTail.
  ///
  /// In en, this message translates to:
  /// **' of RoundStore.'**
  String get bsAgreeTail;

  /// No description provided for @bsSwitchAction.
  ///
  /// In en, this message translates to:
  /// **'Apply for Shop Professional'**
  String get bsSwitchAction;

  /// No description provided for @bsRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional application'**
  String get bsRegisterTitle;

  /// No description provided for @bsRegisterBody.
  ///
  /// In en, this message translates to:
  /// **'You can leave the shop name blank. RoundStore reviews the application before making the shop page public.'**
  String get bsRegisterBody;

  /// No description provided for @bsFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free application'**
  String get bsFeeTitle;

  /// No description provided for @bsFeeBody.
  ///
  /// In en, this message translates to:
  /// **'Apply for free · Try Shop Professional for 1 month upon approval'**
  String bsFeeBody(int fee);

  /// No description provided for @bsAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the RoundStore Shop Professional Agreement'**
  String get bsAgree;

  /// No description provided for @bsAgreeRequired.
  ///
  /// In en, this message translates to:
  /// **'You need to accept the agreement to register.'**
  String get bsAgreeRequired;

  /// No description provided for @bsPayAction.
  ///
  /// In en, this message translates to:
  /// **'Submit free application'**
  String bsPayAction(int fee);

  /// No description provided for @bsNotEnoughCredits.
  ///
  /// In en, this message translates to:
  /// **'Your application could not be submitted. Applying is free; please try again.'**
  String bsNotEnoughCredits(int fee);

  /// No description provided for @bsTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get bsTopUp;

  /// No description provided for @bsDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop application submitted!'**
  String get bsDoneTitle;

  /// No description provided for @bsDoneBadge.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get bsDoneBadge;

  /// No description provided for @bsDoneFeatures.
  ///
  /// In en, this message translates to:
  /// **'While waiting for approval'**
  String get bsDoneFeatures;

  /// No description provided for @bsDoneReview.
  ///
  /// In en, this message translates to:
  /// **'RoundStore is reviewing your application. Approval starts your 30-day Shop Professional trial if you have not used a trial before.'**
  String get bsDoneReview;

  /// No description provided for @bsDonePage.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo, logo, address and opening hours to your shop page'**
  String get bsDonePage;

  /// No description provided for @bsDoneSuccess.
  ///
  /// In en, this message translates to:
  /// **'Free application submitted'**
  String get bsDoneSuccess;

  /// No description provided for @bsVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify your licence to get the tick'**
  String get bsVerifyAction;

  /// No description provided for @bsLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get bsLater;

  /// No description provided for @bsTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional Agreement'**
  String get bsTermsTitle;

  /// No description provided for @bsTermsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String bsTermsVersion(String version);

  /// No description provided for @accSwitchToShop.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional'**
  String get accSwitchToShop;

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

  /// No description provided for @profPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'RoundStore Partner'**
  String get profPartnerTitle;

  /// No description provided for @profPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'A shop registered with and approved by RoundStore'**
  String get profPartnerBody;

  /// No description provided for @profVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified shop'**
  String get profVerifiedTitle;

  /// No description provided for @profOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'Official brand'**
  String get profOfficialTitle;

  /// No description provided for @profVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'RoundStore has checked the business licence'**
  String get profVerifiedBody;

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

  /// No description provided for @profMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get profMore;

  /// No description provided for @profLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get profLess;

  /// No description provided for @profNoAbout.
  ///
  /// In en, this message translates to:
  /// **'No introduction yet.'**
  String get profNoAbout;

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
  /// **'Buyers can only make an offer at your listed price'**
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

  /// No description provided for @homeTabCertified.
  ///
  /// In en, this message translates to:
  /// **'Certified'**
  String get homeTabCertified;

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

  /// No description provided for @bsCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop category'**
  String get bsCategory;

  /// No description provided for @bsCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'What your shop mainly sells. You can still post listings in any category.'**
  String get bsCategoryHint;

  /// No description provided for @bsCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category for your shop'**
  String get bsCategoryRequired;

  /// No description provided for @feedShopTag.
  ///
  /// In en, this message translates to:
  /// **'Shop · {name}'**
  String feedShopTag(String name);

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

  /// No description provided for @profLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Shop link copied'**
  String get profLinkCopied;

  /// No description provided for @revViewContact.
  ///
  /// In en, this message translates to:
  /// **'View contact details'**
  String get revViewContact;

  /// No description provided for @revBackToProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to profile details'**
  String get revBackToProfile;

  /// No description provided for @revVerifiedBusiness.
  ///
  /// In en, this message translates to:
  /// **'Verified business'**
  String get revVerifiedBusiness;

  /// No description provided for @revOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get revOrders;

  /// No description provided for @revTabContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get revTabContact;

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

  /// No description provided for @revShowNumber.
  ///
  /// In en, this message translates to:
  /// **'Show number'**
  String get revShowNumber;

  /// No description provided for @revCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get revCopy;

  /// No description provided for @revCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get revCopied;

  /// No description provided for @revZalo.
  ///
  /// In en, this message translates to:
  /// **'Chat on Zalo'**
  String get revZalo;

  /// No description provided for @revOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get revOpenMap;

  /// No description provided for @revOpenWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open website'**
  String get revOpenWebsite;

  /// No description provided for @revOpenDaily.
  ///
  /// In en, this message translates to:
  /// **'Open every day'**
  String get revOpenDaily;

  /// No description provided for @revClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed on {days}'**
  String revClosedOn(String days);

  /// No description provided for @revNoContact.
  ///
  /// In en, this message translates to:
  /// **'This seller hasn\'t added contact details yet'**
  String get revNoContact;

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

  /// No description provided for @plansBenefitQuota.
  ///
  /// In en, this message translates to:
  /// **'×{multiplier} submissions by item group'**
  String plansBenefitQuota(String multiplier);

  /// No description provided for @plansBenefitExtraListingDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off extra listings'**
  String plansBenefitExtraListingDiscount(int percent);

  /// No description provided for @plansBenefitSpotlightDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off Spotlight · requires an active Shop Professional account'**
  String plansBenefitSpotlightDiscount(int percent);

  /// No description provided for @plansBenefitDisplayDays.
  ///
  /// In en, this message translates to:
  /// **'{percent}% extra display days'**
  String plansBenefitDisplayDays(int percent);

  /// No description provided for @plansBenefitExtendDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off display extensions'**
  String plansBenefitExtendDiscount(int percent);

  /// No description provided for @plansBenefitNoDiscount.
  ///
  /// In en, this message translates to:
  /// **'Standard pricing'**
  String get plansBenefitNoDiscount;

  /// No description provided for @plansBenefitNoExtraDays.
  ///
  /// In en, this message translates to:
  /// **'Standard display duration'**
  String get plansBenefitNoExtraDays;

  /// No description provided for @plansProfessionalDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Shop Professional discount'**
  String plansProfessionalDiscount(int percent);

  /// No description provided for @plansTaglineGrowing.
  ///
  /// In en, this message translates to:
  /// **'For growing sellers'**
  String get plansTaglineGrowing;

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
  /// **'Shop Professional'**
  String get professionalTitle;

  /// No description provided for @professionalTrialRemaining.
  ///
  /// In en, this message translates to:
  /// **'Trial · {days} days left'**
  String professionalTrialRemaining(int days);

  /// No description provided for @professionalPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until {date}'**
  String professionalPaidUntil(String date);

  /// No description provided for @professionalExpiredPersonal.
  ///
  /// In en, this message translates to:
  /// **'Shop Professional expired · Your account is now Personal'**
  String get professionalExpiredPersonal;

  /// No description provided for @professionalActivate.
  ///
  /// In en, this message translates to:
  /// **'Prepay'**
  String get professionalActivate;

  /// No description provided for @professionalRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get professionalRenew;

  /// No description provided for @professionalManage.
  ///
  /// In en, this message translates to:
  /// **'Manage Shop Professional'**
  String get professionalManage;

  /// No description provided for @professionalNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Shop name (optional)'**
  String get professionalNameOptional;

  /// No description provided for @professionalNameFallbackHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to use your display name.'**
  String get professionalNameFallbackHint;

  /// No description provided for @professionalFreeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Apply for free · Try Shop Professional for 1 month upon approval'**
  String get professionalFreeRegistration;

  /// No description provided for @professionalSubmitRegistration.
  ///
  /// In en, this message translates to:
  /// **'Submit free application'**
  String get professionalSubmitRegistration;

  /// No description provided for @professionalRegistrationError.
  ///
  /// In en, this message translates to:
  /// **'Your application could not be submitted. Please try again.'**
  String get professionalRegistrationError;

  /// No description provided for @professionalPersonalAccount.
  ///
  /// In en, this message translates to:
  /// **'Personal account'**
  String get professionalPersonalAccount;

  /// No description provided for @professionalPrepayTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepay for Shop Professional'**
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
  /// **'Paid period starts'**
  String get professionalStartsAt;

  /// No description provided for @professionalEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Paid period ends'**
  String get professionalEndsAt;

  /// No description provided for @professionalTrialPrepayHint.
  ///
  /// In en, this message translates to:
  /// **'The paid period follows any trial or paid period, as shown in the quote below.'**
  String get professionalTrialPrepayHint;

  /// No description provided for @professionalApprovalRequired.
  ///
  /// In en, this message translates to:
  /// **'Your shop application must be approved before prepaying for Shop Professional.'**
  String get professionalApprovalRequired;

  /// No description provided for @professionalOpenShop.
  ///
  /// In en, this message translates to:
  /// **'Shop application'**
  String get professionalOpenShop;

  /// No description provided for @professionalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load Shop Professional.'**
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
  /// **'Shop Professional prepayment completed.'**
  String get professionalPaymentDone;

  /// No description provided for @professionalTrialPolicy.
  ///
  /// In en, this message translates to:
  /// **'Each account receives one {days}-day trial when its application is approved.'**
  String professionalTrialPolicy(int days);

  /// No description provided for @professionalBusinessSeparate.
  ///
  /// In en, this message translates to:
  /// **'Business plans have their own expiry dates, separate from Shop Professional.'**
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

  /// No description provided for @spotlightProfessionalRequired.
  ///
  /// In en, this message translates to:
  /// **'Spotlight requires an active Shop Professional trial or subscription.'**
  String get spotlightProfessionalRequired;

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
  /// **'You can view, like and comment. Posting as a Shop requires active Shop Professional access.'**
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
  /// **'Shop Professional includes period analytics, search trends, Feed performance and a Shop assistant.'**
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
  /// **'Ask about my Shop'**
  String get insAskShop;

  /// No description provided for @insOpenDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {views, plural, =1{1 open} other{{views} opens}}'**
  String insOpenDay(String date, int views);

  /// No description provided for @listingVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Product video'**
  String get listingVideoTitle;

  /// No description provided for @listingVideoLimits.
  ///
  /// In en, this message translates to:
  /// **'1 video per listing · up to 60 seconds, 100 MB · MP4, MOV, WebM'**
  String get listingVideoLimits;

  /// No description provided for @listingVideoCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get listingVideoCancel;

  /// No description provided for @listingVideoRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get listingVideoRetry;

  /// No description provided for @listingVideoProfessional.
  ///
  /// In en, this message translates to:
  /// **'Video is only for Shop Professional accounts with an approved shop. Upgrade to add a video.'**
  String get listingVideoProfessional;

  /// No description provided for @listingVideoUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get listingVideoUpgrade;

  /// No description provided for @listingVideoNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and retry.'**
  String get listingVideoNetworkError;

  /// No description provided for @listingVideoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add video'**
  String get listingVideoAdd;

  /// No description provided for @listingVideoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove video from listing'**
  String get listingVideoRemove;

  /// No description provided for @listingVideoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get listingVideoPlay;

  /// No description provided for @listingVideoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get listingVideoPause;

  /// No description provided for @listingVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not play video. Retry'**
  String get listingVideoUnavailable;

  /// No description provided for @listingVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Video must be 100 MB or smaller.'**
  String get listingVideoTooLarge;

  /// No description provided for @listingVideoTooLong.
  ///
  /// In en, this message translates to:
  /// **'Video must be no longer than 60 seconds.'**
  String get listingVideoTooLong;

  /// No description provided for @listingVideoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the video. Check the MP4, MOV or WebM file and retry.'**
  String get listingVideoUploadError;

  /// No description provided for @spDisabled.
  ///
  /// In en, this message translates to:
  /// **'Poster submissions are temporarily unavailable. Approved posters continue until their scheduled end.'**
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
  /// **'Offer withdrawn'**
  String get offerResultCancelled;

  /// No description provided for @offerResultReviewUntil.
  ///
  /// In en, this message translates to:
  /// **'You can review each other until {date}'**
  String offerResultReviewUntil(String date);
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
