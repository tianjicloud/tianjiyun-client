// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, other: '${count} selected')}";

  static String m1(name) => "Added ${name} to local proxies";

  static String m2(name) => "${name} is already in local proxies";

  static String m3(count) => "${count} exits";

  static String m4(node) => "${node} is temporarily unavailable";

  static String m5(node) => "${node} connection failed";

  static String m6(node) => "${node} timed out";

  static String m7(node) => "Switched to ${node}";

  static String m8(count, skipped) =>
      "${count} to add, ${skipped} skipped as existing";

  static String m9(used, limit) =>
      "Device limit reached (${used} / ${limit} used). Please unbind one in panel \"My Devices\" first.";

  static String m10(time) => "Checked at ${time}";

  static String m11(count) =>
      "${Intl.plural(count, one: '1 configuration', other: '${count} configurations')}";

  static String m12(line) => "Traffic will exit through “${line}”";

  static String m13(name, status) => "Current: ${name} · ${status}";

  static String m14(hours) => "Every ${hours} h";

  static String m15(actual, expected) =>
      "Exit is in ${actual}, while the selected line is in ${expected}";

  static String m16(expected, actual) =>
      "The exit does not match the selected line: the selected line is in ${expected}, but the actual exit is in ${actual}. Tap to check again.";

  static String m17(name, ip) => "Selected “${name}” matches exit ${ip}";

  static String m18(date) => "Expires ${date}";

  static String m19(hours) => "Every ${hours} hours";

  static String m20(value) => "Rate ${value}×";

  static String m21(days) => "Expired ${days} days ago";

  static String m22(date) =>
      "This plan expired on ${date}. Renew it, then validate the same link again.";

  static String m23(step, total) =>
      "Step ${step} of ${total} · Validate subscription";

  static String m24(count) => "Checked · ${count}";

  static String m25(count) => "${count} apps selected";

  static String m26(name) =>
      "The home broadband group is locked to “${name}”. Change it in the home broadband lines.";

  static String m27(count) => "Found ${count} lines across all groups";

  static String m28(time) => "Subscription updated ${time}";

  static String m29(categories) => "Direct datacenter exit for: ${categories}";

  static String m30(name) => "Switch to ${name}?";

  static String m31(quota) => "${quota} / month";

  static String m32(quota) => "Total ${quota}";

  static String m33(version) => "Update available: ${version}";

  static String m34(percent) => "${percent}% used";

  static String m35(detail) => "Couldn\'t clear the data: ${detail}";

  static String m36(time, platform, version) =>
      "Backup time: ${time}\nSource device: ${platform} (${version})\n\nRestore these settings and preferences?";

  static String m37(count, download, upload) =>
      "Total ${count} connections · Download ${download} · Upload ${upload} · Select a row to view the full chain and matched rule";

  static String m38(code) =>
      "Windows refused to run TianjiCloudCore.exe (error ${code}). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow 天机云 in that policy or turn it off, then try again.";

  static String m39(count) =>
      "Connection lost. Automatic recovery failed after ${count} attempts";

  static String m40(reason) =>
      "The app lost its connection to the core: ${reason}";

  static String m41(name) =>
      "The app failed to finish launching twice in a row. To break the loop, the profile ${name} has been deselected and automatic setup was skipped. You can select it again at any time.";

  static String m42(url) => "Do you want to create a profile from ${url}?";

  static String m43(members, count) => "${members} and ${count} more";

  static String m44(count) => "Used by ${count} rules";

  static String m45(count, label) =>
      "${Intl.plural(count, one: '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules', other: '${label} SUB-RULE rules were dropped, since custom profiles do not support sub-rules')}";

  static String m46(message) => "The core cannot parse this proxy: ${message}";

  static String m47(proxy, target) =>
      "${proxy} dials through ${target}, which leads back to ${proxy}, so the dial loops";

  static String m48(name) =>
      "The name ${name} is already used by another proxy or proxy group";

  static String m49(path) =>
      "Proxy groups reference each other in a loop: ${path}";

  static String m50(name) =>
      "The empty fallback must be a proxy, but ${name} does not exist or is a proxy group";

  static String m51(name, message) =>
      "${name} is not a valid regex: ${message}";

  static String m52(name) => "The dialer proxy ${name} does not exist";

  static String m53(names) => "These proxy providers do not exist: ${names}";

  static String m54(names) =>
      "These proxies or policies do not exist: ${names}";

  static String m55(name) =>
      "${name} is a built-in policy name and cannot be used here";

  static String m56(count) =>
      "${count} items have problems, and applying this profile may fail";

  static String m57(count) => "Used by ${count} groups";

  static String m58(object) => "Where should ${object} go?";

  static String m59(object, route) =>
      "Applies immediately: ${object} uses ${route}; other traffic stays unchanged";

  static String m60(count, names) =>
      "${count} active · ${names} and others use chosen routes";

  static String m61(delay) => "Fastest now: ${delay} ms";

  static String m62(installed, selected) =>
      "${installed} apps installed · ${selected} selected";

  static String m63(count) => "${count} lines";

  static String m64(count) => "Next: choose a line (${count})";

  static String m65(region) => "${region} (auto-fastest)";

  static String m66(region, delay) =>
      "By region: ${region} (fastest ${delay} ms)";

  static String m67(region) => "By region: ${region}";

  static String m68(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m69(count) => "${Intl.plural(count, other: '${count}d ago')}";

  static String m70(label) =>
      "Are you sure you want to delete the selected ${label}?";

  static String m71(label) => "Are you sure you want to delete this ${label}?";

  static String m72(hours) =>
      "Resources check for updates every ${hours} hours; if a download fails, the previous version remains in use.";

  static String m73(label) => "${label} details";

  static String m74(failed, passed, unverified) =>
      "Failed ${failed} · Passed ${passed} · Unverified ${unverified}";

  static String m75(name) =>
      "Dialing through ${name} leads back to the proxy that uses it, so the connection was stopped";

  static String m76(label) => "${label} cannot be empty";

  static String m77(label) => "${label} already exists";

  static String m78(count) => "${count} items failed. Tap to view";

  static String m79(label, message) => "${label}: ${message}";

  static String m80(minutes) =>
      "Too many submissions. Try again in about ${minutes} minutes.";

  static String m81(name) => "${name} is already up to date";

  static String m82(name) => "${name} updated";

  static String m83(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m84(count) => "${count} timed out";

  static String m85(days) =>
      "Plan expires in ${days} days, then no connecting.";

  static String m86(action) =>
      "Already used by “${action}”. Choose another shortcut.";

  static String m87(modifiers) => "Include at least one of ${modifiers}";

  static String m88(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m89(count) => "${Intl.plural(count, other: '${count}h ago')}";

  static String m90(encoding) =>
      "Could not decode ${encoding}, so this is the data as it was sent.";

  static String m91(memory, body) =>
      "The oldest records go first once this many are kept or they fill ${memory} of memory. Each body keeps its first ${body}.";

  static String m92(invalid, total) => "${invalid} of ${total} invalid";

  static String m93(target) => "${target} is an invalid policy";

  static String m94(proxyName) => "${proxyName} is an invalid proxy";

  static String m95(providerName) =>
      "${providerName} is an invalid proxy provider";

  static String m96(ruleSet) => "${ruleSet} is an invalid rule set";

  static String m97(subRule) => "${subRule} is an invalid SUB_RULE";

  static String m98(count) =>
      "${Intl.plural(count, one: '1 item', other: '${count} items')}";

  static String m99(line, message) => "Line ${line}: ${message}";

  static String m100(node) => "Current line ${node} is unavailable";

  static String m101(appName) =>
      "1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check ${appName} in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.";

  static String m102(reason) =>
      "Support would like to view your logs: ${reason}";

  static String m103(reason) => "Upload failed: ${reason}";

  static String m104(label, max) =>
      "${label} must be at most ${max} characters";

  static String m105(size) => "Released ${size}";

  static String m106(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m107(count) => "${Intl.plural(count, other: '${count}m ago')}";

  static String m108(fileName) =>
      "Saved ${fileName} to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.";

  static String m109(command) =>
      "Chrome and Firefox keep their own certificate stores, which need certutil: ${command}";

  static String m110(host) =>
      "Add ${host} to the hostname list? 天机云 can then read what is sent to it, cookies and passwords included.";

  static String m111(host) =>
      "Add -${host} to the top of the hostname list? The host is then never decrypted.";

  static String m112(size) => "The file is larger than ${size} MB";

  static String m113(stores) => "Not yet in: ${stores}";

  static String m114(name) => "${name} changed its scripts and was turned off";

  static String m115(system) =>
      "Written for ${system}; some lines may not match apps on this device.";

  static String m116(name) =>
      "The old certificate, ${name}, could not be removed. Remove it from the trusted roots yourself.";

  static String m117(name) =>
      "The old certificate, ${name}, is still among the system\'s trusted CAs. Allow 天机云 root access in your root manager and regenerate, or remove the TianjiCloud MITM CA module there and restart.";

  static String m118(name) =>
      "Remove the old certificate, ${name}, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.";

  static String m119(section) => "The [${section}] section is not supported";

  static String m120(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m121(count) => "${Intl.plural(count, other: '${count}mo ago')}";

  static String m122(code) =>
      "The server denied access (HTTP ${code}). The link may have expired, or the credentials are wrong";

  static String m123(code) => "The server rejected the request (HTTP ${code})";

  static String m124(code) =>
      "Nothing was found at this address (HTTP ${code}). Check that the URL is correct";

  static String m125(detail) => "Network request failed: ${detail}";

  static String m126(code) =>
      "The server ran into a problem (HTTP ${code}). Try again later";

  static String m127(month, day, time) => "${month}/${day} ${time}";

  static String m128(level, date) => "${level} · ${date}";

  static String m129(date) => "Posted ${date}";

  static String m130(start, end) => "${start} – ${end}";

  static String m131(date) => "Starts ${date}";

  static String m132(date) => "Valid until ${date}";

  static String m133(count) => "All notices (${count})";

  static String m134(label) => "No ${label} yet";

  static String m135(label, min, max) =>
      "${label} must be between ${min} and ${max}";

  static String m136(label) => "${label} must be a number";

  static String m137(count) => "Imported · ${count} nodes";

  static String m138(label) => "${label} must be between 1024 and 49151";

  static String m139(port) => "Port ${port}";

  static String m140(success, updated, failed, reason) =>
      "Imported ${success} profile(s), updated ${updated}, failed ${failed}. First failure: ${reason}";

  static String m141(days) =>
      "${Intl.plural(days, one: '1 day left', other: '${days} days left')}";

  static String m142(date, days) =>
      "Expires ${date}, ${Intl.plural(days, one: '1 day', other: '${days} days')} left";

  static String m143(time) => "Updated ${time}";

  static String m144(count) => "${count} items";

  static String m145(label, profiles) =>
      "${label} is still used by ${profiles}, which will not work properly once it is deleted. Are you sure you want to delete it?";

  static String m146(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxies')}";

  static String m147(name, count) => "${name} and others (${count} proxies)";

  static String m148(removed) =>
      "These proxies will be deleted: ${removed}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?";

  static String m149(removed, added) =>
      "These proxies will be deleted: ${removed}. These will be added: ${added}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?";

  static String m150(available, total) => "Available ${available}/${total}";

  static String m151(label) =>
      "${label} is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?";

  static String m152(count, label) =>
      "${Intl.plural(count, one: '1 proxy group', other: '${label} proxy groups')}";

  static String m153(line) =>
      "“${line}” failed 3 consecutive checks. Check the line or try again.";

  static String m154(name) => "Use ${name}";

  static String m155(count, label) =>
      "${Intl.plural(count, one: '1 rule', other: '${label} rules')}";

  static String m156(appName) => "${appName} (Safe mode)";

  static String m157(count) =>
      "${Intl.plural(count, one: '1 second', other: '${count} seconds')}";

  static String m158(count) => "${count} in effect";

  static String m159(count) =>
      "${Intl.plural(count, one: '1 issue', other: '${count} issues')}";

  static String m160(count) =>
      "${Intl.plural(count, one: '1 setting', other: '${count} settings')}";

  static String m161(link) => "No proxy could be read from ${link}";

  static String m162(label) => "${label} must be a single item";

  static String m163(name, date) => "${name} · ${date}";

  static String m164(days) => "Your plan expires in ${days} days";

  static String m165(region) => "IP line · ${region}";

  static String m166(hours) => "Every ${hours} hours (set by Tianji Cloud)";

  static String m167(value) => "Peak ${value}";

  static String m168(value) => "Total ${value}";

  static String m169(transport) => "${transport} Headers";

  static String m170(count) =>
      "There are ${count} unreadable profiles; they were skipped.";

  static String m171(label) => "${label} must be a URL";

  static String m172(date) => "Valid until ${date}";

  static String m173(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  static String m174(count) => "${Intl.plural(count, other: '${count}y ago')}";

  static String m175(hours) => "every ${hours} hours auto update";

  static String m176(count, unit) => "Auto update every ${count} ${unit}";

  static String m177(date) => "Expires ${date}";

  static String m178(count) =>
      "Based on current subscription · ${count} override rules";

  static String m179(count) => "Subscription link · expired ${count} days ago";

  static String m180(scheme) =>
      "You can also open a ${scheme} binding link in a browser to bind this device.";

  static String m181(date) => "Local file · imported ${date}";

  static String m182(quota) => "Total ${quota}";

  static String m183(count) =>
      "Could not sync ${count} local rules: some exits are unavailable";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accentAmber": MessageLookupByLibrary.simpleMessage("Amber"),
    "accentCoral": MessageLookupByLibrary.simpleMessage("Coral"),
    "accentForest": MessageLookupByLibrary.simpleMessage("Forest"),
    "accentGraphite": MessageLookupByLibrary.simpleMessage("Graphite"),
    "accentSakura": MessageLookupByLibrary.simpleMessage("Sakura"),
    "accentTeal": MessageLookupByLibrary.simpleMessage("Teal"),
    "accentTianjiBlue": MessageLookupByLibrary.simpleMessage("Tianji blue"),
    "accentViolet": MessageLookupByLibrary.simpleMessage("Violet"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Access control"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only selected apps go through the VPN",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "App access control is disabled",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Selected apps are excluded from the VPN",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage("Test all delays"),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Direct mode"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Global mode"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Switch mode"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Rule mode"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "actionTun": MessageLookupByLibrary.simpleMessage("Virtual adapter"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Update profiles",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Add proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Add filters"),
    "addNodes": MessageLookupByLibrary.simpleMessage("Add nodes"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Add override entry",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage("Add proxy group"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("Add setting"),
    "addSsid": MessageLookupByLibrary.simpleMessage("Add SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Add to local proxies",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Added rules"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Additional parameters",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Name prefix"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Name suffix"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid WebDAV address",
    ),
    "adjustDashboardCardsDescription": MessageLookupByLibrary.simpleMessage(
      "Reorder, add, or hide cards",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Advanced configuration",
    ),
    "advancedConfigGroup": MessageLookupByLibrary.simpleMessage(
      "Configuration",
    ),
    "advancedConfigNotice": MessageLookupByLibrary.simpleMessage(
      "These changes can break the connection. Only modify them with guidance from support.",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Encrypted profile",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Age secret key"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "This profile is encrypted with age and needs an age secret key to decrypt",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "aiAvailability": MessageLookupByLibrary.simpleMessage("AI availability"),
    "aiChecksFootnote": MessageLookupByLibrary.simpleMessage(
      "“AI availability” on Home and one-tap diagnosis check these services",
    ),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "All referenced proxies",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "All referenced proxy providers",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Allow apps to bypass VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Allow LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("Allowed IPs"),
    "alreadyInLocalProxies": m2,
    "alreadyLatest": MessageLookupByLibrary.simpleMessage("Already up to date"),
    "alwaysOnVpn": MessageLookupByLibrary.simpleMessage("Always-on VPN"),
    "alwaysOnVpnAlwaysOnOnly": MessageLookupByLibrary.simpleMessage(
      "On; also turn on break protection",
    ),
    "alwaysOnVpnDescription": MessageLookupByLibrary.simpleMessage(
      "Turn on in system settings so nothing leaks when it drops",
    ),
    "alwaysOnVpnGoToSettings": MessageLookupByLibrary.simpleMessage(
      "Open system settings",
    ),
    "alwaysOnVpnHintLockdown": MessageLookupByLibrary.simpleMessage(
      "Block connections without VPN",
    ),
    "alwaysOnVpnHintTitle": MessageLookupByLibrary.simpleMessage(
      "Turn on both in system settings",
    ),
    "alwaysOnVpnHintVpn": MessageLookupByLibrary.simpleMessage("Always-on VPN"),
    "alwaysOnVpnIntroConnected": MessageLookupByLibrary.simpleMessage(
      "Once enabled, the phone loses internet access whenever the VPN is not connected (for example, when your plan expires). You can turn it off in system settings at any time.",
    ),
    "alwaysOnVpnIntroLocation": MessageLookupByLibrary.simpleMessage(
      "Google also estimates location from nearby Wi-Fi and cell towers, which a proxy cannot hide. If that concerns you, turn off “Google location accuracy” in system settings.",
    ),
    "alwaysOnVpnLater": MessageLookupByLibrary.simpleMessage("Not now"),
    "alwaysOnVpnPointCutoff": MessageLookupByLibrary.simpleMessage(
      "Offline until connected",
    ),
    "alwaysOnVpnPointCutoffDesc": MessageLookupByLibrary.simpleMessage(
      "For example when the plan expires; you can turn it off in system settings any time",
    ),
    "alwaysOnVpnPointLocation": MessageLookupByLibrary.simpleMessage(
      "A steadier location",
    ),
    "alwaysOnVpnPointLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Lowers the chance Google places you in China",
    ),
    "alwaysOnVpnPointNoLeak": MessageLookupByLibrary.simpleMessage(
      "No leaks when it drops",
    ),
    "alwaysOnVpnPointNoLeakDesc": MessageLookupByLibrary.simpleMessage(
      "While the VPN is down, traffic never bypasses Tianji Cloud",
    ),
    "alwaysOnVpnProtected": MessageLookupByLibrary.simpleMessage(
      "Breakdown protection is on",
    ),
    "alwaysOnVpnRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended: no leaks when it drops",
    ),
    "alwaysOnVpnStatusOff": MessageLookupByLibrary.simpleMessage("Off"),
    "alwaysOnVpnStatusOn": MessageLookupByLibrary.simpleMessage("On"),
    "alwaysOnVpnStatusPartial": MessageLookupByLibrary.simpleMessage(
      "Partly on",
    ),
    "androidSharedMemory": MessageLookupByLibrary.simpleMessage(
      "Android runs the kernel in the same process, so this is combined memory.",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("Answers"),
    "antiLeakMode": MessageLookupByLibrary.simpleMessage(
      "Strict leak protection",
    ),
    "antiLeakModeBoundaryNote": MessageLookupByLibrary.simpleMessage(
      "Note: Proxies cannot alter in-browser JavaScript, Canvas, or WebGL fingerprints; pair with browser settings for full fingerprint isolation.",
    ),
    "antiLeakModeBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Blocks traffic from bypassing Tianji Cloud while disconnected",
    ),
    "antiLeakModeBusinessDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected",
    ),
    "antiLeakModeBusinessNote": MessageLookupByLibrary.simpleMessage(
      "With leak protection on, there is no internet while disconnected until you reconnect or turn it off.",
    ),
    "antiLeakModeDesc": MessageLookupByLibrary.simpleMessage(
      "Locks Fake-IP rule DNS, strict routing, IPv6 block, and drops WebRTC STUN, QUIC, and DoT bypasses to prevent IP and location leaks.",
    ),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App access control",
    ),
    "appBackground": MessageLookupByLibrary.simpleMessage("Background"),
    "appIconDesign": MessageLookupByLibrary.simpleMessage("App icon design"),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage("No local proxies"),
    "appProxyAddFromFile": MessageLookupByLibrary.simpleMessage(
      "Choose app or executable file",
    ),
    "appProxyAddFromFileApp": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.app)",
    ),
    "appProxyAddFromFileExe": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.exe)",
    ),
    "appProxyAddManual": MessageLookupByLibrary.simpleMessage(
      "Enter process name manually",
    ),
    "appProxyAddedBadge": MessageLookupByLibrary.simpleMessage("Added"),
    "appProxyManualHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Cursor.exe, ChatGPT*, or */Cursor.app/*",
    ),
    "appProxyManualInlineHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Cursor.exe, ChatGPT*",
    ),
    "appProxyManualInlineLabel": MessageLookupByLibrary.simpleMessage(
      "Or enter a process name or rule",
    ),
    "appProxyPatternLabel": MessageLookupByLibrary.simpleMessage(
      "Process or path pattern",
    ),
    "appProxyRouteMultiCount": m3,
    "appProxyTunPromptConfirm": MessageLookupByLibrary.simpleMessage(
      "Enable & authorize",
    ),
    "appProxyTunPromptMessage": MessageLookupByLibrary.simpleMessage(
      "Many desktop AI apps ignore the system proxy. Turning on App Forced Proxy requires the virtual adapter to take over traffic. Please approve the administrator/system permission prompt next so selected apps can route through the proxy.",
    ),
    "appProxyTunPromptTitle": MessageLookupByLibrary.simpleMessage(
      "Enable the virtual adapter & grant permission",
    ),
    "appRulesExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Exit unavailable",
    ),
    "appRulesLocalOnly": MessageLookupByLibrary.simpleMessage(
      "Saved to this device only",
    ),
    "appRulesSynced": MessageLookupByLibrary.simpleMessage(
      "Synced with your account",
    ),
    "appearanceCompactSidebarDescription": MessageLookupByLibrary.simpleMessage(
      "Saves space when the window is narrow",
    ),
    "appearanceCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Colors and background",
    ),
    "appearanceDarkHint": MessageLookupByLibrary.simpleMessage(
      "Always use dark.",
    ),
    "appearanceFollowSystemHint": MessageLookupByLibrary.simpleMessage(
      "Follow your device’s appearance setting.",
    ),
    "appearanceLightHint": MessageLookupByLibrary.simpleMessage(
      "Always use light.",
    ),
    "appearanceMyThemeSuffix": MessageLookupByLibrary.simpleMessage(" · My"),
    "appearancePreviewConnectedDelay": MessageLookupByLibrary.simpleMessage(
      "Connected · 37 ms",
    ),
    "appearancePreviewLineLabel": MessageLookupByLibrary.simpleMessage(
      "Current line",
    ),
    "appearancePreviewLineName": MessageLookupByLibrary.simpleMessage(
      "Tokyo Residential · 04",
    ),
    "appearancePureBlackBackground": MessageLookupByLibrary.simpleMessage(
      "Pure black background",
    ),
    "appearancePureBlackDescriptionDesktop":
        MessageLookupByLibrary.simpleMessage("Effective in dark mode"),
    "appearanceSunriseSunset": MessageLookupByLibrary.simpleMessage(
      "Sunrise and sunset",
    ),
    "appearanceSunriseSunsetHint": MessageLookupByLibrary.simpleMessage(
      "Light at 6:00 and dark at 18:00 every day.",
    ),
    "appearanceTextSize": MessageLookupByLibrary.simpleMessage("Text size"),
    "appearanceThemeHelp": MessageLookupByLibrary.simpleMessage(
      "Long press “My theme” to rename or delete",
    ),
    "appearanceThemeHelpDesktop": MessageLookupByLibrary.simpleMessage(
      "Right-click “My theme” to rename or delete",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Append system DNS",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Applied"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Apply now"),
    "arguments": MessageLookupByLibrary.simpleMessage("Arguments"),
    "authentication": MessageLookupByLibrary.simpleMessage("Authentication"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "The system proxy is not applied while authentication is on.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Authorize"),
    "authorized": MessageLookupByLibrary.simpleMessage("Authorized"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoChangePort": MessageLookupByLibrary.simpleMessage(
      "Choose an available port",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto check for updates",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto close connections",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage("Auto-include"),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Auto launch"),
    "autoRoute": MessageLookupByLibrary.simpleMessage("Auto route"),
    "autoRun": MessageLookupByLibrary.simpleMessage("Auto run"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Auto run starts the proxy when the app opens.",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Auto-set system DNS",
    ),
    "autoSwitchNotice": MessageLookupByLibrary.simpleMessage(
      "Line switch alerts",
    ),
    "autoSwitchNoticeBody": m4,
    "autoSwitchNoticeDescription": MessageLookupByLibrary.simpleMessage(
      "Show a light tip when an automatic group switches lines.",
    ),
    "autoSwitchNoticeFailedBody": m5,
    "autoSwitchNoticeTimeoutBody": m6,
    "autoSwitchNoticeTitle": m7,
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto-update interval",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "backgroundAurora": MessageLookupByLibrary.simpleMessage("Aurora"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage("Background blur"),
    "backgroundCustomImage": MessageLookupByLibrary.simpleMessage(
      "Custom image",
    ),
    "backgroundDusk": MessageLookupByLibrary.simpleMessage("Dusk"),
    "backgroundGlobe": MessageLookupByLibrary.simpleMessage("Globe"),
    "backgroundGold": MessageLookupByLibrary.simpleMessage("Warm gold"),
    "backgroundHalo": MessageLookupByLibrary.simpleMessage("Halo"),
    "backgroundMist": MessageLookupByLibrary.simpleMessage("Morning mist"),
    "backgroundMountains": MessageLookupByLibrary.simpleMessage("Mountains"),
    "backgroundNebula": MessageLookupByLibrary.simpleMessage("Nebula"),
    "backgroundOrbit": MessageLookupByLibrary.simpleMessage("Orbit"),
    "backgroundOverlay": MessageLookupByLibrary.simpleMessage(
      "Overlay strength",
    ),
    "backgroundOverlayLight": MessageLookupByLibrary.simpleMessage("Light"),
    "backgroundOverlayStrong": MessageLookupByLibrary.simpleMessage("Strong"),
    "backgroundPlanet": MessageLookupByLibrary.simpleMessage("Planet"),
    "backgroundResidentialCheck": MessageLookupByLibrary.simpleMessage(
      "Background residential check",
    ),
    "backgroundResidentialCheckDescription": MessageLookupByLibrary.simpleMessage(
      "Check the current residential exit every 10 minutes in the background. Uses a small amount of residential data.",
    ),
    "backgroundSolid": MessageLookupByLibrary.simpleMessage("Solid color"),
    "backgroundStarfield": MessageLookupByLibrary.simpleMessage("Starfield"),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Backup and restore",
    ),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "This backup comes from a newer version of the app. Update the app before restoring it",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup successful"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Basic info"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Basic strategies"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Batch import"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage(
      "One item per line",
    ),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "One link per line",
    ),
    "batchPreviewTip": m8,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "One URL per line",
    ),
    "betaChannel": MessageLookupByLibrary.simpleMessage("Join the beta"),
    "betaChannelConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Beta versions may be less stable. You can leave at any time by turning off Join the beta; after that, you will receive stable updates only.",
    ),
    "betaChannelConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Join the beta",
    ),
    "betaChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Try new features early; you can leave at any time, though they may be less stable.",
    ),
    "betaReleaseTitle": MessageLookupByLibrary.simpleMessage(
      "Beta update available",
    ),
    "binaryData": MessageLookupByLibrary.simpleMessage("Binary data"),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "bindCodeHint": MessageLookupByLibrary.simpleMessage("e.g. ABCD-EFGH"),
    "bindCodeInvalidError": MessageLookupByLibrary.simpleMessage(
      "Invalid or expired binding code. Please get a new one in the panel.",
    ),
    "bindDevice": MessageLookupByLibrary.simpleMessage("Bind this device"),
    "bindDeviceLimitError": m9,
    "bindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Device bound successfully",
    ),
    "bindExistingNeedsUnbindError": MessageLookupByLibrary.simpleMessage(
      "This device is already bound. Unbind the current device first, check your network, and try again.",
    ),
    "bindFromQrImage": MessageLookupByLibrary.simpleMessage(
      "Choose a QR code image",
    ),
    "bindNetworkError": MessageLookupByLibrary.simpleMessage(
      "Network error. Please check your connection and try again.",
    ),
    "bindRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Too many attempts. Please try again later.",
    ),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist mode"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("Block QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("Body rewrite"),
    "brandName": MessageLookupByLibrary.simpleMessage("Tianji Cloud"),
    "brightness": MessageLookupByLibrary.simpleMessage("Brightness"),
    "businessAccentColor": MessageLookupByLibrary.simpleMessage("Accent color"),
    "businessAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "businessActivity": MessageLookupByLibrary.simpleMessage("Activity"),
    "businessActivityConnectionsEmpty": MessageLookupByLibrary.simpleMessage(
      "Live connections will appear here after you connect.",
    ),
    "businessActivityDesc": MessageLookupByLibrary.simpleMessage(
      "Runtime logs, connections, DNS queries",
    ),
    "businessAdvancedFootnote": MessageLookupByLibrary.simpleMessage(
      "No changes are usually needed. A wrong value can break connectivity; defaults can be restored here at any time.",
    ),
    "businessAiServiceLabel": MessageLookupByLibrary.simpleMessage(
      "AI services",
    ),
    "businessAiServices": MessageLookupByLibrary.simpleMessage(
      "ChatGPT · Claude",
    ),
    "businessAllLines": MessageLookupByLibrary.simpleMessage("All lines"),
    "businessAllowBypassDescription": MessageLookupByLibrary.simpleMessage(
      "Allow selected apps to connect outside the VPN.",
    ),
    "businessAppProxyTitle": MessageLookupByLibrary.simpleMessage(
      "Per-app proxy",
    ),
    "businessAuthorizeTun": MessageLookupByLibrary.simpleMessage(
      "Authorize virtual adapter",
    ),
    "businessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Run in the background after signing in to Windows",
    ),
    "businessAutoLaunchTitle": MessageLookupByLibrary.simpleMessage(
      "Launch at startup",
    ),
    "businessAutoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Use the previous line and mode",
    ),
    "businessAutoRunTitle": MessageLookupByLibrary.simpleMessage(
      "Connect on launch",
    ),
    "businessAutoTest": MessageLookupByLibrary.simpleMessage("Automatic test"),
    "businessBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Save your profiles and app settings to a backup file.",
    ),
    "businessBackupNow": MessageLookupByLibrary.simpleMessage("Back up now"),
    "businessCards": MessageLookupByLibrary.simpleMessage("Cards"),
    "businessChangeLine": MessageLookupByLibrary.simpleMessage("Change line"),
    "businessCheckedAt": m10,
    "businessChooseLine": MessageLookupByLibrary.simpleMessage("Change line"),
    "businessClickToConnect": MessageLookupByLibrary.simpleMessage(
      "Click to connect",
    ),
    "businessClientVersion": MessageLookupByLibrary.simpleMessage(
      "Client version",
    ),
    "businessClientVersionDesc": MessageLookupByLibrary.simpleMessage(
      "Currently installed client version",
    ),
    "businessCloseAllConnections": MessageLookupByLibrary.simpleMessage(
      "Close all",
    ),
    "businessCloseWindow": MessageLookupByLibrary.simpleMessage(
      "When closing the window",
    ),
    "businessConfigCount": m11,
    "businessConnectVia": m12,
    "businessConnectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "Connected · Click to disconnect",
    ),
    "businessContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contact support",
    ),
    "businessCopyErrorInfo": MessageLookupByLibrary.simpleMessage(
      "Copy error info",
    ),
    "businessCurrent": MessageLookupByLibrary.simpleMessage("Current"),
    "businessCurrentLine": MessageLookupByLibrary.simpleMessage("Current line"),
    "businessCurrentLineState": m13,
    "businessCurrentNode": MessageLookupByLibrary.simpleMessage("Current node"),
    "businessDashboardEditorHint": MessageLookupByLibrary.simpleMessage(
      "Drag to reorder cards. Connection and outbound mode stay at the top.",
    ),
    "businessDatacenter": MessageLookupByLibrary.simpleMessage("Datacenter"),
    "businessDelayTestShort": MessageLookupByLibrary.simpleMessage(
      "Test speed",
    ),
    "businessDelayTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "businessDeleteSubscriptionConfirm": MessageLookupByLibrary.simpleMessage(
      "Delete the current subscription?",
    ),
    "businessDetectedAt": MessageLookupByLibrary.simpleMessage("checked"),
    "businessDeveloperOptionsDescription": MessageLookupByLibrary.simpleMessage(
      "These options help diagnose problems. Most people do not need to change them.",
    ),
    "businessDeveloperOptionsTitle": MessageLookupByLibrary.simpleMessage(
      "Developer options",
    ),
    "businessDisclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "Agree and continue",
    ),
    "businessDisclaimerAndPrivacy": MessageLookupByLibrary.simpleMessage(
      "Disclaimer and privacy",
    ),
    "businessDisclaimerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Shown once on first launch",
    ),
    "businessDisclaimerTitle": MessageLookupByLibrary.simpleMessage(
      "Please read before use",
    ),
    "businessDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "businessDnsFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "businessDnsProxyResolved": MessageLookupByLibrary.simpleMessage(
      "Proxy resolved",
    ),
    "businessDnsSucceeded": MessageLookupByLibrary.simpleMessage("Success"),
    "businessEnableRules": MessageLookupByLibrary.simpleMessage(
      "Enable smart routing",
    ),
    "businessErrorSolutions": MessageLookupByLibrary.simpleMessage(
      "Try these steps",
    ),
    "businessErrorStepChangePort": MessageLookupByLibrary.simpleMessage(
      "Change the port in Settings → Inbound and ports",
    ),
    "businessErrorStepClosePort": MessageLookupByLibrary.simpleMessage(
      "Close the program using port 7890, then reopen TianjiCloud",
    ),
    "businessEveryHours": m14,
    "businessExitAnomaly": MessageLookupByLibrary.simpleMessage(
      "Line anomaly. Contact support.",
    ),
    "businessExitCheckPassed": MessageLookupByLibrary.simpleMessage(
      "Exit check passed",
    ),
    "businessExitCountryMismatch": m15,
    "businessExitKindMismatch": MessageLookupByLibrary.simpleMessage(
      "The exit type does not match the selected line",
    ),
    "businessExitMismatchNotice": m16,
    "businessExitProbeDescription": MessageLookupByLibrary.simpleMessage(
      "The exit check returned no result. The proxy may still be working. Retry or run diagnostics to see why.",
    ),
    "businessExitProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unable to confirm exit for now",
    ),
    "businessExitVerified": MessageLookupByLibrary.simpleMessage(
      "Connected · Exit verified",
    ),
    "businessExitVerifiedDetail": m17,
    "businessExitVerifiedShort": MessageLookupByLibrary.simpleMessage(
      "Exit verified",
    ),
    "businessExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Plan expired. Restores right after renewal.",
    ),
    "businessExpiryDate": m18,
    "businessExpiryDateLabel": MessageLookupByLibrary.simpleMessage(
      "Expiry date",
    ),
    "businessFollowSystem": MessageLookupByLibrary.simpleMessage(
      "Follow system",
    ),
    "businessGeoEveryDay": MessageLookupByLibrary.simpleMessage("Daily"),
    "businessGeoEveryHours": m19,
    "businessGroupHeader": MessageLookupByLibrary.simpleMessage("Groups"),
    "businessGroupLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "businessHelp": MessageLookupByLibrary.simpleMessage("Help"),
    "businessHome": MessageLookupByLibrary.simpleMessage("Home"),
    "businessHotkeyHint": MessageLookupByLibrary.simpleMessage(
      "Select a row to set or change its shortcut",
    ),
    "businessImportAgain": MessageLookupByLibrary.simpleMessage("Import again"),
    "businessImportRenew": MessageLookupByLibrary.simpleMessage("Renew"),
    "businessInstalled": MessageLookupByLibrary.simpleMessage("Installed"),
    "businessIntercept": MessageLookupByLibrary.simpleMessage("Intercept"),
    "businessKernelRestart": MessageLookupByLibrary.simpleMessage(
      "Restart core",
    ),
    "businessKernelStartFailed": MessageLookupByLibrary.simpleMessage(
      "Tianji service couldn\'t start",
    ),
    "businessKernelUptime": MessageLookupByLibrary.simpleMessage(
      "Running time",
    ),
    "businessLegal": MessageLookupByLibrary.simpleMessage("Legal"),
    "businessLineColumnsAuto": MessageLookupByLibrary.simpleMessage("Auto"),
    "businessLineColumnsOne": MessageLookupByLibrary.simpleMessage("1 column"),
    "businessLineColumnsThree": MessageLookupByLibrary.simpleMessage(
      "3 columns",
    ),
    "businessLineColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "Columns per row",
    ),
    "businessLineColumnsTwo": MessageLookupByLibrary.simpleMessage("2 columns"),
    "businessLineCount": MessageLookupByLibrary.simpleMessage("lines"),
    "businessLineFailed": MessageLookupByLibrary.simpleMessage(
      "Could not finish switching lines. Retry.",
    ),
    "businessLineGroupOrder": MessageLookupByLibrary.simpleMessage(
      "Reorder groups",
    ),
    "businessLineGroupOrderHint": MessageLookupByLibrary.simpleMessage(
      "Drag handles to customize the order of top group tabs.",
    ),
    "businessLineLayoutTitle": MessageLookupByLibrary.simpleMessage(
      "Display layout",
    ),
    "businessLineSelectionHint": MessageLookupByLibrary.simpleMessage(
      "Your chosen line is checked automatically.",
    ),
    "businessLineSelectionHintShort": MessageLookupByLibrary.simpleMessage(
      "Your chosen line is checked automatically.",
    ),
    "businessLineTitle": MessageLookupByLibrary.simpleMessage("Default line"),
    "businessLines": MessageLookupByLibrary.simpleMessage("Lines"),
    "businessLinesEmpty": MessageLookupByLibrary.simpleMessage(
      "No lines loaded yet. Check your subscription.",
    ),
    "businessLinesLoading": MessageLookupByLibrary.simpleMessage(
      "Loading available lines…",
    ),
    "businessLocalDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Printers, NAS, and other local devices bypass the proxy",
    ),
    "businessLocalDirectDescMobile": MessageLookupByLibrary.simpleMessage(
      "Printers, NAS and similar skip the proxy",
    ),
    "businessLocalExport": MessageLookupByLibrary.simpleMessage(
      "Export to local file",
    ),
    "businessLocalPorts": MessageLookupByLibrary.simpleMessage("Local ports"),
    "businessLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "businessLockedExit": MessageLookupByLibrary.simpleMessage("Exit locked"),
    "businessMainlandDirect": MessageLookupByLibrary.simpleMessage(
      "Mainland direct",
    ),
    "businessManage": MessageLookupByLibrary.simpleMessage("Manage"),
    "businessManualSelect": MessageLookupByLibrary.simpleMessage(
      "Manual selection",
    ),
    "businessMine": MessageLookupByLibrary.simpleMessage("Me"),
    "businessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "The tray icon always shows connection status",
    ),
    "businessMinimizeToTray": MessageLookupByLibrary.simpleMessage(
      "Minimize to tray",
    ),
    "businessMitmWarning": MessageLookupByLibrary.simpleMessage(
      "MITM decrypts HTTPS traffic for matching domains. Enable it only for modules you trust.",
    ),
    "businessMonthTraffic": MessageLookupByLibrary.simpleMessage(
      "This device traffic",
    ),
    "businessMonthUsed": MessageLookupByLibrary.simpleMessage(
      "Used this month",
    ),
    "businessMoreAppearance": MessageLookupByLibrary.simpleMessage(
      "More appearance options",
    ),
    "businessMultiplier": m20,
    "businessNetworkStack": MessageLookupByLibrary.simpleMessage(
      "Network stack",
    ),
    "businessNoExitInfo": MessageLookupByLibrary.simpleMessage("No exit data"),
    "businessNoSubscription": MessageLookupByLibrary.simpleMessage(
      "No device bound yet",
    ),
    "businessNotConnected": MessageLookupByLibrary.simpleMessage(
      "Not connected",
    ),
    "businessNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "businessNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "businessOnDemandConnection": MessageLookupByLibrary.simpleMessage(
      "On-demand connection",
    ),
    "businessOnDemandConnectionDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect automatically when the chosen Wi-Fi is connected",
    ),
    "businessOnDemandEmpty": MessageLookupByLibrary.simpleMessage(
      "Add a Wi-Fi network to pause the app when you connect to it.",
    ),
    "businessOnboardingFactDashboard": MessageLookupByLibrary.simpleMessage(
      "View connection statistics on the dashboard",
    ),
    "businessOnboardingFactImport": MessageLookupByLibrary.simpleMessage(
      "Add a device to get your routes",
    ),
    "businessOnboardingFactStatus": MessageLookupByLibrary.simpleMessage(
      "Check line connection status",
    ),
    "businessOnboardingFailedChangeLink": MessageLookupByLibrary.simpleMessage(
      "Use a different subscription link",
    ),
    "businessOnboardingFailedDays": m21,
    "businessOnboardingFailedExpiredDescription": m22,
    "businessOnboardingFailedExpiredTitle":
        MessageLookupByLibrary.simpleMessage("This subscription has expired"),
    "businessOnboardingFailedPackage": MessageLookupByLibrary.simpleMessage(
      "Plan",
    ),
    "businessOnboardingFailedPastedUrl": MessageLookupByLibrary.simpleMessage(
      "The link you pasted",
    ),
    "businessOnboardingFailedRenew": MessageLookupByLibrary.simpleMessage(
      "Renew now",
    ),
    "businessOnboardingFailedRetainedConfig": MessageLookupByLibrary.simpleMessage(
      "Your previous configuration is saved, and the client can continue to work.",
    ),
    "businessOnboardingFailedRetry": MessageLookupByLibrary.simpleMessage(
      "Revalidate",
    ),
    "businessOnboardingFailedStatus": MessageLookupByLibrary.simpleMessage(
      "Status",
    ),
    "businessOnboardingFailedStep": m23,
    "businessOnboardingHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Connect to Tianji Cloud in three steps",
    ),
    "businessOnboardingImportConnect": MessageLookupByLibrary.simpleMessage(
      "Import and connect",
    ),
    "businessOnboardingScanFile": MessageLookupByLibrary.simpleMessage(
      "Scan QR code / choose file",
    ),
    "businessOnboardingUrlHint": MessageLookupByLibrary.simpleMessage(
      "Paste a Tianji Cloud subscription link",
    ),
    "businessOnboardingUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "businessOpenSource": MessageLookupByLibrary.simpleMessage(
      "Open-source licenses",
    ),
    "businessOpenSourceDescription": MessageLookupByLibrary.simpleMessage(
      "Based on FlClash · GPL-3.0",
    ),
    "businessOpenSourceProjects": MessageLookupByLibrary.simpleMessage(
      "Project · Core · FlClash",
    ),
    "businessOrdinaryWebExit": MessageLookupByLibrary.simpleMessage(
      "Ordinary web exit",
    ),
    "businessOutboundLabel": MessageLookupByLibrary.simpleMessage("Outbound"),
    "businessOverrideSettings": MessageLookupByLibrary.simpleMessage(
      "Subscription overrides",
    ),
    "businessPersonalizationTitle": MessageLookupByLibrary.simpleMessage(
      "Appearance and personalization",
    ),
    "businessPortConflictTip": MessageLookupByLibrary.simpleMessage(
      "Port 7890 is occupied by another program, so TianjiCloud can\'t listen on it. Your network settings haven\'t been changed; you can continue browsing normally.",
    ),
    "businessPrivacyTerms": MessageLookupByLibrary.simpleMessage(
      "Privacy policy · Terms of service",
    ),
    "businessProfileAddAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto-update",
    ),
    "businessProfileAddClipboardRecognized":
        MessageLookupByLibrary.simpleMessage(
          "Tianji Cloud subscription link detected in the clipboard.",
        ),
    "businessProfileAddCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Add rules to an existing subscription",
    ),
    "businessProfileAddCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Custom configuration",
    ),
    "businessProfileAddFileDescription": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "businessProfileAddFileTitle": MessageLookupByLibrary.simpleMessage(
      "Local file",
    ),
    "businessProfileAddLinkDescription": MessageLookupByLibrary.simpleMessage(
      "Copy from the user panel",
    ),
    "businessProfileAddLinkTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "businessProfileAddMoreOptions": MessageLookupByLibrary.simpleMessage(
      "More options",
    ),
    "businessProfileAddNameHint": MessageLookupByLibrary.simpleMessage(
      "Leave blank to use the plan name in the subscription",
    ),
    "businessProfileAddNameLabel": MessageLookupByLibrary.simpleMessage(
      "Name (optional)",
    ),
    "businessProfileAddSubmit": MessageLookupByLibrary.simpleMessage(
      "Import and verify",
    ),
    "businessProfileAddTitle": MessageLookupByLibrary.simpleMessage(
      "Add subscription",
    ),
    "businessProfileAddUrlHint": MessageLookupByLibrary.simpleMessage(
      "Paste subscription link",
    ),
    "businessProfileAddUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "businessProfileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "The import is validated first. A parsing failure will not replace the active profile.",
    ),
    "businessProfileEditDelete": MessageLookupByLibrary.simpleMessage(
      "Delete this subscription",
    ),
    "businessProfileEditDeleteDescription": MessageLookupByLibrary.simpleMessage(
      "Only removes this local configuration. Your Tianji Cloud account and plan are unaffected.",
    ),
    "businessProfileEditDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete subscription",
    ),
    "businessProfileEditExpire": MessageLookupByLibrary.simpleMessage(
      "Expires",
    ),
    "businessProfileEditExtendDescription":
        MessageLookupByLibrary.simpleMessage("Overrides enabled: "),
    "businessProfileEditExtendSuffix": MessageLookupByLibrary.simpleMessage(
      " items",
    ),
    "businessProfileEditExtensionTitle": MessageLookupByLibrary.simpleMessage(
      "Overrides & scripts",
    ),
    "businessProfileEditGroupCountSuffix": MessageLookupByLibrary.simpleMessage(
      " groups",
    ),
    "businessProfileEditHide": MessageLookupByLibrary.simpleMessage("Hide"),
    "businessProfileEditLineCountSeparator":
        MessageLookupByLibrary.simpleMessage(" · "),
    "businessProfileEditLineLabel": MessageLookupByLibrary.simpleMessage(
      "Lines",
    ),
    "businessProfileEditManage": MessageLookupByLibrary.simpleMessage("Manage"),
    "businessProfileEditOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "businessProfileEditPlan": MessageLookupByLibrary.simpleMessage("Plan"),
    "businessProfileEditPreviewDescription":
        MessageLookupByLibrary.simpleMessage(
          "Read-only preview. Use custom configuration to make changes.",
        ),
    "businessProfileEditPrivacy": MessageLookupByLibrary.simpleMessage(
      "This link contains a personal token. Do not share it.",
    ),
    "businessProfileEditRawTitle": MessageLookupByLibrary.simpleMessage(
      "View raw configuration",
    ),
    "businessProfileEditRenew": MessageLookupByLibrary.simpleMessage(
      "Renew / upgrade",
    ),
    "businessProfileEditShow": MessageLookupByLibrary.simpleMessage("Show"),
    "businessProfileEditSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "Plan details",
    ),
    "businessProfileEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit subscription",
    ),
    "businessProfilesSortDescription": MessageLookupByLibrary.simpleMessage(
      "Drag to change order. Earlier subscriptions appear first in the dashboard and tray.",
    ),
    "businessProfilesSortTitle": MessageLookupByLibrary.simpleMessage(
      "Reorder subscriptions",
    ),
    "businessProvidersTitle": MessageLookupByLibrary.simpleMessage(
      "Proxy sets and rule sets",
    ),
    "businessProxyCardDensity": MessageLookupByLibrary.simpleMessage(
      "Proxy card density",
    ),
    "businessProxyCheckedGroup": m24,
    "businessProxyDnsRemote": MessageLookupByLibrary.simpleMessage(
      "Proxy traffic domains are resolved by the route",
    ),
    "businessProxyIcons": MessageLookupByLibrary.simpleMessage("Proxy icons"),
    "businessProxyNextConnection": MessageLookupByLibrary.simpleMessage(
      "Changes take effect on the next connection",
    ),
    "businessProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Proxy sets",
    ),
    "businessProxyReconnect": MessageLookupByLibrary.simpleMessage(
      "Reconnect now",
    ),
    "businessProxySearchHint": MessageLookupByLibrary.simpleMessage(
      "Search apps",
    ),
    "businessProxySelectedBypass": MessageLookupByLibrary.simpleMessage(
      "Bypass proxy for checked apps",
    ),
    "businessProxySelectedCount": m25,
    "businessProxySelectedOnly": MessageLookupByLibrary.simpleMessage(
      "Only proxy checked apps",
    ),
    "businessProxyTraffic": MessageLookupByLibrary.simpleMessage("Proxy"),
    "businessProxyUncheckedGroup": MessageLookupByLibrary.simpleMessage(
      "Not checked",
    ),
    "businessRecheck": MessageLookupByLibrary.simpleMessage("Verify again"),
    "businessRegionAT": MessageLookupByLibrary.simpleMessage("Austria"),
    "businessRegionAU": MessageLookupByLibrary.simpleMessage("Australia"),
    "businessRegionBE": MessageLookupByLibrary.simpleMessage("Belgium"),
    "businessRegionBR": MessageLookupByLibrary.simpleMessage("Brazil"),
    "businessRegionCA": MessageLookupByLibrary.simpleMessage("Canada"),
    "businessRegionCO": MessageLookupByLibrary.simpleMessage("Colombia"),
    "businessRegionCZ": MessageLookupByLibrary.simpleMessage("Czechia"),
    "businessRegionDE": MessageLookupByLibrary.simpleMessage("Germany"),
    "businessRegionFR": MessageLookupByLibrary.simpleMessage("France"),
    "businessRegionGB": MessageLookupByLibrary.simpleMessage("United Kingdom"),
    "businessRegionHK": MessageLookupByLibrary.simpleMessage("Hong Kong"),
    "businessRegionIT": MessageLookupByLibrary.simpleMessage("Italy"),
    "businessRegionJP": MessageLookupByLibrary.simpleMessage("Japan"),
    "businessRegionKR": MessageLookupByLibrary.simpleMessage("South Korea"),
    "businessRegionLocalDns": MessageLookupByLibrary.simpleMessage(
      "Mainland domains are resolved locally",
    ),
    "businessRegionRO": MessageLookupByLibrary.simpleMessage("Romania"),
    "businessRegionSE": MessageLookupByLibrary.simpleMessage("Sweden"),
    "businessRegionSG": MessageLookupByLibrary.simpleMessage("Singapore"),
    "businessRegionTW": MessageLookupByLibrary.simpleMessage("Taiwan"),
    "businessRegionUS": MessageLookupByLibrary.simpleMessage("United States"),
    "businessRemainingLabel": MessageLookupByLibrary.simpleMessage("Remaining"),
    "businessReplace": MessageLookupByLibrary.simpleMessage("Replace"),
    "businessResidential": MessageLookupByLibrary.simpleMessage("Residential"),
    "businessResidentialBroadband": MessageLookupByLibrary.simpleMessage(
      "Residential broadband",
    ),
    "businessResidentialCheckDesc": MessageLookupByLibrary.simpleMessage(
      "Warn when the residential exit is abnormal",
    ),
    "businessResidentialLockedHint": m26,
    "businessResidentialModeTitle": MessageLookupByLibrary.simpleMessage(
      "Residential exit mode",
    ),
    "businessResidentialShort": MessageLookupByLibrary.simpleMessage(
      "Residential",
    ),
    "businessRestoreAction": MessageLookupByLibrary.simpleMessage("Restore…"),
    "businessRestoreFromFileWebDav": MessageLookupByLibrary.simpleMessage(
      "Restore from file or WebDAV",
    ),
    "businessRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "Only the default line changes; other routing stays the same.",
    ),
    "businessRuleModeRequired": MessageLookupByLibrary.simpleMessage(
      "Smart routing is not active. This default line is not currently in effect.",
    ),
    "businessRuleProviders": MessageLookupByLibrary.simpleMessage("Rule sets"),
    "businessScanPrompt": MessageLookupByLibrary.simpleMessage(
      "Place the binding QR code inside the frame",
    ),
    "businessSearchEscClose": MessageLookupByLibrary.simpleMessage(
      "Esc to close",
    ),
    "businessSearchFilterHint": MessageLookupByLibrary.simpleMessage(
      "Only lines matching a name or region are shown",
    ),
    "businessSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search line name or region",
    ),
    "businessSearchNoMatchHint": MessageLookupByLibrary.simpleMessage(
      "Try another keyword, such as a region or a line name",
    ),
    "businessSearchResultCount": m27,
    "businessSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "businessSelectionStale": MessageLookupByLibrary.simpleMessage(
      "The subscription or mode changed. Reopen line selection.",
    ),
    "businessSettingsAboutAndUpdate": MessageLookupByLibrary.simpleMessage(
      "About & Updates",
    ),
    "businessSettingsAdvanced": MessageLookupByLibrary.simpleMessage(
      "Advanced",
    ),
    "businessSettingsAdvancedSummary": MessageLookupByLibrary.simpleMessage(
      "Connection, rules and overrides, network activity",
    ),
    "businessSettingsAppearance": MessageLookupByLibrary.simpleMessage(
      "Appearance",
    ),
    "businessSettingsBehavior": MessageLookupByLibrary.simpleMessage(
      "Behavior",
    ),
    "businessSettingsChannelBeta": MessageLookupByLibrary.simpleMessage(
      "Beta channel",
    ),
    "businessSettingsChannelStable": MessageLookupByLibrary.simpleMessage(
      "Stable channel",
    ),
    "businessSettingsCommon": MessageLookupByLibrary.simpleMessage("Common"),
    "businessSettingsGeneralSummary": MessageLookupByLibrary.simpleMessage(
      "Language, reminders, privacy",
    ),
    "businessSettingsGeoData": MessageLookupByLibrary.simpleMessage("Geo data"),
    "businessSettingsGeoDataDesc": MessageLookupByLibrary.simpleMessage(
      "Auto update",
    ),
    "businessSettingsHotkeys": MessageLookupByLibrary.simpleMessage(
      "Shortcuts",
    ),
    "businessSettingsIcons": MessageLookupByLibrary.simpleMessage("Icons"),
    "businessSettingsInboundPorts": MessageLookupByLibrary.simpleMessage(
      "Inbound and ports",
    ),
    "businessSettingsInboundPortsDesc": MessageLookupByLibrary.simpleMessage(
      "Ports, LAN proxy, external controller, authentication",
    ),
    "businessSettingsKernelOptions": MessageLookupByLibrary.simpleMessage(
      "Core options",
    ),
    "businessSettingsKernelOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "Test URL, unified delay, TCP concurrency, Hosts",
    ),
    "businessSettingsNetworkAdvanced": MessageLookupByLibrary.simpleMessage(
      "Network (advanced)",
    ),
    "businessSettingsNetworkSummary": MessageLookupByLibrary.simpleMessage(
      "IPv6, LAN direct, residential check",
    ),
    "businessSettingsOther": MessageLookupByLibrary.simpleMessage("Other"),
    "businessSettingsPrivacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "businessSettingsReminders": MessageLookupByLibrary.simpleMessage(
      "Reminders",
    ),
    "businessSettingsRules": MessageLookupByLibrary.simpleMessage(
      "Rules and overrides",
    ),
    "businessSettingsRulesAndKernel": MessageLookupByLibrary.simpleMessage(
      "Rules and core",
    ),
    "businessSettingsRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Added rules, scripts, rule sets, filters, proxies",
    ),
    "businessSettingsStartup": MessageLookupByLibrary.simpleMessage("Startup"),
    "businessSettingsStartupWindow": MessageLookupByLibrary.simpleMessage(
      "Startup and window",
    ),
    "businessSettingsTroubleshoot": MessageLookupByLibrary.simpleMessage(
      "Troubleshooting",
    ),
    "businessSettingsTroubleshootAndSystem":
        MessageLookupByLibrary.simpleMessage("Troubleshooting and system"),
    "businessSettingsTun": MessageLookupByLibrary.simpleMessage(
      "Virtual adapter settings",
    ),
    "businessSettingsTunDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Network stack, outbound adapter, MTU, routes",
    ),
    "businessSettingsTunDescMobile": MessageLookupByLibrary.simpleMessage(
      "Network stack, MTU, routes",
    ),
    "businessSettingsUpdateSummary": MessageLookupByLibrary.simpleMessage(
      "Beta, auto-update, version",
    ),
    "businessSilentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start without showing the main window",
    ),
    "businessSmartRouting": MessageLookupByLibrary.simpleMessage(
      "Smart routing",
    ),
    "businessSortByDelay": MessageLookupByLibrary.simpleMessage(
      "Sort by delay",
    ),
    "businessSortDefault": MessageLookupByLibrary.simpleMessage(
      "Sort: Default",
    ),
    "businessSortDelay": MessageLookupByLibrary.simpleMessage("Sort: Delay"),
    "businessStartingService": MessageLookupByLibrary.simpleMessage(
      "Starting service…",
    ),
    "businessStatusActive": MessageLookupByLibrary.simpleMessage("Active"),
    "businessStatusExpiringSoon": MessageLookupByLibrary.simpleMessage(
      "Expiring soon",
    ),
    "businessSubscriptionAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Subscription auto-update",
    ),
    "businessSubscriptionAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Refreshes automatically when lines change",
    ),
    "businessSubscriptionDetails": MessageLookupByLibrary.simpleMessage(
      "Subscription details",
    ),
    "businessSubscriptionUpdatedAt": m28,
    "businessSubscriptions": MessageLookupByLibrary.simpleMessage(
      "Subscriptions",
    ),
    "businessSubstitutedCategories": m29,
    "businessSwitchConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Connections that use the proxy briefly reconnect after switching.",
    ),
    "businessSwitchConfirmTitle": m30,
    "businessSwitchMode": MessageLookupByLibrary.simpleMessage("Switch mode"),
    "businessSystemProxyDescription": MessageLookupByLibrary.simpleMessage(
      "Route HTTP traffic through the system proxy.",
    ),
    "businessSystemProxyHttp": MessageLookupByLibrary.simpleMessage(
      "Provide HTTP proxy to apps",
    ),
    "businessSystemProxyTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Only apps that honor the system proxy (browsers, etc.)",
    ),
    "businessTapToConnect": MessageLookupByLibrary.simpleMessage(
      "Tap to connect",
    ),
    "businessTestAll": MessageLookupByLibrary.simpleMessage("Test all"),
    "businessToolsAppearance": MessageLookupByLibrary.simpleMessage(
      "Appearance mode",
    ),
    "businessToolsAppearanceLanguage": MessageLookupByLibrary.simpleMessage(
      "Appearance and language",
    ),
    "businessToolsConnectionRequests": MessageLookupByLibrary.simpleMessage(
      "Connections and requests",
    ),
    "businessToolsGeneral": MessageLookupByLibrary.simpleMessage("General"),
    "businessToolsLocalDirect": MessageLookupByLibrary.simpleMessage(
      "Connect local network devices directly",
    ),
    "businessToolsPerAppProxy": MessageLookupByLibrary.simpleMessage(
      "Per-app proxy",
    ),
    "businessToolsRuntimeLogs": MessageLookupByLibrary.simpleMessage(
      "Runtime logs",
    ),
    "businessToolsSimplifiedChinese": MessageLookupByLibrary.simpleMessage(
      "Simplified Chinese",
    ),
    "businessTrafficNotOnTianji": MessageLookupByLibrary.simpleMessage(
      "Traffic is not using a Tianji route",
    ),
    "businessTrafficPerMonth": m31,
    "businessTrafficScope": MessageLookupByLibrary.simpleMessage(
      "This device only · Not counted toward subscription quota",
    ),
    "businessTrafficTotal": m32,
    "businessTunCaption": MessageLookupByLibrary.simpleMessage(
      "Route all app traffic",
    ),
    "businessTunDevice": MessageLookupByLibrary.simpleMessage("Adapter name"),
    "businessTunExcludedRoutes": MessageLookupByLibrary.simpleMessage(
      "Excluded routes",
    ),
    "businessTunMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "businessTunRouteCount": MessageLookupByLibrary.simpleMessage("routes"),
    "businessTunStackGvisorDescription": MessageLookupByLibrary.simpleMessage(
      "TCP and UDP use the gVisor userspace network stack",
    ),
    "businessTunStackMipsDescription": MessageLookupByLibrary.simpleMessage(
      "TCP and UDP use the mipstack user-space network stack",
    ),
    "businessTunStackMixed": MessageLookupByLibrary.simpleMessage("Mixed"),
    "businessTunStackMixedDescription": MessageLookupByLibrary.simpleMessage(
      "TCP uses the system stack; UDP uses gVisor for broad compatibility",
    ),
    "businessTunStackSystemDescription": MessageLookupByLibrary.simpleMessage(
      "TCP and UDP use the operating system network stack",
    ),
    "businessTunTakeoverDescription": MessageLookupByLibrary.simpleMessage(
      "The virtual adapter takes over all apps, including terminals, games, and apps that ignore the system proxy. The system service must run as administrator.",
    ),
    "businessTunTakeoverMode": MessageLookupByLibrary.simpleMessage(
      "Traffic takeover",
    ),
    "businessTunTakeoverRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended · All apps go through Tianji Cloud, including games and the command line",
    ),
    "businessTunUnauthorizedTitle": MessageLookupByLibrary.simpleMessage(
      "Virtual adapter not authorized",
    ),
    "businessTypographyLayout": MessageLookupByLibrary.simpleMessage(
      "Text and layout",
    ),
    "businessUnboundDescription": MessageLookupByLibrary.simpleMessage(
      "Your plan, days left and traffic will appear here once bound.",
    ),
    "businessUpdateAvailable": m33,
    "businessUpdateDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "businessUpdateHour1": MessageLookupByLibrary.simpleMessage("Every hour"),
    "businessUpdateHour12": MessageLookupByLibrary.simpleMessage(
      "Every 12 hours",
    ),
    "businessUpdateHour6": MessageLookupByLibrary.simpleMessage(
      "Every 6 hours",
    ),
    "businessUsagePercent": m34,
    "businessVersion": MessageLookupByLibrary.simpleMessage("Version"),
    "businessViewDiagnostics": MessageLookupByLibrary.simpleMessage(
      "View diagnostics",
    ),
    "businessVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "businessVpnPermission": MessageLookupByLibrary.simpleMessage(
      "Allow VPN permission on first connection",
    ),
    "businessWebDavBackup": MessageLookupByLibrary.simpleMessage(
      "WebDAV backup",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass domains"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Bypass domains apply only while the system proxy is on.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Bypass private addresses",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Cache algorithm"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "The cache is corrupted. Clear it?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Cache size"),
    "cacheReleased": MessageLookupByLibrary.simpleMessage("Cache released"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Camera permission required",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Camera unavailable",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Deselect all"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("Can\'t save"),
    "certificate": MessageLookupByLibrary.simpleMessage("Certificate"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Failed to switch proxy; the previous selection has been restored",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Breaking changes",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("New features"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("Bug fixes"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("Performance"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Reverts"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage(
      "Verify TLS certificates",
    ),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "The app is already up to date",
    ),
    "checkUpdateTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Too many update checks. Please try again later",
    ),
    "checkingExit": MessageLookupByLibrary.simpleMessage("Checking exit…"),
    "chooseFile": MessageLookupByLibrary.simpleMessage("Choose file"),
    "cipher": MessageLookupByLibrary.simpleMessage("Cipher"),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear data"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.",
    ),
    "clearDataFailed": m35,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Clear DNS cache"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to clear DNS cache",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Client fingerprint",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Export to clipboard",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from clipboard",
    ),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "No package names found in the clipboard",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t copy to the clipboard. The selection may be too large",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeAllConnections": MessageLookupByLibrary.simpleMessage(
      "Close all connections",
    ),
    "closeConnection": MessageLookupByLibrary.simpleMessage("Close connection"),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Close connections",
    ),
    "cloudBackupAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Settings and preferences sync automatically to Tianji Cloud. Subscription links and keys are never uploaded.",
    ),
    "cloudBackupConflictDesc": MessageLookupByLibrary.simpleMessage(
      "Another device uploaded a newer backup. Choose to overwrite the cloud backup or restore from cloud first.",
    ),
    "cloudBackupConflictTitle": MessageLookupByLibrary.simpleMessage(
      "Newer backup exists in cloud",
    ),
    "cloudBackupNotFound": MessageLookupByLibrary.simpleMessage(
      "No cloud backup found",
    ),
    "cloudBackupNow": MessageLookupByLibrary.simpleMessage("Back up now"),
    "cloudBackupOverwrite": MessageLookupByLibrary.simpleMessage(
      "Overwrite cloud",
    ),
    "cloudBackupRestoreFirst": MessageLookupByLibrary.simpleMessage(
      "Restore first",
    ),
    "cloudBackupRestorePreview": m36,
    "cloudBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Tianji Cloud Backup",
    ),
    "cloudBackupTooLarge": MessageLookupByLibrary.simpleMessage(
      "Backup data exceeds the 256 KiB limit",
    ),
    "cloudRestoreNow": MessageLookupByLibrary.simpleMessage(
      "Restore from cloud",
    ),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Color style"),
    "columns": MessageLookupByLibrary.simpleMessage("Columns"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "compactSidebar": MessageLookupByLibrary.simpleMessage("Compact sidebar"),
    "compatible": MessageLookupByLibrary.simpleMessage("Compatibility mode"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to clear all data?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this proxy group?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to exit the current window?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force crash the core?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Congestion control",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "TCP congestion control",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "TCP congestion control works only with the mips stack.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connectionAddDomainRule": MessageLookupByLibrary.simpleMessage(
      "Add a rule for this domain",
    ),
    "connectionBlockedLabel": MessageLookupByLibrary.simpleMessage("Blocked"),
    "connectionCloseThis": MessageLookupByLibrary.simpleMessage(
      "Close this connection",
    ),
    "connectionGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "connectionLocalDevice": MessageLookupByLibrary.simpleMessage(
      "This device",
    ),
    "connectionMatchedRule": MessageLookupByLibrary.simpleMessage(
      "Matched rule",
    ),
    "connectionProcessPath": MessageLookupByLibrary.simpleMessage(
      "Process path",
    ),
    "connectionSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search domain, app, or rule",
    ),
    "connectionSniffedDomain": MessageLookupByLibrary.simpleMessage(
      "Sniffed domain",
    ),
    "connectionSourceAddress": MessageLookupByLibrary.simpleMessage(
      "Source address",
    ),
    "connectionStartTime": MessageLookupByLibrary.simpleMessage("Start time"),
    "connectionStats": MessageLookupByLibrary.simpleMessage("Connection stats"),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Live connections, recent requests and DNS queries",
    ),
    "connectionSummary": m37,
    "connectionSustained": MessageLookupByLibrary.simpleMessage("Elapsed"),
    "connectionTargetIp": MessageLookupByLibrary.simpleMessage("Target IP"),
    "connectionTrafficPath": MessageLookupByLibrary.simpleMessage(
      "Traffic path",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsAndRequests": MessageLookupByLibrary.simpleMessage(
      "Connections & Requests",
    ),
    "connectionsLiveShort": MessageLookupByLibrary.simpleMessage("Live"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity: "),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Content cannot be empty",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Control global added rules",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("Copy as Base64"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("Copy as cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage("Copy destination"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copy environment variables",
    ),
    "copyHost": MessageLookupByLibrary.simpleMessage("Copy host"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("Copy request"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("Copy response"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage(
      "Copy response body",
    ),
    "copySubscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Copy subscription link",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copied successfully"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreBlockedByPolicyTip": m38,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows Smart App Control blocked TianjiCloudCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start 天机云 again. Smart App Control cannot be turned back on without reinstalling Windows.",
    ),
    "coreRecoveryFailed": m39,
    "coreRecoveryInterrupted": MessageLookupByLibrary.simpleMessage(
      "Connection lost. Recovering automatically…",
    ),
    "coreRecoverySucceeded": MessageLookupByLibrary.simpleMessage(
      "Connection restored",
    ),
    "coreStartupFailure": MessageLookupByLibrary.simpleMessage(
      "Core failed to start",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core status"),
    "coreStopped": MessageLookupByLibrary.simpleMessage("Core stopped"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage(
      "The app lost its connection to the core",
    ),
    "coreStoppedWithReason": m40,
    "country": MessageLookupByLibrary.simpleMessage("Region"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Crash detected"),
    "crashDetectedTip": m41,
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createProfileFromUrlTip": m42,
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation time"),
    "currentExpiry": MessageLookupByLibrary.simpleMessage("Expires"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Holds the start button and can\'t be removed",
    ),
    "currentProfileLabel": MessageLookupByLibrary.simpleMessage("Current"),
    "currentThemeSet": MessageLookupByLibrary.simpleMessage("Current set"),
    "currentUsage": MessageLookupByLibrary.simpleMessage("Current usage"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "customAddProxy": MessageLookupByLibrary.simpleMessage("Add proxy"),
    "customColor": MessageLookupByLibrary.simpleMessage("Custom color"),
    "customEditorPanelEmpty": MessageLookupByLibrary.simpleMessage(
      "Select an item to edit its settings here.",
    ),
    "customGroupMemberSummary": m43,
    "customGroupRuleUsage": m44,
    "customGroupsLabel": MessageLookupByLibrary.simpleMessage("Groups"),
    "customImportDroppedSubRules": m45,
    "customImportFromLink": MessageLookupByLibrary.simpleMessage(
      "Import from link",
    ),
    "customIssueCoreRejected": m46,
    "customIssueDialerLoop": m47,
    "customIssueDuplicateName": m48,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "The name is empty",
    ),
    "customIssueGroupLoop": m49,
    "customIssueInvalidEmptyFallback": m50,
    "customIssueInvalidFilter": m51,
    "customIssueMissingDialer": m52,
    "customIssueMissingProviders": m53,
    "customIssueMissingProxies": m54,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "No proxies or proxy providers are selected, so the core rejects this group",
    ),
    "customIssueReservedName": m55,
    "customIssuesSummary": m56,
    "customPreviewMerged": MessageLookupByLibrary.simpleMessage(
      "Preview merged result",
    ),
    "customProfile": MessageLookupByLibrary.simpleMessage("Custom"),
    "customProvidersAndDialers": MessageLookupByLibrary.simpleMessage(
      "Providers and dialing",
    ),
    "customProxyCardTitle": MessageLookupByLibrary.simpleMessage(
      "Custom proxies",
    ),
    "customProxyGroupUsage": m57,
    "customProxySubscriptionNote": MessageLookupByLibrary.simpleMessage(
      "Proxies from the subscription appear alongside these proxies.",
    ),
    "customProxyUnreferenced": MessageLookupByLibrary.simpleMessage(
      "Not referenced",
    ),
    "customResources": MessageLookupByLibrary.simpleMessage("Custom"),
    "customRoutingAdd": MessageLookupByLibrary.simpleMessage("Add rule"),
    "customRoutingAddTitle": MessageLookupByLibrary.simpleMessage("Add a rule"),
    "customRoutingAppTab": MessageLookupByLibrary.simpleMessage("App"),
    "customRoutingAppsLocal": MessageLookupByLibrary.simpleMessage(
      "Apps · This device",
    ),
    "customRoutingByRegion": MessageLookupByLibrary.simpleMessage(
      "By region (fastest)",
    ),
    "customRoutingChooseExit": m58,
    "customRoutingDescription": MessageLookupByLibrary.simpleMessage(
      "Choose an app or website and its route. Other traffic keeps following your choice on the Lines page. Rules follow your account, so they stay when you switch devices.",
    ),
    "customRoutingDirect": MessageLookupByLibrary.simpleMessage(
      "Bypass proxy (direct)",
    ),
    "customRoutingDomainHelper": MessageLookupByLibrary.simpleMessage(
      "Subdomains apply too (e.g. chat.openai.com).",
    ),
    "customRoutingEffect": m59,
    "customRoutingEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "For example, route ChatGPT through the US and Telegram through Japan; other traffic stays unchanged.",
    ),
    "customRoutingEntryCount": m60,
    "customRoutingEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "Route an app or website through a chosen line",
    ),
    "customRoutingFastestDelay": m61,
    "customRoutingFastestPrefix": MessageLookupByLibrary.simpleMessage(
      "Fastest now: ",
    ),
    "customRoutingFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "Follow global choice",
    ),
    "customRoutingInstalledCount": m62,
    "customRoutingLineCount": m63,
    "customRoutingMore": MessageLookupByLibrary.simpleMessage(
      "More: choose lines / groups / auto-select multiple",
    ),
    "customRoutingNextChooseExit": MessageLookupByLibrary.simpleMessage(
      "Next: choose a line",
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
    "customRoutingSave": MessageLookupByLibrary.simpleMessage("Save rule"),
    "customRoutingSearchAppsHint": MessageLookupByLibrary.simpleMessage(
      "Search apps",
    ),
    "customRoutingServiceTab": MessageLookupByLibrary.simpleMessage(
      "Popular services",
    ),
    "customRoutingServicesHint": MessageLookupByLibrary.simpleMessage(
      "A popular service adds both its app and website.",
    ),
    "customRoutingSitesAccount": MessageLookupByLibrary.simpleMessage(
      "Websites · Synced to account",
    ),
    "customRoutingSitesDescription": MessageLookupByLibrary.simpleMessage(
      "Website rules will sync to your account, so they stay when you change devices.",
    ),
    "customRoutingSitesNotice": MessageLookupByLibrary.simpleMessage(
      "Website rules follow your account, so they also apply on other devices signed in to the same account.",
    ),
    "customRoutingTitle": MessageLookupByLibrary.simpleMessage(
      "Custom routing",
    ),
    "customRoutingTunEnable": MessageLookupByLibrary.simpleMessage("Enable"),
    "customRoutingTunNotice": MessageLookupByLibrary.simpleMessage(
      "App rules need the virtual network interface to be enabled",
    ),
    "customRoutingWebsiteTab": MessageLookupByLibrary.simpleMessage("Website"),
    "customRuleCardTitle": MessageLookupByLibrary.simpleMessage("My rules"),
    "customRulePresets": MessageLookupByLibrary.simpleMessage(
      "Add from presets",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Available to add",
    ),
    "dashboardCardsTitle": MessageLookupByLibrary.simpleMessage(
      "Dashboard cards",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Failed to save the change; it has been rolled back",
    ),
    "daysAgo": m68,
    "daysAgoShort": m69,
    "daysUnit": MessageLookupByLibrary.simpleMessage("days"),
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "Decrypt without local trust",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolves the hostnames of the other DNS servers. Use IP addresses only.",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Default selection",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "defaultTianjiUserAgent": MessageLookupByLibrary.simpleMessage(
      "Default (Tianji Cloud)",
    ),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "The configuration must be a YAML mapping with a name and a type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Delay test"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Delay test timeout",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteLook": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m70,
    "deleteTip": m71,
    "desc": MessageLookupByLibrary.simpleMessage(
      "A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.",
    ),
    "desktopAsnDescription": MessageLookupByLibrary.simpleMessage(
      "Autonomous system database",
    ),
    "desktopFakeIpExplanation": MessageLookupByLibrary.simpleMessage(
      "198.18.0.0/16 is the fake-IP mapping range; real DNS resolution happens at the exit, outside your local ISP.",
    ),
    "desktopGeoIpDescription": MessageLookupByLibrary.simpleMessage(
      "IP location database",
    ),
    "desktopGeoSiteDescription": MessageLookupByLibrary.simpleMessage(
      "Domain category database",
    ),
    "desktopResourceLatest": MessageLookupByLibrary.simpleMessage("Up to date"),
    "desktopResourceUpdateNote": m72,
    "desktopRuleSetDescription": MessageLookupByLibrary.simpleMessage(
      "Delivered by subscription",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IP ASN",
    ),
    "detailRiskFootnote": MessageLookupByLibrary.simpleMessage(
      "A wrong change can break the connection. Edit only with support\'s guidance.",
    ),
    "details": m73,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Relies on a third-party API; for reference only",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagnosticsCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Check your connection and selected line, then retry.",
    ),
    "diagnosticsCheckLine": MessageLookupByLibrary.simpleMessage(
      "Check the selected line and try again.",
    ),
    "diagnosticsChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "diagnosticsDnsFootnote": MessageLookupByLibrary.simpleMessage(
      "Proxy domains are resolved by the line · Mainland domains by the local DNS",
    ),
    "diagnosticsEnableTun": MessageLookupByLibrary.simpleMessage(
      "Enable virtual network adapter",
    ),
    "diagnosticsFailed": MessageLookupByLibrary.simpleMessage("Not passed"),
    "diagnosticsImportSubscription": MessageLookupByLibrary.simpleMessage(
      "Bind this device first.",
    ),
    "diagnosticsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "diagnosticsIpv6Blocked": MessageLookupByLibrary.simpleMessage(
      "IPv6 traffic is taken over by Tianji Cloud; the core has disabled IPv6, so nothing is sent out.",
    ),
    "diagnosticsIpv6Checking": MessageLookupByLibrary.simpleMessage(
      "IPv6 traffic is being checked.",
    ),
    "diagnosticsIpv6Direct": MessageLookupByLibrary.simpleMessage(
      "IPv6 is not taken over by Tianji Cloud and may connect directly.",
    ),
    "diagnosticsIpv6NoNetwork": MessageLookupByLibrary.simpleMessage(
      "This device has no IPv6 network.",
    ),
    "diagnosticsIpv6ProxyOnly": MessageLookupByLibrary.simpleMessage(
      "The system proxy does not capture every app, so IPv6 may go direct. Enable the virtual network adapter.",
    ),
    "diagnosticsIpv6Routed": MessageLookupByLibrary.simpleMessage(
      "IPv6 traffic is taken over by Tianji Cloud and follows the route.",
    ),
    "diagnosticsIpv6Unavailable": MessageLookupByLibrary.simpleMessage(
      "IPv6 network information is unavailable.",
    ),
    "diagnosticsIpv6VpnNotRouted": MessageLookupByLibrary.simpleMessage(
      "The VPN is not taking over IPv6. Turn on IPv6 in Network settings, then reconnect.",
    ),
    "diagnosticsIpv6VpnOff": MessageLookupByLibrary.simpleMessage(
      "The Tianji Cloud VPN is off, so IPv6 may connect directly. Connect the VPN first.",
    ),
    "diagnosticsLineCheck": MessageLookupByLibrary.simpleMessage(
      "Line matches your choice",
    ),
    "diagnosticsPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "diagnosticsRestartService": MessageLookupByLibrary.simpleMessage(
      "Restart the service and try again.",
    ),
    "diagnosticsRunAgain": MessageLookupByLibrary.simpleMessage("Run again"),
    "diagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "Checking each item. This takes about 10 seconds.",
    ),
    "diagnosticsRunningAction": MessageLookupByLibrary.simpleMessage(
      "Diagnosing…",
    ),
    "diagnosticsSelection": MessageLookupByLibrary.simpleMessage(
      "Default route exit verification",
    ),
    "diagnosticsServiceCheck": MessageLookupByLibrary.simpleMessage(
      "Service is running",
    ),
    "diagnosticsStart": MessageLookupByLibrary.simpleMessage("Start"),
    "diagnosticsSubscriptionCheck": MessageLookupByLibrary.simpleMessage(
      "Subscription is available",
    ),
    "diagnosticsSummary": m74,
    "diagnosticsTitle": MessageLookupByLibrary.simpleMessage(
      "One-click diagnostics",
    ),
    "diagnosticsUnavailableNotice": MessageLookupByLibrary.simpleMessage(
      "DNS exit, browser WebRTC and NTP checks are not available.",
    ),
    "diagnosticsUnverified": MessageLookupByLibrary.simpleMessage(
      "Could not check",
    ),
    "diagnosticsWebsiteCheck": MessageLookupByLibrary.simpleMessage(
      "Can websites open",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Dialer proxy"),
    "dialerProxyLoopStopped": m75,
    "dialog": MessageLookupByLibrary.simpleMessage("Dialog"),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolves domains for connections that go direct.",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Disable ICMP forwarding",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "With ICMP forwarding disabled, the virtual adapter answers ping itself, so ping no longer shows the real latency.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Disable TCP keep-alive",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Disable UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Discard the changes?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "Relation to the open-source license",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "I have read and understand this statement",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "To confirm you understand, read the following statement and check the box below:",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm the statement",
    ),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "This statement may be revised in later releases; each release carries the version that applies to it.",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Changes to this statement",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Before using 天机云 (\"the Software\"), please read this statement carefully and make sure you understand it. Tapping \"Agree\" means you have read and understood what follows. If you do not want to continue, tap \"Exit\".",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Limitation of liability",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "Open-source license",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "The Software itself does not provide any proxy server, node, subscription, or network access service, and has no partnership, agency, or guarantee relationship with any provider of such services.",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "The Software does not collect or upload your subscription URLs, node details, configuration content, visited websites, connection records, traffic content, or logs. This data stays on your device and the developers have no access to it.\n\nThe Software only reaches the network when you use a feature that needs it, such as fetching the subscription URL you provided when updating a profile, or contacting GitHub when checking for updates.\n\nThe Software includes no analytics or crash reporting service on any platform.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Data collection and privacy",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Your responsibility",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage(
      "Enter the statement above",
    ),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "Does not match the statement",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "To confirm you understand, enter the following statement in full in the field below:",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage(
      "Restate the statement",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "The Software is an open-source network proxy client built on the Clash.Meta (mihomo) core. It only provides local tooling such as configuration management, rule-based routing, and traffic forwarding.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Nature of the software",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "Third-party content",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software\'s developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage("About use"),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "The Software is provided \"as is\" and \"as available\", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage(
      "No warranty",
    ),
    "disconnectAll": MessageLookupByLibrary.simpleMessage("Disconnect all"),
    "disconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "New version found",
    ),
    "dnsAnswerResults": MessageLookupByLibrary.simpleMessage("Results"),
    "dnsBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "DNS cache cleared",
    ),
    "dnsExit": MessageLookupByLibrary.simpleMessage("DNS exit"),
    "dnsExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "No result available",
    ),
    "dnsHandling": MessageLookupByLibrary.simpleMessage("Handling"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Without this entry, the virtual adapter hijacks every DNS query to port 53 (any:53).",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "dnsIpv4": MessageLookupByLibrary.simpleMessage("IPv4"),
    "dnsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile\'s own setting. Custom profiles set their DNS in their content.",
    ),
    "dnsProxyRoute": MessageLookupByLibrary.simpleMessage("Proxy"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS queries"),
    "dnsResolver": MessageLookupByLibrary.simpleMessage("DNS server"),
    "dnsResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "DNS & Resources",
    ),
    "dnsResponseDomainMissing": MessageLookupByLibrary.simpleMessage(
      "Domain not found",
    ),
    "dnsResponseRefused": MessageLookupByLibrary.simpleMessage(
      "Server refused",
    ),
    "dnsResponseServerError": MessageLookupByLibrary.simpleMessage(
      "Server error",
    ),
    "dnsResponseSuccess": MessageLookupByLibrary.simpleMessage("Name resolved"),
    "dnsRouteDirect": MessageLookupByLibrary.simpleMessage("Domestic direct"),
    "dnsRouteProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "dnsRouteRejected": MessageLookupByLibrary.simpleMessage("Blocked"),
    "dnsRouteResult": MessageLookupByLibrary.simpleMessage("Route result"),
    "dnsUpstream": MessageLookupByLibrary.simpleMessage("Upstream"),
    "docked": MessageLookupByLibrary.simpleMessage("Docked"),
    "domain": MessageLookupByLibrary.simpleMessage("Domain"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Download bandwidth",
    ),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage(
      "Downloading update",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Duration"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("Edit dashboard"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Edit global rules",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Edit proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage("Edit proxy group"),
    "editRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Edit SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Editor unavailable",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Took"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("Empty fallback"),
    "emptyTip": m76,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "enterBindCode": MessageLookupByLibrary.simpleMessage("Enter binding code"),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Error details"),
    "es": MessageLookupByLibrary.simpleMessage("Spanish"),
    "eventAlerts": MessageLookupByLibrary.simpleMessage("Event alerts"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hide from recent tasks"),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Excluded destination ports",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Exclude filter"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Excluded interfaces",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Excluded source ports",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("Exclude SSIDs"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("Excluded user IDs"),
    "existsTip": m77,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage("Exit full screen"),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Exit nodes"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Expected status"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Expiration time"),
    "expiredStatus": MessageLookupByLibrary.simpleMessage("Expired"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage(
      "Export certificate",
    ),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportHar": MessageLookupByLibrary.simpleMessage("Export HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export logs"),
    "exportShort": MessageLookupByLibrary.simpleMessage("Export"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export successful"),
    "exportSupportReport": MessageLookupByLibrary.simpleMessage(
      "Export support report",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Extend"),
    "extendMode": MessageLookupByLibrary.simpleMessage("Extend mode"),
    "extendOverridesScripts": MessageLookupByLibrary.simpleMessage(
      "Extension overrides and scripts",
    ),
    "extendScript": MessageLookupByLibrary.simpleMessage("Extend script"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "External controller",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "The external controller lets you control the core on port 9090.",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "External controller secret",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Extra large"),
    "fade": MessageLookupByLibrary.simpleMessage("Fade"),
    "failedCount": m78,
    "failedItem": m79,
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fake-IP filter"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Fake-IP filter mode",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fake-IP range"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Fake-IP range (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Fake-IP TTL"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Used instead of Nameserver when the fallback filter treats its answer as polluted.",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback filter"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "These domains are resolved by Fallback directly.",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Domains in these GeoSite categories are resolved by Fallback directly.",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "When Nameserver returns an IP in these ranges, the Fallback answer is used.",
    ),
    "feedbackContent": MessageLookupByLibrary.simpleMessage("Details"),
    "feedbackContentHint": MessageLookupByLibrary.simpleMessage(
      "Describe the problem or the feature you would like to see",
    ),
    "feedbackIdea": MessageLookupByLibrary.simpleMessage("Feature suggestion"),
    "feedbackIssue": MessageLookupByLibrary.simpleMessage("Something\'s wrong"),
    "feedbackSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "feedbackSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t submit. Try again later.",
    ),
    "feedbackSuccess": MessageLookupByLibrary.simpleMessage(
      "Received. We\'ll get back to you soon.",
    ),
    "feedbackSuccessDesc": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply.",
    ),
    "feedbackSuccessDescWithLog": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply. Logs were uploaded too.",
    ),
    "feedbackTextInvalid": MessageLookupByLibrary.simpleMessage(
      "The text is invalid or too long. Please adjust it and try again.",
    ),
    "feedbackTextRequired": MessageLookupByLibrary.simpleMessage(
      "Enter your feedback.",
    ),
    "feedbackTitle": MessageLookupByLibrary.simpleMessage(
      "Feedback & suggestions",
    ),
    "feedbackTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Too many submissions. Try again later.",
    ),
    "feedbackTooFrequentMinutes": m80,
    "feedbackType": MessageLookupByLibrary.simpleMessage("Type"),
    "feedbackUnavailable": MessageLookupByLibrary.simpleMessage(
      "Can\'t submit right now. Try again later.",
    ),
    "feedbackUploadLogs": MessageLookupByLibrary.simpleMessage(
      "Also upload logs",
    ),
    "feedbackUploadLogsDesc": MessageLookupByLibrary.simpleMessage(
      "Logs help us find the cause",
    ),
    "feedbackViewReply": MessageLookupByLibrary.simpleMessage("View reply"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "The file has been modified. Save the changes?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filter"),
    "filters": MessageLookupByLibrary.simpleMessage("Filters"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "floating": MessageLookupByLibrary.simpleMessage("Floating"),
    "followProfile": MessageLookupByLibrary.simpleMessage("Follow profile"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Follow system"),
    "followSystemAccent": MessageLookupByLibrary.simpleMessage(
      "Follow system accent color",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Font family"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Size"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping also sniffs connections whose domain came from a DNS mapping.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Force domains"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Force domains are sniffed too; other connections that already have a domain are left alone.",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force restart the core?",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("French"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Entries added here replace the setting of every profile; anything not added keeps the profile\'s own setting, or the core default when the profile has none.",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage(
      "Generate certificate",
    ),
    "geoDataTitle": MessageLookupByLibrary.simpleMessage("Geo data"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m81,
    "geoUpdated": m82,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo low-memory mode",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Download"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Go to added rules configuration",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Go to script configuration",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Grid"),
    "groupBy": MessageLookupByLibrary.simpleMessage("Group by"),
    "groupCount": m83,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("groups"),
    "groupTimeoutCount": m84,
    "groupTypeAutomatic": MessageLookupByLibrary.simpleMessage(
      "Automatic selection",
    ),
    "groupTypeFallback": MessageLookupByLibrary.simpleMessage("Failover"),
    "groupTypeLoadBalance": MessageLookupByLibrary.simpleMessage(
      "Load balancing",
    ),
    "groupTypeManual": MessageLookupByLibrary.simpleMessage("Manual selection"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Cache the changes?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hash by inbound user",
    ),
    "headerRewrite": MessageLookupByLibrary.simpleMessage("Header rewrite"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Health check"),
    "healthTelemetryBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Helps us improve stability; no browsing content is included",
    ),
    "healthTelemetryDescription": MessageLookupByLibrary.simpleMessage(
      "Help Tianji Cloud find unstable lines. Only line success rates and latency are uploaded, never browsing records or IP addresses.",
    ),
    "healthTelemetryTitle": MessageLookupByLibrary.simpleMessage(
      "Anonymous usage statistics",
    ),
    "heapInUse": MessageLookupByLibrary.simpleMessage("Heap in use"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Helper service unavailable; the virtual adapter cannot be enabled. Reinstall 天机云 to restore it.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Hide from list"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Hide IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Hide timed-out proxies",
    ),
    "homeAiAvailability": MessageLookupByLibrary.simpleMessage(
      "AI availability",
    ),
    "homeCardsFixedSection": MessageLookupByLibrary.simpleMessage(
      "Fixed at the top",
    ),
    "homeCardsShownSection": MessageLookupByLibrary.simpleMessage(
      "Shown on Home (drag to reorder)",
    ),
    "homeCardsTitle": MessageLookupByLibrary.simpleMessage("Home cards"),
    "homeClickToDisconnect": MessageLookupByLibrary.simpleMessage(
      "Tap to disconnect",
    ),
    "homeConnectAriaBusy": MessageLookupByLibrary.simpleMessage("Connecting"),
    "homeConnectAriaOff": MessageLookupByLibrary.simpleMessage(
      "Not connected. Tap to connect",
    ),
    "homeConnectAriaOn": MessageLookupByLibrary.simpleMessage(
      "Connected. Tap to disconnect",
    ),
    "homeConnectHintBusy": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "homeConnectHintOn": MessageLookupByLibrary.simpleMessage(
      "Protected · Tap to disconnect",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "homeEditCards": MessageLookupByLibrary.simpleMessage("Edit cards"),
    "homeEditHomeCards": MessageLookupByLibrary.simpleMessage(
      "Edit home cards",
    ),
    "homeExitIp": MessageLookupByLibrary.simpleMessage("Exit IP"),
    "homeExitIpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Temporarily unavailable",
    ),
    "homeExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Plan expired. Renew to connect again.",
    ),
    "homeExpiredStatus": MessageLookupByLibrary.simpleMessage(
      "Not connected · Plan expired",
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
    "homeRenewNow": MessageLookupByLibrary.simpleMessage("Renew"),
    "homeSessionDuration": MessageLookupByLibrary.simpleMessage("This session"),
    "homeSoonNotice": m85,
    "homeSubscriptionTraffic": MessageLookupByLibrary.simpleMessage(
      "Subscription & traffic",
    ),
    "homeSwitchLine": MessageLookupByLibrary.simpleMessage("Switch line"),
    "homeTakeoverChange": MessageLookupByLibrary.simpleMessage("Change"),
    "homeTakeoverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Apps that follow the system proxy, such as browsers, go through Tianji Cloud",
    ),
    "homeTakeoverTunDesc": MessageLookupByLibrary.simpleMessage(
      "Every app goes through Tianji Cloud",
    ),
    "homeTakeoverUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Not authorized",
    ),
    "homeThisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "homeTunHint": MessageLookupByLibrary.simpleMessage(
      "Virtual adapter: every app goes through Tianji Cloud, including games and command-line tools that ignore the system proxy. Without authorization it falls back to the system proxy and returns once authorized.",
    ),
    "homeTunStartFailedNotice": MessageLookupByLibrary.simpleMessage(
      "Adapter failed to start; using system proxy",
    ),
    "homeTunUnauthorizedNotice": MessageLookupByLibrary.simpleMessage(
      "Adapter not authorized; using system proxy",
    ),
    "homeVerified": MessageLookupByLibrary.simpleMessage("Verified"),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Hop interval"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostname": MessageLookupByLibrary.simpleMessage("Hostname"),
    "hotkeyConflictWith": m86,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Global hotkeys work even while the window is hidden. Tap an action to record its key combination.",
    ),
    "hotkeyFootnote": MessageLookupByLibrary.simpleMessage(
      "Tap a row, then press the new combination; press Esc to clear.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey management",
    ),
    "hotkeyNeedsModifier": m87,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Not registered, it may be taken by another app",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("hours"),
    "hoursAgo": m88,
    "hoursAgoShort": m89,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "Not recorded while memory was short.",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "Read as Protobuf without its schema: field numbers only, and the types are guesses.",
    ),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "Only the start of this body was recorded.",
    ),
    "httpBodyUndecoded": m90,
    "httpCapture": MessageLookupByLibrary.simpleMessage("HTTP capture"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "Records requests to the hosts listed under Hostname, to view in connection details. Records stay in memory only.",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage("Maximum records"),
    "httpCaptureLimitDesc": m91,
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "No host is listed, so nothing is recorded. Add hosts under Hostname on the MITM page, or from the details of a connection.",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage("Capture is off"),
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Contains private data",
    ),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "This request is no longer kept",
    ),
    "httpRequests": MessageLookupByLibrary.simpleMessage("HTTP requests"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "Requests made before capture was on, or since cleared, are not listed.",
    ),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage("HTTPS decryption"),
    "hue": MessageLookupByLibrary.simpleMessage("Hue"),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconRecords": MessageLookupByLibrary.simpleMessage("Icon records"),
    "iconSets": MessageLookupByLibrary.simpleMessage("Icon sets"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "No icon sets yet. Add them in Custom profile resources → Icon sets",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon style"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Filled"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Plain"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("Icon URL"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignore battery optimization",
    ),
    "immediateUpdate": MessageLookupByLibrary.simpleMessage("Update now"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "This file is not a config that can be imported",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "Importing replaces the proxy groups, rules and settings this profile has now",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromLink": MessageLookupByLibrary.simpleMessage("Import from link"),
    "importSubscription": MessageLookupByLibrary.simpleMessage("Bind a device"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In progress"),
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
    "inbound": MessageLookupByLibrary.simpleMessage("Inbound"),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Included interfaces",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Only traffic arriving on included interfaces goes through the virtual adapter, and excluded interfaces no longer apply.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("Included user IDs"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Never expires"),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Startup failed"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "天机云 ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Initiator"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("From"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Enter the proxy group name",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Enter the rule content",
    ),
    "installCertificate": MessageLookupByLibrary.simpleMessage(
      "Install to system",
    ),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificate installed",
    ),
    "installedAppsPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.",
    ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "App list permission required",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage("Installed fonts"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Smart selection",
    ),
    "intercept": MessageLookupByLibrary.simpleMessage("Intercept"),
    "interfaceAndKernelCombined": MessageLookupByLibrary.simpleMessage(
      "Combined with interface memory",
    ),
    "interfaceMemory": MessageLookupByLibrary.simpleMessage("Interface memory"),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Interface name"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Outbound interface",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Follow config",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Interval"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Intranet IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Invalid backup file",
    ),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Enter an IP range in CIDR form such as 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "A DSCP mark cannot exceed 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Enter a domain or an IP address",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Not a valid icon set",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Not a subscription link or a proxy share link",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Enter an address and port such as 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Only tcp or udp is supported",
    ),
    "invalidOfCount": m92,
    "invalidPolicy": m93,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Enter a port or a range such as 443 or 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "This QR code has no binding code",
    ),
    "invalidProxy": m94,
    "invalidProxyProvider": m95,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Enter numbers or ranges such as 80 or 8000-9000, separated by /",
    ),
    "invalidRuleSet": m96,
    "invalidSubRule": m97,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP address"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Abuse history"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Flags"),
    "ipNodesSwitchedNotice": MessageLookupByLibrary.simpleMessage(
      "The regular line is unreachable on this network, so the app switched to the IP line.",
    ),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organization"),
    "ipPureBroadcast": MessageLookupByLibrary.simpleMessage("Broadcast IP"),
    "ipPureCheck": MessageLookupByLibrary.simpleMessage("IPPure check"),
    "ipPureFailed": MessageLookupByLibrary.simpleMessage(
      "Could not reach IPPure through this node",
    ),
    "ipPureFraudScore": MessageLookupByLibrary.simpleMessage("Risk score"),
    "ipPureNative": MessageLookupByLibrary.simpleMessage("Native IP"),
    "ipPureOpenWeb": MessageLookupByLibrary.simpleMessage("Open IPPure"),
    "ipPureRiskHigh": MessageLookupByLibrary.simpleMessage("High risk"),
    "ipPureRiskLow": MessageLookupByLibrary.simpleMessage("Low risk"),
    "ipPureRiskMedium": MessageLookupByLibrary.simpleMessage("Medium risk"),
    "ipPureTitle": MessageLookupByLibrary.simpleMessage("IPPure Purity"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine the IP type",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Good"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("Check again"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Risky"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("Quality"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("Answered by"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Sources"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "Different outbound IP",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("No type"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("Rate limited"),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Business"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Data center"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Mobile network"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Residential"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("Unknown type"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("IP version"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "IPv6 traffic is received only while IPv6 is on.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("IPv6 timeout (ms)"),
    "itemsCount": m98,
    "ja": MessageLookupByLibrary.simpleMessage("Japanese"),
    "justNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive idle",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive interval",
    ),
    "kernelGroupConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "kernelGroupResolve": MessageLookupByLibrary.simpleMessage("Resolving"),
    "kernelIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Whether the core handles IPv6 traffic",
    ),
    "kernelMemory": MessageLookupByLibrary.simpleMessage("Kernel memory"),
    "kernelOptions": MessageLookupByLibrary.simpleMessage("Core options"),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "ko": MessageLookupByLibrary.simpleMessage("Korean"),
    "label": MessageLookupByLibrary.simpleMessage("Label"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "large": MessageLookupByLibrary.simpleMessage("Large"),
    "lastBackupTime": MessageLookupByLibrary.simpleMessage("Last backup"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Last updated"),
    "later": MessageLookupByLibrary.simpleMessage("Later"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Launch did not finish",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.",
    ),
    "launcherIconBlueWhite": MessageLookupByLibrary.simpleMessage(
      "White on blue",
    ),
    "launcherIconChangeFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t change the app icon. Please try again.",
    ),
    "launcherIconDefault": MessageLookupByLibrary.simpleMessage("Default"),
    "launcherIconLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t read the current app icon. You can still choose one below.",
    ),
    "launcherIconMinimalWhite": MessageLookupByLibrary.simpleMessage(
      "Minimal white",
    ),
    "launcherIconRefreshNote": MessageLookupByLibrary.simpleMessage(
      "Your home screen may refresh shortly after switching",
    ),
    "launcherIconTitle": MessageLookupByLibrary.simpleMessage("App icon"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "line": MessageLookupByLibrary.simpleMessage("Line"),
    "lineIssueTip": m99,
    "lineRate": MessageLookupByLibrary.simpleMessage("Rate"),
    "lineUnavailableAction": MessageLookupByLibrary.simpleMessage(
      "Switch line",
    ),
    "lineUnavailableNotice": m100,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Word wrap"),
    "link": MessageLookupByLibrary.simpleMessage("Link"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("Liquid Glass"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Listen routing mark",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "Listen routing mark works only on Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage("Live connections"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localFile": MessageLookupByLibrary.simpleMessage("Local file"),
    "localImage": MessageLookupByLibrary.simpleMessage("Local image"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Local network permission denied: using the gvisor stack, LAN is unreachable.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Local proxies"),
    "localProxyPort": MessageLookupByLibrary.simpleMessage("Local proxy port"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Location permission",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "The system requires location permission to read the Wi-Fi name. On Android choose \"Allow all the time\", otherwise the Wi-Fi name cannot be read while the app is in the background.",
    ),
    "locationPermissionGuide": m101,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Location permission required",
    ),
    "log": MessageLookupByLibrary.simpleMessage("Log"),
    "logFilterError": MessageLookupByLibrary.simpleMessage("Error"),
    "logFilterInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "logFilterWarning": MessageLookupByLibrary.simpleMessage("Warning"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Log level"),
    "logLevelDebug": MessageLookupByLibrary.simpleMessage("Debug"),
    "logLevelSilent": MessageLookupByLibrary.simpleMessage("Off"),
    "logRecordLevel": MessageLookupByLibrary.simpleMessage("Record level"),
    "logRecordsDescription": MessageLookupByLibrary.simpleMessage(
      "Send the code to support and they can find the matching logs. Tap a row to copy it.",
    ),
    "logRecordsEmpty": MessageLookupByLibrary.simpleMessage(
      "No logs uploaded yet",
    ),
    "logRecordsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Temporarily unavailable",
    ),
    "logRedactionNotice": MessageLookupByLibrary.simpleMessage(
      "Exported reports redact subscription tokens, passwords, UUIDs, private keys and authorization or cookie headers.",
    ),
    "logRequestAgree": MessageLookupByLibrary.simpleMessage("Agree and upload"),
    "logRequestDecline": MessageLookupByLibrary.simpleMessage("Not now"),
    "logRequestReason": m102,
    "logRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Support requested your logs",
    ),
    "logSaveLocal": MessageLookupByLibrary.simpleMessage(
      "Save logs on this device",
    ),
    "logSettings": MessageLookupByLibrary.simpleMessage("Log settings"),
    "logUploadAction": MessageLookupByLibrary.simpleMessage(
      "Upload logs to support",
    ),
    "logUploadCodeGuidance": MessageLookupByLibrary.simpleMessage(
      "Send the log code to support. You can also find it later under Settings → Log upload history or in the web panel under My devices.",
    ),
    "logUploadCodeHint": MessageLookupByLibrary.simpleMessage(
      "Send this number to support",
    ),
    "logUploadContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contact support",
    ),
    "logUploadCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "logUploadCopyCode": MessageLookupByLibrary.simpleMessage("Copy"),
    "logUploadDoneNote": MessageLookupByLibrary.simpleMessage(
      "Send this code to support. The upload removed URLs and IPs.",
    ),
    "logUploadExportFallback": MessageLookupByLibrary.simpleMessage(
      "Export to file",
    ),
    "logUploadFailed": m103,
    "logUploadFeedbackSubmit": MessageLookupByLibrary.simpleMessage(
      "Upload logs and contact support",
    ),
    "logUploadNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Select a Tianji Cloud subscription first.",
    ),
    "logUploadNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Describe the problem (optional, 500 characters max)",
    ),
    "logUploadPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "URLs and IP addresses are removed before upload.",
    ),
    "logUploadRecords": MessageLookupByLibrary.simpleMessage(
      "Log upload history",
    ),
    "logUploadSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Upload logs to support",
    ),
    "logUploadSubmit": MessageLookupByLibrary.simpleMessage("Upload"),
    "logUploadSuccess": MessageLookupByLibrary.simpleMessage("Logs uploaded"),
    "logcat": MessageLookupByLibrary.simpleMessage("Logcat"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Turning off Logcat hides the logs entry.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Logs and diagnostics",
    ),
    "logsRunning": MessageLookupByLibrary.simpleMessage("Runtime logs"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs test"),
    "loopback": MessageLookupByLibrary.simpleMessage("UWP loopback exemption"),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "macosBusinessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Run in the background after signing in",
    ),
    "macosBusinessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "The menu bar icon always shows connection status",
    ),
    "macosBusinessMinimizeToMenuBar": MessageLookupByLibrary.simpleMessage(
      "Minimize to menu bar",
    ),
    "mainlandDirect": MessageLookupByLibrary.simpleMessage("Mainland direct"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("Map local"),
    "matchCase": MessageLookupByLibrary.simpleMessage("Match case"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage("Match source IP"),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRule": MessageLookupByLibrary.simpleMessage("Matched rule"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("Matched rules"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Max failures"),
    "maxLengthTip": m104,
    "maximize": MessageLookupByLibrary.simpleMessage("Maximize"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Resident memory",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App & shared"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Heap idle"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Heap in use"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Core is not running",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Runtime overhead",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("Goroutine stacks"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimated from process resident memory; it may differ from what the system reports.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory info"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Memory the app and the core use",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Memory released"),
    "memoryReleasedSize": m105,
    "menuConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "menuContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contact Support",
    ),
    "menuDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "menuHelp": MessageLookupByLibrary.simpleMessage("Help"),
    "menuRecheckExit": MessageLookupByLibrary.simpleMessage("Recheck exit"),
    "menuWindow": MessageLookupByLibrary.simpleMessage("Window"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "messages": MessageLookupByLibrary.simpleMessage("Messages"),
    "messagesAllRead": MessageLookupByLibrary.simpleMessage("Mark all as read"),
    "messagesEmpty": MessageLookupByLibrary.simpleMessage("No messages"),
    "messagesNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications",
    ),
    "method": MessageLookupByLibrary.simpleMessage("Method"),
    "mihomoCompatibleUserAgent": MessageLookupByLibrary.simpleMessage(
      "Mihomo compatible",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on exit"),
    "minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "minutesAgo": m106,
    "minutesAgoShort": m107,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage(
      "Add a local file",
    ),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "Add a map local rule",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage(
      "Add a reject rule",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("Attachments"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "Lines refer to attachments by file name, as in script-path=a.js.",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "Only apps that trust user certificates, mostly browsers, are decrypted.",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "Export it and trust it on the devices you want to decrypt.",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Flatpak browsers need the exported certificate imported by hand.",
    ),
    "mitmCertificateSavedTip": m108,
    "mitmCertutilMissing": m109,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage(
      "Decrypt this host",
    ),
    "mitmDecryptHostTip": m110,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "天机云 will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage(
      "Exclude from decryption",
    ),
    "mitmExcludeHostTip": m111,
    "mitmFileTooLarge": m112,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "A leading - excludes a host, and the first match decides.",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage("Ignored lines"),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "Root was found, so the certificate goes into the system\'s trusted certificates as a TianjiCloud MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device\'s HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.",
    ),
    "mitmMissingStores": m113,
    "mitmModule": MessageLookupByLibrary.simpleMessage("Module"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Routing rules go in front of the profile’s own.",
    ),
    "mitmModuleScriptsChanged": m114,
    "mitmModuleSystemTip": m115,
    "mitmModules": MessageLookupByLibrary.simpleMessage("Modules"),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("New module"),
    "mitmOldCertificateLeftTip": m116,
    "mitmOldSystemCertificateLeftTip": m117,
    "mitmRemoveOldCertificateTip": m118,
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "The certificate takes effect after the device restarts.",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage("Routing rules"),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "This module is a Stash override, so the rule was copied for you to add by hand.",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage("Run now"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "The script finished without output",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from.",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Run this module\'s scripts?",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "Conditional rewrites are not supported",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage(
      "Turned off by an argument",
    ),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage(
      "This event is not supported",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage(
      "jq rewrites are not supported",
    ),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "JSON body rewrites are not supported",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Its file has not been downloaded",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "Only the DIRECT and REJECT policies are supported",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "Rewriting all headers as one text is not supported",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "The file this line names is not attached; use a URL or attach it",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage(
      "This rule type is not supported",
    ),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "This script type is not supported",
    ),
    "mitmSkipSection": m119,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage(
      "This setting is not supported",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage(
      "This line cannot be read",
    ),
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "Adding the certificate to the system\'s trusted roots failed",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("Trusted"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage(
      "Not fully trusted",
    ),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed port"),
    "mobilePlanValidity": MessageLookupByLibrary.simpleMessage("Plan validity"),
    "mobileRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Traffic left",
    ),
    "mobileTrafficNotProxiedDesc": MessageLookupByLibrary.simpleMessage(
      "Turn on proxy to route mobile traffic",
    ),
    "mobileTrafficNotProxiedTitle": MessageLookupByLibrary.simpleMessage(
      "Mobile traffic isn\'t going through Tianji Cloud",
    ),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Monochrome icon"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m120,
    "monthsAgoShort": m121,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "myThemeName": MessageLookupByLibrary.simpleMessage("My look"),
    "myThemes": MessageLookupByLibrary.simpleMessage("My themes"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Matching domains use the DNS server given here instead of Nameserver and Fallback.",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("Bottom bar"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkAccessDeniedError": m122,
    "networkBadResponseError": m123,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "The request was cancelled",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to the server. Check your network connection or proxy settings",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t resolve the server address. Check that the URL is correct and DNS is working",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Network name"),
    "networkNotFoundError": m124,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Too many requests (HTTP 429). Wait a moment and try again",
    ),
    "networkRequestFailed": m125,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Network secret"),
    "networkServerError": m126,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network speed"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("Traffic takeover"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "The request timed out. Check your network or proxy, then try again",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Network type"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Next match"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noData": MessageLookupByLibrary.simpleMessage("No data"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No info"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage(
      "Don\'t remind me again",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No-network apps"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Don\'t resolve IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Don\'t resolve hostname",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage(
      "No matching results",
    ),
    "nodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "This external resource is not a text file",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "notRunning": MessageLookupByLibrary.simpleMessage("Not running"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "The current proxy group cannot be selected",
    ),
    "noticeAcknowledge": MessageLookupByLibrary.simpleMessage("Got it"),
    "noticeDateTime": m127,
    "noticeLevelCritical": MessageLookupByLibrary.simpleMessage("Critical"),
    "noticeLevelInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "noticeLevelWarning": MessageLookupByLibrary.simpleMessage("Warning"),
    "noticeMeta": m128,
    "noticePublishedAt": m129,
    "noticeValidBetween": m130,
    "noticeValidFrom": m131,
    "noticeValidUntil": m132,
    "noticeView": MessageLookupByLibrary.simpleMessage("View"),
    "noticeViewDetails": MessageLookupByLibrary.simpleMessage("View details"),
    "notices": MessageLookupByLibrary.simpleMessage("Notices"),
    "noticesActive": MessageLookupByLibrary.simpleMessage("Active now"),
    "noticesAllCount": m133,
    "noticesEmpty": MessageLookupByLibrary.simpleMessage("No notices"),
    "noticesEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Sync interval (minutes)",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Add a profile to get started",
    ),
    "nullTip": m134,
    "numberRangeTip": m135,
    "numberTip": m136,
    "obfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Obfuscation host"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Obfuscation mode"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("Obfuscation parameter"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Obfuscation password",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("On demand"),
    "onDemandAddWifi": MessageLookupByLibrary.simpleMessage("Add Wi-Fi"),
    "onDemandAllowed": MessageLookupByLibrary.simpleMessage("Allowed"),
    "onDemandExcludeGroup": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi that needs no proxy",
    ),
    "onDemandGoAuthorize": MessageLookupByLibrary.simpleMessage("Authorize"),
    "onDemandLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Needed to read the Wi-Fi name",
    ),
    "onDemandPermissions": MessageLookupByLibrary.simpleMessage("Permissions"),
    "onDemandToggleDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect on the Wi-Fi below, resume when you leave",
    ),
    "onboardingCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "Checking internet access…",
    ),
    "onboardingClipboardEmpty": MessageLookupByLibrary.simpleMessage(
      "There is nothing in the clipboard",
    ),
    "onboardingConfirmNote": MessageLookupByLibrary.simpleMessage(
      "Check the full subscription link above before importing.",
    ),
    "onboardingConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Get your routes",
    ),
    "onboardingConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "onboardingConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t connect. Try again later.",
    ),
    "onboardingConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "onboardingConnectedNoInternet": MessageLookupByLibrary.simpleMessage(
      "Connected, but the internet is unreachable",
    ),
    "onboardingConnecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "onboardingConnectingDescription": MessageLookupByLibrary.simpleMessage(
      "Once connected, the app will make one real request to the internet to confirm.",
    ),
    "onboardingContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "onboardingDescription": MessageLookupByLibrary.simpleMessage(
      "In the user panel, open “我的设备” (My devices) and choose “添加设备” (Add device) to get a QR code and binding code.",
    ),
    "onboardingExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "onboardingExpireDate": MessageLookupByLibrary.simpleMessage("Expires"),
    "onboardingFailureEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "The plan may have expired, or this month’s traffic is used up. Renew or reset your traffic, then tap “Retry”.",
    ),
    "onboardingFailureEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No usable nodes in this subscription",
    ),
    "onboardingFailureExpiredDescription": MessageLookupByLibrary.simpleMessage(
      "The subscription may have been reset in the panel. Copy the subscription address again from your user panel, then paste it here.",
    ),
    "onboardingFailureExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription link expired",
    ),
    "onboardingFailureNotSubscriptionDescription":
        MessageLookupByLibrary.simpleMessage(
          "Tap “Copy subscription address” in your user panel, then paste it here.",
        ),
    "onboardingFailureNotSubscriptionTitle":
        MessageLookupByLibrary.simpleMessage("This is not a subscription link"),
    "onboardingFailureUnknownDescription": MessageLookupByLibrary.simpleMessage(
      "Check your network and try again.",
    ),
    "onboardingFailureUnknownTitle": MessageLookupByLibrary.simpleMessage(
      "Import failed",
    ),
    "onboardingFailureUnreachableDescription": MessageLookupByLibrary.simpleMessage(
      "Your current network may be blocking this domain. The status page has backup addresses, or try again later.",
    ),
    "onboardingFailureUnreachableTitle": MessageLookupByLibrary.simpleMessage(
      "Can’t reach the subscription address",
    ),
    "onboardingImported": m137,
    "onboardingImporting": MessageLookupByLibrary.simpleMessage(
      "Fetching subscription…",
    ),
    "onboardingImportingDescription": MessageLookupByLibrary.simpleMessage(
      "Reading the node list and plan details",
    ),
    "onboardingInternetVerified": MessageLookupByLibrary.simpleMessage(
      "Internet access · verified",
    ),
    "onboardingNoSubscription": MessageLookupByLibrary.simpleMessage(
      "No binding code yet? Open the user panel",
    ),
    "onboardingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "The current node may be temporarily unavailable. Switching nodes usually fixes this.",
    ),
    "onboardingNotNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "onboardingOpenPanel": MessageLookupByLibrary.simpleMessage(
      "Open user panel",
    ),
    "onboardingPasteAgain": MessageLookupByLibrary.simpleMessage("Paste again"),
    "onboardingPasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Paste subscription link from clipboard",
    ),
    "onboardingPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "The clipboard is read only when you tap the button. Your subscription link stays on this device.",
    ),
    "onboardingRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Remaining traffic",
    ),
    "onboardingScanQr": MessageLookupByLibrary.simpleMessage(
      "Scan the QR code on your panel",
    ),
    "onboardingSwitchNode": MessageLookupByLibrary.simpleMessage("Switch node"),
    "onboardingTitle": MessageLookupByLibrary.simpleMessage(
      "Bind this device to get started",
    ),
    "onboardingViewStatus": MessageLookupByLibrary.simpleMessage(
      "View backup address",
    ),
    "onboardingVpnDescription": MessageLookupByLibrary.simpleMessage(
      "The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.",
    ),
    "onboardingVpnTitle": MessageLookupByLibrary.simpleMessage(
      "One system permission needed",
    ),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Only count proxy traffic",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "optional": MessageLookupByLibrary.simpleMessage("Optional"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("Original URL"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Other contributors",
    ),
    "otherProfilesTitle": MessageLookupByLibrary.simpleMessage(
      "Other profiles",
    ),
    "outbound": MessageLookupByLibrary.simpleMessage("Outbound"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("Outbound IP"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound mode"),
    "outboundModeDescription": MessageLookupByLibrary.simpleMessage(
      "Usually keep “Rule”. Global also proxies mainland traffic; Direct disables all proxy lines.",
    ),
    "outboundModeDirectWarning": MessageLookupByLibrary.simpleMessage(
      "Direct mode is active",
    ),
    "outboundModeGlobalWarning": MessageLookupByLibrary.simpleMessage(
      "Global mode is active",
    ),
    "outboundModeRestoreRule": MessageLookupByLibrary.simpleMessage(
      "Restore Rule",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Override destination",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage("Override entries"),
    "overridesLabel": MessageLookupByLibrary.simpleMessage("Overrides"),
    "overview": MessageLookupByLibrary.simpleMessage("Overview"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Parse pure IP"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pasteFromClipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from clipboard",
    ),
    "peers": MessageLookupByLibrary.simpleMessage("Peers"),
    "photoLibraryOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t open the photo library. Please try again later.",
    ),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("Choose from album"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Pin window"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Plugin"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("Plugin cipher"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Plugin host"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Plugin mode"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("Plugin password"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Plugin path"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage("Plugin username"),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Port hopping"),
    "portTip": m138,
    "portValue": m139,
    "ports": MessageLookupByLibrary.simpleMessage("Ports"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Pre-shared key"),
    "preferred": MessageLookupByLibrary.simpleMessage("Preferred"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Prerequisites"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Press a key combination",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Beta"),
    "previewReadOnly": MessageLookupByLibrary.simpleMessage("Read-only"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("Previous match"),
    "privateKey": MessageLookupByLibrary.simpleMessage("Private key"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Private key passphrase",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAddCustomSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Create local proxies, groups and rules",
    ),
    "profileAddFileSourceDesc": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "profileAddLinkSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Copy from your user panel",
    ),
    "profileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "Imports are validated first. A parsing failure does not replace the active profile.",
    ),
    "profileAlreadyExistsUpdated": MessageLookupByLibrary.simpleMessage(
      "This subscription already exists and was updated",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter a valid interval"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto-update interval",
        ),
    "profileBatchImportSummary": m140,
    "profileDaysLeft": m141,
    "profileExpiresIn": m142,
    "profileExpiryNotifications": MessageLookupByLibrary.simpleMessage(
      "Expiry and data usage alerts",
    ),
    "profileExpiryNotificationsDesc": MessageLookupByLibrary.simpleMessage(
      "Notifies you when the plan or traffic is nearly used up",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Turn off auto update?",
    ),
    "profileImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Profile imported",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter the profile name",
    ),
    "profilePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Configuration preview",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only; anything not added uses its default.",
    ),
    "profileShowPlanInfo": MessageLookupByLibrary.simpleMessage(
      "Show plan information on home",
    ),
    "profileSwitchNote": MessageLookupByLibrary.simpleMessage(
      "Switching rebuilds the connection. If it fails, the current profile stays.",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only and takes precedence over the virtual adapter override entries in the network settings.",
    ),
    "profileUpdatedAt": m143,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter the profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Sort profiles"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("Protocol parameter"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("Protocol version"),
    "providerBuiltIn": MessageLookupByLibrary.simpleMessage("Built in"),
    "providerCount": m144,
    "providerInUse": m145,
    "providerLocalFile": MessageLookupByLibrary.simpleMessage("Local file"),
    "providerOnlineSubscription": MessageLookupByLibrary.simpleMessage(
      "Online subscription",
    ),
    "providerUpdateFailedUsingOld": MessageLookupByLibrary.simpleMessage(
      "Update failed, using old version",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Only remote providers are supported",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("External resources"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesCount": m146,
    "proxiesProfileLabel": m147,
    "proxiesRemovedTip": m148,
    "proxiesReplacedTip": m149,
    "proxyAvailability": m150,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy chain"),
    "proxyConnectionDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Off · Turn on to route device traffic through Tianji Cloud",
    ),
    "proxyConnectionEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "On · Device traffic routes through Tianji Cloud",
    ),
    "proxyConnectionTitle": MessageLookupByLibrary.simpleMessage(
      "Proxy connection",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Proxy group is empty",
    ),
    "proxyGroupInUse": m151,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Groups show up here once the core starts",
    ),
    "proxyGroupsCount": m152,
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy providers"),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolves proxy server hostnames only.",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Proxy type"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Prune cache"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Public key"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Pure black"),
    "pureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "Effective in dark mode; saves power on OLED screens",
    ),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure black mode"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan the binding QR code",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "This link is too long for a QR code. Use Copy link instead.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Quick actions"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Quick edit"),
    "quickLines": MessageLookupByLibrary.simpleMessage("Quick lines"),
    "recentDnsQueries": MessageLookupByLibrary.simpleMessage(
      "Recent DNS queries",
    ),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Recent requests"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Suggested"),
    "recordType": MessageLookupByLibrary.simpleMessage("Record type"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir port"),
    "redo": MessageLookupByLibrary.simpleMessage("Redo"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage(
      "Regenerate certificate",
    ),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "The new certificate replaces the current one, which 天机云 takes out of this device\'s trusted roots where it can. Every other device that trusts the current one has to install the new one.",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("Regex"),
    "releaseCache": MessageLookupByLibrary.simpleMessage("Release cache"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Release memory"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to release memory",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote destination",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Remote DNS resolution",
    ),
    "remoteTelegramSupport": MessageLookupByLibrary.simpleMessage(
      "Telegram support",
    ),
    "remoteUpdateRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "This version is too old. Please update to continue.",
    ),
    "remoteUpdateRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "Update required",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "renameLook": MessageLookupByLibrary.simpleMessage("Rename"),
    "renew": MessageLookupByLibrary.simpleMessage("Renew"),
    "renewUpgrade": MessageLookupByLibrary.simpleMessage(
      "Renew / upgrade plan",
    ),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Replace all"),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "requestBody": MessageLookupByLibrary.simpleMessage("Request body"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("Request headers"),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requests and updates",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Required"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "This page has changes. Are you sure you want to reset?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to reset?",
    ),
    "residentialActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Once connected, traffic that needs a proxy follows this line.",
    ),
    "residentialApplyFailed": MessageLookupByLibrary.simpleMessage(
      "This line could not be applied. Retry or choose another line.",
    ),
    "residentialApplying": MessageLookupByLibrary.simpleMessage("Applying…"),
    "residentialBulkBypass": MessageLookupByLibrary.simpleMessage(
      "Video and large downloads use ordinary routes, saving residential traffic.",
    ),
    "residentialBulkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Bulk bypass not confirmed; video and downloads may use residential traffic.",
    ),
    "residentialChange": MessageLookupByLibrary.simpleMessage("Change exit"),
    "residentialChoose": MessageLookupByLibrary.simpleMessage("Choose exit"),
    "residentialExitLocked": MessageLookupByLibrary.simpleMessage(
      "Choose the residential exit from the dashboard. Other groups cannot change it while residential routing is active.",
    ),
    "residentialExitSheetSubtitle": MessageLookupByLibrary.simpleMessage(
      "AI and groups that require a proxy follow the selected route.",
    ),
    "residentialExitSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Choose residential exit",
    ),
    "residentialExplanation": MessageLookupByLibrary.simpleMessage(
      "Default proxy traffic uses the selected residential exit; mainland and direct traffic follow the subscription. Bulk bypass status is shown below when active. Some destinations may use a service-side alternative exit.",
    ),
    "residentialFollowSelected": MessageLookupByLibrary.simpleMessage(
      "AI and proxies follow the selected residential exit",
    ),
    "residentialLoadingCatalog": MessageLookupByLibrary.simpleMessage(
      "Loading residential lines…",
    ),
    "residentialLoadingCatalogDesc": MessageLookupByLibrary.simpleMessage(
      "Reading the available lines in your subscription.",
    ),
    "residentialManageSubscription": MessageLookupByLibrary.simpleMessage(
      "Manage subscription",
    ),
    "residentialMissing": MessageLookupByLibrary.simpleMessage(
      "The selected residential exit is no longer in this subscription.",
    ),
    "residentialMissingDesc": MessageLookupByLibrary.simpleMessage(
      "Proxy traffic is blocked until you choose another exit. Mainland direct traffic is unchanged.",
    ),
    "residentialNoPlan": MessageLookupByLibrary.simpleMessage(
      "No residential lines available",
    ),
    "residentialNoPlanDesc": MessageLookupByLibrary.simpleMessage(
      "This subscription has no usable residential exit right now. Keep using the subscription policy, or check the subscription panel.",
    ),
    "residentialNoticeBody": m153,
    "residentialNoticeChange": MessageLookupByLibrary.simpleMessage(
      "Choose another",
    ),
    "residentialNoticeRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "residentialNoticeTitle": MessageLookupByLibrary.simpleMessage(
      "Residential line temporarily unavailable",
    ),
    "residentialOutbound": MessageLookupByLibrary.simpleMessage(
      "Residential exit",
    ),
    "residentialPageExplanation": MessageLookupByLibrary.simpleMessage(
      "After switching, groups that need the proxy leave through the chosen residential line right away and connections briefly reconnect; mainland and direct traffic still follow the subscription. Some destinations may use a server-side substitute exit.",
    ),
    "residentialPending": MessageLookupByLibrary.simpleMessage(
      "Switching lines. Please wait.",
    ),
    "residentialResetFailed": MessageLookupByLibrary.simpleMessage(
      "The new exit is active, but existing connections could not be closed. They may keep the previous exit until they reconnect.",
    ),
    "residentialRouteNote": MessageLookupByLibrary.simpleMessage(
      "The IP card shows the exit for its current check destination, not one universal exit.",
    ),
    "residentialSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "residentialSubscriptionPolicy": MessageLookupByLibrary.simpleMessage(
      "Subscription policy",
    ),
    "residentialTitle": MessageLookupByLibrary.simpleMessage(
      "Residential exit",
    ),
    "residentialUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unavailable",
    ),
    "residentialUseExit": m154,
    "residentialUseSubscription": MessageLookupByLibrary.simpleMessage(
      "Use subscription policy",
    ),
    "residentialUsingSubscription": MessageLookupByLibrary.simpleMessage(
      "No residential exit is selected. Proxied traffic follows this subscription’s own policy.",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto-update interval",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "The auto-update interval must be greater than 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Resources"),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.",
    ),
    "response": MessageLookupByLibrary.simpleMessage("Response"),
    "responseBody": MessageLookupByLibrary.simpleMessage("Response body"),
    "responseCode": MessageLookupByLibrary.simpleMessage("Response code"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage("Response headers"),
    "restart": MessageLookupByLibrary.simpleMessage("Restart"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to restart the core?",
    ),
    "restartService": MessageLookupByLibrary.simpleMessage("Restart service"),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("Restore all data"),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage(
      "Restore profiles only",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("Restore strategy"),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage("Override"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Restore successful",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Result"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Route addresses"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Route exclude addresses",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Routing mark"),
    "routingResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "Routing resources",
    ),
    "routingResourcesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chooses which sites use the proxy and which connect directly.",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("Russian"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Logical rule AND",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Match the full domain",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain keyword",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain regex",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain suffix",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Wildcard match; only * and ? are supported",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Match the DSCP mark (tproxy UDP inbound only)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the destination port range",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Match the IP\'s country code",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Match domains in Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound name",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound port",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound type",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound username; separate multiple usernames with /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Match the IP\'s ASN",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Match an IP address range; IP-CIDR6 is just an alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Match an IP address range",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match an IP suffix range",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Match all requests, no conditions needed",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Match TCP or UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Logical rule NOT",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("Logical rule OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name; matches the package name on Android",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name regex; matches the package name on Android",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name wildcard; only * and ? are supported",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Match by the full process path",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process path regex",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process path wildcard; only * and ? are supported",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match the rematch name; separate multiple names with /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Reference a rule set; requires rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source IP\'s country code",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source IP\'s ASN",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Match a source IP address range",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match a source IP suffix range",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source port range",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Match into a sub-rule; mind the parentheses",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Match the Linux user ID",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("Rule is empty"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent direct",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Block DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Block proxy loopback",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("Block QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("Block STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("LAN direct"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple and Microsoft direct",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Rule set"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "The rule set has no usable entries",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "This mrs file cannot be read",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "The rule set mixes domains and IP ranges, so its type cannot be told",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "The rule must start with a supported type, such as DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Rules"),
    "rulesCount": m155,
    "runTime": MessageLookupByLibrary.simpleMessage("Run time"),
    "running": MessageLookupByLibrary.simpleMessage("Running"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("Runtime config"),
    "safeMode": MessageLookupByLibrary.simpleMessage("Safe mode"),
    "safeModeAppTitle": m156,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturation"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save the changes?"),
    "saveCurrentLook": MessageLookupByLibrary.simpleMessage("Save as my theme"),
    "saveLookFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t save this look. Please try again.",
    ),
    "scanBindQr": MessageLookupByLibrary.simpleMessage("Scan QR to bind"),
    "scene": MessageLookupByLibrary.simpleMessage("Scene"),
    "sceneAi": MessageLookupByLibrary.simpleMessage("AI"),
    "sceneAiNote": MessageLookupByLibrary.simpleMessage(
      "AI services use AI mode routes; mainland traffic stays direct",
    ),
    "sceneDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "sceneDailyBypass": MessageLookupByLibrary.simpleMessage(
      "Large traffic bypasses residential automatically; mainland traffic stays direct",
    ),
    "sceneDailyNote": MessageLookupByLibrary.simpleMessage(
      "Mainland traffic stays direct",
    ),
    "sceneSuspended": MessageLookupByLibrary.simpleMessage(
      "Scenes paused in residential mode",
    ),
    "sceneUnavailable": MessageLookupByLibrary.simpleMessage(
      "Scenes unavailable",
    ),
    "sceneUnavailableDesc": MessageLookupByLibrary.simpleMessage(
      "This subscription has no scene groups yet. Ask support to enable scenes, or route from the Proxies page.",
    ),
    "sceneUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Some rules could not be switched",
    ),
    "sceneWatch": MessageLookupByLibrary.simpleMessage("Streaming"),
    "sceneWatchNote": MessageLookupByLibrary.simpleMessage(
      "Streaming uses Watch routes; mainland traffic stays direct",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Script mode: rewrites the whole profile with an extension script",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Scroll to selected",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "seconds": MessageLookupByLibrary.simpleMessage("seconds"),
    "secondsCount": m157,
    "secretKey": MessageLookupByLibrary.simpleMessage("Key"),
    "sectionsInEffect": m158,
    "select": MessageLookupByLibrary.simpleMessage("Select"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Please select a rule set",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Please select a split strategy",
    ),
    "selectionConfirming": MessageLookupByLibrary.simpleMessage(
      "Confirming the exit…",
    ),
    "selectionGroupOverridden": MessageLookupByLibrary.simpleMessage(
      "This automatic group chose a different node. Select a node manually to keep a fixed choice.",
    ),
    "selectionNotCaptured": MessageLookupByLibrary.simpleMessage(
      "Traffic is not captured yet. Enable system proxy or the virtual adapter below to use your selected node.",
    ),
    "selectionRecheck": MessageLookupByLibrary.simpleMessage("Check again"),
    "selectionResidentialLocked": MessageLookupByLibrary.simpleMessage(
      "Your residential line controls proxy traffic. Change it in the residential card or return to subscription routing.",
    ),
    "selectionUnknown": MessageLookupByLibrary.simpleMessage(
      "The exit differs from your selection. The reason could not be confirmed. Try checking again.",
    ),
    "selectionUnknownPending": MessageLookupByLibrary.simpleMessage(
      "The exit differs from your selection. Checking the reason…",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Send"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage("Send from phone"),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Import the link from your phone?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "This device is not connected to a local network",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Subscription link or proxy share link",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Sent. Confirm the import on the other device.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Send a link to 天机云",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Receiving a link from your phone needs the Nearby devices permission, which lets 天机云 reach the local network. Turn it on in the app\'s settings.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network.",
    ),
    "server": MessageLookupByLibrary.simpleMessage("Server"),
    "service": MessageLookupByLibrary.simpleMessage("Service"),
    "serviceAbnormalCount": m159,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "All available",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Available"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Check all"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("Coming soon"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "Disallowed ISP",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("Check failed"),
    "serviceManage": MessageLookupByLibrary.simpleMessage("AI check items"),
    "serviceMemory": MessageLookupByLibrary.simpleMessage("Service memory"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Originals only",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Not checked"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Access restricted",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Shown on the dashboard",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("Service status"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Region not supported",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("settings"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "settingsCount": m160,
    "shareLinkUnreadable": m161,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "No proxy could be read from the links",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Scan with 天机云 on another device to import this profile.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showLess": MessageLookupByLibrary.simpleMessage("Collapse"),
    "showMore": MessageLookupByLibrary.simpleMessage("Expand"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Stop button in notification",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "sidebar": MessageLookupByLibrary.simpleMessage("Sidebar"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Silent launch"),
    "singleImport": MessageLookupByLibrary.simpleMessage("Single import"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Enter one link here; edit several from the quick edit of the list",
    ),
    "singleValueTip": m162,
    "siteRulesAddDomain": MessageLookupByLibrary.simpleMessage("Add a domain"),
    "siteRulesConflict": MessageLookupByLibrary.simpleMessage(
      "Rules changed elsewhere and have been refreshed.",
    ),
    "siteRulesDelete": MessageLookupByLibrary.simpleMessage("Delete rule"),
    "siteRulesDomainLabel": MessageLookupByLibrary.simpleMessage("Domain"),
    "siteRulesDuplicate": MessageLookupByLibrary.simpleMessage(
      "A rule for this website already exists.",
    ),
    "siteRulesEnabled": MessageLookupByLibrary.simpleMessage("Rule enabled"),
    "siteRulesInvalidDomain": MessageLookupByLibrary.simpleMessage(
      "Enter a valid domain name.",
    ),
    "siteRulesNoTargets": MessageLookupByLibrary.simpleMessage(
      "No available exits were returned.",
    ),
    "siteRulesNotBound": MessageLookupByLibrary.simpleMessage(
      "Bind this device to manage website rules.",
    ),
    "siteRulesNotEligible": MessageLookupByLibrary.simpleMessage(
      "Website rules are not available on this plan.",
    ),
    "siteRulesObject": MessageLookupByLibrary.simpleMessage(
      "Website or service",
    ),
    "siteRulesOffline": MessageLookupByLibrary.simpleMessage(
      "Could not load website rules. Check your connection and retry.",
    ),
    "siteRulesProtected": MessageLookupByLibrary.simpleMessage(
      "This domain is protected and cannot be routed.",
    ),
    "siteRulesRefresh": MessageLookupByLibrary.simpleMessage("Retry"),
    "siteRulesRequestFailed": MessageLookupByLibrary.simpleMessage(
      "The request failed.",
    ),
    "siteRulesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Could not save website rules",
    ),
    "siteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Rules saved. Updating subscription…",
    ),
    "siteRulesSaving": MessageLookupByLibrary.simpleMessage(
      "Saving website rules…",
    ),
    "siteRulesSubscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Rules saved, but the subscription could not be updated. Retry now or update it later.",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Skip certificate verification",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Skip domains"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Skip destination addresses",
    ),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "Skip server certificate verification",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Skip source addresses",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Slide"),
    "sliders": MessageLookupByLibrary.simpleMessage("Sliders"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocols"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "socksPort": MessageLookupByLibrary.simpleMessage("SOCKS port"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Soft"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Special rules"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Spectrum"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage("Speed statistics"),
    "splitStrategy": MessageLookupByLibrary.simpleMessage("Split strategy"),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Split strategy cannot be empty",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("SSIDs are empty"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack mode"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Stack trace"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Standard mode: adds rules on top of the profile",
    ),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage(
      "Start from scratch",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Startup and background",
    ),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "With DNS off, the system DNS is used.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "Stop downloading the update?",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Strategy"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Strict route"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Strict route keeps traffic such as DNS from bypassing the virtual adapter, and with IPv6 off it blocks this device\'s IPv6 connections.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "subscriptionAllEntriesFailed": MessageLookupByLibrary.simpleMessage(
      "Subscription update failed: none of the line entries can be reached right now",
    ),
    "subscriptionDetails": MessageLookupByLibrary.simpleMessage("Details"),
    "subscriptionExpiryNoticeBody": m163,
    "subscriptionExpiryNoticeTitle": m164,
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Subscription info",
    ),
    "subscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "subscriptionUserAgent": MessageLookupByLibrary.simpleMessage(
      "Subscription User-Agent",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Enter your password for sudo",
    ),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspended…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "switchProfileShort": MessageLookupByLibrary.simpleMessage("Switch"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System apps"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "systemService": MessageLookupByLibrary.simpleMessage("System Service"),
    "systemServiceAbnormal": MessageLookupByLibrary.simpleMessage("Abnormal"),
    "systemServiceDescription": MessageLookupByLibrary.simpleMessage(
      "Runs with administrator privileges to configure and restore the virtual adapter, routes, and system proxy.",
    ),
    "systemServiceInstall": MessageLookupByLibrary.simpleMessage("Install"),
    "systemServiceNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "systemServiceRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "systemServiceRepair": MessageLookupByLibrary.simpleMessage("Repair"),
    "systemServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Installed and running",
    ),
    "systemServiceRunningShort": MessageLookupByLibrary.simpleMessage(
      "Running",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("Tab animation"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Tap the icon to retry",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage("Tap to authorize"),
    "target": MessageLookupByLibrary.simpleMessage("Target"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrent"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Test interval"),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test URL"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("Test when used"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text scaling"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Text in the app will look like this",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme color"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme mode"),
    "themePresetAurora": MessageLookupByLibrary.simpleMessage("Aurora"),
    "themePresetDefault": MessageLookupByLibrary.simpleMessage("Default"),
    "themePresetMidnight": MessageLookupByLibrary.simpleMessage("Midnight"),
    "themePresetMinimal": MessageLookupByLibrary.simpleMessage("Minimal"),
    "themePresetWarmGold": MessageLookupByLibrary.simpleMessage("Warm gold"),
    "themePresets": MessageLookupByLibrary.simpleMessage("Themes"),
    "tianjiBackupLineActive": MessageLookupByLibrary.simpleMessage(
      "Backup IP line",
    ),
    "tianjiCurrentLine": MessageLookupByLibrary.simpleMessage("Current line"),
    "tianjiLineIp": m165,
    "tianjiLineRegular": MessageLookupByLibrary.simpleMessage("Regular line"),
    "tianjiLineTitle": MessageLookupByLibrary.simpleMessage("Line"),
    "tianjiSubscriptionOnly": MessageLookupByLibrary.simpleMessage(
      "Only TianjiCloud subscriptions are supported",
    ),
    "tianjiSubscriptionUpdateInterval": m166,
    "tianjiSwitchBackAction": MessageLookupByLibrary.simpleMessage(
      "Switch back",
    ),
    "tianjiSwitchToRegularLine": MessageLookupByLibrary.simpleMessage(
      "Switch to regular line",
    ),
    "tight": MessageLookupByLibrary.simpleMessage("Tight"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage(
      "Time to first byte",
    ),
    "timeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Tinted"),
    "tip": MessageLookupByLibrary.simpleMessage("Tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolerance"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "torch": MessageLookupByLibrary.simpleMessage("Flashlight"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Total traffic"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Uploaded"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("TProxy port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficMainlandThisMonth": MessageLookupByLibrary.simpleMessage(
      "Mainland direct this month",
    ),
    "trafficOtherDirect": MessageLookupByLibrary.simpleMessage(
      "Direct (region unconfirmed)",
    ),
    "trafficPeak": m167,
    "trafficSavedThisMonth": MessageLookupByLibrary.simpleMessage(
      "Saved this month",
    ),
    "trafficStats": MessageLookupByLibrary.simpleMessage("Traffic statistics"),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "This device\'s mainland direct, VPN and saved proxy traffic this month.",
    ),
    "trafficStatsScope": MessageLookupByLibrary.simpleMessage(
      "This device only, this month. Counts traffic captured by the app.",
    ),
    "trafficTotal": m168,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transport": MessageLookupByLibrary.simpleMessage("Transport"),
    "transportHeaders": m169,
    "trayCopyProxyCommand": MessageLookupByLibrary.simpleMessage(
      "Copy terminal proxy command",
    ),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "trayLaunchAtLogin": MessageLookupByLibrary.simpleMessage(
      "Launch at login",
    ),
    "trayNotConnected": MessageLookupByLibrary.simpleMessage("Not connected"),
    "trayOpenApp": MessageLookupByLibrary.simpleMessage("Open Tianji Cloud…"),
    "trayPreferences": MessageLookupByLibrary.simpleMessage("Preferences"),
    "trayShowMainWindow": MessageLookupByLibrary.simpleMessage(
      "Show main window",
    ),
    "trayTun": MessageLookupByLibrary.simpleMessage("Virtual adapter"),
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust certificate",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Virtual adapter"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "The virtual adapter could not be authorized, so it was turned off.",
    ),
    "tunAuthorizationFallback": MessageLookupByLibrary.simpleMessage(
      "Virtual adapter permission is needed. Using the system proxy for now.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "The virtual adapter works only in administrator mode.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Entries added here replace the virtual adapter settings of every profile; anything not added keeps the profile\'s own setting. Entries a custom profile adds itself take precedence.",
    ),
    "tunParams": MessageLookupByLibrary.simpleMessage(
      "Virtual adapter settings",
    ),
    "tunStartFailedFallback": MessageLookupByLibrary.simpleMessage(
      "The virtual network adapter failed to start, so the system proxy is used temporarily.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Turn on"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("UDP relay mode"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("UDP timeout"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "unbindDevice": MessageLookupByLibrary.simpleMessage("Unbind device"),
    "unbindDeviceConfirm": MessageLookupByLibrary.simpleMessage(
      "Unbind this device? Local device key and Tianji subscription cache will be removed.",
    ),
    "unbindDeviceDesc": MessageLookupByLibrary.simpleMessage(
      "Revoke this device and remove local device key and Tianji profile cache",
    ),
    "unbindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Device unbound",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified delay"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Leave the handshake out of delay results",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restore down"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("Unpin window"),
    "unreadableProfileRows": m170,
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "The update could not be downloaded.",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "Downloading the update. Follow its progress on the dashboard.",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "Update download test",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage("Update failed"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "The update could not be installed. You can download it from the release page instead.",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "The downloaded update could not be verified.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("Update ready"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "The update has downloaded. Tap to install it. The connection will briefly drop during installation.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "天机云 closes to install the update and opens again when it is done.",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("Upload bandwidth"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("URL rewrite"),
    "urlTip": m171,
    "useHosts": MessageLookupByLibrary.simpleMessage("Use hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use system hosts"),
    "usedShort": MessageLookupByLibrary.simpleMessage("used"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Used traffic"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "validUntil": m172,
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "viewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("Virtual IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vivid"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "VPN settings changed. Tap to restart",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "The VPN service could not start.",
    ),
    "vpnTraffic": MessageLookupByLibrary.simpleMessage("VPN"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV configuration",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist mode"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Write to system"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Write to system also sets the system clock; Android ignores it.",
    ),
    "yearsAgo": m173,
    "yearsAgoShort": m174,
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
    "zzAutoUpdateHours": m175,
    "zzAutoUpdateIntervalLabel": m176,
    "zzExpiryDate": m177,
    "zzProfileBasedOnOverrides": m178,
    "zzProfileExpiredDays": m179,
    "zzProfileImportHint": m180,
    "zzProfileImportedOn": m181,
    "zzQuickClipboard": MessageLookupByLibrary.simpleMessage("Clipboard"),
    "zzQuickLocalFile": MessageLookupByLibrary.simpleMessage("Local file"),
    "zzQuickScan": MessageLookupByLibrary.simpleMessage("Scan"),
    "zzRemaining": MessageLookupByLibrary.simpleMessage("Remaining"),
    "zzRemainingDayUnit": MessageLookupByLibrary.simpleMessage("days"),
    "zzRenewUpgradeShort": MessageLookupByLibrary.simpleMessage(
      "Renew / upgrade",
    ),
    "zzTotalQuota": m182,
    "zzzAppRulesPendingSync": m183,
  };
}
