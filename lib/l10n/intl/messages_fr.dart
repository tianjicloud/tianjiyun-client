// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fr';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} sélectionnée', other: '${count} sélectionnées')}";

  static String m1(name) => "${name} ajouté aux proxys locaux";

  static String m2(name) => "${name} est déjà dans les proxys locaux";

  static String m3(count) => "${count} sorties";

  static String m4(node) => "${node} est temporairement indisponible";

  static String m5(node) => "La connexion à ${node} a échoué";

  static String m6(node) => "${node} a expiré";

  static String m7(node) => "Basculé automatiquement vers ${node}";

  static String m8(count, skipped) =>
      "${count} à ajouter, ${skipped} ignorés car déjà présents";

  static String m9(used, limit) =>
      "Limite d’appareils atteinte (${used} / ${limit}). Déliez-en un dans « Mes appareils ».";

  static String m10(time) => "Vérifié à ${time}";

  static String m11(count) =>
      "${Intl.plural(count, one: '1 configuration', other: '${count} configurations')}";

  static String m12(line) => "Le trafic passera par « ${line} »";

  static String m13(name, status) => "Actuel : ${name} · ${status}";

  static String m14(hours) => "Toutes les ${hours} h";

  static String m15(actual, expected) =>
      "La sortie se trouve en ${actual}, tandis que la ligne choisie se trouve en ${expected}";

  static String m16(expected, actual) =>
      "The exit does not match the selected line: the selected line is in ${expected}, but the actual exit is in ${actual}. Tap to check again.";

  static String m17(name, ip) =>
      "La ligne « ${name} » correspond à la sortie ${ip}";

  static String m18(date) => "Expire le ${date}";

  static String m19(hours) => "Toutes les ${hours} heures";

  static String m20(value) => "Coefficient ${value}×";

  static String m21(days) => "Expiré depuis ${days} jours";

  static String m22(date) =>
      "Cette offre a expiré le ${date}. Renouvelez-la, puis validez à nouveau le même lien.";

  static String m23(step, total) =>
      "Étape ${step} sur ${total} · Vérifier l’abonnement";

  static String m24(count) => "Cochées · ${count}";

  static String m25(count) => "${count} applications sélectionnées";

  static String m26(name) =>
      "Le groupe résidentiel est verrouillé sur « ${name} ». Modifiez-le dans les lignes résidentielles.";

  static String m27(count) => "Found ${count} lines across all groups";

  static String m28(time) => "Abonnement mis à jour ${time}";

  static String m29(categories) =>
      "Sortie directe du centre de données pour : ${categories}";

  static String m30(name) => "Passer à ${name} ?";

  static String m31(quota) => "${quota} / mois";

  static String m32(quota) => "Total ${quota}";

  static String m33(version) => "Nouvelle version disponible : ${version}";

  static String m34(percent) => "${percent} % utilisé";

  static String m35(detail) => "Impossible d’effacer les données : ${detail}";

  static String m36(time, platform, version) =>
      "Date : ${time}\nAppareil source : ${platform} (${version})\n\nRestaurer ces paramètres ?";

  static String m37(count, download, upload) =>
      "Total : ${count} connexions · Téléchargement ${download} · Envoi ${upload} · Sélectionnez une ligne pour voir la chaîne et la règle correspondante";

  static String m38(code) =>
      "Windows a refusé d’exécuter TianjiCloudCore.exe (erreur ${code}). Une stratégie de contrôle des applications, telle que Smart App Control ou AppLocker, bloque les programmes non signés ; autorisez 天机云 dans cette stratégie ou désactivez-la, puis réessayez.";

  static String m39(count) =>
      "Connexion interrompue. La récupération automatique a échoué après ${count} tentatives";

  static String m40(reason) =>
      "L’application a perdu la connexion au cœur : ${reason}";

  static String m41(name) =>
      "L’app n’a pas réussi à finir de démarrer deux fois de suite. Pour sortir de cette boucle, le profil ${name} a été désélectionné et la configuration automatique a été ignorée. Vous pouvez le sélectionner de nouveau à tout moment.";

  static String m42(url) => "Créer un profil à partir de ${url} ?";

  static String m43(members, count) => "${members} et ${count} autres";

  static String m44(count) => "Utilisé par ${count} règles";

  static String m45(count, label) =>
      "${Intl.plural(count, one: '1 règle SUB-RULE a été abandonnée, car les profils personnalisés ne prennent pas en charge les sous-règles', other: '${label} règles SUB-RULE ont été abandonnées, car les profils personnalisés ne prennent pas en charge les sous-règles')}";

  static String m46(message) =>
      "Le cœur ne peut pas analyser ce proxy : ${message}";

  static String m47(proxy, target) =>
      "${proxy} se connecte via ${target}, qui renvoie à ${proxy} ; la connexion boucle";

  static String m48(name) =>
      "Le nom ${name} est déjà utilisé par un autre proxy ou groupe de proxys";

  static String m49(path) =>
      "Les groupes de proxys se référencent mutuellement en boucle : ${path}";

  static String m50(name) =>
      "Le repli si vide doit être un proxy, mais ${name} n’existe pas ou est un groupe de proxys";

  static String m51(name, message) =>
      "${name} n’est pas une regex valide : ${message}";

  static String m52(name) => "Le proxy de connexion ${name} n’existe pas";

  static String m53(names) =>
      "Ces fournisseurs de proxys n’existent pas : ${names}";

  static String m54(names) =>
      "Ces proxys ou stratégies n’existent pas : ${names}";

  static String m55(name) =>
      "${name} est un nom de stratégie intégré et ne peut pas être utilisé ici";

  static String m56(count) =>
      "${count} éléments posent problème, et l’application de ce profil peut échouer";

  static String m57(count) => "Utilisé dans ${count} groupes";

  static String m58(object) => "Où envoyer ${object} ?";

  static String m59(object, route) =>
      "Application immédiate : ${object} utilise ${route}, le reste ne change pas";

  static String m60(count, names) =>
      "${count} actives · ${names} et d’autres ont un itinéraire dédié";

  static String m61(delay) => "Le plus rapide : ${delay} ms";

  static String m62(installed, selected) =>
      "${installed} apps installed · ${selected} selected";

  static String m63(count) => "${count} lignes";

  static String m64(count) => "Next: choose a line (${count})";

  static String m65(region) => "${region} (plus rapide automatique)";

  static String m66(region, delay) =>
      "Par région : ${region} (plus rapide ${delay} ms)";

  static String m67(region) => "Par région : ${region}";

  static String m68(count) =>
      "${Intl.plural(count, one: 'il y a 1 jour', other: 'il y a ${count} jours')}";

  static String m69(count) =>
      "${Intl.plural(count, other: 'il y a ${count} j')}";

  static String m70(label) =>
      "Voulez-vous vraiment supprimer les éléments sélectionnés (${label}) ?";

  static String m71(label) =>
      "Voulez-vous vraiment supprimer cet élément (${label}) ?";

  static String m72(hours) =>
      "Les ressources recherchent les mises à jour toutes les ${hours} heures ; en cas d’échec, la version précédente reste utilisée.";

  static String m73(label) => "Détails de ${label}";

  static String m74(failed, passed, unverified) =>
      "Failed ${failed} · Passed ${passed} · Unverified ${unverified}";

  static String m75(name) =>
      "La connexion via ${name} renvoie au proxy qui l’utilise ; la connexion a donc été arrêtée";

  static String m76(label) => "${label} ne peut pas être vide";

  static String m77(label) => "${label} existe déjà";

  static String m78(count) =>
      "${count} éléments en échec. Appuyez pour afficher";

  static String m79(label, message) => "${label} : ${message}";

  static String m80(minutes) =>
      "Trop d\'envois. Réessayez dans environ ${minutes} minutes.";

  static String m81(name) => "${name} est déjà à jour";

  static String m82(name) => "${name} mis à jour";

  static String m83(count) =>
      "${Intl.plural(count, one: '1 groupe', other: '${count} groupes')}";

  static String m84(count) => "${count} expirés";

  static String m85(days) =>
      "Forfait expire dans ${days} jours, puis connexion impossible.";

  static String m86(action) =>
      "Déjà utilisé par « ${action} ». Choisissez un autre raccourci.";

  static String m87(modifiers) =>
      "Incluez au moins l’une de ces touches : ${modifiers}";

  static String m88(count) =>
      "${Intl.plural(count, one: 'il y a 1 heure', other: 'il y a ${count} heures')}";

  static String m89(count) =>
      "${Intl.plural(count, other: 'il y a ${count} h')}";

  static String m90(encoding) =>
      "Impossible de décoder ${encoding}, les données sont affichées telles qu’envoyées.";

  static String m91(memory, body) =>
      "Les plus anciens enregistrements sont supprimés en premier une fois ce nombre atteint ou ${memory} de mémoire occupés. Seuls les premiers ${body} de chaque corps sont conservés.";

  static String m92(invalid, total) => "${invalid} sur ${total} invalides";

  static String m93(target) => "${target} n’est pas une stratégie valide";

  static String m94(proxyName) => "${proxyName} n’est pas un proxy valide";

  static String m95(providerName) =>
      "${providerName} n’est pas un fournisseur de proxys valide";

  static String m96(ruleSet) => "${ruleSet} n’est pas un jeu de règles valide";

  static String m97(subRule) => "${subRule} n’est pas un SUB_RULE valide";

  static String m98(count) =>
      "${Intl.plural(count, one: '1 élément', other: '${count} éléments')}";

  static String m99(line, message) => "Ligne ${line} : ${message}";

  static String m100(node) => "La ligne actuelle ${node} est indisponible";

  static String m101(appName) =>
      "1. Ouvrez Réglages système > Confidentialité et sécurité\n2. Choisissez Service de localisation\n3. Trouvez ${appName} dans la liste et cochez-le\n\nUne fois terminé, revenez dans l’app pour continuer. Merci de votre coopération.";

  static String m102(reason) =>
      "Le support souhaite consulter vos journaux : ${reason}";

  static String m103(reason) => "Échec de l\'envoi : ${reason}";

  static String m104(label, max) =>
      "${label} ne doit pas dépasser ${max} caractères";

  static String m105(size) => "${size} libérés";

  static String m106(count) =>
      "${Intl.plural(count, one: 'il y a 1 minute', other: 'il y a ${count} minutes')}";

  static String m107(count) =>
      "${Intl.plural(count, other: 'il y a ${count} min')}";

  static String m108(fileName) =>
      "${fileName} est enregistré dans Téléchargements. Installez-le dans Paramètres › Sécurité › Chiffrement et identifiants › Installer un certificat › Certificat CA.";

  static String m109(command) =>
      "Chrome et Firefox ont leurs propres magasins de certificats, qui nécessitent certutil : ${command}";

  static String m110(host) =>
      "Ajouter ${host} à la liste des noms d’hôte ? 天机云 pourra lire ce qui lui est envoyé, cookies et mots de passe compris.";

  static String m111(host) =>
      "Ajouter -${host} en tête de la liste des noms d’hôte ? L’hôte ne sera alors plus jamais déchiffré.";

  static String m112(size) => "Le fichier dépasse ${size} Mo";

  static String m113(stores) => "Pas encore dans : ${stores}";

  static String m114(name) =>
      "Les scripts de ${name} ont changé : le module a été désactivé";

  static String m115(system) =>
      "Écrit pour ${system} ; certaines lignes peuvent ne pas correspondre aux applications de cet appareil.";

  static String m116(name) =>
      "Impossible de supprimer l’ancien certificat, ${name}. Retirez-le vous-même des racines de confiance.";

  static String m117(name) =>
      "L’ancien certificat, ${name}, figure toujours parmi les certificats de confiance du système. Autorisez l’accès root à 天机云 dans votre gestionnaire root puis régénérez-le, ou supprimez-y le module « TianjiCloud MITM CA » et redémarrez.";

  static String m118(name) =>
      "Supprimez l’ancien certificat, ${name}, dans Paramètres › Sécurité › Chiffrement et identifiants › Identifiants de confiance › Utilisateur, puis installez le nouveau.";

  static String m119(section) =>
      "La section [${section}] n’est pas prise en charge";

  static String m120(count) =>
      "${Intl.plural(count, one: 'il y a 1 mois', other: 'il y a ${count} mois')}";

  static String m121(count) =>
      "${Intl.plural(count, other: 'il y a ${count} m')}";

  static String m122(code) =>
      "Le serveur a refusé l’accès (HTTP ${code}). Le lien a peut-être expiré, ou les identifiants sont incorrects";

  static String m123(code) => "Le serveur a rejeté la requête (HTTP ${code})";

  static String m124(code) =>
      "Rien n’a été trouvé à cette adresse (HTTP ${code}). Vérifiez que l’URL est correcte";

  static String m125(detail) => "Échec de la requête réseau : ${detail}";

  static String m126(code) =>
      "Le serveur a rencontré un problème (HTTP ${code}). Réessayez plus tard";

  static String m127(month, day, time) => "${day}/${month} ${time}";

  static String m128(level, date) => "${level} · ${date}";

  static String m129(date) => "Publié le ${date}";

  static String m130(start, end) => "Du ${start} au ${end}";

  static String m131(date) => "À partir du ${date}";

  static String m132(date) => "Valable jusqu’au ${date}";

  static String m133(count) => "Tous les avis (${count})";

  static String m134(label) => "Aucun élément (${label}) pour le moment";

  static String m135(label, min, max) =>
      "${label} doit être compris entre ${min} et ${max}";

  static String m136(label) => "${label} doit être un nombre";

  static String m137(count) => "Importé · ${count} nœuds";

  static String m138(label) => "${label} doit être compris entre 1024 et 49151";

  static String m139(port) => "Port ${port}";

  static String m140(success, updated, failed, reason) =>
      "Importés : ${success}, mis à jour : ${updated}, échecs : ${failed}. Premier échec : ${reason}";

  static String m141(days) =>
      "${Intl.plural(days, one: '1 jour restant', other: '${days} jours restants')}";

  static String m142(date, days) =>
      "Expire le ${date}, ${Intl.plural(days, one: '1 jour restant', other: '${days} jours restants')}";

  static String m143(time) => "Mis à jour ${time}";

  static String m144(count) => "${count} éléments";

  static String m145(label, profiles) =>
      "${label} est encore utilisé par ${profiles}, qui ne fonctionneront plus correctement s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m146(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxys')}";

  static String m147(name, count) => "${name} et autres (${count} proxys)";

  static String m148(removed) =>
      "Ces proxys seront supprimés : ${removed}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m149(removed, added) =>
      "Ces proxys seront supprimés : ${removed}. Ceux-ci seront ajoutés : ${added}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m150(available, total) => "Disponibles ${available}/${total}";

  static String m151(label) =>
      "${label} est encore nommé par des règles, des groupes de proxys, des proxys de connexion, le DNS ou le NTP de ce profil, qui cesseront de fonctionner s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m152(count, label) =>
      "${Intl.plural(count, one: '1 groupe de proxys', other: '${label} groupes de proxys')}";

  static String m153(line) =>
      "« ${line} » a échoué à 3 vérifications consécutives. Vérifiez la ligne ou réessayez.";

  static String m154(name) => "Utiliser ${name}";

  static String m155(count, label) =>
      "${Intl.plural(count, one: '1 règle', other: '${label} règles')}";

  static String m156(appName) => "${appName} (mode sans échec)";

  static String m157(count) =>
      "${Intl.plural(count, one: '1 seconde', other: '${count} secondes')}";

  static String m158(count) => "${count} actifs";

  static String m159(count) =>
      "${Intl.plural(count, one: '1 problème', other: '${count} problèmes')}";

  static String m160(count) =>
      "${Intl.plural(count, one: '1 réglage', other: '${count} réglages')}";

  static String m161(link) => "Aucun proxy n’a pu être lu dans ${link}";

  static String m162(label) => "${label} doit être un seul élément";

  static String m163(name, date) => "${name} · ${date}";

  static String m164(days) => "Votre forfait expire dans ${days} jours";

  static String m165(region) => "Ligne IP · ${region}";

  static String m166(hours) =>
      "Toutes les ${hours} heures (défini par Tianji Cloud)";

  static String m167(value) => "Pic ${value}";

  static String m168(value) => "Total ${value}";

  static String m169(transport) => "En-têtes ${transport}";

  static String m170(count) => "${count} profils illisibles ont été ignorés.";

  static String m171(label) => "${label} doit être une URL";

  static String m172(date) => "Valide jusqu’au ${date}";

  static String m173(count) =>
      "${Intl.plural(count, one: 'il y a 1 an', other: 'il y a ${count} ans')}";

  static String m174(count) =>
      "${Intl.plural(count, other: 'il y a ${count} a')}";

  static String m175(hours) =>
      "mise à jour automatique toutes les ${hours} heures";

  static String m176(count, unit) =>
      "Mise à jour automatique toutes les ${count} ${unit}";

  static String m177(date) => "Expire le ${date}";

  static String m178(count) =>
      "Basé sur l’abonnement actuel · ${count} règles de remplacement";

  static String m179(count) =>
      "Lien d’abonnement · expiré depuis ${count} jours";

  static String m180(scheme) =>
      "Vous pouvez aussi ouvrir un lien de liaison ${scheme} dans un navigateur pour lier l’appareil.";

  static String m181(date) => "Fichier local · importé le ${date}";

  static String m182(quota) => "Total ${quota}";

  static String m183(count) =>
      "Impossible de synchroniser ${count} règles locales : certaines sorties sont indisponibles";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("À propos"),
    "accentAmber": MessageLookupByLibrary.simpleMessage("Ambre"),
    "accentCoral": MessageLookupByLibrary.simpleMessage("Corail"),
    "accentForest": MessageLookupByLibrary.simpleMessage("Forêt"),
    "accentGraphite": MessageLookupByLibrary.simpleMessage("Graphite"),
    "accentSakura": MessageLookupByLibrary.simpleMessage("Sakura"),
    "accentTeal": MessageLookupByLibrary.simpleMessage("Turquoise"),
    "accentTianjiBlue": MessageLookupByLibrary.simpleMessage("Bleu Tianji"),
    "accentViolet": MessageLookupByLibrary.simpleMessage("Violet"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Contrôle d’accès"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Seules les apps sélectionnées passent par le VPN",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle d’accès des apps est désactivé",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Les apps sélectionnées sont exclues du VPN",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("Compte"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage(
      "Tester tous les délais",
    ),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Mode direct"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Mode global"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Changer de mode"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Mode règles"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Démarrer/Arrêter"),
    "actionTun": MessageLookupByLibrary.simpleMessage("Adaptateur virtuel"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les profils",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Afficher/Masquer"),
    "add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Ajouter un proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Ajouter des filtres"),
    "addNodes": MessageLookupByLibrary.simpleMessage("Ajouter des nœuds"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter une entrée de remplacement",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Ajouter un profil"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Ajouter un groupe de proxys",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Ajouter une règle"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter un réglage",
    ),
    "addSsid": MessageLookupByLibrary.simpleMessage("Ajouter un SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Ajouter aux proxys locaux",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Règles ajoutées"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Paramètres supplémentaires",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Préfixe du nom"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Suffixe du nom"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une adresse WebDAV valide",
    ),
    "adjustDashboardCardsDescription": MessageLookupByLibrary.simpleMessage(
      "Réorganiser, ajouter ou masquer des cartes",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration avancée",
    ),
    "advancedConfigGroup": MessageLookupByLibrary.simpleMessage(
      "Configuration",
    ),
    "advancedConfigNotice": MessageLookupByLibrary.simpleMessage(
      "Ces modifications peuvent interrompre la connexion. Ne les effectuez qu’avec l’aide du support.",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Profil chiffré",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Clé secrète age"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "Ce profil est chiffré avec age et nécessite une clé secrète age pour être déchiffré",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("Accepter"),
    "aiAvailability": MessageLookupByLibrary.simpleMessage(
      "Disponibilité de l’IA",
    ),
    "aiChecksFootnote": MessageLookupByLibrary.simpleMessage(
      "« Disponibilité de l’IA » sur l’accueil et le diagnostic rapide vérifient ces services",
    ),
    "all": MessageLookupByLibrary.simpleMessage("Tout"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "Tous les proxys référencés",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Tous les fournisseurs de proxys référencés",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Autoriser les apps à contourner le VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Autoriser le LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("IP autorisées"),
    "alreadyInLocalProxies": m2,
    "alreadyLatest": MessageLookupByLibrary.simpleMessage(
      "Vous utilisez la dernière version",
    ),
    "alwaysOnVpn": MessageLookupByLibrary.simpleMessage("VPN toujours activé"),
    "alwaysOnVpnAlwaysOnOnly": MessageLookupByLibrary.simpleMessage(
      "Activé ; activez aussi la protection",
    ),
    "alwaysOnVpnDescription": MessageLookupByLibrary.simpleMessage(
      "Activez-le dans le système pour éviter les fuites",
    ),
    "alwaysOnVpnGoToSettings": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les réglages système",
    ),
    "alwaysOnVpnHintLockdown": MessageLookupByLibrary.simpleMessage(
      "Bloquer les connexions sans VPN",
    ),
    "alwaysOnVpnHintTitle": MessageLookupByLibrary.simpleMessage(
      "Activez les deux dans les réglages",
    ),
    "alwaysOnVpnHintVpn": MessageLookupByLibrary.simpleMessage("VPN permanent"),
    "alwaysOnVpnIntroConnected": MessageLookupByLibrary.simpleMessage(
      "Une fois activé, le téléphone n\'aura plus accès à Internet tant que le VPN n\'est pas connecté (par exemple à l\'expiration de votre forfait). Vous pouvez le désactiver à tout moment dans les réglages système.",
    ),
    "alwaysOnVpnIntroLocation": MessageLookupByLibrary.simpleMessage(
      "Google déduit aussi la position des Wi-Fi et antennes relais à proximité, ce qu\'un proxy ne peut pas masquer. Si cela vous préoccupe, désactivez « Précision de la localisation Google » dans les réglages système.",
    ),
    "alwaysOnVpnLater": MessageLookupByLibrary.simpleMessage("Pas maintenant"),
    "alwaysOnVpnPointCutoff": MessageLookupByLibrary.simpleMessage(
      "Hors ligne tant que non connecté",
    ),
    "alwaysOnVpnPointCutoffDesc": MessageLookupByLibrary.simpleMessage(
      "Par exemple à l’expiration du forfait ; désactivable à tout moment",
    ),
    "alwaysOnVpnPointLocation": MessageLookupByLibrary.simpleMessage(
      "Localisation plus stable",
    ),
    "alwaysOnVpnPointLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Réduit le risque que Google vous localise en Chine",
    ),
    "alwaysOnVpnPointNoLeak": MessageLookupByLibrary.simpleMessage(
      "Aucune fuite en cas de coupure",
    ),
    "alwaysOnVpnPointNoLeakDesc": MessageLookupByLibrary.simpleMessage(
      "Sans VPN, le trafic ne contourne pas Tianji Cloud",
    ),
    "alwaysOnVpnProtected": MessageLookupByLibrary.simpleMessage(
      "La protection en cas de coupure est activée",
    ),
    "alwaysOnVpnRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommandé : aucune fuite en cas de coupure",
    ),
    "alwaysOnVpnStatusOff": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "alwaysOnVpnStatusOn": MessageLookupByLibrary.simpleMessage("Activé"),
    "alwaysOnVpnStatusPartial": MessageLookupByLibrary.simpleMessage("Partiel"),
    "androidSharedMemory": MessageLookupByLibrary.simpleMessage(
      "Sur Android, le cœur partage le processus de l’application, donc la mémoire est combinée.",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("Réponses"),
    "antiLeakMode": MessageLookupByLibrary.simpleMessage(
      "Protection anti-fuite renforcée",
    ),
    "antiLeakModeBoundaryNote": MessageLookupByLibrary.simpleMessage(
      "Remarque : le client protège la couche réseau ; les empreintes JS, WebGL et Canvas internes au navigateur relèvent des réglages du navigateur.",
    ),
    "antiLeakModeBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Empêche le trafic de contourner Tianji Cloud en cas de déconnexion",
    ),
    "antiLeakModeBusinessDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected",
    ),
    "antiLeakModeBusinessNote": MessageLookupByLibrary.simpleMessage(
      "With leak protection on, there is no internet while disconnected until you reconnect or turn it off.",
    ),
    "antiLeakModeDesc": MessageLookupByLibrary.simpleMessage(
      "Force le DNS Fake-IP par règles, le routage strict, désactive IPv6 et bloque les contournements WebRTC STUN, QUIC et DoT.",
    ),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle d’accès des apps",
    ),
    "appBackground": MessageLookupByLibrary.simpleMessage("Arrière-plan"),
    "appIconDesign": MessageLookupByLibrary.simpleMessage(
      "Conception de l’icône de l’app",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy local",
    ),
    "appProxyAddFromFile": MessageLookupByLibrary.simpleMessage(
      "Choisir une application ou un exécutable",
    ),
    "appProxyAddFromFileApp": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.app)",
    ),
    "appProxyAddFromFileExe": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.exe)",
    ),
    "appProxyAddManual": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom du processus",
    ),
    "appProxyAddedBadge": MessageLookupByLibrary.simpleMessage("Ajoutée"),
    "appProxyManualHint": MessageLookupByLibrary.simpleMessage(
      "Ex. : Cursor.exe, ChatGPT* ou */Cursor.app/*",
    ),
    "appProxyManualInlineHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Cursor.exe, ChatGPT*",
    ),
    "appProxyManualInlineLabel": MessageLookupByLibrary.simpleMessage(
      "Or enter a process name or rule",
    ),
    "appProxyPatternLabel": MessageLookupByLibrary.simpleMessage(
      "Nom de processus ou motif de chemin",
    ),
    "appProxyRouteMultiCount": m3,
    "appProxyTunPromptConfirm": MessageLookupByLibrary.simpleMessage(
      "Activer et autoriser",
    ),
    "appProxyTunPromptMessage": MessageLookupByLibrary.simpleMessage(
      "De nombreuses apps d’IA ignorent le proxy système. Cette option nécessite l’adaptateur virtuel : veillez à accepter la demande d’autorisation administrateur qui va s’afficher.",
    ),
    "appProxyTunPromptTitle": MessageLookupByLibrary.simpleMessage(
      "Activer l’adaptateur virtuel et accorder l’autorisation",
    ),
    "appRulesExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Sortie indisponible",
    ),
    "appRulesLocalOnly": MessageLookupByLibrary.simpleMessage(
      "Enregistré sur cet appareil uniquement",
    ),
    "appRulesSynced": MessageLookupByLibrary.simpleMessage(
      "Synchronisé avec votre compte",
    ),
    "appearanceCompactSidebarDescription": MessageLookupByLibrary.simpleMessage(
      "Libère de l’espace lorsque la fenêtre est étroite",
    ),
    "appearanceCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Couleurs et arrière-plan",
    ),
    "appearanceDarkHint": MessageLookupByLibrary.simpleMessage(
      "Toujours utiliser le mode sombre.",
    ),
    "appearanceFollowSystemHint": MessageLookupByLibrary.simpleMessage(
      "Suivre le réglage d’apparence de votre appareil.",
    ),
    "appearanceLightHint": MessageLookupByLibrary.simpleMessage(
      "Toujours utiliser le mode clair.",
    ),
    "appearanceMyThemeSuffix": MessageLookupByLibrary.simpleMessage(
      " · Mon thème",
    ),
    "appearancePreviewConnectedDelay": MessageLookupByLibrary.simpleMessage(
      "Connecté · 37 ms",
    ),
    "appearancePreviewLineLabel": MessageLookupByLibrary.simpleMessage(
      "Ligne actuelle",
    ),
    "appearancePreviewLineName": MessageLookupByLibrary.simpleMessage(
      "Résidentiel Tokyo · 04",
    ),
    "appearancePureBlackBackground": MessageLookupByLibrary.simpleMessage(
      "Fond noir pur",
    ),
    "appearancePureBlackDescriptionDesktop":
        MessageLookupByLibrary.simpleMessage("S’applique en mode sombre"),
    "appearanceSunriseSunset": MessageLookupByLibrary.simpleMessage(
      "Lever et coucher du soleil",
    ),
    "appearanceSunriseSunsetHint": MessageLookupByLibrary.simpleMessage(
      "Clair à 6 h et sombre à 18 h chaque jour.",
    ),
    "appearanceTextSize": MessageLookupByLibrary.simpleMessage(
      "Taille du texte",
    ),
    "appearanceThemeHelp": MessageLookupByLibrary.simpleMessage(
      "Appui long sur « Mon thème » pour le renommer ou le supprimer",
    ),
    "appearanceThemeHelpDesktop": MessageLookupByLibrary.simpleMessage(
      "Clic droit sur « Mon thème » pour le renommer ou le supprimer",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Ajouter le DNS du système",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Appliqué"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Appliquer maintenant"),
    "arguments": MessageLookupByLibrary.simpleMessage("Arguments"),
    "authentication": MessageLookupByLibrary.simpleMessage("Authentification"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Le proxy système n’est pas appliqué tant que l’authentification est activée.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Autoriser"),
    "authorized": MessageLookupByLibrary.simpleMessage("Autorisé"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoChangePort": MessageLookupByLibrary.simpleMessage(
      "Choisir un port libre",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher les mises à jour automatiquement",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer les connexions automatiquement",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage(
      "Inclure automatiquement",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Lancement automatique"),
    "autoRoute": MessageLookupByLibrary.simpleMessage("Routage automatique"),
    "autoRun": MessageLookupByLibrary.simpleMessage("Démarrage automatique"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Le démarrage automatique active le proxy à l’ouverture de l’app.",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Définir automatiquement le DNS du système",
    ),
    "autoSwitchNotice": MessageLookupByLibrary.simpleMessage(
      "Alertes de changement de ligne",
    ),
    "autoSwitchNoticeBody": m4,
    "autoSwitchNoticeDescription": MessageLookupByLibrary.simpleMessage(
      "Afficher une info discrète lorsqu’un groupe automatique change de ligne.",
    ),
    "autoSwitchNoticeFailedBody": m5,
    "autoSwitchNoticeTimeoutBody": m6,
    "autoSwitchNoticeTitle": m7,
    "autoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Retour"),
    "backgroundAurora": MessageLookupByLibrary.simpleMessage("Aurore"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage(
      "Flou d’arrière-plan",
    ),
    "backgroundCustomImage": MessageLookupByLibrary.simpleMessage(
      "Image personnalisée",
    ),
    "backgroundDusk": MessageLookupByLibrary.simpleMessage("Crépuscule"),
    "backgroundGlobe": MessageLookupByLibrary.simpleMessage("Globe"),
    "backgroundGold": MessageLookupByLibrary.simpleMessage("Or chaleureux"),
    "backgroundHalo": MessageLookupByLibrary.simpleMessage("Halo"),
    "backgroundMist": MessageLookupByLibrary.simpleMessage("Brume matinale"),
    "backgroundMountains": MessageLookupByLibrary.simpleMessage("Montagnes"),
    "backgroundNebula": MessageLookupByLibrary.simpleMessage("Nébuleuse"),
    "backgroundOrbit": MessageLookupByLibrary.simpleMessage("Orbite"),
    "backgroundOverlay": MessageLookupByLibrary.simpleMessage(
      "Intensité du voile",
    ),
    "backgroundOverlayLight": MessageLookupByLibrary.simpleMessage("Léger"),
    "backgroundOverlayStrong": MessageLookupByLibrary.simpleMessage("Fort"),
    "backgroundPlanet": MessageLookupByLibrary.simpleMessage("Planète"),
    "backgroundResidentialCheck": MessageLookupByLibrary.simpleMessage(
      "Vérification résidentielle en arrière-plan",
    ),
    "backgroundResidentialCheckDescription": MessageLookupByLibrary.simpleMessage(
      "Vérifie la sortie résidentielle actuelle toutes les 10 minutes en arrière-plan. Utilise un peu de trafic.",
    ),
    "backgroundSolid": MessageLookupByLibrary.simpleMessage("Couleur unie"),
    "backgroundStarfield": MessageLookupByLibrary.simpleMessage(
      "Champ d’étoiles",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Sauvegarde"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Sauvegarde et restauration",
    ),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "Cette sauvegarde provient d’une version plus récente de l’app. Mettez l’app à jour avant de la restaurer",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Sauvegarde réussie"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Infos de base"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Stratégies de base"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Importation groupée"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage(
      "Un élément par ligne",
    ),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "Un lien par ligne",
    ),
    "batchPreviewTip": m8,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "Une URL par ligne",
    ),
    "betaChannel": MessageLookupByLibrary.simpleMessage(
      "Participer au programme bêta",
    ),
    "betaChannelConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Les versions bêta peuvent être moins stables. Vous pouvez quitter à tout moment en désactivant cette option ; vous ne recevrez ensuite que les mises à jour stables.",
    ),
    "betaChannelConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Participer au programme bêta",
    ),
    "betaChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Essayez les nouvelles fonctions et versions en avant-première ; vous pouvez partir à tout moment, même si elles sont parfois moins stables.",
    ),
    "betaReleaseTitle": MessageLookupByLibrary.simpleMessage(
      "Mise à jour bêta disponible",
    ),
    "binaryData": MessageLookupByLibrary.simpleMessage("Données binaires"),
    "bind": MessageLookupByLibrary.simpleMessage("Lier"),
    "bindCodeHint": MessageLookupByLibrary.simpleMessage("Ex. : ABCD-EFGH"),
    "bindCodeInvalidError": MessageLookupByLibrary.simpleMessage(
      "Code invalide ou expiré. Veuillez en générer un nouveau dans le panneau.",
    ),
    "bindDevice": MessageLookupByLibrary.simpleMessage("Lier cet appareil"),
    "bindDeviceLimitError": m9,
    "bindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Appareil lié avec succès",
    ),
    "bindExistingNeedsUnbindError": MessageLookupByLibrary.simpleMessage(
      "Cet appareil est déjà lié. Déliez d’abord l’appareil actuel, vérifiez votre réseau et réessayez.",
    ),
    "bindFromQrImage": MessageLookupByLibrary.simpleMessage(
      "Choisir une image de QR code",
    ),
    "bindNetworkError": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau. Vérifiez votre connexion et réessayez.",
    ),
    "bindRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Trop de tentatives. Veuillez réessayer plus tard.",
    ),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Mode liste noire"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("Bloquer QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("Réécriture du corps"),
    "brandName": MessageLookupByLibrary.simpleMessage("Tianji Cloud"),
    "brightness": MessageLookupByLibrary.simpleMessage("Luminosité"),
    "businessAccentColor": MessageLookupByLibrary.simpleMessage(
      "Couleur d’accentuation",
    ),
    "businessAccount": MessageLookupByLibrary.simpleMessage("Compte"),
    "businessActivity": MessageLookupByLibrary.simpleMessage("Activité"),
    "businessActivityConnectionsEmpty": MessageLookupByLibrary.simpleMessage(
      "Les connexions en temps réel apparaîtront ici après la connexion.",
    ),
    "businessActivityDesc": MessageLookupByLibrary.simpleMessage(
      "Runtime logs, connections, DNS queries",
    ),
    "businessAdvancedFootnote": MessageLookupByLibrary.simpleMessage(
      "Aucune modification n\'est généralement nécessaire. Une valeur erronée peut empêcher la connexion ; vous pouvez rétablir les valeurs par défaut ici à tout moment.",
    ),
    "businessAiServiceLabel": MessageLookupByLibrary.simpleMessage(
      "Services IA",
    ),
    "businessAiServices": MessageLookupByLibrary.simpleMessage(
      "ChatGPT · Claude",
    ),
    "businessAllLines": MessageLookupByLibrary.simpleMessage(
      "Toutes les lignes",
    ),
    "businessAllowBypassDescription": MessageLookupByLibrary.simpleMessage(
      "Autoriser certaines apps hors VPN.",
    ),
    "businessAppProxyTitle": MessageLookupByLibrary.simpleMessage(
      "Proxy par application",
    ),
    "businessAuthorizeTun": MessageLookupByLibrary.simpleMessage(
      "Autoriser l’adaptateur",
    ),
    "businessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "S’exécute en arrière-plan après la connexion à Windows",
    ),
    "businessAutoLaunchTitle": MessageLookupByLibrary.simpleMessage(
      "Lancer au démarrage",
    ),
    "businessAutoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Utiliser la ligne et le mode précédents",
    ),
    "businessAutoRunTitle": MessageLookupByLibrary.simpleMessage(
      "Se connecter au lancement",
    ),
    "businessAutoTest": MessageLookupByLibrary.simpleMessage(
      "Test automatique",
    ),
    "businessBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Enregistre vos profils et réglages dans un fichier de sauvegarde.",
    ),
    "businessBackupNow": MessageLookupByLibrary.simpleMessage(
      "Sauvegarder maintenant",
    ),
    "businessCards": MessageLookupByLibrary.simpleMessage("Cartes"),
    "businessChangeLine": MessageLookupByLibrary.simpleMessage(
      "Changer de ligne",
    ),
    "businessCheckedAt": m10,
    "businessChooseLine": MessageLookupByLibrary.simpleMessage(
      "Changer de ligne",
    ),
    "businessClickToConnect": MessageLookupByLibrary.simpleMessage(
      "Cliquez pour vous connecter",
    ),
    "businessClientVersion": MessageLookupByLibrary.simpleMessage(
      "Version du client",
    ),
    "businessClientVersionDesc": MessageLookupByLibrary.simpleMessage(
      "Version du client actuellement installée",
    ),
    "businessCloseAllConnections": MessageLookupByLibrary.simpleMessage(
      "Tout fermer",
    ),
    "businessCloseWindow": MessageLookupByLibrary.simpleMessage(
      "À la fermeture de la fenêtre",
    ),
    "businessConfigCount": m11,
    "businessConnectVia": m12,
    "businessConnectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "Connecté · cliquer pour déconnecter",
    ),
    "businessContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contacter le support",
    ),
    "businessCopyErrorInfo": MessageLookupByLibrary.simpleMessage(
      "Copier les informations d’erreur",
    ),
    "businessCurrent": MessageLookupByLibrary.simpleMessage("Actuel"),
    "businessCurrentLine": MessageLookupByLibrary.simpleMessage(
      "Ligne actuelle",
    ),
    "businessCurrentLineState": m13,
    "businessCurrentNode": MessageLookupByLibrary.simpleMessage("Nœud actuel"),
    "businessDashboardEditorHint": MessageLookupByLibrary.simpleMessage(
      "Faites glisser pour réordonner. La connexion et le mode de sortie restent en haut.",
    ),
    "businessDatacenter": MessageLookupByLibrary.simpleMessage(
      "Centre de données",
    ),
    "businessDelayTestShort": MessageLookupByLibrary.simpleMessage(
      "Tester la vitesse",
    ),
    "businessDelayTimeout": MessageLookupByLibrary.simpleMessage(
      "Délai dépassé",
    ),
    "businessDeleteSubscriptionConfirm": MessageLookupByLibrary.simpleMessage(
      "Supprimer l\'abonnement actuel ?",
    ),
    "businessDetectedAt": MessageLookupByLibrary.simpleMessage("détecté"),
    "businessDeveloperOptionsDescription": MessageLookupByLibrary.simpleMessage(
      "Ces options aident à diagnostiquer les problèmes. Il est généralement inutile de les modifier.",
    ),
    "businessDeveloperOptionsTitle": MessageLookupByLibrary.simpleMessage(
      "Options pour les développeurs",
    ),
    "businessDisclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "Accepter et continuer",
    ),
    "businessDisclaimerAndPrivacy": MessageLookupByLibrary.simpleMessage(
      "Avertissement et confidentialité",
    ),
    "businessDisclaimerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Affiché au premier démarrage",
    ),
    "businessDisclaimerTitle": MessageLookupByLibrary.simpleMessage(
      "À lire avant utilisation",
    ),
    "businessDisconnect": MessageLookupByLibrary.simpleMessage("Déconnecter"),
    "businessDnsFailed": MessageLookupByLibrary.simpleMessage("Échec"),
    "businessDnsProxyResolved": MessageLookupByLibrary.simpleMessage(
      "Résolution par proxy",
    ),
    "businessDnsSucceeded": MessageLookupByLibrary.simpleMessage("Réussi"),
    "businessEnableRules": MessageLookupByLibrary.simpleMessage(
      "Activer le routage intelligent",
    ),
    "businessErrorSolutions": MessageLookupByLibrary.simpleMessage(
      "Essayez ces solutions",
    ),
    "businessErrorStepChangePort": MessageLookupByLibrary.simpleMessage(
      "Changez le port dans Paramètres → Entrées et ports",
    ),
    "businessErrorStepClosePort": MessageLookupByLibrary.simpleMessage(
      "Fermez le programme qui utilise le port 7890, puis relancez TianjiCloud",
    ),
    "businessEveryHours": m14,
    "businessExitAnomaly": MessageLookupByLibrary.simpleMessage(
      "Anomalie de ligne, contactez le support",
    ),
    "businessExitCheckPassed": MessageLookupByLibrary.simpleMessage(
      "Vérification de sortie réussie",
    ),
    "businessExitCountryMismatch": m15,
    "businessExitKindMismatch": MessageLookupByLibrary.simpleMessage(
      "Le type de sortie ne correspond pas à la ligne choisie",
    ),
    "businessExitMismatchNotice": m16,
    "businessExitProbeDescription": MessageLookupByLibrary.simpleMessage(
      "La vérification de la sortie n’a rien renvoyé. Le proxy fonctionne peut-être toujours. Réessayez ou lancez le diagnostic.",
    ),
    "businessExitProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Impossible de confirmer la sortie",
    ),
    "businessExitVerified": MessageLookupByLibrary.simpleMessage(
      "Connecté · Sortie vérifiée",
    ),
    "businessExitVerifiedDetail": m17,
    "businessExitVerifiedShort": MessageLookupByLibrary.simpleMessage(
      "Sortie vérifiée",
    ),
    "businessExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Forfait expiré. Rétabli dès le renouvellement.",
    ),
    "businessExpiryDate": m18,
    "businessExpiryDateLabel": MessageLookupByLibrary.simpleMessage(
      "Date d\'expiration",
    ),
    "businessFollowSystem": MessageLookupByLibrary.simpleMessage(
      "Suivre le système",
    ),
    "businessGeoEveryDay": MessageLookupByLibrary.simpleMessage("Chaque jour"),
    "businessGeoEveryHours": m19,
    "businessGroupHeader": MessageLookupByLibrary.simpleMessage("Groupes"),
    "businessGroupLocked": MessageLookupByLibrary.simpleMessage("Verrouillé"),
    "businessHelp": MessageLookupByLibrary.simpleMessage("Aide"),
    "businessHome": MessageLookupByLibrary.simpleMessage("Accueil"),
    "businessHotkeyHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez une ligne pour définir ou modifier le raccourci",
    ),
    "businessImportAgain": MessageLookupByLibrary.simpleMessage(
      "Importer à nouveau",
    ),
    "businessImportRenew": MessageLookupByLibrary.simpleMessage("Renouveler"),
    "businessInstalled": MessageLookupByLibrary.simpleMessage("Installed"),
    "businessIntercept": MessageLookupByLibrary.simpleMessage("Bloquer"),
    "businessKernelRestart": MessageLookupByLibrary.simpleMessage(
      "Redémarrer le cœur",
    ),
    "businessKernelStartFailed": MessageLookupByLibrary.simpleMessage(
      "Le service Tianji n’a pas pu démarrer",
    ),
    "businessKernelUptime": MessageLookupByLibrary.simpleMessage(
      "Durée d’exécution",
    ),
    "businessLegal": MessageLookupByLibrary.simpleMessage("Mentions légales"),
    "businessLineColumnsAuto": MessageLookupByLibrary.simpleMessage("Auto"),
    "businessLineColumnsOne": MessageLookupByLibrary.simpleMessage("1 colonne"),
    "businessLineColumnsThree": MessageLookupByLibrary.simpleMessage(
      "3 colonnes",
    ),
    "businessLineColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "Colonnes par ligne",
    ),
    "businessLineColumnsTwo": MessageLookupByLibrary.simpleMessage(
      "2 colonnes",
    ),
    "businessLineCount": MessageLookupByLibrary.simpleMessage("lignes"),
    "businessLineFailed": MessageLookupByLibrary.simpleMessage(
      "Le changement de ligne a échoué. Réessayez.",
    ),
    "businessLineGroupOrder": MessageLookupByLibrary.simpleMessage(
      "Réorganiser les groupes",
    ),
    "businessLineGroupOrderHint": MessageLookupByLibrary.simpleMessage(
      "Faites glisser les poignées pour personnaliser l\'ordre des onglets de groupe.",
    ),
    "businessLineLayoutTitle": MessageLookupByLibrary.simpleMessage(
      "Mise en page",
    ),
    "businessLineSelectionHint": MessageLookupByLibrary.simpleMessage(
      "La ligne choisie est vérifiée automatiquement.",
    ),
    "businessLineSelectionHintShort": MessageLookupByLibrary.simpleMessage(
      "La ligne choisie est vérifiée automatiquement.",
    ),
    "businessLineTitle": MessageLookupByLibrary.simpleMessage(
      "Ligne par défaut",
    ),
    "businessLines": MessageLookupByLibrary.simpleMessage("Lignes"),
    "businessLinesEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucune ligne chargée. Vérifiez votre abonnement.",
    ),
    "businessLinesLoading": MessageLookupByLibrary.simpleMessage(
      "Chargement des lignes disponibles…",
    ),
    "businessLocalDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Printers, NAS, and other local devices bypass the proxy",
    ),
    "businessLocalDirectDescMobile": MessageLookupByLibrary.simpleMessage(
      "Imprimantes, NAS et similaires sans proxy",
    ),
    "businessLocalExport": MessageLookupByLibrary.simpleMessage(
      "Exporter vers un fichier local",
    ),
    "businessLocalPorts": MessageLookupByLibrary.simpleMessage("Ports locaux"),
    "businessLocked": MessageLookupByLibrary.simpleMessage("Verrouillé"),
    "businessLockedExit": MessageLookupByLibrary.simpleMessage(
      "Sortie verrouillée",
    ),
    "businessMainlandDirect": MessageLookupByLibrary.simpleMessage(
      "Connexion directe à la Chine continentale",
    ),
    "businessManage": MessageLookupByLibrary.simpleMessage("Gérer"),
    "businessManualSelect": MessageLookupByLibrary.simpleMessage(
      "Sélection manuelle",
    ),
    "businessMine": MessageLookupByLibrary.simpleMessage("Moi"),
    "businessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "L’icône de la barre affiche toujours l’état de connexion",
    ),
    "businessMinimizeToTray": MessageLookupByLibrary.simpleMessage(
      "Réduire dans la zone de notification",
    ),
    "businessMitmWarning": MessageLookupByLibrary.simpleMessage(
      "MITM déchiffre le trafic HTTPS des domaines correspondants. Activez-le uniquement pour les modules de confiance.",
    ),
    "businessMonthTraffic": MessageLookupByLibrary.simpleMessage(
      "Trafic de cet appareil",
    ),
    "businessMonthUsed": MessageLookupByLibrary.simpleMessage(
      "Utilisé ce mois-ci",
    ),
    "businessMoreAppearance": MessageLookupByLibrary.simpleMessage(
      "Plus d\'options d\'apparence",
    ),
    "businessMultiplier": m20,
    "businessNetworkStack": MessageLookupByLibrary.simpleMessage("Pile réseau"),
    "businessNoExitInfo": MessageLookupByLibrary.simpleMessage(
      "Aucune donnée de sortie",
    ),
    "businessNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Aucun appareil lié pour l’instant",
    ),
    "businessNotConnected": MessageLookupByLibrary.simpleMessage(
      "Non connecté",
    ),
    "businessNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "businessNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "businessOnDemandConnection": MessageLookupByLibrary.simpleMessage(
      "Connexion à la demande",
    ),
    "businessOnDemandConnectionDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect automatically when the chosen Wi-Fi is connected",
    ),
    "businessOnDemandEmpty": MessageLookupByLibrary.simpleMessage(
      "Ajoutez un réseau Wi-Fi pour mettre l’application en pause lorsque vous vous y connectez.",
    ),
    "businessOnboardingFactDashboard": MessageLookupByLibrary.simpleMessage(
      "Consultez les statistiques sur le tableau de bord",
    ),
    "businessOnboardingFactImport": MessageLookupByLibrary.simpleMessage(
      "Ajoutez un appareil et obtenez vos lignes",
    ),
    "businessOnboardingFactStatus": MessageLookupByLibrary.simpleMessage(
      "Consultez l’état de connexion des lignes",
    ),
    "businessOnboardingFailedChangeLink": MessageLookupByLibrary.simpleMessage(
      "Utiliser un autre lien d’abonnement",
    ),
    "businessOnboardingFailedDays": m21,
    "businessOnboardingFailedExpiredDescription": m22,
    "businessOnboardingFailedExpiredTitle":
        MessageLookupByLibrary.simpleMessage("Cet abonnement a expiré"),
    "businessOnboardingFailedPackage": MessageLookupByLibrary.simpleMessage(
      "Offre",
    ),
    "businessOnboardingFailedPastedUrl": MessageLookupByLibrary.simpleMessage(
      "Lien collé",
    ),
    "businessOnboardingFailedRenew": MessageLookupByLibrary.simpleMessage(
      "Renouveler",
    ),
    "businessOnboardingFailedRetainedConfig": MessageLookupByLibrary.simpleMessage(
      "Votre configuration précédente est conservée et le client peut continuer à fonctionner.",
    ),
    "businessOnboardingFailedRetry": MessageLookupByLibrary.simpleMessage(
      "Revérifier",
    ),
    "businessOnboardingFailedStatus": MessageLookupByLibrary.simpleMessage(
      "État",
    ),
    "businessOnboardingFailedStep": m23,
    "businessOnboardingHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous à Tianji Cloud en trois étapes",
    ),
    "businessOnboardingImportConnect": MessageLookupByLibrary.simpleMessage(
      "Importer et connecter",
    ),
    "businessOnboardingScanFile": MessageLookupByLibrary.simpleMessage(
      "Scanner le QR code / choisir un fichier",
    ),
    "businessOnboardingUrlHint": MessageLookupByLibrary.simpleMessage(
      "Collez un lien Tianji Cloud",
    ),
    "businessOnboardingUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Lien d’abonnement",
    ),
    "businessOpenSource": MessageLookupByLibrary.simpleMessage(
      "Licences open source",
    ),
    "businessOpenSourceDescription": MessageLookupByLibrary.simpleMessage(
      "Basé sur FlClash · GPL-3.0",
    ),
    "businessOpenSourceProjects": MessageLookupByLibrary.simpleMessage(
      "Project · Core · FlClash",
    ),
    "businessOrdinaryWebExit": MessageLookupByLibrary.simpleMessage(
      "Sortie pour les sites ordinaires",
    ),
    "businessOutboundLabel": MessageLookupByLibrary.simpleMessage("Sortie"),
    "businessOverrideSettings": MessageLookupByLibrary.simpleMessage(
      "Remplacements des abonnements",
    ),
    "businessPersonalizationTitle": MessageLookupByLibrary.simpleMessage(
      "Apparence et personnalisation",
    ),
    "businessPortConflictTip": MessageLookupByLibrary.simpleMessage(
      "Le port 7890 est utilisé par un autre programme, TianjiCloud ne peut donc pas l’écouter. Les paramètres réseau n’ont pas été modifiés ; vous pouvez continuer à naviguer.",
    ),
    "businessPrivacyTerms": MessageLookupByLibrary.simpleMessage(
      "Confidentialité · Conditions d’utilisation",
    ),
    "businessProfileAddAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "businessProfileAddClipboardRecognized":
        MessageLookupByLibrary.simpleMessage(
          "Lien d’abonnement Tianji Cloud détecté dans le presse-papiers.",
        ),
    "businessProfileAddCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Ajouter des règles à un abonnement existant",
    ),
    "businessProfileAddCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Configuration personnalisée",
    ),
    "businessProfileAddFileDescription": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "businessProfileAddFileTitle": MessageLookupByLibrary.simpleMessage(
      "Fichier local",
    ),
    "businessProfileAddLinkDescription": MessageLookupByLibrary.simpleMessage(
      "Copier depuis le panneau utilisateur",
    ),
    "businessProfileAddLinkTitle": MessageLookupByLibrary.simpleMessage(
      "Lien d’abonnement",
    ),
    "businessProfileAddMoreOptions": MessageLookupByLibrary.simpleMessage(
      "Plus d’options",
    ),
    "businessProfileAddNameHint": MessageLookupByLibrary.simpleMessage(
      "Laisser vide pour utiliser le nom de l’offre de l’abonnement",
    ),
    "businessProfileAddNameLabel": MessageLookupByLibrary.simpleMessage(
      "Nom (facultatif)",
    ),
    "businessProfileAddSubmit": MessageLookupByLibrary.simpleMessage(
      "Importer et vérifier",
    ),
    "businessProfileAddTitle": MessageLookupByLibrary.simpleMessage(
      "Ajouter un abonnement",
    ),
    "businessProfileAddUrlHint": MessageLookupByLibrary.simpleMessage(
      "Coller le lien d’abonnement",
    ),
    "businessProfileAddUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Lien d’abonnement",
    ),
    "businessProfileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "L’importation est d’abord vérifiée. Une erreur d’analyse ne remplacera pas le profil actif.",
    ),
    "businessProfileEditDelete": MessageLookupByLibrary.simpleMessage(
      "Supprimer cet abonnement",
    ),
    "businessProfileEditDeleteDescription": MessageLookupByLibrary.simpleMessage(
      "Supprime uniquement cette configuration locale. Votre compte et votre forfait Tianji Cloud ne sont pas affectés.",
    ),
    "businessProfileEditDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Supprimer l’abonnement",
    ),
    "businessProfileEditExpire": MessageLookupByLibrary.simpleMessage("Expire"),
    "businessProfileEditExtendDescription":
        MessageLookupByLibrary.simpleMessage("Substitutions actives : "),
    "businessProfileEditExtendSuffix": MessageLookupByLibrary.simpleMessage(
      " éléments",
    ),
    "businessProfileEditExtensionTitle": MessageLookupByLibrary.simpleMessage(
      "Substitutions et scripts",
    ),
    "businessProfileEditGroupCountSuffix": MessageLookupByLibrary.simpleMessage(
      " groupes",
    ),
    "businessProfileEditHide": MessageLookupByLibrary.simpleMessage("Masquer"),
    "businessProfileEditLineCountSeparator":
        MessageLookupByLibrary.simpleMessage(" · "),
    "businessProfileEditLineLabel": MessageLookupByLibrary.simpleMessage(
      "Lignes",
    ),
    "businessProfileEditManage": MessageLookupByLibrary.simpleMessage("Gérer"),
    "businessProfileEditOpen": MessageLookupByLibrary.simpleMessage("Ouvrir"),
    "businessProfileEditPlan": MessageLookupByLibrary.simpleMessage("Forfait"),
    "businessProfileEditPreviewDescription": MessageLookupByLibrary.simpleMessage(
      "Aperçu en lecture seule. Utilisez la configuration personnalisée pour modifier.",
    ),
    "businessProfileEditPrivacy": MessageLookupByLibrary.simpleMessage(
      "Ce lien contient un jeton personnel. Ne le partagez pas.",
    ),
    "businessProfileEditRawTitle": MessageLookupByLibrary.simpleMessage(
      "Voir la configuration d’origine",
    ),
    "businessProfileEditRenew": MessageLookupByLibrary.simpleMessage(
      "Renouveler / mettre à niveau",
    ),
    "businessProfileEditShow": MessageLookupByLibrary.simpleMessage("Afficher"),
    "businessProfileEditSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "Détails du forfait",
    ),
    "businessProfileEditTitle": MessageLookupByLibrary.simpleMessage(
      "Modifier l’abonnement",
    ),
    "businessProfilesSortDescription": MessageLookupByLibrary.simpleMessage(
      "Faites glisser pour changer l’ordre. Les abonnements en tête s’affichent en premier dans le tableau de bord et la barre système.",
    ),
    "businessProfilesSortTitle": MessageLookupByLibrary.simpleMessage(
      "Réorganiser les abonnements",
    ),
    "businessProvidersTitle": MessageLookupByLibrary.simpleMessage(
      "Ensembles de proxys et de règles",
    ),
    "businessProxyCardDensity": MessageLookupByLibrary.simpleMessage(
      "Densité des cartes proxy",
    ),
    "businessProxyCheckedGroup": m24,
    "businessProxyDnsRemote": MessageLookupByLibrary.simpleMessage(
      "Les domaines du trafic proxy sont résolus par la ligne",
    ),
    "businessProxyIcons": MessageLookupByLibrary.simpleMessage("Icônes proxy"),
    "businessProxyNextConnection": MessageLookupByLibrary.simpleMessage(
      "Les changements prennent effet à la prochaine connexion",
    ),
    "businessProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Ensembles de proxys",
    ),
    "businessProxyReconnect": MessageLookupByLibrary.simpleMessage(
      "Reconnecter maintenant",
    ),
    "businessProxySearchHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher des applications",
    ),
    "businessProxySelectedBypass": MessageLookupByLibrary.simpleMessage(
      "Contourner le proxy pour les apps cochées",
    ),
    "businessProxySelectedCount": m25,
    "businessProxySelectedOnly": MessageLookupByLibrary.simpleMessage(
      "Proxy uniquement pour les apps cochées",
    ),
    "businessProxyTraffic": MessageLookupByLibrary.simpleMessage("Proxy"),
    "businessProxyUncheckedGroup": MessageLookupByLibrary.simpleMessage(
      "Non cochées",
    ),
    "businessRecheck": MessageLookupByLibrary.simpleMessage(
      "Vérifier à nouveau",
    ),
    "businessRegionAT": MessageLookupByLibrary.simpleMessage("Autriche"),
    "businessRegionAU": MessageLookupByLibrary.simpleMessage("Australie"),
    "businessRegionBE": MessageLookupByLibrary.simpleMessage("Belgique"),
    "businessRegionBR": MessageLookupByLibrary.simpleMessage("Brésil"),
    "businessRegionCA": MessageLookupByLibrary.simpleMessage("Canada"),
    "businessRegionCO": MessageLookupByLibrary.simpleMessage("Colombie"),
    "businessRegionCZ": MessageLookupByLibrary.simpleMessage("Tchéquie"),
    "businessRegionDE": MessageLookupByLibrary.simpleMessage("Allemagne"),
    "businessRegionFR": MessageLookupByLibrary.simpleMessage("France"),
    "businessRegionGB": MessageLookupByLibrary.simpleMessage("Royaume-Uni"),
    "businessRegionHK": MessageLookupByLibrary.simpleMessage("Hong Kong"),
    "businessRegionIT": MessageLookupByLibrary.simpleMessage("Italie"),
    "businessRegionJP": MessageLookupByLibrary.simpleMessage("Japon"),
    "businessRegionKR": MessageLookupByLibrary.simpleMessage("Corée du Sud"),
    "businessRegionLocalDns": MessageLookupByLibrary.simpleMessage(
      "Les domaines de Chine continentale sont résolus localement",
    ),
    "businessRegionRO": MessageLookupByLibrary.simpleMessage("Roumanie"),
    "businessRegionSE": MessageLookupByLibrary.simpleMessage("Suède"),
    "businessRegionSG": MessageLookupByLibrary.simpleMessage("Singapour"),
    "businessRegionTW": MessageLookupByLibrary.simpleMessage("Taïwan"),
    "businessRegionUS": MessageLookupByLibrary.simpleMessage("États-Unis"),
    "businessRemainingLabel": MessageLookupByLibrary.simpleMessage("Restant"),
    "businessReplace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "businessResidential": MessageLookupByLibrary.simpleMessage("Résidentiel"),
    "businessResidentialBroadband": MessageLookupByLibrary.simpleMessage(
      "Haut débit résidentiel",
    ),
    "businessResidentialCheckDesc": MessageLookupByLibrary.simpleMessage(
      "Warn when the residential exit is abnormal",
    ),
    "businessResidentialLockedHint": m26,
    "businessResidentialModeTitle": MessageLookupByLibrary.simpleMessage(
      "Mode de sortie résidentielle",
    ),
    "businessResidentialShort": MessageLookupByLibrary.simpleMessage(
      "Résidentiel",
    ),
    "businessRestoreAction": MessageLookupByLibrary.simpleMessage("Restaurer…"),
    "businessRestoreFromFileWebDav": MessageLookupByLibrary.simpleMessage(
      "Restaurer depuis un fichier ou WebDAV",
    ),
    "businessRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "Seule la ligne par défaut change ; les autres règles restent identiques.",
    ),
    "businessRuleModeRequired": MessageLookupByLibrary.simpleMessage(
      "Le routage intelligent est désactivé. Cette ligne par défaut n’est pas utilisée actuellement.",
    ),
    "businessRuleProviders": MessageLookupByLibrary.simpleMessage(
      "Ensembles de règles",
    ),
    "businessScanPrompt": MessageLookupByLibrary.simpleMessage(
      "Placez le QR de liaison dans le cadre",
    ),
    "businessSearchEscClose": MessageLookupByLibrary.simpleMessage(
      "Échap pour fermer",
    ),
    "businessSearchFilterHint": MessageLookupByLibrary.simpleMessage(
      "Only lines matching a name or region are shown",
    ),
    "businessSearchHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher un nom ou une région",
    ),
    "businessSearchNoMatchHint": MessageLookupByLibrary.simpleMessage(
      "Try another keyword, such as a region or a line name",
    ),
    "businessSearchResultCount": m27,
    "businessSelected": MessageLookupByLibrary.simpleMessage("Sélectionné"),
    "businessSelectionStale": MessageLookupByLibrary.simpleMessage(
      "L’abonnement ou le mode a changé. Rouvrez la sélection.",
    ),
    "businessSettingsAboutAndUpdate": MessageLookupByLibrary.simpleMessage(
      "À propos et mises à jour",
    ),
    "businessSettingsAdvanced": MessageLookupByLibrary.simpleMessage("Avancé"),
    "businessSettingsAdvancedSummary": MessageLookupByLibrary.simpleMessage(
      "Connexion, règles et remplacements, activité réseau",
    ),
    "businessSettingsAppearance": MessageLookupByLibrary.simpleMessage(
      "Apparence",
    ),
    "businessSettingsBehavior": MessageLookupByLibrary.simpleMessage(
      "Comportement",
    ),
    "businessSettingsChannelBeta": MessageLookupByLibrary.simpleMessage(
      "Beta channel",
    ),
    "businessSettingsChannelStable": MessageLookupByLibrary.simpleMessage(
      "Stable channel",
    ),
    "businessSettingsCommon": MessageLookupByLibrary.simpleMessage("Général"),
    "businessSettingsGeneralSummary": MessageLookupByLibrary.simpleMessage(
      "Langue, rappels, confidentialité",
    ),
    "businessSettingsGeoData": MessageLookupByLibrary.simpleMessage(
      "Données Geo",
    ),
    "businessSettingsGeoDataDesc": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "businessSettingsHotkeys": MessageLookupByLibrary.simpleMessage(
      "Raccourcis",
    ),
    "businessSettingsIcons": MessageLookupByLibrary.simpleMessage("Icônes"),
    "businessSettingsInboundPorts": MessageLookupByLibrary.simpleMessage(
      "Entrées et ports",
    ),
    "businessSettingsInboundPortsDesc": MessageLookupByLibrary.simpleMessage(
      "Ports, proxy LAN, contrôleur externe, authentification",
    ),
    "businessSettingsKernelOptions": MessageLookupByLibrary.simpleMessage(
      "Options du noyau",
    ),
    "businessSettingsKernelOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "URL de test, délai unifié, concurrence TCP, Hosts",
    ),
    "businessSettingsNetworkAdvanced": MessageLookupByLibrary.simpleMessage(
      "Réseau (avancé)",
    ),
    "businessSettingsNetworkSummary": MessageLookupByLibrary.simpleMessage(
      "IPv6, LAN direct, residential check",
    ),
    "businessSettingsOther": MessageLookupByLibrary.simpleMessage("Autre"),
    "businessSettingsPrivacy": MessageLookupByLibrary.simpleMessage(
      "Confidentialité",
    ),
    "businessSettingsReminders": MessageLookupByLibrary.simpleMessage(
      "Rappels",
    ),
    "businessSettingsRules": MessageLookupByLibrary.simpleMessage(
      "Règles et remplacements",
    ),
    "businessSettingsRulesAndKernel": MessageLookupByLibrary.simpleMessage(
      "Règles et noyau",
    ),
    "businessSettingsRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Règles ajoutées, scripts, jeux de règles, filtres, proxys",
    ),
    "businessSettingsStartup": MessageLookupByLibrary.simpleMessage(
      "Démarrage",
    ),
    "businessSettingsStartupWindow": MessageLookupByLibrary.simpleMessage(
      "Démarrage et fenêtre",
    ),
    "businessSettingsTroubleshoot": MessageLookupByLibrary.simpleMessage(
      "Dépannage",
    ),
    "businessSettingsTroubleshootAndSystem":
        MessageLookupByLibrary.simpleMessage("Dépannage et système"),
    "businessSettingsTun": MessageLookupByLibrary.simpleMessage(
      "Paramètres de l’adaptateur virtuel",
    ),
    "businessSettingsTunDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Pile réseau, carte de sortie, MTU, routes",
    ),
    "businessSettingsTunDescMobile": MessageLookupByLibrary.simpleMessage(
      "Pile réseau, MTU, routes",
    ),
    "businessSettingsUpdateSummary": MessageLookupByLibrary.simpleMessage(
      "Beta, auto-update, version",
    ),
    "businessSilentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start without showing the main window",
    ),
    "businessSmartRouting": MessageLookupByLibrary.simpleMessage(
      "Routage intelligent",
    ),
    "businessSortByDelay": MessageLookupByLibrary.simpleMessage(
      "Trier par latence",
    ),
    "businessSortDefault": MessageLookupByLibrary.simpleMessage(
      "Tri : par défaut",
    ),
    "businessSortDelay": MessageLookupByLibrary.simpleMessage("Tri : latence"),
    "businessStartingService": MessageLookupByLibrary.simpleMessage(
      "Démarrage du service…",
    ),
    "businessStatusActive": MessageLookupByLibrary.simpleMessage("Actif"),
    "businessStatusExpiringSoon": MessageLookupByLibrary.simpleMessage(
      "Expire bientôt",
    ),
    "businessSubscriptionAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique de l’abonnement",
    ),
    "businessSubscriptionAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Actualisation automatique après un changement de ligne",
    ),
    "businessSubscriptionDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de l’abonnement",
    ),
    "businessSubscriptionUpdatedAt": m28,
    "businessSubscriptions": MessageLookupByLibrary.simpleMessage(
      "Abonnements",
    ),
    "businessSubstitutedCategories": m29,
    "businessSwitchConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Les connexions via le proxy seront brièvement rétablies.",
    ),
    "businessSwitchConfirmTitle": m30,
    "businessSwitchMode": MessageLookupByLibrary.simpleMessage(
      "Changer de mode",
    ),
    "businessSystemProxyDescription": MessageLookupByLibrary.simpleMessage(
      "Acheminer HTTP via le proxy système.",
    ),
    "businessSystemProxyHttp": MessageLookupByLibrary.simpleMessage(
      "Fournir un proxy HTTP aux apps",
    ),
    "businessSystemProxyTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Only apps that honor the system proxy (browsers, etc.)",
    ),
    "businessTapToConnect": MessageLookupByLibrary.simpleMessage(
      "Touchez pour vous connecter",
    ),
    "businessTestAll": MessageLookupByLibrary.simpleMessage("Tout tester"),
    "businessToolsAppearance": MessageLookupByLibrary.simpleMessage(
      "Mode d’apparence",
    ),
    "businessToolsAppearanceLanguage": MessageLookupByLibrary.simpleMessage(
      "Apparence et langue",
    ),
    "businessToolsConnectionRequests": MessageLookupByLibrary.simpleMessage(
      "Connexions et requêtes",
    ),
    "businessToolsGeneral": MessageLookupByLibrary.simpleMessage("Général"),
    "businessToolsLocalDirect": MessageLookupByLibrary.simpleMessage(
      "Connecter directement les appareils du réseau local",
    ),
    "businessToolsPerAppProxy": MessageLookupByLibrary.simpleMessage(
      "Proxy par application",
    ),
    "businessToolsRuntimeLogs": MessageLookupByLibrary.simpleMessage(
      "Journaux d’exécution",
    ),
    "businessToolsSimplifiedChinese": MessageLookupByLibrary.simpleMessage(
      "Chinois simplifié",
    ),
    "businessTrafficNotOnTianji": MessageLookupByLibrary.simpleMessage(
      "Le trafic ne passe pas par Tianji",
    ),
    "businessTrafficPerMonth": m31,
    "businessTrafficScope": MessageLookupByLibrary.simpleMessage(
      "Statistiques locales · Non comptabilisé dans le forfait",
    ),
    "businessTrafficTotal": m32,
    "businessTunCaption": MessageLookupByLibrary.simpleMessage(
      "Acheminer le trafic de toutes les applications",
    ),
    "businessTunDevice": MessageLookupByLibrary.simpleMessage(
      "Nom de l’adaptateur",
    ),
    "businessTunExcludedRoutes": MessageLookupByLibrary.simpleMessage(
      "Routes exclues",
    ),
    "businessTunMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "businessTunRouteCount": MessageLookupByLibrary.simpleMessage("routes"),
    "businessTunStackGvisorDescription": MessageLookupByLibrary.simpleMessage(
      "TCP et UDP utilisent la pile utilisateur gVisor",
    ),
    "businessTunStackMipsDescription": MessageLookupByLibrary.simpleMessage(
      "TCP et UDP utilisent la pile réseau en espace utilisateur mipstack",
    ),
    "businessTunStackMixed": MessageLookupByLibrary.simpleMessage("Mixte"),
    "businessTunStackMixedDescription": MessageLookupByLibrary.simpleMessage(
      "TCP utilise la pile système et UDP gVisor, pour une meilleure compatibilité",
    ),
    "businessTunStackSystemDescription": MessageLookupByLibrary.simpleMessage(
      "TCP et UDP utilisent la pile réseau du système",
    ),
    "businessTunTakeoverDescription": MessageLookupByLibrary.simpleMessage(
      "L’adaptateur virtuel prend en charge toutes les applications, y compris les terminaux, jeux et applications qui ignorent le proxy système. Le service système doit être exécuté en administrateur.",
    ),
    "businessTunTakeoverMode": MessageLookupByLibrary.simpleMessage(
      "Prise en charge du trafic",
    ),
    "businessTunTakeoverRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended · All apps go through Tianji Cloud, including games and the command line",
    ),
    "businessTunUnauthorizedTitle": MessageLookupByLibrary.simpleMessage(
      "Adaptateur virtuel non autorisé",
    ),
    "businessTypographyLayout": MessageLookupByLibrary.simpleMessage(
      "Texte et disposition",
    ),
    "businessUnboundDescription": MessageLookupByLibrary.simpleMessage(
      "Votre offre, les jours restants et le trafic apparaîtront ici après l’appairage.",
    ),
    "businessUpdateAvailable": m33,
    "businessUpdateDaily": MessageLookupByLibrary.simpleMessage("Chaque jour"),
    "businessUpdateHour1": MessageLookupByLibrary.simpleMessage(
      "Toutes les heures",
    ),
    "businessUpdateHour12": MessageLookupByLibrary.simpleMessage(
      "Toutes les 12 heures",
    ),
    "businessUpdateHour6": MessageLookupByLibrary.simpleMessage(
      "Toutes les 6 heures",
    ),
    "businessUsagePercent": m34,
    "businessVersion": MessageLookupByLibrary.simpleMessage("Version"),
    "businessViewDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Voir le diagnostic",
    ),
    "businessVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "businessVpnPermission": MessageLookupByLibrary.simpleMessage(
      "Autorisez le VPN lors de la première connexion",
    ),
    "businessWebDavBackup": MessageLookupByLibrary.simpleMessage(
      "Sauvegarde WebDAV",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Domaines contournés"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines contournés ne s’appliquent que si le proxy système est activé.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Contourner les adresses privées",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Algorithme de cache",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Le cache est corrompu. Le vider ?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Taille du cache"),
    "cacheReleased": MessageLookupByLibrary.simpleMessage("Cache libéré"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Autorisez l’accès à l’appareil photo dans les réglages du système pour scanner des codes QR, ou choisissez une image de code QR dans l’album.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de l’appareil photo requise",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Appareil photo indisponible",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage(
      "Tout désélectionner",
    ),
    "cannotSave": MessageLookupByLibrary.simpleMessage(
      "Enregistrement impossible",
    ),
    "certificate": MessageLookupByLibrary.simpleMessage("Certificat"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec du changement de proxy ; la sélection précédente a été rétablie",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Changements majeurs",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage(
      "Corrections de bugs",
    ),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage(
      "Performances",
    ),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Annulations"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage(
      "Vérifier les certificats TLS",
    ),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Sans vérification TLS, les abonnements et les sauvegardes sont exposés aux attaques de l’homme du milieu.",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher des mises à jour",
    ),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "L’app est déjà à jour",
    ),
    "checkUpdateTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Trop de vérifications de mise à jour. Réessayez plus tard",
    ),
    "checkingExit": MessageLookupByLibrary.simpleMessage(
      "Vérification de la sortie…",
    ),
    "chooseFile": MessageLookupByLibrary.simpleMessage("Choisir un fichier"),
    "cipher": MessageLookupByLibrary.simpleMessage("Chiffrement"),
    "clearData": MessageLookupByLibrary.simpleMessage("Effacer les données"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "Cela supprime tous les profils, réglages et données locales, puis ferme l’app. Rouvrez-la pour repartir de zéro.",
    ),
    "clearDataFailed": m35,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Vider le cache DNS"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Échec du vidage du cache DNS",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Effacer la recherche"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Empreinte client",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Exporter vers le presse-papiers",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Importer depuis le presse-papiers",
    ),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "Aucun nom de package valide dans le presse-papiers",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de copier dans le presse-papiers. La sélection est peut-être trop volumineuse",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "closeAllConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer toutes les connexions",
    ),
    "closeConnection": MessageLookupByLibrary.simpleMessage(
      "Fermer la connexion",
    ),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer les connexions",
    ),
    "cloudBackupAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Les paramètres sont sauvegardés automatiquement sur Tianji Cloud. Les liens et clés ne sont jamais envoyés.",
    ),
    "cloudBackupConflictDesc": MessageLookupByLibrary.simpleMessage(
      "Un autre appareil a envoyé une sauvegarde plus récente. Écraser le cloud ou restaurer d’abord ?",
    ),
    "cloudBackupConflictTitle": MessageLookupByLibrary.simpleMessage(
      "Une sauvegarde plus récente existe dans le cloud",
    ),
    "cloudBackupNotFound": MessageLookupByLibrary.simpleMessage(
      "Aucune sauvegarde cloud trouvée",
    ),
    "cloudBackupNow": MessageLookupByLibrary.simpleMessage(
      "Sauvegarder maintenant",
    ),
    "cloudBackupOverwrite": MessageLookupByLibrary.simpleMessage(
      "Écraser le cloud",
    ),
    "cloudBackupRestoreFirst": MessageLookupByLibrary.simpleMessage(
      "Restaurer d’abord",
    ),
    "cloudBackupRestorePreview": m36,
    "cloudBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Sauvegarde cloud Tianji",
    ),
    "cloudBackupTooLarge": MessageLookupByLibrary.simpleMessage(
      "La sauvegarde dépasse la limite de 256 Kio",
    ),
    "cloudRestoreNow": MessageLookupByLibrary.simpleMessage(
      "Restaurer depuis le cloud",
    ),
    "color": MessageLookupByLibrary.simpleMessage("Couleur"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Style de couleur"),
    "columns": MessageLookupByLibrary.simpleMessage("Colonnes"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "compactSidebar": MessageLookupByLibrary.simpleMessage(
      "Barre latérale compacte",
    ),
    "compatible": MessageLookupByLibrary.simpleMessage("Mode de compatibilité"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment effacer toutes les données ?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer ce groupe de proxys ?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment quitter la fenêtre actuelle ?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le plantage du cœur ?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion TCP",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle de congestion TCP ne fonctionne qu’avec la pile mips.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connecté"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "connectionAddDomainRule": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle pour ce domaine",
    ),
    "connectionBlockedLabel": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "connectionCloseThis": MessageLookupByLibrary.simpleMessage(
      "Fermer cette connexion",
    ),
    "connectionGroup": MessageLookupByLibrary.simpleMessage("Groupe"),
    "connectionLocalDevice": MessageLookupByLibrary.simpleMessage(
      "Cet appareil",
    ),
    "connectionMatchedRule": MessageLookupByLibrary.simpleMessage(
      "Règle appliquée",
    ),
    "connectionProcessPath": MessageLookupByLibrary.simpleMessage(
      "Chemin du processus",
    ),
    "connectionSearchHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher un domaine, une app ou une règle",
    ),
    "connectionSniffedDomain": MessageLookupByLibrary.simpleMessage(
      "Domaine détecté",
    ),
    "connectionSourceAddress": MessageLookupByLibrary.simpleMessage(
      "Adresse source",
    ),
    "connectionStartTime": MessageLookupByLibrary.simpleMessage(
      "Heure de début",
    ),
    "connectionStats": MessageLookupByLibrary.simpleMessage(
      "Statistiques de connexion",
    ),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct, requêtes récentes et requêtes DNS",
    ),
    "connectionSummary": m37,
    "connectionSustained": MessageLookupByLibrary.simpleMessage("Écoulé"),
    "connectionTargetIp": MessageLookupByLibrary.simpleMessage(
      "IP de destination",
    ),
    "connectionTrafficPath": MessageLookupByLibrary.simpleMessage(
      "Chemin du trafic",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connexions"),
    "connectionsAndRequests": MessageLookupByLibrary.simpleMessage(
      "Connexions et requêtes",
    ),
    "connectionsLiveShort": MessageLookupByLibrary.simpleMessage("En direct"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivité : "),
    "content": MessageLookupByLibrary.simpleMessage("Contenu"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Le contenu ne peut pas être vide",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Gérer les règles ajoutées globales",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copier"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("Copier en Base64"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("Copier en cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage(
      "Copier la destination",
    ),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copier les variables d’environnement",
    ),
    "copyHost": MessageLookupByLibrary.simpleMessage("Copier l’hôte"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copier le lien"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("Copier la requête"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("Copier la réponse"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage(
      "Copier le corps de la réponse",
    ),
    "copySubscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Copier le lien de l’abonnement",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copié avec succès"),
    "core": MessageLookupByLibrary.simpleMessage("Cœur"),
    "coreBlockedByPolicyTip": m38,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows Smart App Control a bloqué TianjiCloudCore.exe car il n’est pas signé. Ouvrez Sécurité Windows → Contrôle des applications et du navigateur → Paramètres de Smart App Control, choisissez Désactivé, puis relancez 天机云. Smart App Control ne peut pas être réactivé sans réinstaller Windows.",
    ),
    "coreRecoveryFailed": m39,
    "coreRecoveryInterrupted": MessageLookupByLibrary.simpleMessage(
      "Connexion interrompue. Récupération automatique…",
    ),
    "coreRecoverySucceeded": MessageLookupByLibrary.simpleMessage(
      "Connexion rétablie",
    ),
    "coreStartupFailure": MessageLookupByLibrary.simpleMessage(
      "Échec du démarrage du cœur",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("État du cœur"),
    "coreStopped": MessageLookupByLibrary.simpleMessage("Cœur arrêté"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage(
      "L’application a perdu la connexion au cœur",
    ),
    "coreStoppedWithReason": m40,
    "country": MessageLookupByLibrary.simpleMessage("Région"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Plantage détecté"),
    "crashDetectedTip": m41,
    "crashTest": MessageLookupByLibrary.simpleMessage("Test de plantage"),
    "create": MessageLookupByLibrary.simpleMessage("Créer"),
    "createProfileFromUrlTip": m42,
    "creationTime": MessageLookupByLibrary.simpleMessage("Date de création"),
    "currentExpiry": MessageLookupByLibrary.simpleMessage("Expiration"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Contient le bouton de démarrage et ne peut pas être retiré",
    ),
    "currentProfileLabel": MessageLookupByLibrary.simpleMessage("Actuel"),
    "currentThemeSet": MessageLookupByLibrary.simpleMessage("Thème actuel"),
    "currentUsage": MessageLookupByLibrary.simpleMessage(
      "Utilisé sur la période",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customAddProxy": MessageLookupByLibrary.simpleMessage("Ajouter un proxy"),
    "customColor": MessageLookupByLibrary.simpleMessage(
      "Couleur personnalisée",
    ),
    "customEditorPanelEmpty": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez un élément pour modifier ses réglages ici.",
    ),
    "customGroupMemberSummary": m43,
    "customGroupRuleUsage": m44,
    "customGroupsLabel": MessageLookupByLibrary.simpleMessage("Groupes"),
    "customImportDroppedSubRules": m45,
    "customImportFromLink": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un lien",
    ),
    "customIssueCoreRejected": m46,
    "customIssueDialerLoop": m47,
    "customIssueDuplicateName": m48,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "Le nom est vide",
    ),
    "customIssueGroupLoop": m49,
    "customIssueInvalidEmptyFallback": m50,
    "customIssueInvalidFilter": m51,
    "customIssueMissingDialer": m52,
    "customIssueMissingProviders": m53,
    "customIssueMissingProxies": m54,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy ni fournisseur de proxys n’est sélectionné ; le cœur rejette donc ce groupe",
    ),
    "customIssueReservedName": m55,
    "customIssuesSummary": m56,
    "customPreviewMerged": MessageLookupByLibrary.simpleMessage(
      "Prévisualiser la configuration fusionnée",
    ),
    "customProfile": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customProvidersAndDialers": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs et chaînage",
    ),
    "customProxyCardTitle": MessageLookupByLibrary.simpleMessage(
      "Proxys personnalisés",
    ),
    "customProxyGroupUsage": m57,
    "customProxySubscriptionNote": MessageLookupByLibrary.simpleMessage(
      "Les proxys de l’abonnement s’affichent avec ceux-ci.",
    ),
    "customProxyUnreferenced": MessageLookupByLibrary.simpleMessage(
      "Non référencé",
    ),
    "customResources": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customRoutingAdd": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle",
    ),
    "customRoutingAddTitle": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle",
    ),
    "customRoutingAppTab": MessageLookupByLibrary.simpleMessage("Application"),
    "customRoutingAppsLocal": MessageLookupByLibrary.simpleMessage(
      "Applications · Cet appareil",
    ),
    "customRoutingByRegion": MessageLookupByLibrary.simpleMessage(
      "Par région (plus rapide)",
    ),
    "customRoutingChooseExit": m58,
    "customRoutingDescription": MessageLookupByLibrary.simpleMessage(
      "Choisissez une application ou un site et son itinéraire. Le reste suit votre choix dans la page Lignes. Les règles suivent votre compte lorsque vous changez d’appareil.",
    ),
    "customRoutingDirect": MessageLookupByLibrary.simpleMessage(
      "Sans proxy (direct)",
    ),
    "customRoutingDomainHelper": MessageLookupByLibrary.simpleMessage(
      "Subdomains apply too (e.g. chat.openai.com).",
    ),
    "customRoutingEffect": m59,
    "customRoutingEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Par exemple, ChatGPT via les États-Unis et Telegram via le Japon ; le reste ne change pas.",
    ),
    "customRoutingEntryCount": m60,
    "customRoutingEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "Choisir l’itinéraire d’une app ou d’un site",
    ),
    "customRoutingFastestDelay": m61,
    "customRoutingFastestPrefix": MessageLookupByLibrary.simpleMessage(
      "Plus rapide : ",
    ),
    "customRoutingFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "Suivre le choix global",
    ),
    "customRoutingInstalledCount": m62,
    "customRoutingLineCount": m63,
    "customRoutingMore": MessageLookupByLibrary.simpleMessage(
      "Plus : lignes / groupes / sélection multiple automatique",
    ),
    "customRoutingNextChooseExit": MessageLookupByLibrary.simpleMessage(
      "Suivant : choisir une ligne",
    ),
    "customRoutingNextChooseExitCount": m64,
    "customRoutingPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Used to list the apps on this phone for you to choose. Read on this device only, never uploaded.",
    ),
    "customRoutingPermissionLater": MessageLookupByLibrary.simpleMessage(
      "You can also start with Services",
    ),
    "customRoutingPermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Access to installed apps is needed",
    ),
    "customRoutingRegionAutoFastest": m65,
    "customRoutingRegionCapsule": m66,
    "customRoutingRegionCapsuleNoDelay": m67,
    "customRoutingSave": MessageLookupByLibrary.simpleMessage(
      "Enregistrer la règle",
    ),
    "customRoutingSearchAppsHint": MessageLookupByLibrary.simpleMessage(
      "Search apps",
    ),
    "customRoutingServiceTab": MessageLookupByLibrary.simpleMessage(
      "Services courants",
    ),
    "customRoutingServicesHint": MessageLookupByLibrary.simpleMessage(
      "Un service populaire ajoute à la fois son application et son site.",
    ),
    "customRoutingSitesAccount": MessageLookupByLibrary.simpleMessage(
      "Sites · Synchronisés au compte",
    ),
    "customRoutingSitesDescription": MessageLookupByLibrary.simpleMessage(
      "Les règles de sites seront synchronisées au compte et conservées lors d’un changement d’appareil.",
    ),
    "customRoutingSitesNotice": MessageLookupByLibrary.simpleMessage(
      "Website rules follow your account, so they also apply on other devices signed in to the same account.",
    ),
    "customRoutingTitle": MessageLookupByLibrary.simpleMessage(
      "Routage personnalisé",
    ),
    "customRoutingTunEnable": MessageLookupByLibrary.simpleMessage("Activer"),
    "customRoutingTunNotice": MessageLookupByLibrary.simpleMessage(
      "Les règles d’app nécessitent l’activation de l’interface réseau virtuelle",
    ),
    "customRoutingWebsiteTab": MessageLookupByLibrary.simpleMessage("Site web"),
    "customRuleCardTitle": MessageLookupByLibrary.simpleMessage("Mes règles"),
    "customRulePresets": MessageLookupByLibrary.simpleMessage(
      "Ajouter depuis les préréglages",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Couper"),
    "dark": MessageLookupByLibrary.simpleMessage("Sombre"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Tableau de bord"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Disponibles à l’ajout",
    ),
    "dashboardCardsTitle": MessageLookupByLibrary.simpleMessage(
      "Cartes du tableau de bord",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec de l’enregistrement de la modification ; elle a été annulée",
    ),
    "daysAgo": m68,
    "daysAgoShort": m69,
    "daysUnit": MessageLookupByLibrary.simpleMessage("jours"),
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "Déchiffrer sans confiance locale",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Résout les noms des autres serveurs DNS. Adresses IP uniquement.",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection par défaut",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "defaultTianjiUserAgent": MessageLookupByLibrary.simpleMessage(
      "Par défaut (Tianji Cloud)",
    ),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "La configuration doit être un mappage YAML avec un nom et un type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Délai"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Échec"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Test de délai"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration du test de latence",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteLook": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteMultipTip": m70,
    "deleteTip": m71,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Un client proxy multiplateforme basé sur ClashMeta, simple d’utilisation, open source et sans publicité.",
    ),
    "desktopAsnDescription": MessageLookupByLibrary.simpleMessage(
      "Base de données des systèmes autonomes",
    ),
    "desktopFakeIpExplanation": MessageLookupByLibrary.simpleMessage(
      "198.18.0.0/16 est la plage de mappage fake-IP ; la résolution DNS réelle se fait à la sortie, sans passer par votre FAI local.",
    ),
    "desktopGeoIpDescription": MessageLookupByLibrary.simpleMessage(
      "Base de données de localisation IP",
    ),
    "desktopGeoSiteDescription": MessageLookupByLibrary.simpleMessage(
      "Base de données des catégories de domaines",
    ),
    "desktopResourceLatest": MessageLookupByLibrary.simpleMessage("À jour"),
    "desktopResourceUpdateNote": m72,
    "desktopRuleSetDescription": MessageLookupByLibrary.simpleMessage(
      "Règles fournies par l’abonnement",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "GeoIP de destination",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "ASN de l’IP de destination",
    ),
    "detailRiskFootnote": MessageLookupByLibrary.simpleMessage(
      "Une mauvaise modification peut couper la connexion. Ne la faites qu’avec l’aide du support.",
    ),
    "details": m73,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Repose sur une API tierce ; à titre indicatif uniquement",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Mode développeur"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Le mode développeur est activé.",
    ),
    "diagnosticsCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Vérifiez la connexion et la ligne choisie, puis réessayez.",
    ),
    "diagnosticsCheckLine": MessageLookupByLibrary.simpleMessage(
      "Vérifiez la ligne choisie et réessayez.",
    ),
    "diagnosticsChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "diagnosticsDnsFootnote": MessageLookupByLibrary.simpleMessage(
      "Proxy domains are resolved by the line · Mainland domains by the local DNS",
    ),
    "diagnosticsEnableTun": MessageLookupByLibrary.simpleMessage(
      "Activer l’adaptateur réseau virtuel",
    ),
    "diagnosticsFailed": MessageLookupByLibrary.simpleMessage("Non réussi"),
    "diagnosticsImportSubscription": MessageLookupByLibrary.simpleMessage(
      "Liez d’abord cet appareil.",
    ),
    "diagnosticsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "diagnosticsIpv6Blocked": MessageLookupByLibrary.simpleMessage(
      "Le trafic IPv6 est pris en charge par Tianji Cloud ; le cœur a désactivé IPv6, rien n’est envoyé.",
    ),
    "diagnosticsIpv6Checking": MessageLookupByLibrary.simpleMessage(
      "Vérification du trafic IPv6.",
    ),
    "diagnosticsIpv6Direct": MessageLookupByLibrary.simpleMessage(
      "IPv6 n’est pas pris en charge par Tianji Cloud et peut se connecter directement.",
    ),
    "diagnosticsIpv6NoNetwork": MessageLookupByLibrary.simpleMessage(
      "Cet appareil ne dispose pas de réseau IPv6.",
    ),
    "diagnosticsIpv6ProxyOnly": MessageLookupByLibrary.simpleMessage(
      "Le proxy système ne couvre pas toutes les applications ; IPv6 peut passer en direct. Activez l’adaptateur réseau virtuel.",
    ),
    "diagnosticsIpv6Routed": MessageLookupByLibrary.simpleMessage(
      "Le trafic IPv6 est pris en charge par Tianji Cloud et suit la route.",
    ),
    "diagnosticsIpv6Unavailable": MessageLookupByLibrary.simpleMessage(
      "Informations réseau IPv6 indisponibles.",
    ),
    "diagnosticsIpv6VpnNotRouted": MessageLookupByLibrary.simpleMessage(
      "Le VPN ne prend pas en charge IPv6. Activez IPv6 dans les réglages réseau, puis reconnectez-vous.",
    ),
    "diagnosticsIpv6VpnOff": MessageLookupByLibrary.simpleMessage(
      "Le VPN Tianji Cloud est désactivé, IPv6 peut donc se connecter directement. Connectez d’abord le VPN.",
    ),
    "diagnosticsLineCheck": MessageLookupByLibrary.simpleMessage(
      "La ligne correspond à votre choix",
    ),
    "diagnosticsPassed": MessageLookupByLibrary.simpleMessage("Réussi"),
    "diagnosticsRestartService": MessageLookupByLibrary.simpleMessage(
      "Redémarrez le service et réessayez.",
    ),
    "diagnosticsRunAgain": MessageLookupByLibrary.simpleMessage("Relancer"),
    "diagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "Checking each item. This takes about 10 seconds.",
    ),
    "diagnosticsRunningAction": MessageLookupByLibrary.simpleMessage(
      "Diagnosing…",
    ),
    "diagnosticsSelection": MessageLookupByLibrary.simpleMessage(
      "Vérification de la sortie du chemin par défaut",
    ),
    "diagnosticsServiceCheck": MessageLookupByLibrary.simpleMessage(
      "Le service fonctionne",
    ),
    "diagnosticsStart": MessageLookupByLibrary.simpleMessage("Démarrer"),
    "diagnosticsSubscriptionCheck": MessageLookupByLibrary.simpleMessage(
      "L’abonnement est disponible",
    ),
    "diagnosticsSummary": m74,
    "diagnosticsTitle": MessageLookupByLibrary.simpleMessage(
      "Diagnostic rapide",
    ),
    "diagnosticsUnavailableNotice": MessageLookupByLibrary.simpleMessage(
      "Les contrôles de sortie DNS, WebRTC du navigateur et NTP ne sont pas disponibles.",
    ),
    "diagnosticsUnverified": MessageLookupByLibrary.simpleMessage(
      "Non vérifiable",
    ),
    "diagnosticsWebsiteCheck": MessageLookupByLibrary.simpleMessage(
      "Les sites web sont accessibles",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Proxy de connexion"),
    "dialerProxyLoopStopped": m75,
    "dialog": MessageLookupByLibrary.simpleMessage("Boîte de dialogue"),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Résout les domaines des connexions directes.",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Désactiver le transfert ICMP",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Avec le transfert ICMP désactivé, l’adaptateur virtuel répond lui-même au ping, qui n’indique donc plus la latence réelle.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Désactiver le keep-alive TCP",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Désactiver UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Abandonner les modifications ?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Avertissement"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "Cette déclaration explique la nature, les risques et les responsabilités liés à l\'utilisation du Logiciel. Elle n\'ajoute aucune condition à la GPL-3.0 et ne limite aucun des droits que cette licence vous accorde, notamment ceux d\'exécuter, de copier, de modifier et de distribuer le Logiciel. En cas de divergence, la GPL-3.0 prévaut.",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "Rapport avec la licence open source",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "J\'ai lu et compris cette déclaration",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "Pour confirmer que vous avez compris, lisez la déclaration suivante et cochez la case ci-dessous :",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage(
      "Confirmer la déclaration",
    ),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "Cette déclaration peut être révisée dans les versions ultérieures ; chaque version contient celle qui s\'y applique.",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Modifications de cette déclaration",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Avant d\'utiliser 天机云 (« le Logiciel »), lisez attentivement cette déclaration et assurez-vous de bien la comprendre. Appuyer sur « Accepter » signifie que vous avez lu et compris ce qui suit. Si vous ne souhaitez pas continuer, appuyez sur « Quitter ».",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "Dans toute la mesure permise par la loi applicable, ni les développeurs ni aucun contributeur ne sauraient être tenus responsables de dommages directs, indirects, accessoires, spéciaux, punitifs ou consécutifs résultant de l’utilisation ou de l’impossibilité d’utiliser le Logiciel, y compris, sans s’y limiter, la perte de données, les dommages matériels, les pannes réseau, l’interruption d’activité, le manque à gagner ou tout litige qui en découlerait, même s’ils ont été avertis de la possibilité de tels dommages.",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Limitation de responsabilité",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est open source sous licence GPL-3.0. Selon cette licence, vous pouvez l\'exécuter, l\'étudier, le modifier et le distribuer ; lorsque vous distribuez le Logiciel ou une version modifiée, vous devez également en fournir le code source sous GPL-3.0 et conserver les mentions de droits d\'auteur d\'origine.\n\nLes composants tiers du Logiciel, y compris le noyau Clash.Meta, suivent leurs propres licences. Les auteurs d\'origine ne sont pas responsables des problèmes liés aux versions modifiées ou distribuées par d\'autres.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "Licence open source",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel ne fournit lui-même aucun serveur proxy, nœud, abonnement ni service d’accès au réseau, et n’a aucun partenariat, mandat ni lien de garantie avec un quelconque fournisseur de tels services.",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel ne collecte ni ne transmet vos URL d’abonnement, détails de nœuds, contenus de configuration, sites visités, historiques de connexion, contenus de trafic ou journaux. Ces données restent sur votre appareil et les développeurs n’y ont pas accès.\n\nLe Logiciel n’accède au réseau que lorsque vous utilisez une fonction qui en a besoin, par exemple pour récupérer l’URL d’abonnement que vous avez fournie lors de la mise à jour d’un profil, ou pour contacter GitHub lors de la recherche de mises à jour.\n\nLe Logiciel n’inclut aucun service d’analyse ni de rapport de plantage, sur aucune plateforme.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Collecte de données et confidentialité",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "Il vous incombe de vous assurer que l’utilisation du Logiciel est licite là où vous vivez, et vous assumez seul la responsabilité juridique de tout ce que vous faites avec lui et de ses conséquences.\n\nLes abonnements, nœuds et configurations que vous importez relèvent de votre choix. La licéité de leur source, la sécurité de leur contenu et la fiabilité de leur service sont une affaire entre vous et leurs fournisseurs.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Votre responsabilité",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage(
      "Saisissez la déclaration ci-dessus",
    ),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "Ne correspond pas à la déclaration",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "Pour confirmer que vous avez compris, saisissez la déclaration suivante en entier dans le champ ci-dessous :",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage(
      "Recopier la déclaration",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est un client proxy réseau open source construit sur le cœur Clash.Meta (mihomo). Il se limite à fournir des outils locaux tels que la gestion de la configuration, le routage par règles et le transfert du trafic.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Nature du logiciel",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "Les liens d’abonnement, fichiers de configuration, jeux de règles, scripts, ressources externes et liens externes sont tous fournis par des tiers. Les développeurs ne peuvent ni ne vont vérifier ou garantir leur légalité, leur exactitude, leur sécurité ou leur disponibilité.\n\nTout vol de données, perte financière, bannissement de compte ou autre dommage causé par un contenu tiers se règle entre vous et le tiers concerné ; les développeurs n’en assument aucune responsabilité.",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "Contenus tiers",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "Toute activité commerciale menée par quiconque avec le Logiciel, y compris la distribution payante, la vente groupée ou l\'utilisation au sein d\'un service commercial, est sans lien avec les développeurs du Logiciel, qui ne l\'approuvent, ne la soutiennent ni ne la garantissent.\n\nIl vous appartient de respecter les lois du pays ou de la région où vous vous trouvez, et vous assumez les conséquences de toute utilisation illégale du Logiciel.",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage(
      "À propos de l\'utilisation",
    ),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est fourni « tel quel » et « selon disponibilité », sans garantie d’aucune sorte, expresse ou implicite, y compris, sans s’y limiter, les garanties de qualité marchande, d’adéquation à un usage particulier, d’absence de contrefaçon, de disponibilité ininterrompue, d’absence d’erreurs ou d’absence de failles de sécurité.\n\nLes développeurs ne garantissent pas que le Logiciel répondra à vos besoins ni qu’il fonctionnera sans interruption ni erreur.",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage(
      "Absence de garantie",
    ),
    "disconnectAll": MessageLookupByLibrary.simpleMessage("Disconnect all"),
    "disconnected": MessageLookupByLibrary.simpleMessage("Déconnecté"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Nouvelle version disponible",
    ),
    "dnsAnswerResults": MessageLookupByLibrary.simpleMessage("Résultats"),
    "dnsBlocked": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("Cache DNS vidé"),
    "dnsExit": MessageLookupByLibrary.simpleMessage("Sortie DNS"),
    "dnsExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Aucun résultat disponible",
    ),
    "dnsHandling": MessageLookupByLibrary.simpleMessage("Traitement"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Sans cette entrée, l’adaptateur virtuel détourne toutes les requêtes DNS vers le port 53 (any:53).",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("Détournement DNS"),
    "dnsIpv4": MessageLookupByLibrary.simpleMessage("IPv4"),
    "dnsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Mode DNS"),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées ici remplacent le DNS de tous les profils URL et fichier ; tout ce qui n’est pas ajouté garde le réglage du profil. Les profils personnalisés définissent leur DNS dans leur contenu.",
    ),
    "dnsProxyRoute": MessageLookupByLibrary.simpleMessage("Via proxy"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("Requêtes DNS"),
    "dnsResolver": MessageLookupByLibrary.simpleMessage("Serveur DNS"),
    "dnsResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "DNS et ressources",
    ),
    "dnsResponseDomainMissing": MessageLookupByLibrary.simpleMessage(
      "Domaine introuvable",
    ),
    "dnsResponseRefused": MessageLookupByLibrary.simpleMessage(
      "Requête refusée",
    ),
    "dnsResponseServerError": MessageLookupByLibrary.simpleMessage(
      "Erreur du serveur",
    ),
    "dnsResponseSuccess": MessageLookupByLibrary.simpleMessage("Nom résolu"),
    "dnsRouteDirect": MessageLookupByLibrary.simpleMessage(
      "Connexion directe nationale",
    ),
    "dnsRouteProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "dnsRouteRejected": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "dnsRouteResult": MessageLookupByLibrary.simpleMessage(
      "Résultat du routage",
    ),
    "dnsUpstream": MessageLookupByLibrary.simpleMessage("DNS amont"),
    "docked": MessageLookupByLibrary.simpleMessage("Ancrée"),
    "domain": MessageLookupByLibrary.simpleMessage("Domaine"),
    "done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "download": MessageLookupByLibrary.simpleMessage("Réception"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante de réception",
    ),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage(
      "Téléchargement de la mise à jour",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Durée"),
    "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
    "editDashboard": MessageLookupByLibrary.simpleMessage(
      "Modifier le tableau de bord",
    ),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Modifier les règles globales",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Modifier le proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Modifier le groupe de proxys",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Modifier la règle"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Modifier le SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Éditeur indisponible",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Durée"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("Repli si vide"),
    "emptyTip": m76,
    "en": MessageLookupByLibrary.simpleMessage("Anglais"),
    "enabled": MessageLookupByLibrary.simpleMessage("Activé"),
    "enterBindCode": MessageLookupByLibrary.simpleMessage(
      "Saisir le code de liaison",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" entrées"),
    "error": MessageLookupByLibrary.simpleMessage("Erreur"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Détails de l’erreur"),
    "es": MessageLookupByLibrary.simpleMessage("Espagnol"),
    "eventAlerts": MessageLookupByLibrary.simpleMessage("Alertes d’événement"),
    "exclude": MessageLookupByLibrary.simpleMessage(
      "Masquer des tâches récentes",
    ),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Ports de destination exclus",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Filtre d’exclusion"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces exclues",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Ports source exclus",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("SSID exclus"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "Lorsque vous êtes connecté à un Wi-Fi dont le SSID est exclu, l’état d’exécution de l’app change automatiquement.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur exclus"),
    "existsTip": m77,
    "exit": MessageLookupByLibrary.simpleMessage("Quitter"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage(
      "Quitter le plein écran",
    ),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Nœuds de sortie"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Statut attendu"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Date d’expiration"),
    "expiredStatus": MessageLookupByLibrary.simpleMessage("Expiré"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage(
      "Exporter le certificat",
    ),
    "exportFile": MessageLookupByLibrary.simpleMessage("Exporter le fichier"),
    "exportHar": MessageLookupByLibrary.simpleMessage("Exporter en HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Exporter les journaux"),
    "exportShort": MessageLookupByLibrary.simpleMessage("Exporter"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "Exportation réussie",
    ),
    "exportSupportReport": MessageLookupByLibrary.simpleMessage(
      "Exporter le rapport pour le support",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Extension"),
    "extendMode": MessageLookupByLibrary.simpleMessage("Mode d’extension"),
    "extendOverridesScripts": MessageLookupByLibrary.simpleMessage(
      "Remplacements et scripts d’extension",
    ),
    "extendScript": MessageLookupByLibrary.simpleMessage("Script d’extension"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Contrôleur externe",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôleur externe permet de piloter le cœur via le port 9090.",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "Secret du contrôleur externe",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Lien externe"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Très grande"),
    "fade": MessageLookupByLibrary.simpleMessage("Fondu"),
    "failedCount": m78,
    "failedItem": m79,
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Filtre Fake-IP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Ces domaines reçoivent leur vraie IP au lieu d’une Fake-IP. En mode whitelist, eux seuls reçoivent une Fake-IP.",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Mode du filtre Fake-IP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Plage Fake-IP"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Plage Fake-IP (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("TTL Fake-IP"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Utilisés à la place de Nameserver quand le filtre de repli juge sa réponse polluée.",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Filtre de repli"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Ces domaines sont résolus directement par Fallback.",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines de ces catégories GeoSite sont résolus directement par Fallback.",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Si Nameserver renvoie une IP de ces plages, la réponse de Fallback est utilisée.",
    ),
    "feedbackContent": MessageLookupByLibrary.simpleMessage("Détails"),
    "feedbackContentHint": MessageLookupByLibrary.simpleMessage(
      "Décrivez le problème ou la fonctionnalité souhaitée",
    ),
    "feedbackIdea": MessageLookupByLibrary.simpleMessage(
      "Suggestion de fonctionnalité",
    ),
    "feedbackIssue": MessageLookupByLibrary.simpleMessage("Problème"),
    "feedbackSubmit": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "feedbackSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'envoi. Réessayez plus tard.",
    ),
    "feedbackSuccess": MessageLookupByLibrary.simpleMessage(
      "Bien reçu. Nous vous répondrons rapidement.",
    ),
    "feedbackSuccessDesc": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply.",
    ),
    "feedbackSuccessDescWithLog": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply. Logs were uploaded too.",
    ),
    "feedbackTextInvalid": MessageLookupByLibrary.simpleMessage(
      "Le texte est invalide ou trop long. Modifiez-le et réessayez.",
    ),
    "feedbackTextRequired": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre message.",
    ),
    "feedbackTitle": MessageLookupByLibrary.simpleMessage(
      "Avis et suggestions",
    ),
    "feedbackTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Trop d\'envois. Réessayez plus tard.",
    ),
    "feedbackTooFrequentMinutes": m80,
    "feedbackType": MessageLookupByLibrary.simpleMessage("Type"),
    "feedbackUnavailable": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'envoyer pour le moment. Réessayez plus tard.",
    ),
    "feedbackUploadLogs": MessageLookupByLibrary.simpleMessage(
      "Joindre les journaux",
    ),
    "feedbackUploadLogsDesc": MessageLookupByLibrary.simpleMessage(
      "Les journaux nous aident à trouver la cause",
    ),
    "feedbackViewReply": MessageLookupByLibrary.simpleMessage(
      "Voir la réponse",
    ),
    "file": MessageLookupByLibrary.simpleMessage("Fichier"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Le fichier a été modifié. Enregistrer les modifications ?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filtrer"),
    "filters": MessageLookupByLibrary.simpleMessage("Filtres"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Recherche de processus",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Flottante"),
    "followProfile": MessageLookupByLibrary.simpleMessage("Suivre le profil"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Suivre le système"),
    "followSystemAccent": MessageLookupByLibrary.simpleMessage(
      "Suivre la couleur d’accentuation du système",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Police"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Taille"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Forcer le mappage DNS",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Forcer le mappage DNS analyse aussi les connexions dont le domaine provient d’un mappage DNS.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Domaines forcés"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines forcés sont aussi analysés ; les autres connexions qui ont déjà un domaine sont laissées telles quelles.",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le redémarrage du cœur ?",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("Français"),
    "general": MessageLookupByLibrary.simpleMessage("Général"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées ici remplacent le réglage correspondant de tous les profils ; tout ce qui n’est pas ajouté garde le réglage du profil, ou la valeur par défaut du cœur si le profil n’en a pas.",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage(
      "Générer le certificat",
    ),
    "geoDataTitle": MessageLookupByLibrary.simpleMessage("Données Geo"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m81,
    "geoUpdated": m82,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Mode Geo à faible mémoire",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Aller"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration des règles ajoutées",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration du script",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Grille"),
    "groupBy": MessageLookupByLibrary.simpleMessage("Grouper par"),
    "groupCount": m83,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("groupes"),
    "groupTimeoutCount": m84,
    "groupTypeAutomatic": MessageLookupByLibrary.simpleMessage(
      "Sélection automatique",
    ),
    "groupTypeFallback": MessageLookupByLibrary.simpleMessage("Basculement"),
    "groupTypeLoadBalance": MessageLookupByLibrary.simpleMessage(
      "Répartition de charge",
    ),
    "groupTypeManual": MessageLookupByLibrary.simpleMessage(
      "Sélection manuelle",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Mettre les modifications en cache ?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hachage par utilisateur entrant",
    ),
    "headerRewrite": MessageLookupByLibrary.simpleMessage(
      "Réécriture d’en-têtes",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Contrôle d’état"),
    "healthTelemetryBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Helps us improve stability; no browsing content is included",
    ),
    "healthTelemetryDescription": MessageLookupByLibrary.simpleMessage(
      "Aidez Tianji Cloud à repérer les lignes instables. Seuls le taux de réussite et la latence sont envoyés, sans historique de navigation ni IP.",
    ),
    "healthTelemetryTitle": MessageLookupByLibrary.simpleMessage(
      "Statistiques d\'usage anonymes",
    ),
    "heapInUse": MessageLookupByLibrary.simpleMessage("Tas utilisé"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Service Helper indisponible ; l’adaptateur virtuel ne peut pas être activé. Réinstallez 天机云 pour le rétablir.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Masquer de la liste"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Masquer l’IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage(
      "Masquer le mot de passe",
    ),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Masquer les proxys expirés",
    ),
    "homeAiAvailability": MessageLookupByLibrary.simpleMessage(
      "Disponibilité de l’IA",
    ),
    "homeCardsFixedSection": MessageLookupByLibrary.simpleMessage(
      "Fixées en haut",
    ),
    "homeCardsShownSection": MessageLookupByLibrary.simpleMessage(
      "Affichées à l’accueil (glisser pour réordonner)",
    ),
    "homeCardsTitle": MessageLookupByLibrary.simpleMessage("Cartes d’accueil"),
    "homeClickToDisconnect": MessageLookupByLibrary.simpleMessage(
      "Tap to disconnect",
    ),
    "homeConnectAriaBusy": MessageLookupByLibrary.simpleMessage("Connexion"),
    "homeConnectAriaOff": MessageLookupByLibrary.simpleMessage(
      "Non connecté. Appuyez pour connecter",
    ),
    "homeConnectAriaOn": MessageLookupByLibrary.simpleMessage(
      "Connecté. Appuyez pour déconnecter",
    ),
    "homeConnectHintBusy": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "homeConnectHintOn": MessageLookupByLibrary.simpleMessage(
      "Protégé · Appuyez pour déconnecter",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "homeEditCards": MessageLookupByLibrary.simpleMessage("Edit cards"),
    "homeEditHomeCards": MessageLookupByLibrary.simpleMessage(
      "Edit home cards",
    ),
    "homeExitIp": MessageLookupByLibrary.simpleMessage("Exit IP"),
    "homeExitIpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Temporairement indisponible",
    ),
    "homeExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Forfait expiré. Renouvelez pour vous reconnecter.",
    ),
    "homeExpiredStatus": MessageLookupByLibrary.simpleMessage(
      "Non connecté · Forfait expiré",
    ),
    "homeLast60Seconds": MessageLookupByLibrary.simpleMessage(
      "Last 60 seconds",
    ),
    "homeOutboundDirectHint": MessageLookupByLibrary.simpleMessage(
      "Proxy nothing",
    ),
    "homeOutboundGlobalHint": MessageLookupByLibrary.simpleMessage(
      "Proxy everything",
    ),
    "homeOutboundRuleHint": MessageLookupByLibrary.simpleMessage(
      "Domestic direct, foreign proxied",
    ),
    "homeRealtimeTraffic": MessageLookupByLibrary.simpleMessage("Live traffic"),
    "homeRenewNow": MessageLookupByLibrary.simpleMessage("Renouveler"),
    "homeSessionDuration": MessageLookupByLibrary.simpleMessage("This session"),
    "homeSoonNotice": m85,
    "homeSubscriptionTraffic": MessageLookupByLibrary.simpleMessage(
      "Subscription & traffic",
    ),
    "homeSwitchLine": MessageLookupByLibrary.simpleMessage("Switch line"),
    "homeTakeoverChange": MessageLookupByLibrary.simpleMessage("Modifier"),
    "homeTakeoverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Les apps qui suivent le proxy système, comme les navigateurs, passent par 天机云",
    ),
    "homeTakeoverTunDesc": MessageLookupByLibrary.simpleMessage(
      "Toutes les apps passent par 天机云",
    ),
    "homeTakeoverUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Non autorisé",
    ),
    "homeThisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "homeTunHint": MessageLookupByLibrary.simpleMessage(
      "Adaptateur virtuel : toutes les apps passent par 天机云, y compris les jeux et outils en ligne de commande qui ignorent le proxy système. Sans autorisation, retour au proxy système, rétabli une fois autorisé.",
    ),
    "homeTunStartFailedNotice": MessageLookupByLibrary.simpleMessage(
      "Échec du démarrage, proxy système utilisé",
    ),
    "homeTunUnauthorizedNotice": MessageLookupByLibrary.simpleMessage(
      "Adaptateur non autorisé, proxy système",
    ),
    "homeVerified": MessageLookupByLibrary.simpleMessage("Verified"),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Intervalle de saut"),
    "host": MessageLookupByLibrary.simpleMessage("Hôte"),
    "hostname": MessageLookupByLibrary.simpleMessage("Nom d’hôte"),
    "hotkeyConflictWith": m86,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Les raccourcis globaux fonctionnent même lorsque la fenêtre est masquée. Appuyez sur une action pour enregistrer sa combinaison de touches.",
    ),
    "hotkeyFootnote": MessageLookupByLibrary.simpleMessage(
      "Touchez une ligne puis appuyez sur la nouvelle combinaison ; Échap pour effacer.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion des raccourcis",
    ),
    "hotkeyNeedsModifier": m87,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Non défini"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Non enregistré, il est peut-être pris par une autre app",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("heures"),
    "hoursAgo": m88,
    "hoursAgoShort": m89,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "Non enregistré faute de mémoire.",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "Lu comme Protobuf sans schéma : numéros de champ uniquement, types supposés.",
    ),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "Seul le début de ce corps a été enregistré.",
    ),
    "httpBodyUndecoded": m90,
    "httpCapture": MessageLookupByLibrary.simpleMessage("Capture HTTP"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "Enregistre les requêtes vers les hôtes listés dans Nom d’hôte, à consulter dans les détails de la connexion. Les enregistrements restent uniquement en mémoire.",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage(
      "Nombre maximal d’enregistrements",
    ),
    "httpCaptureLimitDesc": m91,
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "Aucun hôte n’est listé, rien n’est donc enregistré. Ajoutez des hôtes dans Nom d’hôte sur la page MITM, ou depuis les détails d’une connexion.",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage(
      "La capture est désactivée",
    ),
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "Une requête peut contenir des cookies, des jetons, des mots de passe et le contenu de formulaires. Vérifiez ce que vous partagez, et avec qui.",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Contient des données privées",
    ),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "L\'enregistrement de cette requête a été effacé",
    ),
    "httpRequests": MessageLookupByLibrary.simpleMessage("Requêtes HTTP"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "Les requêtes envoyées avant l\'activation de la capture, ou déjà effacées, ne sont pas listées.",
    ),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage(
      "Déchiffrement HTTPS",
    ),
    "hue": MessageLookupByLibrary.simpleMessage("Teinte"),
    "icon": MessageLookupByLibrary.simpleMessage("Icône"),
    "iconRecords": MessageLookupByLibrary.simpleMessage(
      "Historique des icônes",
    ),
    "iconSets": MessageLookupByLibrary.simpleMessage("Jeux d’icônes"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Aucun jeu d’icônes pour le moment. Ajoutez-en dans Ressources des profils personnalisés → Jeux d’icônes",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Style des icônes"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Pleines"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Masquées"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Simples"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL de l’icône"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignorer l’optimisation de la batterie",
    ),
    "immediateUpdate": MessageLookupByLibrary.simpleMessage("Mettre à jour"),
    "import": MessageLookupByLibrary.simpleMessage("Importer"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "Ce fichier n’est pas une configuration importable",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "L’importation remplace les groupes de proxys, les règles et les réglages actuels de ce profil",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un fichier",
    ),
    "importFromLink": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un lien",
    ),
    "importSubscription": MessageLookupByLibrary.simpleMessage(
      "Lier un appareil",
    ),
    "importUrl": MessageLookupByLibrary.simpleMessage(
      "Importer depuis une URL",
    ),
    "inProgress": MessageLookupByLibrary.simpleMessage("En cours"),
    "inUse": MessageLookupByLibrary.simpleMessage("En cours"),
    "inbound": MessageLookupByLibrary.simpleMessage("Entrant"),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces incluses",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Seul le trafic arrivant sur les interfaces incluses passe par l’adaptateur virtuel, et les interfaces exclues ne s’appliquent plus.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur inclus"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("N’expire jamais"),
    "init": MessageLookupByLibrary.simpleMessage("Initialisation"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Échec du démarrage"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "天机云 a rencontré une erreur au démarrage et ne peut pas continuer. Copiez les détails pour signaler le problème. Si cela se reproduit, effacer les données permet généralement de relancer l’app.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Initiateur"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("De"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom du groupe de proxys",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez le contenu de la règle",
    ),
    "installCertificate": MessageLookupByLibrary.simpleMessage(
      "Installer dans le système",
    ),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificat installé",
    ),
    "installedAppsPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "L’autorisation de la liste des apps a été refusée ; les apps installées ne peuvent donc pas être listées. Veuillez l’accorder manuellement dans les réglages du système.",
    ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Ce système masque la liste des apps installées tant que l’autorisation n’est pas accordée. Accordez-la pour configurer le proxy par app.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de la liste des apps requise",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage(
      "Polices installées",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection intelligente",
    ),
    "intercept": MessageLookupByLibrary.simpleMessage("Bloquer"),
    "interfaceAndKernelCombined": MessageLookupByLibrary.simpleMessage(
      "Avec l’interface",
    ),
    "interfaceMemory": MessageLookupByLibrary.simpleMessage(
      "Mémoire de l’interface",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Nom de l’interface"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Interface sortante",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Aucune"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage(
      "Personnalisée",
    ),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Suivre la configuration",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Intervalle"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP du réseau local"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Fichier de sauvegarde non valide",
    ),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une plage d’IP au format CIDR, par exemple 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "Une marque DSCP ne peut pas dépasser 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un domaine ou une adresse IP",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Jeu d’icônes non valide",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Ce n’est ni un lien d’abonnement ni un lien de partage de proxy",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse et un port, par exemple 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Seuls tcp ou udp sont pris en charge",
    ),
    "invalidOfCount": m92,
    "invalidPolicy": m93,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un port ou une plage, par exemple 443 ou 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "Ce QR ne contient aucun code de liaison",
    ),
    "invalidProxy": m94,
    "invalidProxyProvider": m95,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez des nombres ou des plages tels que 80 ou 8000-9000, séparés par /",
    ),
    "invalidRuleSet": m96,
    "invalidSubRule": m97,
    "ipAddress": MessageLookupByLibrary.simpleMessage("Adresse IP"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Antécédents d’abus"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Indicateurs"),
    "ipNodesSwitchedNotice": MessageLookupByLibrary.simpleMessage(
      "La ligne standard est inaccessible sur ce réseau, l’application est passée à la ligne IP.",
    ),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organisation"),
    "ipPureBroadcast": MessageLookupByLibrary.simpleMessage("IP diffusée"),
    "ipPureCheck": MessageLookupByLibrary.simpleMessage("Vérification IPPure"),
    "ipPureFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de joindre IPPure via ce nœud",
    ),
    "ipPureFraudScore": MessageLookupByLibrary.simpleMessage("Score de risque"),
    "ipPureNative": MessageLookupByLibrary.simpleMessage("IP native"),
    "ipPureOpenWeb": MessageLookupByLibrary.simpleMessage("Ouvrir IPPure"),
    "ipPureRiskHigh": MessageLookupByLibrary.simpleMessage("Risque élevé"),
    "ipPureRiskLow": MessageLookupByLibrary.simpleMessage("Risque faible"),
    "ipPureRiskMedium": MessageLookupByLibrary.simpleMessage("Risque moyen"),
    "ipPureTitle": MessageLookupByLibrary.simpleMessage("Pureté IPPure"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de déterminer le type de l’IP",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Bonne"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Niveau"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normale"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage(
      "Vérifier à nouveau",
    ),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("À risque"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("Qualité"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("Réponse de"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Sources"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "IP sortante différente",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Aucun type"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Limite de débit atteinte",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Entreprise"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Centre de données"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Réseau mobile"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Résidentielle"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("Type inconnu"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("Version d’IP"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Le trafic IPv6 n’est reçu que si IPv6 est activé.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration IPv6 (ms)",
    ),
    "itemsCount": m98,
    "ja": MessageLookupByLibrary.simpleMessage("Japonais"),
    "justNow": MessageLookupByLibrary.simpleMessage("À l’instant"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "Inactivité keep-alive TCP",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Intervalle keep-alive TCP",
    ),
    "kernelGroupConnection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "kernelGroupResolve": MessageLookupByLibrary.simpleMessage("Résolution"),
    "kernelIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Si le noyau traite le trafic IPv6",
    ),
    "kernelMemory": MessageLookupByLibrary.simpleMessage("Mémoire du cœur"),
    "kernelOptions": MessageLookupByLibrary.simpleMessage("Options du noyau"),
    "key": MessageLookupByLibrary.simpleMessage("Clé"),
    "ko": MessageLookupByLibrary.simpleMessage("Coréen"),
    "label": MessageLookupByLibrary.simpleMessage("Libellé"),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "large": MessageLookupByLibrary.simpleMessage("Grande"),
    "lastBackupTime": MessageLookupByLibrary.simpleMessage(
      "Dernière sauvegarde",
    ),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Dernière mise à jour"),
    "later": MessageLookupByLibrary.simpleMessage("Plus tard"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Démarrage inachevé",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "L’app s’est arrêtée de façon inattendue lors de son dernier démarrage. La configuration automatique a été ignorée pour ce lancement ; vous pouvez la démarrer manuellement pour réessayer.",
    ),
    "launcherIconBlueWhite": MessageLookupByLibrary.simpleMessage(
      "Blanc sur bleu",
    ),
    "launcherIconChangeFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de changer l’icône. Réessayez.",
    ),
    "launcherIconDefault": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "launcherIconLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire l’icône actuelle. Vous pouvez tout de même en choisir une ci-dessous.",
    ),
    "launcherIconMinimalWhite": MessageLookupByLibrary.simpleMessage(
      "Blanc minimal",
    ),
    "launcherIconRefreshNote": MessageLookupByLibrary.simpleMessage(
      "L’écran d’accueil peut mettre un moment à s’actualiser après le changement",
    ),
    "launcherIconTitle": MessageLookupByLibrary.simpleMessage(
      "Icône de l’application",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Disposition"),
    "light": MessageLookupByLibrary.simpleMessage("Clair"),
    "line": MessageLookupByLibrary.simpleMessage("Line"),
    "lineIssueTip": m99,
    "lineRate": MessageLookupByLibrary.simpleMessage("Taux"),
    "lineUnavailableAction": MessageLookupByLibrary.simpleMessage(
      "Changer de ligne",
    ),
    "lineUnavailableNotice": m100,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Retour à la ligne"),
    "link": MessageLookupByLibrary.simpleMessage("Lien"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("Liquid Glass"),
    "list": MessageLookupByLibrary.simpleMessage("Liste"),
    "listen": MessageLookupByLibrary.simpleMessage("Écoute"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Marque de routage d’écoute",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "La marque de routage d’écoute ne fonctionne que sous Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localFile": MessageLookupByLibrary.simpleMessage("Fichier local"),
    "localImage": MessageLookupByLibrary.simpleMessage("Image locale"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Autorisation du réseau local refusée : la pile gvisor est utilisée, le LAN est inaccessible.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Proxys locaux"),
    "localProxyPort": MessageLookupByLibrary.simpleMessage("Port proxy local"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "L’autorisation de localisation a été refusée ; le nom du Wi-Fi actuel ne peut donc pas être lu. Veuillez l’activer manuellement dans les réglages du système.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Le système exige l’autorisation de localisation pour lire le nom du Wi-Fi. Sur Android, choisissez « Toujours autoriser », sinon le nom du Wi-Fi ne peut pas être lu lorsque l’app est en arrière-plan.",
    ),
    "locationPermissionGuide": m101,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation requise",
    ),
    "log": MessageLookupByLibrary.simpleMessage("Journal"),
    "logFilterError": MessageLookupByLibrary.simpleMessage("Erreur"),
    "logFilterInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "logFilterWarning": MessageLookupByLibrary.simpleMessage("Avertissement"),
    "logLevel": MessageLookupByLibrary.simpleMessage(
      "Niveau de journalisation",
    ),
    "logLevelDebug": MessageLookupByLibrary.simpleMessage("Débogage"),
    "logLevelSilent": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "logRecordLevel": MessageLookupByLibrary.simpleMessage(
      "Niveau d’enregistrement",
    ),
    "logRecordsDescription": MessageLookupByLibrary.simpleMessage(
      "Send the code to support and they can find the matching logs. Tap a row to copy it.",
    ),
    "logRecordsEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun journal envoyé pour le moment",
    ),
    "logRecordsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Temporairement indisponible",
    ),
    "logRedactionNotice": MessageLookupByLibrary.simpleMessage(
      "Les rapports exportés masquent les jetons d’abonnement, mots de passe, UUID, clés privées et en-têtes Authorization ou Cookie.",
    ),
    "logRequestAgree": MessageLookupByLibrary.simpleMessage(
      "Accepter et envoyer",
    ),
    "logRequestDecline": MessageLookupByLibrary.simpleMessage("Pas maintenant"),
    "logRequestReason": m102,
    "logRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Le support demande vos journaux",
    ),
    "logSaveLocal": MessageLookupByLibrary.simpleMessage(
      "Enregistrer les journaux sur cet appareil",
    ),
    "logSettings": MessageLookupByLibrary.simpleMessage("Réglages du journal"),
    "logUploadAction": MessageLookupByLibrary.simpleMessage(
      "Envoyer les journaux au support",
    ),
    "logUploadCodeGuidance": MessageLookupByLibrary.simpleMessage(
      "Envoyez le code du journal au support. Vous le retrouverez aussi dans « Réglages → Historique des envois de journaux » ou dans le panneau web sous « Mes appareils ».",
    ),
    "logUploadCodeHint": MessageLookupByLibrary.simpleMessage(
      "Envoyez ce numéro au support",
    ),
    "logUploadContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contacter le support",
    ),
    "logUploadCopied": MessageLookupByLibrary.simpleMessage("Copié"),
    "logUploadCopyCode": MessageLookupByLibrary.simpleMessage("Copier"),
    "logUploadDoneNote": MessageLookupByLibrary.simpleMessage(
      "Send this code to support. The upload removed URLs and IPs.",
    ),
    "logUploadExportFallback": MessageLookupByLibrary.simpleMessage(
      "Exporter vers un fichier",
    ),
    "logUploadFailed": m103,
    "logUploadFeedbackSubmit": MessageLookupByLibrary.simpleMessage(
      "Envoyer les journaux et contacter le support",
    ),
    "logUploadNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez d\'abord un abonnement Tianji Cloud.",
    ),
    "logUploadNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Décrivez le problème (facultatif, 500 caractères max)",
    ),
    "logUploadPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Les URL et adresses IP sont supprimées avant l\'envoi.",
    ),
    "logUploadRecords": MessageLookupByLibrary.simpleMessage(
      "Historique des envois de journaux",
    ),
    "logUploadSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Envoyer les journaux au support",
    ),
    "logUploadSubmit": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "logUploadSuccess": MessageLookupByLibrary.simpleMessage(
      "Journaux envoyés",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("Logcat"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Désactiver Logcat masque l’entrée Journaux.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Journaux"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Journaux et diagnostic",
    ),
    "logsRunning": MessageLookupByLibrary.simpleMessage("Journaux d’exécution"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Test des journaux"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "Exemption de bouclage UWP",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Aérée"),
    "macosBusinessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "S’exécute en arrière-plan après la connexion",
    ),
    "macosBusinessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "L’icône de la barre des menus affiche toujours l’état de connexion",
    ),
    "macosBusinessMinimizeToMenuBar": MessageLookupByLibrary.simpleMessage(
      "Réduire dans la barre des menus",
    ),
    "mainlandDirect": MessageLookupByLibrary.simpleMessage("Direct continent"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("Mappage local"),
    "matchCase": MessageLookupByLibrary.simpleMessage("Respecter la casse"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage(
      "Faire correspondre l’IP source",
    ),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRule": MessageLookupByLibrary.simpleMessage("Règle correspondante"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("Règles appliquées"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Échecs maximum"),
    "maxLengthTip": m104,
    "maximize": MessageLookupByLibrary.simpleMessage("Agrandir"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Mémoire résidente",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App et partagée"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Tas inactif"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Tas utilisé"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Le cœur n’est pas en cours d’exécution",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Surcharge du runtime",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage(
      "Piles de goroutines",
    ),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimation d’après la mémoire résidente du processus ; elle peut différer de ce qu’indique le système.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "Le cœur s’exécute dans le processus de l’app. Sa part est estimée à partir des statistiques du runtime, et le reste compte comme mémoire de l’app et partagée.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Infos mémoire"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Mémoire utilisée par l’app et le cœur",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Mémoire libérée"),
    "memoryReleasedSize": m105,
    "menuConnect": MessageLookupByLibrary.simpleMessage("Se connecter"),
    "menuContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contacter le support",
    ),
    "menuDisconnect": MessageLookupByLibrary.simpleMessage("Se déconnecter"),
    "menuHelp": MessageLookupByLibrary.simpleMessage("Aide"),
    "menuRecheckExit": MessageLookupByLibrary.simpleMessage(
      "Revérifier la sortie",
    ),
    "menuWindow": MessageLookupByLibrary.simpleMessage("Fenêtre"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Test de message"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Ceci est un message.",
    ),
    "messages": MessageLookupByLibrary.simpleMessage("Messages"),
    "messagesAllRead": MessageLookupByLibrary.simpleMessage(
      "Tout marquer comme lu",
    ),
    "messagesEmpty": MessageLookupByLibrary.simpleMessage("Aucun message"),
    "messagesNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications",
    ),
    "method": MessageLookupByLibrary.simpleMessage("Méthode"),
    "mihomoCompatibleUserAgent": MessageLookupByLibrary.simpleMessage(
      "Compatible avec Mihomo",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("Réduire"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Réduire à la fermeture",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "minutesAgo": m106,
    "minutesAgoShort": m107,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage(
      "Ajouter un fichier local",
    ),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle de mappage local",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle de rejet",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("Pièces jointes"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "Les lignes désignent les pièces jointes par leur nom de fichier, comme script-path=a.js.",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "Seules les applications qui font confiance aux certificats utilisateur, surtout les navigateurs, sont déchiffrées.",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "Exportez-le et faites-lui confiance sur les appareils à déchiffrer.",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Les navigateurs Flatpak nécessitent d’importer le certificat exporté à la main.",
    ),
    "mitmCertificateSavedTip": m108,
    "mitmCertutilMissing": m109,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "Le client a refusé le certificat. Installez l’AC, ou excluez cet hôte si l’application épingle son certificat.",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage(
      "Déchiffrer cet hôte",
    ),
    "mitmDecryptHostTip": m110,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "天机云 pourra lire tout ce qui est envoyé aux hôtes déchiffrés, cookies et mots de passe compris. N’activez cette option que pour les hôtes à réécrire.",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage(
      "Exclure du déchiffrement",
    ),
    "mitmExcludeHostTip": m111,
    "mitmFileTooLarge": m112,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "Un - en tête exclut un hôte, et la première correspondance l’emporte.",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage("Lignes ignorées"),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "Root a été détecté : le certificat sera ajouté aux certificats de confiance du système sous forme de module Magisk, KernelSU ou APatch « TianjiCloud MITM CA ». Toutes les applications de l’appareil lui feront alors confiance, et quiconque détient sa clé privée pourra déchiffrer le trafic HTTPS de l’appareil. Pour annuler, régénérez le certificat ou supprimez le module dans le gestionnaire root, puis redémarrez. Si root est refusé, il sera installé comme certificat utilisateur.",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "Root n’a pas été détecté : le certificat ne peut être installé que comme certificat utilisateur. Seules les applications qui font confiance aux certificats utilisateur, surtout les navigateurs, sont déchiffrées ; les autres échouent sur les hôtes listés, ne listez donc pas leurs hôtes. À partir d’Android 11, vous terminez l’installation vous-même dans les paramètres système.",
    ),
    "mitmMissingStores": m113,
    "mitmModule": MessageLookupByLibrary.simpleMessage("Module"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Ce n’est ni un module Surge, ni un plugin Loon, ni un extrait Quantumult X, ni une surcharge Stash",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Les règles de routage passent avant celles du profil.",
    ),
    "mitmModuleScriptsChanged": m114,
    "mitmModuleSystemTip": m115,
    "mitmModules": MessageLookupByLibrary.simpleMessage("Modules"),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("Nouveau module"),
    "mitmOldCertificateLeftTip": m116,
    "mitmOldSystemCertificateLeftTip": m117,
    "mitmRemoveOldCertificateTip": m118,
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "Le certificat prendra effet après le redémarrage de l’appareil.",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "Aucun Magisk, KernelSU ou APatch n’a été trouvé pour conserver le certificat. Installez-le de nouveau après le redémarrage de l’appareil.",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Règles de routage",
    ),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "Ce module est une surcharge Stash : la règle a été copiée pour que vous l’ajoutiez à la main.",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage(
      "Exécuter maintenant",
    ),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "Le script s\'est terminé sans sortie",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "Ses scripts lisent et modifient le trafic des hôtes qu\'ils ciblent, cookies et jetons compris, et peuvent envoyer leurs propres requêtes. Ne l\'activez que si vous faites confiance à sa source.",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Exécuter les scripts de ce module ?",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "Les réécritures conditionnelles ne sont pas prises en charge",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage(
      "Désactivé par un argument",
    ),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage(
      "Cet événement n\'est pas pris en charge",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage(
      "Les réécritures jq ne sont pas prises en charge",
    ),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "Les réécritures de corps JSON ne sont pas prises en charge",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Son fichier n’a pas encore été téléchargé",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "Seules les politiques DIRECT et REJECT sont prises en charge",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "La réécriture de tous les en-têtes comme un seul texte n’est pas prise en charge",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "Le fichier que nomme cette ligne n’est pas joint ; utilisez une URL ou joignez-le",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage(
      "Ce type de règle n’est pas pris en charge",
    ),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "Ce type de script n\'est pas pris en charge",
    ),
    "mitmSkipSection": m119,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage(
      "Ce réglage n’est pas pris en charge",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage(
      "Cette ligne est illisible",
    ),
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’ajouter le certificat aux racines de confiance du système",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("Vérification…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Non installé",
    ),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("Approuvé"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage(
      "Pas entièrement approuvé",
    ),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Port mixte"),
    "mobilePlanValidity": MessageLookupByLibrary.simpleMessage(
      "Validité du forfait",
    ),
    "mobileRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Trafic restant",
    ),
    "mobileTrafficNotProxiedDesc": MessageLookupByLibrary.simpleMessage(
      "Activez le proxy pour router le trafic mobile",
    ),
    "mobileTrafficNotProxiedTitle": MessageLookupByLibrary.simpleMessage(
      "Le trafic mobile ne passe pas par Tianji Cloud",
    ),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Icône monochrome"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m120,
    "monthsAgoShort": m121,
    "more": MessageLookupByLibrary.simpleMessage("Plus"),
    "myThemeName": MessageLookupByLibrary.simpleMessage("Mon apparence"),
    "myThemes": MessageLookupByLibrary.simpleMessage("Mes thèmes"),
    "name": MessageLookupByLibrary.simpleMessage("Nom"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs DNS utilisés par défaut, par ex. 223.5.5.5, tls://1.1.1.1 ou https://dns.google/dns-query.",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines correspondants utilisent le serveur DNS indiqué ici plutôt que Nameserver et Fallback.",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage(
      "Barre inférieure",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Réseau"),
    "networkAccessDeniedError": m122,
    "networkBadResponseError": m123,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "La requête a été annulée",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Impossible de se connecter au serveur. Vérifiez votre connexion réseau ou vos réglages de proxy",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Impossible de résoudre l’adresse du serveur. Vérifiez que l’URL est correcte et que le DNS fonctionne",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Nom du réseau"),
    "networkNotFoundError": m124,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Trop de requêtes (HTTP 429). Patientez un instant puis réessayez",
    ),
    "networkRequestFailed": m125,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Secret du réseau"),
    "networkServerError": m126,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Débit réseau"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage(
      "Prise en charge du trafic",
    ),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "La requête a expiré. Vérifiez votre réseau ou votre proxy, puis réessayez",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Échec de la connexion sécurisée. Le certificat du serveur est peut-être invalide, ou la connexion est interceptée",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Type de réseau"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Résultat suivant"),
    "no": MessageLookupByLibrary.simpleMessage("Non"),
    "noData": MessageLookupByLibrary.simpleMessage("Aucune donnée"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Aucune information"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage(
      "Ne plus me le rappeler",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Aucun réseau"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Apps sans réseau"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Ne pas résoudre l’IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Ne pas résoudre le nom d’hôte",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "nodes": MessageLookupByLibrary.simpleMessage("Nœuds"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "Cette ressource externe n’est pas un fichier texte",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Aucun"),
    "notRunning": MessageLookupByLibrary.simpleMessage("À l’arrêt"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys actuel n’est pas sélectionnable",
    ),
    "noticeAcknowledge": MessageLookupByLibrary.simpleMessage("Compris"),
    "noticeDateTime": m127,
    "noticeLevelCritical": MessageLookupByLibrary.simpleMessage("Urgent"),
    "noticeLevelInfo": MessageLookupByLibrary.simpleMessage("Information"),
    "noticeLevelWarning": MessageLookupByLibrary.simpleMessage("Avertissement"),
    "noticeMeta": m128,
    "noticePublishedAt": m129,
    "noticeValidBetween": m130,
    "noticeValidFrom": m131,
    "noticeValidUntil": m132,
    "noticeView": MessageLookupByLibrary.simpleMessage("Voir"),
    "noticeViewDetails": MessageLookupByLibrary.simpleMessage(
      "Voir les détails",
    ),
    "notices": MessageLookupByLibrary.simpleMessage("Avis"),
    "noticesActive": MessageLookupByLibrary.simpleMessage("En cours"),
    "noticesAllCount": m133,
    "noticesEmpty": MessageLookupByLibrary.simpleMessage("Aucun avis"),
    "noticesEnded": MessageLookupByLibrary.simpleMessage("Terminés"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de synchronisation (minutes)",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Ajoutez un profil pour commencer",
    ),
    "nullTip": m134,
    "numberRangeTip": m135,
    "numberTip": m136,
    "obfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Hôte d’obfuscation"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Mode d’obfuscation"),
    "obfsParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre d’obfuscation",
    ),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe d’obfuscation",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("À la demande"),
    "onDemandAddWifi": MessageLookupByLibrary.simpleMessage("Ajouter un Wi-Fi"),
    "onDemandAllowed": MessageLookupByLibrary.simpleMessage("Autorisé"),
    "onDemandExcludeGroup": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi sans proxy",
    ),
    "onDemandGoAuthorize": MessageLookupByLibrary.simpleMessage("Autoriser"),
    "onDemandLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Nécessaire pour lire le nom du Wi-Fi",
    ),
    "onDemandPermissions": MessageLookupByLibrary.simpleMessage(
      "Autorisations",
    ),
    "onDemandToggleDesc": MessageLookupByLibrary.simpleMessage(
      "Se coupe sur les Wi-Fi ci-dessous et reprend en les quittant",
    ),
    "onboardingCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "Vérification de l’accès internet…",
    ),
    "onboardingClipboardEmpty": MessageLookupByLibrary.simpleMessage(
      "Le presse-papiers est vide",
    ),
    "onboardingConfirmNote": MessageLookupByLibrary.simpleMessage(
      "Vérifiez le lien d’abonnement complet ci-dessus avant de l’importer.",
    ),
    "onboardingConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Obtenir les lignes",
    ),
    "onboardingConnect": MessageLookupByLibrary.simpleMessage("Se connecter"),
    "onboardingConnectFailed": MessageLookupByLibrary.simpleMessage(
      "La connexion a échoué. Réessayez plus tard.",
    ),
    "onboardingConnected": MessageLookupByLibrary.simpleMessage("Connecté"),
    "onboardingConnectedNoInternet": MessageLookupByLibrary.simpleMessage(
      "Connecté, mais sans accès à internet",
    ),
    "onboardingConnecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "onboardingConnectingDescription": MessageLookupByLibrary.simpleMessage(
      "Une fois connecté, l’application fera une vraie requête internet pour le confirmer.",
    ),
    "onboardingContinue": MessageLookupByLibrary.simpleMessage("Continuer"),
    "onboardingDescription": MessageLookupByLibrary.simpleMessage(
      "Dans le panneau utilisateur, ouvrez « 我的设备 » puis « 添加设备 » pour obtenir un QR code et un code de liaison.",
    ),
    "onboardingExit": MessageLookupByLibrary.simpleMessage("Sortie"),
    "onboardingExpireDate": MessageLookupByLibrary.simpleMessage("Expire le"),
    "onboardingFailureEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Le forfait a peut-être expiré, ou le trafic de ce mois est épuisé. Renouvelez ou réinitialisez le trafic, puis appuyez sur « Réessayer ».",
    ),
    "onboardingFailureEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Aucun nœud utilisable dans cet abonnement",
    ),
    "onboardingFailureExpiredDescription": MessageLookupByLibrary.simpleMessage(
      "L’abonnement a peut-être été réinitialisé dans le panneau. Copiez à nouveau l’adresse d’abonnement depuis votre panneau utilisateur, puis collez-la ici.",
    ),
    "onboardingFailureExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Le lien d’abonnement a expiré",
    ),
    "onboardingFailureNotSubscriptionDescription":
        MessageLookupByLibrary.simpleMessage(
          "Appuyez sur « Copier l’adresse d’abonnement » dans votre panneau utilisateur, puis collez-la ici.",
        ),
    "onboardingFailureNotSubscriptionTitle":
        MessageLookupByLibrary.simpleMessage(
          "Ce n’est pas un lien d’abonnement",
        ),
    "onboardingFailureUnknownDescription": MessageLookupByLibrary.simpleMessage(
      "Vérifiez votre réseau et réessayez.",
    ),
    "onboardingFailureUnknownTitle": MessageLookupByLibrary.simpleMessage(
      "L’importation a échoué",
    ),
    "onboardingFailureUnreachableDescription": MessageLookupByLibrary.simpleMessage(
      "Votre réseau actuel bloque peut-être ce domaine. La page d’état propose des adresses de secours, ou réessayez plus tard.",
    ),
    "onboardingFailureUnreachableTitle": MessageLookupByLibrary.simpleMessage(
      "Impossible d’atteindre l’adresse d’abonnement",
    ),
    "onboardingImported": m137,
    "onboardingImporting": MessageLookupByLibrary.simpleMessage(
      "Récupération de l’abonnement…",
    ),
    "onboardingImportingDescription": MessageLookupByLibrary.simpleMessage(
      "Lecture de la liste des nœuds et des informations du forfait",
    ),
    "onboardingInternetVerified": MessageLookupByLibrary.simpleMessage(
      "Accès internet · vérifié",
    ),
    "onboardingNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Pas encore de code de liaison ? Ouvrir le panneau utilisateur",
    ),
    "onboardingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Le nœud actuel est peut-être temporairement indisponible. Changer de nœud résout généralement le problème.",
    ),
    "onboardingNotNow": MessageLookupByLibrary.simpleMessage("Pas maintenant"),
    "onboardingOpenPanel": MessageLookupByLibrary.simpleMessage(
      "Ouvrir le panneau utilisateur",
    ),
    "onboardingPasteAgain": MessageLookupByLibrary.simpleMessage(
      "Coller à nouveau",
    ),
    "onboardingPasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Coller le lien d’abonnement depuis le presse-papiers",
    ),
    "onboardingPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Le presse-papiers n’est lu que lorsque vous appuyez sur le bouton. Le lien d’abonnement reste sur cet appareil.",
    ),
    "onboardingRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Trafic restant",
    ),
    "onboardingScanQr": MessageLookupByLibrary.simpleMessage(
      "Scanner le QR code du panneau",
    ),
    "onboardingSwitchNode": MessageLookupByLibrary.simpleMessage(
      "Changer de nœud",
    ),
    "onboardingTitle": MessageLookupByLibrary.simpleMessage(
      "Liez cet appareil pour commencer",
    ),
    "onboardingViewStatus": MessageLookupByLibrary.simpleMessage(
      "Voir l’adresse de secours",
    ),
    "onboardingVpnDescription": MessageLookupByLibrary.simpleMessage(
      "The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.",
    ),
    "onboardingVpnTitle": MessageLookupByLibrary.simpleMessage(
      "Une autorisation système est nécessaire",
    ),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Ne compter que le trafic proxy",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les paramètres",
    ),
    "optional": MessageLookupByLibrary.simpleMessage("Facultatif"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("URL d\'origine"),
    "other": MessageLookupByLibrary.simpleMessage("Autre"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Autres contributeurs",
    ),
    "otherProfilesTitle": MessageLookupByLibrary.simpleMessage(
      "Autres configurations",
    ),
    "outbound": MessageLookupByLibrary.simpleMessage("Sortant"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Sortie"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("IP sortante"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Mode sortant"),
    "outboundModeDescription": MessageLookupByLibrary.simpleMessage(
      "Gardez généralement le mode « Règles ». Le mode global fait aussi passer le trafic de Chine continentale par le proxy ; le mode direct désactive toutes les lignes.",
    ),
    "outboundModeDirectWarning": MessageLookupByLibrary.simpleMessage(
      "Le mode direct est actif",
    ),
    "outboundModeGlobalWarning": MessageLookupByLibrary.simpleMessage(
      "Le mode global est actif",
    ),
    "outboundModeRestoreRule": MessageLookupByLibrary.simpleMessage(
      "Rétablir les règles",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Remplacer la destination",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage(
      "Entrées de remplacement",
    ),
    "overridesLabel": MessageLookupByLibrary.simpleMessage("Remplacements"),
    "overview": MessageLookupByLibrary.simpleMessage("Aperçu"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage(
      "Analyser les IP seules",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "paste": MessageLookupByLibrary.simpleMessage("Coller"),
    "pasteFromClipboardImport": MessageLookupByLibrary.simpleMessage(
      "Importer du presse-papiers",
    ),
    "peers": MessageLookupByLibrary.simpleMessage("Pairs"),
    "photoLibraryOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’ouvrir la photothèque. Réessayez plus tard.",
    ),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Choisir dans l’album",
    ),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Épingler la fenêtre"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Veuillez lier un WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un nom de script",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Veuillez importer un code QR valide",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Plugin"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage(
      "Chiffrement du plugin",
    ),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Hôte du plugin"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Mode du plugin"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe du plugin",
    ),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Chemin du plugin"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage(
      "Nom d’utilisateur du plugin",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un autre port",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Saut de port"),
    "portTip": m138,
    "portValue": m139,
    "ports": MessageLookupByLibrary.simpleMessage("Ports"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Clé prépartagée"),
    "preferred": MessageLookupByLibrary.simpleMessage("Préféré"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Prérequis"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur une combinaison de touches",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Bêta"),
    "previewReadOnly": MessageLookupByLibrary.simpleMessage("Lecture seule"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("Résultat précédent"),
    "privateKey": MessageLookupByLibrary.simpleMessage("Clé privée"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Phrase secrète de la clé privée",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Processus"),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileAddCustomSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Créer des proxys, groupes et règles locaux",
    ),
    "profileAddFileSourceDesc": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "profileAddLinkSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Copiez le lien depuis votre espace client",
    ),
    "profileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "Les imports sont d’abord validés. Une erreur d’analyse ne remplace pas le profil actif.",
    ),
    "profileAlreadyExistsUpdated": MessageLookupByLibrary.simpleMessage(
      "Cet abonnement existe déjà et a été mis à jour",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir un intervalle valide",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir l’intervalle de mise à jour automatique",
        ),
    "profileBatchImportSummary": m140,
    "profileDaysLeft": m141,
    "profileExpiresIn": m142,
    "profileExpiryNotifications": MessageLookupByLibrary.simpleMessage(
      "Alertes d’expiration et de consommation",
    ),
    "profileExpiryNotificationsDesc": MessageLookupByLibrary.simpleMessage(
      "Notifies you when the plan or traffic is nearly used up",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Le profil a été modifié. Désactiver la mise à jour automatique ?",
    ),
    "profileImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Profil importé",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom du profil",
    ),
    "profilePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Aperçu de la configuration",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique uniquement à ce profil ; tout ce qui n’est pas ajouté utilise la valeur par défaut.",
    ),
    "profileShowPlanInfo": MessageLookupByLibrary.simpleMessage(
      "Afficher les informations du forfait sur l’accueil",
    ),
    "profileSwitchNote": MessageLookupByLibrary.simpleMessage(
      "Le changement rétablit la connexion. En cas d’échec, le profil actuel est conservé.",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique uniquement à ce profil et prime sur les entrées de remplacement de l’adaptateur virtuel des réglages réseau.",
    ),
    "profileUpdatedAt": m143,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une URL de profil valide",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l’URL du profil",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profils"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Trier les profils"),
    "project": MessageLookupByLibrary.simpleMessage("Projet"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocole"),
    "protocolParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre du protocole",
    ),
    "protocolVersion": MessageLookupByLibrary.simpleMessage(
      "Version du protocole",
    ),
    "providerBuiltIn": MessageLookupByLibrary.simpleMessage("Intégré"),
    "providerCount": m144,
    "providerInUse": m145,
    "providerLocalFile": MessageLookupByLibrary.simpleMessage("Fichier local"),
    "providerOnlineSubscription": MessageLookupByLibrary.simpleMessage(
      "Abonnement en ligne",
    ),
    "providerUpdateFailedUsingOld": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour, ancienne version utilisée",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Seuls les fournisseurs distants sont pris en charge",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Ressources externes"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxys"),
    "proxiesCount": m146,
    "proxiesProfileLabel": m147,
    "proxiesRemovedTip": m148,
    "proxiesReplacedTip": m149,
    "proxyAvailability": m150,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Chaîne de proxys"),
    "proxyConnectionDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Désactivée · Activez pour acheminer le trafic via Tianji Cloud",
    ),
    "proxyConnectionEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "Activée · Le trafic passe par les nœuds Tianji Cloud",
    ),
    "proxyConnectionTitle": MessageLookupByLibrary.simpleMessage(
      "Connexion proxy",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Groupe de proxys"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys est vide",
    ),
    "proxyGroupInUse": m151,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Les groupes s’affichent ici une fois le cœur démarré",
    ),
    "proxyGroupsCount": m152,
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de proxys",
    ),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Sert uniquement à résoudre les noms des serveurs proxy.",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Les noms de serveurs proxy correspondants utilisent le serveur DNS indiqué ici plutôt que Proxy Server Nameserver.",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Type de proxy"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Nettoyer le cache"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Clé publique"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Noir pur"),
    "pureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique en mode sombre et économise la batterie sur les écrans OLED",
    ),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Mode noir pur"),
    "qrcode": MessageLookupByLibrary.simpleMessage("Code QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scannez le QR de liaison",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "Ce lien est trop long pour un code QR. Utilisez Copier le lien.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Actions rapides"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Modification rapide"),
    "quickLines": MessageLookupByLibrary.simpleMessage("Lignes rapides"),
    "recentDnsQueries": MessageLookupByLibrary.simpleMessage(
      "Requêtes DNS récentes",
    ),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Requêtes récentes"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Suggestions"),
    "recordType": MessageLookupByLibrary.simpleMessage("Type d’enregistrement"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Port Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("Rétablir"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage(
      "Régénérer le certificat",
    ),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "Le nouveau certificat remplace l’actuel, que 天机云 retire des racines de confiance de cet appareil quand il le peut. Chaque autre appareil qui fait confiance à l’actuel doit installer le nouveau.",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("Regex"),
    "releaseCache": MessageLookupByLibrary.simpleMessage("Libérer le cache"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Libérer la mémoire"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la libération de la mémoire",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Distant"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Destination distante",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Résolution DNS distante",
    ),
    "remoteTelegramSupport": MessageLookupByLibrary.simpleMessage(
      "Assistance Telegram",
    ),
    "remoteUpdateRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "This version is too old. Please update to continue.",
    ),
    "remoteUpdateRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "Mise à jour requise",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Retirer"),
    "rename": MessageLookupByLibrary.simpleMessage("Renommer"),
    "renameLook": MessageLookupByLibrary.simpleMessage("Renommer"),
    "renew": MessageLookupByLibrary.simpleMessage("Renouveler"),
    "renewUpgrade": MessageLookupByLibrary.simpleMessage(
      "Renouveler / changer de forfait",
    ),
    "replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Tout remplacer"),
    "request": MessageLookupByLibrary.simpleMessage("Requête"),
    "requestBody": MessageLookupByLibrary.simpleMessage("Corps de la requête"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage(
      "En-têtes de requête",
    ),
    "requests": MessageLookupByLibrary.simpleMessage("Requêtes"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requêtes et mises à jour",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Obligatoire"),
    "reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "Cette page contient des modifications. Voulez-vous vraiment réinitialiser ?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment réinitialiser ?",
    ),
    "residentialActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Une fois connecté, le trafic nécessitant un proxy utilise cette ligne.",
    ),
    "residentialApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’appliquer cette ligne. Réessayez ou choisissez une autre ligne.",
    ),
    "residentialApplying": MessageLookupByLibrary.simpleMessage("Application…"),
    "residentialBulkBypass": MessageLookupByLibrary.simpleMessage(
      "Vidéos et gros téléchargements passent par les lignes ordinaires, sans consommer le trafic résidentiel.",
    ),
    "residentialBulkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Contournement des gros transferts non confirmé ; vidéos et téléchargements peuvent utiliser le trafic résidentiel.",
    ),
    "residentialChange": MessageLookupByLibrary.simpleMessage(
      "Changer de sortie",
    ),
    "residentialChoose": MessageLookupByLibrary.simpleMessage(
      "Choisir la sortie",
    ),
    "residentialExitLocked": MessageLookupByLibrary.simpleMessage(
      "Choisissez la sortie résidentielle depuis le tableau de bord. Les autres groupes ne peuvent pas la modifier tant que le routage résidentiel est actif.",
    ),
    "residentialExitSheetSubtitle": MessageLookupByLibrary.simpleMessage(
      "L’IA et les groupes nécessitant un proxy suivront la ligne sélectionnée.",
    ),
    "residentialExitSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Choisir une sortie résidentielle",
    ),
    "residentialExplanation": MessageLookupByLibrary.simpleMessage(
      "Le trafic proxy par défaut utilise la sortie résidentielle choisie ; le trafic direct suit l’abonnement. Le contournement des gros transferts est indiqué ci-dessous lorsqu’il est actif. Le serveur peut utiliser d’autres sorties pour certaines destinations.",
    ),
    "residentialFollowSelected": MessageLookupByLibrary.simpleMessage(
      "L’IA et les proxys suivent la sortie résidentielle choisie",
    ),
    "residentialLoadingCatalog": MessageLookupByLibrary.simpleMessage(
      "Chargement des lignes résidentielles…",
    ),
    "residentialLoadingCatalogDesc": MessageLookupByLibrary.simpleMessage(
      "Lecture des lignes disponibles dans votre abonnement.",
    ),
    "residentialManageSubscription": MessageLookupByLibrary.simpleMessage(
      "Gérer l’abonnement",
    ),
    "residentialMissing": MessageLookupByLibrary.simpleMessage(
      "La sortie résidentielle sélectionnée n’existe plus dans cet abonnement.",
    ),
    "residentialMissingDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic proxy est bloqué jusqu’à ce que vous choisissiez une autre sortie. Le trafic direct en Chine continentale est inchangé.",
    ),
    "residentialNoPlan": MessageLookupByLibrary.simpleMessage(
      "Aucune ligne résidentielle disponible",
    ),
    "residentialNoPlanDesc": MessageLookupByLibrary.simpleMessage(
      "Cet abonnement n’a aucune sortie résidentielle utilisable pour le moment. Continuez avec la politique de l’abonnement ou vérifiez le panneau d’abonnement.",
    ),
    "residentialNoticeBody": m153,
    "residentialNoticeChange": MessageLookupByLibrary.simpleMessage(
      "En choisir une autre",
    ),
    "residentialNoticeRetry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "residentialNoticeTitle": MessageLookupByLibrary.simpleMessage(
      "Ligne résidentielle temporairement indisponible",
    ),
    "residentialOutbound": MessageLookupByLibrary.simpleMessage(
      "Sortie résidentielle",
    ),
    "residentialPageExplanation": MessageLookupByLibrary.simpleMessage(
      "Après le changement, les groupes qui passent par le proxy sortent aussitôt par la ligne résidentielle choisie et les connexions se rétablissent brièvement ; le trafic de Chine continentale et direct suit toujours l\'abonnement. Certaines destinations peuvent utiliser une sortie de remplacement côté serveur.",
    ),
    "residentialPending": MessageLookupByLibrary.simpleMessage(
      "Changement de ligne en cours. Veuillez patienter.",
    ),
    "residentialResetFailed": MessageLookupByLibrary.simpleMessage(
      "La nouvelle sortie est active, mais les connexions existantes n’ont pas pu être fermées. Elles peuvent conserver l’ancienne sortie jusqu’à la reconnexion.",
    ),
    "residentialRouteNote": MessageLookupByLibrary.simpleMessage(
      "La carte IP affiche la sortie pour sa destination de test actuelle, pas une sortie unique pour tous les sites.",
    ),
    "residentialSelected": MessageLookupByLibrary.simpleMessage("Sélectionnée"),
    "residentialSubscriptionPolicy": MessageLookupByLibrary.simpleMessage(
      "Politique de l’abonnement",
    ),
    "residentialTitle": MessageLookupByLibrary.simpleMessage(
      "Sortie résidentielle",
    ),
    "residentialUnavailable": MessageLookupByLibrary.simpleMessage(
      "Indisponible",
    ),
    "residentialUseExit": m154,
    "residentialUseSubscription": MessageLookupByLibrary.simpleMessage(
      "Utiliser la politique de l’abonnement",
    ),
    "residentialUsingSubscription": MessageLookupByLibrary.simpleMessage(
      "Aucune sortie résidentielle n’est sélectionnée. Le trafic proxy suit la politique de l’abonnement.",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "L’intervalle de mise à jour automatique doit être supérieur à 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ressources"),
    "respectRules": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles",
    ),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles fait passer les connexions DNS selon les règles et nécessite un Proxy Server Nameserver.",
    ),
    "response": MessageLookupByLibrary.simpleMessage("Réponse"),
    "responseBody": MessageLookupByLibrary.simpleMessage("Corps de la réponse"),
    "responseCode": MessageLookupByLibrary.simpleMessage("Code de réponse"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage(
      "En-têtes de réponse",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Redémarrer"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment redémarrer le cœur ?",
    ),
    "restartService": MessageLookupByLibrary.simpleMessage(
      "Redémarrer le service",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restaurer"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage(
      "Restaurer toutes les données",
    ),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage(
      "Restaurer uniquement les profils",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie de restauration",
    ),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage("Écraser"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Restauration réussie",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Résultat"),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Adresses de route"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de route exclues",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Marque de routage"),
    "routingResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "Ressources de routage",
    ),
    "routingResourcesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Choisit les sites qui passent par le proxy ou se connectent directement.",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("Russe"),
    "rule": MessageLookupByLibrary.simpleMessage("Règle"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique ET",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au domaine complet",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un mot-clé de domaine",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une regex de domaine",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un suffixe de domaine",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspondance par caractères génériques ; seuls * et ? sont pris en charge",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la marque DSCP (entrant UDP tproxy uniquement)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports de destination",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond aux domaines de Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom entrant",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au port entrant",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au type entrant",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom d’utilisateur entrant ; séparez plusieurs noms par /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP ; IP-CIDR6 n’est qu’un alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à toutes les requêtes, sans condition",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à TCP ou UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique NON",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique OU",
    ),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au nom du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au chemin complet du processus",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au chemin du processus",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au chemin du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom de rematch ; séparez plusieurs noms par /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Référence un jeu de règles ; nécessite rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP source",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP source",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP source",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP source",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports source",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond vers une sous-règle ; attention aux parenthèses",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ID d’utilisateur Linux",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("La règle est vide"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "Les règles doivent former une liste YAML avec une règle par élément, par exemple - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent en direct",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Bloquer DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Bloquer le bouclage du proxy",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("Bloquer QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("Bloquer STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN en direct",
    ),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple et Microsoft en direct",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de règles",
    ),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Jeu de règles"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles ne contient aucune entrée exploitable",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Ce fichier mrs est illisible",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles mélange des domaines et des plages d’IP : son type est indéterminable",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Cible de la règle"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "La règle doit commencer par un type pris en charge, par exemple DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Règles"),
    "rulesCount": m155,
    "runTime": MessageLookupByLibrary.simpleMessage("Durée d’exécution"),
    "running": MessageLookupByLibrary.simpleMessage("En cours d’exécution"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration d’exécution",
    ),
    "safeMode": MessageLookupByLibrary.simpleMessage("Mode sans échec"),
    "safeModeAppTitle": m156,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturation"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Enregistrer les modifications ?",
    ),
    "saveCurrentLook": MessageLookupByLibrary.simpleMessage(
      "Enregistrer comme mon thème",
    ),
    "saveLookFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer cette apparence. Réessayez.",
    ),
    "scanBindQr": MessageLookupByLibrary.simpleMessage(
      "Scanner le QR pour lier",
    ),
    "scene": MessageLookupByLibrary.simpleMessage("Scène"),
    "sceneAi": MessageLookupByLibrary.simpleMessage("IA"),
    "sceneAiNote": MessageLookupByLibrary.simpleMessage(
      "Les services d’IA passent par les routes du mode IA ; le trafic vers la Chine continentale reste direct",
    ),
    "sceneDaily": MessageLookupByLibrary.simpleMessage("Quotidien"),
    "sceneDailyBypass": MessageLookupByLibrary.simpleMessage(
      "Le trafic volumineux contourne automatiquement la sortie résidentielle ; le trafic vers la Chine continentale reste direct",
    ),
    "sceneDailyNote": MessageLookupByLibrary.simpleMessage(
      "Le trafic vers la Chine continentale reste direct",
    ),
    "sceneSuspended": MessageLookupByLibrary.simpleMessage(
      "Scènes en pause en mode résidentiel",
    ),
    "sceneUnavailable": MessageLookupByLibrary.simpleMessage(
      "Scènes indisponibles",
    ),
    "sceneUnavailableDesc": MessageLookupByLibrary.simpleMessage(
      "Cet abonnement n’a pas encore de groupes de scènes. Contactez le support ou gérez le routage depuis la page Proxies.",
    ),
    "sceneUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Certaines règles n’ont pas pu être basculées",
    ),
    "sceneWatch": MessageLookupByLibrary.simpleMessage("Streaming"),
    "sceneWatchNote": MessageLookupByLibrary.simpleMessage(
      "Le streaming passe par les routes du mode vidéo ; le trafic vers la Chine continentale reste direct",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Mode script : réécrit tout le profil avec un script d’extension",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Défiler jusqu’à la sélection",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "seconds": MessageLookupByLibrary.simpleMessage("secondes"),
    "secondsCount": m157,
    "secretKey": MessageLookupByLibrary.simpleMessage("Clé"),
    "sectionsInEffect": m158,
    "select": MessageLookupByLibrary.simpleMessage("Sélectionner"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Tout sélectionner"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner un jeu de règles",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner une stratégie de répartition",
    ),
    "selectionConfirming": MessageLookupByLibrary.simpleMessage(
      "Vérification de la sortie…",
    ),
    "selectionGroupOverridden": MessageLookupByLibrary.simpleMessage(
      "Ce groupe automatique a choisi un autre nœud. Sélectionnez un nœud manuellement pour le fixer.",
    ),
    "selectionNotCaptured": MessageLookupByLibrary.simpleMessage(
      "Le trafic de cet appareil n’est pas encore pris en charge. Activez le proxy système ou l’adaptateur virtuel ci-dessous.",
    ),
    "selectionRecheck": MessageLookupByLibrary.simpleMessage(
      "Vérifier à nouveau",
    ),
    "selectionResidentialLocked": MessageLookupByLibrary.simpleMessage(
      "La ligne résidentielle contrôle le trafic proxy. Changez-la dans sa carte ou revenez au routage de l’abonnement.",
    ),
    "selectionUnknown": MessageLookupByLibrary.simpleMessage(
      "La sortie diffère de votre choix. La cause n’a pas pu être confirmée. Réessayez.",
    ),
    "selectionUnknownPending": MessageLookupByLibrary.simpleMessage(
      "La sortie diffère de votre choix. Vérification de la cause…",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage(
      "Envoyer depuis le téléphone",
    ),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Importer le lien envoyé depuis le téléphone ?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Cet appareil n\'est connecté à aucun réseau local",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Lien d\'abonnement ou lien de partage de proxy",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Envoyé. Confirmez l\'importation sur l\'autre appareil.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Envoyer un lien à 天机云",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Pour recevoir un lien depuis le téléphone, 天机云 a besoin de l\'autorisation Appareils à proximité, qui lui donne accès au réseau local. Activez-la dans les paramètres de l\'application.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Scannez le code avec l\'appareil photo du téléphone, puis collez le lien dans la page qui s\'ouvre. Les deux appareils doivent être sur le même réseau.",
    ),
    "server": MessageLookupByLibrary.simpleMessage("Serveur"),
    "service": MessageLookupByLibrary.simpleMessage("Service"),
    "serviceAbnormalCount": m159,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "Tout est disponible",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Tout vérifier"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage(
      "Bientôt disponible",
    ),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "FAI non autorisé",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la vérification",
    ),
    "serviceManage": MessageLookupByLibrary.simpleMessage(
      "Éléments de détection IA",
    ),
    "serviceMemory": MessageLookupByLibrary.simpleMessage("Mémoire du service"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Contenus originaux uniquement",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Non vérifié"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Accès restreint",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Affiché sur le tableau de bord",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("État du service"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Région non prise en charge",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("réglages"),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "settingsCount": m160,
    "shareLinkUnreadable": m161,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy n’a pu être lu dans les liens",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Scannez avec 天机云 sur un autre appareil pour importer ce profil.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Afficher"),
    "showLess": MessageLookupByLibrary.simpleMessage("Réduire"),
    "showMore": MessageLookupByLibrary.simpleMessage("Développer"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Bouton Arrêter dans la notification",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage(
      "Afficher le mot de passe",
    ),
    "sidebar": MessageLookupByLibrary.simpleMessage("Barre latérale"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage(
      "Lancement silencieux",
    ),
    "singleImport": MessageLookupByLibrary.simpleMessage("Importation unique"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Saisissez un seul lien ici ; pour en modifier plusieurs, utilisez la modification rapide de la liste",
    ),
    "singleValueTip": m162,
    "siteRulesAddDomain": MessageLookupByLibrary.simpleMessage(
      "Ajouter un domaine",
    ),
    "siteRulesConflict": MessageLookupByLibrary.simpleMessage(
      "Les règles ont été modifiées ailleurs. Elles ont été actualisées.",
    ),
    "siteRulesDelete": MessageLookupByLibrary.simpleMessage(
      "Supprimer la règle",
    ),
    "siteRulesDomainLabel": MessageLookupByLibrary.simpleMessage("Domaine"),
    "siteRulesDuplicate": MessageLookupByLibrary.simpleMessage(
      "Une règle existe déjà pour ce site.",
    ),
    "siteRulesEnabled": MessageLookupByLibrary.simpleMessage("Règle activée"),
    "siteRulesInvalidDomain": MessageLookupByLibrary.simpleMessage(
      "Saisissez un nom de domaine valide.",
    ),
    "siteRulesNoTargets": MessageLookupByLibrary.simpleMessage(
      "Aucune sortie disponible reçue du serveur.",
    ),
    "siteRulesNotBound": MessageLookupByLibrary.simpleMessage(
      "Associez cet appareil pour gérer les règles des sites.",
    ),
    "siteRulesNotEligible": MessageLookupByLibrary.simpleMessage(
      "Votre offre ne permet pas les règles des sites.",
    ),
    "siteRulesObject": MessageLookupByLibrary.simpleMessage("Site ou service"),
    "siteRulesOffline": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les règles. Vérifiez votre connexion et réessayez.",
    ),
    "siteRulesProtected": MessageLookupByLibrary.simpleMessage(
      "Ce domaine est protégé et ne peut pas être routé.",
    ),
    "siteRulesRefresh": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "siteRulesRequestFailed": MessageLookupByLibrary.simpleMessage(
      "La requête a échoué.",
    ),
    "siteRulesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer les règles des sites",
    ),
    "siteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Règles enregistrées. Mise à jour de l’abonnement…",
    ),
    "siteRulesSaving": MessageLookupByLibrary.simpleMessage(
      "Enregistrement des règles…",
    ),
    "siteRulesSubscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Règles enregistrées, mais l’abonnement n’a pas pu être mis à jour. Réessayez ou faites-le plus tard.",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Taille"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Ignorer la vérification du certificat",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Domaines ignorés"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de destination ignorées",
    ),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "Ignorer la vérification du certificat serveur",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses sources ignorées",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Glissement"),
    "sliders": MessageLookupByLibrary.simpleMessage("Curseurs"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocoles"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Port SOCKS"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Doux"),
    "sort": MessageLookupByLibrary.simpleMessage("Trier"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP source"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Proxy spécial"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Règles spéciales"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Spectre"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage(
      "Statistiques de débit",
    ),
    "splitStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie de répartition",
    ),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "La stratégie de répartition ne peut pas être vide",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("Les SSID sont vides"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Mode de pile"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Trace de pile"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Mode standard : ajoute des règles par-dessus le profil",
    ),
    "start": MessageLookupByLibrary.simpleMessage("Démarrer"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("Partir de zéro"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Démarrage du VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Démarrage et arrière-plan",
    ),
    "status": MessageLookupByLibrary.simpleMessage("État"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Si DNS est désactivé, le DNS du système est utilisé.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Arrêter"),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "Arrêter le téléchargement de la mise à jour ?",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Arrêt du VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Stratégie"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Route stricte"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "La route stricte empêche le trafic tel que le DNS de contourner l’adaptateur virtuel et, avec IPv6 désactivé, bloque les connexions IPv6 de cet appareil.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "submit": MessageLookupByLibrary.simpleMessage("Valider"),
    "subscriptionAllEntriesFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour de l’abonnement : aucune entrée de ligne n’est joignable pour le moment",
    ),
    "subscriptionDetails": MessageLookupByLibrary.simpleMessage("Détails"),
    "subscriptionExpiryNoticeBody": m163,
    "subscriptionExpiryNoticeTitle": m164,
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Infos d’abonnement",
    ),
    "subscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Lien d’abonnement",
    ),
    "subscriptionUserAgent": MessageLookupByLibrary.simpleMessage(
      "User-Agent de l’abonnement",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe pour sudo",
    ),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspendu…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Changer de profil"),
    "switchProfileShort": MessageLookupByLibrary.simpleMessage("Basculer"),
    "sync": MessageLookupByLibrary.simpleMessage("Synchroniser"),
    "system": MessageLookupByLibrary.simpleMessage("Système"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Apps système"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "systemService": MessageLookupByLibrary.simpleMessage("Service système"),
    "systemServiceAbnormal": MessageLookupByLibrary.simpleMessage("Anomalie"),
    "systemServiceDescription": MessageLookupByLibrary.simpleMessage(
      "S’exécute avec les droits administrateur pour configurer et restaurer l’adaptateur virtuel, les routes et le proxy système.",
    ),
    "systemServiceInstall": MessageLookupByLibrary.simpleMessage("Installer"),
    "systemServiceNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Non installé",
    ),
    "systemServiceRefresh": MessageLookupByLibrary.simpleMessage("Actualiser"),
    "systemServiceRepair": MessageLookupByLibrary.simpleMessage("Réparer"),
    "systemServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Installé et en cours d’exécution",
    ),
    "systemServiceRunningShort": MessageLookupByLibrary.simpleMessage(
      "En cours",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Onglet"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage(
      "Animation des onglets",
    ),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur l’icône pour réessayer",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage(
      "Appuyez pour autoriser",
    ),
    "target": MessageLookupByLibrary.simpleMessage("Cible"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP simultané"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Intervalle de test"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL de test"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage(
      "Tester à l’utilisation",
    ),
    "textScale": MessageLookupByLibrary.simpleMessage("Taille du texte"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Le texte de l’app ressemblera à ceci",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Thème"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Couleur du thème"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Mode du thème"),
    "themePresetAurora": MessageLookupByLibrary.simpleMessage("Aurore"),
    "themePresetDefault": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "themePresetMidnight": MessageLookupByLibrary.simpleMessage("Minuit"),
    "themePresetMinimal": MessageLookupByLibrary.simpleMessage("Minimaliste"),
    "themePresetWarmGold": MessageLookupByLibrary.simpleMessage("Or chaud"),
    "themePresets": MessageLookupByLibrary.simpleMessage("Thèmes"),
    "tianjiBackupLineActive": MessageLookupByLibrary.simpleMessage(
      "Backup IP line",
    ),
    "tianjiCurrentLine": MessageLookupByLibrary.simpleMessage("Ligne actuelle"),
    "tianjiLineIp": m165,
    "tianjiLineRegular": MessageLookupByLibrary.simpleMessage("Ligne standard"),
    "tianjiLineTitle": MessageLookupByLibrary.simpleMessage("Ligne"),
    "tianjiSubscriptionOnly": MessageLookupByLibrary.simpleMessage(
      "Seuls les abonnements TianjiCloud sont pris en charge",
    ),
    "tianjiSubscriptionUpdateInterval": m166,
    "tianjiSwitchBackAction": MessageLookupByLibrary.simpleMessage(
      "Switch back",
    ),
    "tianjiSwitchToRegularLine": MessageLookupByLibrary.simpleMessage(
      "Revenir à la ligne standard",
    ),
    "tight": MessageLookupByLibrary.simpleMessage("Serrée"),
    "time": MessageLookupByLibrary.simpleMessage("Heure"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage(
      "Délai du premier octet",
    ),
    "timeout": MessageLookupByLibrary.simpleMessage("Expiré"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Teinté"),
    "tip": MessageLookupByLibrary.simpleMessage("Astuce"),
    "toggle": MessageLookupByLibrary.simpleMessage("Basculer"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolérance"),
    "tools": MessageLookupByLibrary.simpleMessage("Outils"),
    "torch": MessageLookupByLibrary.simpleMessage("Lampe torche"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Reçu"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Trafic total"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Envoyé"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Port TProxy"),
    "traffic": MessageLookupByLibrary.simpleMessage("Trafic"),
    "trafficMainlandThisMonth": MessageLookupByLibrary.simpleMessage(
      "Direct vers la Chine ce mois-ci",
    ),
    "trafficOtherDirect": MessageLookupByLibrary.simpleMessage(
      "Direct (région non confirmée)",
    ),
    "trafficPeak": m167,
    "trafficSavedThisMonth": MessageLookupByLibrary.simpleMessage(
      "Économisé ce mois",
    ),
    "trafficStats": MessageLookupByLibrary.simpleMessage(
      "Statistiques de trafic",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Trafic direct en Chine continentale, trafic VPN et trafic proxy économisé ce mois-ci sur cet appareil.",
    ),
    "trafficStatsScope": MessageLookupByLibrary.simpleMessage(
      "Cet appareil uniquement, ce mois-ci. Seul le trafic capturé par l\'application est compté.",
    ),
    "trafficTotal": m168,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "transport": MessageLookupByLibrary.simpleMessage("Transport"),
    "transportHeaders": m169,
    "trayCopyProxyCommand": MessageLookupByLibrary.simpleMessage(
      "Copier la commande proxy du terminal",
    ),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage("Déconnecter"),
    "trayLaunchAtLogin": MessageLookupByLibrary.simpleMessage(
      "Lancer à l’ouverture de session",
    ),
    "trayNotConnected": MessageLookupByLibrary.simpleMessage("Non connecté"),
    "trayOpenApp": MessageLookupByLibrary.simpleMessage("Ouvrir Tianji Cloud…"),
    "trayPreferences": MessageLookupByLibrary.simpleMessage("Préférences"),
    "trayShowMainWindow": MessageLookupByLibrary.simpleMessage(
      "Afficher la fenêtre principale",
    ),
    "trayTun": MessageLookupByLibrary.simpleMessage("Adaptateur virtuel"),
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Approuver le certificat",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Adaptateur virtuel"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "L’adaptateur virtuel n’a pas pu être autorisé et a donc été désactivé.",
    ),
    "tunAuthorizationFallback": MessageLookupByLibrary.simpleMessage(
      "En attendant l’autorisation pour l’adaptateur virtuel, le proxy système prend le relais.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "L’adaptateur virtuel ne fonctionne qu’en mode administrateur.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées ici remplacent les réglages de l’adaptateur virtuel de tous les profils ; tout ce qui n’est pas ajouté garde le réglage du profil. Les entrées qu’un profil personnalisé ajoute lui-même priment.",
    ),
    "tunParams": MessageLookupByLibrary.simpleMessage(
      "Paramètres de la carte virtuelle",
    ),
    "tunStartFailedFallback": MessageLookupByLibrary.simpleMessage(
      "La carte réseau virtuelle n’a pas pu démarrer ; le proxy système est utilisé temporairement.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Activer"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("Mode de relais UDP"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("Délai UDP"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Le délai UDP est en secondes et ne fonctionne qu’avec les piles gvisor, system et mixed.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "unbindDevice": MessageLookupByLibrary.simpleMessage("Délier l’appareil"),
    "unbindDeviceConfirm": MessageLookupByLibrary.simpleMessage(
      "Délier cet appareil ? La clé locale et le cache d’abonnement seront supprimés.",
    ),
    "unbindDeviceDesc": MessageLookupByLibrary.simpleMessage(
      "Révoquer cet appareil et supprimer la clé locale et le cache",
    ),
    "unbindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Appareil délié",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("Annuler"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Délai unifié"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Exclure le temps de handshake du délai",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Inconnu"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau inconnue",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restaurer"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Sans nom"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage(
      "Désépingler la fenêtre",
    ),
    "unreadableProfileRows": m170,
    "update": MessageLookupByLibrary.simpleMessage("Mettre à jour"),
    "updateAll": MessageLookupByLibrary.simpleMessage("Tout mettre à jour"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de télécharger la mise à jour.",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "Téléchargement de la mise à jour lancé. Suivez la progression sur le tableau de bord.",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "Test de téléchargement de mise à jour",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'installer la mise à jour. Vous pouvez la télécharger depuis la page de publication.",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "La mise à jour téléchargée n\'a pas pu être vérifiée.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("Mise à jour prête"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "The update has downloaded. Tap to install it. The connection will briefly drop during installation.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "天机云 se ferme pour installer la mise à jour et se rouvre une fois terminée.",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Envoi"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante d’envoi",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("Réécriture d’URL"),
    "urlTip": m171,
    "useHosts": MessageLookupByLibrary.simpleMessage("Utiliser hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Utiliser les hosts du système",
    ),
    "usedShort": MessageLookupByLibrary.simpleMessage("utilisé"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("Nom d’utilisateur"),
    "validUntil": m172,
    "value": MessageLookupByLibrary.simpleMessage("Valeur"),
    "view": MessageLookupByLibrary.simpleMessage("Afficher"),
    "viewAll": MessageLookupByLibrary.simpleMessage("Tout afficher"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("IPv4 virtuelle"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vif"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "La configuration liée au VPN a changé. Appuyez pour redémarrer",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "L\'autorisation VPN n\'a pas été accordée, le VPN n\'a donc pas démarré. Un VPN permanent défini pour une autre application l\'empêche aussi.",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "Le service VPN n\'a pas pu démarrer.",
    ),
    "vpnTraffic": MessageLookupByLibrary.simpleMessage("VPN"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Configuration WebDAV",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Mode liste blanche"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système",
    ),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système règle aussi l’horloge système ; Android l’ignore.",
    ),
    "yearsAgo": m173,
    "yearsAgoShort": m174,
    "yes": MessageLookupByLibrary.simpleMessage("Oui"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Chinois simplifié"),
    "zzAutoUpdateHours": m175,
    "zzAutoUpdateIntervalLabel": m176,
    "zzExpiryDate": m177,
    "zzProfileBasedOnOverrides": m178,
    "zzProfileExpiredDays": m179,
    "zzProfileImportHint": m180,
    "zzProfileImportedOn": m181,
    "zzQuickClipboard": MessageLookupByLibrary.simpleMessage("Presse-papiers"),
    "zzQuickLocalFile": MessageLookupByLibrary.simpleMessage("Fichier local"),
    "zzQuickScan": MessageLookupByLibrary.simpleMessage("Scanner"),
    "zzRemaining": MessageLookupByLibrary.simpleMessage("Restant"),
    "zzRemainingDayUnit": MessageLookupByLibrary.simpleMessage("jours"),
    "zzRenewUpgradeShort": MessageLookupByLibrary.simpleMessage(
      "Renouveler / améliorer",
    ),
    "zzTotalQuota": m182,
    "zzzAppRulesPendingSync": m183,
  };
}
