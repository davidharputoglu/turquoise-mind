import 'package:flutter/material.dart';
import 'flag_emblem.dart';

/// Comment un thème de runes se débloque :
/// - [gamesPlayed] : après avoir terminé un certain nombre de parties en
///   style runique (n'importe quel jeu) — récompense la régularité.
/// - [scoreThreshold] : en atteignant un score minimum dans une seule
///   partie en style runique — récompense la performance.
enum RuneUnlockType { gamesPlayed, scoreThreshold }

/// Un thème visuel pour l'habillage des runes turciques anciennes
/// (couleur des glyphes, teinte de fond, drapeau stylisé), utilisable
/// partout où des runes sont affichées : filigrane, tuiles runiques du
/// Mahjong, etc.
class RuneTheme {
  final String id;
  final String nameKey; // clé i18n, section "rune_themes"
  final Color glyphColor;
  final Color accentColor;
  final FlagEmblem flagEmblem;
  final RuneUnlockType unlockType;
  final int threshold;
  final bool isAlwaysUnlocked;

  const RuneTheme({
    required this.id,
    required this.nameKey,
    required this.glyphColor,
    required this.accentColor,
    required this.flagEmblem,
    required this.unlockType,
    required this.threshold,
    this.isAlwaysUnlocked = false,
  });

