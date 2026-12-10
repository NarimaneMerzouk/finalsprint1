import 'package:flutter/material.dart';

class styling {
  styling._();

  // for the buttons:
  // before clicking :
  static const Color orange = Color(0xFF943115);

  // after clicking (hover )
  static const Color orange_hover = Color(0xFF842E15);

  // the background main color baby pink
  // c la couleur principale au dessus yaura des container form et tout qui eux seront blanc
  static const Color background_pink = Color(0xFFF5E6E1);

  // this orange is lighter for some button time ecc check design
  static const Color orange_light = Color(0xFFFFCCA8);

  // simple white for containers form etc...
  static const Color background_white = Color(0xFFFFFFFF);

  // the slighter gray that you can see in the design
  static const Color cardSurface = Color(0xFFFAF7F4);

  // border colors
  static const Color border = Color(0xFFE8E0D8);

  // greens
  // for the button
  static const Color green = Color(0xFF567064);

  // its hover
  static const Color green_hover = Color(0xFF475D53);

  // used in some buttons (un vert menthole) check the design
  static const Color green_background = Color(0xFF8BD5BE);

//TEXT

  static const Color text_primary = Color(
      0xFF231815); // Titles & headings ("Prestations & Tarifs", "Couscous royal...")
  static const Color text_secondary = Color(
      0xFF75655C); // Descriptions & units ("Agneau, poulet...", "/ personne", "Devis gratuit")
  static const Color text_orange =
      orange; // Orange text ("1500 DA", "1200 DA", "4 000 DA", active links/highlights)
  static const Color text_on_button =
      background_white; // White text inside orange / green buttons
  static const Color text_on_mint = Color(
      0xFF234237); // Dark green text inside green_background (avatar/badges)
  static const Color star_gold =
      Color(0xFF8C5308); // Stars & rating bars ("★ 4.8 / 5")

  static const String fontFamily = 'Plus Jakarta Sans';

  //for large text
  static const TextStyle title_large = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: text_primary,
  );

  // "Couscous royal pour récept...", "Farida K."
  static const TextStyle title_medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: text_primary,
  );

  // "Agneau, poulet fermier...", "36 retours d'expérience vérifiés"
  static const TextStyle body_medium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: text_secondary,
  );

  // General orange text (links, badges, highlighted labels)
  static const TextStyle orange_text = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: text_orange,
  );

  // "/ personne", "/ plateau 50 pcs", "Devis gratuit"
  static const TextStyle caption_small = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: text_secondary,
  );

  // "4.8 / 5"
  static const TextStyle rating_text = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: star_gold,
  );

  // Button labels
  static const TextStyle button_text = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: text_on_button,
  );
}
