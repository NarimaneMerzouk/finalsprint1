// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navExplore => 'Explorer';

  @override
  String get navRequests => 'Demandes';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginTitle => 'Bon retour !';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour retrouver les artisans près de chez vous.';

  @override
  String get language => 'Langue';

  @override
  String get signUpTitle => 'Bienvenue chez vous.';

  @override
  String get signUpSubtitle =>
      'Créez votre compte et donnez vie à vos projets.';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get fullNameHint => 'Votre nom';

  @override
  String get nameRequired => 'Veuillez saisir votre nom';

  @override
  String get emailLabel => 'Votre adresse e-mail';

  @override
  String get emailHint => 'vous@exemple.com';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get createAccount => 'Créer mon compte';

  @override
  String get termsNotice =>
      'En continuant, vous acceptez nos Conditions d\'utilisation\net notre Politique de confidentialité.';

  @override
  String get alreadyHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get nearby => 'À proximité';

  @override
  String get discoverProviders => 'Découvrir les prestataires';

  @override
  String get noResults => 'Aucun résultat trouvé';

  @override
  String resultsCount(int count) {
    return '$count résultats';
  }

  @override
  String loadError(String error) {
    return 'Erreur de chargement : $error';
  }

  @override
  String chatQuoteService(String providerName, String service) {
    return 'Bonjour $providerName, je souhaite un devis pour le service : $service.';
  }

  @override
  String chatQuoteRequest(String providerName, String service, String details) {
    return 'Bonjour $providerName, demande de devis pour $service : $details';
  }

  @override
  String valueLabel(String value) {
    return '$value';
  }

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get cityWilayaLabel => 'Ville / Wilaya';

  @override
  String get primaryAddressLabel => 'Adresse principale';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get mySpace => 'Mon espace';

  @override
  String get ongoingActivities => 'Activités en cours';

  @override
  String get aboutAndLegal => 'À propos & Légal';

  @override
  String get logoutFromApp => 'Se déconnecter de MoulèTask';

  @override
  String get appVersionFooter =>
      'MoulèTask Algérie v2.4.0 (Build 2024.1) • Made with pride in\nAlgeria';

  @override
  String get memberSpace => 'Espace Membre';

  @override
  String get appCountryTitle => 'MoulèTask Algérie';

  @override
  String get edit => 'Modifier';

  @override
  String get individualClient => 'Client particulier';

  @override
  String ratingSummary(String rating, int count) {
    return '$rating ($count avis)';
  }

  @override
  String get myReviewsReputation => 'Mes avis & Réputation';

  @override
  String get certifiedTrustScore => 'Score de confiance certifié';

  @override
  String get sampleReviewQuote =>
      '« Excellente communication et paiement ponctuel. Travail de peinture réalisé en toute confiance. »';

  @override
  String get savedAddresses => 'Adresses enregistrées';

  @override
  String get changeAppLanguage => 'Choisir la langue de l\'application';

  @override
  String get dataProtection => 'Protection des données';

  @override
  String get dataProtectionSubtitle => 'Conformité Loi 18-07 & CGU';

  @override
  String get helpCenterSupport => 'Centre d\'aide & Support';

  @override
  String get helpCenterSubtitle => 'Assistance 7j/7 en Algérie';

  @override
  String get leaveReviewTitle => 'Laisser un avis';

  @override
  String get missionCompleted => 'Terminée';

  @override
  String servicePrefix(String service) {
    return 'Prestation : $service';
  }

  @override
  String get amountPrefix => 'Montant : ';

  @override
  String get yourAppreciationUpper => 'VOTRE APPRÉCIATION';

  @override
  String get howWasMission => 'Comment s\'est passée la mission ?';

  @override
  String get tapStarToRate => 'Touchez une étoile pour noter';

  @override
  String get ratingVeryDisappointing => 'Très décevant';

  @override
  String get ratingDisappointing => 'Décevant';

  @override
  String get ratingFair => 'Correct';

  @override
  String get ratingVeryGood => 'Très bien';

  @override
  String get ratingExcellent => 'Prestation excellente !';

  @override
  String get selectRatingError =>
      'Choisissez une note en touchant les étoiles.';

  @override
  String get reviewPublishedSuccess => 'Merci ! Votre avis a été publié ✓';

  @override
  String get yourExperienceReview => 'Votre avis d\'expérience';

  @override
  String reviewCommentHint(String providerFirstName) {
    return 'Partagez votre retour d\'expérience avec $providerFirstName pour aider la communauté MoulèTask...';
  }

  @override
  String get resultPhotosTitle => 'Photos du résultat';

  @override
  String optionalMaxPhotos(int max) {
    return '(Optionnel, max $max)';
  }

  @override
  String photosAddedCount(int count, int max) {
    return '$count/$max ajoutée(s)';
  }

  @override
  String get addPhoto => 'Ajouter';

  @override
  String get reviewPrivacyNotice =>
      'Votre avis sera visible publiquement sur le profil du prestataire et ne peut être soumis qu\'une seule fois.';

  @override
  String get publishReviewButton => 'Publier mon avis';

  @override
  String get publishTitle => 'Publier';

  @override
  String get draftSaved => 'Brouillon enregistré';

  @override
  String get demandPublished => 'Demande publiée ✓';

  @override
  String get servicePublished => 'Service publié ✓';

  @override
  String get whichTradeLookingFor => 'Quel métier recherchez-vous ? *';

  @override
  String get demandTitleLabel => 'Titre de la demande *';

  @override
  String get demandTitleHint => 'Ex. Couscous pour 30 personnes';

  @override
  String get demandTitleError => 'Donnez un titre (5 caractères min.)';

  @override
  String get needDescriptionLabel => 'Description de votre besoin *';

  @override
  String get min50Chars => 'Min. 50 caractères';

  @override
  String get needDescriptionHint => 'Expliquez ce dont vous avez besoin…';

  @override
  String get needDescriptionHelper =>
      'Précisez les dimensions, quantités, délais ou toute contrainte utile.';

  @override
  String get photosOptionalLabel => 'Photos (optionnel)';

  @override
  String photosCountMaxFive(int count) {
    return '$count / 5 ajoutées';
  }

  @override
  String get photosDemandHelper =>
      'Des photos aident les artisans à mieux estimer.';

  @override
  String get budgetAndDeadlineLabel => 'Budget & délai';

  @override
  String get currencyDa => 'DA';

  @override
  String get maxBudgetHint => 'Budget maximum';

  @override
  String get datePlaceholder => 'jj/mm/aaaa';

  @override
  String get wantedDateHint => 'Date souhaitée';

  @override
  String get serviceLocationLabel => 'Lieu de la prestation';

  @override
  String get urgentDemandTitle => 'Demande urgente';

  @override
  String get urgentDemandSubtitle =>
      'Les artisans de votre zone seront notifiés en priorité.';

  @override
  String get publishDemandButton => 'Publier la demande';

  @override
  String get tradeCategoryLabel => 'Catégorie de métier *';

  @override
  String get detailedDescriptionLabel => 'Description détaillée *';

  @override
  String get describeServiceHint => 'Décrivez votre service…';

  @override
  String get serviceDescriptionHelper =>
      'Mentionnez vos conditions, ce qui est inclus et les éventuels suppléments.';

  @override
  String get workPhotosLabel => 'Photos de vos réalisations';

  @override
  String get acceptedFormatsHelper =>
      'Formats acceptés : JPG, PNG. Minimum 800×800 px recommandé.';

  @override
  String get indicativePricingLabel => 'Tarification indicative *';

  @override
  String get priceRequired => 'Prix requis';

  @override
  String get startingPriceHint => 'Prix de départ';

  @override
  String get unitHint => 'Unité';

  @override
  String get interventionZoneLabel => 'Zone d\'intervention';

  @override
  String get nearbyWilayasTitle => 'Déplacement en wilayas limitrophes';

  @override
  String get nearbyWilayasSubtitle =>
      'Ex. Tipaza Est, Blida Nord et Boumerdès Ouest';

  @override
  String get activeListingTitle => 'Annonce active';

  @override
  String get activeListingSubtitle =>
      'Visible immédiatement par les particuliers de votre zone.';

  @override
  String get publishServiceButton => 'Publier le service';

  @override
  String get addServiceTab => 'Ajouter un service';

  @override
  String get addDemandTab => 'Ajouter une demande';

  @override
  String get wilayaLabel => 'Wilaya';

  @override
  String get communeLabel => 'Commune';

  @override
  String get requiredField => 'Requis';

  @override
  String get retryButton => 'Réessayer';

  @override
  String get wilayasUnavailable => 'Aucune wilaya disponible';

  @override
  String get saveAsDraftButton => 'Enregistrer comme brouillon';

  @override
  String get catCookingCatering => 'Cuisine & Traiteur';

  @override
  String get catPainting => 'Peinture';

  @override
  String get catPlumbing => 'Plomberie';

  @override
  String get catCarpentry => 'Menuiserie';

  @override
  String get catElectricity => 'Électricité';

  @override
  String get catOtherTrades => 'Autres métiers';

  @override
  String get subTraditionalCatering => 'Cuisine traditionnelle & traiteur';

  @override
  String get subPastryCakes => 'Pâtisserie & gâteaux';

  @override
  String get subHomeCooking => 'Cuisine à domicile';

  @override
  String get subInteriorPainting => 'Peinture intérieure';

  @override
  String get subExteriorPainting => 'Peinture extérieure';

  @override
  String get subWallDecoration => 'Décoration murale';

  @override
  String get subLeakRepair => 'Dépannage fuite';

  @override
  String get subSanitaryInstall => 'Installation sanitaire';

  @override
  String get subWaterHeater => 'Chauffe-eau';

  @override
  String get subCustomFurniture => 'Meubles sur mesure';

  @override
  String get subDoorsWindows => 'Portes & fenêtres';

  @override
  String get subWoodRepair => 'Réparation bois';

  @override
  String get subElectricalInstall => 'Installation électrique';

  @override
  String get subTroubleshooting => 'Dépannage';

  @override
  String get subAirConditioning => 'Climatisation';

  @override
  String get subMasonry => 'Maçonnerie';

  @override
  String get subTiling => 'Carrelage';

  @override
  String get subGardening => 'Jardinage';

  @override
  String get subOther => 'Autre';

  @override
  String get unitPerPerson => '/ personne';

  @override
  String get unitPerHour => '/ heure';

  @override
  String get unitPerDay => '/ jour';

  @override
  String get unitPerTray => '/ plateau';

  @override
  String get unitPerSqm => '/ m²';

  @override
  String get unitPerProject => '/ projet';

  @override
  String get closureScreenTitle => '10. Clôture & Montant Final';

  @override
  String get reportDisagreementTitle => 'Signaler un désaccord';

  @override
  String get reportDisagreementBody =>
      'Cette fonctionnalité sera bientôt disponible. Contactez l\'assistance MoulèTask en attendant.';

  @override
  String get close => 'Fermer';

  @override
  String get missionCompletedByProvider =>
      'Mission terminée par le prestataire';

  @override
  String get closureIntroPrefix =>
      'Validation des travaux et enregistrement du montant final pour ';

  @override
  String get stepArtisanDeclaration => 'Déclaration\nartisan';

  @override
  String get stepClientConfirmation => 'Confirmation\nclient';

  @override
  String get stepReviewReceipt => 'Avis &\nReçu';

  @override
  String get wilayaAlgiers => 'Wilaya d\'Alger';

  @override
  String initialQuoteSummary(String date, String price) {
    return '$date • Devis initial : $price';
  }

  @override
  String get endOfWorkPhotosTitle => 'Photos de fin de chantier transmises';

  @override
  String photosCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: '0 photo',
    );
    return '$_temp0';
  }

  @override
  String get noPhotosSubmitted => 'Aucune photo transmise pour cette mission.';

  @override
  String get financialBreakdownTitle => 'Décompte financier';

  @override
  String get matchesEstimateBadge => 'Conforme à l\'estimation';

  @override
  String get mainServiceLine => 'Prestation principale';

  @override
  String get materialsSuppliesLine => 'Matériel & fournitures';

  @override
  String get materialsAgreedViaChat => 'Matériel convenu par chat';

  @override
  String get finalTotalToPayUpper => 'MONTANT TOTAL FINAL À RÉGLER';

  @override
  String get validatedByArtisan => 'Validé par l\'artisan';

  @override
  String get handToHandPaymentTitle => 'Paiement en main propre';

  @override
  String cashDirectlyToProvider(String firstName) {
    return 'Espèces (Dinars Algériens) directement à $firstName.';
  }

  @override
  String get mutualValidationTitle => 'Validation contradictoire';

  @override
  String get workExecutedProperlyTitle => 'Travaux exécutés conformément';

  @override
  String get workExecutedProperlySubtitle =>
      'Le nettoyage du chantier et la qualité du travail ont été vérifiés.';

  @override
  String get cashPaymentDoneTitle => 'Règlement en espèces effectué';

  @override
  String cashPaymentDoneSubtitle(String amount) {
    return 'La somme de $amount a été remise en main propre à l\'artisan.';
  }

  @override
  String get guaranteeClosureTitle => 'Garantie & Clôture MoulèTask';

  @override
  String guaranteeClosureBody(String firstName) {
    return 'Cette validation génère votre reçu numérique officiel et débloque le droit de déposer un avis certifié sur le profil de $firstName.';
  }

  @override
  String get confirmWorkUnlockReviewButton =>
      'Confirmer la fin des travaux & Débloquer l\'avis';

  @override
  String get reportDisagreementButton => 'Signaler un désaccord sur le montant';

  @override
  String get dishRoyalCouscous => 'Couscous royal d\'Alger';

  @override
  String get dishChickenRechta => 'Rechta algéroise au poulet';

  @override
  String get dishSweetsTeaTray => 'Plateau de douceurs & thé';

  @override
  String get pleaseEnterAddress => 'Veuillez saisir une adresse.';

  @override
  String requestSentSummary(String dish, String date, String time) {
    return 'Demande envoyée : $dish, $date à $time';
  }

  @override
  String get sendFailedRetry => 'Échec de l\'envoi. Veuillez réessayer.';

  @override
  String get dishLabel => 'Plat';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Heure';

  @override
  String get addressLabel => 'Adresse';

  @override
  String get editLowercase => 'modifier';

  @override
  String get indicativeEstimate => 'Estimation indicative';

  @override
  String get sendingInProgress => 'Envoi en cours...';

  @override
  String get sendRequestButton => 'Envoyer la demande';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusArchived => 'Archivées';

  @override
  String get noRequestsHereYet => 'Aucune demande ici pour le moment.';

  @override
  String get offlineRequestsSavedLocally =>
      'Hors ligne : les demandes et modifications sont enregistrées localement. Synchronisation automatique au retour de la connexion.';

  @override
  String get problemWithRequest => 'Un problème avec une demande ?';

  @override
  String get assistanceLink => 'Assistance';

  @override
  String get demandTab => 'Demande';

  @override
  String get serviceTab => 'Service';

  @override
  String get acceptButton => 'Accepter';

  @override
  String get declineButton => 'Refuser';

  @override
  String get requestAcceptedSnack => 'Demande acceptée';

  @override
  String get requestDeclinedSnack => 'Demande refusée';

  @override
  String get chatWithClientButton => 'Discuter avec le client';

  @override
  String get chatWithProviderButton => 'Discuter avec le prestataire';

  @override
  String get seeDetailsButton => 'Voir les détails';
}