  /// Les 17 thèmes de runes de TurquoiseMind : les 16 thèmes basés sur
  /// les "16 grands empires turcs" (16 Büyük Türk Devleti — liste
  /// reconnue et utilisée par la Présidence de la République de Turquie),
  /// dans leur ordre chronologique, puis le thème "Turquie" (drapeau
  /// actuel, toujours débloqué).
  ///
  /// ⚠️ Deux précisions historiques importantes :
  /// - Ce concept est d'origine nationaliste (introduit en 1969 par le
  ///   cartographe Akib Özbek), pas un consensus historique strict : le
  ///   rattachement des Huns aux peuples turcs, ou le caractère turc des
  ///   Moghols, sont débattus par les historiens.
  /// - [accentColor]/[glyphColor]/[flagEmblem] s'inspirent des drapeaux
  ///   attribués à ces empires par Özbek en 1969 (largement imaginaires,
  ///   à l'exception du drapeau ottoman de 1844), redessinés dans un
  ///   style plat et simplifié (voir EmpireFlagIcon) pour rester lisibles
  ///   et cohérents à petite taille, plutôt qu'une reproduction exacte.
  ///
  /// L'Empire ottoman, aboutissement chronologique de la liste, reste
  /// volontairement le thème le plus difficile à débloquer.
  static const List<RuneTheme> all = [
    // Drapeau attribué : orange-jaune avec un dragon jaune.
    RuneTheme(
      id: 'hun_great',
      nameKey: 'rune_themes.theme_hun_great',
      glyphColor: Color(0xFFFFD54A),
      accentColor: Color(0xFF8A4A0A),
      flagEmblem: FlagEmblem.dragon,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 0,
      isAlwaysUnlocked: true,
    ),
    // Drapeau attribué : jaune-orangé uni.
    RuneTheme(
      id: 'hun_west',
      nameKey: 'rune_themes.theme_hun_west',
      glyphColor: Color(0xFFE8873D),
      accentColor: Color(0xFF7A3B12),
      flagEmblem: FlagEmblem.plain,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 3,
    ),
    // Drapeau attribué : blanc avec un oiseau couronné jaune (Attila).
    RuneTheme(
      id: 'hun_europe',
      nameKey: 'rune_themes.theme_hun_europe',
      glyphColor: Color(0xFFF5E6B8),
      accentColor: Color(0xFF4A1F1F),
      flagEmblem: FlagEmblem.crownedBird,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 6,
    ),
    // Drapeau attribué : blanc avec trois étoiles jaunes.
    RuneTheme(
      id: 'hun_white',
      nameKey: 'rune_themes.theme_hun_white',
      glyphColor: Color(0xFFF0DFA8),
      accentColor: Color(0xFF5A5248),
      flagEmblem: FlagEmblem.threeStars,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 10,
    ),
    // Drapeau attribué : bleu avec une tête de loup blanche.
    RuneTheme(
      id: 'gokturk',
      nameKey: 'rune_themes.theme_gokturk',
      glyphColor: Color(0xFFEAF6FB),
      accentColor: Color(0xFF1B4B6B),
      flagEmblem: FlagEmblem.wolfHead,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 15,
    ),
    // Drapeau attribué : vert avec un cavalier archer noir.
    RuneTheme(
      id: 'avar',
      nameKey: 'rune_themes.theme_avar',
      glyphColor: Color(0xFFC9B896),
      accentColor: Color(0xFF1F3B2C),
      flagEmblem: FlagEmblem.archerRider,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 20,
    ),
    // Drapeau attribué : bleu avec des étoiles blanches.
    RuneTheme(
      id: 'khazar',
      nameKey: 'rune_themes.theme_khazar',
      glyphColor: Color(0xFFE8E4F5),
      accentColor: Color(0xFF2E2A5C),
      flagEmblem: FlagEmblem.fiveStars,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 25,
    ),
    // Drapeau attribué : jaune-orangé avec des masques jaunes.
    RuneTheme(
      id: 'uyghur',
      nameKey: 'rune_themes.theme_uyghur',
      glyphColor: Color(0xFFE8B84C),
      accentColor: Color(0xFF6B4A0F),
      flagEmblem: FlagEmblem.twoMasks,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 30,
    ),
    // Drapeau attribué : jaune-orangé avec un motif blanc.
    RuneTheme(
      id: 'karakhanid',
      nameKey: 'rune_themes.theme_karakhanid',
      glyphColor: Color(0xFFF0E8C8),
      accentColor: Color(0xFF4A3D1A),
      flagEmblem: FlagEmblem.abstractMark,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 40,
    ),
    // Drapeau attribué : vert avec un croissant gris et un paon.
    RuneTheme(
      id: 'ghaznavid',
      nameKey: 'rune_themes.theme_ghaznavid',
      glyphColor: Color(0xFF4FD9B8),
      accentColor: Color(0xFF123626),
      flagEmblem: FlagEmblem.crescentAndPeacock,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 50,
    ),
    // Drapeau attribué : bleu avec un aigle bicéphale blanc et un arc noir.
    RuneTheme(
      id: 'seljoukides',
      nameKey: 'rune_themes.theme_seljoukides',
      glyphColor: Color(0xFFE8EDF5),
      accentColor: Color(0xFF1B3A6B),
      flagEmblem: FlagEmblem.twoHeadedEagleWithBow,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 500,
    ),
    // Drapeau attribué : noir uni — réinterprété en noir chaud profond
    // avec une marque discrète cuivrée pour rester élégant.
    RuneTheme(
      id: 'khwarazmian',
      nameKey: 'rune_themes.theme_khwarazmian',
      glyphColor: Color(0xFFE8935C),
      accentColor: Color(0xFF1A1512),
      flagEmblem: FlagEmblem.subtleMark,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 1000,
    ),
    // Drapeau attribué : blanc avec croissant rouge — réinterprété autour
    // du nom "Horde d'Or" avec un glyphe doré éclatant.
    RuneTheme(
      id: 'golden_horde',
      nameKey: 'rune_themes.theme_golden_horde',
      glyphColor: Color(0xFFF0C020),
      accentColor: Color(0xFF2B1010),
      flagEmblem: FlagEmblem.crescentAndDisc,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 1500,
    ),
    // Drapeau attribué : bleu avec trois disques blancs.
    RuneTheme(
      id: 'timurid',
      nameKey: 'rune_themes.theme_timurid',
      glyphColor: Color(0xFFF5F7FF),
      accentColor: Color(0xFF10193A),
      flagEmblem: FlagEmblem.threeDiscs,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 2000,
    ),
    // Drapeau attribué : rouge avec un triangle jaune.
    RuneTheme(
      id: 'mughal',
      nameKey: 'rune_themes.theme_mughal',
      glyphColor: Color(0xFFF0A830),
      accentColor: Color(0xFF4A0F2A),
      flagEmblem: FlagEmblem.triangle,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 2500,
    ),
    // Drapeau réel (1844) : rouge avec croissant et étoile blancs.
    // Empire ottoman — aboutissement de la liste, thème ultime.
    RuneTheme(
      id: 'ottoman',
      nameKey: 'rune_themes.theme_ottoman',
      glyphColor: Color(0xFFF5F0E8),
      accentColor: Color(0xFF6E0F0F),
      flagEmblem: FlagEmblem.crescentAndStar,
      unlockType: RuneUnlockType.scoreThreshold,
      threshold: 3500,
    ),
    // Drapeau actuel de la République de Turquie : rouge avec croissant
    // et étoile blancs. Toujours débloqué.
    RuneTheme(
      id: 'turkey',
      nameKey: 'rune_themes.theme_turkey',
      glyphColor: Color(0xFFFFFFFF),
      accentColor: Color(0xFFB0101C),
      flagEmblem: FlagEmblem.crescentAndStar,
      unlockType: RuneUnlockType.gamesPlayed,
      threshold: 0,
      isAlwaysUnlocked: true,
    ),
  ];
}
