import '../../../../l10n/app_localizations.dart';

/// The names of the choices of the avatar editor: from the identifiers of the recipes
/// (never translated) to the language of the owner.
extension PetAvatarLabels on AppLocalizations {
  String avatarTab(String key) => switch (key) {
        'body' => petAvatarTabBody,
        'face' => petAvatarTabFace,
        'coat' => petAvatarTabCoat,
        _ => petAvatarTabMarks,
      };

  String avatarProportion(String key) => switch (key) {
        'height' => petAvatarProportionHeight,
        'width' => petAvatarProportionWidth,
        _ => petAvatarProportionHead,
      };

  String avatarMarkPlace(String key) => switch (key) {
        'x' => petAvatarMarkPlaceX,
        'y' => petAvatarMarkPlaceY,
        _ => petAvatarMarkPlaceScale,
      };

  String avatarBody(String key) => switch (key) {
        'athletic' => petAvatarBodyAthletic,
        'low' => petAvatarBodyLow,
        'powerful' => petAvatarBodyPowerful,
        'slender' => petAvatarBodySlender,
        'compact' => petAvatarBodyCompact,
        'stocky' => petAvatarBodyStocky,
        'dwarf' => petAvatarBodyDwarf,
        'lop' => petAvatarBodyLop,
        _ => petAvatarBodyLion,
      };

  String avatarHead(String key) => switch (key) {
        'tapered' => petAvatarHeadTapered,
        'broad' => petAvatarHeadBroad,
        'shepherd' => petAvatarHeadShepherd,
        'wedge' => petAvatarHeadWedge,
        'round' => petAvatarHeadRound,
        'tufted' => petAvatarHeadTufted,
        'button' => petAvatarHeadButton,
        'full' => petAvatarHeadFull,
        'mane' => petAvatarHeadMane,
        'pouch' => petAvatarHeadPouch,
        _ => petAvatarHeadFine,
      };

  String avatarEar(String key) => switch (key) {
        'drop' => petAvatarEarDrop,
        'upright' => petAvatarEarUpright,
        'folded' => petAvatarEarFolded,
        'high' => petAvatarEarHigh,
        'round' => petAvatarEarRound,
        'short' => petAvatarEarShort,
        'spoon' => petAvatarEarSpoon,
        'lance' => petAvatarEarLance,
        'pendant' => petAvatarEarPendant,
        'cup' => petAvatarEarCup,
        'petal' => petAvatarEarPetal,
        _ => petAvatarEarDisc,
      };

  String avatarTail(String key) => switch (key) {
        'saber' => petAvatarTailSaber,
        'curl' => petAvatarTailCurl,
        'feather' => petAvatarTailFeather,
        'slim' => petAvatarTailSlim,
        'curved' => petAvatarTailCurved,
        _ => petAvatarTailPlume,
      };

  String avatarDetail(String key) => switch (key) {
        'short' => petAvatarDetailShort,
        'long' => petAvatarDetailLong,
        'none' => petAvatarDetailNone,
        'slim' => petAvatarDetailSlim,
        'ruff' => petAvatarDetailRuff,
        'thin' => petAvatarDetailThin,
        'wide' => petAvatarDetailWide,
        'solid' => petAvatarDetailSolid,
        _ => petAvatarDetailContrast,
      };

  String avatarMark(String key) => switch (key) {
        'eye_patch' => petAvatarMarkEyePatch,
        'half_muzzle' => petAvatarMarkHalfMuzzle,
        'flank_oval' => petAvatarMarkFlankOval,
        _ => petAvatarMarkSock,
      };

  String avatarSide(String key) => switch (key) {
        'right' => petAvatarSideRight,
        _ => petAvatarSideLeft,
      };

  String avatarColor(String key) => switch (key) {
        'auto' => petAvatarColorAuto,
        'ink' => petAvatarColorInk,
        'paper' => petAvatarColorPaper,
        'black' => petAvatarColorBlack,
        'ash' => petAvatarColorAsh,
        'taupe' => petAvatarColorTaupe,
        'cocoa' => petAvatarColorCocoa,
        'chestnut' => petAvatarColorChestnut,
        'tawny' => petAvatarColorTawny,
        'honey' => petAvatarColorHoney,
        'cream' => petAvatarColorCream,
        'sage' => petAvatarColorSage,
        _ => petAvatarColorDeepSage,
      };
}
