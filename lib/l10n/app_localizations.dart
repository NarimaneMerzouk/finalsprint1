import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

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
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get navExplore;

  /// No description provided for @navRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get navRequests;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver les artisans près de chez vous.'**
  String get loginSubtitle;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @signUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue chez vous.'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte et donnez vie à vos projets.'**
  String get signUpSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get fullNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre nom'**
  String get nameRequired;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse e-mail'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'vous@exemple.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsMismatch;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createAccount;

  /// No description provided for @termsNotice.
  ///
  /// In fr, this message translates to:
  /// **'En continuant, vous acceptez nos Conditions d\'utilisation\net notre Politique de confidentialité.'**
  String get termsNotice;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get alreadyHaveAccount;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @nearby.
  ///
  /// In fr, this message translates to:
  /// **'À proximité'**
  String get nearby;

  /// No description provided for @discoverProviders.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir les prestataires'**
  String get discoverProviders;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat trouvé'**
  String get noResults;

  /// No description provided for @resultsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} résultats'**
  String resultsCount(int count);

  /// No description provided for @loadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement : {error}'**
  String loadError(String error);

  /// No description provided for @chatQuoteService.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {providerName}, je souhaite un devis pour le service : {service}.'**
  String chatQuoteService(String providerName, String service);

  /// No description provided for @chatQuoteRequest.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {providerName}, demande de devis pour {service} : {details}'**
  String chatQuoteRequest(String providerName, String service, String details);

  /// No description provided for @valueLabel.
  ///
  /// In fr, this message translates to:
  /// **'{value}'**
  String valueLabel(String value);

  /// No description provided for @editProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfileTitle;

  /// No description provided for @cityWilayaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville / Wilaya'**
  String get cityWilayaLabel;

  /// No description provided for @primaryAddressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse principale'**
  String get primaryAddressLabel;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @mySpace.
  ///
  /// In fr, this message translates to:
  /// **'Mon espace'**
  String get mySpace;

  /// No description provided for @ongoingActivities.
  ///
  /// In fr, this message translates to:
  /// **'Activités en cours'**
  String get ongoingActivities;

  /// No description provided for @aboutAndLegal.
  ///
  /// In fr, this message translates to:
  /// **'À propos & Légal'**
  String get aboutAndLegal;

  /// No description provided for @logoutFromApp.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de MoulèTask'**
  String get logoutFromApp;

  /// No description provided for @appVersionFooter.
  ///
  /// In fr, this message translates to:
  /// **'MoulèTask Algérie v2.4.0 (Build 2024.1) • Made with pride in\nAlgeria'**
  String get appVersionFooter;

  /// No description provided for @memberSpace.
  ///
  /// In fr, this message translates to:
  /// **'Espace Membre'**
  String get memberSpace;

  /// No description provided for @appCountryTitle.
  ///
  /// In fr, this message translates to:
  /// **'MoulèTask Algérie'**
  String get appCountryTitle;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @individualClient.
  ///
  /// In fr, this message translates to:
  /// **'Client particulier'**
  String get individualClient;

  /// No description provided for @ratingSummary.
  ///
  /// In fr, this message translates to:
  /// **'{rating} ({count} avis)'**
  String ratingSummary(String rating, int count);

  /// No description provided for @myReviewsReputation.
  ///
  /// In fr, this message translates to:
  /// **'Mes avis & Réputation'**
  String get myReviewsReputation;

  /// No description provided for @certifiedTrustScore.
  ///
  /// In fr, this message translates to:
  /// **'Score de confiance certifié'**
  String get certifiedTrustScore;

  /// No description provided for @sampleReviewQuote.
  ///
  /// In fr, this message translates to:
  /// **'« Excellente communication et paiement ponctuel. Travail de peinture réalisé en toute confiance. »'**
  String get sampleReviewQuote;

  /// No description provided for @savedAddresses.
  ///
  /// In fr, this message translates to:
  /// **'Adresses enregistrées'**
  String get savedAddresses;

  /// No description provided for @changeAppLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue de l\'application'**
  String get changeAppLanguage;

  /// No description provided for @dataProtection.
  ///
  /// In fr, this message translates to:
  /// **'Protection des données'**
  String get dataProtection;

  /// No description provided for @dataProtectionSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Conformité Loi 18-07 & CGU'**
  String get dataProtectionSubtitle;

  /// No description provided for @helpCenterSupport.
  ///
  /// In fr, this message translates to:
  /// **'Centre d\'aide & Support'**
  String get helpCenterSupport;

  /// No description provided for @helpCenterSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistance 7j/7 en Algérie'**
  String get helpCenterSubtitle;

  /// No description provided for @leaveReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Laisser un avis'**
  String get leaveReviewTitle;

  /// No description provided for @missionCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get missionCompleted;

  /// No description provided for @servicePrefix.
  ///
  /// In fr, this message translates to:
  /// **'Prestation : {service}'**
  String servicePrefix(String service);

  /// No description provided for @amountPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Montant : '**
  String get amountPrefix;

  /// No description provided for @yourAppreciationUpper.
  ///
  /// In fr, this message translates to:
  /// **'VOTRE APPRÉCIATION'**
  String get yourAppreciationUpper;

  /// No description provided for @howWasMission.
  ///
  /// In fr, this message translates to:
  /// **'Comment s\'est passée la mission ?'**
  String get howWasMission;

  /// No description provided for @tapStarToRate.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une étoile pour noter'**
  String get tapStarToRate;

  /// No description provided for @ratingVeryDisappointing.
  ///
  /// In fr, this message translates to:
  /// **'Très décevant'**
  String get ratingVeryDisappointing;

  /// No description provided for @ratingDisappointing.
  ///
  /// In fr, this message translates to:
  /// **'Décevant'**
  String get ratingDisappointing;

  /// No description provided for @ratingFair.
  ///
  /// In fr, this message translates to:
  /// **'Correct'**
  String get ratingFair;

  /// No description provided for @ratingVeryGood.
  ///
  /// In fr, this message translates to:
  /// **'Très bien'**
  String get ratingVeryGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In fr, this message translates to:
  /// **'Prestation excellente !'**
  String get ratingExcellent;

  /// No description provided for @selectRatingError.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une note en touchant les étoiles.'**
  String get selectRatingError;

  /// No description provided for @reviewPublishedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre avis a été publié ✓'**
  String get reviewPublishedSuccess;

  /// No description provided for @yourExperienceReview.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis d\'expérience'**
  String get yourExperienceReview;

  /// No description provided for @reviewCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Partagez votre retour d\'expérience avec {providerFirstName} pour aider la communauté MoulèTask...'**
  String reviewCommentHint(String providerFirstName);

  /// No description provided for @resultPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos du résultat'**
  String get resultPhotosTitle;

  /// No description provided for @optionalMaxPhotos.
  ///
  /// In fr, this message translates to:
  /// **'(Optionnel, max {max})'**
  String optionalMaxPhotos(int max);

  /// No description provided for @photosAddedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count}/{max} ajoutée(s)'**
  String photosAddedCount(int count, int max);

  /// No description provided for @addPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addPhoto;

  /// No description provided for @reviewPrivacyNotice.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis sera visible publiquement sur le profil du prestataire et ne peut être soumis qu\'une seule fois.'**
  String get reviewPrivacyNotice;

  /// No description provided for @publishReviewButton.
  ///
  /// In fr, this message translates to:
  /// **'Publier mon avis'**
  String get publishReviewButton;

  /// No description provided for @publishTitle.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get publishTitle;

  /// No description provided for @draftSaved.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon enregistré'**
  String get draftSaved;

  /// No description provided for @demandPublished.
  ///
  /// In fr, this message translates to:
  /// **'Demande publiée ✓'**
  String get demandPublished;

  /// No description provided for @servicePublished.
  ///
  /// In fr, this message translates to:
  /// **'Service publié ✓'**
  String get servicePublished;

  /// No description provided for @whichTradeLookingFor.
  ///
  /// In fr, this message translates to:
  /// **'Quel métier recherchez-vous ? *'**
  String get whichTradeLookingFor;

  /// No description provided for @demandTitleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la demande *'**
  String get demandTitleLabel;

  /// No description provided for @demandTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Couscous pour 30 personnes'**
  String get demandTitleHint;

  /// No description provided for @demandTitleError.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un titre (5 caractères min.)'**
  String get demandTitleError;

  /// No description provided for @needDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description de votre besoin *'**
  String get needDescriptionLabel;

  /// No description provided for @min50Chars.
  ///
  /// In fr, this message translates to:
  /// **'Min. 50 caractères'**
  String get min50Chars;

  /// No description provided for @needDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez ce dont vous avez besoin…'**
  String get needDescriptionHint;

  /// No description provided for @needDescriptionHelper.
  ///
  /// In fr, this message translates to:
  /// **'Précisez les dimensions, quantités, délais ou toute contrainte utile.'**
  String get needDescriptionHelper;

  /// No description provided for @photosOptionalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photos (optionnel)'**
  String get photosOptionalLabel;

  /// No description provided for @photosCountMaxFive.
  ///
  /// In fr, this message translates to:
  /// **'{count} / 5 ajoutées'**
  String photosCountMaxFive(int count);

  /// No description provided for @photosDemandHelper.
  ///
  /// In fr, this message translates to:
  /// **'Des photos aident les artisans à mieux estimer.'**
  String get photosDemandHelper;

  /// No description provided for @budgetAndDeadlineLabel.
  ///
  /// In fr, this message translates to:
  /// **'Budget & délai'**
  String get budgetAndDeadlineLabel;

  /// No description provided for @currencyDa.
  ///
  /// In fr, this message translates to:
  /// **'DA'**
  String get currencyDa;

  /// No description provided for @maxBudgetHint.
  ///
  /// In fr, this message translates to:
  /// **'Budget maximum'**
  String get maxBudgetHint;

  /// No description provided for @datePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'jj/mm/aaaa'**
  String get datePlaceholder;

  /// No description provided for @wantedDateHint.
  ///
  /// In fr, this message translates to:
  /// **'Date souhaitée'**
  String get wantedDateHint;

  /// No description provided for @serviceLocationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Lieu de la prestation'**
  String get serviceLocationLabel;

  /// No description provided for @urgentDemandTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande urgente'**
  String get urgentDemandTitle;

  /// No description provided for @urgentDemandSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les artisans de votre zone seront notifiés en priorité.'**
  String get urgentDemandSubtitle;

  /// No description provided for @publishDemandButton.
  ///
  /// In fr, this message translates to:
  /// **'Publier la demande'**
  String get publishDemandButton;

  /// No description provided for @tradeCategoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie de métier *'**
  String get tradeCategoryLabel;

  /// No description provided for @detailedDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description détaillée *'**
  String get detailedDescriptionLabel;

  /// No description provided for @describeServiceHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre service…'**
  String get describeServiceHint;

  /// No description provided for @serviceDescriptionHelper.
  ///
  /// In fr, this message translates to:
  /// **'Mentionnez vos conditions, ce qui est inclus et les éventuels suppléments.'**
  String get serviceDescriptionHelper;

  /// No description provided for @workPhotosLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photos de vos réalisations'**
  String get workPhotosLabel;

  /// No description provided for @acceptedFormatsHelper.
  ///
  /// In fr, this message translates to:
  /// **'Formats acceptés : JPG, PNG. Minimum 800×800 px recommandé.'**
  String get acceptedFormatsHelper;

  /// No description provided for @indicativePricingLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tarification indicative *'**
  String get indicativePricingLabel;

  /// No description provided for @priceRequired.
  ///
  /// In fr, this message translates to:
  /// **'Prix requis'**
  String get priceRequired;

  /// No description provided for @startingPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'Prix de départ'**
  String get startingPriceHint;

  /// No description provided for @unitHint.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get unitHint;

  /// No description provided for @interventionZoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Zone d\'intervention'**
  String get interventionZoneLabel;

  /// No description provided for @nearbyWilayasTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déplacement en wilayas limitrophes'**
  String get nearbyWilayasTitle;

  /// No description provided for @nearbyWilayasSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Tipaza Est, Blida Nord et Boumerdès Ouest'**
  String get nearbyWilayasSubtitle;

  /// No description provided for @activeListingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annonce active'**
  String get activeListingTitle;

  /// No description provided for @activeListingSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Visible immédiatement par les particuliers de votre zone.'**
  String get activeListingSubtitle;

  /// No description provided for @publishServiceButton.
  ///
  /// In fr, this message translates to:
  /// **'Publier le service'**
  String get publishServiceButton;

  /// No description provided for @addServiceTab.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un service'**
  String get addServiceTab;

  /// No description provided for @addDemandTab.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une demande'**
  String get addDemandTab;

  /// No description provided for @wilayaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Wilaya'**
  String get wilayaLabel;

  /// No description provided for @communeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get communeLabel;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Requis'**
  String get requiredField;

  /// No description provided for @retryButton.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retryButton;

  /// No description provided for @wilayasUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune wilaya disponible'**
  String get wilayasUnavailable;

  /// No description provided for @saveAsDraftButton.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer comme brouillon'**
  String get saveAsDraftButton;

  /// No description provided for @catCookingCatering.
  ///
  /// In fr, this message translates to:
  /// **'Cuisine & Traiteur'**
  String get catCookingCatering;

  /// No description provided for @catPainting.
  ///
  /// In fr, this message translates to:
  /// **'Peinture'**
  String get catPainting;

  /// No description provided for @catPlumbing.
  ///
  /// In fr, this message translates to:
  /// **'Plomberie'**
  String get catPlumbing;

  /// No description provided for @catCarpentry.
  ///
  /// In fr, this message translates to:
  /// **'Menuiserie'**
  String get catCarpentry;

  /// No description provided for @catElectricity.
  ///
  /// In fr, this message translates to:
  /// **'Électricité'**
  String get catElectricity;

  /// No description provided for @catOtherTrades.
  ///
  /// In fr, this message translates to:
  /// **'Autres métiers'**
  String get catOtherTrades;

  /// No description provided for @subTraditionalCatering.
  ///
  /// In fr, this message translates to:
  /// **'Cuisine traditionnelle & traiteur'**
  String get subTraditionalCatering;

  /// No description provided for @subPastryCakes.
  ///
  /// In fr, this message translates to:
  /// **'Pâtisserie & gâteaux'**
  String get subPastryCakes;

  /// No description provided for @subHomeCooking.
  ///
  /// In fr, this message translates to:
  /// **'Cuisine à domicile'**
  String get subHomeCooking;

  /// No description provided for @subInteriorPainting.
  ///
  /// In fr, this message translates to:
  /// **'Peinture intérieure'**
  String get subInteriorPainting;

  /// No description provided for @subExteriorPainting.
  ///
  /// In fr, this message translates to:
  /// **'Peinture extérieure'**
  String get subExteriorPainting;

  /// No description provided for @subWallDecoration.
  ///
  /// In fr, this message translates to:
  /// **'Décoration murale'**
  String get subWallDecoration;

  /// No description provided for @subLeakRepair.
  ///
  /// In fr, this message translates to:
  /// **'Dépannage fuite'**
  String get subLeakRepair;

  /// No description provided for @subSanitaryInstall.
  ///
  /// In fr, this message translates to:
  /// **'Installation sanitaire'**
  String get subSanitaryInstall;

  /// No description provided for @subWaterHeater.
  ///
  /// In fr, this message translates to:
  /// **'Chauffe-eau'**
  String get subWaterHeater;

  /// No description provided for @subCustomFurniture.
  ///
  /// In fr, this message translates to:
  /// **'Meubles sur mesure'**
  String get subCustomFurniture;

  /// No description provided for @subDoorsWindows.
  ///
  /// In fr, this message translates to:
  /// **'Portes & fenêtres'**
  String get subDoorsWindows;

  /// No description provided for @subWoodRepair.
  ///
  /// In fr, this message translates to:
  /// **'Réparation bois'**
  String get subWoodRepair;

  /// No description provided for @subElectricalInstall.
  ///
  /// In fr, this message translates to:
  /// **'Installation électrique'**
  String get subElectricalInstall;

  /// No description provided for @subTroubleshooting.
  ///
  /// In fr, this message translates to:
  /// **'Dépannage'**
  String get subTroubleshooting;

  /// No description provided for @subAirConditioning.
  ///
  /// In fr, this message translates to:
  /// **'Climatisation'**
  String get subAirConditioning;

  /// No description provided for @subMasonry.
  ///
  /// In fr, this message translates to:
  /// **'Maçonnerie'**
  String get subMasonry;

  /// No description provided for @subTiling.
  ///
  /// In fr, this message translates to:
  /// **'Carrelage'**
  String get subTiling;

  /// No description provided for @subGardening.
  ///
  /// In fr, this message translates to:
  /// **'Jardinage'**
  String get subGardening;

  /// No description provided for @subOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get subOther;

  /// No description provided for @unitPerPerson.
  ///
  /// In fr, this message translates to:
  /// **'/ personne'**
  String get unitPerPerson;

  /// No description provided for @unitPerHour.
  ///
  /// In fr, this message translates to:
  /// **'/ heure'**
  String get unitPerHour;

  /// No description provided for @unitPerDay.
  ///
  /// In fr, this message translates to:
  /// **'/ jour'**
  String get unitPerDay;

  /// No description provided for @unitPerTray.
  ///
  /// In fr, this message translates to:
  /// **'/ plateau'**
  String get unitPerTray;

  /// No description provided for @unitPerSqm.
  ///
  /// In fr, this message translates to:
  /// **'/ m²'**
  String get unitPerSqm;

  /// No description provided for @unitPerProject.
  ///
  /// In fr, this message translates to:
  /// **'/ projet'**
  String get unitPerProject;

  /// No description provided for @closureScreenTitle.
  ///
  /// In fr, this message translates to:
  /// **'10. Clôture & Montant Final'**
  String get closureScreenTitle;

  /// No description provided for @reportDisagreementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un désaccord'**
  String get reportDisagreementTitle;

  /// No description provided for @reportDisagreementBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité sera bientôt disponible. Contactez l\'assistance MoulèTask en attendant.'**
  String get reportDisagreementBody;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @missionCompletedByProvider.
  ///
  /// In fr, this message translates to:
  /// **'Mission terminée par le prestataire'**
  String get missionCompletedByProvider;

  /// No description provided for @closureIntroPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Validation des travaux et enregistrement du montant final pour '**
  String get closureIntroPrefix;

  /// No description provided for @stepArtisanDeclaration.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration\nartisan'**
  String get stepArtisanDeclaration;

  /// No description provided for @stepClientConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation\nclient'**
  String get stepClientConfirmation;

  /// No description provided for @stepReviewReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Avis &\nReçu'**
  String get stepReviewReceipt;

  /// No description provided for @wilayaAlgiers.
  ///
  /// In fr, this message translates to:
  /// **'Wilaya d\'Alger'**
  String get wilayaAlgiers;

  /// No description provided for @initialQuoteSummary.
  ///
  /// In fr, this message translates to:
  /// **'{date} • Devis initial : {price}'**
  String initialQuoteSummary(String date, String price);

  /// No description provided for @endOfWorkPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos de fin de chantier transmises'**
  String get endOfWorkPhotosTitle;

  /// No description provided for @photosCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 photo} =1{1 photo} other{{count} photos}}'**
  String photosCountLabel(int count);

  /// No description provided for @noPhotosSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Aucune photo transmise pour cette mission.'**
  String get noPhotosSubmitted;

  /// No description provided for @financialBreakdownTitle.
  ///
  /// In fr, this message translates to:
  /// **'Décompte financier'**
  String get financialBreakdownTitle;

  /// No description provided for @matchesEstimateBadge.
  ///
  /// In fr, this message translates to:
  /// **'Conforme à l\'estimation'**
  String get matchesEstimateBadge;

  /// No description provided for @mainServiceLine.
  ///
  /// In fr, this message translates to:
  /// **'Prestation principale'**
  String get mainServiceLine;

  /// No description provided for @materialsSuppliesLine.
  ///
  /// In fr, this message translates to:
  /// **'Matériel & fournitures'**
  String get materialsSuppliesLine;

  /// No description provided for @materialsAgreedViaChat.
  ///
  /// In fr, this message translates to:
  /// **'Matériel convenu par chat'**
  String get materialsAgreedViaChat;

  /// No description provided for @finalTotalToPayUpper.
  ///
  /// In fr, this message translates to:
  /// **'MONTANT TOTAL FINAL À RÉGLER'**
  String get finalTotalToPayUpper;

  /// No description provided for @validatedByArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Validé par l\'artisan'**
  String get validatedByArtisan;

  /// No description provided for @handToHandPaymentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en main propre'**
  String get handToHandPaymentTitle;

  /// No description provided for @cashDirectlyToProvider.
  ///
  /// In fr, this message translates to:
  /// **'Espèces (Dinars Algériens) directement à {firstName}.'**
  String cashDirectlyToProvider(String firstName);

  /// No description provided for @mutualValidationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Validation contradictoire'**
  String get mutualValidationTitle;

  /// No description provided for @workExecutedProperlyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Travaux exécutés conformément'**
  String get workExecutedProperlyTitle;

  /// No description provided for @workExecutedProperlySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le nettoyage du chantier et la qualité du travail ont été vérifiés.'**
  String get workExecutedProperlySubtitle;

  /// No description provided for @cashPaymentDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Règlement en espèces effectué'**
  String get cashPaymentDoneTitle;

  /// No description provided for @cashPaymentDoneSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'La somme de {amount} a été remise en main propre à l\'artisan.'**
  String cashPaymentDoneSubtitle(String amount);

  /// No description provided for @guaranteeClosureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Garantie & Clôture MoulèTask'**
  String get guaranteeClosureTitle;

  /// No description provided for @guaranteeClosureBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette validation génère votre reçu numérique officiel et débloque le droit de déposer un avis certifié sur le profil de {firstName}.'**
  String guaranteeClosureBody(String firstName);

  /// No description provided for @confirmWorkUnlockReviewButton.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la fin des travaux & Débloquer l\'avis'**
  String get confirmWorkUnlockReviewButton;

  /// No description provided for @reportDisagreementButton.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un désaccord sur le montant'**
  String get reportDisagreementButton;

  /// No description provided for @dishRoyalCouscous.
  ///
  /// In fr, this message translates to:
  /// **'Couscous royal d\'Alger'**
  String get dishRoyalCouscous;

  /// No description provided for @dishChickenRechta.
  ///
  /// In fr, this message translates to:
  /// **'Rechta algéroise au poulet'**
  String get dishChickenRechta;

  /// No description provided for @dishSweetsTeaTray.
  ///
  /// In fr, this message translates to:
  /// **'Plateau de douceurs & thé'**
  String get dishSweetsTeaTray;

  /// No description provided for @pleaseEnterAddress.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir une adresse.'**
  String get pleaseEnterAddress;

  /// No description provided for @requestSentSummary.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée : {dish}, {date} à {time}'**
  String requestSentSummary(String dish, String date, String time);

  /// No description provided for @sendFailedRetry.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'envoi. Veuillez réessayer.'**
  String get sendFailedRetry;

  /// No description provided for @dishLabel.
  ///
  /// In fr, this message translates to:
  /// **'Plat'**
  String get dishLabel;

  /// No description provided for @dateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get timeLabel;

  /// No description provided for @addressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get addressLabel;

  /// No description provided for @editLowercase.
  ///
  /// In fr, this message translates to:
  /// **'modifier'**
  String get editLowercase;

  /// No description provided for @indicativeEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Estimation indicative'**
  String get indicativeEstimate;

  /// No description provided for @sendingInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours...'**
  String get sendingInProgress;

  /// No description provided for @sendRequestButton.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get sendRequestButton;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivées'**
  String get statusArchived;

  /// No description provided for @noRequestsHereYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande ici pour le moment.'**
  String get noRequestsHereYet;

  /// No description provided for @offlineRequestsSavedLocally.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : les demandes et modifications sont enregistrées localement. Synchronisation automatique au retour de la connexion.'**
  String get offlineRequestsSavedLocally;

  /// No description provided for @problemWithRequest.
  ///
  /// In fr, this message translates to:
  /// **'Un problème avec une demande ?'**
  String get problemWithRequest;

  /// No description provided for @assistanceLink.
  ///
  /// In fr, this message translates to:
  /// **'Assistance'**
  String get assistanceLink;

  /// No description provided for @demandTab.
  ///
  /// In fr, this message translates to:
  /// **'Demande'**
  String get demandTab;

  /// No description provided for @serviceTab.
  ///
  /// In fr, this message translates to:
  /// **'Service'**
  String get serviceTab;

  /// No description provided for @acceptButton.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptButton;

  /// No description provided for @declineButton.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get declineButton;

  /// No description provided for @requestAcceptedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Demande acceptée'**
  String get requestAcceptedSnack;

  /// No description provided for @requestDeclinedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get requestDeclinedSnack;

  /// No description provided for @chatWithClientButton.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec le client'**
  String get chatWithClientButton;

  /// No description provided for @chatWithProviderButton.
  ///
  /// In fr, this message translates to:
  /// **'Discuter avec le prestataire'**
  String get chatWithProviderButton;

  /// No description provided for @seeDetailsButton.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails'**
  String get seeDetailsButton;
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
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
