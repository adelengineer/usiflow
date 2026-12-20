import '../../core/config/app_config.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../l10n/l10n.dart';

String messageErreurUtilisateur(AppLocalizations l, ErreurUtilisateur e) => switch (e) {
      ErreurUtilisateur.nomVide => l.champObligatoire,
      ErreurUtilisateur.identifiantPris => l.erreurIdentifiantPris,
      ErreurUtilisateur.motDePasseCourt => l.erreurMotDePasseCourt(AppConfig.longueurMinMotDePasse),
      ErreurUtilisateur.pinInvalide => l.erreurPin(AppConfig.longueurPin),
      ErreurUtilisateur.aucunAcces => l.erreurAucunAcces,
      ErreurUtilisateur.motDePasseSansIdentifiant => l.erreurMotDePasseSansIdentifiant,
      ErreurUtilisateur.aucunRole => l.erreurAucunRole,
      ErreurUtilisateur.dernierAdmin => l.dernierAdmin,
      ErreurUtilisateur.soiMeme => l.pasSoiMeme,
    };
