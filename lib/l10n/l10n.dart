// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: '', args: []);
  }

  /// `Rules`
  String get rules {
    return Intl.message('Rules', name: 'rules', desc: '', args: []);
  }

  /// `Global`
  String get global {
    return Intl.message('Global', name: 'global', desc: '', args: []);
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Dashboard`
  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  /// `Tianji Cloud`
  String get brandName {
    return Intl.message('Tianji Cloud', name: 'brandName', desc: '', args: []);
  }

  /// `Proxies`
  String get proxies {
    return Intl.message('Proxies', name: 'proxies', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Profiles`
  String get profiles {
    return Intl.message('Profiles', name: 'profiles', desc: '', args: []);
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `Resources`
  String get resources {
    return Intl.message('Resources', name: 'resources', desc: '', args: []);
  }

  /// `Traffic usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Network speed`
  String get networkSpeed {
    return Intl.message(
      'Network speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Outbound mode`
  String get outboundMode {
    return Intl.message(
      'Outbound mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Service status`
  String get serviceStatus {
    return Intl.message(
      'Service status',
      name: 'serviceStatus',
      desc: '',
      args: [],
    );
  }

  /// `Access restricted`
  String get serviceRestricted {
    return Intl.message(
      'Access restricted',
      name: 'serviceRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Available`
  String get serviceAvailable {
    return Intl.message(
      'Available',
      name: 'serviceAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get serviceUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'serviceUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Check failed`
  String get serviceFailed {
    return Intl.message(
      'Check failed',
      name: 'serviceFailed',
      desc: '',
      args: [],
    );
  }

  /// `Disallowed ISP`
  String get serviceDisallowedIsp {
    return Intl.message(
      'Disallowed ISP',
      name: 'serviceDisallowedIsp',
      desc: '',
      args: [],
    );
  }

  /// `Blocked`
  String get serviceBlocked {
    return Intl.message('Blocked', name: 'serviceBlocked', desc: '', args: []);
  }

  /// `Region not supported`
  String get serviceUnsupportedRegion {
    return Intl.message(
      'Region not supported',
      name: 'serviceUnsupportedRegion',
      desc: '',
      args: [],
    );
  }

  /// `Originals only`
  String get serviceOriginalsOnly {
    return Intl.message(
      'Originals only',
      name: 'serviceOriginalsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Coming soon`
  String get serviceComingSoon {
    return Intl.message(
      'Coming soon',
      name: 'serviceComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Not checked`
  String get servicePending {
    return Intl.message(
      'Not checked',
      name: 'servicePending',
      desc: '',
      args: [],
    );
  }

  /// `AI check items`
  String get serviceManage {
    return Intl.message(
      'AI check items',
      name: 'serviceManage',
      desc: '',
      args: [],
    );
  }

  /// `Check all`
  String get serviceCheckAll {
    return Intl.message(
      'Check all',
      name: 'serviceCheckAll',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get upload {
    return Intl.message('Upload', name: 'upload', desc: '', args: []);
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `Used traffic`
  String get usedTraffic {
    return Intl.message(
      'Used traffic',
      name: 'usedTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Total traffic`
  String get totalTraffic {
    return Intl.message(
      'Total traffic',
      name: 'totalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Expiration time`
  String get expireTime {
    return Intl.message(
      'Expiration time',
      name: 'expireTime',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile to get started`
  String get nullProfileDesc {
    return Intl.message(
      'Add a profile to get started',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `English`
  String get en {
    return Intl.message('English', name: 'en', desc: '', args: []);
  }

  /// `Spanish`
  String get es {
    return Intl.message('Spanish', name: 'es', desc: '', args: []);
  }

  /// `French`
  String get fr {
    return Intl.message('French', name: 'fr', desc: '', args: []);
  }

  /// `Japanese`
  String get ja {
    return Intl.message('Japanese', name: 'ja', desc: '', args: []);
  }

  /// `Korean`
  String get ko {
    return Intl.message('Korean', name: 'ko', desc: '', args: []);
  }

  /// `Russian`
  String get ru {
    return Intl.message('Russian', name: 'ru', desc: '', args: []);
  }

  /// `Simplified Chinese`
  String get zhCN {
    return Intl.message('Simplified Chinese', name: 'zhCN', desc: '', args: []);
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Extend`
  String get extend {
    return Intl.message('Extend', name: 'extend', desc: '', args: []);
  }

  /// `Runtime config`
  String get runtimeConfig {
    return Intl.message(
      'Runtime config',
      name: 'runtimeConfig',
      desc: '',
      args: [],
    );
  }

  /// `Allow LAN`
  String get allowLan {
    return Intl.message('Allow LAN', name: 'allowLan', desc: '', args: []);
  }

  /// `Virtual adapter`
  String get tun {
    return Intl.message('Virtual adapter', name: 'tun', desc: '', args: []);
  }

  /// `The virtual adapter works only in administrator mode.`
  String get tunDesc {
    return Intl.message(
      'The virtual adapter works only in administrator mode.',
      name: 'tunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize on exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize on exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Auto launch`
  String get autoLaunch {
    return Intl.message('Auto launch', name: 'autoLaunch', desc: '', args: []);
  }

  /// `Silent launch`
  String get silentLaunch {
    return Intl.message(
      'Silent launch',
      name: 'silentLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Auto run`
  String get autoRun {
    return Intl.message('Auto run', name: 'autoRun', desc: '', args: []);
  }

  /// `Auto run starts the proxy when the app opens.`
  String get autoRunDesc {
    return Intl.message(
      'Auto run starts the proxy when the app opens.',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logcat`
  String get logcat {
    return Intl.message('Logcat', name: 'logcat', desc: '', args: []);
  }

  /// `Turning off Logcat hides the logs entry.`
  String get logcatDesc {
    return Intl.message(
      'Turning off Logcat hides the logs entry.',
      name: 'logcatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto check for updates`
  String get autoCheckUpdate {
    return Intl.message(
      'Auto check for updates',
      name: 'autoCheckUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Verify TLS certificates`
  String get checkCertificate {
    return Intl.message(
      'Verify TLS certificates',
      name: 'checkCertificate',
      desc: '',
      args: [],
    );
  }

  /// `With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.`
  String get checkCertificateDesc {
    return Intl.message(
      'With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.',
      name: 'checkCertificateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Access control`
  String get accessControl {
    return Intl.message(
      'Access control',
      name: 'accessControl',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Add proxy`
  String get customAddProxy {
    return Intl.message(
      'Add proxy',
      name: 'customAddProxy',
      desc: '',
      args: [],
    );
  }

  /// `{members} and {count} more`
  String customGroupMemberSummary(String members, int count) {
    return Intl.message(
      '$members and $count more',
      name: 'customGroupMemberSummary',
      desc: '',
      args: [members, count],
    );
  }

  /// `Used by {count} rules`
  String customGroupRuleUsage(int count) {
    return Intl.message(
      'Used by $count rules',
      name: 'customGroupRuleUsage',
      desc: '',
      args: [count],
    );
  }

  /// `My rules`
  String get customRuleCardTitle {
    return Intl.message(
      'My rules',
      name: 'customRuleCardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add from presets`
  String get customRulePresets {
    return Intl.message(
      'Add from presets',
      name: 'customRulePresets',
      desc: '',
      args: [],
    );
  }

  /// `Groups`
  String get customGroupsLabel {
    return Intl.message(
      'Groups',
      name: 'customGroupsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Preview merged result`
  String get customPreviewMerged {
    return Intl.message(
      'Preview merged result',
      name: 'customPreviewMerged',
      desc: '',
      args: [],
    );
  }

  /// `Custom proxies`
  String get customProxyCardTitle {
    return Intl.message(
      'Custom proxies',
      name: 'customProxyCardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Providers and dialing`
  String get customProvidersAndDialers {
    return Intl.message(
      'Providers and dialing',
      name: 'customProvidersAndDialers',
      desc: '',
      args: [],
    );
  }

  /// `Import from link`
  String get customImportFromLink {
    return Intl.message(
      'Import from link',
      name: 'customImportFromLink',
      desc: '',
      args: [],
    );
  }

  /// `Used by {count} groups`
  String customProxyGroupUsage(int count) {
    return Intl.message(
      'Used by $count groups',
      name: 'customProxyGroupUsage',
      desc: '',
      args: [count],
    );
  }

  /// `Not referenced`
  String get customProxyUnreferenced {
    return Intl.message(
      'Not referenced',
      name: 'customProxyUnreferenced',
      desc: '',
      args: [],
    );
  }

  /// `Proxies from the subscription appear alongside these proxies.`
  String get customProxySubscriptionNote {
    return Intl.message(
      'Proxies from the subscription appear alongside these proxies.',
      name: 'customProxySubscriptionNote',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `seconds`
  String get seconds {
    return Intl.message('seconds', name: 'seconds', desc: '', args: []);
  }

  /// `QR code`
  String get qrcode {
    return Intl.message('QR code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan the binding QR code`
  String get qrcodeDesc {
    return Intl.message(
      'Scan the binding QR code',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Link`
  String get link {
    return Intl.message('Link', name: 'link', desc: '', args: []);
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please enter the profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please enter the profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rename`
  String get rename {
    return Intl.message('Rename', name: 'rename', desc: '', args: []);
  }

  /// `Please enter the profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please enter the profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid profile URL`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid profile URL',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto update`
  String get autoUpdate {
    return Intl.message('Auto update', name: 'autoUpdate', desc: '', args: []);
  }

  /// `Please enter the auto-update interval`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter the auto-update interval',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid interval`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid interval',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Theme mode`
  String get themeMode {
    return Intl.message('Theme mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Theme color`
  String get themeColor {
    return Intl.message('Theme color', name: 'themeColor', desc: '', args: []);
  }

  /// `Beta`
  String get preview {
    return Intl.message('Beta', name: 'preview', desc: '', args: []);
  }

  /// `Join the beta`
  String get betaChannel {
    return Intl.message(
      'Join the beta',
      name: 'betaChannel',
      desc: '',
      args: [],
    );
  }

  /// `Try new features early; you can leave at any time, though they may be less stable.`
  String get betaChannelDesc {
    return Intl.message(
      'Try new features early; you can leave at any time, though they may be less stable.',
      name: 'betaChannelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Join the beta`
  String get betaChannelConfirmTitle {
    return Intl.message(
      'Join the beta',
      name: 'betaChannelConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Beta versions may be less stable. You can leave at any time by turning off Join the beta; after that, you will receive stable updates only.`
  String get betaChannelConfirmDesc {
    return Intl.message(
      'Beta versions may be less stable. You can leave at any time by turning off Join the beta; after that, you will receive stable updates only.',
      name: 'betaChannelConfirmDesc',
      desc: '',
      args: [],
    );
  }

  /// `Beta update available`
  String get betaReleaseTitle {
    return Intl.message(
      'Beta update available',
      name: 'betaReleaseTitle',
      desc: '',
      args: [],
    );
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Import from link`
  String get importFromLink {
    return Intl.message(
      'Import from link',
      name: 'importFromLink',
      desc: '',
      args: [],
    );
  }

  /// `Send from phone`
  String get sendFromPhone {
    return Intl.message(
      'Send from phone',
      name: 'sendFromPhone',
      desc: '',
      args: [],
    );
  }

  /// `Scan the code with your phone's camera and paste the link on the page that opens. Both devices need to be on the same network.`
  String get sendFromPhoneTip {
    return Intl.message(
      'Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network.',
      name: 'sendFromPhoneTip',
      desc: '',
      args: [],
    );
  }

  /// `This device is not connected to a local network`
  String get sendFromPhoneNoNetwork {
    return Intl.message(
      'This device is not connected to a local network',
      name: 'sendFromPhoneNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Receiving a link from your phone needs the Nearby devices permission, which lets 天机云 reach the local network. Turn it on in the app's settings.`
  String get sendFromPhonePermissionDenied {
    return Intl.message(
      'Receiving a link from your phone needs the Nearby devices permission, which lets 天机云 reach the local network. Turn it on in the app\'s settings.',
      name: 'sendFromPhonePermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Send a link to 天机云`
  String get sendFromPhonePageTitle {
    return Intl.message(
      'Send a link to 天机云',
      name: 'sendFromPhonePageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link or proxy share link`
  String get sendFromPhonePageHint {
    return Intl.message(
      'Subscription link or proxy share link',
      name: 'sendFromPhonePageHint',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `Sent. Confirm the import on the other device.`
  String get sendFromPhonePageSent {
    return Intl.message(
      'Sent. Confirm the import on the other device.',
      name: 'sendFromPhonePageSent',
      desc: '',
      args: [],
    );
  }

  /// `Import the link from your phone?`
  String get sendFromPhoneConfirmTitle {
    return Intl.message(
      'Import the link from your phone?',
      name: 'sendFromPhoneConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Scan with 天机云 on another device to import this profile.`
  String get shareQrcodeTip {
    return Intl.message(
      'Scan with 天机云 on another device to import this profile.',
      name: 'shareQrcodeTip',
      desc: '',
      args: [],
    );
  }

  /// `This link is too long for a QR code. Use Copy link instead.`
  String get qrcodeTooLongTip {
    return Intl.message(
      'This link is too long for a QR code. Use Copy link instead.',
      name: 'qrcodeTooLongTip',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Do you want to create a profile from {url}?`
  String createProfileFromUrlTip(Object url) {
    return Intl.message(
      'Do you want to create a profile from $url?',
      name: 'createProfileFromUrlTip',
      desc: '',
      args: [url],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Please upload a valid QR code`
  String get pleaseUploadValidQrcode {
    return Intl.message(
      'Please upload a valid QR code',
      name: 'pleaseUploadValidQrcode',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist mode`
  String get blacklistMode {
    return Intl.message(
      'Blacklist mode',
      name: 'blacklistMode',
      desc: '',
      args: [],
    );
  }

  /// `Whitelist mode`
  String get whitelistMode {
    return Intl.message(
      'Whitelist mode',
      name: 'whitelistMode',
      desc: '',
      args: [],
    );
  }

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Deselect all`
  String get cancelSelectAll {
    return Intl.message(
      'Deselect all',
      name: 'cancelSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `App access control`
  String get appAccessControl {
    return Intl.message(
      'App access control',
      name: 'appAccessControl',
      desc: '',
      args: [],
    );
  }

  /// `Only selected apps go through the VPN`
  String get accessControlAllowDesc {
    return Intl.message(
      'Only selected apps go through the VPN',
      name: 'accessControlAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected apps are excluded from the VPN`
  String get accessControlNotAllowDesc {
    return Intl.message(
      'Selected apps are excluded from the VPN',
      name: 'accessControlNotAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `App access control is disabled`
  String get accessControlDisabledDesc {
    return Intl.message(
      'App access control is disabled',
      name: 'accessControlDisabledDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, other{{count} selected}}`
  String accessControlSelectedCount(num count) {
    return Intl.plural(
      count,
      other: '$count selected',
      name: 'accessControlSelectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `Log level`
  String get logLevel {
    return Intl.message('Log level', name: 'logLevel', desc: '', args: []);
  }

  /// `Show`
  String get show {
    return Intl.message('Show', name: 'show', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System proxy`
  String get systemProxy {
    return Intl.message(
      'System proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Safe mode`
  String get safeMode {
    return Intl.message('Safe mode', name: 'safeMode', desc: '', args: []);
  }

  /// `{appName} (Safe mode)`
  String safeModeAppTitle(Object appName) {
    return Intl.message(
      '$appName (Safe mode)',
      name: 'safeModeAppTitle',
      desc: '',
      args: [appName],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Tab animation`
  String get tabAnimation {
    return Intl.message(
      'Tab animation',
      name: 'tabAnimation',
      desc: '',
      args: [],
    );
  }

  /// `A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.`
  String get desc {
    return Intl.message(
      'A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Starting VPN…`
  String get startVpn {
    return Intl.message('Starting VPN…', name: 'startVpn', desc: '', args: []);
  }

  /// `Stopping VPN…`
  String get stopVpn {
    return Intl.message('Stopping VPN…', name: 'stopVpn', desc: '', args: []);
  }

  /// `Local network permission denied: using the gvisor stack, LAN is unreachable.`
  String get localNetworkDeniedTip {
    return Intl.message(
      'Local network permission denied: using the gvisor stack, LAN is unreachable.',
      name: 'localNetworkDeniedTip',
      desc: '',
      args: [],
    );
  }

  /// `Compatibility mode`
  String get compatible {
    return Intl.message(
      'Compatibility mode',
      name: 'compatible',
      desc: '',
      args: [],
    );
  }

  /// `The current proxy group cannot be selected`
  String get notSelectedTip {
    return Intl.message(
      'The current proxy group cannot be selected',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `Failed to switch proxy; the previous selection has been restored`
  String get changeProxyFailedTip {
    return Intl.message(
      'Failed to switch proxy; the previous selection has been restored',
      name: 'changeProxyFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save the change; it has been rolled back`
  String get databaseWriteFailedTip {
    return Intl.message(
      'Failed to save the change; it has been rolled back',
      name: 'databaseWriteFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Tip`
  String get tip {
    return Intl.message('Tip', name: 'tip', desc: '', args: []);
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
  }

  /// `Backup successful`
  String get backupSuccess {
    return Intl.message(
      'Backup successful',
      name: 'backupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No info`
  String get noInfo {
    return Intl.message('No info', name: 'noInfo', desc: '', args: []);
  }

  /// `Please bind WebDAV`
  String get pleaseBindWebDAV {
    return Intl.message(
      'Please bind WebDAV',
      name: 'pleaseBindWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity: `
  String get connectivity {
    return Intl.message(
      'Connectivity: ',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV configuration`
  String get webDAVConfiguration {
    return Intl.message(
      'WebDAV configuration',
      name: 'webDAVConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Please enter a valid WebDAV address`
  String get addressTip {
    return Intl.message(
      'Please enter a valid WebDAV address',
      name: 'addressTip',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Authentication`
  String get authentication {
    return Intl.message(
      'Authentication',
      name: 'authentication',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy is not applied while authentication is on.`
  String get authenticationSystemProxyDesc {
    return Intl.message(
      'The system proxy is not applied while authentication is on.',
      name: 'authenticationSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Check for updates`
  String get checkUpdate {
    return Intl.message(
      'Check for updates',
      name: 'checkUpdate',
      desc: '',
      args: [],
    );
  }

  /// `New version found`
  String get discoverNewVersion {
    return Intl.message(
      'New version found',
      name: 'discoverNewVersion',
      desc: '',
      args: [],
    );
  }

  /// `The app is already up to date`
  String get checkUpdateError {
    return Intl.message(
      'The app is already up to date',
      name: 'checkUpdateError',
      desc: '',
      args: [],
    );
  }

  /// `Too many update checks. Please try again later`
  String get checkUpdateTooFrequent {
    return Intl.message(
      'Too many update checks. Please try again later',
      name: 'checkUpdateTooFrequent',
      desc: '',
      args: [],
    );
  }

  /// `Download`
  String get goDownload {
    return Intl.message('Download', name: 'goDownload', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Region`
  String get country {
    return Intl.message('Region', name: 'country', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Allow apps to bypass VPN`
  String get allowBypass {
    return Intl.message(
      'Allow apps to bypass VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `External controller`
  String get externalController {
    return Intl.message(
      'External controller',
      name: 'externalController',
      desc: '',
      args: [],
    );
  }

  /// `The external controller lets you control the core on port 9090.`
  String get externalControllerDesc {
    return Intl.message(
      'The external controller lets you control the core on port 9090.',
      name: 'externalControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `External controller secret`
  String get externalControllerSecret {
    return Intl.message(
      'External controller secret',
      name: 'externalControllerSecret',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 traffic is received only while IPv6 is on.`
  String get ipv6Desc {
    return Intl.message(
      'IPv6 traffic is received only while IPv6 is on.',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Startup and background`
  String get startupAndBackground {
    return Intl.message(
      'Startup and background',
      name: 'startupAndBackground',
      desc: '',
      args: [],
    );
  }

  /// `Requests and updates`
  String get requestsAndUpdates {
    return Intl.message(
      'Requests and updates',
      name: 'requestsAndUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Logs and diagnostics`
  String get logsAndDiagnostics {
    return Intl.message(
      'Logs and diagnostics',
      name: 'logsAndDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `User-Agent`
  String get userAgent {
    return Intl.message('User-Agent', name: 'userAgent', desc: '', args: []);
  }

  /// `Unified delay`
  String get unifiedDelay {
    return Intl.message(
      'Unified delay',
      name: 'unifiedDelay',
      desc: '',
      args: [],
    );
  }

  /// `TCP concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Geo low-memory mode`
  String get geodataLoader {
    return Intl.message(
      'Geo low-memory mode',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `Recent requests`
  String get recentRequests {
    return Intl.message(
      'Recent requests',
      name: 'recentRequests',
      desc: '',
      args: [],
    );
  }

  /// `Find process`
  String get findProcessMode {
    return Intl.message(
      'Find process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
  }

  /// `Init`
  String get init {
    return Intl.message('Init', name: 'init', desc: '', args: []);
  }

  /// `Never expires`
  String get infiniteTime {
    return Intl.message(
      'Never expires',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections & Requests`
  String get connectionsAndRequests {
    return Intl.message(
      'Connections & Requests',
      name: 'connectionsAndRequests',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `Live`
  String get connectionsLiveShort {
    return Intl.message(
      'Live',
      name: 'connectionsLiveShort',
      desc: '',
      args: [],
    );
  }

  /// `Live connections`
  String get liveConnections {
    return Intl.message(
      'Live connections',
      name: 'liveConnections',
      desc: '',
      args: [],
    );
  }

  /// `Inbound`
  String get inbound {
    return Intl.message('Inbound', name: 'inbound', desc: '', args: []);
  }

  /// `Intranet IP`
  String get intranetIP {
    return Intl.message('Intranet IP', name: 'intranetIP', desc: '', args: []);
  }

  /// `View`
  String get view {
    return Intl.message('View', name: 'view', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Couldn't copy to the clipboard. The selection may be too large`
  String get clipboardWriteFailed {
    return Intl.message(
      'Couldn\'t copy to the clipboard. The selection may be too large',
      name: 'clipboardWriteFailed',
      desc: '',
      args: [],
    );
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `Test URL`
  String get testUrl {
    return Intl.message('Test URL', name: 'testUrl', desc: '', args: []);
  }

  /// `Delay test timeout`
  String get delayTestTimeout {
    return Intl.message(
      'Delay test timeout',
      name: 'delayTestTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Hide from recent tasks`
  String get exclude {
    return Intl.message(
      'Hide from recent tasks',
      name: 'exclude',
      desc: '',
      args: [],
    );
  }

  /// `Compact`
  String get compact {
    return Intl.message('Compact', name: 'compact', desc: '', args: []);
  }

  /// `Tab`
  String get tab {
    return Intl.message('Tab', name: 'tab', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Style`
  String get style {
    return Intl.message('Style', name: 'style', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Columns`
  String get columns {
    return Intl.message('Columns', name: 'columns', desc: '', args: []);
  }

  /// `Proxy group`
  String get proxyGroup {
    return Intl.message('Proxy group', name: 'proxyGroup', desc: '', args: []);
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External link`
  String get externalLink {
    return Intl.message(
      'External link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Other contributors`
  String get otherContributors {
    return Intl.message(
      'Other contributors',
      name: 'otherContributors',
      desc: '',
      args: [],
    );
  }

  /// `App icon design`
  String get appIconDesign {
    return Intl.message(
      'App icon design',
      name: 'appIconDesign',
      desc: '',
      args: [],
    );
  }

  /// `Auto close connections`
  String get autoCloseConnections {
    return Intl.message(
      'Auto close connections',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Only count proxy traffic`
  String get onlyStatisticsProxy {
    return Intl.message(
      'Only count proxy traffic',
      name: 'onlyStatisticsProxy',
      desc: '',
      args: [],
    );
  }

  /// `Stop button in notification`
  String get showNotificationStopAction {
    return Intl.message(
      'Stop button in notification',
      name: 'showNotificationStopAction',
      desc: '',
      args: [],
    );
  }

  /// `Pure black mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure black mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// `Sidebar`
  String get sidebar {
    return Intl.message('Sidebar', name: 'sidebar', desc: '', args: []);
  }

  /// `Compact sidebar`
  String get compactSidebar {
    return Intl.message(
      'Compact sidebar',
      name: 'compactSidebar',
      desc: '',
      args: [],
    );
  }

  /// `Background blur`
  String get backgroundBlur {
    return Intl.message(
      'Background blur',
      name: 'backgroundBlur',
      desc: '',
      args: [],
    );
  }

  /// `Liquid Glass`
  String get liquidGlass {
    return Intl.message(
      'Liquid Glass',
      name: 'liquidGlass',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive interval`
  String get keepAliveIntervalDesc {
    return Intl.message(
      'TCP keep-alive interval',
      name: 'keepAliveIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// ` entries`
  String get entries {
    return Intl.message(' entries', name: 'entries', desc: '', args: []);
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Mode`
  String get mode {
    return Intl.message('Mode', name: 'mode', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `Action`
  String get action {
    return Intl.message('Action', name: 'action', desc: '', args: []);
  }

  /// `Smart selection`
  String get intelligentSelected {
    return Intl.message(
      'Smart selection',
      name: 'intelligentSelected',
      desc: '',
      args: [],
    );
  }

  /// `Import from clipboard`
  String get clipboardImport {
    return Intl.message(
      'Import from clipboard',
      name: 'clipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `No package names found in the clipboard`
  String get clipboardNoPackageNames {
    return Intl.message(
      'No package names found in the clipboard',
      name: 'clipboardNoPackageNames',
      desc: '',
      args: [],
    );
  }

  /// `Export to clipboard`
  String get clipboardExport {
    return Intl.message(
      'Export to clipboard',
      name: 'clipboardExport',
      desc: '',
      args: [],
    );
  }

  /// `Layout`
  String get layout {
    return Intl.message('Layout', name: 'layout', desc: '', args: []);
  }

  /// `Tight`
  String get tight {
    return Intl.message('Tight', name: 'tight', desc: '', args: []);
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Ultra`
  String get ultra {
    return Intl.message('Ultra', name: 'ultra', desc: '', args: []);
  }

  /// `Loose`
  String get loose {
    return Intl.message('Loose', name: 'loose', desc: '', args: []);
  }

  /// `Sort profiles`
  String get profilesSort {
    return Intl.message(
      'Sort profiles',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message('Start', name: 'start', desc: '', args: []);
  }

  /// `Run time`
  String get runTime {
    return Intl.message('Run time', name: 'runTime', desc: '', args: []);
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Enabled`
  String get enabled {
    return Intl.message('Enabled', name: 'enabled', desc: '', args: []);
  }

  /// `Disabled`
  String get disabled {
    return Intl.message('Disabled', name: 'disabled', desc: '', args: []);
  }

  /// `UWP loopback exemption`
  String get loopback {
    return Intl.message(
      'UWP loopback exemption',
      name: 'loopback',
      desc: '',
      args: [],
    );
  }

  /// `External resources`
  String get providers {
    return Intl.message(
      'External resources',
      name: 'providers',
      desc: '',
      args: [],
    );
  }

  /// `Proxy providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule providers`
  String get ruleProviders {
    return Intl.message(
      'Rule providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `Only remote providers are supported`
  String get providerUrlTip {
    return Intl.message(
      'Only remote providers are supported',
      name: 'providerUrlTip',
      desc: '',
      args: [],
    );
  }

  /// `The rule set has no usable entries`
  String get ruleSetEmptyTip {
    return Intl.message(
      'The rule set has no usable entries',
      name: 'ruleSetEmptyTip',
      desc: '',
      args: [],
    );
  }

  /// `The rule set mixes domains and IP ranges, so its type cannot be told`
  String get ruleSetMixedTip {
    return Intl.message(
      'The rule set mixes domains and IP ranges, so its type cannot be told',
      name: 'ruleSetMixedTip',
      desc: '',
      args: [],
    );
  }

  /// `This mrs file cannot be read`
  String get ruleSetInvalidTip {
    return Intl.message(
      'This mrs file cannot be read',
      name: 'ruleSetInvalidTip',
      desc: '',
      args: [],
    );
  }

  /// `Subscription info`
  String get subscriptionInfo {
    return Intl.message(
      'Subscription info',
      name: 'subscriptionInfo',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get server {
    return Intl.message('Server', name: 'server', desc: '', args: []);
  }

  /// `Sync interval (minutes)`
  String get ntpInterval {
    return Intl.message(
      'Sync interval (minutes)',
      name: 'ntpInterval',
      desc: '',
      args: [],
    );
  }

  /// `Dialer proxy`
  String get dialerProxy {
    return Intl.message(
      'Dialer proxy',
      name: 'dialerProxy',
      desc: '',
      args: [],
    );
  }

  /// `Write to system`
  String get writeToSystem {
    return Intl.message(
      'Write to system',
      name: 'writeToSystem',
      desc: '',
      args: [],
    );
  }

  /// `Write to system also sets the system clock; Android ignores it.`
  String get writeToSystemDesc {
    return Intl.message(
      'Write to system also sets the system clock; Android ignores it.',
      name: 'writeToSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Sniffer`
  String get sniffer {
    return Intl.message('Sniffer', name: 'sniffer', desc: '', args: []);
  }

  /// `Override destination`
  String get overrideDestination {
    return Intl.message(
      'Override destination',
      name: 'overrideDestination',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS mapping`
  String get forceDnsMapping {
    return Intl.message(
      'Force DNS mapping',
      name: 'forceDnsMapping',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS mapping also sniffs connections whose domain came from a DNS mapping.`
  String get forceDnsMappingDesc {
    return Intl.message(
      'Force DNS mapping also sniffs connections whose domain came from a DNS mapping.',
      name: 'forceDnsMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Parse pure IP`
  String get parsePureIp {
    return Intl.message(
      'Parse pure IP',
      name: 'parsePureIp',
      desc: '',
      args: [],
    );
  }

  /// `Force domains`
  String get forceDomain {
    return Intl.message(
      'Force domains',
      name: 'forceDomain',
      desc: '',
      args: [],
    );
  }

  /// `Force domains are sniffed too; other connections that already have a domain are left alone.`
  String get forceDomainDesc {
    return Intl.message(
      'Force domains are sniffed too; other connections that already have a domain are left alone.',
      name: 'forceDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip domains`
  String get skipDomain {
    return Intl.message('Skip domains', name: 'skipDomain', desc: '', args: []);
  }

  /// `Skip source addresses`
  String get skipSrcAddress {
    return Intl.message(
      'Skip source addresses',
      name: 'skipSrcAddress',
      desc: '',
      args: [],
    );
  }

  /// `Skip destination addresses`
  String get skipDstAddress {
    return Intl.message(
      'Skip destination addresses',
      name: 'skipDstAddress',
      desc: '',
      args: [],
    );
  }

  /// `Protocols`
  String get sniffProtocols {
    return Intl.message(
      'Protocols',
      name: 'sniffProtocols',
      desc: '',
      args: [],
    );
  }

  /// `Ports`
  String get ports {
    return Intl.message('Ports', name: 'ports', desc: '', args: []);
  }

  /// `Override entries`
  String get overrideEntries {
    return Intl.message(
      'Override entries',
      name: 'overrideEntries',
      desc: '',
      args: [],
    );
  }

  /// `Add override entry`
  String get addOverrideEntry {
    return Intl.message(
      'Add override entry',
      name: 'addOverrideEntry',
      desc: '',
      args: [],
    );
  }

  /// `Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile's own setting. Custom profiles set their DNS in their content.`
  String get dnsOverrideDesc {
    return Intl.message(
      'Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile\'s own setting. Custom profiles set their DNS in their content.',
      name: 'dnsOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `settings`
  String get settingEntries {
    return Intl.message('settings', name: 'settingEntries', desc: '', args: []);
  }

  /// `Add setting`
  String get addSettingEntry {
    return Intl.message(
      'Add setting',
      name: 'addSettingEntry',
      desc: '',
      args: [],
    );
  }

  /// `Applies to this profile only; anything not added uses its default.`
  String get profileSettingsDesc {
    return Intl.message(
      'Applies to this profile only; anything not added uses its default.',
      name: 'profileSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Health check`
  String get healthCheck {
    return Intl.message(
      'Health check',
      name: 'healthCheck',
      desc: '',
      args: [],
    );
  }

  /// `Discard the changes?`
  String get discardChanges {
    return Intl.message(
      'Discard the changes?',
      name: 'discardChanges',
      desc: '',
      args: [],
    );
  }

  /// `Quick edit`
  String get quickEdit {
    return Intl.message('Quick edit', name: 'quickEdit', desc: '', args: []);
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `With DNS off, the system DNS is used.`
  String get statusDesc {
    return Intl.message(
      'With DNS off, the system DNS is used.',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules`
  String get respectRules {
    return Intl.message(
      'Respect rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.`
  String get respectRulesDesc {
    return Intl.message(
      'Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS mode`
  String get dnsMode {
    return Intl.message('DNS mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `Fake-IP range`
  String get fakeipRange {
    return Intl.message(
      'Fake-IP range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP filter`
  String get fakeipFilter {
    return Intl.message(
      'Fake-IP filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `Use hosts`
  String get useHosts {
    return Intl.message('Use hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Use system hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use system hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Fallback filter`
  String get fallbackFilter {
    return Intl.message(
      'Fallback filter',
      name: 'fallbackFilter',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get domain {
    return Intl.message('Domain', name: 'domain', desc: '', args: []);
  }

  /// `Listen routing mark`
  String get listenRoutingMark {
    return Intl.message(
      'Listen routing mark',
      name: 'listenRoutingMark',
      desc: '',
      args: [],
    );
  }

  /// `Listen routing mark works only on Linux.`
  String get listenRoutingMarkDesc {
    return Intl.message(
      'Listen routing mark works only on Linux.',
      name: 'listenRoutingMarkDesc',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 timeout (ms)`
  String get ipv6Timeout {
    return Intl.message(
      'IPv6 timeout (ms)',
      name: 'ipv6Timeout',
      desc: '',
      args: [],
    );
  }

  /// `Cache algorithm`
  String get cacheAlgorithm {
    return Intl.message(
      'Cache algorithm',
      name: 'cacheAlgorithm',
      desc: '',
      args: [],
    );
  }

  /// `Cache size`
  String get cacheMaxSize {
    return Intl.message('Cache size', name: 'cacheMaxSize', desc: '', args: []);
  }

  /// `Fake-IP range (IPv6)`
  String get fakeipRange6 {
    return Intl.message(
      'Fake-IP range (IPv6)',
      name: 'fakeipRange6',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP filter mode`
  String get fakeipFilterMode {
    return Intl.message(
      'Fake-IP filter mode',
      name: 'fakeipFilterMode',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP TTL`
  String get fakeipTtl {
    return Intl.message('Fake-IP TTL', name: 'fakeipTtl', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Show/Hide`
  String get actionView {
    return Intl.message('Show/Hide', name: 'actionView', desc: '', args: []);
  }

  /// `Start/Stop`
  String get actionStart {
    return Intl.message('Start/Stop', name: 'actionStart', desc: '', args: []);
  }

  /// `Switch mode`
  String get actionMode {
    return Intl.message('Switch mode', name: 'actionMode', desc: '', args: []);
  }

  /// `System proxy`
  String get actionProxy {
    return Intl.message(
      'System proxy',
      name: 'actionProxy',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter`
  String get actionTun {
    return Intl.message(
      'Virtual adapter',
      name: 'actionTun',
      desc: '',
      args: [],
    );
  }

  /// `Rule mode`
  String get actionRuleMode {
    return Intl.message(
      'Rule mode',
      name: 'actionRuleMode',
      desc: '',
      args: [],
    );
  }

  /// `Global mode`
  String get actionGlobalMode {
    return Intl.message(
      'Global mode',
      name: 'actionGlobalMode',
      desc: '',
      args: [],
    );
  }

  /// `Direct mode`
  String get actionDirectMode {
    return Intl.message(
      'Direct mode',
      name: 'actionDirectMode',
      desc: '',
      args: [],
    );
  }

  /// `Test all delays`
  String get actionDelayTest {
    return Intl.message(
      'Test all delays',
      name: 'actionDelayTest',
      desc: '',
      args: [],
    );
  }

  /// `Update profiles`
  String get actionUpdateProfiles {
    return Intl.message(
      'Update profiles',
      name: 'actionUpdateProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Disclaimer`
  String get disclaimer {
    return Intl.message('Disclaimer', name: 'disclaimer', desc: '', args: []);
  }

  /// `Before using 天机云 ("the Software"), please read this statement carefully and make sure you understand it. Tapping "Agree" means you have read and understood what follows. If you do not want to continue, tap "Exit".`
  String get disclaimerDesc {
    return Intl.message(
      'Before using 天机云 ("the Software"), please read this statement carefully and make sure you understand it. Tapping "Agree" means you have read and understood what follows. If you do not want to continue, tap "Exit".',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nature of the software`
  String get disclaimerSoftwareTitle {
    return Intl.message(
      'Nature of the software',
      name: 'disclaimerSoftwareTitle',
      desc: '',
      args: [],
    );
  }

  /// `The Software is an open-source network proxy client built on the Clash.Meta (mihomo) core. It only provides local tooling such as configuration management, rule-based routing, and traffic forwarding.`
  String get disclaimerSoftwareContent {
    return Intl.message(
      'The Software is an open-source network proxy client built on the Clash.Meta (mihomo) core. It only provides local tooling such as configuration management, rule-based routing, and traffic forwarding.',
      name: 'disclaimerSoftwareContent',
      desc: '',
      args: [],
    );
  }

  /// `The Software itself does not provide any proxy server, node, subscription, or network access service, and has no partnership, agency, or guarantee relationship with any provider of such services.`
  String get disclaimerNoServiceStatement {
    return Intl.message(
      'The Software itself does not provide any proxy server, node, subscription, or network access service, and has no partnership, agency, or guarantee relationship with any provider of such services.',
      name: 'disclaimerNoServiceStatement',
      desc: '',
      args: [],
    );
  }

  /// `About use`
  String get disclaimerUsageTitle {
    return Intl.message(
      'About use',
      name: 'disclaimerUsageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software's developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.`
  String get disclaimerUsageContent {
    return Intl.message(
      'Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software\'s developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.',
      name: 'disclaimerUsageContent',
      desc: '',
      args: [],
    );
  }

  /// `Your responsibility`
  String get disclaimerResponsibilityTitle {
    return Intl.message(
      'Your responsibility',
      name: 'disclaimerResponsibilityTitle',
      desc: '',
      args: [],
    );
  }

  /// `You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.`
  String get disclaimerResponsibilityContent {
    return Intl.message(
      'You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.',
      name: 'disclaimerResponsibilityContent',
      desc: '',
      args: [],
    );
  }

  /// `Third-party content`
  String get disclaimerThirdPartyTitle {
    return Intl.message(
      'Third-party content',
      name: 'disclaimerThirdPartyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.`
  String get disclaimerThirdPartyContent {
    return Intl.message(
      'Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.',
      name: 'disclaimerThirdPartyContent',
      desc: '',
      args: [],
    );
  }

  /// `No warranty`
  String get disclaimerWarrantyTitle {
    return Intl.message(
      'No warranty',
      name: 'disclaimerWarrantyTitle',
      desc: '',
      args: [],
    );
  }

  /// `The Software is provided "as is" and "as available", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.`
  String get disclaimerWarrantyContent {
    return Intl.message(
      'The Software is provided "as is" and "as available", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.',
      name: 'disclaimerWarrantyContent',
      desc: '',
      args: [],
    );
  }

  /// `Limitation of liability`
  String get disclaimerLiabilityTitle {
    return Intl.message(
      'Limitation of liability',
      name: 'disclaimerLiabilityTitle',
      desc: '',
      args: [],
    );
  }

  /// `To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.`
  String get disclaimerLiabilityContent {
    return Intl.message(
      'To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.',
      name: 'disclaimerLiabilityContent',
      desc: '',
      args: [],
    );
  }

  /// `Data collection and privacy`
  String get disclaimerPrivacyTitle {
    return Intl.message(
      'Data collection and privacy',
      name: 'disclaimerPrivacyTitle',
      desc: '',
      args: [],
    );
  }

  /// `The Software does not collect or upload your subscription URLs, node details, configuration content, visited websites, connection records, traffic content, or logs. This data stays on your device and the developers have no access to it.\n\nThe Software only reaches the network when you use a feature that needs it, such as fetching the subscription URL you provided when updating a profile, or contacting GitHub when checking for updates.\n\nThe Software includes no analytics or crash reporting service on any platform.`
  String get disclaimerPrivacyContent {
    return Intl.message(
      'The Software does not collect or upload your subscription URLs, node details, configuration content, visited websites, connection records, traffic content, or logs. This data stays on your device and the developers have no access to it.\n\nThe Software only reaches the network when you use a feature that needs it, such as fetching the subscription URL you provided when updating a profile, or contacting GitHub when checking for updates.\n\nThe Software includes no analytics or crash reporting service on any platform.',
      name: 'disclaimerPrivacyContent',
      desc: '',
      args: [],
    );
  }

  /// `Open-source license`
  String get disclaimerLicenseTitle {
    return Intl.message(
      'Open-source license',
      name: 'disclaimerLicenseTitle',
      desc: '',
      args: [],
    );
  }

  /// `The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.`
  String get disclaimerLicenseContent {
    return Intl.message(
      'The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.',
      name: 'disclaimerLicenseContent',
      desc: '',
      args: [],
    );
  }

  /// `Changes to this statement`
  String get disclaimerChangesTitle {
    return Intl.message(
      'Changes to this statement',
      name: 'disclaimerChangesTitle',
      desc: '',
      args: [],
    );
  }

  /// `This statement may be revised in later releases; each release carries the version that applies to it.`
  String get disclaimerChangesContent {
    return Intl.message(
      'This statement may be revised in later releases; each release carries the version that applies to it.',
      name: 'disclaimerChangesContent',
      desc: '',
      args: [],
    );
  }

  /// `Relation to the open-source license`
  String get disclaimerAcceptTitle {
    return Intl.message(
      'Relation to the open-source license',
      name: 'disclaimerAcceptTitle',
      desc: '',
      args: [],
    );
  }

  /// `This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.`
  String get disclaimerAcceptContent {
    return Intl.message(
      'This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.',
      name: 'disclaimerAcceptContent',
      desc: '',
      args: [],
    );
  }

  /// `Restate the statement`
  String get disclaimerRestateTitle {
    return Intl.message(
      'Restate the statement',
      name: 'disclaimerRestateTitle',
      desc: '',
      args: [],
    );
  }

  /// `To confirm you understand, enter the following statement in full in the field below:`
  String get disclaimerRestateTip {
    return Intl.message(
      'To confirm you understand, enter the following statement in full in the field below:',
      name: 'disclaimerRestateTip',
      desc: '',
      args: [],
    );
  }

  /// `Enter the statement above`
  String get disclaimerRestateHint {
    return Intl.message(
      'Enter the statement above',
      name: 'disclaimerRestateHint',
      desc: '',
      args: [],
    );
  }

  /// `Does not match the statement`
  String get disclaimerRestateMismatch {
    return Intl.message(
      'Does not match the statement',
      name: 'disclaimerRestateMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Confirm the statement`
  String get disclaimerAcknowledgeTitle {
    return Intl.message(
      'Confirm the statement',
      name: 'disclaimerAcknowledgeTitle',
      desc: '',
      args: [],
    );
  }

  /// `To confirm you understand, read the following statement and check the box below:`
  String get disclaimerAcknowledgeTip {
    return Intl.message(
      'To confirm you understand, read the following statement and check the box below:',
      name: 'disclaimerAcknowledgeTip',
      desc: '',
      args: [],
    );
  }

  /// `I have read and understand this statement`
  String get disclaimerAcknowledgeLabel {
    return Intl.message(
      'I have read and understand this statement',
      name: 'disclaimerAcknowledgeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get agree {
    return Intl.message('Agree', name: 'agree', desc: '', args: []);
  }

  /// `Hotkey management`
  String get hotkeyManagement {
    return Intl.message(
      'Hotkey management',
      name: 'hotkeyManagement',
      desc: '',
      args: [],
    );
  }

  /// `Global hotkeys work even while the window is hidden. Tap an action to record its key combination.`
  String get hotkeyDesc {
    return Intl.message(
      'Global hotkeys work even while the window is hidden. Tap an action to record its key combination.',
      name: 'hotkeyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not set`
  String get hotkeyNotSet {
    return Intl.message('Not set', name: 'hotkeyNotSet', desc: '', args: []);
  }

  /// `Press a key combination`
  String get pressKeyboard {
    return Intl.message(
      'Press a key combination',
      name: 'pressKeyboard',
      desc: '',
      args: [],
    );
  }

  /// `Include at least one of {modifiers}`
  String hotkeyNeedsModifier(Object modifiers) {
    return Intl.message(
      'Include at least one of $modifiers',
      name: 'hotkeyNeedsModifier',
      desc: '',
      args: [modifiers],
    );
  }

  /// `Already used by “{action}”. Choose another shortcut.`
  String hotkeyConflictWith(Object action) {
    return Intl.message(
      'Already used by “$action”. Choose another shortcut.',
      name: 'hotkeyConflictWith',
      desc: '',
      args: [action],
    );
  }

  /// `Not registered, it may be taken by another app`
  String get hotkeyUnavailable {
    return Intl.message(
      'Not registered, it may be taken by another app',
      name: 'hotkeyUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `No network`
  String get noNetwork {
    return Intl.message('No network', name: 'noNetwork', desc: '', args: []);
  }

  /// `Export logs`
  String get exportLogs {
    return Intl.message('Export logs', name: 'exportLogs', desc: '', args: []);
  }

  /// `Export`
  String get exportShort {
    return Intl.message('Export', name: 'exportShort', desc: '', args: []);
  }

  /// `Export successful`
  String get exportSuccess {
    return Intl.message(
      'Export successful',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Icon style`
  String get iconStyle {
    return Intl.message('Icon style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Filled`
  String get iconStyleFilled {
    return Intl.message('Filled', name: 'iconStyleFilled', desc: '', args: []);
  }

  /// `Plain`
  String get iconStylePlain {
    return Intl.message('Plain', name: 'iconStylePlain', desc: '', args: []);
  }

  /// `Hidden`
  String get iconStyleHidden {
    return Intl.message('Hidden', name: 'iconStyleHidden', desc: '', args: []);
  }

  /// `Filter`
  String get filter {
    return Intl.message('Filter', name: 'filter', desc: '', args: []);
  }

  /// `Group by`
  String get groupBy {
    return Intl.message('Group by', name: 'groupBy', desc: '', args: []);
  }

  /// `Hide timed-out proxies`
  String get hideTimeoutProxies {
    return Intl.message(
      'Hide timed-out proxies',
      name: 'hideTimeoutProxies',
      desc: '',
      args: [],
    );
  }

  /// `Stack mode`
  String get stackMode {
    return Intl.message('Stack mode', name: 'stackMode', desc: '', args: []);
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Bypass domains`
  String get bypassDomain {
    return Intl.message(
      'Bypass domains',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Bypass domains apply only while the system proxy is on.`
  String get bypassDomainDesc {
    return Intl.message(
      'Bypass domains apply only while the system proxy is on.',
      name: 'bypassDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to reset?`
  String get resetTip {
    return Intl.message(
      'Are you sure you want to reset?',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `Icon`
  String get icon {
    return Intl.message('Icon', name: 'icon', desc: '', args: []);
  }

  /// `No data`
  String get noData {
    return Intl.message('No data', name: 'noData', desc: '', args: []);
  }

  /// `Font family`
  String get fontFamily {
    return Intl.message('Font family', name: 'fontFamily', desc: '', args: []);
  }

  /// `Installed fonts`
  String get installedFonts {
    return Intl.message(
      'Installed fonts',
      name: 'installedFonts',
      desc: '',
      args: [],
    );
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Route addresses`
  String get routeAddress {
    return Intl.message(
      'Route addresses',
      name: 'routeAddress',
      desc: '',
      args: [],
    );
  }

  /// `Outbound interface`
  String get interfaceNameMode {
    return Intl.message(
      'Outbound interface',
      name: 'interfaceNameMode',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get interfaceNameModeClear {
    return Intl.message(
      'Clear',
      name: 'interfaceNameModeClear',
      desc: '',
      args: [],
    );
  }

  /// `Follow config`
  String get interfaceNameModeFollow {
    return Intl.message(
      'Follow config',
      name: 'interfaceNameModeFollow',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get interfaceNameModeCustom {
    return Intl.message(
      'Custom',
      name: 'interfaceNameModeCustom',
      desc: '',
      args: [],
    );
  }

  /// `Interface name`
  String get interfaceName {
    return Intl.message(
      'Interface name',
      name: 'interfaceName',
      desc: '',
      args: [],
    );
  }

  /// `Copy environment variables`
  String get copyEnvVar {
    return Intl.message(
      'Copy environment variables',
      name: 'copyEnvVar',
      desc: '',
      args: [],
    );
  }

  /// `Memory info`
  String get memoryInfo {
    return Intl.message('Memory info', name: 'memoryInfo', desc: '', args: []);
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Release memory`
  String get releaseMemory {
    return Intl.message(
      'Release memory',
      name: 'releaseMemory',
      desc: '',
      args: [],
    );
  }

  /// `Heap in use`
  String get memoryCoreHeapInuse {
    return Intl.message(
      'Heap in use',
      name: 'memoryCoreHeapInuse',
      desc: '',
      args: [],
    );
  }

  /// `Heap idle`
  String get memoryCoreHeapIdle {
    return Intl.message(
      'Heap idle',
      name: 'memoryCoreHeapIdle',
      desc: '',
      args: [],
    );
  }

  /// `Goroutine stacks`
  String get memoryCoreStack {
    return Intl.message(
      'Goroutine stacks',
      name: 'memoryCoreStack',
      desc: '',
      args: [],
    );
  }

  /// `Runtime overhead`
  String get memoryCoreRuntime {
    return Intl.message(
      'Runtime overhead',
      name: 'memoryCoreRuntime',
      desc: '',
      args: [],
    );
  }

  /// `Core is not running`
  String get memoryCoreNotRunning {
    return Intl.message(
      'Core is not running',
      name: 'memoryCoreNotRunning',
      desc: '',
      args: [],
    );
  }

  /// `Resident memory`
  String get memoryAppResident {
    return Intl.message(
      'Resident memory',
      name: 'memoryAppResident',
      desc: '',
      args: [],
    );
  }

  /// `App & shared`
  String get memoryAppShared {
    return Intl.message(
      'App & shared',
      name: 'memoryAppShared',
      desc: '',
      args: [],
    );
  }

  /// `Estimated from process resident memory; it may differ from what the system reports.`
  String get memoryEstimateDesc {
    return Intl.message(
      'Estimated from process resident memory; it may differ from what the system reports.',
      name: 'memoryEstimateDesc',
      desc: '',
      args: [],
    );
  }

  /// `The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.`
  String get memoryEstimateSharedDesc {
    return Intl.message(
      'The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.',
      name: 'memoryEstimateSharedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Memory released`
  String get memoryReleased {
    return Intl.message(
      'Memory released',
      name: 'memoryReleased',
      desc: '',
      args: [],
    );
  }

  /// `Released {size}`
  String memoryReleasedSize(Object size) {
    return Intl.message(
      'Released $size',
      name: 'memoryReleasedSize',
      desc: '',
      args: [size],
    );
  }

  /// `Failed to release memory`
  String get releaseMemoryFailed {
    return Intl.message(
      'Failed to release memory',
      name: 'releaseMemoryFailed',
      desc: '',
      args: [],
    );
  }

  /// `Dialog`
  String get dialog {
    return Intl.message('Dialog', name: 'dialog', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Later`
  String get later {
    return Intl.message('Later', name: 'later', desc: '', args: []);
  }

  /// `The file has been modified. Save the changes?`
  String get fileIsUpdate {
    return Intl.message(
      'The file has been modified. Save the changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `The profile has been modified. Turn off auto update?`
  String get profileHasUpdate {
    return Intl.message(
      'The profile has been modified. Turn off auto update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Cache the changes?`
  String get hasCacheChange {
    return Intl.message(
      'Cache the changes?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
  }

  /// `Copied successfully`
  String get copySuccess {
    return Intl.message(
      'Copied successfully',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Copy link`
  String get copyLink {
    return Intl.message('Copy link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export file`
  String get exportFile {
    return Intl.message('Export file', name: 'exportFile', desc: '', args: []);
  }

  /// `The cache is corrupted. Clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'The cache is corrupted. Clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `Relies on a third-party API; for reference only`
  String get detectionTip {
    return Intl.message(
      'Relies on a third-party API; for reference only',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `Redo`
  String get redo {
    return Intl.message('Redo', name: 'redo', desc: '', args: []);
  }

  /// `Word wrap`
  String get lineWrap {
    return Intl.message('Word wrap', name: 'lineWrap', desc: '', args: []);
  }

  /// `None`
  String get none {
    return Intl.message('None', name: 'none', desc: '', args: []);
  }

  /// `Advanced configuration`
  String get advancedConfig {
    return Intl.message(
      'Advanced configuration',
      name: 'advancedConfig',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message('Add rule', name: 'addRule', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Rule target`
  String get ruleTarget {
    return Intl.message('Rule target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `MATCH-TARGET`
  String get matchTarget {
    return Intl.message(
      'MATCH-TARGET',
      name: 'matchTarget',
      desc: '',
      args: [],
    );
  }

  /// `Follow profile`
  String get followProfile {
    return Intl.message(
      'Follow profile',
      name: 'followProfile',
      desc: '',
      args: [],
    );
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `Don't resolve IP`
  String get noResolve {
    return Intl.message(
      'Don\'t resolve IP',
      name: 'noResolve',
      desc: '',
      args: [],
    );
  }

  /// `Save the changes?`
  String get saveChanges {
    return Intl.message(
      'Save the changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Apply now`
  String get applyNow {
    return Intl.message('Apply now', name: 'applyNow', desc: '', args: []);
  }

  /// `Applied`
  String get applied {
    return Intl.message('Applied', name: 'applied', desc: '', args: []);
  }

  /// `Can't save`
  String get cannotSave {
    return Intl.message('Can\'t save', name: 'cannotSave', desc: '', args: []);
  }

  /// `Bottom bar`
  String get navigationBarStyle {
    return Intl.message(
      'Bottom bar',
      name: 'navigationBarStyle',
      desc: '',
      args: [],
    );
  }

  /// `Floating`
  String get floating {
    return Intl.message('Floating', name: 'floating', desc: '', args: []);
  }

  /// `Docked`
  String get docked {
    return Intl.message('Docked', name: 'docked', desc: '', args: []);
  }

  /// `Slide`
  String get slide {
    return Intl.message('Slide', name: 'slide', desc: '', args: []);
  }

  /// `Fade`
  String get fade {
    return Intl.message('Fade', name: 'fade', desc: '', args: []);
  }

  /// `Pure black`
  String get pureBlack {
    return Intl.message('Pure black', name: 'pureBlack', desc: '', args: []);
  }

  /// `Custom color`
  String get customColor {
    return Intl.message(
      'Custom color',
      name: 'customColor',
      desc: '',
      args: [],
    );
  }

  /// `Color style`
  String get colorStyle {
    return Intl.message('Color style', name: 'colorStyle', desc: '', args: []);
  }

  /// `Grid`
  String get grid {
    return Intl.message('Grid', name: 'grid', desc: '', args: []);
  }

  /// `Spectrum`
  String get spectrum {
    return Intl.message('Spectrum', name: 'spectrum', desc: '', args: []);
  }

  /// `Sliders`
  String get sliders {
    return Intl.message('Sliders', name: 'sliders', desc: '', args: []);
  }

  /// `Hue`
  String get hue {
    return Intl.message('Hue', name: 'hue', desc: '', args: []);
  }

  /// `Saturation`
  String get saturation {
    return Intl.message('Saturation', name: 'saturation', desc: '', args: []);
  }

  /// `Brightness`
  String get brightness {
    return Intl.message('Brightness', name: 'brightness', desc: '', args: []);
  }

  /// `Hex`
  String get hex {
    return Intl.message('Hex', name: 'hex', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Vivid`
  String get vividStyle {
    return Intl.message('Vivid', name: 'vividStyle', desc: '', args: []);
  }

  /// `Tinted`
  String get tintedStyle {
    return Intl.message('Tinted', name: 'tintedStyle', desc: '', args: []);
  }

  /// `Soft`
  String get softStyle {
    return Intl.message('Soft', name: 'softStyle', desc: '', args: []);
  }

  /// `Developer mode`
  String get developerMode {
    return Intl.message(
      'Developer mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Developer options`
  String get businessDeveloperOptionsTitle {
    return Intl.message(
      'Developer options',
      name: 'businessDeveloperOptionsTitle',
      desc: '',
      args: [],
    );
  }

  /// `These options help diagnose problems. Most people do not need to change them.`
  String get businessDeveloperOptionsDescription {
    return Intl.message(
      'These options help diagnose problems. Most people do not need to change them.',
      name: 'businessDeveloperOptionsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message test`
  String get messageTest {
    return Intl.message(
      'Message test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash test`
  String get crashTest {
    return Intl.message('Crash test', name: 'crashTest', desc: '', args: []);
  }

  /// `Crash detected`
  String get crashDetected {
    return Intl.message(
      'Crash detected',
      name: 'crashDetected',
      desc: '',
      args: [],
    );
  }

  /// `The app failed to finish launching twice in a row. To break the loop, the profile {name} has been deselected and automatic setup was skipped. You can select it again at any time.`
  String crashDetectedTip(Object name) {
    return Intl.message(
      'The app failed to finish launching twice in a row. To break the loop, the profile $name has been deselected and automatic setup was skipped. You can select it again at any time.',
      name: 'crashDetectedTip',
      desc: '',
      args: [name],
    );
  }

  /// `Launch did not finish`
  String get launchInterrupted {
    return Intl.message(
      'Launch did not finish',
      name: 'launchInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.`
  String get launchInterruptedTip {
    return Intl.message(
      'The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.',
      name: 'launchInterruptedTip',
      desc: '',
      args: [],
    );
  }

  /// `Clear data`
  String get clearData {
    return Intl.message('Clear data', name: 'clearData', desc: '', args: []);
  }

  /// `Text scaling`
  String get textScale {
    return Intl.message('Text scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Text in the app will look like this`
  String get textScalePreview {
    return Intl.message(
      'Text in the app will look like this',
      name: 'textScalePreview',
      desc: '',
      args: [],
    );
  }

  /// `Follow system`
  String get followSystem {
    return Intl.message(
      'Follow system',
      name: 'followSystem',
      desc: '',
      args: [],
    );
  }

  /// `Follow system accent color`
  String get followSystemAccent {
    return Intl.message(
      'Follow system accent color',
      name: 'followSystemAccent',
      desc: '',
      args: [],
    );
  }

  /// `Internet`
  String get internet {
    return Intl.message('Internet', name: 'internet', desc: '', args: []);
  }

  /// `System apps`
  String get systemApp {
    return Intl.message('System apps', name: 'systemApp', desc: '', args: []);
  }

  /// `No-network apps`
  String get noNetworkApp {
    return Intl.message(
      'No-network apps',
      name: 'noNetworkApp',
      desc: '',
      args: [],
    );
  }

  /// `Restore strategy`
  String get restoreStrategy {
    return Intl.message(
      'Restore strategy',
      name: 'restoreStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get restoreStrategyOverride {
    return Intl.message(
      'Override',
      name: 'restoreStrategyOverride',
      desc: '',
      args: [],
    );
  }

  /// `Compatible`
  String get restoreStrategyCompatible {
    return Intl.message(
      'Compatible',
      name: 'restoreStrategyCompatible',
      desc: '',
      args: [],
    );
  }

  /// `Logs test`
  String get logsTest {
    return Intl.message('Logs test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a URL`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a URL',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `Not a subscription link or a proxy share link`
  String get invalidLinkTip {
    return Intl.message(
      'Not a subscription link or a proxy share link',
      name: 'invalidLinkTip',
      desc: '',
      args: [],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be between {min} and {max}`
  String numberRangeTip(Object label, Object min, Object max) {
    return Intl.message(
      '$label must be between $min and $max',
      name: 'numberRangeTip',
      desc: '',
      args: [label, min, max],
    );
  }

  /// `Interval`
  String get interval {
    return Intl.message('Interval', name: 'interval', desc: '', args: []);
  }

  /// `{label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      '$label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be at most {max} characters`
  String maxLengthTip(Object label, Object max) {
    return Intl.message(
      '$label must be at most $max characters',
      name: 'maxLengthTip',
      desc: '',
      args: [label, max],
    );
  }

  /// `Single import`
  String get singleImport {
    return Intl.message(
      'Single import',
      name: 'singleImport',
      desc: '',
      args: [],
    );
  }

  /// `Batch import`
  String get batchImport {
    return Intl.message(
      'Batch import',
      name: 'batchImport',
      desc: '',
      args: [],
    );
  }

  /// `One URL per line`
  String get batchUrlInputTip {
    return Intl.message(
      'One URL per line',
      name: 'batchUrlInputTip',
      desc: '',
      args: [],
    );
  }

  /// `One link per line`
  String get batchLinkInputTip {
    return Intl.message(
      'One link per line',
      name: 'batchLinkInputTip',
      desc: '',
      args: [],
    );
  }

  /// `{count} to add, {skipped} skipped as existing`
  String batchPreviewTip(Object count, Object skipped) {
    return Intl.message(
      '$count to add, $skipped skipped as existing',
      name: 'batchPreviewTip',
      desc: '',
      args: [count, skipped],
    );
  }

  /// `Line {line}: {message}`
  String lineIssueTip(Object line, Object message) {
    return Intl.message(
      'Line $line: $message',
      name: 'lineIssueTip',
      desc: '',
      args: [line, message],
    );
  }

  /// `{label} must be a single item`
  String singleValueTip(Object label) {
    return Intl.message(
      '$label must be a single item',
      name: 'singleValueTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete this {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete this $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
  }

  /// `No {label} yet`
  String nullTip(Object label) {
    return Intl.message(
      'No $label yet',
      name: 'nullTip',
      desc: '',
      args: [label],
    );
  }

  /// `Script`
  String get script {
    return Intl.message('Script', name: 'script', desc: '', args: []);
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Mixed port`
  String get mixedPort {
    return Intl.message('Mixed port', name: 'mixedPort', desc: '', args: []);
  }

  /// `SOCKS port`
  String get socksPort {
    return Intl.message('SOCKS port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir port`
  String get redirPort {
    return Intl.message('Redir port', name: 'redirPort', desc: '', args: []);
  }

  /// `TProxy port`
  String get tproxyPort {
    return Intl.message('TProxy port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
  }

  /// `Import from file`
  String get importFile {
    return Intl.message(
      'Import from file',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Start from scratch`
  String get startFromScratch {
    return Intl.message(
      'Start from scratch',
      name: 'startFromScratch',
      desc: '',
      args: [],
    );
  }

  /// `Auto-set system DNS`
  String get autoSetSystemDns {
    return Intl.message(
      'Auto-set system DNS',
      name: 'autoSetSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `{label} details`
  String details(Object label) {
    return Intl.message(
      '$label details',
      name: 'details',
      desc: '',
      args: [label],
    );
  }

  /// `Creation time`
  String get creationTime {
    return Intl.message(
      'Creation time',
      name: 'creationTime',
      desc: '',
      args: [],
    );
  }

  /// `Process`
  String get process {
    return Intl.message('Process', name: 'process', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Destination`
  String get destination {
    return Intl.message('Destination', name: 'destination', desc: '', args: []);
  }

  /// `Destination GeoIP`
  String get destinationGeoIP {
    return Intl.message(
      'Destination GeoIP',
      name: 'destinationGeoIP',
      desc: '',
      args: [],
    );
  }

  /// `Destination IP ASN`
  String get destinationIPASN {
    return Intl.message(
      'Destination IP ASN',
      name: 'destinationIPASN',
      desc: '',
      args: [],
    );
  }

  /// `Special proxy`
  String get specialProxy {
    return Intl.message(
      'Special proxy',
      name: 'specialProxy',
      desc: '',
      args: [],
    );
  }

  /// `Special rules`
  String get specialRules {
    return Intl.message(
      'Special rules',
      name: 'specialRules',
      desc: '',
      args: [],
    );
  }

  /// `Remote destination`
  String get remoteDestination {
    return Intl.message(
      'Remote destination',
      name: 'remoteDestination',
      desc: '',
      args: [],
    );
  }

  /// `Network type`
  String get networkType {
    return Intl.message(
      'Network type',
      name: 'networkType',
      desc: '',
      args: [],
    );
  }

  /// `Proxy chain`
  String get proxyChains {
    return Intl.message('Proxy chain', name: 'proxyChains', desc: '', args: []);
  }

  /// `Log`
  String get log {
    return Intl.message('Log', name: 'log', desc: '', args: []);
  }

  /// `Connection`
  String get connection {
    return Intl.message('Connection', name: 'connection', desc: '', args: []);
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `Disconnected`
  String get disconnected {
    return Intl.message(
      'Disconnected',
      name: 'disconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connection lost. Recovering automatically…`
  String get coreRecoveryInterrupted {
    return Intl.message(
      'Connection lost. Recovering automatically…',
      name: 'coreRecoveryInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `Connection restored`
  String get coreRecoverySucceeded {
    return Intl.message(
      'Connection restored',
      name: 'coreRecoverySucceeded',
      desc: '',
      args: [],
    );
  }

  /// `Connection lost. Automatic recovery failed after {count} attempts`
  String coreRecoveryFailed(Object count) {
    return Intl.message(
      'Connection lost. Automatic recovery failed after $count attempts',
      name: 'coreRecoveryFailed',
      desc: '',
      args: [count],
    );
  }

  /// `Connecting…`
  String get connecting {
    return Intl.message('Connecting…', name: 'connecting', desc: '', args: []);
  }

  /// `Are you sure you want to restart the core?`
  String get restartCoreTip {
    return Intl.message(
      'Are you sure you want to restart the core?',
      name: 'restartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force restart the core?`
  String get forceRestartCoreTip {
    return Intl.message(
      'Are you sure you want to force restart the core?',
      name: 'forceRestartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `DNS hijacking`
  String get dnsHijacking {
    return Intl.message(
      'DNS hijacking',
      name: 'dnsHijacking',
      desc: '',
      args: [],
    );
  }

  /// `Core status`
  String get coreStatus {
    return Intl.message('Core status', name: 'coreStatus', desc: '', args: []);
  }

  /// `Append system DNS`
  String get appendSystemDns {
    return Intl.message(
      'Append system DNS',
      name: 'appendSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Edit rule`
  String get editRule {
    return Intl.message('Edit rule', name: 'editRule', desc: '', args: []);
  }

  /// `Extend mode`
  String get extendMode {
    return Intl.message('Extend mode', name: 'extendMode', desc: '', args: []);
  }

  /// `Standard mode: adds rules on top of the profile`
  String get standardModeDesc {
    return Intl.message(
      'Standard mode: adds rules on top of the profile',
      name: 'standardModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Script mode: rewrites the whole profile with an extension script`
  String get scriptModeDesc {
    return Intl.message(
      'Script mode: rewrites the whole profile with an extension script',
      name: 'scriptModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Added rules`
  String get addedRules {
    return Intl.message('Added rules', name: 'addedRules', desc: '', args: []);
  }

  /// `Control global added rules`
  String get controlGlobalAddedRules {
    return Intl.message(
      'Control global added rules',
      name: 'controlGlobalAddedRules',
      desc: '',
      args: [],
    );
  }

  /// `Quick actions`
  String get quickActions {
    return Intl.message(
      'Quick actions',
      name: 'quickActions',
      desc: '',
      args: [],
    );
  }

  /// `Block QUIC`
  String get rulePresetBlockQuic {
    return Intl.message(
      'Block QUIC',
      name: 'rulePresetBlockQuic',
      desc: '',
      args: [],
    );
  }

  /// `Block STUN`
  String get rulePresetBlockStun {
    return Intl.message(
      'Block STUN',
      name: 'rulePresetBlockStun',
      desc: '',
      args: [],
    );
  }

  /// `Block DNS over TLS`
  String get rulePresetBlockDot {
    return Intl.message(
      'Block DNS over TLS',
      name: 'rulePresetBlockDot',
      desc: '',
      args: [],
    );
  }

  /// `Block proxy loopback`
  String get rulePresetBlockLoopback {
    return Intl.message(
      'Block proxy loopback',
      name: 'rulePresetBlockLoopback',
      desc: '',
      args: [],
    );
  }

  /// `Apple and Microsoft direct`
  String get rulePresetSystemServicesDirect {
    return Intl.message(
      'Apple and Microsoft direct',
      name: 'rulePresetSystemServicesDirect',
      desc: '',
      args: [],
    );
  }

  /// `BitTorrent direct`
  String get rulePresetBittorrentDirect {
    return Intl.message(
      'BitTorrent direct',
      name: 'rulePresetBittorrentDirect',
      desc: '',
      args: [],
    );
  }

  /// `LAN direct`
  String get rulePresetLanDirect {
    return Intl.message(
      'LAN direct',
      name: 'rulePresetLanDirect',
      desc: '',
      args: [],
    );
  }

  /// `Extend script`
  String get extendScript {
    return Intl.message(
      'Extend script',
      name: 'extendScript',
      desc: '',
      args: [],
    );
  }

  /// `Go to script configuration`
  String get goToConfigureScript {
    return Intl.message(
      'Go to script configuration',
      name: 'goToConfigureScript',
      desc: '',
      args: [],
    );
  }

  /// `Go to added rules configuration`
  String get goToConfigureAddedRules {
    return Intl.message(
      'Go to added rules configuration',
      name: 'goToConfigureAddedRules',
      desc: '',
      args: [],
    );
  }

  /// `Edit global rules`
  String get editGlobalRules {
    return Intl.message(
      'Edit global rules',
      name: 'editGlobalRules',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force crash the core?`
  String get confirmForceCrashCore {
    return Intl.message(
      'Are you sure you want to force crash the core?',
      name: 'confirmForceCrashCore',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to clear all data?`
  String get confirmClearAllData {
    return Intl.message(
      'Are you sure you want to clear all data?',
      name: 'confirmClearAllData',
      desc: '',
      args: [],
    );
  }

  /// `Loading…`
  String get loading {
    return Intl.message('Loading…', name: 'loading', desc: '', args: []);
  }

  /// `{count, plural, =1{1 year ago} other{{count} years ago}}`
  String yearsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 year ago',
      other: '$count years ago',
      name: 'yearsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 month ago} other{{count} months ago}}`
  String monthsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 month ago',
      other: '$count months ago',
      name: 'monthsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day ago} other{{count} days ago}}`
  String daysAgo(num count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'daysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour ago} other{{count} hours ago}}`
  String hoursAgo(num count) {
    return Intl.plural(
      count,
      one: '1 hour ago',
      other: '$count hours ago',
      name: 'hoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 minute ago} other{{count} minutes ago}}`
  String minutesAgo(num count) {
    return Intl.plural(
      count,
      one: '1 minute ago',
      other: '$count minutes ago',
      name: 'minutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `Just now`
  String get justNow {
    return Intl.message('Just now', name: 'justNow', desc: '', args: []);
  }

  /// `{count, plural, other{{count}y ago}}`
  String yearsAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}y ago',
      name: 'yearsAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}mo ago}}`
  String monthsAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}mo ago',
      name: 'monthsAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}d ago}}`
  String daysAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}d ago',
      name: 'daysAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}h ago}}`
  String hoursAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}h ago',
      name: 'hoursAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}m ago}}`
  String minutesAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}m ago',
      name: 'minutesAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `Don't remind me again`
  String get noLongerRemind {
    return Intl.message(
      'Don\'t remind me again',
      name: 'noLongerRemind',
      desc: '',
      args: [],
    );
  }

  /// `Turn on`
  String get turnOn {
    return Intl.message('Turn on', name: 'turnOn', desc: '', args: []);
  }

  /// `Turn off`
  String get turnOff {
    return Intl.message('Turn off', name: 'turnOff', desc: '', args: []);
  }

  /// `VPN settings changed. Tap to restart`
  String get vpnConfigChangeDetected {
    return Intl.message(
      'VPN settings changed. Tap to restart',
      name: 'vpnConfigChangeDetected',
      desc: '',
      args: [],
    );
  }

  /// `Restart`
  String get restart {
    return Intl.message('Restart', name: 'restart', desc: '', args: []);
  }

  /// `Speed statistics`
  String get speedStatistics {
    return Intl.message(
      'Speed statistics',
      name: 'speedStatistics',
      desc: '',
      args: [],
    );
  }

  /// `This page has changes. Are you sure you want to reset?`
  String get resetPageChangesTip {
    return Intl.message(
      'This page has changes. Are you sure you want to reset?',
      name: 'resetPageChangesTip',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get customProfile {
    return Intl.message('Custom', name: 'customProfile', desc: '', args: []);
  }

  /// `Custom`
  String get customResources {
    return Intl.message('Custom', name: 'customResources', desc: '', args: []);
  }

  /// `Configuration`
  String get advancedConfigGroup {
    return Intl.message(
      'Configuration',
      name: 'advancedConfigGroup',
      desc: '',
      args: [],
    );
  }

  /// `Unknown network error`
  String get unknownNetworkError {
    return Intl.message(
      'Unknown network error',
      name: 'unknownNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `This backup comes from a newer version of the app. Update the app before restoring it`
  String get backupFromNewerVersion {
    return Intl.message(
      'This backup comes from a newer version of the app. Update the app before restoring it',
      name: 'backupFromNewerVersion',
      desc: '',
      args: [],
    );
  }

  /// `The request timed out. Check your network or proxy, then try again`
  String get networkTimeoutError {
    return Intl.message(
      'The request timed out. Check your network or proxy, then try again',
      name: 'networkTimeoutError',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't resolve the server address. Check that the URL is correct and DNS is working`
  String get networkHostLookupError {
    return Intl.message(
      'Couldn\'t resolve the server address. Check that the URL is correct and DNS is working',
      name: 'networkHostLookupError',
      desc: '',
      args: [],
    );
  }

  /// `Monochrome icon`
  String get monochromeIcon {
    return Intl.message(
      'Monochrome icon',
      name: 'monochromeIcon',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't connect to the server. Check your network connection or proxy settings`
  String get networkConnectionError {
    return Intl.message(
      'Couldn\'t connect to the server. Check your network connection or proxy settings',
      name: 'networkConnectionError',
      desc: '',
      args: [],
    );
  }

  /// `Secure connection failed. The server's certificate may be invalid, or the connection is being intercepted`
  String get networkTlsError {
    return Intl.message(
      'Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted',
      name: 'networkTlsError',
      desc: '',
      args: [],
    );
  }

  /// `The request was cancelled`
  String get networkCancelledError {
    return Intl.message(
      'The request was cancelled',
      name: 'networkCancelledError',
      desc: '',
      args: [],
    );
  }

  /// `The server denied access (HTTP {code}). The link may have expired, or the credentials are wrong`
  String networkAccessDeniedError(Object code) {
    return Intl.message(
      'The server denied access (HTTP $code). The link may have expired, or the credentials are wrong',
      name: 'networkAccessDeniedError',
      desc: '',
      args: [code],
    );
  }

  /// `Nothing was found at this address (HTTP {code}). Check that the URL is correct`
  String networkNotFoundError(Object code) {
    return Intl.message(
      'Nothing was found at this address (HTTP $code). Check that the URL is correct',
      name: 'networkNotFoundError',
      desc: '',
      args: [code],
    );
  }

  /// `Too many requests (HTTP 429). Wait a moment and try again`
  String get networkRateLimitedError {
    return Intl.message(
      'Too many requests (HTTP 429). Wait a moment and try again',
      name: 'networkRateLimitedError',
      desc: '',
      args: [],
    );
  }

  /// `The server ran into a problem (HTTP {code}). Try again later`
  String networkServerError(Object code) {
    return Intl.message(
      'The server ran into a problem (HTTP $code). Try again later',
      name: 'networkServerError',
      desc: '',
      args: [code],
    );
  }

  /// `The server rejected the request (HTTP {code})`
  String networkBadResponseError(Object code) {
    return Intl.message(
      'The server rejected the request (HTTP $code)',
      name: 'networkBadResponseError',
      desc: '',
      args: [code],
    );
  }

  /// `Network request failed: {detail}`
  String networkRequestFailed(Object detail) {
    return Intl.message(
      'Network request failed: $detail',
      name: 'networkRequestFailed',
      desc: '',
      args: [detail],
    );
  }

  /// `Invalid backup file`
  String get invalidBackupFile {
    return Intl.message(
      'Invalid backup file',
      name: 'invalidBackupFile',
      desc: '',
      args: [],
    );
  }

  /// `Prune cache`
  String get pruneCache {
    return Intl.message('Prune cache', name: 'pruneCache', desc: '', args: []);
  }

  /// `Backup and restore`
  String get backupAndRestore {
    return Intl.message(
      'Backup and restore',
      name: 'backupAndRestore',
      desc: '',
      args: [],
    );
  }

  /// `Restore`
  String get restore {
    return Intl.message('Restore', name: 'restore', desc: '', args: []);
  }

  /// `Restore successful`
  String get restoreSuccess {
    return Intl.message(
      'Restore successful',
      name: 'restoreSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Restore profiles only`
  String get restoreOnlyConfig {
    return Intl.message(
      'Restore profiles only',
      name: 'restoreOnlyConfig',
      desc: '',
      args: [],
    );
  }

  /// `Restore all data`
  String get restoreAllData {
    return Intl.message(
      'Restore all data',
      name: 'restoreAllData',
      desc: '',
      args: [],
    );
  }

  /// `Add profile`
  String get addProfile {
    return Intl.message('Add profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Delay test`
  String get delayTest {
    return Intl.message('Delay test', name: 'delayTest', desc: '', args: []);
  }

  /// `Proxy group is empty`
  String get proxyGroupEmpty {
    return Intl.message(
      'Proxy group is empty',
      name: 'proxyGroupEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to exit the current window?`
  String get confirmExitWindow {
    return Intl.message(
      'Are you sure you want to exit the current window?',
      name: 'confirmExitWindow',
      desc: '',
      args: [],
    );
  }

  /// `Optional`
  String get optional {
    return Intl.message('Optional', name: 'optional', desc: '', args: []);
  }

  /// `Max failures`
  String get maxFailedTimes {
    return Intl.message(
      'Max failures',
      name: 'maxFailedTimes',
      desc: '',
      args: [],
    );
  }

  /// `Test interval`
  String get testInterval {
    return Intl.message(
      'Test interval',
      name: 'testInterval',
      desc: '',
      args: [],
    );
  }

  /// `Exclude filter`
  String get excludeFilter {
    return Intl.message(
      'Exclude filter',
      name: 'excludeFilter',
      desc: '',
      args: [],
    );
  }

  /// `Expected status`
  String get expectedStatus {
    return Intl.message(
      'Expected status',
      name: 'expectedStatus',
      desc: '',
      args: [],
    );
  }

  /// `Strategy`
  String get strategy {
    return Intl.message('Strategy', name: 'strategy', desc: '', args: []);
  }

  /// `Tolerance`
  String get tolerance {
    return Intl.message('Tolerance', name: 'tolerance', desc: '', args: []);
  }

  /// `Enter the proxy group name`
  String get inputProxyGroupName {
    return Intl.message(
      'Enter the proxy group name',
      name: 'inputProxyGroupName',
      desc: '',
      args: [],
    );
  }

  /// `Helper service unavailable; the virtual adapter cannot be enabled. Reinstall 天机云 to restore it.`
  String get helperCorruptTip {
    return Intl.message(
      'Helper service unavailable; the virtual adapter cannot be enabled. Reinstall 天机云 to restore it.',
      name: 'helperCorruptTip',
      desc: '',
      args: [],
    );
  }

  /// `The virtual adapter could not be authorized, so it was turned off.`
  String get tunAuthorizationFailed {
    return Intl.message(
      'The virtual adapter could not be authorized, so it was turned off.',
      name: 'tunAuthorizationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter permission is needed. Using the system proxy for now.`
  String get tunAuthorizationFallback {
    return Intl.message(
      'Virtual adapter permission is needed. Using the system proxy for now.',
      name: 'tunAuthorizationFallback',
      desc: '',
      args: [],
    );
  }

  /// `The virtual network adapter failed to start, so the system proxy is used temporarily.`
  String get tunStartFailedFallback {
    return Intl.message(
      'The virtual network adapter failed to start, so the system proxy is used temporarily.',
      name: 'tunStartFailedFallback',
      desc: '',
      args: [],
    );
  }

  /// `Enter your password for sudo`
  String get sudoPasswordTitle {
    return Intl.message(
      'Enter your password for sudo',
      name: 'sudoPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Windows refused to run TianjiCloudCore.exe (error {code}). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow 天机云 in that policy or turn it off, then try again.`
  String coreBlockedByPolicyTip(Object code) {
    return Intl.message(
      'Windows refused to run TianjiCloudCore.exe (error $code). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow 天机云 in that policy or turn it off, then try again.',
      name: 'coreBlockedByPolicyTip',
      desc: '',
      args: [code],
    );
  }

  /// `Windows Smart App Control blocked TianjiCloudCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start 天机云 again. Smart App Control cannot be turned back on without reinstalling Windows.`
  String get coreBlockedBySmartAppControlTip {
    return Intl.message(
      'Windows Smart App Control blocked TianjiCloudCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start 天机云 again. Smart App Control cannot be turned back on without reinstalling Windows.',
      name: 'coreBlockedBySmartAppControlTip',
      desc: '',
      args: [],
    );
  }

  /// `Hide from list`
  String get hideFromList {
    return Intl.message(
      'Hide from list',
      name: 'hideFromList',
      desc: '',
      args: [],
    );
  }

  /// `Test when used`
  String get testWhenUsed {
    return Intl.message(
      'Test when used',
      name: 'testWhenUsed',
      desc: '',
      args: [],
    );
  }

  /// `Disable UDP`
  String get disableUDP {
    return Intl.message('Disable UDP', name: 'disableUDP', desc: '', args: []);
  }

  /// `Are you sure you want to delete this proxy group?`
  String get confirmDeleteProxyGroup {
    return Intl.message(
      'Are you sure you want to delete this proxy group?',
      name: 'confirmDeleteProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Rule is empty`
  String get ruleEmpty {
    return Intl.message('Rule is empty', name: 'ruleEmpty', desc: '', args: []);
  }

  /// `Enter the rule content`
  String get inputRuleContent {
    return Intl.message(
      'Enter the rule content',
      name: 'inputRuleContent',
      desc: '',
      args: [],
    );
  }

  /// `Rule set`
  String get ruleSet {
    return Intl.message('Rule set', name: 'ruleSet', desc: '', args: []);
  }

  /// `Please select a rule set`
  String get selectRuleSet {
    return Intl.message(
      'Please select a rule set',
      name: 'selectRuleSet',
      desc: '',
      args: [],
    );
  }

  /// `Split strategy`
  String get splitStrategy {
    return Intl.message(
      'Split strategy',
      name: 'splitStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Please select a split strategy`
  String get selectSplitStrategy {
    return Intl.message(
      'Please select a split strategy',
      name: 'selectSplitStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Don't resolve hostname`
  String get noResolveHostname {
    return Intl.message(
      'Don\'t resolve hostname',
      name: 'noResolveHostname',
      desc: '',
      args: [],
    );
  }

  /// `Match source IP`
  String get matchSourceIp {
    return Intl.message(
      'Match source IP',
      name: 'matchSourceIp',
      desc: '',
      args: [],
    );
  }

  /// `Basic info`
  String get basicInfo {
    return Intl.message('Basic info', name: 'basicInfo', desc: '', args: []);
  }

  /// `Additional parameters`
  String get additionalParameters {
    return Intl.message(
      'Additional parameters',
      name: 'additionalParameters',
      desc: '',
      args: [],
    );
  }

  /// `Proxy type`
  String get proxyType {
    return Intl.message('Proxy type', name: 'proxyType', desc: '', args: []);
  }

  /// `Basic strategies`
  String get basicStrategy {
    return Intl.message(
      'Basic strategies',
      name: 'basicStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Edit proxy`
  String get editProxy {
    return Intl.message('Edit proxy', name: 'editProxy', desc: '', args: []);
  }

  /// `Add nodes`
  String get addNodes {
    return Intl.message('Add nodes', name: 'addNodes', desc: '', args: []);
  }

  /// `Add proxy group`
  String get addProxyGroup {
    return Intl.message(
      'Add proxy group',
      name: 'addProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Edit proxy group`
  String get editProxyGroup {
    return Intl.message(
      'Edit proxy group',
      name: 'editProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Icon URL`
  String get iconUrl {
    return Intl.message('Icon URL', name: 'iconUrl', desc: '', args: []);
  }

  /// `Icon records`
  String get iconRecords {
    return Intl.message(
      'Icon records',
      name: 'iconRecords',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get custom {
    return Intl.message('Custom', name: 'custom', desc: '', args: []);
  }

  /// `Match the full domain`
  String get ruleActionDomainDesc {
    return Intl.message(
      'Match the full domain',
      name: 'ruleActionDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain suffix`
  String get ruleActionDomainSuffixDesc {
    return Intl.message(
      'Match a domain suffix',
      name: 'ruleActionDomainSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain keyword`
  String get ruleActionDomainKeywordDesc {
    return Intl.message(
      'Match a domain keyword',
      name: 'ruleActionDomainKeywordDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain regex`
  String get ruleActionDomainRegexDesc {
    return Intl.message(
      'Match a domain regex',
      name: 'ruleActionDomainRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Wildcard match; only * and ? are supported`
  String get ruleActionDomainWildcardDesc {
    return Intl.message(
      'Wildcard match; only * and ? are supported',
      name: 'ruleActionDomainWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match domains in Geosite`
  String get ruleActionGeositeDesc {
    return Intl.message(
      'Match domains in Geosite',
      name: 'ruleActionGeositeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP address range`
  String get ruleActionIpCidrDesc {
    return Intl.message(
      'Match an IP address range',
      name: 'ruleActionIpCidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP address range; IP-CIDR6 is just an alias`
  String get ruleActionIpCidr6Desc {
    return Intl.message(
      'Match an IP address range; IP-CIDR6 is just an alias',
      name: 'ruleActionIpCidr6Desc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP suffix range`
  String get ruleActionIpSuffixDesc {
    return Intl.message(
      'Match an IP suffix range',
      name: 'ruleActionIpSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the IP's ASN`
  String get ruleActionIpAsnDesc {
    return Intl.message(
      'Match the IP\'s ASN',
      name: 'ruleActionIpAsnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the IP's country code`
  String get ruleActionGeoipDesc {
    return Intl.message(
      'Match the IP\'s country code',
      name: 'ruleActionGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source IP's country code`
  String get ruleActionSrcGeoipDesc {
    return Intl.message(
      'Match the source IP\'s country code',
      name: 'ruleActionSrcGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source IP's ASN`
  String get ruleActionSrcIpAsnDesc {
    return Intl.message(
      'Match the source IP\'s ASN',
      name: 'ruleActionSrcIpAsnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a source IP address range`
  String get ruleActionSrcIpCidrDesc {
    return Intl.message(
      'Match a source IP address range',
      name: 'ruleActionSrcIpCidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a source IP suffix range`
  String get ruleActionSrcIpSuffixDesc {
    return Intl.message(
      'Match a source IP suffix range',
      name: 'ruleActionSrcIpSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the destination port range`
  String get ruleActionDstPortDesc {
    return Intl.message(
      'Match the destination port range',
      name: 'ruleActionDstPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source port range`
  String get ruleActionSrcPortDesc {
    return Intl.message(
      'Match the source port range',
      name: 'ruleActionSrcPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound port`
  String get ruleActionInPortDesc {
    return Intl.message(
      'Match the inbound port',
      name: 'ruleActionInPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound type`
  String get ruleActionInTypeDesc {
    return Intl.message(
      'Match the inbound type',
      name: 'ruleActionInTypeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound username; separate multiple usernames with /`
  String get ruleActionInUserDesc {
    return Intl.message(
      'Match the inbound username; separate multiple usernames with /',
      name: 'ruleActionInUserDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound name`
  String get ruleActionInNameDesc {
    return Intl.message(
      'Match the inbound name',
      name: 'ruleActionInNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the rematch name; separate multiple names with /`
  String get ruleActionRematchNameDesc {
    return Intl.message(
      'Match the rematch name; separate multiple names with /',
      name: 'ruleActionRematchNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by the full process path`
  String get ruleActionProcessPathDesc {
    return Intl.message(
      'Match by the full process path',
      name: 'ruleActionProcessPathDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process path regex`
  String get ruleActionProcessPathRegexDesc {
    return Intl.message(
      'Match by process path regex',
      name: 'ruleActionProcessPathRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process path wildcard; only * and ? are supported`
  String get ruleActionProcessPathWildcardDesc {
    return Intl.message(
      'Match by process path wildcard; only * and ? are supported',
      name: 'ruleActionProcessPathWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name; matches the package name on Android`
  String get ruleActionProcessNameDesc {
    return Intl.message(
      'Match by process name; matches the package name on Android',
      name: 'ruleActionProcessNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name regex; matches the package name on Android`
  String get ruleActionProcessNameRegexDesc {
    return Intl.message(
      'Match by process name regex; matches the package name on Android',
      name: 'ruleActionProcessNameRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name wildcard; only * and ? are supported`
  String get ruleActionProcessNameWildcardDesc {
    return Intl.message(
      'Match by process name wildcard; only * and ? are supported',
      name: 'ruleActionProcessNameWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the Linux user ID`
  String get ruleActionUidDesc {
    return Intl.message(
      'Match the Linux user ID',
      name: 'ruleActionUidDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match TCP or UDP`
  String get ruleActionNetworkDesc {
    return Intl.message(
      'Match TCP or UDP',
      name: 'ruleActionNetworkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the DSCP mark (tproxy UDP inbound only)`
  String get ruleActionDscpDesc {
    return Intl.message(
      'Match the DSCP mark (tproxy UDP inbound only)',
      name: 'ruleActionDscpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reference a rule set; requires rule-providers`
  String get ruleActionRuleSetDesc {
    return Intl.message(
      'Reference a rule set; requires rule-providers',
      name: 'ruleActionRuleSetDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule AND`
  String get ruleActionAndDesc {
    return Intl.message(
      'Logical rule AND',
      name: 'ruleActionAndDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule OR`
  String get ruleActionOrDesc {
    return Intl.message(
      'Logical rule OR',
      name: 'ruleActionOrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule NOT`
  String get ruleActionNotDesc {
    return Intl.message(
      'Logical rule NOT',
      name: 'ruleActionNotDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match into a sub-rule; mind the parentheses`
  String get ruleActionSubRuleDesc {
    return Intl.message(
      'Match into a sub-rule; mind the parentheses',
      name: 'ruleActionSubRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match all requests, no conditions needed`
  String get ruleActionMatchDesc {
    return Intl.message(
      'Match all requests, no conditions needed',
      name: 'ruleActionMatchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Content cannot be empty`
  String get contentNotEmpty {
    return Intl.message(
      'Content cannot be empty',
      name: 'contentNotEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Split strategy cannot be empty`
  String get splitStrategyNotEmpty {
    return Intl.message(
      'Split strategy cannot be empty',
      name: 'splitStrategyNotEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get timeout {
    return Intl.message('Timeout', name: 'timeout', desc: '', args: []);
  }

  /// `Failed`
  String get delayFailed {
    return Intl.message('Failed', name: 'delayFailed', desc: '', args: []);
  }

  /// `{subRule} is an invalid SUB_RULE`
  String invalidSubRule(Object subRule) {
    return Intl.message(
      '$subRule is an invalid SUB_RULE',
      name: 'invalidSubRule',
      desc: '',
      args: [subRule],
    );
  }

  /// `{target} is an invalid policy`
  String invalidPolicy(Object target) {
    return Intl.message(
      '$target is an invalid policy',
      name: 'invalidPolicy',
      desc: '',
      args: [target],
    );
  }

  /// `{providerName} is an invalid proxy provider`
  String invalidProxyProvider(Object providerName) {
    return Intl.message(
      '$providerName is an invalid proxy provider',
      name: 'invalidProxyProvider',
      desc: '',
      args: [providerName],
    );
  }

  /// `{ruleSet} is an invalid rule set`
  String invalidRuleSet(Object ruleSet) {
    return Intl.message(
      '$ruleSet is an invalid rule set',
      name: 'invalidRuleSet',
      desc: '',
      args: [ruleSet],
    );
  }

  /// `Only tcp or udp is supported`
  String get invalidNetworkContent {
    return Intl.message(
      'Only tcp or udp is supported',
      name: 'invalidNetworkContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter numbers or ranges such as 80 or 8000-9000, separated by /`
  String get invalidRangeContent {
    return Intl.message(
      'Enter numbers or ranges such as 80 or 8000-9000, separated by /',
      name: 'invalidRangeContent',
      desc: '',
      args: [],
    );
  }

  /// `A DSCP mark cannot exceed 63`
  String get invalidDscpContent {
    return Intl.message(
      'A DSCP mark cannot exceed 63',
      name: 'invalidDscpContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter an IP range in CIDR form such as 192.168.0.0/16`
  String get invalidCidrContent {
    return Intl.message(
      'Enter an IP range in CIDR form such as 192.168.0.0/16',
      name: 'invalidCidrContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter a port or a range such as 443 or 8000-9000`
  String get invalidPortRangeContent {
    return Intl.message(
      'Enter a port or a range such as 443 or 8000-9000',
      name: 'invalidPortRangeContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter a domain or an IP address`
  String get invalidHostContent {
    return Intl.message(
      'Enter a domain or an IP address',
      name: 'invalidHostContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter an address and port such as 0.0.0.0:1053`
  String get invalidListenContent {
    return Intl.message(
      'Enter an address and port such as 0.0.0.0:1053',
      name: 'invalidListenContent',
      desc: '',
      args: [],
    );
  }

  /// `{proxyName} is an invalid proxy`
  String invalidProxy(Object proxyName) {
    return Intl.message(
      '$proxyName is an invalid proxy',
      name: 'invalidProxy',
      desc: '',
      args: [proxyName],
    );
  }

  /// `Location permission required`
  String get locationPermissionRequired {
    return Intl.message(
      'Location permission required',
      name: 'locationPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check {appName} in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.`
  String locationPermissionGuide(Object appName) {
    return Intl.message(
      '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.',
      name: 'locationPermissionGuide',
      desc: '',
      args: [appName],
    );
  }

  /// `Prerequisites`
  String get prerequisites {
    return Intl.message(
      'Prerequisites',
      name: 'prerequisites',
      desc: '',
      args: [],
    );
  }

  /// `Ignore battery optimization`
  String get ignoreBatteryOptimization {
    return Intl.message(
      'Ignore battery optimization',
      name: 'ignoreBatteryOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Location permission`
  String get locationPermission {
    return Intl.message(
      'Location permission',
      name: 'locationPermission',
      desc: '',
      args: [],
    );
  }

  /// `The system requires location permission to read the Wi-Fi name. On Android choose "Allow all the time", otherwise the Wi-Fi name cannot be read while the app is in the background.`
  String get locationPermissionDesc {
    return Intl.message(
      'The system requires location permission to read the Wi-Fi name. On Android choose "Allow all the time", otherwise the Wi-Fi name cannot be read while the app is in the background.',
      name: 'locationPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exclude SSIDs`
  String get excludeSsids {
    return Intl.message(
      'Exclude SSIDs',
      name: 'excludeSsids',
      desc: '',
      args: [],
    );
  }

  /// `When connected to Wi-Fi with an excluded SSID, the app's running state switches automatically.`
  String get excludeSsidsDesc {
    return Intl.message(
      'When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.',
      name: 'excludeSsidsDesc',
      desc: '',
      args: [],
    );
  }

  /// `SSIDs are empty`
  String get ssidsEmpty {
    return Intl.message(
      'SSIDs are empty',
      name: 'ssidsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `On demand`
  String get onDemand {
    return Intl.message('On demand', name: 'onDemand', desc: '', args: []);
  }

  /// `Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.`
  String get locationPermissionDeniedMessage {
    return Intl.message(
      'Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.',
      name: 'locationPermissionDeniedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Add SSID`
  String get addSsid {
    return Intl.message('Add SSID', name: 'addSsid', desc: '', args: []);
  }

  /// `Edit SSID`
  String get editSsid {
    return Intl.message('Edit SSID', name: 'editSsid', desc: '', args: []);
  }

  /// `Authorized`
  String get authorized {
    return Intl.message('Authorized', name: 'authorized', desc: '', args: []);
  }

  /// `Tap to authorize`
  String get tapToAuthorize {
    return Intl.message(
      'Tap to authorize',
      name: 'tapToAuthorize',
      desc: '',
      args: [],
    );
  }

  /// `Suspended…`
  String get suspended {
    return Intl.message('Suspended…', name: 'suspended', desc: '', args: []);
  }

  /// `Auto-update interval`
  String get resourceUpdateInterval {
    return Intl.message(
      'Auto-update interval',
      name: 'resourceUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `The auto-update interval must be greater than 0`
  String get resourceUpdateIntervalTip {
    return Intl.message(
      'The auto-update interval must be greater than 0',
      name: 'resourceUpdateIntervalTip',
      desc: '',
      args: [],
    );
  }

  /// `hours`
  String get hours {
    return Intl.message('hours', name: 'hours', desc: '', args: []);
  }

  /// `minutes`
  String get minutes {
    return Intl.message('minutes', name: 'minutes', desc: '', args: []);
  }

  /// `Geo`
  String get geoResources {
    return Intl.message('Geo', name: 'geoResources', desc: '', args: []);
  }

  /// `{name} is already up to date`
  String geoSkipped(Object name) {
    return Intl.message(
      '$name is already up to date',
      name: 'geoSkipped',
      desc: '',
      args: [name],
    );
  }

  /// `{name} updated`
  String geoUpdated(Object name) {
    return Intl.message(
      '$name updated',
      name: 'geoUpdated',
      desc: '',
      args: [name],
    );
  }

  /// `{count, plural, =1{1 second} other{{count} seconds}}`
  String secondsCount(num count) {
    return Intl.plural(
      count,
      one: '1 second',
      other: '$count seconds',
      name: 'secondsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 proxy} other{{label} proxies}}`
  String proxiesCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 proxy',
      other: '$label proxies',
      name: 'proxiesCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `{count, plural, =1{1 rule} other{{label} rules}}`
  String rulesCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 rule',
      other: '$label rules',
      name: 'rulesCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `{count, plural, =1{1 proxy group} other{{label} proxy groups}}`
  String proxyGroupsCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 proxy group',
      other: '$label proxy groups',
      name: 'proxyGroupsCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `Breaking changes`
  String get changelogBreaking {
    return Intl.message(
      'Breaking changes',
      name: 'changelogBreaking',
      desc: '',
      args: [],
    );
  }

  /// `New features`
  String get changelogFeatures {
    return Intl.message(
      'New features',
      name: 'changelogFeatures',
      desc: '',
      args: [],
    );
  }

  /// `Bug fixes`
  String get changelogFixes {
    return Intl.message(
      'Bug fixes',
      name: 'changelogFixes',
      desc: '',
      args: [],
    );
  }

  /// `Performance`
  String get changelogPerformance {
    return Intl.message(
      'Performance',
      name: 'changelogPerformance',
      desc: '',
      args: [],
    );
  }

  /// `Reverts`
  String get changelogReverts {
    return Intl.message(
      'Reverts',
      name: 'changelogReverts',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Minimize`
  String get minimize {
    return Intl.message('Minimize', name: 'minimize', desc: '', args: []);
  }

  /// `Maximize`
  String get maximize {
    return Intl.message('Maximize', name: 'maximize', desc: '', args: []);
  }

  /// `Restore down`
  String get unmaximize {
    return Intl.message('Restore down', name: 'unmaximize', desc: '', args: []);
  }

  /// `Pin window`
  String get pinWindow {
    return Intl.message('Pin window', name: 'pinWindow', desc: '', args: []);
  }

  /// `Unpin window`
  String get unpinWindow {
    return Intl.message(
      'Unpin window',
      name: 'unpinWindow',
      desc: '',
      args: [],
    );
  }

  /// `Exit full screen`
  String get exitFullScreen {
    return Intl.message(
      'Exit full screen',
      name: 'exitFullScreen',
      desc: '',
      args: [],
    );
  }

  /// `Flashlight`
  String get torch {
    return Intl.message('Flashlight', name: 'torch', desc: '', args: []);
  }

  /// `Choose from album`
  String get pickFromAlbum {
    return Intl.message(
      'Choose from album',
      name: 'pickFromAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Close connections`
  String get closeConnections {
    return Intl.message(
      'Close connections',
      name: 'closeConnections',
      desc: '',
      args: [],
    );
  }

  /// `Scroll to selected`
  String get scrollToSelected {
    return Intl.message(
      'Scroll to selected',
      name: 'scrollToSelected',
      desc: '',
      args: [],
    );
  }

  /// `Expand`
  String get showMore {
    return Intl.message('Expand', name: 'showMore', desc: '', args: []);
  }

  /// `Collapse`
  String get showLess {
    return Intl.message('Collapse', name: 'showLess', desc: '', args: []);
  }

  /// `Previous match`
  String get previousMatch {
    return Intl.message(
      'Previous match',
      name: 'previousMatch',
      desc: '',
      args: [],
    );
  }

  /// `Next match`
  String get nextMatch {
    return Intl.message('Next match', name: 'nextMatch', desc: '', args: []);
  }

  /// `Clear search`
  String get clearSearch {
    return Intl.message(
      'Clear search',
      name: 'clearSearch',
      desc: '',
      args: [],
    );
  }

  /// `No matching results`
  String get noSearchResults {
    return Intl.message(
      'No matching results',
      name: 'noSearchResults',
      desc: '',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Authorize`
  String get authorize {
    return Intl.message('Authorize', name: 'authorize', desc: '', args: []);
  }

  /// `App list permission required`
  String get installedAppsPermissionRequired {
    return Intl.message(
      'App list permission required',
      name: 'installedAppsPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.`
  String get installedAppsPermissionDesc {
    return Intl.message(
      'This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.',
      name: 'installedAppsPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.`
  String get installedAppsPermissionDeniedMessage {
    return Intl.message(
      'The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.',
      name: 'installedAppsPermissionDeniedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Outbound IP`
  String get outboundIp {
    return Intl.message('Outbound IP', name: 'outboundIp', desc: '', args: []);
  }

  /// `IP address`
  String get ipAddress {
    return Intl.message('IP address', name: 'ipAddress', desc: '', args: []);
  }

  /// `Level`
  String get ipQualityLevel {
    return Intl.message('Level', name: 'ipQualityLevel', desc: '', args: []);
  }

  /// `Good`
  String get ipQualityGood {
    return Intl.message('Good', name: 'ipQualityGood', desc: '', args: []);
  }

  /// `Normal`
  String get ipQualityNormal {
    return Intl.message('Normal', name: 'ipQualityNormal', desc: '', args: []);
  }

  /// `Risky`
  String get ipQualityRisky {
    return Intl.message('Risky', name: 'ipQualityRisky', desc: '', args: []);
  }

  /// `Type`
  String get ipType {
    return Intl.message('Type', name: 'ipType', desc: '', args: []);
  }

  /// `Residential`
  String get ipTypeResidential {
    return Intl.message(
      'Residential',
      name: 'ipTypeResidential',
      desc: '',
      args: [],
    );
  }

  /// `Mobile network`
  String get ipTypeMobile {
    return Intl.message(
      'Mobile network',
      name: 'ipTypeMobile',
      desc: '',
      args: [],
    );
  }

  /// `Business`
  String get ipTypeBusiness {
    return Intl.message('Business', name: 'ipTypeBusiness', desc: '', args: []);
  }

  /// `Data center`
  String get ipTypeHosting {
    return Intl.message(
      'Data center',
      name: 'ipTypeHosting',
      desc: '',
      args: [],
    );
  }

  /// `Flags`
  String get ipFlags {
    return Intl.message('Flags', name: 'ipFlags', desc: '', args: []);
  }

  /// `Proxy`
  String get ipFlagProxy {
    return Intl.message('Proxy', name: 'ipFlagProxy', desc: '', args: []);
  }

  /// `VPN`
  String get ipFlagVpn {
    return Intl.message('VPN', name: 'ipFlagVpn', desc: '', args: []);
  }

  /// `Tor`
  String get ipFlagTor {
    return Intl.message('Tor', name: 'ipFlagTor', desc: '', args: []);
  }

  /// `Abuse history`
  String get ipFlagAbuser {
    return Intl.message(
      'Abuse history',
      name: 'ipFlagAbuser',
      desc: '',
      args: [],
    );
  }

  /// `Organization`
  String get ipOrganization {
    return Intl.message(
      'Organization',
      name: 'ipOrganization',
      desc: '',
      args: [],
    );
  }

  /// `ASN`
  String get ipAsn {
    return Intl.message('ASN', name: 'ipAsn', desc: '', args: []);
  }

  /// `Answered by`
  String get ipQualitySource {
    return Intl.message(
      'Answered by',
      name: 'ipQualitySource',
      desc: '',
      args: [],
    );
  }

  /// `Sources`
  String get ipQualitySources {
    return Intl.message(
      'Sources',
      name: 'ipQualitySources',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't determine the IP type`
  String get ipQualityFailed {
    return Intl.message(
      'Couldn\'t determine the IP type',
      name: 'ipQualityFailed',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get ipQualityRetry {
    return Intl.message(
      'Check again',
      name: 'ipQualityRetry',
      desc: '',
      args: [],
    );
  }

  /// `No type`
  String get ipSourceNoType {
    return Intl.message('No type', name: 'ipSourceNoType', desc: '', args: []);
  }

  /// `Rate limited`
  String get ipSourceRateLimited {
    return Intl.message(
      'Rate limited',
      name: 'ipSourceRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Different outbound IP`
  String get ipSourceIpMismatch {
    return Intl.message(
      'Different outbound IP',
      name: 'ipSourceIpMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Hide IP`
  String get hideIp {
    return Intl.message('Hide IP', name: 'hideIp', desc: '', args: []);
  }

  /// `Editor unavailable`
  String get editorUnavailable {
    return Intl.message(
      'Editor unavailable',
      name: 'editorUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Replace`
  String get replace {
    return Intl.message('Replace', name: 'replace', desc: '', args: []);
  }

  /// `Replace all`
  String get replaceAll {
    return Intl.message('Replace all', name: 'replaceAll', desc: '', args: []);
  }

  /// `Camera permission required`
  String get cameraPermissionRequired {
    return Intl.message(
      'Camera permission required',
      name: 'cameraPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.`
  String get cameraPermissionDesc {
    return Intl.message(
      'Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.',
      name: 'cameraPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Camera unavailable`
  String get cameraUnavailable {
    return Intl.message(
      'Camera unavailable',
      name: 'cameraUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `This QR code has no binding code`
  String get invalidProfileQrcode {
    return Intl.message(
      'This QR code has no binding code',
      name: 'invalidProfileQrcode',
      desc: '',
      args: [],
    );
  }

  /// `DNS queries`
  String get dnsQueries {
    return Intl.message('DNS queries', name: 'dnsQueries', desc: '', args: []);
  }

  /// `Runtime logs`
  String get logsRunning {
    return Intl.message(
      'Runtime logs',
      name: 'logsRunning',
      desc: '',
      args: [],
    );
  }

  /// `Info`
  String get logFilterInfo {
    return Intl.message('Info', name: 'logFilterInfo', desc: '', args: []);
  }

  /// `Warning`
  String get logFilterWarning {
    return Intl.message(
      'Warning',
      name: 'logFilterWarning',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get logFilterError {
    return Intl.message('Error', name: 'logFilterError', desc: '', args: []);
  }

  /// `Record type`
  String get recordType {
    return Intl.message('Record type', name: 'recordType', desc: '', args: []);
  }

  /// `Answers`
  String get answers {
    return Intl.message('Answers', name: 'answers', desc: '', args: []);
  }

  /// `Response code`
  String get responseCode {
    return Intl.message(
      'Response code',
      name: 'responseCode',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `Initiator`
  String get initiator {
    return Intl.message('Initiator', name: 'initiator', desc: '', args: []);
  }

  /// `Cache`
  String get cache {
    return Intl.message('Cache', name: 'cache', desc: '', args: []);
  }

  /// `Yes`
  String get yes {
    return Intl.message('Yes', name: 'yes', desc: '', args: []);
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  /// `This external resource is not a text file`
  String get nonTextProviderFile {
    return Intl.message(
      'This external resource is not a text file',
      name: 'nonTextProviderFile',
      desc: '',
      args: [],
    );
  }

  /// `Add proxy`
  String get addCustomProxy {
    return Intl.message(
      'Add proxy',
      name: 'addCustomProxy',
      desc: '',
      args: [],
    );
  }

  /// `The configuration must be a YAML mapping with a name and a type`
  String get definitionNotMap {
    return Intl.message(
      'The configuration must be a YAML mapping with a name and a type',
      name: 'definitionNotMap',
      desc: '',
      args: [],
    );
  }

  /// `The rule must start with a supported type, such as DOMAIN,example.com,DIRECT`
  String get ruleTextInvalid {
    return Intl.message(
      'The rule must start with a supported type, such as DOMAIN,example.com,DIRECT',
      name: 'ruleTextInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT`
  String get ruleListInvalid {
    return Intl.message(
      'The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT',
      name: 'ruleListInvalid',
      desc: '',
      args: [],
    );
  }

  /// `No proxy could be read from the links`
  String get shareLinksInvalid {
    return Intl.message(
      'No proxy could be read from the links',
      name: 'shareLinksInvalid',
      desc: '',
      args: [],
    );
  }

  /// `No proxy could be read from {link}`
  String shareLinkUnreadable(Object link) {
    return Intl.message(
      'No proxy could be read from $link',
      name: 'shareLinkUnreadable',
      desc: '',
      args: [link],
    );
  }

  /// `{name} and others ({count} proxies)`
  String proxiesProfileLabel(Object name, Object count) {
    return Intl.message(
      '$name and others ($count proxies)',
      name: 'proxiesProfileLabel',
      desc: '',
      args: [name, count],
    );
  }

  /// `Enter one link here; edit several from the quick edit of the list`
  String get singleShareLinkOnly {
    return Intl.message(
      'Enter one link here; edit several from the quick edit of the list',
      name: 'singleShareLinkOnly',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get username {
    return Intl.message('Username', name: 'username', desc: '', args: []);
  }

  /// `Empty fallback`
  String get emptyFallback {
    return Intl.message(
      'Empty fallback',
      name: 'emptyFallback',
      desc: '',
      args: [],
    );
  }

  /// `Default selection`
  String get defaultSelected {
    return Intl.message(
      'Default selection',
      name: 'defaultSelected',
      desc: '',
      args: [],
    );
  }

  /// `Hash by inbound user`
  String get hashByInUser {
    return Intl.message(
      'Hash by inbound user',
      name: 'hashByInUser',
      desc: '',
      args: [],
    );
  }

  /// `No local proxies`
  String get appProxiesEmpty {
    return Intl.message(
      'No local proxies',
      name: 'appProxiesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get nodes {
    return Intl.message('Nodes', name: 'nodes', desc: '', args: []);
  }

  /// `Local proxies`
  String get localProxies {
    return Intl.message(
      'Local proxies',
      name: 'localProxies',
      desc: '',
      args: [],
    );
  }

  /// `The name is empty`
  String get customIssueEmptyName {
    return Intl.message(
      'The name is empty',
      name: 'customIssueEmptyName',
      desc: '',
      args: [],
    );
  }

  /// `{name} is a built-in policy name and cannot be used here`
  String customIssueReservedName(Object name) {
    return Intl.message(
      '$name is a built-in policy name and cannot be used here',
      name: 'customIssueReservedName',
      desc: '',
      args: [name],
    );
  }

  /// `The name {name} is already used by another proxy or proxy group`
  String customIssueDuplicateName(Object name) {
    return Intl.message(
      'The name $name is already used by another proxy or proxy group',
      name: 'customIssueDuplicateName',
      desc: '',
      args: [name],
    );
  }

  /// `The core cannot parse this proxy: {message}`
  String customIssueCoreRejected(Object message) {
    return Intl.message(
      'The core cannot parse this proxy: $message',
      name: 'customIssueCoreRejected',
      desc: '',
      args: [message],
    );
  }

  /// `These proxies or policies do not exist: {names}`
  String customIssueMissingProxies(Object names) {
    return Intl.message(
      'These proxies or policies do not exist: $names',
      name: 'customIssueMissingProxies',
      desc: '',
      args: [names],
    );
  }

  /// `These proxy providers do not exist: {names}`
  String customIssueMissingProviders(Object names) {
    return Intl.message(
      'These proxy providers do not exist: $names',
      name: 'customIssueMissingProviders',
      desc: '',
      args: [names],
    );
  }

  /// `No proxies or proxy providers are selected, so the core rejects this group`
  String get customIssueNoProxySource {
    return Intl.message(
      'No proxies or proxy providers are selected, so the core rejects this group',
      name: 'customIssueNoProxySource',
      desc: '',
      args: [],
    );
  }

  /// `Proxy groups reference each other in a loop: {path}`
  String customIssueGroupLoop(Object path) {
    return Intl.message(
      'Proxy groups reference each other in a loop: $path',
      name: 'customIssueGroupLoop',
      desc: '',
      args: [path],
    );
  }

  /// `The empty fallback must be a proxy, but {name} does not exist or is a proxy group`
  String customIssueInvalidEmptyFallback(Object name) {
    return Intl.message(
      'The empty fallback must be a proxy, but $name does not exist or is a proxy group',
      name: 'customIssueInvalidEmptyFallback',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is not a valid regex: {message}`
  String customIssueInvalidFilter(Object name, Object message) {
    return Intl.message(
      '$name is not a valid regex: $message',
      name: 'customIssueInvalidFilter',
      desc: '',
      args: [name, message],
    );
  }

  /// `The dialer proxy {name} does not exist`
  String customIssueMissingDialer(Object name) {
    return Intl.message(
      'The dialer proxy $name does not exist',
      name: 'customIssueMissingDialer',
      desc: '',
      args: [name],
    );
  }

  /// `{proxy} dials through {target}, which leads back to {proxy}, so the dial loops`
  String customIssueDialerLoop(Object proxy, Object target) {
    return Intl.message(
      '$proxy dials through $target, which leads back to $proxy, so the dial loops',
      name: 'customIssueDialerLoop',
      desc: '',
      args: [proxy, target],
    );
  }

  /// `Dialing through {name} leads back to the proxy that uses it, so the connection was stopped`
  String dialerProxyLoopStopped(Object name) {
    return Intl.message(
      'Dialing through $name leads back to the proxy that uses it, so the connection was stopped',
      name: 'dialerProxyLoopStopped',
      desc: '',
      args: [name],
    );
  }

  /// `{count} items have problems, and applying this profile may fail`
  String customIssuesSummary(Object count) {
    return Intl.message(
      '$count items have problems, and applying this profile may fail',
      name: 'customIssuesSummary',
      desc: '',
      args: [count],
    );
  }

  /// `{label} is still used by {profiles}, which will not work properly once it is deleted. Are you sure you want to delete it?`
  String providerInUse(Object label, Object profiles) {
    return Intl.message(
      '$label is still used by $profiles, which will not work properly once it is deleted. Are you sure you want to delete it?',
      name: 'providerInUse',
      desc: '',
      args: [label, profiles],
    );
  }

  /// `{label} is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?`
  String proxyGroupInUse(Object label) {
    return Intl.message(
      '$label is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?',
      name: 'proxyGroupInUse',
      desc: '',
      args: [label],
    );
  }

  /// `These proxies will be deleted: {removed}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?`
  String proxiesRemovedTip(Object removed) {
    return Intl.message(
      'These proxies will be deleted: $removed. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?',
      name: 'proxiesRemovedTip',
      desc: '',
      args: [removed],
    );
  }

  /// `These proxies will be deleted: {removed}. These will be added: {added}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?`
  String proxiesReplacedTip(Object removed, Object added) {
    return Intl.message(
      'These proxies will be deleted: $removed. These will be added: $added. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?',
      name: 'proxiesReplacedTip',
      desc: '',
      args: [removed, added],
    );
  }

  /// `Size`
  String get fontSize {
    return Intl.message('Size', name: 'fontSize', desc: '', args: []);
  }

  /// `Large`
  String get large {
    return Intl.message('Large', name: 'large', desc: '', args: []);
  }

  /// `Extra large`
  String get extraLarge {
    return Intl.message('Extra large', name: 'extraLarge', desc: '', args: []);
  }

  /// `Switch profile`
  String get switchProfile {
    return Intl.message(
      'Switch profile',
      name: 'switchProfile',
      desc: '',
      args: [],
    );
  }

  /// `Last updated`
  String get lastUpdated {
    return Intl.message(
      'Last updated',
      name: 'lastUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Filters`
  String get filters {
    return Intl.message('Filters', name: 'filters', desc: '', args: []);
  }

  /// `Label`
  String get label {
    return Intl.message('Label', name: 'label', desc: '', args: []);
  }

  /// `Regex`
  String get regex {
    return Intl.message('Regex', name: 'regex', desc: '', args: []);
  }

  /// `Match case`
  String get matchCase {
    return Intl.message('Match case', name: 'matchCase', desc: '', args: []);
  }

  /// `Icon sets`
  String get iconSets {
    return Intl.message('Icon sets', name: 'iconSets', desc: '', args: []);
  }

  /// `Not a valid icon set`
  String get invalidIconSet {
    return Intl.message(
      'Not a valid icon set',
      name: 'invalidIconSet',
      desc: '',
      args: [],
    );
  }

  /// `Suggested`
  String get recommendedIcons {
    return Intl.message(
      'Suggested',
      name: 'recommendedIcons',
      desc: '',
      args: [],
    );
  }

  /// `Local image`
  String get localImage {
    return Intl.message('Local image', name: 'localImage', desc: '', args: []);
  }

  /// `No icon sets yet. Add them in Custom profile resources → Icon sets`
  String get iconSetsEmptyTip {
    return Intl.message(
      'No icon sets yet. Add them in Custom profile resources → Icon sets',
      name: 'iconSetsEmptyTip',
      desc: '',
      args: [],
    );
  }

  /// `Outbound`
  String get outbound {
    return Intl.message('Outbound', name: 'outbound', desc: '', args: []);
  }

  /// `Strict route`
  String get strictRoute {
    return Intl.message(
      'Strict route',
      name: 'strictRoute',
      desc: '',
      args: [],
    );
  }

  /// `TCP congestion control`
  String get congestionController {
    return Intl.message(
      'TCP congestion control',
      name: 'congestionController',
      desc: '',
      args: [],
    );
  }

  /// `TCP congestion control works only with the mips stack.`
  String get congestionControllerDesc {
    return Intl.message(
      'TCP congestion control works only with the mips stack.',
      name: 'congestionControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Route exclude addresses`
  String get routeExcludeAddress {
    return Intl.message(
      'Route exclude addresses',
      name: 'routeExcludeAddress',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive idle`
  String get keepAliveIdle {
    return Intl.message(
      'TCP keep-alive idle',
      name: 'keepAliveIdle',
      desc: '',
      args: [],
    );
  }

  /// `Disable TCP keep-alive`
  String get disableKeepAlive {
    return Intl.message(
      'Disable TCP keep-alive',
      name: 'disableKeepAlive',
      desc: '',
      args: [],
    );
  }

  /// `Routing mark`
  String get routingMark {
    return Intl.message(
      'Routing mark',
      name: 'routingMark',
      desc: '',
      args: [],
    );
  }

  /// `Strict route keeps traffic such as DNS from bypassing the virtual adapter, and with IPv6 off it blocks this device's IPv6 connections.`
  String get strictRouteDesc {
    return Intl.message(
      'Strict route keeps traffic such as DNS from bypassing the virtual adapter, and with IPv6 off it blocks this device\'s IPv6 connections.',
      name: 'strictRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Startup failed`
  String get initFailed {
    return Intl.message(
      'Startup failed',
      name: 'initFailed',
      desc: '',
      args: [],
    );
  }

  /// `天机云 ran into an error while starting and can't continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.`
  String get initFailedTip {
    return Intl.message(
      '天机云 ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.',
      name: 'initFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Error details`
  String get errorDetails {
    return Intl.message(
      'Error details',
      name: 'errorDetails',
      desc: '',
      args: [],
    );
  }

  /// `Stack trace`
  String get stackTrace {
    return Intl.message('Stack trace', name: 'stackTrace', desc: '', args: []);
  }

  /// `This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.`
  String get clearDataAndExitTip {
    return Intl.message(
      'This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.',
      name: 'clearDataAndExitTip',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't clear the data: {detail}`
  String clearDataFailed(Object detail) {
    return Intl.message(
      'Couldn\'t clear the data: $detail',
      name: 'clearDataFailed',
      desc: '',
      args: [detail],
    );
  }

  /// `Bypass private addresses`
  String get bypassPrivateRoute {
    return Intl.message(
      'Bypass private addresses',
      name: 'bypassPrivateRoute',
      desc: '',
      args: [],
    );
  }

  /// `Disable ICMP forwarding`
  String get disableIcmpForwarding {
    return Intl.message(
      'Disable ICMP forwarding',
      name: 'disableIcmpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `With ICMP forwarding disabled, the virtual adapter answers ping itself, so ping no longer shows the real latency.`
  String get disableIcmpForwardingDesc {
    return Intl.message(
      'With ICMP forwarding disabled, the virtual adapter answers ping itself, so ping no longer shows the real latency.',
      name: 'disableIcmpForwardingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Excluded interfaces`
  String get excludeInterface {
    return Intl.message(
      'Excluded interfaces',
      name: 'excludeInterface',
      desc: '',
      args: [],
    );
  }

  /// `Included interfaces`
  String get includeInterface {
    return Intl.message(
      'Included interfaces',
      name: 'includeInterface',
      desc: '',
      args: [],
    );
  }

  /// `Only traffic arriving on included interfaces goes through the virtual adapter, and excluded interfaces no longer apply.`
  String get includeInterfaceDesc {
    return Intl.message(
      'Only traffic arriving on included interfaces goes through the virtual adapter, and excluded interfaces no longer apply.',
      name: 'includeInterfaceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Included user IDs`
  String get includeUid {
    return Intl.message(
      'Included user IDs',
      name: 'includeUid',
      desc: '',
      args: [],
    );
  }

  /// `Excluded user IDs`
  String get excludeUid {
    return Intl.message(
      'Excluded user IDs',
      name: 'excludeUid',
      desc: '',
      args: [],
    );
  }

  /// `Excluded source ports`
  String get excludeSrcPort {
    return Intl.message(
      'Excluded source ports',
      name: 'excludeSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `Excluded destination ports`
  String get excludeDstPort {
    return Intl.message(
      'Excluded destination ports',
      name: 'excludeDstPort',
      desc: '',
      args: [],
    );
  }

  /// `UDP timeout`
  String get udpTimeout {
    return Intl.message('UDP timeout', name: 'udpTimeout', desc: '', args: []);
  }

  /// `The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.`
  String get udpTimeoutDesc {
    return Intl.message(
      'The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.',
      name: 'udpTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Without this entry, the virtual adapter hijacks every DNS query to port 53 (any:53).`
  String get dnsHijackDesc {
    return Intl.message(
      'Without this entry, the virtual adapter hijacks every DNS query to port 53 (any:53).',
      name: 'dnsHijackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Entries added here replace the virtual adapter settings of every profile; anything not added keeps the profile's own setting. Entries a custom profile adds itself take precedence.`
  String get tunOverrideDesc {
    return Intl.message(
      'Entries added here replace the virtual adapter settings of every profile; anything not added keeps the profile\'s own setting. Entries a custom profile adds itself take precedence.',
      name: 'tunOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Entries added here replace the setting of every profile; anything not added keeps the profile's own setting, or the core default when the profile has none.`
  String get generalOverrideDesc {
    return Intl.message(
      'Entries added here replace the setting of every profile; anything not added keeps the profile\'s own setting, or the core default when the profile has none.',
      name: 'generalOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Applies to this profile only and takes precedence over the virtual adapter override entries in the network settings.`
  String get profileTunSettingsDesc {
    return Intl.message(
      'Applies to this profile only and takes precedence over the virtual adapter override entries in the network settings.',
      name: 'profileTunSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 setting} other{{count} settings}}`
  String settingsCount(num count) {
    return Intl.plural(
      count,
      one: '1 setting',
      other: '$count settings',
      name: 'settingsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} in effect`
  String sectionsInEffect(Object count) {
    return Intl.message(
      '$count in effect',
      name: 'sectionsInEffect',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 item} other{{count} items}}`
  String itemsCount(num count) {
    return Intl.plural(
      count,
      one: '1 item',
      other: '$count items',
      name: 'itemsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Name prefix`
  String get additionalPrefix {
    return Intl.message(
      'Name prefix',
      name: 'additionalPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Name suffix`
  String get additionalSuffix {
    return Intl.message(
      'Name suffix',
      name: 'additionalSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Skip certificate verification`
  String get skipCertVerify {
    return Intl.message(
      'Skip certificate verification',
      name: 'skipCertVerify',
      desc: '',
      args: [],
    );
  }

  /// `IP version`
  String get ipVersion {
    return Intl.message('IP version', name: 'ipVersion', desc: '', args: []);
  }

  /// `Add filters`
  String get addFilters {
    return Intl.message('Add filters', name: 'addFilters', desc: '', args: []);
  }

  /// `{label}: {message}`
  String failedItem(Object label, Object message) {
    return Intl.message(
      '$label: $message',
      name: 'failedItem',
      desc: '',
      args: [label, message],
    );
  }

  /// `{count} items failed. Tap to view`
  String failedCount(Object count) {
    return Intl.message(
      '$count items failed. Tap to view',
      name: 'failedCount',
      desc: '',
      args: [count],
    );
  }

  /// `This file is not a config that can be imported`
  String get importConfigInvalid {
    return Intl.message(
      'This file is not a config that can be imported',
      name: 'importConfigInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Importing replaces the proxy groups, rules and settings this profile has now`
  String get importConfigReplaceTip {
    return Intl.message(
      'Importing replaces the proxy groups, rules and settings this profile has now',
      name: 'importConfigReplaceTip',
      desc: '',
      args: [],
    );
  }

  /// `Network name`
  String get networkName {
    return Intl.message(
      'Network name',
      name: 'networkName',
      desc: '',
      args: [],
    );
  }

  /// `Network secret`
  String get networkSecret {
    return Intl.message(
      'Network secret',
      name: 'networkSecret',
      desc: '',
      args: [],
    );
  }

  /// `Peers`
  String get peers {
    return Intl.message('Peers', name: 'peers', desc: '', args: []);
  }

  /// `Virtual IPv4`
  String get virtualIpv4 {
    return Intl.message(
      'Virtual IPv4',
      name: 'virtualIpv4',
      desc: '',
      args: [],
    );
  }

  /// `Hostname`
  String get hostname {
    return Intl.message('Hostname', name: 'hostname', desc: '', args: []);
  }

  /// `Exit nodes`
  String get exitNodes {
    return Intl.message('Exit nodes', name: 'exitNodes', desc: '', args: []);
  }

  /// `Cipher`
  String get cipher {
    return Intl.message('Cipher', name: 'cipher', desc: '', args: []);
  }

  /// `Protocol`
  String get protocol {
    return Intl.message('Protocol', name: 'protocol', desc: '', args: []);
  }

  /// `Protocol parameter`
  String get protocolParam {
    return Intl.message(
      'Protocol parameter',
      name: 'protocolParam',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation`
  String get obfs {
    return Intl.message('Obfuscation', name: 'obfs', desc: '', args: []);
  }

  /// `Obfuscation parameter`
  String get obfsParam {
    return Intl.message(
      'Obfuscation parameter',
      name: 'obfsParam',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation password`
  String get obfsPassword {
    return Intl.message(
      'Obfuscation password',
      name: 'obfsPassword',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation mode`
  String get obfsMode {
    return Intl.message(
      'Obfuscation mode',
      name: 'obfsMode',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation host`
  String get obfsHost {
    return Intl.message(
      'Obfuscation host',
      name: 'obfsHost',
      desc: '',
      args: [],
    );
  }

  /// `Plugin`
  String get plugin {
    return Intl.message('Plugin', name: 'plugin', desc: '', args: []);
  }

  /// `Plugin mode`
  String get pluginMode {
    return Intl.message('Plugin mode', name: 'pluginMode', desc: '', args: []);
  }

  /// `Plugin host`
  String get pluginHost {
    return Intl.message('Plugin host', name: 'pluginHost', desc: '', args: []);
  }

  /// `Plugin path`
  String get pluginPath {
    return Intl.message('Plugin path', name: 'pluginPath', desc: '', args: []);
  }

  /// `Plugin username`
  String get pluginUsername {
    return Intl.message(
      'Plugin username',
      name: 'pluginUsername',
      desc: '',
      args: [],
    );
  }

  /// `Plugin password`
  String get pluginPassword {
    return Intl.message(
      'Plugin password',
      name: 'pluginPassword',
      desc: '',
      args: [],
    );
  }

  /// `Plugin cipher`
  String get pluginCipher {
    return Intl.message(
      'Plugin cipher',
      name: 'pluginCipher',
      desc: '',
      args: [],
    );
  }

  /// `Private key`
  String get privateKey {
    return Intl.message('Private key', name: 'privateKey', desc: '', args: []);
  }

  /// `Public key`
  String get publicKey {
    return Intl.message('Public key', name: 'publicKey', desc: '', args: []);
  }

  /// `Private key passphrase`
  String get privateKeyPassphrase {
    return Intl.message(
      'Private key passphrase',
      name: 'privateKeyPassphrase',
      desc: '',
      args: [],
    );
  }

  /// `Pre-shared key`
  String get preSharedKey {
    return Intl.message(
      'Pre-shared key',
      name: 'preSharedKey',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get secretKey {
    return Intl.message('Key', name: 'secretKey', desc: '', args: []);
  }

  /// `Transport`
  String get transport {
    return Intl.message('Transport', name: 'transport', desc: '', args: []);
  }

  /// `Upload bandwidth`
  String get uploadBandwidth {
    return Intl.message(
      'Upload bandwidth',
      name: 'uploadBandwidth',
      desc: '',
      args: [],
    );
  }

  /// `Download bandwidth`
  String get downloadBandwidth {
    return Intl.message(
      'Download bandwidth',
      name: 'downloadBandwidth',
      desc: '',
      args: [],
    );
  }

  /// `Protocol version`
  String get protocolVersion {
    return Intl.message(
      'Protocol version',
      name: 'protocolVersion',
      desc: '',
      args: [],
    );
  }

  /// `Port hopping`
  String get portHopping {
    return Intl.message(
      'Port hopping',
      name: 'portHopping',
      desc: '',
      args: [],
    );
  }

  /// `Hop interval`
  String get hopInterval {
    return Intl.message(
      'Hop interval',
      name: 'hopInterval',
      desc: '',
      args: [],
    );
  }

  /// `Congestion control`
  String get congestionControl {
    return Intl.message(
      'Congestion control',
      name: 'congestionControl',
      desc: '',
      args: [],
    );
  }

  /// `UDP relay mode`
  String get udpRelayMode {
    return Intl.message(
      'UDP relay mode',
      name: 'udpRelayMode',
      desc: '',
      args: [],
    );
  }

  /// `Allowed IPs`
  String get allowedIps {
    return Intl.message('Allowed IPs', name: 'allowedIps', desc: '', args: []);
  }

  /// `Remote DNS resolution`
  String get remoteDnsResolve {
    return Intl.message(
      'Remote DNS resolution',
      name: 'remoteDnsResolve',
      desc: '',
      args: [],
    );
  }

  /// `Client fingerprint`
  String get clientFingerprint {
    return Intl.message(
      'Client fingerprint',
      name: 'clientFingerprint',
      desc: '',
      args: [],
    );
  }

  /// `Request headers`
  String get requestHeaders {
    return Intl.message(
      'Request headers',
      name: 'requestHeaders',
      desc: '',
      args: [],
    );
  }

  /// `{transport} Headers`
  String transportHeaders(Object transport) {
    return Intl.message(
      '$transport Headers',
      name: 'transportHeaders',
      desc: '',
      args: [transport],
    );
  }

  /// `Required`
  String get required {
    return Intl.message('Required', name: 'required', desc: '', args: []);
  }

  /// `Age secret key`
  String get ageSecretKey {
    return Intl.message(
      'Age secret key',
      name: 'ageSecretKey',
      desc: '',
      args: [],
    );
  }

  /// `Encrypted profile`
  String get ageEncryptedProfile {
    return Intl.message(
      'Encrypted profile',
      name: 'ageEncryptedProfile',
      desc: '',
      args: [],
    );
  }

  /// `This profile is encrypted with age and needs an age secret key to decrypt`
  String get ageSecretKeyRequiredTip {
    return Intl.message(
      'This profile is encrypted with age and needs an age secret key to decrypt',
      name: 'ageSecretKeyRequiredTip',
      desc: '',
      args: [],
    );
  }

  /// `Holds the start button and can't be removed`
  String get currentOutboundDesc {
    return Intl.message(
      'Holds the start button and can\'t be removed',
      name: 'currentOutboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Running`
  String get running {
    return Intl.message('Running', name: 'running', desc: '', args: []);
  }

  /// `Root`
  String get root {
    return Intl.message('Root', name: 'root', desc: '', args: []);
  }

  /// `Not running`
  String get notRunning {
    return Intl.message('Not running', name: 'notRunning', desc: '', args: []);
  }

  /// `Peak {value}`
  String trafficPeak(Object value) {
    return Intl.message(
      'Peak $value',
      name: 'trafficPeak',
      desc: '',
      args: [value],
    );
  }

  /// `Total {value}`
  String trafficTotal(Object value) {
    return Intl.message(
      'Total $value',
      name: 'trafficTotal',
      desc: '',
      args: [value],
    );
  }

  /// `Quality`
  String get ipQualityShort {
    return Intl.message('Quality', name: 'ipQualityShort', desc: '', args: []);
  }

  /// `Unknown type`
  String get ipTypeUnknown {
    return Intl.message(
      'Unknown type',
      name: 'ipTypeUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Tap the icon to retry`
  String get tapIconToRetry {
    return Intl.message(
      'Tap the icon to retry',
      name: 'tapIconToRetry',
      desc: '',
      args: [],
    );
  }

  /// `Traffic takeover`
  String get networkTakeover {
    return Intl.message(
      'Traffic takeover',
      name: 'networkTakeover',
      desc: '',
      args: [],
    );
  }

  /// `Port {port}`
  String portValue(Object port) {
    return Intl.message(
      'Port $port',
      name: 'portValue',
      desc: '',
      args: [port],
    );
  }

  /// `{count, plural, =1{1 issue} other{{count} issues}}`
  String serviceAbnormalCount(num count) {
    return Intl.plural(
      count,
      one: '1 issue',
      other: '$count issues',
      name: 'serviceAbnormalCount',
      desc: '',
      args: [count],
    );
  }

  /// `All available`
  String get serviceAllAvailable {
    return Intl.message(
      'All available',
      name: 'serviceAllAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Shown on the dashboard`
  String get serviceShownOnDashboard {
    return Intl.message(
      'Shown on the dashboard',
      name: 'serviceShownOnDashboard',
      desc: '',
      args: [],
    );
  }

  /// `{count} timed out`
  String groupTimeoutCount(Object count) {
    return Intl.message(
      '$count timed out',
      name: 'groupTimeoutCount',
      desc: '',
      args: [count],
    );
  }

  /// `groups`
  String get groupCountUnit {
    return Intl.message('groups', name: 'groupCountUnit', desc: '', args: []);
  }

  /// `{count, plural, =1{1 group} other{{count} groups}}`
  String groupCount(num count) {
    return Intl.plural(
      count,
      one: '1 group',
      other: '$count groups',
      name: 'groupCount',
      desc: '',
      args: [count],
    );
  }

  /// `Groups show up here once the core starts`
  String get proxyGroupsAfterStart {
    return Intl.message(
      'Groups show up here once the core starts',
      name: 'proxyGroupsAfterStart',
      desc: '',
      args: [],
    );
  }

  /// `used`
  String get usedShort {
    return Intl.message('used', name: 'usedShort', desc: '', args: []);
  }

  /// `Updated {time}`
  String profileUpdatedAt(Object time) {
    return Intl.message(
      'Updated $time',
      name: 'profileUpdatedAt',
      desc: '',
      args: [time],
    );
  }

  /// `Expires {date}, {days, plural, =1{1 day} other{{days} days}} left`
  String profileExpiresIn(Object date, num days) {
    return Intl.message(
      'Expires $date, ${Intl.plural(days, one: '1 day', other: '$days days')} left',
      name: 'profileExpiresIn',
      desc: '',
      args: [date, days],
    );
  }

  /// `{days, plural, =1{1 day left} other{{days} days left}}`
  String profileDaysLeft(num days) {
    return Intl.plural(
      days,
      one: '1 day left',
      other: '$days days left',
      name: 'profileDaysLeft',
      desc: '',
      args: [days],
    );
  }

  /// `Target`
  String get target {
    return Intl.message('Target', name: 'target', desc: '', args: []);
  }

  /// `Exit`
  String get outboundExit {
    return Intl.message('Exit', name: 'outboundExit', desc: '', args: []);
  }

  /// `Duration`
  String get duration {
    return Intl.message('Duration', name: 'duration', desc: '', args: []);
  }

  /// `Traffic`
  String get traffic {
    return Intl.message('Traffic', name: 'traffic', desc: '', args: []);
  }

  /// `Downloaded`
  String get totalDownload {
    return Intl.message(
      'Downloaded',
      name: 'totalDownload',
      desc: '',
      args: [],
    );
  }

  /// `Uploaded`
  String get totalUpload {
    return Intl.message('Uploaded', name: 'totalUpload', desc: '', args: []);
  }

  /// `From`
  String get initiatorShort {
    return Intl.message('From', name: 'initiatorShort', desc: '', args: []);
  }

  /// `Result`
  String get result {
    return Intl.message('Result', name: 'result', desc: '', args: []);
  }

  /// `Took`
  String get elapsed {
    return Intl.message('Took', name: 'elapsed', desc: '', args: []);
  }

  /// `Connection stats`
  String get connectionStats {
    return Intl.message(
      'Connection stats',
      name: 'connectionStats',
      desc: '',
      args: [],
    );
  }

  /// `Live connections, recent requests and DNS queries`
  String get connectionStatsDesc {
    return Intl.message(
      'Live connections, recent requests and DNS queries',
      name: 'connectionStatsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Memory the app and the core use`
  String get memoryInfoDesc {
    return Intl.message(
      'Memory the app and the core use',
      name: 'memoryInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit dashboard`
  String get editDashboard {
    return Intl.message(
      'Edit dashboard',
      name: 'editDashboard',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Available to add`
  String get dashboardAddableSection {
    return Intl.message(
      'Available to add',
      name: 'dashboardAddableSection',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules} other{{label} SUB-RULE rules were dropped, since custom profiles do not support sub-rules}}`
  String customImportDroppedSubRules(num count, Object label) {
    return Intl.plural(
      count,
      one:
          '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules',
      other:
          '$label SUB-RULE rules were dropped, since custom profiles do not support sub-rules',
      name: 'customImportDroppedSubRules',
      desc: '',
      args: [count, label],
    );
  }

  /// `Auto-include`
  String get autoInclude {
    return Intl.message(
      'Auto-include',
      name: 'autoInclude',
      desc: '',
      args: [],
    );
  }

  /// `All referenced proxies`
  String get allReferencedProxies {
    return Intl.message(
      'All referenced proxies',
      name: 'allReferencedProxies',
      desc: '',
      args: [],
    );
  }

  /// `All referenced proxy providers`
  String get allReferencedProxyProviders {
    return Intl.message(
      'All referenced proxy providers',
      name: 'allReferencedProxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Clear DNS cache`
  String get clearDnsCache {
    return Intl.message(
      'Clear DNS cache',
      name: 'clearDnsCache',
      desc: '',
      args: [],
    );
  }

  /// `DNS cache cleared`
  String get dnsCacheCleared {
    return Intl.message(
      'DNS cache cleared',
      name: 'dnsCacheCleared',
      desc: '',
      args: [],
    );
  }

  /// `Failed to clear DNS cache`
  String get clearDnsCacheFailed {
    return Intl.message(
      'Failed to clear DNS cache',
      name: 'clearDnsCacheFailed',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get select {
    return Intl.message('Select', name: 'select', desc: '', args: []);
  }

  /// `Preferred`
  String get preferred {
    return Intl.message('Preferred', name: 'preferred', desc: '', args: []);
  }

  /// `Add to local proxies`
  String get addToLocalProxies {
    return Intl.message(
      'Add to local proxies',
      name: 'addToLocalProxies',
      desc: '',
      args: [],
    );
  }

  /// `Added {name} to local proxies`
  String addedToLocalProxies(Object name) {
    return Intl.message(
      'Added $name to local proxies',
      name: 'addedToLocalProxies',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is already in local proxies`
  String alreadyInLocalProxies(Object name) {
    return Intl.message(
      '$name is already in local proxies',
      name: 'alreadyInLocalProxies',
      desc: '',
      args: [name],
    );
  }

  /// `MITM`
  String get mitm {
    return Intl.message('MITM', name: 'mitm', desc: '', args: []);
  }

  /// `HTTPS decryption`
  String get httpsDecryption {
    return Intl.message(
      'HTTPS decryption',
      name: 'httpsDecryption',
      desc: '',
      args: [],
    );
  }

  /// `HTTP capture`
  String get httpCapture {
    return Intl.message(
      'HTTP capture',
      name: 'httpCapture',
      desc: '',
      args: [],
    );
  }

  /// `Records requests to the hosts listed under Hostname, to view in connection details. Records stay in memory only.`
  String get httpCaptureDesc {
    return Intl.message(
      'Records requests to the hosts listed under Hostname, to view in connection details. Records stay in memory only.',
      name: 'httpCaptureDesc',
      desc: '',
      args: [],
    );
  }

  /// `No host is listed, so nothing is recorded. Add hosts under Hostname on the MITM page, or from the details of a connection.`
  String get httpCaptureNoHosts {
    return Intl.message(
      'No host is listed, so nothing is recorded. Add hosts under Hostname on the MITM page, or from the details of a connection.',
      name: 'httpCaptureNoHosts',
      desc: '',
      args: [],
    );
  }

  /// `Maximum records`
  String get httpCaptureLimit {
    return Intl.message(
      'Maximum records',
      name: 'httpCaptureLimit',
      desc: '',
      args: [],
    );
  }

  /// `The oldest records go first once this many are kept or they fill {memory} of memory. Each body keeps its first {body}.`
  String httpCaptureLimitDesc(Object memory, Object body) {
    return Intl.message(
      'The oldest records go first once this many are kept or they fill $memory of memory. Each body keeps its first $body.',
      name: 'httpCaptureLimitDesc',
      desc: '',
      args: [memory, body],
    );
  }

  /// `HTTP requests`
  String get httpRequests {
    return Intl.message(
      'HTTP requests',
      name: 'httpRequests',
      desc: '',
      args: [],
    );
  }

  /// `Requests made before capture was on, or since cleared, are not listed.`
  String get httpRequestsMissing {
    return Intl.message(
      'Requests made before capture was on, or since cleared, are not listed.',
      name: 'httpRequestsMissing',
      desc: '',
      args: [],
    );
  }

  /// `This request is no longer kept`
  String get httpRequestCleared {
    return Intl.message(
      'This request is no longer kept',
      name: 'httpRequestCleared',
      desc: '',
      args: [],
    );
  }

  /// `Capture is off`
  String get httpCaptureOff {
    return Intl.message(
      'Capture is off',
      name: 'httpCaptureOff',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get inProgress {
    return Intl.message('In progress', name: 'inProgress', desc: '', args: []);
  }

  /// `Method`
  String get method {
    return Intl.message('Method', name: 'method', desc: '', args: []);
  }

  /// `Original URL`
  String get originalUrl {
    return Intl.message(
      'Original URL',
      name: 'originalUrl',
      desc: '',
      args: [],
    );
  }

  /// `Time to first byte`
  String get timeToFirstByte {
    return Intl.message(
      'Time to first byte',
      name: 'timeToFirstByte',
      desc: '',
      args: [],
    );
  }

  /// `Request body`
  String get requestBody {
    return Intl.message(
      'Request body',
      name: 'requestBody',
      desc: '',
      args: [],
    );
  }

  /// `Response`
  String get response {
    return Intl.message('Response', name: 'response', desc: '', args: []);
  }

  /// `Response body`
  String get responseBody {
    return Intl.message(
      'Response body',
      name: 'responseBody',
      desc: '',
      args: [],
    );
  }

  /// `Response headers`
  String get responseHeaders {
    return Intl.message(
      'Response headers',
      name: 'responseHeaders',
      desc: '',
      args: [],
    );
  }

  /// `Matched rules`
  String get matchedRules {
    return Intl.message(
      'Matched rules',
      name: 'matchedRules',
      desc: '',
      args: [],
    );
  }

  /// `Overview`
  String get overview {
    return Intl.message('Overview', name: 'overview', desc: '', args: []);
  }

  /// `View all`
  String get viewAll {
    return Intl.message('View all', name: 'viewAll', desc: '', args: []);
  }

  /// `Copy as Base64`
  String get copyAsBase64 {
    return Intl.message(
      'Copy as Base64',
      name: 'copyAsBase64',
      desc: '',
      args: [],
    );
  }

  /// `Copy as cURL`
  String get copyAsCurl {
    return Intl.message('Copy as cURL', name: 'copyAsCurl', desc: '', args: []);
  }

  /// `Close connection`
  String get closeConnection {
    return Intl.message(
      'Close connection',
      name: 'closeConnection',
      desc: '',
      args: [],
    );
  }

  /// `Copy host`
  String get copyHost {
    return Intl.message('Copy host', name: 'copyHost', desc: '', args: []);
  }

  /// `Copy destination`
  String get copyDestination {
    return Intl.message(
      'Copy destination',
      name: 'copyDestination',
      desc: '',
      args: [],
    );
  }

  /// `Copy request`
  String get copyRequest {
    return Intl.message(
      'Copy request',
      name: 'copyRequest',
      desc: '',
      args: [],
    );
  }

  /// `Copy response`
  String get copyResponse {
    return Intl.message(
      'Copy response',
      name: 'copyResponse',
      desc: '',
      args: [],
    );
  }

  /// `Copy response body`
  String get copyResponseBody {
    return Intl.message(
      'Copy response body',
      name: 'copyResponseBody',
      desc: '',
      args: [],
    );
  }

  /// `Read as Protobuf without its schema: field numbers only, and the types are guesses.`
  String get httpBodyProtobufGuess {
    return Intl.message(
      'Read as Protobuf without its schema: field numbers only, and the types are guesses.',
      name: 'httpBodyProtobufGuess',
      desc: '',
      args: [],
    );
  }

  /// `Export HAR`
  String get exportHar {
    return Intl.message('Export HAR', name: 'exportHar', desc: '', args: []);
  }

  /// `Add a reject rule`
  String get mitmAddRejectRule {
    return Intl.message(
      'Add a reject rule',
      name: 'mitmAddRejectRule',
      desc: '',
      args: [],
    );
  }

  /// `Add a map local rule`
  String get mitmAddMapLocalRule {
    return Intl.message(
      'Add a map local rule',
      name: 'mitmAddMapLocalRule',
      desc: '',
      args: [],
    );
  }

  /// `Contains private data`
  String get httpExportPrivateTitle {
    return Intl.message(
      'Contains private data',
      name: 'httpExportPrivateTitle',
      desc: '',
      args: [],
    );
  }

  /// `A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.`
  String get httpExportPrivate {
    return Intl.message(
      'A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.',
      name: 'httpExportPrivate',
      desc: '',
      args: [],
    );
  }

  /// `This module is a Stash override, so the rule was copied for you to add by hand.`
  String get mitmRuleCopiedForStash {
    return Intl.message(
      'This module is a Stash override, so the rule was copied for you to add by hand.',
      name: 'mitmRuleCopiedForStash',
      desc: '',
      args: [],
    );
  }

  /// `Binary data`
  String get binaryData {
    return Intl.message('Binary data', name: 'binaryData', desc: '', args: []);
  }

  /// `Not recorded while memory was short.`
  String get httpBodyNotKept {
    return Intl.message(
      'Not recorded while memory was short.',
      name: 'httpBodyNotKept',
      desc: '',
      args: [],
    );
  }

  /// `Only the start of this body was recorded.`
  String get httpBodyTruncated {
    return Intl.message(
      'Only the start of this body was recorded.',
      name: 'httpBodyTruncated',
      desc: '',
      args: [],
    );
  }

  /// `Could not decode {encoding}, so this is the data as it was sent.`
  String httpBodyUndecoded(Object encoding) {
    return Intl.message(
      'Could not decode $encoding, so this is the data as it was sent.',
      name: 'httpBodyUndecoded',
      desc: '',
      args: [encoding],
    );
  }

  /// `天机云 will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.`
  String get mitmEnableTip {
    return Intl.message(
      '天机云 will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.',
      name: 'mitmEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Certificate`
  String get certificate {
    return Intl.message('Certificate', name: 'certificate', desc: '', args: []);
  }

  /// `Generate certificate`
  String get generateCertificate {
    return Intl.message(
      'Generate certificate',
      name: 'generateCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Regenerate certificate`
  String get regenerateCertificate {
    return Intl.message(
      'Regenerate certificate',
      name: 'regenerateCertificate',
      desc: '',
      args: [],
    );
  }

  /// `The new certificate replaces the current one, which 天机云 takes out of this device's trusted roots where it can. Every other device that trusts the current one has to install the new one.`
  String get regenerateCertificateTip {
    return Intl.message(
      'The new certificate replaces the current one, which 天机云 takes out of this device\'s trusted roots where it can. Every other device that trusts the current one has to install the new one.',
      name: 'regenerateCertificateTip',
      desc: '',
      args: [],
    );
  }

  /// `Export certificate`
  String get exportCertificate {
    return Intl.message(
      'Export certificate',
      name: 'exportCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Install to system`
  String get installCertificate {
    return Intl.message(
      'Install to system',
      name: 'installCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Certificate installed`
  String get installCertificateSuccess {
    return Intl.message(
      'Certificate installed',
      name: 'installCertificateSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Valid until {date}`
  String validUntil(Object date) {
    return Intl.message(
      'Valid until $date',
      name: 'validUntil',
      desc: '',
      args: [date],
    );
  }

  /// `Expires {date}`
  String businessExpiryDate(Object date) {
    return Intl.message(
      'Expires $date',
      name: 'businessExpiryDate',
      desc: '',
      args: [date],
    );
  }

  /// `Current line`
  String get businessCurrentLine {
    return Intl.message(
      'Current line',
      name: 'businessCurrentLine',
      desc: '',
      args: [],
    );
  }

  /// `Exit locked`
  String get businessLockedExit {
    return Intl.message(
      'Exit locked',
      name: 'businessLockedExit',
      desc: '',
      args: [],
    );
  }

  /// `Connected · Click to disconnect`
  String get businessConnectedDisconnect {
    return Intl.message(
      'Connected · Click to disconnect',
      name: 'businessConnectedDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Export it and trust it on the devices you want to decrypt.`
  String get mitmCertificateExportTip {
    return Intl.message(
      'Export it and trust it on the devices you want to decrypt.',
      name: 'mitmCertificateExportTip',
      desc: '',
      args: [],
    );
  }

  /// `Trusted`
  String get mitmTrustReady {
    return Intl.message('Trusted', name: 'mitmTrustReady', desc: '', args: []);
  }

  /// `Not fully trusted`
  String get mitmTrustUntrusted {
    return Intl.message(
      'Not fully trusted',
      name: 'mitmTrustUntrusted',
      desc: '',
      args: [],
    );
  }

  /// `Not installed`
  String get mitmTrustNotInstalled {
    return Intl.message(
      'Not installed',
      name: 'mitmTrustNotInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Checking…`
  String get mitmTrustChecking {
    return Intl.message(
      'Checking…',
      name: 'mitmTrustChecking',
      desc: '',
      args: [],
    );
  }

  /// `Trust certificate`
  String get trustCertificate {
    return Intl.message(
      'Trust certificate',
      name: 'trustCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Only apps that trust user certificates, mostly browsers, are decrypted.`
  String get mitmCertificateAndroidReadyTip {
    return Intl.message(
      'Only apps that trust user certificates, mostly browsers, are decrypted.',
      name: 'mitmCertificateAndroidReadyTip',
      desc: '',
      args: [],
    );
  }

  /// `Flatpak browsers need the exported certificate imported by hand.`
  String get mitmCertificateLinuxTip {
    return Intl.message(
      'Flatpak browsers need the exported certificate imported by hand.',
      name: 'mitmCertificateLinuxTip',
      desc: '',
      args: [],
    );
  }

  /// `Chrome and Firefox keep their own certificate stores, which need certutil: {command}`
  String mitmCertutilMissing(Object command) {
    return Intl.message(
      'Chrome and Firefox keep their own certificate stores, which need certutil: $command',
      name: 'mitmCertutilMissing',
      desc: '',
      args: [command],
    );
  }

  /// `Not yet in: {stores}`
  String mitmMissingStores(Object stores) {
    return Intl.message(
      'Not yet in: $stores',
      name: 'mitmMissingStores',
      desc: '',
      args: [stores],
    );
  }

  /// `Adding the certificate to the system's trusted roots failed`
  String get mitmSystemStoreFailed {
    return Intl.message(
      'Adding the certificate to the system\'s trusted roots failed',
      name: 'mitmSystemStoreFailed',
      desc: '',
      args: [],
    );
  }

  /// `No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.`
  String get mitmRootUntilReboot {
    return Intl.message(
      'No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.',
      name: 'mitmRootUntilReboot',
      desc: '',
      args: [],
    );
  }

  /// `The certificate takes effect after the device restarts.`
  String get mitmRootPendingReboot {
    return Intl.message(
      'The certificate takes effect after the device restarts.',
      name: 'mitmRootPendingReboot',
      desc: '',
      args: [],
    );
  }

  /// `Root was found, so the certificate goes into the system's trusted certificates as a TianjiCloud MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device's HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.`
  String get mitmInstallSystemCaTip {
    return Intl.message(
      'Root was found, so the certificate goes into the system\'s trusted certificates as a TianjiCloud MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device\'s HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.',
      name: 'mitmInstallSystemCaTip',
      desc: '',
      args: [],
    );
  }

  /// `No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.`
  String get mitmInstallUserCaTip {
    return Intl.message(
      'No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.',
      name: 'mitmInstallUserCaTip',
      desc: '',
      args: [],
    );
  }

  /// `Saved {fileName} to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.`
  String mitmCertificateSavedTip(Object fileName) {
    return Intl.message(
      'Saved $fileName to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.',
      name: 'mitmCertificateSavedTip',
      desc: '',
      args: [fileName],
    );
  }

  /// `Open settings`
  String get openSettings {
    return Intl.message(
      'Open settings',
      name: 'openSettings',
      desc: '',
      args: [],
    );
  }

  /// `Remove the old certificate, {name}, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.`
  String mitmRemoveOldCertificateTip(Object name) {
    return Intl.message(
      'Remove the old certificate, $name, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.',
      name: 'mitmRemoveOldCertificateTip',
      desc: '',
      args: [name],
    );
  }

  /// `The old certificate, {name}, could not be removed. Remove it from the trusted roots yourself.`
  String mitmOldCertificateLeftTip(Object name) {
    return Intl.message(
      'The old certificate, $name, could not be removed. Remove it from the trusted roots yourself.',
      name: 'mitmOldCertificateLeftTip',
      desc: '',
      args: [name],
    );
  }

  /// `The old certificate, {name}, is still among the system's trusted CAs. Allow 天机云 root access in your root manager and regenerate, or remove the TianjiCloud MITM CA module there and restart.`
  String mitmOldSystemCertificateLeftTip(Object name) {
    return Intl.message(
      'The old certificate, $name, is still among the system\'s trusted CAs. Allow 天机云 root access in your root manager and regenerate, or remove the TianjiCloud MITM CA module there and restart.',
      name: 'mitmOldSystemCertificateLeftTip',
      desc: '',
      args: [name],
    );
  }

  /// `Decrypt this host`
  String get mitmDecryptHost {
    return Intl.message(
      'Decrypt this host',
      name: 'mitmDecryptHost',
      desc: '',
      args: [],
    );
  }

  /// `Add {host} to the hostname list? 天机云 can then read what is sent to it, cookies and passwords included.`
  String mitmDecryptHostTip(Object host) {
    return Intl.message(
      'Add $host to the hostname list? 天机云 can then read what is sent to it, cookies and passwords included.',
      name: 'mitmDecryptHostTip',
      desc: '',
      args: [host],
    );
  }

  /// `The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.`
  String get mitmClientRefusedCertificate {
    return Intl.message(
      'The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.',
      name: 'mitmClientRefusedCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Exclude from decryption`
  String get mitmExcludeHost {
    return Intl.message(
      'Exclude from decryption',
      name: 'mitmExcludeHost',
      desc: '',
      args: [],
    );
  }

  /// `Add -{host} to the top of the hostname list? The host is then never decrypted.`
  String mitmExcludeHostTip(Object host) {
    return Intl.message(
      'Add -$host to the top of the hostname list? The host is then never decrypted.',
      name: 'mitmExcludeHostTip',
      desc: '',
      args: [host],
    );
  }

  /// `URL rewrite`
  String get urlRewrite {
    return Intl.message('URL rewrite', name: 'urlRewrite', desc: '', args: []);
  }

  /// `Header rewrite`
  String get headerRewrite {
    return Intl.message(
      'Header rewrite',
      name: 'headerRewrite',
      desc: '',
      args: [],
    );
  }

  /// `Body rewrite`
  String get bodyRewrite {
    return Intl.message(
      'Body rewrite',
      name: 'bodyRewrite',
      desc: '',
      args: [],
    );
  }

  /// `Map local`
  String get mapLocal {
    return Intl.message('Map local', name: 'mapLocal', desc: '', args: []);
  }

  /// `A leading - excludes a host, and the first match decides.`
  String get mitmHostnameDesc {
    return Intl.message(
      'A leading - excludes a host, and the first match decides.',
      name: 'mitmHostnameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Modules`
  String get mitmModules {
    return Intl.message('Modules', name: 'mitmModules', desc: '', args: []);
  }

  /// `Module`
  String get mitmModule {
    return Intl.message('Module', name: 'mitmModule', desc: '', args: []);
  }

  /// `This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override`
  String get mitmModuleInvalid {
    return Intl.message(
      'This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override',
      name: 'mitmModuleInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Arguments`
  String get arguments {
    return Intl.message('Arguments', name: 'arguments', desc: '', args: []);
  }

  /// `Routing rules`
  String get mitmRoutingRules {
    return Intl.message(
      'Routing rules',
      name: 'mitmRoutingRules',
      desc: '',
      args: [],
    );
  }

  /// `Ignored lines`
  String get mitmIgnoredLines {
    return Intl.message(
      'Ignored lines',
      name: 'mitmIgnoredLines',
      desc: '',
      args: [],
    );
  }

  /// `Routing rules go in front of the profile’s own.`
  String get mitmModuleRulesDesc {
    return Intl.message(
      'Routing rules go in front of the profile’s own.',
      name: 'mitmModuleRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Written for {system}; some lines may not match apps on this device.`
  String mitmModuleSystemTip(Object system) {
    return Intl.message(
      'Written for $system; some lines may not match apps on this device.',
      name: 'mitmModuleSystemTip',
      desc: '',
      args: [system],
    );
  }

  /// `The [{section}] section is not supported`
  String mitmSkipSection(Object section) {
    return Intl.message(
      'The [$section] section is not supported',
      name: 'mitmSkipSection',
      desc: '',
      args: [section],
    );
  }

  /// `This setting is not supported`
  String get mitmSkipSetting {
    return Intl.message(
      'This setting is not supported',
      name: 'mitmSkipSetting',
      desc: '',
      args: [],
    );
  }

  /// `This script type is not supported`
  String get mitmSkipScriptType {
    return Intl.message(
      'This script type is not supported',
      name: 'mitmSkipScriptType',
      desc: '',
      args: [],
    );
  }

  /// `This rule type is not supported`
  String get mitmSkipRule {
    return Intl.message(
      'This rule type is not supported',
      name: 'mitmSkipRule',
      desc: '',
      args: [],
    );
  }

  /// `Only the DIRECT and REJECT policies are supported`
  String get mitmSkipPolicy {
    return Intl.message(
      'Only the DIRECT and REJECT policies are supported',
      name: 'mitmSkipPolicy',
      desc: '',
      args: [],
    );
  }

  /// `jq rewrites are not supported`
  String get mitmSkipJq {
    return Intl.message(
      'jq rewrites are not supported',
      name: 'mitmSkipJq',
      desc: '',
      args: [],
    );
  }

  /// `JSON body rewrites are not supported`
  String get mitmSkipJsonBody {
    return Intl.message(
      'JSON body rewrites are not supported',
      name: 'mitmSkipJsonBody',
      desc: '',
      args: [],
    );
  }

  /// `Rewriting all headers as one text is not supported`
  String get mitmSkipRawHeader {
    return Intl.message(
      'Rewriting all headers as one text is not supported',
      name: 'mitmSkipRawHeader',
      desc: '',
      args: [],
    );
  }

  /// `Conditional rewrites are not supported`
  String get mitmSkipConditional {
    return Intl.message(
      'Conditional rewrites are not supported',
      name: 'mitmSkipConditional',
      desc: '',
      args: [],
    );
  }

  /// `The file this line names is not attached; use a URL or attach it`
  String get mitmSkipRelativeData {
    return Intl.message(
      'The file this line names is not attached; use a URL or attach it',
      name: 'mitmSkipRelativeData',
      desc: '',
      args: [],
    );
  }

  /// `Its file has not been downloaded`
  String get mitmSkipNotDownloaded {
    return Intl.message(
      'Its file has not been downloaded',
      name: 'mitmSkipNotDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `This line cannot be read`
  String get mitmSkipUnreadable {
    return Intl.message(
      'This line cannot be read',
      name: 'mitmSkipUnreadable',
      desc: '',
      args: [],
    );
  }

  /// `Add a local file`
  String get mitmAddLocalFile {
    return Intl.message(
      'Add a local file',
      name: 'mitmAddLocalFile',
      desc: '',
      args: [],
    );
  }

  /// `New module`
  String get mitmNewModule {
    return Intl.message(
      'New module',
      name: 'mitmNewModule',
      desc: '',
      args: [],
    );
  }

  /// `Attachments`
  String get mitmAttachments {
    return Intl.message(
      'Attachments',
      name: 'mitmAttachments',
      desc: '',
      args: [],
    );
  }

  /// `Lines refer to attachments by file name, as in script-path=a.js.`
  String get mitmAttachmentsDesc {
    return Intl.message(
      'Lines refer to attachments by file name, as in script-path=a.js.',
      name: 'mitmAttachmentsDesc',
      desc: '',
      args: [],
    );
  }

  /// `The file is larger than {size} MB`
  String mitmFileTooLarge(Object size) {
    return Intl.message(
      'The file is larger than $size MB',
      name: 'mitmFileTooLarge',
      desc: '',
      args: [size],
    );
  }

  /// `Turned off by an argument`
  String get mitmSkipDisabled {
    return Intl.message(
      'Turned off by an argument',
      name: 'mitmSkipDisabled',
      desc: '',
      args: [],
    );
  }

  /// `This event is not supported`
  String get mitmSkipEvent {
    return Intl.message(
      'This event is not supported',
      name: 'mitmSkipEvent',
      desc: '',
      args: [],
    );
  }

  /// `Run now`
  String get mitmRunScript {
    return Intl.message('Run now', name: 'mitmRunScript', desc: '', args: []);
  }

  /// `The script finished without output`
  String get mitmScriptNoOutput {
    return Intl.message(
      'The script finished without output',
      name: 'mitmScriptNoOutput',
      desc: '',
      args: [],
    );
  }

  /// `Run this module's scripts?`
  String get mitmScriptRiskTitle {
    return Intl.message(
      'Run this module\'s scripts?',
      name: 'mitmScriptRiskTitle',
      desc: '',
      args: [],
    );
  }

  /// `Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from.`
  String get mitmScriptRisk {
    return Intl.message(
      'Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from.',
      name: 'mitmScriptRisk',
      desc: '',
      args: [],
    );
  }

  /// `{name} changed its scripts and was turned off`
  String mitmModuleScriptsChanged(Object name) {
    return Intl.message(
      '$name changed its scripts and was turned off',
      name: 'mitmModuleScriptsChanged',
      desc: '',
      args: [name],
    );
  }

  /// `Skip server certificate verification`
  String get skipServerCertVerify {
    return Intl.message(
      'Skip server certificate verification',
      name: 'skipServerCertVerify',
      desc: '',
      args: [],
    );
  }

  /// `Block QUIC`
  String get blockQuic {
    return Intl.message('Block QUIC', name: 'blockQuic', desc: '', args: []);
  }

  /// `HTTP/2`
  String get http2 {
    return Intl.message('HTTP/2', name: 'http2', desc: '', args: []);
  }

  /// `Decrypt without local trust`
  String get decryptUntrusted {
    return Intl.message(
      'Decrypt without local trust',
      name: 'decryptUntrusted',
      desc: '',
      args: [],
    );
  }

  /// `{invalid} of {total} invalid`
  String invalidOfCount(Object invalid, Object total) {
    return Intl.message(
      '$invalid of $total invalid',
      name: 'invalidOfCount',
      desc: '',
      args: [invalid, total],
    );
  }

  /// `One item per line`
  String get batchLineInputTip {
    return Intl.message(
      'One item per line',
      name: 'batchLineInputTip',
      desc: '',
      args: [],
    );
  }

  /// `Downloading update`
  String get downloadingUpdate {
    return Intl.message(
      'Downloading update',
      name: 'downloadingUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Update failed`
  String get updateFailed {
    return Intl.message(
      'Update failed',
      name: 'updateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Update download test`
  String get updateDownloadTest {
    return Intl.message(
      'Update download test',
      name: 'updateDownloadTest',
      desc: '',
      args: [],
    );
  }

  /// `Downloading the update. Follow its progress on the dashboard.`
  String get updateDownloadStarted {
    return Intl.message(
      'Downloading the update. Follow its progress on the dashboard.',
      name: 'updateDownloadStarted',
      desc: '',
      args: [],
    );
  }

  /// `Update ready`
  String get updateReady {
    return Intl.message(
      'Update ready',
      name: 'updateReady',
      desc: '',
      args: [],
    );
  }

  /// `The update has downloaded. Tap to install it. The connection will briefly drop during installation.`
  String get updateReadyTip {
    return Intl.message(
      'The update has downloaded. Tap to install it. The connection will briefly drop during installation.',
      name: 'updateReadyTip',
      desc: '',
      args: [],
    );
  }

  /// `Stop downloading the update?`
  String get stopUpdateDownloadTip {
    return Intl.message(
      'Stop downloading the update?',
      name: 'stopUpdateDownloadTip',
      desc: '',
      args: [],
    );
  }

  /// `The update could not be installed. You can download it from the release page instead.`
  String get updateInstallFailed {
    return Intl.message(
      'The update could not be installed. You can download it from the release page instead.',
      name: 'updateInstallFailed',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded update could not be verified.`
  String get updateNotVerified {
    return Intl.message(
      'The downloaded update could not be verified.',
      name: 'updateNotVerified',
      desc: '',
      args: [],
    );
  }

  /// `天机云 closes to install the update and opens again when it is done.`
  String get updateRestartTip {
    return Intl.message(
      '天机云 closes to install the update and opens again when it is done.',
      name: 'updateRestartTip',
      desc: '',
      args: [],
    );
  }

  /// `The update could not be downloaded.`
  String get updateDownloadFailed {
    return Intl.message(
      'The update could not be downloaded.',
      name: 'updateDownloadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Resolves the hostnames of the other DNS servers. Use IP addresses only.`
  String get defaultNameserverDesc {
    return Intl.message(
      'Resolves the hostnames of the other DNS servers. Use IP addresses only.',
      name: 'defaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.`
  String get nameserverDesc {
    return Intl.message(
      'The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.',
      name: 'nameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Used instead of Nameserver when the fallback filter treats its answer as polluted.`
  String get fallbackDesc {
    return Intl.message(
      'Used instead of Nameserver when the fallback filter treats its answer as polluted.',
      name: 'fallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resolves proxy server hostnames only.`
  String get proxyServerNameserverDesc {
    return Intl.message(
      'Resolves proxy server hostnames only.',
      name: 'proxyServerNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.`
  String get proxyServerNameserverPolicyDesc {
    return Intl.message(
      'Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.',
      name: 'proxyServerNameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resolves domains for connections that go direct.`
  String get directNameserverDesc {
    return Intl.message(
      'Resolves domains for connections that go direct.',
      name: 'directNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Matching domains use the DNS server given here instead of Nameserver and Fallback.`
  String get nameserverPolicyDesc {
    return Intl.message(
      'Matching domains use the DNS server given here instead of Nameserver and Fallback.',
      name: 'nameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.`
  String get fakeipFilterDesc {
    return Intl.message(
      'These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.',
      name: 'fakeipFilterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domains in these GeoSite categories are resolved by Fallback directly.`
  String get fallbackFilterGeositeDesc {
    return Intl.message(
      'Domains in these GeoSite categories are resolved by Fallback directly.',
      name: 'fallbackFilterGeositeDesc',
      desc: '',
      args: [],
    );
  }

  /// `When Nameserver returns an IP in these ranges, the Fallback answer is used.`
  String get fallbackFilterIpcidrDesc {
    return Intl.message(
      'When Nameserver returns an IP in these ranges, the Fallback answer is used.',
      name: 'fallbackFilterIpcidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `These domains are resolved by Fallback directly.`
  String get fallbackFilterDomainDesc {
    return Intl.message(
      'These domains are resolved by Fallback directly.',
      name: 'fallbackFilterDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Bind this device to get started`
  String get onboardingTitle {
    return Intl.message(
      'Bind this device to get started',
      name: 'onboardingTitle',
      desc: '',
      args: [],
    );
  }

  /// `In the user panel, open “我的设备” (My devices) and choose “添加设备” (Add device) to get a QR code and binding code.`
  String get onboardingDescription {
    return Intl.message(
      'In the user panel, open “我的设备” (My devices) and choose “添加设备” (Add device) to get a QR code and binding code.',
      name: 'onboardingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Paste subscription link from clipboard`
  String get onboardingPasteFromClipboard {
    return Intl.message(
      'Paste subscription link from clipboard',
      name: 'onboardingPasteFromClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Scan the QR code on your panel`
  String get onboardingScanQr {
    return Intl.message(
      'Scan the QR code on your panel',
      name: 'onboardingScanQr',
      desc: '',
      args: [],
    );
  }

  /// `The clipboard is read only when you tap the button. Your subscription link stays on this device.`
  String get onboardingPrivacyNote {
    return Intl.message(
      'The clipboard is read only when you tap the button. Your subscription link stays on this device.',
      name: 'onboardingPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `No binding code yet? Open the user panel`
  String get onboardingNoSubscription {
    return Intl.message(
      'No binding code yet? Open the user panel',
      name: 'onboardingNoSubscription',
      desc: '',
      args: [],
    );
  }

  /// `There is nothing in the clipboard`
  String get onboardingClipboardEmpty {
    return Intl.message(
      'There is nothing in the clipboard',
      name: 'onboardingClipboardEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Get your routes`
  String get onboardingConfirmTitle {
    return Intl.message(
      'Get your routes',
      name: 'onboardingConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Check the full subscription link above before importing.`
  String get onboardingConfirmNote {
    return Intl.message(
      'Check the full subscription link above before importing.',
      name: 'onboardingConfirmNote',
      desc: '',
      args: [],
    );
  }

  /// `Fetching subscription…`
  String get onboardingImporting {
    return Intl.message(
      'Fetching subscription…',
      name: 'onboardingImporting',
      desc: '',
      args: [],
    );
  }

  /// `Reading the node list and plan details`
  String get onboardingImportingDescription {
    return Intl.message(
      'Reading the node list and plan details',
      name: 'onboardingImportingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Imported · {count} nodes`
  String onboardingImported(Object count) {
    return Intl.message(
      'Imported · $count nodes',
      name: 'onboardingImported',
      desc: '',
      args: [count],
    );
  }

  /// `Remaining traffic`
  String get onboardingRemainingTraffic {
    return Intl.message(
      'Remaining traffic',
      name: 'onboardingRemainingTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Expires`
  String get onboardingExpireDate {
    return Intl.message(
      'Expires',
      name: 'onboardingExpireDate',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get onboardingConnect {
    return Intl.message(
      'Connect',
      name: 'onboardingConnect',
      desc: '',
      args: [],
    );
  }

  /// `Not now`
  String get onboardingNotNow {
    return Intl.message(
      'Not now',
      name: 'onboardingNotNow',
      desc: '',
      args: [],
    );
  }

  /// `One system permission needed`
  String get onboardingVpnTitle {
    return Intl.message(
      'One system permission needed',
      name: 'onboardingVpnTitle',
      desc: '',
      args: [],
    );
  }

  /// `The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.`
  String get onboardingVpnDescription {
    return Intl.message(
      'The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.',
      name: 'onboardingVpnDescription',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get onboardingContinue {
    return Intl.message(
      'Continue',
      name: 'onboardingContinue',
      desc: '',
      args: [],
    );
  }

  /// `Connecting…`
  String get onboardingConnecting {
    return Intl.message(
      'Connecting…',
      name: 'onboardingConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Once connected, the app will make one real request to the internet to confirm.`
  String get onboardingConnectingDescription {
    return Intl.message(
      'Once connected, the app will make one real request to the internet to confirm.',
      name: 'onboardingConnectingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get onboardingConnected {
    return Intl.message(
      'Connected',
      name: 'onboardingConnected',
      desc: '',
      args: [],
    );
  }

  /// `Exit`
  String get onboardingExit {
    return Intl.message('Exit', name: 'onboardingExit', desc: '', args: []);
  }

  /// `Internet access · verified`
  String get onboardingInternetVerified {
    return Intl.message(
      'Internet access · verified',
      name: 'onboardingInternetVerified',
      desc: '',
      args: [],
    );
  }

  /// `Connected, but the internet is unreachable`
  String get onboardingConnectedNoInternet {
    return Intl.message(
      'Connected, but the internet is unreachable',
      name: 'onboardingConnectedNoInternet',
      desc: '',
      args: [],
    );
  }

  /// `The current node may be temporarily unavailable. Switching nodes usually fixes this.`
  String get onboardingNodeUnavailable {
    return Intl.message(
      'The current node may be temporarily unavailable. Switching nodes usually fixes this.',
      name: 'onboardingNodeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Switch node`
  String get onboardingSwitchNode {
    return Intl.message(
      'Switch node',
      name: 'onboardingSwitchNode',
      desc: '',
      args: [],
    );
  }

  /// `Checking internet access…`
  String get onboardingCheckingInternet {
    return Intl.message(
      'Checking internet access…',
      name: 'onboardingCheckingInternet',
      desc: '',
      args: [],
    );
  }

  /// `Open user panel`
  String get onboardingOpenPanel {
    return Intl.message(
      'Open user panel',
      name: 'onboardingOpenPanel',
      desc: '',
      args: [],
    );
  }

  /// `View backup address`
  String get onboardingViewStatus {
    return Intl.message(
      'View backup address',
      name: 'onboardingViewStatus',
      desc: '',
      args: [],
    );
  }

  /// `Paste again`
  String get onboardingPasteAgain {
    return Intl.message(
      'Paste again',
      name: 'onboardingPasteAgain',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link expired`
  String get onboardingFailureExpiredTitle {
    return Intl.message(
      'Subscription link expired',
      name: 'onboardingFailureExpiredTitle',
      desc: '',
      args: [],
    );
  }

  /// `The subscription may have been reset in the panel. Copy the subscription address again from your user panel, then paste it here.`
  String get onboardingFailureExpiredDescription {
    return Intl.message(
      'The subscription may have been reset in the panel. Copy the subscription address again from your user panel, then paste it here.',
      name: 'onboardingFailureExpiredDescription',
      desc: '',
      args: [],
    );
  }

  /// `Can’t reach the subscription address`
  String get onboardingFailureUnreachableTitle {
    return Intl.message(
      'Can’t reach the subscription address',
      name: 'onboardingFailureUnreachableTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your current network may be blocking this domain. The status page has backup addresses, or try again later.`
  String get onboardingFailureUnreachableDescription {
    return Intl.message(
      'Your current network may be blocking this domain. The status page has backup addresses, or try again later.',
      name: 'onboardingFailureUnreachableDescription',
      desc: '',
      args: [],
    );
  }

  /// `No usable nodes in this subscription`
  String get onboardingFailureEmptyTitle {
    return Intl.message(
      'No usable nodes in this subscription',
      name: 'onboardingFailureEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `The plan may have expired, or this month’s traffic is used up. Renew or reset your traffic, then tap “Retry”.`
  String get onboardingFailureEmptyDescription {
    return Intl.message(
      'The plan may have expired, or this month’s traffic is used up. Renew or reset your traffic, then tap “Retry”.',
      name: 'onboardingFailureEmptyDescription',
      desc: '',
      args: [],
    );
  }

  /// `This is not a subscription link`
  String get onboardingFailureNotSubscriptionTitle {
    return Intl.message(
      'This is not a subscription link',
      name: 'onboardingFailureNotSubscriptionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tap “Copy subscription address” in your user panel, then paste it here.`
  String get onboardingFailureNotSubscriptionDescription {
    return Intl.message(
      'Tap “Copy subscription address” in your user panel, then paste it here.',
      name: 'onboardingFailureNotSubscriptionDescription',
      desc: '',
      args: [],
    );
  }

  /// `Import failed`
  String get onboardingFailureUnknownTitle {
    return Intl.message(
      'Import failed',
      name: 'onboardingFailureUnknownTitle',
      desc: '',
      args: [],
    );
  }

  /// `Check your network and try again.`
  String get onboardingFailureUnknownDescription {
    return Intl.message(
      'Check your network and try again.',
      name: 'onboardingFailureUnknownDescription',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t connect. Try again later.`
  String get onboardingConnectFailed {
    return Intl.message(
      'Couldn’t connect. Try again later.',
      name: 'onboardingConnectFailed',
      desc: '',
      args: [],
    );
  }

  /// `Traffic statistics`
  String get trafficStats {
    return Intl.message(
      'Traffic statistics',
      name: 'trafficStats',
      desc: '',
      args: [],
    );
  }

  /// `This device's mainland direct, VPN and saved proxy traffic this month.`
  String get trafficStatsDesc {
    return Intl.message(
      'This device\'s mainland direct, VPN and saved proxy traffic this month.',
      name: 'trafficStatsDesc',
      desc: '',
      args: [],
    );
  }

  /// `This device only, this month. Counts traffic captured by the app.`
  String get trafficStatsScope {
    return Intl.message(
      'This device only, this month. Counts traffic captured by the app.',
      name: 'trafficStatsScope',
      desc: '',
      args: [],
    );
  }

  /// `Mainland direct`
  String get mainlandDirect {
    return Intl.message(
      'Mainland direct',
      name: 'mainlandDirect',
      desc: '',
      args: [],
    );
  }

  /// `VPN`
  String get vpnTraffic {
    return Intl.message('VPN', name: 'vpnTraffic', desc: '', args: []);
  }

  /// `Saved this month`
  String get trafficSavedThisMonth {
    return Intl.message(
      'Saved this month',
      name: 'trafficSavedThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Residential exit`
  String get residentialTitle {
    return Intl.message(
      'Residential exit',
      name: 'residentialTitle',
      desc: '',
      args: [],
    );
  }

  /// `AI and proxies follow the selected residential exit`
  String get residentialFollowSelected {
    return Intl.message(
      'AI and proxies follow the selected residential exit',
      name: 'residentialFollowSelected',
      desc: '',
      args: [],
    );
  }

  /// `Choose residential exit`
  String get residentialExitSheetTitle {
    return Intl.message(
      'Choose residential exit',
      name: 'residentialExitSheetTitle',
      desc: '',
      args: [],
    );
  }

  /// `AI and groups that require a proxy follow the selected route.`
  String get residentialExitSheetSubtitle {
    return Intl.message(
      'AI and groups that require a proxy follow the selected route.',
      name: 'residentialExitSheetSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Use {name}`
  String residentialUseExit(String name) {
    return Intl.message(
      'Use $name',
      name: 'residentialUseExit',
      desc: '',
      args: [name],
    );
  }

  /// `Selected`
  String get residentialSelected {
    return Intl.message(
      'Selected',
      name: 'residentialSelected',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get residentialUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'residentialUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Applying…`
  String get residentialApplying {
    return Intl.message(
      'Applying…',
      name: 'residentialApplying',
      desc: '',
      args: [],
    );
  }

  /// `Switching lines. Please wait.`
  String get residentialPending {
    return Intl.message(
      'Switching lines. Please wait.',
      name: 'residentialPending',
      desc: '',
      args: [],
    );
  }

  /// `Choose exit`
  String get residentialChoose {
    return Intl.message(
      'Choose exit',
      name: 'residentialChoose',
      desc: '',
      args: [],
    );
  }

  /// `Change exit`
  String get residentialChange {
    return Intl.message(
      'Change exit',
      name: 'residentialChange',
      desc: '',
      args: [],
    );
  }

  /// `Use subscription policy`
  String get residentialUseSubscription {
    return Intl.message(
      'Use subscription policy',
      name: 'residentialUseSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Scene`
  String get scene {
    return Intl.message('Scene', name: 'scene', desc: '', args: []);
  }

  /// `Daily`
  String get sceneDaily {
    return Intl.message('Daily', name: 'sceneDaily', desc: '', args: []);
  }

  /// `AI`
  String get sceneAi {
    return Intl.message('AI', name: 'sceneAi', desc: '', args: []);
  }

  /// `Streaming`
  String get sceneWatch {
    return Intl.message('Streaming', name: 'sceneWatch', desc: '', args: []);
  }

  /// `Scenes unavailable`
  String get sceneUnavailable {
    return Intl.message(
      'Scenes unavailable',
      name: 'sceneUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `This subscription has no scene groups yet. Ask support to enable scenes, or route from the Proxies page.`
  String get sceneUnavailableDesc {
    return Intl.message(
      'This subscription has no scene groups yet. Ask support to enable scenes, or route from the Proxies page.',
      name: 'sceneUnavailableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Quick lines`
  String get quickLines {
    return Intl.message('Quick lines', name: 'quickLines', desc: '', args: []);
  }

  /// `Subscription policy`
  String get residentialSubscriptionPolicy {
    return Intl.message(
      'Subscription policy',
      name: 'residentialSubscriptionPolicy',
      desc: '',
      args: [],
    );
  }

  /// `No residential exit is selected. Proxied traffic follows this subscription’s own policy.`
  String get residentialUsingSubscription {
    return Intl.message(
      'No residential exit is selected. Proxied traffic follows this subscription’s own policy.',
      name: 'residentialUsingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Once connected, traffic that needs a proxy follows this line.`
  String get residentialActiveDesc {
    return Intl.message(
      'Once connected, traffic that needs a proxy follows this line.',
      name: 'residentialActiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `This line could not be applied. Retry or choose another line.`
  String get residentialApplyFailed {
    return Intl.message(
      'This line could not be applied. Retry or choose another line.',
      name: 'residentialApplyFailed',
      desc: '',
      args: [],
    );
  }

  /// `The new exit is active, but existing connections could not be closed. They may keep the previous exit until they reconnect.`
  String get residentialResetFailed {
    return Intl.message(
      'The new exit is active, but existing connections could not be closed. They may keep the previous exit until they reconnect.',
      name: 'residentialResetFailed',
      desc: '',
      args: [],
    );
  }

  /// `The selected residential exit is no longer in this subscription.`
  String get residentialMissing {
    return Intl.message(
      'The selected residential exit is no longer in this subscription.',
      name: 'residentialMissing',
      desc: '',
      args: [],
    );
  }

  /// `Proxy traffic is blocked until you choose another exit. Mainland direct traffic is unchanged.`
  String get residentialMissingDesc {
    return Intl.message(
      'Proxy traffic is blocked until you choose another exit. Mainland direct traffic is unchanged.',
      name: 'residentialMissingDesc',
      desc: '',
      args: [],
    );
  }

  /// `No residential lines available`
  String get residentialNoPlan {
    return Intl.message(
      'No residential lines available',
      name: 'residentialNoPlan',
      desc: '',
      args: [],
    );
  }

  /// `This subscription has no usable residential exit right now. Keep using the subscription policy, or check the subscription panel.`
  String get residentialNoPlanDesc {
    return Intl.message(
      'This subscription has no usable residential exit right now. Keep using the subscription policy, or check the subscription panel.',
      name: 'residentialNoPlanDesc',
      desc: '',
      args: [],
    );
  }

  /// `Manage subscription`
  String get residentialManageSubscription {
    return Intl.message(
      'Manage subscription',
      name: 'residentialManageSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Renew`
  String get renew {
    return Intl.message('Renew', name: 'renew', desc: '', args: []);
  }

  /// `Default proxy traffic uses the selected residential exit; mainland and direct traffic follow the subscription. Bulk bypass status is shown below when active. Some destinations may use a service-side alternative exit.`
  String get residentialExplanation {
    return Intl.message(
      'Default proxy traffic uses the selected residential exit; mainland and direct traffic follow the subscription. Bulk bypass status is shown below when active. Some destinations may use a service-side alternative exit.',
      name: 'residentialExplanation',
      desc: '',
      args: [],
    );
  }

  /// `The IP card shows the exit for its current check destination, not one universal exit.`
  String get residentialRouteNote {
    return Intl.message(
      'The IP card shows the exit for its current check destination, not one universal exit.',
      name: 'residentialRouteNote',
      desc: '',
      args: [],
    );
  }

  /// `Choose the residential exit from the dashboard. Other groups cannot change it while residential routing is active.`
  String get residentialExitLocked {
    return Intl.message(
      'Choose the residential exit from the dashboard. Other groups cannot change it while residential routing is active.',
      name: 'residentialExitLocked',
      desc: '',
      args: [],
    );
  }

  /// `Loading residential lines…`
  String get residentialLoadingCatalog {
    return Intl.message(
      'Loading residential lines…',
      name: 'residentialLoadingCatalog',
      desc: '',
      args: [],
    );
  }

  /// `Reading the available lines in your subscription.`
  String get residentialLoadingCatalogDesc {
    return Intl.message(
      'Reading the available lines in your subscription.',
      name: 'residentialLoadingCatalogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Default line`
  String get businessLineTitle {
    return Intl.message(
      'Default line',
      name: 'businessLineTitle',
      desc: '',
      args: [],
    );
  }

  /// `Loading available lines…`
  String get businessLinesLoading {
    return Intl.message(
      'Loading available lines…',
      name: 'businessLinesLoading',
      desc: '',
      args: [],
    );
  }

  /// `No lines loaded yet. Check your subscription.`
  String get businessLinesEmpty {
    return Intl.message(
      'No lines loaded yet. Check your subscription.',
      name: 'businessLinesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Smart routing`
  String get businessSmartRouting {
    return Intl.message(
      'Smart routing',
      name: 'businessSmartRouting',
      desc: '',
      args: [],
    );
  }

  /// `Only the default line changes; other routing stays the same.`
  String get businessRoutingDesc {
    return Intl.message(
      'Only the default line changes; other routing stays the same.',
      name: 'businessRoutingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Change line`
  String get businessChooseLine {
    return Intl.message(
      'Change line',
      name: 'businessChooseLine',
      desc: '',
      args: [],
    );
  }

  /// `Current node`
  String get businessCurrentNode {
    return Intl.message(
      'Current node',
      name: 'businessCurrentNode',
      desc: '',
      args: [],
    );
  }

  /// `Checking exit…`
  String get checkingExit {
    return Intl.message(
      'Checking exit…',
      name: 'checkingExit',
      desc: '',
      args: [],
    );
  }

  /// `Smart routing is not active. This default line is not currently in effect.`
  String get businessRuleModeRequired {
    return Intl.message(
      'Smart routing is not active. This default line is not currently in effect.',
      name: 'businessRuleModeRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enable smart routing`
  String get businessEnableRules {
    return Intl.message(
      'Enable smart routing',
      name: 'businessEnableRules',
      desc: '',
      args: [],
    );
  }

  /// `Could not finish switching lines. Retry.`
  String get businessLineFailed {
    return Intl.message(
      'Could not finish switching lines. Retry.',
      name: 'businessLineFailed',
      desc: '',
      args: [],
    );
  }

  /// `The subscription or mode changed. Reopen line selection.`
  String get businessSelectionStale {
    return Intl.message(
      'The subscription or mode changed. Reopen line selection.',
      name: 'businessSelectionStale',
      desc: '',
      args: [],
    );
  }

  /// `Confirming the exit…`
  String get selectionConfirming {
    return Intl.message(
      'Confirming the exit…',
      name: 'selectionConfirming',
      desc: '',
      args: [],
    );
  }

  /// `Traffic is not captured yet. Enable system proxy or the virtual adapter below to use your selected node.`
  String get selectionNotCaptured {
    return Intl.message(
      'Traffic is not captured yet. Enable system proxy or the virtual adapter below to use your selected node.',
      name: 'selectionNotCaptured',
      desc: '',
      args: [],
    );
  }

  /// `Your residential line controls proxy traffic. Change it in the residential card or return to subscription routing.`
  String get selectionResidentialLocked {
    return Intl.message(
      'Your residential line controls proxy traffic. Change it in the residential card or return to subscription routing.',
      name: 'selectionResidentialLocked',
      desc: '',
      args: [],
    );
  }

  /// `This automatic group chose a different node. Select a node manually to keep a fixed choice.`
  String get selectionGroupOverridden {
    return Intl.message(
      'This automatic group chose a different node. Select a node manually to keep a fixed choice.',
      name: 'selectionGroupOverridden',
      desc: '',
      args: [],
    );
  }

  /// `The exit differs from your selection. Checking the reason…`
  String get selectionUnknownPending {
    return Intl.message(
      'The exit differs from your selection. Checking the reason…',
      name: 'selectionUnknownPending',
      desc: '',
      args: [],
    );
  }

  /// `The exit differs from your selection. The reason could not be confirmed. Try checking again.`
  String get selectionUnknown {
    return Intl.message(
      'The exit differs from your selection. The reason could not be confirmed. Try checking again.',
      name: 'selectionUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get selectionRecheck {
    return Intl.message(
      'Check again',
      name: 'selectionRecheck',
      desc: '',
      args: [],
    );
  }

  /// `Video and large downloads use ordinary routes, saving residential traffic.`
  String get residentialBulkBypass {
    return Intl.message(
      'Video and large downloads use ordinary routes, saving residential traffic.',
      name: 'residentialBulkBypass',
      desc: '',
      args: [],
    );
  }

  /// `Bulk bypass not confirmed; video and downloads may use residential traffic.`
  String get residentialBulkUnconfirmed {
    return Intl.message(
      'Bulk bypass not confirmed; video and downloads may use residential traffic.',
      name: 'residentialBulkUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Background`
  String get appBackground {
    return Intl.message(
      'Background',
      name: 'appBackground',
      desc: '',
      args: [],
    );
  }

  /// `Solid color`
  String get backgroundSolid {
    return Intl.message(
      'Solid color',
      name: 'backgroundSolid',
      desc: '',
      args: [],
    );
  }

  /// `Orbit`
  String get backgroundOrbit {
    return Intl.message('Orbit', name: 'backgroundOrbit', desc: '', args: []);
  }

  /// `Mountains`
  String get backgroundMountains {
    return Intl.message(
      'Mountains',
      name: 'backgroundMountains',
      desc: '',
      args: [],
    );
  }

  /// `Planet`
  String get backgroundPlanet {
    return Intl.message('Planet', name: 'backgroundPlanet', desc: '', args: []);
  }

  /// `Aurora`
  String get backgroundAurora {
    return Intl.message('Aurora', name: 'backgroundAurora', desc: '', args: []);
  }

  /// `Nebula`
  String get backgroundNebula {
    return Intl.message('Nebula', name: 'backgroundNebula', desc: '', args: []);
  }

  /// `Globe`
  String get backgroundGlobe {
    return Intl.message('Globe', name: 'backgroundGlobe', desc: '', args: []);
  }

  /// `Direct (region unconfirmed)`
  String get trafficOtherDirect {
    return Intl.message(
      'Direct (region unconfirmed)',
      name: 'trafficOtherDirect',
      desc: '',
      args: [],
    );
  }

  /// `Traffic left`
  String get mobileRemainingTraffic {
    return Intl.message(
      'Traffic left',
      name: 'mobileRemainingTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Plan validity`
  String get mobilePlanValidity {
    return Intl.message(
      'Plan validity',
      name: 'mobilePlanValidity',
      desc: '',
      args: [],
    );
  }

  /// `Rate`
  String get lineRate {
    return Intl.message('Rate', name: 'lineRate', desc: '', args: []);
  }

  /// `days`
  String get daysUnit {
    return Intl.message('days', name: 'daysUnit', desc: '', args: []);
  }

  /// `Details`
  String get subscriptionDetails {
    return Intl.message(
      'Details',
      name: 'subscriptionDetails',
      desc: '',
      args: [],
    );
  }

  /// `Mainland direct this month`
  String get trafficMainlandThisMonth {
    return Intl.message(
      'Mainland direct this month',
      name: 'trafficMainlandThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Lines`
  String get businessLines {
    return Intl.message('Lines', name: 'businessLines', desc: '', args: []);
  }

  /// `Test speed`
  String get businessDelayTestShort {
    return Intl.message(
      'Test speed',
      name: 'businessDelayTestShort',
      desc: '',
      args: [],
    );
  }

  /// `Subscriptions`
  String get businessSubscriptions {
    return Intl.message(
      'Subscriptions',
      name: 'businessSubscriptions',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get businessHome {
    return Intl.message('Home', name: 'businessHome', desc: '', args: []);
  }

  /// `DNS exit`
  String get dnsExit {
    return Intl.message('DNS exit', name: 'dnsExit', desc: '', args: []);
  }

  /// `No result available`
  String get dnsExitUnavailable {
    return Intl.message(
      'No result available',
      name: 'dnsExitUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Copy from your user panel`
  String get profileAddLinkSourceDesc {
    return Intl.message(
      'Copy from your user panel',
      name: 'profileAddLinkSourceDesc',
      desc: '',
      args: [],
    );
  }

  /// `.yaml / .yml`
  String get profileAddFileSourceDesc {
    return Intl.message(
      '.yaml / .yml',
      name: 'profileAddFileSourceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Create local proxies, groups and rules`
  String get profileAddCustomSourceDesc {
    return Intl.message(
      'Create local proxies, groups and rules',
      name: 'profileAddCustomSourceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Imports are validated first. A parsing failure does not replace the active profile.`
  String get profileAddValidationNote {
    return Intl.message(
      'Imports are validated first. A parsing failure does not replace the active profile.',
      name: 'profileAddValidationNote',
      desc: '',
      args: [],
    );
  }

  /// `Add subscription`
  String get businessProfileAddTitle {
    return Intl.message(
      'Add subscription',
      name: 'businessProfileAddTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link`
  String get businessProfileAddLinkTitle {
    return Intl.message(
      'Subscription link',
      name: 'businessProfileAddLinkTitle',
      desc: '',
      args: [],
    );
  }

  /// `Copy from the user panel`
  String get businessProfileAddLinkDescription {
    return Intl.message(
      'Copy from the user panel',
      name: 'businessProfileAddLinkDescription',
      desc: '',
      args: [],
    );
  }

  /// `Local file`
  String get businessProfileAddFileTitle {
    return Intl.message(
      'Local file',
      name: 'businessProfileAddFileTitle',
      desc: '',
      args: [],
    );
  }

  /// `.yaml / .yml`
  String get businessProfileAddFileDescription {
    return Intl.message(
      '.yaml / .yml',
      name: 'businessProfileAddFileDescription',
      desc: '',
      args: [],
    );
  }

  /// `Custom configuration`
  String get businessProfileAddCustomTitle {
    return Intl.message(
      'Custom configuration',
      name: 'businessProfileAddCustomTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add rules to an existing subscription`
  String get businessProfileAddCustomDescription {
    return Intl.message(
      'Add rules to an existing subscription',
      name: 'businessProfileAddCustomDescription',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link`
  String get businessProfileAddUrlLabel {
    return Intl.message(
      'Subscription link',
      name: 'businessProfileAddUrlLabel',
      desc: '',
      args: [],
    );
  }

  /// `Name (optional)`
  String get businessProfileAddNameLabel {
    return Intl.message(
      'Name (optional)',
      name: 'businessProfileAddNameLabel',
      desc: '',
      args: [],
    );
  }

  /// `Paste subscription link`
  String get businessProfileAddUrlHint {
    return Intl.message(
      'Paste subscription link',
      name: 'businessProfileAddUrlHint',
      desc: '',
      args: [],
    );
  }

  /// `Leave blank to use the plan name in the subscription`
  String get businessProfileAddNameHint {
    return Intl.message(
      'Leave blank to use the plan name in the subscription',
      name: 'businessProfileAddNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Auto-update`
  String get businessProfileAddAutoUpdate {
    return Intl.message(
      'Auto-update',
      name: 'businessProfileAddAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `More options`
  String get businessProfileAddMoreOptions {
    return Intl.message(
      'More options',
      name: 'businessProfileAddMoreOptions',
      desc: '',
      args: [],
    );
  }

  /// `Import and verify`
  String get businessProfileAddSubmit {
    return Intl.message(
      'Import and verify',
      name: 'businessProfileAddSubmit',
      desc: '',
      args: [],
    );
  }

  /// `The import is validated first. A parsing failure will not replace the active profile.`
  String get businessProfileAddValidationNote {
    return Intl.message(
      'The import is validated first. A parsing failure will not replace the active profile.',
      name: 'businessProfileAddValidationNote',
      desc: '',
      args: [],
    );
  }

  /// `Tianji Cloud subscription link detected in the clipboard.`
  String get businessProfileAddClipboardRecognized {
    return Intl.message(
      'Tianji Cloud subscription link detected in the clipboard.',
      name: 'businessProfileAddClipboardRecognized',
      desc: '',
      args: [],
    );
  }

  /// `Large traffic bypasses residential automatically; mainland traffic stays direct`
  String get sceneDailyBypass {
    return Intl.message(
      'Large traffic bypasses residential automatically; mainland traffic stays direct',
      name: 'sceneDailyBypass',
      desc: '',
      args: [],
    );
  }

  /// `Mainland traffic stays direct`
  String get sceneDailyNote {
    return Intl.message(
      'Mainland traffic stays direct',
      name: 'sceneDailyNote',
      desc: '',
      args: [],
    );
  }

  /// `AI services use AI mode routes; mainland traffic stays direct`
  String get sceneAiNote {
    return Intl.message(
      'AI services use AI mode routes; mainland traffic stays direct',
      name: 'sceneAiNote',
      desc: '',
      args: [],
    );
  }

  /// `Streaming uses Watch routes; mainland traffic stays direct`
  String get sceneWatchNote {
    return Intl.message(
      'Streaming uses Watch routes; mainland traffic stays direct',
      name: 'sceneWatchNote',
      desc: '',
      args: [],
    );
  }

  /// `Some rules could not be switched`
  String get sceneUnconfirmed {
    return Intl.message(
      'Some rules could not be switched',
      name: 'sceneUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Scenes paused in residential mode`
  String get sceneSuspended {
    return Intl.message(
      'Scenes paused in residential mode',
      name: 'sceneSuspended',
      desc: '',
      args: [],
    );
  }

  /// `One-click diagnostics`
  String get diagnosticsTitle {
    return Intl.message(
      'One-click diagnostics',
      name: 'diagnosticsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Proxy domains are resolved by the line · Mainland domains by the local DNS`
  String get diagnosticsDnsFootnote {
    return Intl.message(
      'Proxy domains are resolved by the line · Mainland domains by the local DNS',
      name: 'diagnosticsDnsFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Failed {failed} · Passed {passed} · Unverified {unverified}`
  String diagnosticsSummary(int failed, int passed, int unverified) {
    return Intl.message(
      'Failed $failed · Passed $passed · Unverified $unverified',
      name: 'diagnosticsSummary',
      desc: '',
      args: [failed, passed, unverified],
    );
  }

  /// `Checking…`
  String get diagnosticsChecking {
    return Intl.message(
      'Checking…',
      name: 'diagnosticsChecking',
      desc: '',
      args: [],
    );
  }

  /// `Diagnosing…`
  String get diagnosticsRunningAction {
    return Intl.message(
      'Diagnosing…',
      name: 'diagnosticsRunningAction',
      desc: '',
      args: [],
    );
  }

  /// `Checking each item. This takes about 10 seconds.`
  String get diagnosticsRunning {
    return Intl.message(
      'Checking each item. This takes about 10 seconds.',
      name: 'diagnosticsRunning',
      desc: '',
      args: [],
    );
  }

  /// `Run again`
  String get diagnosticsRunAgain {
    return Intl.message(
      'Run again',
      name: 'diagnosticsRunAgain',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get diagnosticsStart {
    return Intl.message('Start', name: 'diagnosticsStart', desc: '', args: []);
  }

  /// `Passed`
  String get diagnosticsPassed {
    return Intl.message(
      'Passed',
      name: 'diagnosticsPassed',
      desc: '',
      args: [],
    );
  }

  /// `Not passed`
  String get diagnosticsFailed {
    return Intl.message(
      'Not passed',
      name: 'diagnosticsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not check`
  String get diagnosticsUnverified {
    return Intl.message(
      'Could not check',
      name: 'diagnosticsUnverified',
      desc: '',
      args: [],
    );
  }

  /// `DNS exit, browser WebRTC and NTP checks are not available.`
  String get diagnosticsUnavailableNotice {
    return Intl.message(
      'DNS exit, browser WebRTC and NTP checks are not available.',
      name: 'diagnosticsUnavailableNotice',
      desc: '',
      args: [],
    );
  }

  /// `Default route exit verification`
  String get diagnosticsSelection {
    return Intl.message(
      'Default route exit verification',
      name: 'diagnosticsSelection',
      desc: '',
      args: [],
    );
  }

  /// `Unable to confirm exit for now`
  String get businessExitProbeUnavailable {
    return Intl.message(
      'Unable to confirm exit for now',
      name: 'businessExitProbeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The exit check returned no result. The proxy may still be working. Retry or run diagnostics to see why.`
  String get businessExitProbeDescription {
    return Intl.message(
      'The exit check returned no result. The proxy may still be working. Retry or run diagnostics to see why.',
      name: 'businessExitProbeDescription',
      desc: '',
      args: [],
    );
  }

  /// `Authorize virtual adapter`
  String get businessAuthorizeTun {
    return Intl.message(
      'Authorize virtual adapter',
      name: 'businessAuthorizeTun',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter not authorized`
  String get businessTunUnauthorizedTitle {
    return Intl.message(
      'Virtual adapter not authorized',
      name: 'businessTunUnauthorizedTitle',
      desc: '',
      args: [],
    );
  }

  /// `View diagnostics`
  String get businessViewDiagnostics {
    return Intl.message(
      'View diagnostics',
      name: 'businessViewDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Connected · Exit verified`
  String get businessExitVerified {
    return Intl.message(
      'Connected · Exit verified',
      name: 'businessExitVerified',
      desc: '',
      args: [],
    );
  }

  /// `This device traffic`
  String get businessMonthTraffic {
    return Intl.message(
      'This device traffic',
      name: 'businessMonthTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get businessProxyTraffic {
    return Intl.message(
      'Proxy',
      name: 'businessProxyTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Mainland direct`
  String get businessMainlandDirect {
    return Intl.message(
      'Mainland direct',
      name: 'businessMainlandDirect',
      desc: '',
      args: [],
    );
  }

  /// `Subscription updated {time}`
  String businessSubscriptionUpdatedAt(String time) {
    return Intl.message(
      'Subscription updated $time',
      name: 'businessSubscriptionUpdatedAt',
      desc: '',
      args: [time],
    );
  }

  /// `This device only · Not counted toward subscription quota`
  String get businessTrafficScope {
    return Intl.message(
      'This device only · Not counted toward subscription quota',
      name: 'businessTrafficScope',
      desc: '',
      args: [],
    );
  }

  /// `Residential broadband`
  String get businessResidentialBroadband {
    return Intl.message(
      'Residential broadband',
      name: 'businessResidentialBroadband',
      desc: '',
      args: [],
    );
  }

  /// `AI services`
  String get businessAiServiceLabel {
    return Intl.message(
      'AI services',
      name: 'businessAiServiceLabel',
      desc: '',
      args: [],
    );
  }

  /// `AI availability`
  String get homeAiAvailability {
    return Intl.message(
      'AI availability',
      name: 'homeAiAvailability',
      desc: '',
      args: [],
    );
  }

  /// `Not authorized`
  String get homeTakeoverUnauthorized {
    return Intl.message(
      'Not authorized',
      name: 'homeTakeoverUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `Every app goes through Tianji Cloud`
  String get homeTakeoverTunDesc {
    return Intl.message(
      'Every app goes through Tianji Cloud',
      name: 'homeTakeoverTunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Apps that follow the system proxy, such as browsers, go through Tianji Cloud`
  String get homeTakeoverProxyDesc {
    return Intl.message(
      'Apps that follow the system proxy, such as browsers, go through Tianji Cloud',
      name: 'homeTakeoverProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Change`
  String get homeTakeoverChange {
    return Intl.message(
      'Change',
      name: 'homeTakeoverChange',
      desc: '',
      args: [],
    );
  }

  /// `Launch at login`
  String get trayLaunchAtLogin {
    return Intl.message(
      'Launch at login',
      name: 'trayLaunchAtLogin',
      desc: '',
      args: [],
    );
  }

  /// `Outbound`
  String get businessOutboundLabel {
    return Intl.message(
      'Outbound',
      name: 'businessOutboundLabel',
      desc: '',
      args: [],
    );
  }

  /// `Subscription details`
  String get businessSubscriptionDetails {
    return Intl.message(
      'Subscription details',
      name: 'businessSubscriptionDetails',
      desc: '',
      args: [],
    );
  }

  /// `{percent}% used`
  String businessUsagePercent(int percent) {
    return Intl.message(
      '$percent% used',
      name: 'businessUsagePercent',
      desc: '',
      args: [percent],
    );
  }

  /// `Route all app traffic`
  String get businessTunCaption {
    return Intl.message(
      'Route all app traffic',
      name: 'businessTunCaption',
      desc: '',
      args: [],
    );
  }

  /// `Not connected`
  String get businessNotConnected {
    return Intl.message(
      'Not connected',
      name: 'businessNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get homeConnected {
    return Intl.message('Connected', name: 'homeConnected', desc: '', args: []);
  }

  /// `Edit cards`
  String get homeEditCards {
    return Intl.message(
      'Edit cards',
      name: 'homeEditCards',
      desc: '',
      args: [],
    );
  }

  /// `Edit home cards`
  String get homeEditHomeCards {
    return Intl.message(
      'Edit home cards',
      name: 'homeEditHomeCards',
      desc: '',
      args: [],
    );
  }

  /// `This session`
  String get homeSessionDuration {
    return Intl.message(
      'This session',
      name: 'homeSessionDuration',
      desc: '',
      args: [],
    );
  }

  /// `Tap to disconnect`
  String get homeClickToDisconnect {
    return Intl.message(
      'Tap to disconnect',
      name: 'homeClickToDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Switch line`
  String get homeSwitchLine {
    return Intl.message(
      'Switch line',
      name: 'homeSwitchLine',
      desc: '',
      args: [],
    );
  }

  /// `this month`
  String get homeThisMonth {
    return Intl.message(
      'this month',
      name: 'homeThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `Verified`
  String get homeVerified {
    return Intl.message('Verified', name: 'homeVerified', desc: '', args: []);
  }

  /// `Live traffic`
  String get homeRealtimeTraffic {
    return Intl.message(
      'Live traffic',
      name: 'homeRealtimeTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Last 60 seconds`
  String get homeLast60Seconds {
    return Intl.message(
      'Last 60 seconds',
      name: 'homeLast60Seconds',
      desc: '',
      args: [],
    );
  }

  /// `Exit IP`
  String get homeExitIp {
    return Intl.message('Exit IP', name: 'homeExitIp', desc: '', args: []);
  }

  /// `Temporarily unavailable`
  String get homeExitIpUnavailable {
    return Intl.message(
      'Temporarily unavailable',
      name: 'homeExitIpUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Subscription & traffic`
  String get homeSubscriptionTraffic {
    return Intl.message(
      'Subscription & traffic',
      name: 'homeSubscriptionTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter: every app goes through Tianji Cloud, including games and command-line tools that ignore the system proxy. Without authorization it falls back to the system proxy and returns once authorized.`
  String get homeTunHint {
    return Intl.message(
      'Virtual adapter: every app goes through Tianji Cloud, including games and command-line tools that ignore the system proxy. Without authorization it falls back to the system proxy and returns once authorized.',
      name: 'homeTunHint',
      desc: '',
      args: [],
    );
  }

  /// `Domestic direct, foreign proxied`
  String get homeOutboundRuleHint {
    return Intl.message(
      'Domestic direct, foreign proxied',
      name: 'homeOutboundRuleHint',
      desc: '',
      args: [],
    );
  }

  /// `Proxy everything`
  String get homeOutboundGlobalHint {
    return Intl.message(
      'Proxy everything',
      name: 'homeOutboundGlobalHint',
      desc: '',
      args: [],
    );
  }

  /// `Proxy nothing`
  String get homeOutboundDirectHint {
    return Intl.message(
      'Proxy nothing',
      name: 'homeOutboundDirectHint',
      desc: '',
      args: [],
    );
  }

  /// `Tap to connect`
  String get businessTapToConnect {
    return Intl.message(
      'Tap to connect',
      name: 'businessTapToConnect',
      desc: '',
      args: [],
    );
  }

  /// `Click to connect`
  String get businessClickToConnect {
    return Intl.message(
      'Click to connect',
      name: 'businessClickToConnect',
      desc: '',
      args: [],
    );
  }

  /// `Traffic will exit through “{line}”`
  String businessConnectVia(Object line) {
    return Intl.message(
      'Traffic will exit through “$line”',
      name: 'businessConnectVia',
      desc: '',
      args: [line],
    );
  }

  /// `Starting service…`
  String get businessStartingService {
    return Intl.message(
      'Starting service…',
      name: 'businessStartingService',
      desc: '',
      args: [],
    );
  }

  /// `Allow VPN permission on first connection`
  String get businessVpnPermission {
    return Intl.message(
      'Allow VPN permission on first connection',
      name: 'businessVpnPermission',
      desc: '',
      args: [],
    );
  }

  /// `Used this month`
  String get businessMonthUsed {
    return Intl.message(
      'Used this month',
      name: 'businessMonthUsed',
      desc: '',
      args: [],
    );
  }

  /// `ChatGPT · Claude`
  String get businessAiServices {
    return Intl.message(
      'ChatGPT · Claude',
      name: 'businessAiServices',
      desc: '',
      args: [],
    );
  }

  /// `Selected`
  String get businessSelected {
    return Intl.message(
      'Selected',
      name: 'businessSelected',
      desc: '',
      args: [],
    );
  }

  /// `Current`
  String get businessCurrent {
    return Intl.message('Current', name: 'businessCurrent', desc: '', args: []);
  }

  /// `Residential`
  String get businessResidentialShort {
    return Intl.message(
      'Residential',
      name: 'businessResidentialShort',
      desc: '',
      args: [],
    );
  }

  /// `Checked at {time}`
  String businessCheckedAt(String time) {
    return Intl.message(
      'Checked at $time',
      name: 'businessCheckedAt',
      desc: '',
      args: [time],
    );
  }

  /// `All lines`
  String get businessAllLines {
    return Intl.message(
      'All lines',
      name: 'businessAllLines',
      desc: '',
      args: [],
    );
  }

  /// `Usually keep “Rule”. Global also proxies mainland traffic; Direct disables all proxy lines.`
  String get outboundModeDescription {
    return Intl.message(
      'Usually keep “Rule”. Global also proxies mainland traffic; Direct disables all proxy lines.',
      name: 'outboundModeDescription',
      desc: '',
      args: [],
    );
  }

  /// `Global mode is active`
  String get outboundModeGlobalWarning {
    return Intl.message(
      'Global mode is active',
      name: 'outboundModeGlobalWarning',
      desc: '',
      args: [],
    );
  }

  /// `Direct mode is active`
  String get outboundModeDirectWarning {
    return Intl.message(
      'Direct mode is active',
      name: 'outboundModeDirectWarning',
      desc: '',
      args: [],
    );
  }

  /// `Restore Rule`
  String get outboundModeRestoreRule {
    return Intl.message(
      'Restore Rule',
      name: 'outboundModeRestoreRule',
      desc: '',
      args: [],
    );
  }

  /// `Your chosen line is checked automatically.`
  String get businessLineSelectionHint {
    return Intl.message(
      'Your chosen line is checked automatically.',
      name: 'businessLineSelectionHint',
      desc: '',
      args: [],
    );
  }

  /// `Your chosen line is checked automatically.`
  String get businessLineSelectionHintShort {
    return Intl.message(
      'Your chosen line is checked automatically.',
      name: 'businessLineSelectionHintShort',
      desc: '',
      args: [],
    );
  }

  /// `The home broadband group is locked to “{name}”. Change it in the home broadband lines.`
  String businessResidentialLockedHint(Object name) {
    return Intl.message(
      'The home broadband group is locked to “$name”. Change it in the home broadband lines.',
      name: 'businessResidentialLockedHint',
      desc: '',
      args: [name],
    );
  }

  /// `Locked`
  String get businessLocked {
    return Intl.message('Locked', name: 'businessLocked', desc: '', args: []);
  }

  /// `Locked`
  String get businessGroupLocked {
    return Intl.message(
      'Locked',
      name: 'businessGroupLocked',
      desc: '',
      args: [],
    );
  }

  /// `Exit check passed`
  String get businessExitCheckPassed {
    return Intl.message(
      'Exit check passed',
      name: 'businessExitCheckPassed',
      desc: '',
      args: [],
    );
  }

  /// `Selected “{name}” matches exit {ip}`
  String businessExitVerifiedDetail(Object name, Object ip) {
    return Intl.message(
      'Selected “$name” matches exit $ip',
      name: 'businessExitVerifiedDetail',
      desc: '',
      args: [name, ip],
    );
  }

  /// `Search line name or region`
  String get businessSearchHint {
    return Intl.message(
      'Search line name or region',
      name: 'businessSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Exit verified`
  String get businessExitVerifiedShort {
    return Intl.message(
      'Exit verified',
      name: 'businessExitVerifiedShort',
      desc: '',
      args: [],
    );
  }

  /// `Current: {name} · {status}`
  String businessCurrentLineState(Object name, Object status) {
    return Intl.message(
      'Current: $name · $status',
      name: 'businessCurrentLineState',
      desc: '',
      args: [name, status],
    );
  }

  /// `Sort: Default`
  String get businessSortDefault {
    return Intl.message(
      'Sort: Default',
      name: 'businessSortDefault',
      desc: '',
      args: [],
    );
  }

  /// `Sort: Delay`
  String get businessSortDelay {
    return Intl.message(
      'Sort: Delay',
      name: 'businessSortDelay',
      desc: '',
      args: [],
    );
  }

  /// `Sort by delay`
  String get businessSortByDelay {
    return Intl.message(
      'Sort by delay',
      name: 'businessSortByDelay',
      desc: '',
      args: [],
    );
  }

  /// `Test all`
  String get businessTestAll {
    return Intl.message(
      'Test all',
      name: 'businessTestAll',
      desc: '',
      args: [],
    );
  }

  /// `Groups`
  String get businessGroupHeader {
    return Intl.message(
      'Groups',
      name: 'businessGroupHeader',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get businessDelayTimeout {
    return Intl.message(
      'Timeout',
      name: 'businessDelayTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Verify again`
  String get businessRecheck {
    return Intl.message(
      'Verify again',
      name: 'businessRecheck',
      desc: '',
      args: [],
    );
  }

  /// `Rate {value}×`
  String businessMultiplier(Object value) {
    return Intl.message(
      'Rate $value×',
      name: 'businessMultiplier',
      desc: '',
      args: [value],
    );
  }

  /// `Manual selection`
  String get businessManualSelect {
    return Intl.message(
      'Manual selection',
      name: 'businessManualSelect',
      desc: '',
      args: [],
    );
  }

  /// `Cards`
  String get businessCards {
    return Intl.message('Cards', name: 'businessCards', desc: '', args: []);
  }

  /// `Automatic test`
  String get businessAutoTest {
    return Intl.message(
      'Automatic test',
      name: 'businessAutoTest',
      desc: '',
      args: [],
    );
  }

  /// `lines`
  String get businessLineCount {
    return Intl.message('lines', name: 'businessLineCount', desc: '', args: []);
  }

  /// `Replace`
  String get businessReplace {
    return Intl.message('Replace', name: 'businessReplace', desc: '', args: []);
  }

  /// `Connect to Tianji Cloud in three steps`
  String get businessOnboardingHeroTitle {
    return Intl.message(
      'Connect to Tianji Cloud in three steps',
      name: 'businessOnboardingHeroTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add a device to get your routes`
  String get businessOnboardingFactImport {
    return Intl.message(
      'Add a device to get your routes',
      name: 'businessOnboardingFactImport',
      desc: '',
      args: [],
    );
  }

  /// `Check line connection status`
  String get businessOnboardingFactStatus {
    return Intl.message(
      'Check line connection status',
      name: 'businessOnboardingFactStatus',
      desc: '',
      args: [],
    );
  }

  /// `View connection statistics on the dashboard`
  String get businessOnboardingFactDashboard {
    return Intl.message(
      'View connection statistics on the dashboard',
      name: 'businessOnboardingFactDashboard',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link`
  String get businessOnboardingUrlLabel {
    return Intl.message(
      'Subscription link',
      name: 'businessOnboardingUrlLabel',
      desc: '',
      args: [],
    );
  }

  /// `Paste a Tianji Cloud subscription link`
  String get businessOnboardingUrlHint {
    return Intl.message(
      'Paste a Tianji Cloud subscription link',
      name: 'businessOnboardingUrlHint',
      desc: '',
      args: [],
    );
  }

  /// `Import and connect`
  String get businessOnboardingImportConnect {
    return Intl.message(
      'Import and connect',
      name: 'businessOnboardingImportConnect',
      desc: '',
      args: [],
    );
  }

  /// `Scan QR code / choose file`
  String get businessOnboardingScanFile {
    return Intl.message(
      'Scan QR code / choose file',
      name: 'businessOnboardingScanFile',
      desc: '',
      args: [],
    );
  }

  /// `Please read before use`
  String get businessDisclaimerTitle {
    return Intl.message(
      'Please read before use',
      name: 'businessDisclaimerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Shown once on first launch`
  String get businessDisclaimerSubtitle {
    return Intl.message(
      'Shown once on first launch',
      name: 'businessDisclaimerSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Agree and continue`
  String get businessDisclaimerAgree {
    return Intl.message(
      'Agree and continue',
      name: 'businessDisclaimerAgree',
      desc: '',
      args: [],
    );
  }

  /// `Proxy sets and rule sets`
  String get businessProvidersTitle {
    return Intl.message(
      'Proxy sets and rule sets',
      name: 'businessProvidersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Proxy sets`
  String get businessProxyProviders {
    return Intl.message(
      'Proxy sets',
      name: 'businessProxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule sets`
  String get businessRuleProviders {
    return Intl.message(
      'Rule sets',
      name: 'businessRuleProviders',
      desc: '',
      args: [],
    );
  }

  /// `{count} items`
  String providerCount(Object count) {
    return Intl.message(
      '$count items',
      name: 'providerCount',
      desc: '',
      args: [count],
    );
  }

  /// `Success`
  String get businessDnsSucceeded {
    return Intl.message(
      'Success',
      name: 'businessDnsSucceeded',
      desc: '',
      args: [],
    );
  }

  /// `Failed`
  String get businessDnsFailed {
    return Intl.message(
      'Failed',
      name: 'businessDnsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Update all`
  String get updateAll {
    return Intl.message('Update all', name: 'updateAll', desc: '', args: []);
  }

  /// `Bind a device`
  String get importSubscription {
    return Intl.message(
      'Bind a device',
      name: 'importSubscription',
      desc: '',
      args: [],
    );
  }

  /// `In use`
  String get inUse {
    return Intl.message('In use', name: 'inUse', desc: '', args: []);
  }

  /// `Renew / upgrade plan`
  String get renewUpgrade {
    return Intl.message(
      'Renew / upgrade plan',
      name: 'renewUpgrade',
      desc: '',
      args: [],
    );
  }

  /// `Copy subscription link`
  String get copySubscriptionLink {
    return Intl.message(
      'Copy subscription link',
      name: 'copySubscriptionLink',
      desc: '',
      args: [],
    );
  }

  /// `Current usage`
  String get currentUsage {
    return Intl.message(
      'Current usage',
      name: 'currentUsage',
      desc: '',
      args: [],
    );
  }

  /// `Expires`
  String get currentExpiry {
    return Intl.message('Expires', name: 'currentExpiry', desc: '', args: []);
  }

  /// `Auto-update interval`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto-update interval',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Residential exit`
  String get residentialOutbound {
    return Intl.message(
      'Residential exit',
      name: 'residentialOutbound',
      desc: '',
      args: [],
    );
  }

  /// `Auto update every {count} {unit}`
  String zzAutoUpdateIntervalLabel(Object count, Object unit) {
    return Intl.message(
      'Auto update every $count $unit',
      name: 'zzAutoUpdateIntervalLabel',
      desc: '',
      args: [count, unit],
    );
  }

  /// `Update now`
  String get immediateUpdate {
    return Intl.message(
      'Update now',
      name: 'immediateUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Expired`
  String get expiredStatus {
    return Intl.message('Expired', name: 'expiredStatus', desc: '', args: []);
  }

  /// `Subscription link`
  String get subscriptionLink {
    return Intl.message(
      'Subscription link',
      name: 'subscriptionLink',
      desc: '',
      args: [],
    );
  }

  /// `Other profiles`
  String get otherProfilesTitle {
    return Intl.message(
      'Other profiles',
      name: 'otherProfilesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Current`
  String get currentProfileLabel {
    return Intl.message(
      'Current',
      name: 'currentProfileLabel',
      desc: '',
      args: [],
    );
  }

  /// `Switching rebuilds the connection. If it fails, the current profile stays.`
  String get profileSwitchNote {
    return Intl.message(
      'Switching rebuilds the connection. If it fails, the current profile stays.',
      name: 'profileSwitchNote',
      desc: '',
      args: [],
    );
  }

  /// `Switch`
  String get switchProfileShort {
    return Intl.message(
      'Switch',
      name: 'switchProfileShort',
      desc: '',
      args: [],
    );
  }

  /// `Import from clipboard`
  String get pasteFromClipboardImport {
    return Intl.message(
      'Import from clipboard',
      name: 'pasteFromClipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `Choose file`
  String get chooseFile {
    return Intl.message('Choose file', name: 'chooseFile', desc: '', args: []);
  }

  /// `Subscription link · expired {count} days ago`
  String zzProfileExpiredDays(Object count) {
    return Intl.message(
      'Subscription link · expired $count days ago',
      name: 'zzProfileExpiredDays',
      desc: '',
      args: [count],
    );
  }

  /// `Local file · imported {date}`
  String zzProfileImportedOn(Object date) {
    return Intl.message(
      'Local file · imported $date',
      name: 'zzProfileImportedOn',
      desc: '',
      args: [date],
    );
  }

  /// `Based on current subscription · {count} override rules`
  String zzProfileBasedOnOverrides(Object count) {
    return Intl.message(
      'Based on current subscription · $count override rules',
      name: 'zzProfileBasedOnOverrides',
      desc: '',
      args: [count],
    );
  }

  /// `You can also open a {scheme} binding link in a browser to bind this device.`
  String zzProfileImportHint(Object scheme) {
    return Intl.message(
      'You can also open a $scheme binding link in a browser to bind this device.',
      name: 'zzProfileImportHint',
      desc: '',
      args: [scheme],
    );
  }

  /// `every {hours} hours auto update`
  String zzAutoUpdateHours(Object hours) {
    return Intl.message(
      'every $hours hours auto update',
      name: 'zzAutoUpdateHours',
      desc: '',
      args: [hours],
    );
  }

  /// `Remaining`
  String get zzRemaining {
    return Intl.message('Remaining', name: 'zzRemaining', desc: '', args: []);
  }

  /// `Expires {date}`
  String zzExpiryDate(Object date) {
    return Intl.message(
      'Expires $date',
      name: 'zzExpiryDate',
      desc: '',
      args: [date],
    );
  }

  /// `Total {quota}`
  String zzTotalQuota(Object quota) {
    return Intl.message(
      'Total $quota',
      name: 'zzTotalQuota',
      desc: '',
      args: [quota],
    );
  }

  /// `Clipboard`
  String get zzQuickClipboard {
    return Intl.message(
      'Clipboard',
      name: 'zzQuickClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Scan`
  String get zzQuickScan {
    return Intl.message('Scan', name: 'zzQuickScan', desc: '', args: []);
  }

  /// `Local file`
  String get zzQuickLocalFile {
    return Intl.message(
      'Local file',
      name: 'zzQuickLocalFile',
      desc: '',
      args: [],
    );
  }

  /// `Renew / upgrade`
  String get zzRenewUpgradeShort {
    return Intl.message(
      'Renew / upgrade',
      name: 'zzRenewUpgradeShort',
      desc: '',
      args: [],
    );
  }

  /// `days`
  String get zzRemainingDayUnit {
    return Intl.message('days', name: 'zzRemainingDayUnit', desc: '', args: []);
  }

  /// `Search domain, app, or rule`
  String get connectionSearchHint {
    return Intl.message(
      'Search domain, app, or rule',
      name: 'connectionSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `Close all`
  String get businessCloseAllConnections {
    return Intl.message(
      'Close all',
      name: 'businessCloseAllConnections',
      desc: '',
      args: [],
    );
  }

  /// `Close all connections`
  String get closeAllConnections {
    return Intl.message(
      'Close all connections',
      name: 'closeAllConnections',
      desc: '',
      args: [],
    );
  }

  /// `Total {count} connections · Download {download} · Upload {upload} · Select a row to view the full chain and matched rule`
  String connectionSummary(Object count, Object download, Object upload) {
    return Intl.message(
      'Total $count connections · Download $download · Upload $upload · Select a row to view the full chain and matched rule',
      name: 'connectionSummary',
      desc: '',
      args: [count, download, upload],
    );
  }

  /// `Blocked`
  String get connectionBlockedLabel {
    return Intl.message(
      'Blocked',
      name: 'connectionBlockedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Traffic path`
  String get connectionTrafficPath {
    return Intl.message(
      'Traffic path',
      name: 'connectionTrafficPath',
      desc: '',
      args: [],
    );
  }

  /// `This device`
  String get connectionLocalDevice {
    return Intl.message(
      'This device',
      name: 'connectionLocalDevice',
      desc: '',
      args: [],
    );
  }

  /// `Matched rule`
  String get connectionMatchedRule {
    return Intl.message(
      'Matched rule',
      name: 'connectionMatchedRule',
      desc: '',
      args: [],
    );
  }

  /// `Group`
  String get connectionGroup {
    return Intl.message('Group', name: 'connectionGroup', desc: '', args: []);
  }

  /// `Source address`
  String get connectionSourceAddress {
    return Intl.message(
      'Source address',
      name: 'connectionSourceAddress',
      desc: '',
      args: [],
    );
  }

  /// `Target IP`
  String get connectionTargetIp {
    return Intl.message(
      'Target IP',
      name: 'connectionTargetIp',
      desc: '',
      args: [],
    );
  }

  /// `Process path`
  String get connectionProcessPath {
    return Intl.message(
      'Process path',
      name: 'connectionProcessPath',
      desc: '',
      args: [],
    );
  }

  /// `Sniffed domain`
  String get connectionSniffedDomain {
    return Intl.message(
      'Sniffed domain',
      name: 'connectionSniffedDomain',
      desc: '',
      args: [],
    );
  }

  /// `Add a rule for this domain`
  String get connectionAddDomainRule {
    return Intl.message(
      'Add a rule for this domain',
      name: 'connectionAddDomainRule',
      desc: '',
      args: [],
    );
  }

  /// `Start time`
  String get connectionStartTime {
    return Intl.message(
      'Start time',
      name: 'connectionStartTime',
      desc: '',
      args: [],
    );
  }

  /// `Close this connection`
  String get connectionCloseThis {
    return Intl.message(
      'Close this connection',
      name: 'connectionCloseThis',
      desc: '',
      args: [],
    );
  }

  /// `Elapsed`
  String get connectionSustained {
    return Intl.message(
      'Elapsed',
      name: 'connectionSustained',
      desc: '',
      args: [],
    );
  }

  /// `This link contains a personal token. Do not share it.`
  String get businessProfileEditPrivacy {
    return Intl.message(
      'This link contains a personal token. Do not share it.',
      name: 'businessProfileEditPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Overrides enabled: `
  String get businessProfileEditExtendDescription {
    return Intl.message(
      'Overrides enabled: ',
      name: 'businessProfileEditExtendDescription',
      desc: '',
      args: [],
    );
  }

  /// `Read-only preview. Use custom configuration to make changes.`
  String get businessProfileEditPreviewDescription {
    return Intl.message(
      'Read-only preview. Use custom configuration to make changes.',
      name: 'businessProfileEditPreviewDescription',
      desc: '',
      args: [],
    );
  }

  /// `Only removes this local configuration. Your Tianji Cloud account and plan are unaffected.`
  String get businessProfileEditDeleteDescription {
    return Intl.message(
      'Only removes this local configuration. Your Tianji Cloud account and plan are unaffected.',
      name: 'businessProfileEditDeleteDescription',
      desc: '',
      args: [],
    );
  }

  /// `Delete this subscription`
  String get businessProfileEditDelete {
    return Intl.message(
      'Delete this subscription',
      name: 'businessProfileEditDelete',
      desc: '',
      args: [],
    );
  }

  /// `Manage`
  String get businessProfileEditManage {
    return Intl.message(
      'Manage',
      name: 'businessProfileEditManage',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get businessProfileEditOpen {
    return Intl.message(
      'Open',
      name: 'businessProfileEditOpen',
      desc: '',
      args: [],
    );
  }

  /// `Edit subscription`
  String get businessProfileEditTitle {
    return Intl.message(
      'Edit subscription',
      name: 'businessProfileEditTitle',
      desc: '',
      args: [],
    );
  }

  /// `Plan`
  String get businessProfileEditPlan {
    return Intl.message(
      'Plan',
      name: 'businessProfileEditPlan',
      desc: '',
      args: [],
    );
  }

  /// `Show`
  String get businessProfileEditShow {
    return Intl.message(
      'Show',
      name: 'businessProfileEditShow',
      desc: '',
      args: [],
    );
  }

  /// `Hide`
  String get businessProfileEditHide {
    return Intl.message(
      'Hide',
      name: 'businessProfileEditHide',
      desc: '',
      args: [],
    );
  }

  /// ` items`
  String get businessProfileEditExtendSuffix {
    return Intl.message(
      ' items',
      name: 'businessProfileEditExtendSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Overrides & scripts`
  String get businessProfileEditExtensionTitle {
    return Intl.message(
      'Overrides & scripts',
      name: 'businessProfileEditExtensionTitle',
      desc: '',
      args: [],
    );
  }

  /// `View raw configuration`
  String get businessProfileEditRawTitle {
    return Intl.message(
      'View raw configuration',
      name: 'businessProfileEditRawTitle',
      desc: '',
      args: [],
    );
  }

  /// `Plan details`
  String get businessProfileEditSummaryTitle {
    return Intl.message(
      'Plan details',
      name: 'businessProfileEditSummaryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Expires`
  String get businessProfileEditExpire {
    return Intl.message(
      'Expires',
      name: 'businessProfileEditExpire',
      desc: '',
      args: [],
    );
  }

  /// `Delete subscription`
  String get businessProfileEditDeleteTitle {
    return Intl.message(
      'Delete subscription',
      name: 'businessProfileEditDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Renew / upgrade`
  String get businessProfileEditRenew {
    return Intl.message(
      'Renew / upgrade',
      name: 'businessProfileEditRenew',
      desc: '',
      args: [],
    );
  }

  /// `Lines`
  String get businessProfileEditLineLabel {
    return Intl.message(
      'Lines',
      name: 'businessProfileEditLineLabel',
      desc: '',
      args: [],
    );
  }

  /// ` · `
  String get businessProfileEditLineCountSeparator {
    return Intl.message(
      ' · ',
      name: 'businessProfileEditLineCountSeparator',
      desc: '',
      args: [],
    );
  }

  /// ` groups`
  String get businessProfileEditGroupCountSuffix {
    return Intl.message(
      ' groups',
      name: 'businessProfileEditGroupCountSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Common`
  String get businessSettingsCommon {
    return Intl.message(
      'Common',
      name: 'businessSettingsCommon',
      desc: '',
      args: [],
    );
  }

  /// `Advanced`
  String get businessSettingsAdvanced {
    return Intl.message(
      'Advanced',
      name: 'businessSettingsAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `Behavior`
  String get businessSettingsBehavior {
    return Intl.message(
      'Behavior',
      name: 'businessSettingsBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Reminders`
  String get businessSettingsReminders {
    return Intl.message(
      'Reminders',
      name: 'businessSettingsReminders',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get businessSettingsPrivacy {
    return Intl.message(
      'Privacy',
      name: 'businessSettingsPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Startup`
  String get businessSettingsStartup {
    return Intl.message(
      'Startup',
      name: 'businessSettingsStartup',
      desc: '',
      args: [],
    );
  }

  /// `No changes are usually needed. A wrong value can break connectivity; defaults can be restored here at any time.`
  String get businessAdvancedFootnote {
    return Intl.message(
      'No changes are usually needed. A wrong value can break connectivity; defaults can be restored here at any time.',
      name: 'businessAdvancedFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Network (advanced)`
  String get businessSettingsNetworkAdvanced {
    return Intl.message(
      'Network (advanced)',
      name: 'businessSettingsNetworkAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get businessSettingsOther {
    return Intl.message(
      'Other',
      name: 'businessSettingsOther',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get businessSettingsAppearance {
    return Intl.message(
      'Appearance',
      name: 'businessSettingsAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Startup and window`
  String get businessSettingsStartupWindow {
    return Intl.message(
      'Startup and window',
      name: 'businessSettingsStartupWindow',
      desc: '',
      args: [],
    );
  }

  /// `Inbound and ports`
  String get businessSettingsInboundPorts {
    return Intl.message(
      'Inbound and ports',
      name: 'businessSettingsInboundPorts',
      desc: '',
      args: [],
    );
  }

  /// `Tianji service couldn't start`
  String get businessKernelStartFailed {
    return Intl.message(
      'Tianji service couldn\'t start',
      name: 'businessKernelStartFailed',
      desc: '',
      args: [],
    );
  }

  /// `Port 7890 is occupied by another program, so TianjiCloud can't listen on it. Your network settings haven't been changed; you can continue browsing normally.`
  String get businessPortConflictTip {
    return Intl.message(
      'Port 7890 is occupied by another program, so TianjiCloud can\'t listen on it. Your network settings haven\'t been changed; you can continue browsing normally.',
      name: 'businessPortConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Try these steps`
  String get businessErrorSolutions {
    return Intl.message(
      'Try these steps',
      name: 'businessErrorSolutions',
      desc: '',
      args: [],
    );
  }

  /// `Close the program using port 7890, then reopen TianjiCloud`
  String get businessErrorStepClosePort {
    return Intl.message(
      'Close the program using port 7890, then reopen TianjiCloud',
      name: 'businessErrorStepClosePort',
      desc: '',
      args: [],
    );
  }

  /// `Change the port in Settings → Inbound and ports`
  String get businessErrorStepChangePort {
    return Intl.message(
      'Change the port in Settings → Inbound and ports',
      name: 'businessErrorStepChangePort',
      desc: '',
      args: [],
    );
  }

  /// `Copy error info`
  String get businessCopyErrorInfo {
    return Intl.message(
      'Copy error info',
      name: 'businessCopyErrorInfo',
      desc: '',
      args: [],
    );
  }

  /// `Running time`
  String get businessKernelUptime {
    return Intl.message(
      'Running time',
      name: 'businessKernelUptime',
      desc: '',
      args: [],
    );
  }

  /// `Restart core`
  String get businessKernelRestart {
    return Intl.message(
      'Restart core',
      name: 'businessKernelRestart',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter settings`
  String get businessSettingsTun {
    return Intl.message(
      'Virtual adapter settings',
      name: 'businessSettingsTun',
      desc: '',
      args: [],
    );
  }

  /// `Rules and overrides`
  String get businessSettingsRules {
    return Intl.message(
      'Rules and overrides',
      name: 'businessSettingsRules',
      desc: '',
      args: [],
    );
  }

  /// `Icons`
  String get businessSettingsIcons {
    return Intl.message(
      'Icons',
      name: 'businessSettingsIcons',
      desc: '',
      args: [],
    );
  }

  /// `About & Updates`
  String get businessSettingsAboutAndUpdate {
    return Intl.message(
      'About & Updates',
      name: 'businessSettingsAboutAndUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Run in the background after signing in to Windows`
  String get businessAutoLaunchDesc {
    return Intl.message(
      'Run in the background after signing in to Windows',
      name: 'businessAutoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use the previous line and mode`
  String get businessAutoRunDesc {
    return Intl.message(
      'Use the previous line and mode',
      name: 'businessAutoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `The tray icon always shows connection status`
  String get businessMinimizeDesc {
    return Intl.message(
      'The tray icon always shows connection status',
      name: 'businessMinimizeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Subscription auto-update`
  String get businessSubscriptionAutoUpdate {
    return Intl.message(
      'Subscription auto-update',
      name: 'businessSubscriptionAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Refreshes automatically when lines change`
  String get businessSubscriptionAutoUpdateDesc {
    return Intl.message(
      'Refreshes automatically when lines change',
      name: 'businessSubscriptionAutoUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Every {hours} hours (set by Tianji Cloud)`
  String tianjiSubscriptionUpdateInterval(int hours) {
    return Intl.message(
      'Every $hours hours (set by Tianji Cloud)',
      name: 'tianjiSubscriptionUpdateInterval',
      desc: '',
      args: [hours],
    );
  }

  /// `Client version`
  String get businessClientVersion {
    return Intl.message(
      'Client version',
      name: 'businessClientVersion',
      desc: '',
      args: [],
    );
  }

  /// `Currently installed client version`
  String get businessClientVersionDesc {
    return Intl.message(
      'Currently installed client version',
      name: 'businessClientVersionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Shortcuts`
  String get businessSettingsHotkeys {
    return Intl.message(
      'Shortcuts',
      name: 'businessSettingsHotkeys',
      desc: '',
      args: [],
    );
  }

  /// `When closing the window`
  String get businessCloseWindow {
    return Intl.message(
      'When closing the window',
      name: 'businessCloseWindow',
      desc: '',
      args: [],
    );
  }

  /// `Follow system`
  String get businessFollowSystem {
    return Intl.message(
      'Follow system',
      name: 'businessFollowSystem',
      desc: '',
      args: [],
    );
  }

  /// `Text and layout`
  String get businessTypographyLayout {
    return Intl.message(
      'Text and layout',
      name: 'businessTypographyLayout',
      desc: '',
      args: [],
    );
  }

  /// `Accent color`
  String get businessAccentColor {
    return Intl.message(
      'Accent color',
      name: 'businessAccentColor',
      desc: '',
      args: [],
    );
  }

  /// `Tianji blue`
  String get accentTianjiBlue {
    return Intl.message(
      'Tianji blue',
      name: 'accentTianjiBlue',
      desc: '',
      args: [],
    );
  }

  /// `Teal`
  String get accentTeal {
    return Intl.message('Teal', name: 'accentTeal', desc: '', args: []);
  }

  /// `Violet`
  String get accentViolet {
    return Intl.message('Violet', name: 'accentViolet', desc: '', args: []);
  }

  /// `Coral`
  String get accentCoral {
    return Intl.message('Coral', name: 'accentCoral', desc: '', args: []);
  }

  /// `Amber`
  String get accentAmber {
    return Intl.message('Amber', name: 'accentAmber', desc: '', args: []);
  }

  /// `Graphite`
  String get accentGraphite {
    return Intl.message('Graphite', name: 'accentGraphite', desc: '', args: []);
  }

  /// `Sakura`
  String get accentSakura {
    return Intl.message('Sakura', name: 'accentSakura', desc: '', args: []);
  }

  /// `Forest`
  String get accentForest {
    return Intl.message('Forest', name: 'accentForest', desc: '', args: []);
  }

  /// `More appearance options`
  String get businessMoreAppearance {
    return Intl.message(
      'More appearance options',
      name: 'businessMoreAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Effective in dark mode; saves power on OLED screens`
  String get pureBlackDesc {
    return Intl.message(
      'Effective in dark mode; saves power on OLED screens',
      name: 'pureBlackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy card density`
  String get businessProxyCardDensity {
    return Intl.message(
      'Proxy card density',
      name: 'businessProxyCardDensity',
      desc: '',
      args: [],
    );
  }

  /// `Proxy icons`
  String get businessProxyIcons {
    return Intl.message(
      'Proxy icons',
      name: 'businessProxyIcons',
      desc: '',
      args: [],
    );
  }

  /// `Minimize to tray`
  String get businessMinimizeToTray {
    return Intl.message(
      'Minimize to tray',
      name: 'businessMinimizeToTray',
      desc: '',
      args: [],
    );
  }

  /// `Every hour`
  String get businessUpdateHour1 {
    return Intl.message(
      'Every hour',
      name: 'businessUpdateHour1',
      desc: '',
      args: [],
    );
  }

  /// `Every 6 hours`
  String get businessUpdateHour6 {
    return Intl.message(
      'Every 6 hours',
      name: 'businessUpdateHour6',
      desc: '',
      args: [],
    );
  }

  /// `Every 12 hours`
  String get businessUpdateHour12 {
    return Intl.message(
      'Every 12 hours',
      name: 'businessUpdateHour12',
      desc: '',
      args: [],
    );
  }

  /// `Daily`
  String get businessUpdateDaily {
    return Intl.message(
      'Daily',
      name: 'businessUpdateDaily',
      desc: '',
      args: [],
    );
  }

  /// `Launch at startup`
  String get businessAutoLaunchTitle {
    return Intl.message(
      'Launch at startup',
      name: 'businessAutoLaunchTitle',
      desc: '',
      args: [],
    );
  }

  /// `Connect on launch`
  String get businessAutoRunTitle {
    return Intl.message(
      'Connect on launch',
      name: 'businessAutoRunTitle',
      desc: '',
      args: [],
    );
  }

  /// `On-demand connection`
  String get businessOnDemandConnection {
    return Intl.message(
      'On-demand connection',
      name: 'businessOnDemandConnection',
      desc: '',
      args: [],
    );
  }

  /// `Select a row to set or change its shortcut`
  String get businessHotkeyHint {
    return Intl.message(
      'Select a row to set or change its shortcut',
      name: 'businessHotkeyHint',
      desc: '',
      args: [],
    );
  }

  /// `Back up now`
  String get businessBackupNow {
    return Intl.message(
      'Back up now',
      name: 'businessBackupNow',
      desc: '',
      args: [],
    );
  }

  /// `Save your profiles and app settings to a backup file.`
  String get businessBackupDesc {
    return Intl.message(
      'Save your profiles and app settings to a backup file.',
      name: 'businessBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add a Wi-Fi network to pause the app when you connect to it.`
  String get businessOnDemandEmpty {
    return Intl.message(
      'Add a Wi-Fi network to pause the app when you connect to it.',
      name: 'businessOnDemandEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect`
  String get businessDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'businessDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Restore…`
  String get businessRestoreAction {
    return Intl.message(
      'Restore…',
      name: 'businessRestoreAction',
      desc: '',
      args: [],
    );
  }

  /// `Manage`
  String get businessManage {
    return Intl.message('Manage', name: 'businessManage', desc: '', args: []);
  }

  /// `Local ports`
  String get businessLocalPorts {
    return Intl.message(
      'Local ports',
      name: 'businessLocalPorts',
      desc: '',
      args: [],
    );
  }

  /// `Subscription overrides`
  String get businessOverrideSettings {
    return Intl.message(
      'Subscription overrides',
      name: 'businessOverrideSettings',
      desc: '',
      args: [],
    );
  }

  /// `Intercept`
  String get businessIntercept {
    return Intl.message(
      'Intercept',
      name: 'businessIntercept',
      desc: '',
      args: [],
    );
  }

  /// `MITM decrypts HTTPS traffic for matching domains. Enable it only for modules you trust.`
  String get businessMitmWarning {
    return Intl.message(
      'MITM decrypts HTTPS traffic for matching domains. Enable it only for modules you trust.',
      name: 'businessMitmWarning',
      desc: '',
      args: [],
    );
  }

  /// `Update available: {version}`
  String businessUpdateAvailable(String version) {
    return Intl.message(
      'Update available: $version',
      name: 'businessUpdateAvailable',
      desc: '',
      args: [version],
    );
  }

  /// `Overrides`
  String get overridesLabel {
    return Intl.message(
      'Overrides',
      name: 'overridesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Intercept`
  String get intercept {
    return Intl.message('Intercept', name: 'intercept', desc: '', args: []);
  }

  /// `Extension overrides and scripts`
  String get extendOverridesScripts {
    return Intl.message(
      'Extension overrides and scripts',
      name: 'extendOverridesScripts',
      desc: '',
      args: [],
    );
  }

  /// `Configuration preview`
  String get profilePreviewTitle {
    return Intl.message(
      'Configuration preview',
      name: 'profilePreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Read-only`
  String get previewReadOnly {
    return Intl.message(
      'Read-only',
      name: 'previewReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `Reorder subscriptions`
  String get businessProfilesSortTitle {
    return Intl.message(
      'Reorder subscriptions',
      name: 'businessProfilesSortTitle',
      desc: '',
      args: [],
    );
  }

  /// `Drag to change order. Earlier subscriptions appear first in the dashboard and tray.`
  String get businessProfilesSortDescription {
    return Intl.message(
      'Drag to change order. Earlier subscriptions appear first in the dashboard and tray.',
      name: 'businessProfilesSortDescription',
      desc: '',
      args: [],
    );
  }

  /// `Local file`
  String get localFile {
    return Intl.message('Local file', name: 'localFile', desc: '', args: []);
  }

  /// `System Service`
  String get systemService {
    return Intl.message(
      'System Service',
      name: 'systemService',
      desc: '',
      args: [],
    );
  }

  /// `Runs with administrator privileges to configure and restore the virtual adapter, routes, and system proxy.`
  String get systemServiceDescription {
    return Intl.message(
      'Runs with administrator privileges to configure and restore the virtual adapter, routes, and system proxy.',
      name: 'systemServiceDescription',
      desc: '',
      args: [],
    );
  }

  /// `Installed and running`
  String get systemServiceRunning {
    return Intl.message(
      'Installed and running',
      name: 'systemServiceRunning',
      desc: '',
      args: [],
    );
  }

  /// `Not installed`
  String get systemServiceNotInstalled {
    return Intl.message(
      'Not installed',
      name: 'systemServiceNotInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Abnormal`
  String get systemServiceAbnormal {
    return Intl.message(
      'Abnormal',
      name: 'systemServiceAbnormal',
      desc: '',
      args: [],
    );
  }

  /// `Install`
  String get systemServiceInstall {
    return Intl.message(
      'Install',
      name: 'systemServiceInstall',
      desc: '',
      args: [],
    );
  }

  /// `Repair`
  String get systemServiceRepair {
    return Intl.message(
      'Repair',
      name: 'systemServiceRepair',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get systemServiceRefresh {
    return Intl.message(
      'Refresh',
      name: 'systemServiceRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Connections and requests`
  String get businessToolsConnectionRequests {
    return Intl.message(
      'Connections and requests',
      name: 'businessToolsConnectionRequests',
      desc: '',
      args: [],
    );
  }

  /// `Runtime logs`
  String get businessToolsRuntimeLogs {
    return Intl.message(
      'Runtime logs',
      name: 'businessToolsRuntimeLogs',
      desc: '',
      args: [],
    );
  }

  /// `General`
  String get businessToolsGeneral {
    return Intl.message(
      'General',
      name: 'businessToolsGeneral',
      desc: '',
      args: [],
    );
  }

  /// `Connect local network devices directly`
  String get businessToolsLocalDirect {
    return Intl.message(
      'Connect local network devices directly',
      name: 'businessToolsLocalDirect',
      desc: '',
      args: [],
    );
  }

  /// `Appearance and language`
  String get businessToolsAppearanceLanguage {
    return Intl.message(
      'Appearance and language',
      name: 'businessToolsAppearanceLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Per-app proxy`
  String get businessToolsPerAppProxy {
    return Intl.message(
      'Per-app proxy',
      name: 'businessToolsPerAppProxy',
      desc: '',
      args: [],
    );
  }

  /// `Appearance mode`
  String get businessToolsAppearance {
    return Intl.message(
      'Appearance mode',
      name: 'businessToolsAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Simplified Chinese`
  String get businessToolsSimplifiedChinese {
    return Intl.message(
      'Simplified Chinese',
      name: 'businessToolsSimplifiedChinese',
      desc: '',
      args: [],
    );
  }

  /// `Only proxy checked apps`
  String get businessProxySelectedOnly {
    return Intl.message(
      'Only proxy checked apps',
      name: 'businessProxySelectedOnly',
      desc: '',
      args: [],
    );
  }

  /// `Bypass proxy for checked apps`
  String get businessProxySelectedBypass {
    return Intl.message(
      'Bypass proxy for checked apps',
      name: 'businessProxySelectedBypass',
      desc: '',
      args: [],
    );
  }

  /// `{count} apps selected`
  String businessProxySelectedCount(int count) {
    return Intl.message(
      '$count apps selected',
      name: 'businessProxySelectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Renew`
  String get businessImportRenew {
    return Intl.message(
      'Renew',
      name: 'businessImportRenew',
      desc: '',
      args: [],
    );
  }

  /// `Import again`
  String get businessImportAgain {
    return Intl.message(
      'Import again',
      name: 'businessImportAgain',
      desc: '',
      args: [],
    );
  }

  /// `Place the binding QR code inside the frame`
  String get businessScanPrompt {
    return Intl.message(
      'Place the binding QR code inside the frame',
      name: 'businessScanPrompt',
      desc: '',
      args: [],
    );
  }

  /// `Per-app proxy`
  String get businessAppProxyTitle {
    return Intl.message(
      'Per-app proxy',
      name: 'businessAppProxyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Checked · {count}`
  String businessProxyCheckedGroup(int count) {
    return Intl.message(
      'Checked · $count',
      name: 'businessProxyCheckedGroup',
      desc: '',
      args: [count],
    );
  }

  /// `Not checked`
  String get businessProxyUncheckedGroup {
    return Intl.message(
      'Not checked',
      name: 'businessProxyUncheckedGroup',
      desc: '',
      args: [],
    );
  }

  /// `Search apps`
  String get businessProxySearchHint {
    return Intl.message(
      'Search apps',
      name: 'businessProxySearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Changes take effect on the next connection`
  String get businessProxyNextConnection {
    return Intl.message(
      'Changes take effect on the next connection',
      name: 'businessProxyNextConnection',
      desc: '',
      args: [],
    );
  }

  /// `Reconnect now`
  String get businessProxyReconnect {
    return Intl.message(
      'Reconnect now',
      name: 'businessProxyReconnect',
      desc: '',
      args: [],
    );
  }

  /// `Mixed`
  String get businessTunStackMixed {
    return Intl.message(
      'Mixed',
      name: 'businessTunStackMixed',
      desc: '',
      args: [],
    );
  }

  /// `Proxy resolved`
  String get businessDnsProxyResolved {
    return Intl.message(
      'Proxy resolved',
      name: 'businessDnsProxyResolved',
      desc: '',
      args: [],
    );
  }

  /// `VPN`
  String get businessVpn {
    return Intl.message('VPN', name: 'businessVpn', desc: '', args: []);
  }

  /// `Route HTTP traffic through the system proxy.`
  String get businessSystemProxyDescription {
    return Intl.message(
      'Route HTTP traffic through the system proxy.',
      name: 'businessSystemProxyDescription',
      desc: '',
      args: [],
    );
  }

  /// `Allow selected apps to connect outside the VPN.`
  String get businessAllowBypassDescription {
    return Intl.message(
      'Allow selected apps to connect outside the VPN.',
      name: 'businessAllowBypassDescription',
      desc: '',
      args: [],
    );
  }

  /// `Network stack`
  String get businessNetworkStack {
    return Intl.message(
      'Network stack',
      name: 'businessNetworkStack',
      desc: '',
      args: [],
    );
  }

  /// `Provide HTTP proxy to apps`
  String get businessSystemProxyHttp {
    return Intl.message(
      'Provide HTTP proxy to apps',
      name: 'businessSystemProxyHttp',
      desc: '',
      args: [],
    );
  }

  /// `This subscription has expired`
  String get businessOnboardingFailedExpiredTitle {
    return Intl.message(
      'This subscription has expired',
      name: 'businessOnboardingFailedExpiredTitle',
      desc: '',
      args: [],
    );
  }

  /// `This plan expired on {date}. Renew it, then validate the same link again.`
  String businessOnboardingFailedExpiredDescription(String date) {
    return Intl.message(
      'This plan expired on $date. Renew it, then validate the same link again.',
      name: 'businessOnboardingFailedExpiredDescription',
      desc: '',
      args: [date],
    );
  }

  /// `Step {step} of {total} · Validate subscription`
  String businessOnboardingFailedStep(int step, int total) {
    return Intl.message(
      'Step $step of $total · Validate subscription',
      name: 'businessOnboardingFailedStep',
      desc: '',
      args: [step, total],
    );
  }

  /// `Renew now`
  String get businessOnboardingFailedRenew {
    return Intl.message(
      'Renew now',
      name: 'businessOnboardingFailedRenew',
      desc: '',
      args: [],
    );
  }

  /// `Revalidate`
  String get businessOnboardingFailedRetry {
    return Intl.message(
      'Revalidate',
      name: 'businessOnboardingFailedRetry',
      desc: '',
      args: [],
    );
  }

  /// `Use a different subscription link`
  String get businessOnboardingFailedChangeLink {
    return Intl.message(
      'Use a different subscription link',
      name: 'businessOnboardingFailedChangeLink',
      desc: '',
      args: [],
    );
  }

  /// `The link you pasted`
  String get businessOnboardingFailedPastedUrl {
    return Intl.message(
      'The link you pasted',
      name: 'businessOnboardingFailedPastedUrl',
      desc: '',
      args: [],
    );
  }

  /// `Plan`
  String get businessOnboardingFailedPackage {
    return Intl.message(
      'Plan',
      name: 'businessOnboardingFailedPackage',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get businessOnboardingFailedStatus {
    return Intl.message(
      'Status',
      name: 'businessOnboardingFailedStatus',
      desc: '',
      args: [],
    );
  }

  /// `Expired {days} days ago`
  String businessOnboardingFailedDays(int days) {
    return Intl.message(
      'Expired $days days ago',
      name: 'businessOnboardingFailedDays',
      desc: '',
      args: [days],
    );
  }

  /// `Your previous configuration is saved, and the client can continue to work.`
  String get businessOnboardingFailedRetainedConfig {
    return Intl.message(
      'Your previous configuration is saved, and the client can continue to work.',
      name: 'businessOnboardingFailedRetainedConfig',
      desc: '',
      args: [],
    );
  }

  /// `Upstream`
  String get dnsUpstream {
    return Intl.message('Upstream', name: 'dnsUpstream', desc: '', args: []);
  }

  /// `DNS & Resources`
  String get dnsResourcesDesktop {
    return Intl.message(
      'DNS & Resources',
      name: 'dnsResourcesDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Routing resources`
  String get routingResourcesDesktop {
    return Intl.message(
      'Routing resources',
      name: 'routingResourcesDesktop',
      desc: '',
      args: [],
    );
  }

  /// `198.18.0.0/16 is the fake-IP mapping range; real DNS resolution happens at the exit, outside your local ISP.`
  String get desktopFakeIpExplanation {
    return Intl.message(
      '198.18.0.0/16 is the fake-IP mapping range; real DNS resolution happens at the exit, outside your local ISP.',
      name: 'desktopFakeIpExplanation',
      desc: '',
      args: [],
    );
  }

  /// `Handling`
  String get dnsHandling {
    return Intl.message('Handling', name: 'dnsHandling', desc: '', args: []);
  }

  /// `Recent DNS queries`
  String get recentDnsQueries {
    return Intl.message(
      'Recent DNS queries',
      name: 'recentDnsQueries',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get dnsProxyRoute {
    return Intl.message('Proxy', name: 'dnsProxyRoute', desc: '', args: []);
  }

  /// `Resources check for updates every {hours} hours; if a download fails, the previous version remains in use.`
  String desktopResourceUpdateNote(int hours) {
    return Intl.message(
      'Resources check for updates every $hours hours; if a download fails, the previous version remains in use.',
      name: 'desktopResourceUpdateNote',
      desc: '',
      args: [hours],
    );
  }

  /// `Blocked`
  String get dnsBlocked {
    return Intl.message('Blocked', name: 'dnsBlocked', desc: '', args: []);
  }

  /// `Chooses which sites use the proxy and which connect directly.`
  String get routingResourcesSubtitle {
    return Intl.message(
      'Chooses which sites use the proxy and which connect directly.',
      name: 'routingResourcesSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `IP location database`
  String get desktopGeoIpDescription {
    return Intl.message(
      'IP location database',
      name: 'desktopGeoIpDescription',
      desc: '',
      args: [],
    );
  }

  /// `Domain category database`
  String get desktopGeoSiteDescription {
    return Intl.message(
      'Domain category database',
      name: 'desktopGeoSiteDescription',
      desc: '',
      args: [],
    );
  }

  /// `Autonomous system database`
  String get desktopAsnDescription {
    return Intl.message(
      'Autonomous system database',
      name: 'desktopAsnDescription',
      desc: '',
      args: [],
    );
  }

  /// `Delivered by subscription`
  String get desktopRuleSetDescription {
    return Intl.message(
      'Delivered by subscription',
      name: 'desktopRuleSetDescription',
      desc: '',
      args: [],
    );
  }

  /// `Up to date`
  String get desktopResourceLatest {
    return Intl.message(
      'Up to date',
      name: 'desktopResourceLatest',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get businessVersion {
    return Intl.message('Version', name: 'businessVersion', desc: '', args: []);
  }

  /// `Help`
  String get businessHelp {
    return Intl.message('Help', name: 'businessHelp', desc: '', args: []);
  }

  /// `Legal`
  String get businessLegal {
    return Intl.message('Legal', name: 'businessLegal', desc: '', args: []);
  }

  /// `Privacy policy · Terms of service`
  String get businessPrivacyTerms {
    return Intl.message(
      'Privacy policy · Terms of service',
      name: 'businessPrivacyTerms',
      desc: '',
      args: [],
    );
  }

  /// `Open-source licenses`
  String get businessOpenSource {
    return Intl.message(
      'Open-source licenses',
      name: 'businessOpenSource',
      desc: '',
      args: [],
    );
  }

  /// `Based on FlClash · GPL-3.0`
  String get businessOpenSourceDescription {
    return Intl.message(
      'Based on FlClash · GPL-3.0',
      name: 'businessOpenSourceDescription',
      desc: '',
      args: [],
    );
  }

  /// `The virtual adapter takes over all apps, including terminals, games, and apps that ignore the system proxy. The system service must run as administrator.`
  String get businessTunTakeoverDescription {
    return Intl.message(
      'The virtual adapter takes over all apps, including terminals, games, and apps that ignore the system proxy. The system service must run as administrator.',
      name: 'businessTunTakeoverDescription',
      desc: '',
      args: [],
    );
  }

  /// `Traffic takeover`
  String get businessTunTakeoverMode {
    return Intl.message(
      'Traffic takeover',
      name: 'businessTunTakeoverMode',
      desc: '',
      args: [],
    );
  }

  /// `MTU`
  String get businessTunMtu {
    return Intl.message('MTU', name: 'businessTunMtu', desc: '', args: []);
  }

  /// `TCP uses the system stack; UDP uses gVisor for broad compatibility`
  String get businessTunStackMixedDescription {
    return Intl.message(
      'TCP uses the system stack; UDP uses gVisor for broad compatibility',
      name: 'businessTunStackMixedDescription',
      desc: '',
      args: [],
    );
  }

  /// `TCP and UDP use the operating system network stack`
  String get businessTunStackSystemDescription {
    return Intl.message(
      'TCP and UDP use the operating system network stack',
      name: 'businessTunStackSystemDescription',
      desc: '',
      args: [],
    );
  }

  /// `TCP and UDP use the gVisor userspace network stack`
  String get businessTunStackGvisorDescription {
    return Intl.message(
      'TCP and UDP use the gVisor userspace network stack',
      name: 'businessTunStackGvisorDescription',
      desc: '',
      args: [],
    );
  }

  /// `TCP and UDP use the mipstack user-space network stack`
  String get businessTunStackMipsDescription {
    return Intl.message(
      'TCP and UDP use the mipstack user-space network stack',
      name: 'businessTunStackMipsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Adapter name`
  String get businessTunDevice {
    return Intl.message(
      'Adapter name',
      name: 'businessTunDevice',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV backup`
  String get businessWebDavBackup {
    return Intl.message(
      'WebDAV backup',
      name: 'businessWebDavBackup',
      desc: '',
      args: [],
    );
  }

  /// `Export to local file`
  String get businessLocalExport {
    return Intl.message(
      'Export to local file',
      name: 'businessLocalExport',
      desc: '',
      args: [],
    );
  }

  /// `Restore from file or WebDAV`
  String get businessRestoreFromFileWebDav {
    return Intl.message(
      'Restore from file or WebDAV',
      name: 'businessRestoreFromFileWebDav',
      desc: '',
      args: [],
    );
  }

  /// `Excluded routes`
  String get businessTunExcludedRoutes {
    return Intl.message(
      'Excluded routes',
      name: 'businessTunExcludedRoutes',
      desc: '',
      args: [],
    );
  }

  /// `routes`
  String get businessTunRouteCount {
    return Intl.message(
      'routes',
      name: 'businessTunRouteCount',
      desc: '',
      args: [],
    );
  }

  /// `Not connected`
  String get trayNotConnected {
    return Intl.message(
      'Not connected',
      name: 'trayNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Preferences`
  String get trayPreferences {
    return Intl.message(
      'Preferences',
      name: 'trayPreferences',
      desc: '',
      args: [],
    );
  }

  /// `Open Tianji Cloud…`
  String get trayOpenApp {
    return Intl.message(
      'Open Tianji Cloud…',
      name: 'trayOpenApp',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect`
  String get trayDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'trayDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Show main window`
  String get trayShowMainWindow {
    return Intl.message(
      'Show main window',
      name: 'trayShowMainWindow',
      desc: '',
      args: [],
    );
  }

  /// `Copy terminal proxy command`
  String get trayCopyProxyCommand {
    return Intl.message(
      'Copy terminal proxy command',
      name: 'trayCopyProxyCommand',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter`
  String get trayTun {
    return Intl.message('Virtual adapter', name: 'trayTun', desc: '', args: []);
  }

  /// `Japan`
  String get businessRegionJP {
    return Intl.message('Japan', name: 'businessRegionJP', desc: '', args: []);
  }

  /// `Hong Kong`
  String get businessRegionHK {
    return Intl.message(
      'Hong Kong',
      name: 'businessRegionHK',
      desc: '',
      args: [],
    );
  }

  /// `United States`
  String get businessRegionUS {
    return Intl.message(
      'United States',
      name: 'businessRegionUS',
      desc: '',
      args: [],
    );
  }

  /// `Singapore`
  String get businessRegionSG {
    return Intl.message(
      'Singapore',
      name: 'businessRegionSG',
      desc: '',
      args: [],
    );
  }

  /// `Germany`
  String get businessRegionDE {
    return Intl.message(
      'Germany',
      name: 'businessRegionDE',
      desc: '',
      args: [],
    );
  }

  /// `United Kingdom`
  String get businessRegionGB {
    return Intl.message(
      'United Kingdom',
      name: 'businessRegionGB',
      desc: '',
      args: [],
    );
  }

  /// `Taiwan`
  String get businessRegionTW {
    return Intl.message('Taiwan', name: 'businessRegionTW', desc: '', args: []);
  }

  /// `Canada`
  String get businessRegionCA {
    return Intl.message('Canada', name: 'businessRegionCA', desc: '', args: []);
  }

  /// `France`
  String get businessRegionFR {
    return Intl.message('France', name: 'businessRegionFR', desc: '', args: []);
  }

  /// `Austria`
  String get businessRegionAT {
    return Intl.message(
      'Austria',
      name: 'businessRegionAT',
      desc: '',
      args: [],
    );
  }

  /// `Australia`
  String get businessRegionAU {
    return Intl.message(
      'Australia',
      name: 'businessRegionAU',
      desc: '',
      args: [],
    );
  }

  /// `Brazil`
  String get businessRegionBR {
    return Intl.message('Brazil', name: 'businessRegionBR', desc: '', args: []);
  }

  /// `Colombia`
  String get businessRegionCO {
    return Intl.message(
      'Colombia',
      name: 'businessRegionCO',
      desc: '',
      args: [],
    );
  }

  /// `Czechia`
  String get businessRegionCZ {
    return Intl.message(
      'Czechia',
      name: 'businessRegionCZ',
      desc: '',
      args: [],
    );
  }

  /// `South Korea`
  String get businessRegionKR {
    return Intl.message(
      'South Korea',
      name: 'businessRegionKR',
      desc: '',
      args: [],
    );
  }

  /// `Romania`
  String get businessRegionRO {
    return Intl.message(
      'Romania',
      name: 'businessRegionRO',
      desc: '',
      args: [],
    );
  }

  /// `Sweden`
  String get businessRegionSE {
    return Intl.message('Sweden', name: 'businessRegionSE', desc: '', args: []);
  }

  /// `Belgium`
  String get businessRegionBE {
    return Intl.message(
      'Belgium',
      name: 'businessRegionBE',
      desc: '',
      args: [],
    );
  }

  /// `Italy`
  String get businessRegionIT {
    return Intl.message('Italy', name: 'businessRegionIT', desc: '', args: []);
  }

  /// `Ordinary web exit`
  String get businessOrdinaryWebExit {
    return Intl.message(
      'Ordinary web exit',
      name: 'businessOrdinaryWebExit',
      desc: '',
      args: [],
    );
  }

  /// `Residential`
  String get businessResidential {
    return Intl.message(
      'Residential',
      name: 'businessResidential',
      desc: '',
      args: [],
    );
  }

  /// `Datacenter`
  String get businessDatacenter {
    return Intl.message(
      'Datacenter',
      name: 'businessDatacenter',
      desc: '',
      args: [],
    );
  }

  /// `No exit data`
  String get businessNoExitInfo {
    return Intl.message(
      'No exit data',
      name: 'businessNoExitInfo',
      desc: '',
      args: [],
    );
  }

  /// `Traffic is not using a Tianji route`
  String get businessTrafficNotOnTianji {
    return Intl.message(
      'Traffic is not using a Tianji route',
      name: 'businessTrafficNotOnTianji',
      desc: '',
      args: [],
    );
  }

  /// `Exit is in {actual}, while the selected line is in {expected}`
  String businessExitCountryMismatch(Object actual, Object expected) {
    return Intl.message(
      'Exit is in $actual, while the selected line is in $expected',
      name: 'businessExitCountryMismatch',
      desc: '',
      args: [actual, expected],
    );
  }

  /// `The exit does not match the selected line: the selected line is in {expected}, but the actual exit is in {actual}. Tap to check again.`
  String businessExitMismatchNotice(Object expected, Object actual) {
    return Intl.message(
      'The exit does not match the selected line: the selected line is in $expected, but the actual exit is in $actual. Tap to check again.',
      name: 'businessExitMismatchNotice',
      desc: '',
      args: [expected, actual],
    );
  }

  /// `The exit type does not match the selected line`
  String get businessExitKindMismatch {
    return Intl.message(
      'The exit type does not match the selected line',
      name: 'businessExitKindMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Line anomaly. Contact support.`
  String get businessExitAnomaly {
    return Intl.message(
      'Line anomaly. Contact support.',
      name: 'businessExitAnomaly',
      desc: '',
      args: [],
    );
  }

  /// `Mainland domains are resolved locally`
  String get businessRegionLocalDns {
    return Intl.message(
      'Mainland domains are resolved locally',
      name: 'businessRegionLocalDns',
      desc: '',
      args: [],
    );
  }

  /// `Proxy traffic domains are resolved by the route`
  String get businessProxyDnsRemote {
    return Intl.message(
      'Proxy traffic domains are resolved by the route',
      name: 'businessProxyDnsRemote',
      desc: '',
      args: [],
    );
  }

  /// `Direct datacenter exit for: {categories}`
  String businessSubstitutedCategories(Object categories) {
    return Intl.message(
      'Direct datacenter exit for: $categories',
      name: 'businessSubstitutedCategories',
      desc: '',
      args: [categories],
    );
  }

  /// `Event alerts`
  String get eventAlerts {
    return Intl.message(
      'Event alerts',
      name: 'eventAlerts',
      desc: '',
      args: [],
    );
  }

  /// `Switch mode`
  String get businessSwitchMode {
    return Intl.message(
      'Switch mode',
      name: 'businessSwitchMode',
      desc: '',
      args: [],
    );
  }

  /// `Change line`
  String get businessChangeLine {
    return Intl.message(
      'Change line',
      name: 'businessChangeLine',
      desc: '',
      args: [],
    );
  }

  /// `Residential line temporarily unavailable`
  String get residentialNoticeTitle {
    return Intl.message(
      'Residential line temporarily unavailable',
      name: 'residentialNoticeTitle',
      desc: '',
      args: [],
    );
  }

  /// `“{line}” failed 3 consecutive checks. Check the line or try again.`
  String residentialNoticeBody(String line) {
    return Intl.message(
      '“$line” failed 3 consecutive checks. Check the line or try again.',
      name: 'residentialNoticeBody',
      desc: '',
      args: [line],
    );
  }

  /// `Choose another`
  String get residentialNoticeChange {
    return Intl.message(
      'Choose another',
      name: 'residentialNoticeChange',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get residentialNoticeRetry {
    return Intl.message(
      'Retry',
      name: 'residentialNoticeRetry',
      desc: '',
      args: [],
    );
  }

  /// `Your plan expires in {days} days`
  String subscriptionExpiryNoticeTitle(int days) {
    return Intl.message(
      'Your plan expires in $days days',
      name: 'subscriptionExpiryNoticeTitle',
      desc: '',
      args: [days],
    );
  }

  /// `{name} · {date}`
  String subscriptionExpiryNoticeBody(String name, String date) {
    return Intl.message(
      '$name · $date',
      name: 'subscriptionExpiryNoticeBody',
      desc: '',
      args: [name, date],
    );
  }

  /// `Line switch alerts`
  String get autoSwitchNotice {
    return Intl.message(
      'Line switch alerts',
      name: 'autoSwitchNotice',
      desc: '',
      args: [],
    );
  }

  /// `Show a light tip when an automatic group switches lines.`
  String get autoSwitchNoticeDescription {
    return Intl.message(
      'Show a light tip when an automatic group switches lines.',
      name: 'autoSwitchNoticeDescription',
      desc: '',
      args: [],
    );
  }

  /// `Switched to {node}`
  String autoSwitchNoticeTitle(String node) {
    return Intl.message(
      'Switched to $node',
      name: 'autoSwitchNoticeTitle',
      desc: '',
      args: [node],
    );
  }

  /// `{node} is temporarily unavailable`
  String autoSwitchNoticeBody(String node) {
    return Intl.message(
      '$node is temporarily unavailable',
      name: 'autoSwitchNoticeBody',
      desc: '',
      args: [node],
    );
  }

  /// `{node} timed out`
  String autoSwitchNoticeTimeoutBody(String node) {
    return Intl.message(
      '$node timed out',
      name: 'autoSwitchNoticeTimeoutBody',
      desc: '',
      args: [node],
    );
  }

  /// `{node} connection failed`
  String autoSwitchNoticeFailedBody(String node) {
    return Intl.message(
      '$node connection failed',
      name: 'autoSwitchNoticeFailedBody',
      desc: '',
      args: [node],
    );
  }

  /// `Current line {node} is unavailable`
  String lineUnavailableNotice(String node) {
    return Intl.message(
      'Current line $node is unavailable',
      name: 'lineUnavailableNotice',
      desc: '',
      args: [node],
    );
  }

  /// `Switch line`
  String get lineUnavailableAction {
    return Intl.message(
      'Switch line',
      name: 'lineUnavailableAction',
      desc: '',
      args: [],
    );
  }

  /// `checked`
  String get businessDetectedAt {
    return Intl.message(
      'checked',
      name: 'businessDetectedAt',
      desc: '',
      args: [],
    );
  }

  /// `Exported reports redact subscription tokens, passwords, UUIDs, private keys and authorization or cookie headers.`
  String get logRedactionNotice {
    return Intl.message(
      'Exported reports redact subscription tokens, passwords, UUIDs, private keys and authorization or cookie headers.',
      name: 'logRedactionNotice',
      desc: '',
      args: [],
    );
  }

  /// `Show plan information on home`
  String get profileShowPlanInfo {
    return Intl.message(
      'Show plan information on home',
      name: 'profileShowPlanInfo',
      desc: '',
      args: [],
    );
  }

  /// `Expiry and data usage alerts`
  String get profileExpiryNotifications {
    return Intl.message(
      'Expiry and data usage alerts',
      name: 'profileExpiryNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Always-on VPN`
  String get alwaysOnVpn {
    return Intl.message(
      'Always-on VPN',
      name: 'alwaysOnVpn',
      desc: '',
      args: [],
    );
  }

  /// `Turn on in system settings so nothing leaks when it drops`
  String get alwaysOnVpnDescription {
    return Intl.message(
      'Turn on in system settings so nothing leaks when it drops',
      name: 'alwaysOnVpnDescription',
      desc: '',
      args: [],
    );
  }

  /// `Breakdown protection is on`
  String get alwaysOnVpnProtected {
    return Intl.message(
      'Breakdown protection is on',
      name: 'alwaysOnVpnProtected',
      desc: '',
      args: [],
    );
  }

  /// `On; also turn on break protection`
  String get alwaysOnVpnAlwaysOnOnly {
    return Intl.message(
      'On; also turn on break protection',
      name: 'alwaysOnVpnAlwaysOnOnly',
      desc: '',
      args: [],
    );
  }

  /// `Recommended: no leaks when it drops`
  String get alwaysOnVpnRecommended {
    return Intl.message(
      'Recommended: no leaks when it drops',
      name: 'alwaysOnVpnRecommended',
      desc: '',
      args: [],
    );
  }

  /// `Once enabled, the phone loses internet access whenever the VPN is not connected (for example, when your plan expires). You can turn it off in system settings at any time.`
  String get alwaysOnVpnIntroConnected {
    return Intl.message(
      'Once enabled, the phone loses internet access whenever the VPN is not connected (for example, when your plan expires). You can turn it off in system settings at any time.',
      name: 'alwaysOnVpnIntroConnected',
      desc: '',
      args: [],
    );
  }

  /// `Google also estimates location from nearby Wi-Fi and cell towers, which a proxy cannot hide. If that concerns you, turn off “Google location accuracy” in system settings.`
  String get alwaysOnVpnIntroLocation {
    return Intl.message(
      'Google also estimates location from nearby Wi-Fi and cell towers, which a proxy cannot hide. If that concerns you, turn off “Google location accuracy” in system settings.',
      name: 'alwaysOnVpnIntroLocation',
      desc: '',
      args: [],
    );
  }

  /// `Open system settings`
  String get alwaysOnVpnGoToSettings {
    return Intl.message(
      'Open system settings',
      name: 'alwaysOnVpnGoToSettings',
      desc: '',
      args: [],
    );
  }

  /// `Already up to date`
  String get alreadyLatest {
    return Intl.message(
      'Already up to date',
      name: 'alreadyLatest',
      desc: '',
      args: [],
    );
  }

  /// `Last backup`
  String get lastBackupTime {
    return Intl.message(
      'Last backup',
      name: 'lastBackupTime',
      desc: '',
      args: [],
    );
  }

  /// `Auto route`
  String get autoRoute {
    return Intl.message('Auto route', name: 'autoRoute', desc: '', args: []);
  }

  /// `Available {available}/{total}`
  String proxyAvailability(Object available, Object total) {
    return Intl.message(
      'Available $available/$total',
      name: 'proxyAvailability',
      desc: '',
      args: [available, total],
    );
  }

  /// `Background residential check`
  String get backgroundResidentialCheck {
    return Intl.message(
      'Background residential check',
      name: 'backgroundResidentialCheck',
      desc: '',
      args: [],
    );
  }

  /// `Check the current residential exit every 10 minutes in the background. Uses a small amount of residential data.`
  String get backgroundResidentialCheckDescription {
    return Intl.message(
      'Check the current residential exit every 10 minutes in the background. Uses a small amount of residential data.',
      name: 'backgroundResidentialCheckDescription',
      desc: '',
      args: [],
    );
  }

  /// `IPv6`
  String get diagnosticsIpv6 {
    return Intl.message('IPv6', name: 'diagnosticsIpv6', desc: '', args: []);
  }

  /// `IPv6 traffic is being checked.`
  String get diagnosticsIpv6Checking {
    return Intl.message(
      'IPv6 traffic is being checked.',
      name: 'diagnosticsIpv6Checking',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 network information is unavailable.`
  String get diagnosticsIpv6Unavailable {
    return Intl.message(
      'IPv6 network information is unavailable.',
      name: 'diagnosticsIpv6Unavailable',
      desc: '',
      args: [],
    );
  }

  /// `This device has no IPv6 network.`
  String get diagnosticsIpv6NoNetwork {
    return Intl.message(
      'This device has no IPv6 network.',
      name: 'diagnosticsIpv6NoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 traffic is taken over by Tianji Cloud and follows the route.`
  String get diagnosticsIpv6Routed {
    return Intl.message(
      'IPv6 traffic is taken over by Tianji Cloud and follows the route.',
      name: 'diagnosticsIpv6Routed',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 traffic is taken over by Tianji Cloud; the core has disabled IPv6, so nothing is sent out.`
  String get diagnosticsIpv6Blocked {
    return Intl.message(
      'IPv6 traffic is taken over by Tianji Cloud; the core has disabled IPv6, so nothing is sent out.',
      name: 'diagnosticsIpv6Blocked',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy does not capture every app, so IPv6 may go direct. Enable the virtual network adapter.`
  String get diagnosticsIpv6ProxyOnly {
    return Intl.message(
      'The system proxy does not capture every app, so IPv6 may go direct. Enable the virtual network adapter.',
      name: 'diagnosticsIpv6ProxyOnly',
      desc: '',
      args: [],
    );
  }

  /// `Enable virtual network adapter`
  String get diagnosticsEnableTun {
    return Intl.message(
      'Enable virtual network adapter',
      name: 'diagnosticsEnableTun',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 is not taken over by Tianji Cloud and may connect directly.`
  String get diagnosticsIpv6Direct {
    return Intl.message(
      'IPv6 is not taken over by Tianji Cloud and may connect directly.',
      name: 'diagnosticsIpv6Direct',
      desc: '',
      args: [],
    );
  }

  /// `The VPN is not taking over IPv6. Turn on IPv6 in Network settings, then reconnect.`
  String get diagnosticsIpv6VpnNotRouted {
    return Intl.message(
      'The VPN is not taking over IPv6. Turn on IPv6 in Network settings, then reconnect.',
      name: 'diagnosticsIpv6VpnNotRouted',
      desc: '',
      args: [],
    );
  }

  /// `The Tianji Cloud VPN is off, so IPv6 may connect directly. Connect the VPN first.`
  String get diagnosticsIpv6VpnOff {
    return Intl.message(
      'The Tianji Cloud VPN is off, so IPv6 may connect directly. Connect the VPN first.',
      name: 'diagnosticsIpv6VpnOff',
      desc: '',
      args: [],
    );
  }

  /// `Drag to reorder cards. Connection and outbound mode stay at the top.`
  String get businessDashboardEditorHint {
    return Intl.message(
      'Drag to reorder cards. Connection and outbound mode stay at the top.',
      name: 'businessDashboardEditorHint',
      desc: '',
      args: [],
    );
  }

  /// `Select an item to edit its settings here.`
  String get customEditorPanelEmpty {
    return Intl.message(
      'Select an item to edit its settings here.',
      name: 'customEditorPanelEmpty',
      desc: '',
      args: [],
    );
  }

  /// `After switching, groups that need the proxy leave through the chosen residential line right away and connections briefly reconnect; mainland and direct traffic still follow the subscription. Some destinations may use a server-side substitute exit.`
  String get residentialPageExplanation {
    return Intl.message(
      'After switching, groups that need the proxy leave through the chosen residential line right away and connections briefly reconnect; mainland and direct traffic still follow the subscription. Some destinations may use a server-side substitute exit.',
      name: 'residentialPageExplanation',
      desc: '',
      args: [],
    );
  }

  /// `Interface memory`
  String get interfaceMemory {
    return Intl.message(
      'Interface memory',
      name: 'interfaceMemory',
      desc: '',
      args: [],
    );
  }

  /// `Kernel memory`
  String get kernelMemory {
    return Intl.message(
      'Kernel memory',
      name: 'kernelMemory',
      desc: '',
      args: [],
    );
  }

  /// `Heap in use`
  String get heapInUse {
    return Intl.message('Heap in use', name: 'heapInUse', desc: '', args: []);
  }

  /// `Release cache`
  String get releaseCache {
    return Intl.message(
      'Release cache',
      name: 'releaseCache',
      desc: '',
      args: [],
    );
  }

  /// `Cache released`
  String get cacheReleased {
    return Intl.message(
      'Cache released',
      name: 'cacheReleased',
      desc: '',
      args: [],
    );
  }

  /// `Combined with interface memory`
  String get interfaceAndKernelCombined {
    return Intl.message(
      'Combined with interface memory',
      name: 'interfaceAndKernelCombined',
      desc: '',
      args: [],
    );
  }

  /// `Android runs the kernel in the same process, so this is combined memory.`
  String get androidSharedMemory {
    return Intl.message(
      'Android runs the kernel in the same process, so this is combined memory.',
      name: 'androidSharedMemory',
      desc: '',
      args: [],
    );
  }

  /// `Route result`
  String get dnsRouteResult {
    return Intl.message(
      'Route result',
      name: 'dnsRouteResult',
      desc: '',
      args: [],
    );
  }

  /// `Domestic direct`
  String get dnsRouteDirect {
    return Intl.message(
      'Domestic direct',
      name: 'dnsRouteDirect',
      desc: '',
      args: [],
    );
  }

  /// `Blocked`
  String get dnsRouteRejected {
    return Intl.message(
      'Blocked',
      name: 'dnsRouteRejected',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get dnsRouteProxy {
    return Intl.message('Proxy', name: 'dnsRouteProxy', desc: '', args: []);
  }

  /// `Matched rule`
  String get matchedRule {
    return Intl.message(
      'Matched rule',
      name: 'matchedRule',
      desc: '',
      args: [],
    );
  }

  /// `Subscription User-Agent`
  String get subscriptionUserAgent {
    return Intl.message(
      'Subscription User-Agent',
      name: 'subscriptionUserAgent',
      desc: '',
      args: [],
    );
  }

  /// `Default (Tianji Cloud)`
  String get defaultTianjiUserAgent {
    return Intl.message(
      'Default (Tianji Cloud)',
      name: 'defaultTianjiUserAgent',
      desc: '',
      args: [],
    );
  }

  /// `Mihomo compatible`
  String get mihomoCompatibleUserAgent {
    return Intl.message(
      'Mihomo compatible',
      name: 'mihomoCompatibleUserAgent',
      desc: '',
      args: [],
    );
  }

  /// `Core failed to start`
  String get coreStartupFailure {
    return Intl.message(
      'Core failed to start',
      name: 'coreStartupFailure',
      desc: '',
      args: [],
    );
  }

  /// `Choose an available port`
  String get autoChangePort {
    return Intl.message(
      'Choose an available port',
      name: 'autoChangePort',
      desc: '',
      args: [],
    );
  }

  /// `Export support report`
  String get exportSupportReport {
    return Intl.message(
      'Export support report',
      name: 'exportSupportReport',
      desc: '',
      args: [],
    );
  }

  /// `Update failed, using old version`
  String get providerUpdateFailedUsingOld {
    return Intl.message(
      'Update failed, using old version',
      name: 'providerUpdateFailedUsingOld',
      desc: '',
      args: [],
    );
  }

  /// `Contact support`
  String get businessContactSupport {
    return Intl.message(
      'Contact support',
      name: 'businessContactSupport',
      desc: '',
      args: [],
    );
  }

  /// `Update required`
  String get remoteUpdateRequiredTitle {
    return Intl.message(
      'Update required',
      name: 'remoteUpdateRequiredTitle',
      desc: '',
      args: [],
    );
  }

  /// `This version is too old. Please update to continue.`
  String get remoteUpdateRequiredMessage {
    return Intl.message(
      'This version is too old. Please update to continue.',
      name: 'remoteUpdateRequiredMessage',
      desc: '',
      args: [],
    );
  }

  /// `Telegram support`
  String get remoteTelegramSupport {
    return Intl.message(
      'Telegram support',
      name: 'remoteTelegramSupport',
      desc: '',
      args: [],
    );
  }

  /// `Service`
  String get service {
    return Intl.message('Service', name: 'service', desc: '', args: []);
  }

  /// `Restart service`
  String get restartService {
    return Intl.message(
      'Restart service',
      name: 'restartService',
      desc: '',
      args: [],
    );
  }

  /// `Local proxy port`
  String get localProxyPort {
    return Intl.message(
      'Local proxy port',
      name: 'localProxyPort',
      desc: '',
      args: [],
    );
  }

  /// `Service memory`
  String get serviceMemory {
    return Intl.message(
      'Service memory',
      name: 'serviceMemory',
      desc: '',
      args: [],
    );
  }

  /// `DNS server`
  String get dnsResolver {
    return Intl.message('DNS server', name: 'dnsResolver', desc: '', args: []);
  }

  /// `Results`
  String get dnsAnswerResults {
    return Intl.message(
      'Results',
      name: 'dnsAnswerResults',
      desc: '',
      args: [],
    );
  }

  /// `IPv4`
  String get dnsIpv4 {
    return Intl.message('IPv4', name: 'dnsIpv4', desc: '', args: []);
  }

  /// `IPv6`
  String get dnsIpv6 {
    return Intl.message('IPv6', name: 'dnsIpv6', desc: '', args: []);
  }

  /// `Name resolved`
  String get dnsResponseSuccess {
    return Intl.message(
      'Name resolved',
      name: 'dnsResponseSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Domain not found`
  String get dnsResponseDomainMissing {
    return Intl.message(
      'Domain not found',
      name: 'dnsResponseDomainMissing',
      desc: '',
      args: [],
    );
  }

  /// `Server refused`
  String get dnsResponseRefused {
    return Intl.message(
      'Server refused',
      name: 'dnsResponseRefused',
      desc: '',
      args: [],
    );
  }

  /// `Server error`
  String get dnsResponseServerError {
    return Intl.message(
      'Server error',
      name: 'dnsResponseServerError',
      desc: '',
      args: [],
    );
  }

  /// `Automatic selection`
  String get groupTypeAutomatic {
    return Intl.message(
      'Automatic selection',
      name: 'groupTypeAutomatic',
      desc: '',
      args: [],
    );
  }

  /// `Manual selection`
  String get groupTypeManual {
    return Intl.message(
      'Manual selection',
      name: 'groupTypeManual',
      desc: '',
      args: [],
    );
  }

  /// `Failover`
  String get groupTypeFallback {
    return Intl.message(
      'Failover',
      name: 'groupTypeFallback',
      desc: '',
      args: [],
    );
  }

  /// `Load balancing`
  String get groupTypeLoadBalance {
    return Intl.message(
      'Load balancing',
      name: 'groupTypeLoadBalance',
      desc: '',
      args: [],
    );
  }

  /// `Online subscription`
  String get providerOnlineSubscription {
    return Intl.message(
      'Online subscription',
      name: 'providerOnlineSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Local file`
  String get providerLocalFile {
    return Intl.message(
      'Local file',
      name: 'providerLocalFile',
      desc: '',
      args: [],
    );
  }

  /// `Built in`
  String get providerBuiltIn {
    return Intl.message(
      'Built in',
      name: 'providerBuiltIn',
      desc: '',
      args: [],
    );
  }

  /// `Service is running`
  String get diagnosticsServiceCheck {
    return Intl.message(
      'Service is running',
      name: 'diagnosticsServiceCheck',
      desc: '',
      args: [],
    );
  }

  /// `Subscription is available`
  String get diagnosticsSubscriptionCheck {
    return Intl.message(
      'Subscription is available',
      name: 'diagnosticsSubscriptionCheck',
      desc: '',
      args: [],
    );
  }

  /// `Line matches your choice`
  String get diagnosticsLineCheck {
    return Intl.message(
      'Line matches your choice',
      name: 'diagnosticsLineCheck',
      desc: '',
      args: [],
    );
  }

  /// `Can websites open`
  String get diagnosticsWebsiteCheck {
    return Intl.message(
      'Can websites open',
      name: 'diagnosticsWebsiteCheck',
      desc: '',
      args: [],
    );
  }

  /// `Restart the service and try again.`
  String get diagnosticsRestartService {
    return Intl.message(
      'Restart the service and try again.',
      name: 'diagnosticsRestartService',
      desc: '',
      args: [],
    );
  }

  /// `Bind this device first.`
  String get diagnosticsImportSubscription {
    return Intl.message(
      'Bind this device first.',
      name: 'diagnosticsImportSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Check the selected line and try again.`
  String get diagnosticsCheckLine {
    return Intl.message(
      'Check the selected line and try again.',
      name: 'diagnosticsCheckLine',
      desc: '',
      args: [],
    );
  }

  /// `Check your connection and selected line, then retry.`
  String get diagnosticsCheckConnection {
    return Intl.message(
      'Check your connection and selected line, then retry.',
      name: 'diagnosticsCheckConnection',
      desc: '',
      args: [],
    );
  }

  /// `Run in the background after signing in`
  String get macosBusinessAutoLaunchDesc {
    return Intl.message(
      'Run in the background after signing in',
      name: 'macosBusinessAutoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `The menu bar icon always shows connection status`
  String get macosBusinessMinimizeDesc {
    return Intl.message(
      'The menu bar icon always shows connection status',
      name: 'macosBusinessMinimizeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize to menu bar`
  String get macosBusinessMinimizeToMenuBar {
    return Intl.message(
      'Minimize to menu bar',
      name: 'macosBusinessMinimizeToMenuBar',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get menuConnect {
    return Intl.message('Connect', name: 'menuConnect', desc: '', args: []);
  }

  /// `Disconnect`
  String get menuDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'menuDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Window`
  String get menuWindow {
    return Intl.message('Window', name: 'menuWindow', desc: '', args: []);
  }

  /// `Help`
  String get menuHelp {
    return Intl.message('Help', name: 'menuHelp', desc: '', args: []);
  }

  /// `Contact Support`
  String get menuContactSupport {
    return Intl.message(
      'Contact Support',
      name: 'menuContactSupport',
      desc: '',
      args: [],
    );
  }

  /// `Recheck exit`
  String get menuRecheckExit {
    return Intl.message(
      'Recheck exit',
      name: 'menuRecheckExit',
      desc: '',
      args: [],
    );
  }

  /// `Profile imported`
  String get profileImportSuccess {
    return Intl.message(
      'Profile imported',
      name: 'profileImportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `This subscription already exists and was updated`
  String get profileAlreadyExistsUpdated {
    return Intl.message(
      'This subscription already exists and was updated',
      name: 'profileAlreadyExistsUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Imported {success} profile(s), updated {updated}, failed {failed}. First failure: {reason}`
  String profileBatchImportSummary(
    Object success,
    Object updated,
    Object failed,
    Object reason,
  ) {
    return Intl.message(
      'Imported $success profile(s), updated $updated, failed $failed. First failure: $reason',
      name: 'profileBatchImportSummary',
      desc: '',
      args: [success, updated, failed, reason],
    );
  }

  /// `There are {count} unreadable profiles; they were skipped.`
  String unreadableProfileRows(Object count) {
    return Intl.message(
      'There are $count unreadable profiles; they were skipped.',
      name: 'unreadableProfileRows',
      desc: '',
      args: [count],
    );
  }

  /// `Me`
  String get businessMine {
    return Intl.message('Me', name: 'businessMine', desc: '', args: []);
  }

  /// `Account`
  String get businessAccount {
    return Intl.message('Account', name: 'businessAccount', desc: '', args: []);
  }

  /// `Activity`
  String get businessActivity {
    return Intl.message(
      'Activity',
      name: 'businessActivity',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get businessStatusActive {
    return Intl.message(
      'Active',
      name: 'businessStatusActive',
      desc: '',
      args: [],
    );
  }

  /// `Expiring soon`
  String get businessStatusExpiringSoon {
    return Intl.message(
      'Expiring soon',
      name: 'businessStatusExpiringSoon',
      desc: '',
      args: [],
    );
  }

  /// `No device bound yet`
  String get businessNoSubscription {
    return Intl.message(
      'No device bound yet',
      name: 'businessNoSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Your plan, days left and traffic will appear here once bound.`
  String get businessUnboundDescription {
    return Intl.message(
      'Your plan, days left and traffic will appear here once bound.',
      name: 'businessUnboundDescription',
      desc: '',
      args: [],
    );
  }

  /// `Plan expired. Restores right after renewal.`
  String get businessExpiredNotice {
    return Intl.message(
      'Plan expired. Restores right after renewal.',
      name: 'businessExpiredNotice',
      desc: '',
      args: [],
    );
  }

  /// `Delete the current subscription?`
  String get businessDeleteSubscriptionConfirm {
    return Intl.message(
      'Delete the current subscription?',
      name: 'businessDeleteSubscriptionConfirm',
      desc: '',
      args: [],
    );
  }

  /// `{quota} / month`
  String businessTrafficPerMonth(String quota) {
    return Intl.message(
      '$quota / month',
      name: 'businessTrafficPerMonth',
      desc: '',
      args: [quota],
    );
  }

  /// `Every {hours} h`
  String businessEveryHours(int hours) {
    return Intl.message(
      'Every $hours h',
      name: 'businessEveryHours',
      desc: '',
      args: [hours],
    );
  }

  /// `{count, plural, =1{1 configuration} other{{count} configurations}}`
  String businessConfigCount(int count) {
    return Intl.plural(
      count,
      one: '1 configuration',
      other: '$count configurations',
      name: 'businessConfigCount',
      desc: '',
      args: [count],
    );
  }

  /// `Remaining`
  String get businessRemainingLabel {
    return Intl.message(
      'Remaining',
      name: 'businessRemainingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Expiry date`
  String get businessExpiryDateLabel {
    return Intl.message(
      'Expiry date',
      name: 'businessExpiryDateLabel',
      desc: '',
      args: [],
    );
  }

  /// `Total {quota}`
  String businessTrafficTotal(String quota) {
    return Intl.message(
      'Total $quota',
      name: 'businessTrafficTotal',
      desc: '',
      args: [quota],
    );
  }

  /// `Live connections will appear here after you connect.`
  String get businessActivityConnectionsEmpty {
    return Intl.message(
      'Live connections will appear here after you connect.',
      name: 'businessActivityConnectionsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Residential exit mode`
  String get businessResidentialModeTitle {
    return Intl.message(
      'Residential exit mode',
      name: 'businessResidentialModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch to {name}?`
  String businessSwitchConfirmTitle(String name) {
    return Intl.message(
      'Switch to $name?',
      name: 'businessSwitchConfirmTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Connections that use the proxy briefly reconnect after switching.`
  String get businessSwitchConfirmBody {
    return Intl.message(
      'Connections that use the proxy briefly reconnect after switching.',
      name: 'businessSwitchConfirmBody',
      desc: '',
      args: [],
    );
  }

  /// `Anonymous usage statistics`
  String get healthTelemetryTitle {
    return Intl.message(
      'Anonymous usage statistics',
      name: 'healthTelemetryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Help Tianji Cloud find unstable lines. Only line success rates and latency are uploaded, never browsing records or IP addresses.`
  String get healthTelemetryDescription {
    return Intl.message(
      'Help Tianji Cloud find unstable lines. Only line success rates and latency are uploaded, never browsing records or IP addresses.',
      name: 'healthTelemetryDescription',
      desc: '',
      args: [],
    );
  }

  /// `Upload logs to support`
  String get logUploadAction {
    return Intl.message(
      'Upload logs to support',
      name: 'logUploadAction',
      desc: '',
      args: [],
    );
  }

  /// `Upload logs to support`
  String get logUploadSheetTitle {
    return Intl.message(
      'Upload logs to support',
      name: 'logUploadSheetTitle',
      desc: '',
      args: [],
    );
  }

  /// `URLs and IP addresses are removed before upload.`
  String get logUploadPrivacyNote {
    return Intl.message(
      'URLs and IP addresses are removed before upload.',
      name: 'logUploadPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `Describe the problem (optional, 500 characters max)`
  String get logUploadNoteLabel {
    return Intl.message(
      'Describe the problem (optional, 500 characters max)',
      name: 'logUploadNoteLabel',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get logUploadSubmit {
    return Intl.message('Upload', name: 'logUploadSubmit', desc: '', args: []);
  }

  /// `Logs uploaded`
  String get logUploadSuccess {
    return Intl.message(
      'Logs uploaded',
      name: 'logUploadSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Send this number to support`
  String get logUploadCodeHint {
    return Intl.message(
      'Send this number to support',
      name: 'logUploadCodeHint',
      desc: '',
      args: [],
    );
  }

  /// `Copy`
  String get logUploadCopyCode {
    return Intl.message('Copy', name: 'logUploadCopyCode', desc: '', args: []);
  }

  /// `Copied`
  String get logUploadCopied {
    return Intl.message('Copied', name: 'logUploadCopied', desc: '', args: []);
  }

  /// `Upload failed: {reason}`
  String logUploadFailed(Object reason) {
    return Intl.message(
      'Upload failed: $reason',
      name: 'logUploadFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `The regular line is unreachable on this network, so the app switched to the IP line.`
  String get ipNodesSwitchedNotice {
    return Intl.message(
      'The regular line is unreachable on this network, so the app switched to the IP line.',
      name: 'ipNodesSwitchedNotice',
      desc: '',
      args: [],
    );
  }

  /// `Line`
  String get tianjiLineTitle {
    return Intl.message('Line', name: 'tianjiLineTitle', desc: '', args: []);
  }

  /// `Current line`
  String get tianjiCurrentLine {
    return Intl.message(
      'Current line',
      name: 'tianjiCurrentLine',
      desc: '',
      args: [],
    );
  }

  /// `Regular line`
  String get tianjiLineRegular {
    return Intl.message(
      'Regular line',
      name: 'tianjiLineRegular',
      desc: '',
      args: [],
    );
  }

  /// `IP line · {region}`
  String tianjiLineIp(Object region) {
    return Intl.message(
      'IP line · $region',
      name: 'tianjiLineIp',
      desc: '',
      args: [region],
    );
  }

  /// `Switch to regular line`
  String get tianjiSwitchToRegularLine {
    return Intl.message(
      'Switch to regular line',
      name: 'tianjiSwitchToRegularLine',
      desc: '',
      args: [],
    );
  }

  /// `Subscription update failed: none of the line entries can be reached right now`
  String get subscriptionAllEntriesFailed {
    return Intl.message(
      'Subscription update failed: none of the line entries can be reached right now',
      name: 'subscriptionAllEntriesFailed',
      desc: '',
      args: [],
    );
  }

  /// `Feedback & suggestions`
  String get feedbackTitle {
    return Intl.message(
      'Feedback & suggestions',
      name: 'feedbackTitle',
      desc: '',
      args: [],
    );
  }

  /// `Type`
  String get feedbackType {
    return Intl.message('Type', name: 'feedbackType', desc: '', args: []);
  }

  /// `Something's wrong`
  String get feedbackIssue {
    return Intl.message(
      'Something\'s wrong',
      name: 'feedbackIssue',
      desc: '',
      args: [],
    );
  }

  /// `Feature suggestion`
  String get feedbackIdea {
    return Intl.message(
      'Feature suggestion',
      name: 'feedbackIdea',
      desc: '',
      args: [],
    );
  }

  /// `Details`
  String get feedbackContent {
    return Intl.message('Details', name: 'feedbackContent', desc: '', args: []);
  }

  /// `Describe the problem or the feature you would like to see`
  String get feedbackContentHint {
    return Intl.message(
      'Describe the problem or the feature you would like to see',
      name: 'feedbackContentHint',
      desc: '',
      args: [],
    );
  }

  /// `Also upload logs`
  String get feedbackUploadLogs {
    return Intl.message(
      'Also upload logs',
      name: 'feedbackUploadLogs',
      desc: '',
      args: [],
    );
  }

  /// `Logs help us find the cause`
  String get feedbackUploadLogsDesc {
    return Intl.message(
      'Logs help us find the cause',
      name: 'feedbackUploadLogsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get feedbackSubmit {
    return Intl.message('Submit', name: 'feedbackSubmit', desc: '', args: []);
  }

  /// `Received. We'll get back to you soon.`
  String get feedbackSuccess {
    return Intl.message(
      'Received. We\'ll get back to you soon.',
      name: 'feedbackSuccess',
      desc: '',
      args: [],
    );
  }

  /// `View reply`
  String get feedbackViewReply {
    return Intl.message(
      'View reply',
      name: 'feedbackViewReply',
      desc: '',
      args: [],
    );
  }

  /// `Too many submissions. Try again later.`
  String get feedbackTooFrequent {
    return Intl.message(
      'Too many submissions. Try again later.',
      name: 'feedbackTooFrequent',
      desc: '',
      args: [],
    );
  }

  /// `Too many submissions. Try again in about {minutes} minutes.`
  String feedbackTooFrequentMinutes(Object minutes) {
    return Intl.message(
      'Too many submissions. Try again in about $minutes minutes.',
      name: 'feedbackTooFrequentMinutes',
      desc: '',
      args: [minutes],
    );
  }

  /// `Can't submit right now. Try again later.`
  String get feedbackUnavailable {
    return Intl.message(
      'Can\'t submit right now. Try again later.',
      name: 'feedbackUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Enter your feedback.`
  String get feedbackTextRequired {
    return Intl.message(
      'Enter your feedback.',
      name: 'feedbackTextRequired',
      desc: '',
      args: [],
    );
  }

  /// `The text is invalid or too long. Please adjust it and try again.`
  String get feedbackTextInvalid {
    return Intl.message(
      'The text is invalid or too long. Please adjust it and try again.',
      name: 'feedbackTextInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't submit. Try again later.`
  String get feedbackSubmitFailed {
    return Intl.message(
      'Couldn\'t submit. Try again later.',
      name: 'feedbackSubmitFailed',
      desc: '',
      args: [],
    );
  }

  /// `Upload logs and contact support`
  String get logUploadFeedbackSubmit {
    return Intl.message(
      'Upload logs and contact support',
      name: 'logUploadFeedbackSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Log upload history`
  String get logUploadRecords {
    return Intl.message(
      'Log upload history',
      name: 'logUploadRecords',
      desc: '',
      args: [],
    );
  }

  /// `Send the code to support and they can find the matching logs. Tap a row to copy it.`
  String get logRecordsDescription {
    return Intl.message(
      'Send the code to support and they can find the matching logs. Tap a row to copy it.',
      name: 'logRecordsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Send the log code to support. You can also find it later under Settings → Log upload history or in the web panel under My devices.`
  String get logUploadCodeGuidance {
    return Intl.message(
      'Send the log code to support. You can also find it later under Settings → Log upload history or in the web panel under My devices.',
      name: 'logUploadCodeGuidance',
      desc: '',
      args: [],
    );
  }

  /// `Send this code to support. The upload removed URLs and IPs.`
  String get logUploadDoneNote {
    return Intl.message(
      'Send this code to support. The upload removed URLs and IPs.',
      name: 'logUploadDoneNote',
      desc: '',
      args: [],
    );
  }

  /// `Contact support`
  String get logUploadContactSupport {
    return Intl.message(
      'Contact support',
      name: 'logUploadContactSupport',
      desc: '',
      args: [],
    );
  }

  /// `No logs uploaded yet`
  String get logRecordsEmpty {
    return Intl.message(
      'No logs uploaded yet',
      name: 'logRecordsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Temporarily unavailable`
  String get logRecordsUnavailable {
    return Intl.message(
      'Temporarily unavailable',
      name: 'logRecordsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Export to file`
  String get logUploadExportFallback {
    return Intl.message(
      'Export to file',
      name: 'logUploadExportFallback',
      desc: '',
      args: [],
    );
  }

  /// `Select a Tianji Cloud subscription first.`
  String get logUploadNoSubscription {
    return Intl.message(
      'Select a Tianji Cloud subscription first.',
      name: 'logUploadNoSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Support requested your logs`
  String get logRequestTitle {
    return Intl.message(
      'Support requested your logs',
      name: 'logRequestTitle',
      desc: '',
      args: [],
    );
  }

  /// `Support would like to view your logs: {reason}`
  String logRequestReason(Object reason) {
    return Intl.message(
      'Support would like to view your logs: $reason',
      name: 'logRequestReason',
      desc: '',
      args: [reason],
    );
  }

  /// `Agree and upload`
  String get logRequestAgree {
    return Intl.message(
      'Agree and upload',
      name: 'logRequestAgree',
      desc: '',
      args: [],
    );
  }

  /// `Not now`
  String get logRequestDecline {
    return Intl.message(
      'Not now',
      name: 'logRequestDecline',
      desc: '',
      args: [],
    );
  }

  /// `VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.`
  String get vpnPermissionNotGranted {
    return Intl.message(
      'VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.',
      name: 'vpnPermissionNotGranted',
      desc: '',
      args: [],
    );
  }

  /// `The VPN service could not start.`
  String get vpnServiceStartFailed {
    return Intl.message(
      'The VPN service could not start.',
      name: 'vpnServiceStartFailed',
      desc: '',
      args: [],
    );
  }

  /// `Core stopped`
  String get coreStopped {
    return Intl.message(
      'Core stopped',
      name: 'coreStopped',
      desc: '',
      args: [],
    );
  }

  /// `The app lost its connection to the core`
  String get coreStoppedDesc {
    return Intl.message(
      'The app lost its connection to the core',
      name: 'coreStoppedDesc',
      desc: '',
      args: [],
    );
  }

  /// `The app lost its connection to the core: {reason}`
  String coreStoppedWithReason(Object reason) {
    return Intl.message(
      'The app lost its connection to the core: $reason',
      name: 'coreStoppedWithReason',
      desc: '',
      args: [reason],
    );
  }

  /// `Strict leak protection`
  String get antiLeakMode {
    return Intl.message(
      'Strict leak protection',
      name: 'antiLeakMode',
      desc: '',
      args: [],
    );
  }

  /// `Locks Fake-IP rule DNS, strict routing, IPv6 block, and drops WebRTC STUN, QUIC, and DoT bypasses to prevent IP and location leaks.`
  String get antiLeakModeDesc {
    return Intl.message(
      'Locks Fake-IP rule DNS, strict routing, IPv6 block, and drops WebRTC STUN, QUIC, and DoT bypasses to prevent IP and location leaks.',
      name: 'antiLeakModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Note: Proxies cannot alter in-browser JavaScript, Canvas, or WebGL fingerprints; pair with browser settings for full fingerprint isolation.`
  String get antiLeakModeBoundaryNote {
    return Intl.message(
      'Note: Proxies cannot alter in-browser JavaScript, Canvas, or WebGL fingerprints; pair with browser settings for full fingerprint isolation.',
      name: 'antiLeakModeBoundaryNote',
      desc: '',
      args: [],
    );
  }

  /// `Choose app or executable file`
  String get appProxyAddFromFile {
    return Intl.message(
      'Choose app or executable file',
      name: 'appProxyAddFromFile',
      desc: '',
      args: [],
    );
  }

  /// `Enter process name manually`
  String get appProxyAddManual {
    return Intl.message(
      'Enter process name manually',
      name: 'appProxyAddManual',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Cursor.exe, ChatGPT*, or */Cursor.app/*`
  String get appProxyManualHint {
    return Intl.message(
      'e.g. Cursor.exe, ChatGPT*, or */Cursor.app/*',
      name: 'appProxyManualHint',
      desc: '',
      args: [],
    );
  }

  /// `Added`
  String get appProxyAddedBadge {
    return Intl.message(
      'Added',
      name: 'appProxyAddedBadge',
      desc: '',
      args: [],
    );
  }

  /// `Enable the virtual adapter & grant permission`
  String get appProxyTunPromptTitle {
    return Intl.message(
      'Enable the virtual adapter & grant permission',
      name: 'appProxyTunPromptTitle',
      desc: '',
      args: [],
    );
  }

  /// `Many desktop AI apps ignore the system proxy. Turning on App Forced Proxy requires the virtual adapter to take over traffic. Please approve the administrator/system permission prompt next so selected apps can route through the proxy.`
  String get appProxyTunPromptMessage {
    return Intl.message(
      'Many desktop AI apps ignore the system proxy. Turning on App Forced Proxy requires the virtual adapter to take over traffic. Please approve the administrator/system permission prompt next so selected apps can route through the proxy.',
      name: 'appProxyTunPromptMessage',
      desc: '',
      args: [],
    );
  }

  /// `Enable & authorize`
  String get appProxyTunPromptConfirm {
    return Intl.message(
      'Enable & authorize',
      name: 'appProxyTunPromptConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Process or path pattern`
  String get appProxyPatternLabel {
    return Intl.message(
      'Process or path pattern',
      name: 'appProxyPatternLabel',
      desc: '',
      args: [],
    );
  }

  /// `Reorder groups`
  String get businessLineGroupOrder {
    return Intl.message(
      'Reorder groups',
      name: 'businessLineGroupOrder',
      desc: '',
      args: [],
    );
  }

  /// `Drag handles to customize the order of top group tabs.`
  String get businessLineGroupOrderHint {
    return Intl.message(
      'Drag handles to customize the order of top group tabs.',
      name: 'businessLineGroupOrderHint',
      desc: '',
      args: [],
    );
  }

  /// `{count} exits`
  String appProxyRouteMultiCount(int count) {
    return Intl.message(
      '$count exits',
      name: 'appProxyRouteMultiCount',
      desc: '',
      args: [count],
    );
  }

  /// `Display layout`
  String get businessLineLayoutTitle {
    return Intl.message(
      'Display layout',
      name: 'businessLineLayoutTitle',
      desc: '',
      args: [],
    );
  }

  /// `Found {count} lines across all groups`
  String businessSearchResultCount(Object count) {
    return Intl.message(
      'Found $count lines across all groups',
      name: 'businessSearchResultCount',
      desc: '',
      args: [count],
    );
  }

  /// `Only lines matching a name or region are shown`
  String get businessSearchFilterHint {
    return Intl.message(
      'Only lines matching a name or region are shown',
      name: 'businessSearchFilterHint',
      desc: '',
      args: [],
    );
  }

  /// `Try another keyword, such as a region or a line name`
  String get businessSearchNoMatchHint {
    return Intl.message(
      'Try another keyword, such as a region or a line name',
      name: 'businessSearchNoMatchHint',
      desc: '',
      args: [],
    );
  }

  /// `Esc to close`
  String get businessSearchEscClose {
    return Intl.message(
      'Esc to close',
      name: 'businessSearchEscClose',
      desc: '',
      args: [],
    );
  }

  /// `Columns per row`
  String get businessLineColumnsTitle {
    return Intl.message(
      'Columns per row',
      name: 'businessLineColumnsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Auto`
  String get businessLineColumnsAuto {
    return Intl.message(
      'Auto',
      name: 'businessLineColumnsAuto',
      desc: '',
      args: [],
    );
  }

  /// `1 column`
  String get businessLineColumnsOne {
    return Intl.message(
      '1 column',
      name: 'businessLineColumnsOne',
      desc: '',
      args: [],
    );
  }

  /// `2 columns`
  String get businessLineColumnsTwo {
    return Intl.message(
      '2 columns',
      name: 'businessLineColumnsTwo',
      desc: '',
      args: [],
    );
  }

  /// `3 columns`
  String get businessLineColumnsThree {
    return Intl.message(
      '3 columns',
      name: 'businessLineColumnsThree',
      desc: '',
      args: [],
    );
  }

  /// `Proxy connection`
  String get proxyConnectionTitle {
    return Intl.message(
      'Proxy connection',
      name: 'proxyConnectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mobile traffic isn't going through Tianji Cloud`
  String get mobileTrafficNotProxiedTitle {
    return Intl.message(
      'Mobile traffic isn\'t going through Tianji Cloud',
      name: 'mobileTrafficNotProxiedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Turn on proxy to route mobile traffic`
  String get mobileTrafficNotProxiedDesc {
    return Intl.message(
      'Turn on proxy to route mobile traffic',
      name: 'mobileTrafficNotProxiedDesc',
      desc: '',
      args: [],
    );
  }

  /// `On · Device traffic routes through Tianji Cloud`
  String get proxyConnectionEnabledDesc {
    return Intl.message(
      'On · Device traffic routes through Tianji Cloud',
      name: 'proxyConnectionEnabledDesc',
      desc: '',
      args: [],
    );
  }

  /// `Off · Turn on to route device traffic through Tianji Cloud`
  String get proxyConnectionDisabledDesc {
    return Intl.message(
      'Off · Turn on to route device traffic through Tianji Cloud',
      name: 'proxyConnectionDisabledDesc',
      desc: '',
      args: [],
    );
  }

  /// `Dashboard cards`
  String get dashboardCardsTitle {
    return Intl.message(
      'Dashboard cards',
      name: 'dashboardCardsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reorder, add, or hide cards`
  String get adjustDashboardCardsDescription {
    return Intl.message(
      'Reorder, add, or hide cards',
      name: 'adjustDashboardCardsDescription',
      desc: '',
      args: [],
    );
  }

  /// `IPPure check`
  String get ipPureCheck {
    return Intl.message(
      'IPPure check',
      name: 'ipPureCheck',
      desc: '',
      args: [],
    );
  }

  /// `IPPure Purity`
  String get ipPureTitle {
    return Intl.message(
      'IPPure Purity',
      name: 'ipPureTitle',
      desc: '',
      args: [],
    );
  }

  /// `Risk score`
  String get ipPureFraudScore {
    return Intl.message(
      'Risk score',
      name: 'ipPureFraudScore',
      desc: '',
      args: [],
    );
  }

  /// `Low risk`
  String get ipPureRiskLow {
    return Intl.message('Low risk', name: 'ipPureRiskLow', desc: '', args: []);
  }

  /// `Medium risk`
  String get ipPureRiskMedium {
    return Intl.message(
      'Medium risk',
      name: 'ipPureRiskMedium',
      desc: '',
      args: [],
    );
  }

  /// `High risk`
  String get ipPureRiskHigh {
    return Intl.message(
      'High risk',
      name: 'ipPureRiskHigh',
      desc: '',
      args: [],
    );
  }

  /// `Broadcast IP`
  String get ipPureBroadcast {
    return Intl.message(
      'Broadcast IP',
      name: 'ipPureBroadcast',
      desc: '',
      args: [],
    );
  }

  /// `Native IP`
  String get ipPureNative {
    return Intl.message('Native IP', name: 'ipPureNative', desc: '', args: []);
  }

  /// `Open IPPure`
  String get ipPureOpenWeb {
    return Intl.message(
      'Open IPPure',
      name: 'ipPureOpenWeb',
      desc: '',
      args: [],
    );
  }

  /// `Could not reach IPPure through this node`
  String get ipPureFailed {
    return Intl.message(
      'Could not reach IPPure through this node',
      name: 'ipPureFailed',
      desc: '',
      args: [],
    );
  }

  /// `Only TianjiCloud subscriptions are supported`
  String get tianjiSubscriptionOnly {
    return Intl.message(
      'Only TianjiCloud subscriptions are supported',
      name: 'tianjiSubscriptionOnly',
      desc: '',
      args: [],
    );
  }

  /// `Tianji Cloud Backup`
  String get cloudBackupTitle {
    return Intl.message(
      'Tianji Cloud Backup',
      name: 'cloudBackupTitle',
      desc: '',
      args: [],
    );
  }

  /// `Back up now`
  String get cloudBackupNow {
    return Intl.message(
      'Back up now',
      name: 'cloudBackupNow',
      desc: '',
      args: [],
    );
  }

  /// `Restore from cloud`
  String get cloudRestoreNow {
    return Intl.message(
      'Restore from cloud',
      name: 'cloudRestoreNow',
      desc: '',
      args: [],
    );
  }

  /// `Settings and preferences sync automatically to Tianji Cloud. Subscription links and keys are never uploaded.`
  String get cloudBackupAutoDesc {
    return Intl.message(
      'Settings and preferences sync automatically to Tianji Cloud. Subscription links and keys are never uploaded.',
      name: 'cloudBackupAutoDesc',
      desc: '',
      args: [],
    );
  }

  /// `No cloud backup found`
  String get cloudBackupNotFound {
    return Intl.message(
      'No cloud backup found',
      name: 'cloudBackupNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Newer backup exists in cloud`
  String get cloudBackupConflictTitle {
    return Intl.message(
      'Newer backup exists in cloud',
      name: 'cloudBackupConflictTitle',
      desc: '',
      args: [],
    );
  }

  /// `Another device uploaded a newer backup. Choose to overwrite the cloud backup or restore from cloud first.`
  String get cloudBackupConflictDesc {
    return Intl.message(
      'Another device uploaded a newer backup. Choose to overwrite the cloud backup or restore from cloud first.',
      name: 'cloudBackupConflictDesc',
      desc: '',
      args: [],
    );
  }

  /// `Overwrite cloud`
  String get cloudBackupOverwrite {
    return Intl.message(
      'Overwrite cloud',
      name: 'cloudBackupOverwrite',
      desc: '',
      args: [],
    );
  }

  /// `Restore first`
  String get cloudBackupRestoreFirst {
    return Intl.message(
      'Restore first',
      name: 'cloudBackupRestoreFirst',
      desc: '',
      args: [],
    );
  }

  /// `Backup time: {time}\nSource device: {platform} ({version})\n\nRestore these settings and preferences?`
  String cloudBackupRestorePreview(
    Object time,
    Object platform,
    Object version,
  ) {
    return Intl.message(
      'Backup time: $time\nSource device: $platform ($version)\n\nRestore these settings and preferences?',
      name: 'cloudBackupRestorePreview',
      desc: '',
      args: [time, platform, version],
    );
  }

  /// `Backup data exceeds the 256 KiB limit`
  String get cloudBackupTooLarge {
    return Intl.message(
      'Backup data exceeds the 256 KiB limit',
      name: 'cloudBackupTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Bind this device`
  String get bindDevice {
    return Intl.message(
      'Bind this device',
      name: 'bindDevice',
      desc: '',
      args: [],
    );
  }

  /// `Scan QR to bind`
  String get scanBindQr {
    return Intl.message(
      'Scan QR to bind',
      name: 'scanBindQr',
      desc: '',
      args: [],
    );
  }

  /// `Choose a QR code image`
  String get bindFromQrImage {
    return Intl.message(
      'Choose a QR code image',
      name: 'bindFromQrImage',
      desc: '',
      args: [],
    );
  }

  /// `Enter binding code`
  String get enterBindCode {
    return Intl.message(
      'Enter binding code',
      name: 'enterBindCode',
      desc: '',
      args: [],
    );
  }

  /// `e.g. ABCD-EFGH`
  String get bindCodeHint {
    return Intl.message(
      'e.g. ABCD-EFGH',
      name: 'bindCodeHint',
      desc: '',
      args: [],
    );
  }

  /// `Device bound successfully`
  String get bindDeviceSuccess {
    return Intl.message(
      'Device bound successfully',
      name: 'bindDeviceSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Invalid or expired binding code. Please get a new one in the panel.`
  String get bindCodeInvalidError {
    return Intl.message(
      'Invalid or expired binding code. Please get a new one in the panel.',
      name: 'bindCodeInvalidError',
      desc: '',
      args: [],
    );
  }

  /// `Device limit reached ({used} / {limit} used). Please unbind one in panel "My Devices" first.`
  String bindDeviceLimitError(Object used, Object limit) {
    return Intl.message(
      'Device limit reached ($used / $limit used). Please unbind one in panel "My Devices" first.',
      name: 'bindDeviceLimitError',
      desc: '',
      args: [used, limit],
    );
  }

  /// `Too many attempts. Please try again later.`
  String get bindRateLimitedError {
    return Intl.message(
      'Too many attempts. Please try again later.',
      name: 'bindRateLimitedError',
      desc: '',
      args: [],
    );
  }

  /// `Network error. Please check your connection and try again.`
  String get bindNetworkError {
    return Intl.message(
      'Network error. Please check your connection and try again.',
      name: 'bindNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `This device is already bound. Unbind the current device first, check your network, and try again.`
  String get bindExistingNeedsUnbindError {
    return Intl.message(
      'This device is already bound. Unbind the current device first, check your network, and try again.',
      name: 'bindExistingNeedsUnbindError',
      desc: '',
      args: [],
    );
  }

  /// `Unbind device`
  String get unbindDevice {
    return Intl.message(
      'Unbind device',
      name: 'unbindDevice',
      desc: '',
      args: [],
    );
  }

  /// `Revoke this device and remove local device key and Tianji profile cache`
  String get unbindDeviceDesc {
    return Intl.message(
      'Revoke this device and remove local device key and Tianji profile cache',
      name: 'unbindDeviceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unbind this device? Local device key and Tianji subscription cache will be removed.`
  String get unbindDeviceConfirm {
    return Intl.message(
      'Unbind this device? Local device key and Tianji subscription cache will be removed.',
      name: 'unbindDeviceConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Device unbound`
  String get unbindDeviceSuccess {
    return Intl.message(
      'Device unbound',
      name: 'unbindDeviceSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Custom routing`
  String get customRoutingTitle {
    return Intl.message(
      'Custom routing',
      name: 'customRoutingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose an app or website and its route. Other traffic keeps following your choice on the Lines page. Rules follow your account, so they stay when you switch devices.`
  String get customRoutingDescription {
    return Intl.message(
      'Choose an app or website and its route. Other traffic keeps following your choice on the Lines page. Rules follow your account, so they stay when you switch devices.',
      name: 'customRoutingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Apps · This device`
  String get customRoutingAppsLocal {
    return Intl.message(
      'Apps · This device',
      name: 'customRoutingAppsLocal',
      desc: '',
      args: [],
    );
  }

  /// `Saved to this device only`
  String get appRulesLocalOnly {
    return Intl.message(
      'Saved to this device only',
      name: 'appRulesLocalOnly',
      desc: '',
      args: [],
    );
  }

  /// `Synced with your account`
  String get appRulesSynced {
    return Intl.message(
      'Synced with your account',
      name: 'appRulesSynced',
      desc: '',
      args: [],
    );
  }

  /// `Could not sync {count} local rules: some exits are unavailable`
  String zzzAppRulesPendingSync(int count) {
    return Intl.message(
      'Could not sync $count local rules: some exits are unavailable',
      name: 'zzzAppRulesPendingSync',
      desc:
          'Local app rules that could not be uploaded because one or more exits are unavailable.',
      args: [count],
    );
  }

  /// `Exit unavailable`
  String get appRulesExitUnavailable {
    return Intl.message(
      'Exit unavailable',
      name: 'appRulesExitUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Websites · Synced to account`
  String get customRoutingSitesAccount {
    return Intl.message(
      'Websites · Synced to account',
      name: 'customRoutingSitesAccount',
      desc: '',
      args: [],
    );
  }

  /// `Website rules will sync to your account, so they stay when you change devices.`
  String get customRoutingSitesDescription {
    return Intl.message(
      'Website rules will sync to your account, so they stay when you change devices.',
      name: 'customRoutingSitesDescription',
      desc: '',
      args: [],
    );
  }

  /// `For example, route ChatGPT through the US and Telegram through Japan; other traffic stays unchanged.`
  String get customRoutingEmptyDescription {
    return Intl.message(
      'For example, route ChatGPT through the US and Telegram through Japan; other traffic stays unchanged.',
      name: 'customRoutingEmptyDescription',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get customRoutingAdd {
    return Intl.message(
      'Add rule',
      name: 'customRoutingAdd',
      desc: '',
      args: [],
    );
  }

  /// `Add a rule`
  String get customRoutingAddTitle {
    return Intl.message(
      'Add a rule',
      name: 'customRoutingAddTitle',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get customRoutingAppTab {
    return Intl.message('App', name: 'customRoutingAppTab', desc: '', args: []);
  }

  /// `Website`
  String get customRoutingWebsiteTab {
    return Intl.message(
      'Website',
      name: 'customRoutingWebsiteTab',
      desc: '',
      args: [],
    );
  }

  /// `Popular services`
  String get customRoutingServiceTab {
    return Intl.message(
      'Popular services',
      name: 'customRoutingServiceTab',
      desc: '',
      args: [],
    );
  }

  /// `Follow global choice`
  String get customRoutingFollowGlobal {
    return Intl.message(
      'Follow global choice',
      name: 'customRoutingFollowGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Bypass proxy (direct)`
  String get customRoutingDirect {
    return Intl.message(
      'Bypass proxy (direct)',
      name: 'customRoutingDirect',
      desc: '',
      args: [],
    );
  }

  /// `By region (fastest)`
  String get customRoutingByRegion {
    return Intl.message(
      'By region (fastest)',
      name: 'customRoutingByRegion',
      desc: '',
      args: [],
    );
  }

  /// `Fastest now: {delay} ms`
  String customRoutingFastestDelay(Object delay) {
    return Intl.message(
      'Fastest now: $delay ms',
      name: 'customRoutingFastestDelay',
      desc: '',
      args: [delay],
    );
  }

  /// `More: choose lines / groups / auto-select multiple`
  String get customRoutingMore {
    return Intl.message(
      'More: choose lines / groups / auto-select multiple',
      name: 'customRoutingMore',
      desc: '',
      args: [],
    );
  }

  /// `Where should {object} go?`
  String customRoutingChooseExit(Object object) {
    return Intl.message(
      'Where should $object go?',
      name: 'customRoutingChooseExit',
      desc: '',
      args: [object],
    );
  }

  /// `Save rule`
  String get customRoutingSave {
    return Intl.message(
      'Save rule',
      name: 'customRoutingSave',
      desc: '',
      args: [],
    );
  }

  /// `Route an app or website through a chosen line`
  String get customRoutingEntryEmpty {
    return Intl.message(
      'Route an app or website through a chosen line',
      name: 'customRoutingEntryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `{count} active · {names} and others use chosen routes`
  String customRoutingEntryCount(Object count, Object names) {
    return Intl.message(
      '$count active · $names and others use chosen routes',
      name: 'customRoutingEntryCount',
      desc: '',
      args: [count, names],
    );
  }

  /// `Applies immediately: {object} uses {route}; other traffic stays unchanged`
  String customRoutingEffect(Object object, Object route) {
    return Intl.message(
      'Applies immediately: $object uses $route; other traffic stays unchanged',
      name: 'customRoutingEffect',
      desc: '',
      args: [object, route],
    );
  }

  /// `App rules need the virtual network interface to be enabled`
  String get customRoutingTunNotice {
    return Intl.message(
      'App rules need the virtual network interface to be enabled',
      name: 'customRoutingTunNotice',
      desc: '',
      args: [],
    );
  }

  /// `Enable`
  String get customRoutingTunEnable {
    return Intl.message(
      'Enable',
      name: 'customRoutingTunEnable',
      desc: '',
      args: [],
    );
  }

  /// `Bind this device to manage website rules.`
  String get siteRulesNotBound {
    return Intl.message(
      'Bind this device to manage website rules.',
      name: 'siteRulesNotBound',
      desc: '',
      args: [],
    );
  }

  /// `Website rules are not available on this plan.`
  String get siteRulesNotEligible {
    return Intl.message(
      'Website rules are not available on this plan.',
      name: 'siteRulesNotEligible',
      desc: '',
      args: [],
    );
  }

  /// `Could not load website rules. Check your connection and retry.`
  String get siteRulesOffline {
    return Intl.message(
      'Could not load website rules. Check your connection and retry.',
      name: 'siteRulesOffline',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get siteRulesRefresh {
    return Intl.message('Retry', name: 'siteRulesRefresh', desc: '', args: []);
  }

  /// `Add a domain`
  String get siteRulesAddDomain {
    return Intl.message(
      'Add a domain',
      name: 'siteRulesAddDomain',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get siteRulesDomainLabel {
    return Intl.message(
      'Domain',
      name: 'siteRulesDomainLabel',
      desc: '',
      args: [],
    );
  }

  /// `This domain is protected and cannot be routed.`
  String get siteRulesProtected {
    return Intl.message(
      'This domain is protected and cannot be routed.',
      name: 'siteRulesProtected',
      desc: '',
      args: [],
    );
  }

  /// `Delete rule`
  String get siteRulesDelete {
    return Intl.message(
      'Delete rule',
      name: 'siteRulesDelete',
      desc: '',
      args: [],
    );
  }

  /// `Rule enabled`
  String get siteRulesEnabled {
    return Intl.message(
      'Rule enabled',
      name: 'siteRulesEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Saving website rules…`
  String get siteRulesSaving {
    return Intl.message(
      'Saving website rules…',
      name: 'siteRulesSaving',
      desc: '',
      args: [],
    );
  }

  /// `Rules saved. Updating subscription…`
  String get siteRulesSaved {
    return Intl.message(
      'Rules saved. Updating subscription…',
      name: 'siteRulesSaved',
      desc: '',
      args: [],
    );
  }

  /// `No available exits were returned.`
  String get siteRulesNoTargets {
    return Intl.message(
      'No available exits were returned.',
      name: 'siteRulesNoTargets',
      desc: '',
      args: [],
    );
  }

  /// `Website or service`
  String get siteRulesObject {
    return Intl.message(
      'Website or service',
      name: 'siteRulesObject',
      desc: '',
      args: [],
    );
  }

  /// `A rule for this website already exists.`
  String get siteRulesDuplicate {
    return Intl.message(
      'A rule for this website already exists.',
      name: 'siteRulesDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `Rules saved, but the subscription could not be updated. Retry now or update it later.`
  String get siteRulesSubscriptionUpdateFailed {
    return Intl.message(
      'Rules saved, but the subscription could not be updated. Retry now or update it later.',
      name: 'siteRulesSubscriptionUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Rules changed elsewhere and have been refreshed.`
  String get siteRulesConflict {
    return Intl.message(
      'Rules changed elsewhere and have been refreshed.',
      name: 'siteRulesConflict',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid domain name.`
  String get siteRulesInvalidDomain {
    return Intl.message(
      'Enter a valid domain name.',
      name: 'siteRulesInvalidDomain',
      desc: '',
      args: [],
    );
  }

  /// `Could not save website rules`
  String get siteRulesSaveFailed {
    return Intl.message(
      'Could not save website rules',
      name: 'siteRulesSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `The request failed.`
  String get siteRulesRequestFailed {
    return Intl.message(
      'The request failed.',
      name: 'siteRulesRequestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Appearance and personalization`
  String get businessPersonalizationTitle {
    return Intl.message(
      'Appearance and personalization',
      name: 'businessPersonalizationTitle',
      desc: '',
      args: [],
    );
  }

  /// `Themes`
  String get themePresets {
    return Intl.message('Themes', name: 'themePresets', desc: '', args: []);
  }

  /// `Default`
  String get themePresetDefault {
    return Intl.message(
      'Default',
      name: 'themePresetDefault',
      desc: '',
      args: [],
    );
  }

  /// `Midnight`
  String get themePresetMidnight {
    return Intl.message(
      'Midnight',
      name: 'themePresetMidnight',
      desc: '',
      args: [],
    );
  }

  /// `Aurora`
  String get themePresetAurora {
    return Intl.message(
      'Aurora',
      name: 'themePresetAurora',
      desc: '',
      args: [],
    );
  }

  /// `Minimal`
  String get themePresetMinimal {
    return Intl.message(
      'Minimal',
      name: 'themePresetMinimal',
      desc: '',
      args: [],
    );
  }

  /// `Warm gold`
  String get themePresetWarmGold {
    return Intl.message(
      'Warm gold',
      name: 'themePresetWarmGold',
      desc: '',
      args: [],
    );
  }

  /// `App icon`
  String get launcherIconTitle {
    return Intl.message(
      'App icon',
      name: 'launcherIconTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your home screen may refresh shortly after switching`
  String get launcherIconRefreshNote {
    return Intl.message(
      'Your home screen may refresh shortly after switching',
      name: 'launcherIconRefreshNote',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t read the current app icon. You can still choose one below.`
  String get launcherIconLoadFailed {
    return Intl.message(
      'Couldn’t read the current app icon. You can still choose one below.',
      name: 'launcherIconLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t change the app icon. Please try again.`
  String get launcherIconChangeFailed {
    return Intl.message(
      'Couldn’t change the app icon. Please try again.',
      name: 'launcherIconChangeFailed',
      desc: '',
      args: [],
    );
  }

  /// `Starfield`
  String get backgroundStarfield {
    return Intl.message(
      'Starfield',
      name: 'backgroundStarfield',
      desc: '',
      args: [],
    );
  }

  /// `Morning mist`
  String get backgroundMist {
    return Intl.message(
      'Morning mist',
      name: 'backgroundMist',
      desc: '',
      args: [],
    );
  }

  /// `Warm gold`
  String get backgroundGold {
    return Intl.message(
      'Warm gold',
      name: 'backgroundGold',
      desc: '',
      args: [],
    );
  }

  /// `Halo`
  String get backgroundHalo {
    return Intl.message('Halo', name: 'backgroundHalo', desc: '', args: []);
  }

  /// `Dusk`
  String get backgroundDusk {
    return Intl.message('Dusk', name: 'backgroundDusk', desc: '', args: []);
  }

  /// `My themes`
  String get myThemes {
    return Intl.message('My themes', name: 'myThemes', desc: '', args: []);
  }

  /// `Save as my theme`
  String get saveCurrentLook {
    return Intl.message(
      'Save as my theme',
      name: 'saveCurrentLook',
      desc: '',
      args: [],
    );
  }

  /// `My look`
  String get myThemeName {
    return Intl.message('My look', name: 'myThemeName', desc: '', args: []);
  }

  /// `Rename`
  String get renameLook {
    return Intl.message('Rename', name: 'renameLook', desc: '', args: []);
  }

  /// `Delete`
  String get deleteLook {
    return Intl.message('Delete', name: 'deleteLook', desc: '', args: []);
  }

  /// `Couldn’t save this look. Please try again.`
  String get saveLookFailed {
    return Intl.message(
      'Couldn’t save this look. Please try again.',
      name: 'saveLookFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t open the photo library. Please try again later.`
  String get photoLibraryOpenFailed {
    return Intl.message(
      'Couldn’t open the photo library. Please try again later.',
      name: 'photoLibraryOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Default`
  String get launcherIconDefault {
    return Intl.message(
      'Default',
      name: 'launcherIconDefault',
      desc: '',
      args: [],
    );
  }

  /// `Minimal white`
  String get launcherIconMinimalWhite {
    return Intl.message(
      'Minimal white',
      name: 'launcherIconMinimalWhite',
      desc: '',
      args: [],
    );
  }

  /// `White on blue`
  String get launcherIconBlueWhite {
    return Intl.message(
      'White on blue',
      name: 'launcherIconBlueWhite',
      desc: '',
      args: [],
    );
  }

  /// `Overlay strength`
  String get backgroundOverlay {
    return Intl.message(
      'Overlay strength',
      name: 'backgroundOverlay',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  String get backgroundOverlayLight {
    return Intl.message(
      'Light',
      name: 'backgroundOverlayLight',
      desc: '',
      args: [],
    );
  }

  /// `Strong`
  String get backgroundOverlayStrong {
    return Intl.message(
      'Strong',
      name: 'backgroundOverlayStrong',
      desc: '',
      args: [],
    );
  }

  /// `Current set`
  String get currentThemeSet {
    return Intl.message(
      'Current set',
      name: 'currentThemeSet',
      desc: '',
      args: [],
    );
  }

  /// `Current line`
  String get appearancePreviewLineLabel {
    return Intl.message(
      'Current line',
      name: 'appearancePreviewLineLabel',
      desc: '',
      args: [],
    );
  }

  /// `Tokyo Residential · 04`
  String get appearancePreviewLineName {
    return Intl.message(
      'Tokyo Residential · 04',
      name: 'appearancePreviewLineName',
      desc: '',
      args: [],
    );
  }

  /// `Connected · 37 ms`
  String get appearancePreviewConnectedDelay {
    return Intl.message(
      'Connected · 37 ms',
      name: 'appearancePreviewConnectedDelay',
      desc: '',
      args: [],
    );
  }

  /// `Colors and background`
  String get appearanceCustomDescription {
    return Intl.message(
      'Colors and background',
      name: 'appearanceCustomDescription',
      desc: '',
      args: [],
    );
  }

  /// ` · My`
  String get appearanceMyThemeSuffix {
    return Intl.message(
      ' · My',
      name: 'appearanceMyThemeSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Long press “My theme” to rename or delete`
  String get appearanceThemeHelp {
    return Intl.message(
      'Long press “My theme” to rename or delete',
      name: 'appearanceThemeHelp',
      desc: '',
      args: [],
    );
  }

  /// `Custom image`
  String get backgroundCustomImage {
    return Intl.message(
      'Custom image',
      name: 'backgroundCustomImage',
      desc: '',
      args: [],
    );
  }

  /// `Right-click “My theme” to rename or delete`
  String get appearanceThemeHelpDesktop {
    return Intl.message(
      'Right-click “My theme” to rename or delete',
      name: 'appearanceThemeHelpDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Sunrise and sunset`
  String get appearanceSunriseSunset {
    return Intl.message(
      'Sunrise and sunset',
      name: 'appearanceSunriseSunset',
      desc: '',
      args: [],
    );
  }

  /// `Always use light.`
  String get appearanceLightHint {
    return Intl.message(
      'Always use light.',
      name: 'appearanceLightHint',
      desc: '',
      args: [],
    );
  }

  /// `Always use dark.`
  String get appearanceDarkHint {
    return Intl.message(
      'Always use dark.',
      name: 'appearanceDarkHint',
      desc: '',
      args: [],
    );
  }

  /// `Follow your device’s appearance setting.`
  String get appearanceFollowSystemHint {
    return Intl.message(
      'Follow your device’s appearance setting.',
      name: 'appearanceFollowSystemHint',
      desc: '',
      args: [],
    );
  }

  /// `Light at 6:00 and dark at 18:00 every day.`
  String get appearanceSunriseSunsetHint {
    return Intl.message(
      'Light at 6:00 and dark at 18:00 every day.',
      name: 'appearanceSunriseSunsetHint',
      desc: '',
      args: [],
    );
  }

  /// `Saves space when the window is narrow`
  String get appearanceCompactSidebarDescription {
    return Intl.message(
      'Saves space when the window is narrow',
      name: 'appearanceCompactSidebarDescription',
      desc: '',
      args: [],
    );
  }

  /// `Pure black background`
  String get appearancePureBlackBackground {
    return Intl.message(
      'Pure black background',
      name: 'appearancePureBlackBackground',
      desc: '',
      args: [],
    );
  }

  /// `Text size`
  String get appearanceTextSize {
    return Intl.message(
      'Text size',
      name: 'appearanceTextSize',
      desc: '',
      args: [],
    );
  }

  /// `Effective in dark mode`
  String get appearancePureBlackDescriptionDesktop {
    return Intl.message(
      'Effective in dark mode',
      name: 'appearancePureBlackDescriptionDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Connected. Tap to disconnect`
  String get homeConnectAriaOn {
    return Intl.message(
      'Connected. Tap to disconnect',
      name: 'homeConnectAriaOn',
      desc: '',
      args: [],
    );
  }

  /// `Connecting`
  String get homeConnectAriaBusy {
    return Intl.message(
      'Connecting',
      name: 'homeConnectAriaBusy',
      desc: '',
      args: [],
    );
  }

  /// `Not connected. Tap to connect`
  String get homeConnectAriaOff {
    return Intl.message(
      'Not connected. Tap to connect',
      name: 'homeConnectAriaOff',
      desc: '',
      args: [],
    );
  }

  /// `Protected · Tap to disconnect`
  String get homeConnectHintOn {
    return Intl.message(
      'Protected · Tap to disconnect',
      name: 'homeConnectHintOn',
      desc: '',
      args: [],
    );
  }

  /// `Connecting…`
  String get homeConnectHintBusy {
    return Intl.message(
      'Connecting…',
      name: 'homeConnectHintBusy',
      desc: '',
      args: [],
    );
  }

  /// `Plan expired. Renew to connect again.`
  String get homeExpiredNotice {
    return Intl.message(
      'Plan expired. Renew to connect again.',
      name: 'homeExpiredNotice',
      desc: '',
      args: [],
    );
  }

  /// `Not connected · Plan expired`
  String get homeExpiredStatus {
    return Intl.message(
      'Not connected · Plan expired',
      name: 'homeExpiredStatus',
      desc: '',
      args: [],
    );
  }

  /// `Renew`
  String get homeRenewNow {
    return Intl.message('Renew', name: 'homeRenewNow', desc: '', args: []);
  }

  /// `Plan expires in {days} days, then no connecting.`
  String homeSoonNotice(Object days) {
    return Intl.message(
      'Plan expires in $days days, then no connecting.',
      name: 'homeSoonNotice',
      desc: '',
      args: [days],
    );
  }

  /// `Adapter not authorized; using system proxy`
  String get homeTunUnauthorizedNotice {
    return Intl.message(
      'Adapter not authorized; using system proxy',
      name: 'homeTunUnauthorizedNotice',
      desc: '',
      args: [],
    );
  }

  /// `Adapter failed to start; using system proxy`
  String get homeTunStartFailedNotice {
    return Intl.message(
      'Adapter failed to start; using system proxy',
      name: 'homeTunStartFailedNotice',
      desc: '',
      args: [],
    );
  }

  /// `Home cards`
  String get homeCardsTitle {
    return Intl.message(
      'Home cards',
      name: 'homeCardsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Fixed at the top`
  String get homeCardsFixedSection {
    return Intl.message(
      'Fixed at the top',
      name: 'homeCardsFixedSection',
      desc: '',
      args: [],
    );
  }

  /// `Shown on Home (drag to reorder)`
  String get homeCardsShownSection {
    return Intl.message(
      'Shown on Home (drag to reorder)',
      name: 'homeCardsShownSection',
      desc: '',
      args: [],
    );
  }

  /// `Next: choose a line`
  String get customRoutingNextChooseExit {
    return Intl.message(
      'Next: choose a line',
      name: 'customRoutingNextChooseExit',
      desc: '',
      args: [],
    );
  }

  /// `A popular service adds both its app and website.`
  String get customRoutingServicesHint {
    return Intl.message(
      'A popular service adds both its app and website.',
      name: 'customRoutingServicesHint',
      desc: '',
      args: [],
    );
  }

  /// `By region: {region} (fastest {delay} ms)`
  String customRoutingRegionCapsule(Object region, Object delay) {
    return Intl.message(
      'By region: $region (fastest $delay ms)',
      name: 'customRoutingRegionCapsule',
      desc: '',
      args: [region, delay],
    );
  }

  /// `By region: {region}`
  String customRoutingRegionCapsuleNoDelay(Object region) {
    return Intl.message(
      'By region: $region',
      name: 'customRoutingRegionCapsuleNoDelay',
      desc: '',
      args: [region],
    );
  }

  /// `{region} (auto-fastest)`
  String customRoutingRegionAutoFastest(Object region) {
    return Intl.message(
      '$region (auto-fastest)',
      name: 'customRoutingRegionAutoFastest',
      desc: '',
      args: [region],
    );
  }

  /// `{count} lines`
  String customRoutingLineCount(Object count) {
    return Intl.message(
      '$count lines',
      name: 'customRoutingLineCount',
      desc: '',
      args: [count],
    );
  }

  /// `Fastest now: `
  String get customRoutingFastestPrefix {
    return Intl.message(
      'Fastest now: ',
      name: 'customRoutingFastestPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Language, reminders, privacy`
  String get businessSettingsGeneralSummary {
    return Intl.message(
      'Language, reminders, privacy',
      name: 'businessSettingsGeneralSummary',
      desc: '',
      args: [],
    );
  }

  /// `IPv6, LAN direct, residential check`
  String get businessSettingsNetworkSummary {
    return Intl.message(
      'IPv6, LAN direct, residential check',
      name: 'businessSettingsNetworkSummary',
      desc: '',
      args: [],
    );
  }

  /// `Beta, auto-update, version`
  String get businessSettingsUpdateSummary {
    return Intl.message(
      'Beta, auto-update, version',
      name: 'businessSettingsUpdateSummary',
      desc: '',
      args: [],
    );
  }

  /// `Connection, rules and overrides, network activity`
  String get businessSettingsAdvancedSummary {
    return Intl.message(
      'Connection, rules and overrides, network activity',
      name: 'businessSettingsAdvancedSummary',
      desc: '',
      args: [],
    );
  }

  /// `Beta channel`
  String get businessSettingsChannelBeta {
    return Intl.message(
      'Beta channel',
      name: 'businessSettingsChannelBeta',
      desc: '',
      args: [],
    );
  }

  /// `Stable channel`
  String get businessSettingsChannelStable {
    return Intl.message(
      'Stable channel',
      name: 'businessSettingsChannelStable',
      desc: '',
      args: [],
    );
  }

  /// `Recommended · All apps go through Tianji Cloud, including games and the command line`
  String get businessTunTakeoverRecommended {
    return Intl.message(
      'Recommended · All apps go through Tianji Cloud, including games and the command line',
      name: 'businessTunTakeoverRecommended',
      desc: '',
      args: [],
    );
  }

  /// `Only apps that honor the system proxy (browsers, etc.)`
  String get businessSystemProxyTakeoverDesc {
    return Intl.message(
      'Only apps that honor the system proxy (browsers, etc.)',
      name: 'businessSystemProxyTakeoverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Printers, NAS, and other local devices bypass the proxy`
  String get businessLocalDirectDesc {
    return Intl.message(
      'Printers, NAS, and other local devices bypass the proxy',
      name: 'businessLocalDirectDesc',
      desc: '',
      args: [],
    );
  }

  /// `Warn when the residential exit is abnormal`
  String get businessResidentialCheckDesc {
    return Intl.message(
      'Warn when the residential exit is abnormal',
      name: 'businessResidentialCheckDesc',
      desc: '',
      args: [],
    );
  }

  /// `Once support replies, you'll find it in View reply.`
  String get feedbackSuccessDesc {
    return Intl.message(
      'Once support replies, you\'ll find it in View reply.',
      name: 'feedbackSuccessDesc',
      desc: '',
      args: [],
    );
  }

  /// `Once support replies, you'll find it in View reply. Logs were uploaded too.`
  String get feedbackSuccessDescWithLog {
    return Intl.message(
      'Once support replies, you\'ll find it in View reply. Logs were uploaded too.',
      name: 'feedbackSuccessDescWithLog',
      desc: '',
      args: [],
    );
  }

  /// `Notifies you when the plan or traffic is nearly used up`
  String get profileExpiryNotificationsDesc {
    return Intl.message(
      'Notifies you when the plan or traffic is nearly used up',
      name: 'profileExpiryNotificationsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Start without showing the main window`
  String get businessSilentLaunchDesc {
    return Intl.message(
      'Start without showing the main window',
      name: 'businessSilentLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Blocks traffic from bypassing Tianji Cloud while disconnected`
  String get antiLeakModeBusinessDesc {
    return Intl.message(
      'Blocks traffic from bypassing Tianji Cloud while disconnected',
      name: 'antiLeakModeBusinessDesc',
      desc: '',
      args: [],
    );
  }

  /// `Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected`
  String get antiLeakModeBusinessDescDesktop {
    return Intl.message(
      'Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected',
      name: 'antiLeakModeBusinessDescDesktop',
      desc: '',
      args: [],
    );
  }

  /// `With leak protection on, there is no internet while disconnected until you reconnect or turn it off.`
  String get antiLeakModeBusinessNote {
    return Intl.message(
      'With leak protection on, there is no internet while disconnected until you reconnect or turn it off.',
      name: 'antiLeakModeBusinessNote',
      desc: '',
      args: [],
    );
  }

  /// `Helps us improve stability; no browsing content is included`
  String get healthTelemetryBusinessDesc {
    return Intl.message(
      'Helps us improve stability; no browsing content is included',
      name: 'healthTelemetryBusinessDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect automatically when the chosen Wi-Fi is connected`
  String get businessOnDemandConnectionDesc {
    return Intl.message(
      'Disconnect automatically when the chosen Wi-Fi is connected',
      name: 'businessOnDemandConnectionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Runtime logs, connections, DNS queries`
  String get businessActivityDesc {
    return Intl.message(
      'Runtime logs, connections, DNS queries',
      name: 'businessActivityDesc',
      desc: '',
      args: [],
    );
  }

  /// `Installed`
  String get businessInstalled {
    return Intl.message(
      'Installed',
      name: 'businessInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Not installed`
  String get businessNotInstalled {
    return Intl.message(
      'Not installed',
      name: 'businessNotInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Project · Core · FlClash`
  String get businessOpenSourceProjects {
    return Intl.message(
      'Project · Core · FlClash',
      name: 'businessOpenSourceProjects',
      desc: '',
      args: [],
    );
  }

  /// `Not set`
  String get businessNotSet {
    return Intl.message('Not set', name: 'businessNotSet', desc: '', args: []);
  }

  /// `Backup IP line`
  String get tianjiBackupLineActive {
    return Intl.message(
      'Backup IP line',
      name: 'tianjiBackupLineActive',
      desc: '',
      args: [],
    );
  }

  /// `Switch back`
  String get tianjiSwitchBackAction {
    return Intl.message(
      'Switch back',
      name: 'tianjiSwitchBackAction',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect all`
  String get disconnectAll {
    return Intl.message(
      'Disconnect all',
      name: 'disconnectAll',
      desc: '',
      args: [],
    );
  }

  /// `These changes can break the connection. Only modify them with guidance from support.`
  String get advancedConfigNotice {
    return Intl.message(
      'These changes can break the connection. Only modify them with guidance from support.',
      name: 'advancedConfigNotice',
      desc: '',
      args: [],
    );
  }

  /// `Line`
  String get line {
    return Intl.message('Line', name: 'line', desc: '', args: []);
  }

  /// `Search apps`
  String get customRoutingSearchAppsHint {
    return Intl.message(
      'Search apps',
      name: 'customRoutingSearchAppsHint',
      desc: '',
      args: [],
    );
  }

  /// `{installed} apps installed · {selected} selected`
  String customRoutingInstalledCount(Object installed, Object selected) {
    return Intl.message(
      '$installed apps installed · $selected selected',
      name: 'customRoutingInstalledCount',
      desc: '',
      args: [installed, selected],
    );
  }

  /// `Access to installed apps is needed`
  String get customRoutingPermissionTitle {
    return Intl.message(
      'Access to installed apps is needed',
      name: 'customRoutingPermissionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Used to list the apps on this phone for you to choose. Read on this device only, never uploaded.`
  String get customRoutingPermissionDesc {
    return Intl.message(
      'Used to list the apps on this phone for you to choose. Read on this device only, never uploaded.',
      name: 'customRoutingPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `You can also start with Services`
  String get customRoutingPermissionLater {
    return Intl.message(
      'You can also start with Services',
      name: 'customRoutingPermissionLater',
      desc: '',
      args: [],
    );
  }

  /// `Website rules follow your account, so they also apply on other devices signed in to the same account.`
  String get customRoutingSitesNotice {
    return Intl.message(
      'Website rules follow your account, so they also apply on other devices signed in to the same account.',
      name: 'customRoutingSitesNotice',
      desc: '',
      args: [],
    );
  }

  /// `Subdomains apply too (e.g. chat.openai.com).`
  String get customRoutingDomainHelper {
    return Intl.message(
      'Subdomains apply too (e.g. chat.openai.com).',
      name: 'customRoutingDomainHelper',
      desc: '',
      args: [],
    );
  }

  /// `Next: choose a line ({count})`
  String customRoutingNextChooseExitCount(Object count) {
    return Intl.message(
      'Next: choose a line ($count)',
      name: 'customRoutingNextChooseExitCount',
      desc: '',
      args: [count],
    );
  }

  /// `Choose software from this computer (.exe)`
  String get appProxyAddFromFileExe {
    return Intl.message(
      'Choose software from this computer (.exe)',
      name: 'appProxyAddFromFileExe',
      desc: '',
      args: [],
    );
  }

  /// `Choose software from this computer (.app)`
  String get appProxyAddFromFileApp {
    return Intl.message(
      'Choose software from this computer (.app)',
      name: 'appProxyAddFromFileApp',
      desc: '',
      args: [],
    );
  }

  /// `Or enter a process name or rule`
  String get appProxyManualInlineLabel {
    return Intl.message(
      'Or enter a process name or rule',
      name: 'appProxyManualInlineLabel',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Cursor.exe, ChatGPT*`
  String get appProxyManualInlineHint {
    return Intl.message(
      'e.g. Cursor.exe, ChatGPT*',
      name: 'appProxyManualInlineHint',
      desc: '',
      args: [],
    );
  }

  /// `Network stack, MTU, routes`
  String get businessSettingsTunDescMobile {
    return Intl.message(
      'Network stack, MTU, routes',
      name: 'businessSettingsTunDescMobile',
      desc: '',
      args: [],
    );
  }

  /// `Network stack, outbound adapter, MTU, routes`
  String get businessSettingsTunDescDesktop {
    return Intl.message(
      'Network stack, outbound adapter, MTU, routes',
      name: 'businessSettingsTunDescDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Ports, LAN proxy, external controller, authentication`
  String get businessSettingsInboundPortsDesc {
    return Intl.message(
      'Ports, LAN proxy, external controller, authentication',
      name: 'businessSettingsInboundPortsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Added rules, scripts, rule sets, filters, proxies`
  String get businessSettingsRulesDesc {
    return Intl.message(
      'Added rules, scripts, rule sets, filters, proxies',
      name: 'businessSettingsRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Core options`
  String get businessSettingsKernelOptions {
    return Intl.message(
      'Core options',
      name: 'businessSettingsKernelOptions',
      desc: '',
      args: [],
    );
  }

  /// `Test URL, unified delay, TCP concurrency, Hosts`
  String get businessSettingsKernelOptionsDesc {
    return Intl.message(
      'Test URL, unified delay, TCP concurrency, Hosts',
      name: 'businessSettingsKernelOptionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Geo data`
  String get businessSettingsGeoData {
    return Intl.message(
      'Geo data',
      name: 'businessSettingsGeoData',
      desc: '',
      args: [],
    );
  }

  /// `Auto update`
  String get businessSettingsGeoDataDesc {
    return Intl.message(
      'Auto update',
      name: 'businessSettingsGeoDataDesc',
      desc: '',
      args: [],
    );
  }

  /// `Daily`
  String get businessGeoEveryDay {
    return Intl.message(
      'Daily',
      name: 'businessGeoEveryDay',
      desc: '',
      args: [],
    );
  }

  /// `Every {hours} hours`
  String businessGeoEveryHours(Object hours) {
    return Intl.message(
      'Every $hours hours',
      name: 'businessGeoEveryHours',
      desc: '',
      args: [hours],
    );
  }

  /// `Troubleshooting`
  String get businessSettingsTroubleshoot {
    return Intl.message(
      'Troubleshooting',
      name: 'businessSettingsTroubleshoot',
      desc: '',
      args: [],
    );
  }

  /// `Troubleshooting and system`
  String get businessSettingsTroubleshootAndSystem {
    return Intl.message(
      'Troubleshooting and system',
      name: 'businessSettingsTroubleshootAndSystem',
      desc: '',
      args: [],
    );
  }

  /// `Disclaimer and privacy`
  String get businessDisclaimerAndPrivacy {
    return Intl.message(
      'Disclaimer and privacy',
      name: 'businessDisclaimerAndPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Running`
  String get systemServiceRunningShort {
    return Intl.message(
      'Running',
      name: 'systemServiceRunningShort',
      desc: '',
      args: [],
    );
  }

  /// `Rules and core`
  String get businessSettingsRulesAndKernel {
    return Intl.message(
      'Rules and core',
      name: 'businessSettingsRulesAndKernel',
      desc: '',
      args: [],
    );
  }

  /// `Printers, NAS and similar skip the proxy`
  String get businessLocalDirectDescMobile {
    return Intl.message(
      'Printers, NAS and similar skip the proxy',
      name: 'businessLocalDirectDescMobile',
      desc: '',
      args: [],
    );
  }

  /// `A wrong change can break the connection. Edit only with support's guidance.`
  String get detailRiskFootnote {
    return Intl.message(
      'A wrong change can break the connection. Edit only with support\'s guidance.',
      name: 'detailRiskFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Geo data`
  String get geoDataTitle {
    return Intl.message('Geo data', name: 'geoDataTitle', desc: '', args: []);
  }

  /// `Core options`
  String get kernelOptions {
    return Intl.message(
      'Core options',
      name: 'kernelOptions',
      desc: '',
      args: [],
    );
  }

  /// `Connection`
  String get kernelGroupConnection {
    return Intl.message(
      'Connection',
      name: 'kernelGroupConnection',
      desc: '',
      args: [],
    );
  }

  /// `Resolving`
  String get kernelGroupResolve {
    return Intl.message(
      'Resolving',
      name: 'kernelGroupResolve',
      desc: '',
      args: [],
    );
  }

  /// `Leave the handshake out of delay results`
  String get unifiedDelayDesc {
    return Intl.message(
      'Leave the handshake out of delay results',
      name: 'unifiedDelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `Whether the core handles IPv6 traffic`
  String get kernelIpv6Desc {
    return Intl.message(
      'Whether the core handles IPv6 traffic',
      name: 'kernelIpv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `AI availability`
  String get aiAvailability {
    return Intl.message(
      'AI availability',
      name: 'aiAvailability',
      desc: '',
      args: [],
    );
  }

  /// `“AI availability” on Home and one-tap diagnosis check these services`
  String get aiChecksFootnote {
    return Intl.message(
      '“AI availability” on Home and one-tap diagnosis check these services',
      name: 'aiChecksFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect on the Wi-Fi below, resume when you leave`
  String get onDemandToggleDesc {
    return Intl.message(
      'Disconnect on the Wi-Fi below, resume when you leave',
      name: 'onDemandToggleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi that needs no proxy`
  String get onDemandExcludeGroup {
    return Intl.message(
      'Wi-Fi that needs no proxy',
      name: 'onDemandExcludeGroup',
      desc: '',
      args: [],
    );
  }

  /// `Add Wi-Fi`
  String get onDemandAddWifi {
    return Intl.message(
      'Add Wi-Fi',
      name: 'onDemandAddWifi',
      desc: '',
      args: [],
    );
  }

  /// `Permissions`
  String get onDemandPermissions {
    return Intl.message(
      'Permissions',
      name: 'onDemandPermissions',
      desc: '',
      args: [],
    );
  }

  /// `Allowed`
  String get onDemandAllowed {
    return Intl.message('Allowed', name: 'onDemandAllowed', desc: '', args: []);
  }

  /// `Authorize`
  String get onDemandGoAuthorize {
    return Intl.message(
      'Authorize',
      name: 'onDemandGoAuthorize',
      desc: '',
      args: [],
    );
  }

  /// `Needed to read the Wi-Fi name`
  String get onDemandLocationDesc {
    return Intl.message(
      'Needed to read the Wi-Fi name',
      name: 'onDemandLocationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get alwaysOnVpnStatusOff {
    return Intl.message(
      'Off',
      name: 'alwaysOnVpnStatusOff',
      desc: '',
      args: [],
    );
  }

  /// `On`
  String get alwaysOnVpnStatusOn {
    return Intl.message('On', name: 'alwaysOnVpnStatusOn', desc: '', args: []);
  }

  /// `Partly on`
  String get alwaysOnVpnStatusPartial {
    return Intl.message(
      'Partly on',
      name: 'alwaysOnVpnStatusPartial',
      desc: '',
      args: [],
    );
  }

  /// `No leaks when it drops`
  String get alwaysOnVpnPointNoLeak {
    return Intl.message(
      'No leaks when it drops',
      name: 'alwaysOnVpnPointNoLeak',
      desc: '',
      args: [],
    );
  }

  /// `While the VPN is down, traffic never bypasses Tianji Cloud`
  String get alwaysOnVpnPointNoLeakDesc {
    return Intl.message(
      'While the VPN is down, traffic never bypasses Tianji Cloud',
      name: 'alwaysOnVpnPointNoLeakDesc',
      desc: '',
      args: [],
    );
  }

  /// `Offline until connected`
  String get alwaysOnVpnPointCutoff {
    return Intl.message(
      'Offline until connected',
      name: 'alwaysOnVpnPointCutoff',
      desc: '',
      args: [],
    );
  }

  /// `For example when the plan expires; you can turn it off in system settings any time`
  String get alwaysOnVpnPointCutoffDesc {
    return Intl.message(
      'For example when the plan expires; you can turn it off in system settings any time',
      name: 'alwaysOnVpnPointCutoffDesc',
      desc: '',
      args: [],
    );
  }

  /// `A steadier location`
  String get alwaysOnVpnPointLocation {
    return Intl.message(
      'A steadier location',
      name: 'alwaysOnVpnPointLocation',
      desc: '',
      args: [],
    );
  }

  /// `Lowers the chance Google places you in China`
  String get alwaysOnVpnPointLocationDesc {
    return Intl.message(
      'Lowers the chance Google places you in China',
      name: 'alwaysOnVpnPointLocationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Turn on both in system settings`
  String get alwaysOnVpnHintTitle {
    return Intl.message(
      'Turn on both in system settings',
      name: 'alwaysOnVpnHintTitle',
      desc: '',
      args: [],
    );
  }

  /// `Always-on VPN`
  String get alwaysOnVpnHintVpn {
    return Intl.message(
      'Always-on VPN',
      name: 'alwaysOnVpnHintVpn',
      desc: '',
      args: [],
    );
  }

  /// `Block connections without VPN`
  String get alwaysOnVpnHintLockdown {
    return Intl.message(
      'Block connections without VPN',
      name: 'alwaysOnVpnHintLockdown',
      desc: '',
      args: [],
    );
  }

  /// `Not now`
  String get alwaysOnVpnLater {
    return Intl.message(
      'Not now',
      name: 'alwaysOnVpnLater',
      desc: '',
      args: [],
    );
  }

  /// `Log settings`
  String get logSettings {
    return Intl.message(
      'Log settings',
      name: 'logSettings',
      desc: '',
      args: [],
    );
  }

  /// `Record level`
  String get logRecordLevel {
    return Intl.message(
      'Record level',
      name: 'logRecordLevel',
      desc: '',
      args: [],
    );
  }

  /// `Save logs on this device`
  String get logSaveLocal {
    return Intl.message(
      'Save logs on this device',
      name: 'logSaveLocal',
      desc: '',
      args: [],
    );
  }

  /// `Debug`
  String get logLevelDebug {
    return Intl.message('Debug', name: 'logLevelDebug', desc: '', args: []);
  }

  /// `Off`
  String get logLevelSilent {
    return Intl.message('Off', name: 'logLevelSilent', desc: '', args: []);
  }

  /// `Tap a row, then press the new combination; press Esc to clear.`
  String get hotkeyFootnote {
    return Intl.message(
      'Tap a row, then press the new combination; press Esc to clear.',
      name: 'hotkeyFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Virtual adapter settings`
  String get tunParams {
    return Intl.message(
      'Virtual adapter settings',
      name: 'tunParams',
      desc: '',
      args: [],
    );
  }

  /// `Messages`
  String get messages {
    return Intl.message('Messages', name: 'messages', desc: '', args: []);
  }

  /// `No messages`
  String get messagesEmpty {
    return Intl.message(
      'No messages',
      name: 'messagesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Mark all as read`
  String get messagesAllRead {
    return Intl.message(
      'Mark all as read',
      name: 'messagesAllRead',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get messagesNotifications {
    return Intl.message(
      'Notifications',
      name: 'messagesNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Notices`
  String get notices {
    return Intl.message('Notices', name: 'notices', desc: '', args: []);
  }

  /// `View`
  String get noticeView {
    return Intl.message('View', name: 'noticeView', desc: '', args: []);
  }

  /// `Got it`
  String get noticeAcknowledge {
    return Intl.message(
      'Got it',
      name: 'noticeAcknowledge',
      desc: '',
      args: [],
    );
  }

  /// `View details`
  String get noticeViewDetails {
    return Intl.message(
      'View details',
      name: 'noticeViewDetails',
      desc: '',
      args: [],
    );
  }

  /// `Info`
  String get noticeLevelInfo {
    return Intl.message('Info', name: 'noticeLevelInfo', desc: '', args: []);
  }

  /// `Warning`
  String get noticeLevelWarning {
    return Intl.message(
      'Warning',
      name: 'noticeLevelWarning',
      desc: '',
      args: [],
    );
  }

  /// `Critical`
  String get noticeLevelCritical {
    return Intl.message(
      'Critical',
      name: 'noticeLevelCritical',
      desc: '',
      args: [],
    );
  }

  /// `Active now`
  String get noticesActive {
    return Intl.message(
      'Active now',
      name: 'noticesActive',
      desc: '',
      args: [],
    );
  }

  /// `Ended`
  String get noticesEnded {
    return Intl.message('Ended', name: 'noticesEnded', desc: '', args: []);
  }

  /// `No notices`
  String get noticesEmpty {
    return Intl.message('No notices', name: 'noticesEmpty', desc: '', args: []);
  }

  /// `All notices ({count})`
  String noticesAllCount(int count) {
    return Intl.message(
      'All notices ($count)',
      name: 'noticesAllCount',
      desc: '',
      args: [count],
    );
  }

  /// `{month}/{day} {time}`
  String noticeDateTime(int month, int day, String time) {
    return Intl.message(
      '$month/$day $time',
      name: 'noticeDateTime',
      desc: '',
      args: [month, day, time],
    );
  }

  /// `Posted {date}`
  String noticePublishedAt(String date) {
    return Intl.message(
      'Posted $date',
      name: 'noticePublishedAt',
      desc: '',
      args: [date],
    );
  }

  /// `Valid until {date}`
  String noticeValidUntil(String date) {
    return Intl.message(
      'Valid until $date',
      name: 'noticeValidUntil',
      desc: '',
      args: [date],
    );
  }

  /// `Starts {date}`
  String noticeValidFrom(String date) {
    return Intl.message(
      'Starts $date',
      name: 'noticeValidFrom',
      desc: '',
      args: [date],
    );
  }

  /// `{start} – {end}`
  String noticeValidBetween(String start, String end) {
    return Intl.message(
      '$start – $end',
      name: 'noticeValidBetween',
      desc: '',
      args: [start, end],
    );
  }

  /// `{level} · {date}`
  String noticeMeta(String level, String date) {
    return Intl.message(
      '$level · $date',
      name: 'noticeMeta',
      desc: '',
      args: [level, date],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'es'),
      Locale.fromSubtags(languageCode: 'fr'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
