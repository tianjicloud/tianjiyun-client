// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(count) => "${count} 件選択済み";

  static String m1(name) => "${name} をローカルプロキシに追加しました";

  static String m2(name) => "${name} はすでにローカルプロキシにあります";

  static String m3(count) => "${count} 件の回線";

  static String m4(node) => "${node} は一時的に利用できません";

  static String m5(node) => "${node} への接続に失敗しました";

  static String m6(node) => "${node} がタイムアウトしました";

  static String m7(node) => "${node} に自動で切り替えました";

  static String m8(count, skipped) => "${count}件を追加、${skipped}件は既存のためスキップ";

  static String m9(used, limit) =>
      "端末数の上限に達しました（${used} / ${limit} 台使用中）。パネルの「マイデバイス」で1台解除してください。";

  static String m10(time) => "${time} に確認";

  static String m11(count) => "${count} 個の設定";

  static String m12(line) => "「${line}」経由で接続します";

  static String m13(name, status) => "現在：${name} · ${status}";

  static String m14(hours) => "${hours} 時間ごと";

  static String m15(actual, expected) => "出口は${actual}にあり、選択した回線は${expected}です";

  static String m16(expected, actual) =>
      "The exit does not match the selected line: the selected line is in ${expected}, but the actual exit is in ${actual}. Tap to check again.";

  static String m17(name, ip) => "選択した「${name}」と出口 ${ip} が一致";

  static String m18(date) => "${date} に期限切れ";

  static String m19(hours) => "${hours} 時間ごと";

  static String m20(value) => "倍率 ${value}×";

  static String m21(days) => "期限切れから ${days} 日";

  static String m22(date) => "このプランは ${date} に期限切れになりました。更新後、同じリンクを再確認してください。";

  static String m23(step, total) => "ステップ ${step}/${total} · サブスクリプションを確認";

  static String m24(count) => "選択済み · ${count}";

  static String m25(count) => "${count} 個のアプリを選択中";

  static String m26(name) => "ホーム回線グループは「${name}」に固定されています。ホーム回線で変更してください。";

  static String m27(count) => "Found ${count} lines across all groups";

  static String m28(time) => "サブスクリプション更新 ${time}";

  static String m29(categories) => "次のカテゴリはデータセンターから直接接続：${categories}";

  static String m30(name) => "${name} に切り替えますか？";

  static String m31(quota) => "${quota} / 月";

  static String m32(quota) => "合計 ${quota}";

  static String m33(version) => "新しいバージョン ${version} が見つかりました";

  static String m34(percent) => "${percent}% 使用済み";

  static String m35(detail) => "データを消去できませんでした：${detail}";

  static String m36(time, platform, version) =>
      "バックアップ日時: ${time}\n送信元端末: ${platform} (${version})\n\nこのバックアップから復元しますか？";

  static String m37(count, download, upload) =>
      "合計 ${count} 件の接続 · ダウンロード ${download} · アップロード ${upload} · 行を選択すると全経路と一致したルールを表示";

  static String m38(code) =>
      "Windows が TianjiCloudCore.exe の実行を拒否しました（エラー ${code}）。スマート アプリ コントロールや AppLocker などのアプリ制御ポリシーは未署名のプログラムをブロックします。ポリシーで天机云を許可するか、ポリシーを無効にしてから再試行してください。";

  static String m39(count) => "接続が切断されました。${count} 回自動復旧を試みましたが失敗しました";

  static String m40(reason) => "アプリとコアの接続が切れました：${reason}";

  static String m41(name) =>
      "アプリの起動が2回連続で完了しませんでした。クラッシュループを断ち切るため、プロファイル ${name} の選択を解除し、今回の自動セットアップをスキップしました。いつでも選択し直せます。";

  static String m42(url) => "${url} からプロファイルを作成しますか？";

  static String m43(members, count) => "${members}、ほか ${count} 件";

  static String m44(count) => "${count} 件のルールで使用";

  static String m45(count, label) =>
      "${Intl.plural(count, other: 'カスタム設定はサブルールに対応していないため、SUB-RULE ルール ${label} 件を破棄しました')}";

  static String m46(message) => "コアがこのプロキシを解析できません：${message}";

  static String m47(proxy, target) =>
      "${proxy} は ${target} 経由で接続しますが、${target} から再び ${proxy} に戻るため、ループになります";

  static String m48(name) => "名前 ${name} は他のプロキシまたはプロキシグループで使用されています";

  static String m49(path) => "プロキシグループが循環参照しています：${path}";

  static String m50(name) =>
      "空グループのフォールバックはプロキシである必要がありますが、${name} は存在しないかプロキシグループです";

  static String m51(name, message) => "${name}は有効な正規表現ではありません：${message}";

  static String m52(name) => "ダイヤラープロキシ ${name} が存在しません";

  static String m53(names) => "次のプロキシプロバイダーは存在しません：${names}";

  static String m54(names) => "次のプロキシまたはポリシーは存在しません：${names}";

  static String m55(name) => "${name} は組み込みポリシー名のため使用できません";

  static String m56(count) => "${count} 件に問題があり、プロファイルの適用に失敗する可能性があります";

  static String m57(count) => "${count} 個のグループで使用";

  static String m58(object) => "${object} の経路を選択";

  static String m59(object, route) => "保存後すぐ反映：${object} は ${route}、他の通信はそのまま";

  static String m60(count, names) => "${count} 件有効 · ${names} などに指定経路";

  static String m61(delay) => "現在最速：${delay} ms";

  static String m62(installed, selected) =>
      "${installed} apps installed · ${selected} selected";

  static String m63(count) => "${count} 件";

  static String m64(count) => "Next: choose a line (${count})";

  static String m65(region) => "${region}（最速を自動選択）";

  static String m66(region, delay) => "地域指定：${region}（最速 ${delay} ms）";

  static String m67(region) => "地域指定：${region}";

  static String m68(count) => "${count} 日前";

  static String m69(count) => "${count} 日前";

  static String m70(label) => "選択した${label}を削除してもよろしいですか？";

  static String m71(label) => "この${label}を削除してもよろしいですか？";

  static String m72(hours) =>
      "リソースは ${hours} 時間ごとに更新を確認します。ダウンロードに失敗した場合は以前のバージョンを使用します。";

  static String m73(label) => "${label}の詳細";

  static String m74(failed, passed, unverified) =>
      "Failed ${failed} · Passed ${passed} · Unverified ${unverified}";

  static String m75(name) => "${name} 経由の接続が使用元のプロキシに戻るため、接続を中止しました";

  static String m76(label) => "${label}は空にできません";

  static String m77(label) => "${label}はすでに存在します";

  static String m78(count) => "${count} 件が失敗しました。タップして表示";

  static String m79(label, message) => "${label}：${message}";

  static String m80(minutes) => "送信が多すぎます。約 ${minutes} 分後にお試しください。";

  static String m81(name) => "${name} はすでに最新です";

  static String m82(name) => "${name} を更新しました";

  static String m83(count) => "${count} 個";

  static String m84(count) => "${count} 件タイムアウト";

  static String m85(days) => "プランはあと ${days} 日で期限切れ、以降は接続できません。";

  static String m86(action) => "「${action}」で使用中です。別のショートカットを選んでください。";

  static String m87(modifiers) => "${modifiers} のいずれかを含めてください";

  static String m88(count) => "${count} 時間前";

  static String m89(count) => "${count} 時間前";

  static String m90(encoding) => "${encoding} をデコードできないため、送信時のままのデータを表示しています。";

  static String m91(memory, body) =>
      "この件数に達するか、メモリを ${memory} 使い切ると、古い記録から削除されます。本文は先頭の ${body} のみ保持されます。";

  static String m92(invalid, total) => "${total} 件中 ${invalid} 件が無効";

  static String m93(target) => "${target} は無効なポリシーです";

  static String m94(proxyName) => "${proxyName} は無効なプロキシです";

  static String m95(providerName) => "${providerName} は無効なプロキシプロバイダーです";

  static String m96(ruleSet) => "${ruleSet} は無効なルールセットです";

  static String m97(subRule) => "${subRule} は無効な SUB_RULE です";

  static String m98(count) => "${count} 件";

  static String m99(line, message) => "${line}行目：${message}";

  static String m100(node) => "現在の回線 ${node} を利用できません";

  static String m101(appName) =>
      "1. システム設定 > プライバシーとセキュリティ を開く\n2. 位置情報サービス を選択\n3. リストで ${appName} を見つけてチェックを入れる\n\n設定が完了したらアプリに戻ると、通常どおり使用できます。ご協力ありがとうございます。";

  static String m102(reason) => "サポートがログの確認を希望しています：${reason}";

  static String m103(reason) => "送信に失敗しました：${reason}";

  static String m104(label, max) => "${label}は最大${max}文字です";

  static String m105(size) => "${size} を解放しました";

  static String m106(count) => "${count} 分前";

  static String m107(count) => "${count} 分前";

  static String m108(fileName) =>
      "${fileName} を「ダウンロード」に保存しました。設定の「セキュリティ › 暗号化と認証情報 › 証明書のインストール › CA 証明書」からインストールしてください。";

  static String m109(command) =>
      "Chrome と Firefox は独自の証明書ストアを使うため、certutil が必要です：${command}";

  static String m110(host) =>
      "${host} をホスト名リストに追加しますか？天机云は Cookie やパスワードを含め、このホストに送られる内容を読み取れるようになります。";

  static String m111(host) => "ホスト名リストの先頭に -${host} を追加しますか？以後このホストは復号されません。";

  static String m112(size) => "ファイルが ${size} MB を超えています";

  static String m113(stores) => "未追加：${stores}";

  static String m114(name) => "${name} のスクリプトが変更されたためオフにしました";

  static String m115(system) =>
      "${system} 向けに書かれています。一部の行はこのデバイスのアプリに一致しない場合があります。";

  static String m116(name) =>
      "古い証明書 ${name} を削除できませんでした。信頼されたルートから手動で削除してください。";

  static String m117(name) =>
      "古い証明書 ${name} はシステムの信頼された証明書に残っています。root マネージャーで天机云に root を許可してから再生成するか、そこで「TianjiCloud MITM CA」モジュールを削除して再起動してください。";

  static String m118(name) =>
      "設定の「セキュリティ › 暗号化と認証情報 › 信頼できる認証情報 › ユーザー」で古い証明書 ${name} を削除してから、新しい証明書をインストールしてください。";

  static String m119(section) => "[${section}] セクションには対応していません";

  static String m120(count) => "${count} か月前";

  static String m121(count) => "${count} か月前";

  static String m122(code) =>
      "サーバーがアクセスを拒否しました（HTTP ${code}）。リンクの期限切れか、認証情報が誤っている可能性があります";

  static String m123(code) => "サーバーがリクエストを拒否しました（HTTP ${code}）";

  static String m124(code) =>
      "このアドレスには何も見つかりませんでした（HTTP ${code}）。URL が正しいか確認してください";

  static String m125(detail) => "ネットワークリクエストに失敗しました：${detail}";

  static String m126(code) => "サーバーで問題が発生しました（HTTP ${code}）。しばらくしてから再試行してください";

  static String m127(month, day, time) => "${month}月${day}日 ${time}";

  static String m128(level, date) => "${level} · ${date}";

  static String m129(date) => "${date} に公開";

  static String m130(start, end) => "${start} から ${end} まで有効";

  static String m131(date) => "${date} から有効";

  static String m132(date) => "${date} まで有効";

  static String m133(count) => "すべてのお知らせ（${count}）";

  static String m134(label) => "${label}はまだありません";

  static String m135(label, min, max) => "${label}は${min}から${max}の範囲で指定してください";

  static String m136(label) => "${label}は数値である必要があります";

  static String m137(count) => "インポート済み · ${count} 個のノード";

  static String m138(label) => "${label} は 1024〜49151 の範囲で指定してください";

  static String m139(port) => "ポート ${port}";

  static String m140(success, updated, failed, reason) =>
      "インポート ${success} 件、更新 ${updated} 件、失敗 ${failed} 件。最初の失敗理由: ${reason}";

  static String m141(days) => "残り ${days} 日";

  static String m142(date, days) => "${date} に期限切れ、残り ${days} 日";

  static String m143(time) => "${time}に更新";

  static String m144(count) => "${count} 件";

  static String m145(label, profiles) =>
      "${label} は ${profiles} でまだ使用されており、削除するとそれらが正常に動作しなくなります。削除してもよろしいですか？";

  static String m146(count, label) =>
      "${Intl.plural(count, other: 'プロキシ ${label} 件')}";

  static String m147(name, count) => "${name} など${count}件のプロキシ";

  static String m148(removed) =>
      "次のプロキシが削除されます：${removed}。名前を変えた行は新しいプロキシとして扱われ、削除されたプロキシを参照するカスタムプロファイルでは見つからないと表示されます。適用しますか？";

  static String m149(removed, added) =>
      "次のプロキシが削除されます：${removed}。次のプロキシが追加されます：${added}。名前を変えた行は新しいプロキシとして扱われ、削除されたプロキシを参照するカスタムプロファイルでは見つからないと表示されます。適用しますか？";

  static String m150(available, total) => "利用可能 ${available}/${total}";

  static String m151(label) =>
      "${label} はこのプロファイルのルール、プロキシグループ、ダイヤラープロキシ、DNS または NTP からまだ参照されており、削除するとそれらの参照は無効になります。削除してもよろしいですか？";

  static String m152(count, label) =>
      "${Intl.plural(count, other: 'プロキシグループ ${label} 件')}";

  static String m153(line) => "「${line}」の確認に 3 回連続で失敗しました。回線を確認するか再試行してください。";

  static String m154(name) => "${name}を使用";

  static String m155(count, label) =>
      "${Intl.plural(count, other: 'ルール ${label} 件')}";

  static String m156(appName) => "${appName}（セーフモード）";

  static String m157(count) => "${count} 秒";

  static String m158(count) => "${count} 件が有効";

  static String m159(count) => "${count} 件に問題";

  static String m160(count) => "設定 ${count} 件";

  static String m161(link) => "${link} からプロキシを読み取れませんでした";

  static String m162(label) => "${label}は1項目のみ指定できます";

  static String m163(name, date) => "${name} · ${date}";

  static String m164(days) => "プランの有効期限まであと ${days} 日";

  static String m165(region) => "IP 回線 · ${region}";

  static String m166(hours) => "${hours} 時間ごと（天機雲が設定）";

  static String m167(value) => "ピーク ${value}";

  static String m168(value) => "累計 ${value}";

  static String m169(transport) => "${transport} リクエストヘッダー";

  static String m170(count) => "${count} 件の設定を読み取れなかったため、スキップしました。";

  static String m171(label) => "${label}はURLである必要があります";

  static String m172(date) => "有効期限 ${date}";

  static String m173(count) => "${count} 年前";

  static String m174(count) => "${count} 年前";

  static String m175(hours) => "${hours} 時間ごとに自動更新";

  static String m176(count, unit) => "${count}${unit}ごとに自動更新";

  static String m177(date) => "${date} に期限切れ";

  static String m178(count) => "現在のサブスクリプションを基に · 上書きルール${count}件";

  static String m179(count) => "サブスクリプションリンク · ${count}日前に期限切れ";

  static String m180(scheme) => "ブラウザーで ${scheme} のバインドリンクを開いてバインドすることもできます。";

  static String m181(date) => "ローカルファイル · ${date}にインポート";

  static String m182(quota) => "合計 ${quota}";

  static String m183(count) => "${count} 件の端末内ルールを同期できませんでした。一部の出口は利用できません";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "accentAmber": MessageLookupByLibrary.simpleMessage("アンバー"),
    "accentCoral": MessageLookupByLibrary.simpleMessage("コーラル"),
    "accentForest": MessageLookupByLibrary.simpleMessage("フォレスト"),
    "accentGraphite": MessageLookupByLibrary.simpleMessage("グラファイト"),
    "accentSakura": MessageLookupByLibrary.simpleMessage("サクラ"),
    "accentTeal": MessageLookupByLibrary.simpleMessage("ティール"),
    "accentTianjiBlue": MessageLookupByLibrary.simpleMessage("天機ブルー"),
    "accentViolet": MessageLookupByLibrary.simpleMessage("バイオレット"),
    "accessControl": MessageLookupByLibrary.simpleMessage("アクセス制御"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリのみVPNを経由します",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "アプリアクセス制御は無効です",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリはVPNから除外されます",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
    "action": MessageLookupByLibrary.simpleMessage("アクション"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage("すべての遅延をテスト"),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("ダイレクトモード"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("グローバルモード"),
    "actionMode": MessageLookupByLibrary.simpleMessage("モード切替"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("ルールモード"),
    "actionStart": MessageLookupByLibrary.simpleMessage("開始/停止"),
    "actionTun": MessageLookupByLibrary.simpleMessage("仮想アダプター"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage("プロファイルを更新"),
    "actionView": MessageLookupByLibrary.simpleMessage("表示/非表示"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("プロキシを追加"),
    "addFilters": MessageLookupByLibrary.simpleMessage("フィルターを追加"),
    "addNodes": MessageLookupByLibrary.simpleMessage("ノードを追加"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage("上書き項目を追加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループを追加"),
    "addRule": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("設定項目を追加"),
    "addSsid": MessageLookupByLibrary.simpleMessage("SSIDを追加"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage("ローカルプロキシに追加"),
    "addedRules": MessageLookupByLibrary.simpleMessage("追加ルール"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage("追加パラメータ"),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("名前のプレフィックス"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("名前のサフィックス"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "有効なWebDAVアドレスを入力してください",
    ),
    "adjustDashboardCardsDescription": MessageLookupByLibrary.simpleMessage(
      "カードの順序変更、追加、非表示",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "advancedConfigGroup": MessageLookupByLibrary.simpleMessage("設定"),
    "advancedConfigNotice": MessageLookupByLibrary.simpleMessage(
      "これらの変更により接続が切れることがあります。サポートの案内に従って変更してください。",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage("暗号化されたプロファイル"),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("age 秘密鍵"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "このプロファイルは age で暗号化されており、復号には age 秘密鍵が必要です",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "aiAvailability": MessageLookupByLibrary.simpleMessage("AI の可用性"),
    "aiChecksFootnote": MessageLookupByLibrary.simpleMessage(
      "ホームの「AI の可用性」とワンタップ診断がこれらのサービスを確認します",
    ),
    "all": MessageLookupByLibrary.simpleMessage("すべて"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "参照されているすべてのプロキシ",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "参照されているすべてのプロキシプロバイダー",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage("アプリによるVPNバイパスを許可"),
    "allowLan": MessageLookupByLibrary.simpleMessage("LANプロキシ"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("許可する IP"),
    "alreadyInLocalProxies": m2,
    "alreadyLatest": MessageLookupByLibrary.simpleMessage("最新バージョンです"),
    "alwaysOnVpn": MessageLookupByLibrary.simpleMessage("VPN を常時接続"),
    "alwaysOnVpnAlwaysOnOnly": MessageLookupByLibrary.simpleMessage(
      "オン。切断保護もオンに推奨",
    ),
    "alwaysOnVpnDescription": MessageLookupByLibrary.simpleMessage(
      "システム設定でオンにすると切断時に漏れません",
    ),
    "alwaysOnVpnGoToSettings": MessageLookupByLibrary.simpleMessage("システム設定へ"),
    "alwaysOnVpnHintLockdown": MessageLookupByLibrary.simpleMessage(
      "VPN を使わない接続をブロック",
    ),
    "alwaysOnVpnHintTitle": MessageLookupByLibrary.simpleMessage(
      "システム設定で次の2つをオン",
    ),
    "alwaysOnVpnHintVpn": MessageLookupByLibrary.simpleMessage("常時接続 VPN"),
    "alwaysOnVpnIntroConnected": MessageLookupByLibrary.simpleMessage(
      "有効にすると、VPN が接続されていない間はスマートフォンがインターネットに接続できなくなります（プランの期限切れなど）。必要に応じてシステム設定からいつでもオフにできます。",
    ),
    "alwaysOnVpnIntroLocation": MessageLookupByLibrary.simpleMessage(
      "Google は周囲の Wi-Fi や基地局からも位置を推定するため、プロキシでは防げません。気になる場合は、システム設定で「Google の位置情報の精度」をオフにしてください。",
    ),
    "alwaysOnVpnLater": MessageLookupByLibrary.simpleMessage("今はしない"),
    "alwaysOnVpnPointCutoff": MessageLookupByLibrary.simpleMessage(
      "未接続時は通信が止まる",
    ),
    "alwaysOnVpnPointCutoffDesc": MessageLookupByLibrary.simpleMessage(
      "例：プラン期限切れ時。システムでいつでもオフにできます",
    ),
    "alwaysOnVpnPointLocation": MessageLookupByLibrary.simpleMessage("位置が安定"),
    "alwaysOnVpnPointLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Google に中国と判定される確率を下げます",
    ),
    "alwaysOnVpnPointNoLeak": MessageLookupByLibrary.simpleMessage("切断時に漏れない"),
    "alwaysOnVpnPointNoLeakDesc": MessageLookupByLibrary.simpleMessage(
      "VPN 未接続時も、通信は天机云を迂回しません",
    ),
    "alwaysOnVpnProtected": MessageLookupByLibrary.simpleMessage("切断保護が有効です"),
    "alwaysOnVpnRecommended": MessageLookupByLibrary.simpleMessage(
      "オン推奨：切断時に漏れません",
    ),
    "alwaysOnVpnStatusOff": MessageLookupByLibrary.simpleMessage("オフ"),
    "alwaysOnVpnStatusOn": MessageLookupByLibrary.simpleMessage("オン"),
    "alwaysOnVpnStatusPartial": MessageLookupByLibrary.simpleMessage("一部オン"),
    "androidSharedMemory": MessageLookupByLibrary.simpleMessage(
      "Android ではコアと画面が同じプロセスで動くため、メモリを合算して表示します。",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("応答"),
    "antiLeakMode": MessageLookupByLibrary.simpleMessage("強力な漏洩防止"),
    "antiLeakModeBoundaryNote": MessageLookupByLibrary.simpleMessage(
      "注：プロキシ層ではブラウザ内部の JS・WebGL・Canvas フィンガープリントは変更できないため、必要に応じてブラウザ側でも制限してください。",
    ),
    "antiLeakModeBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "切断中、通信がTianji Cloud を迂回して直接接続するのを防ぎます",
    ),
    "antiLeakModeBusinessDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected",
    ),
    "antiLeakModeBusinessNote": MessageLookupByLibrary.simpleMessage(
      "With leak protection on, there is no internet while disconnected until you reconnect or turn it off.",
    ),
    "antiLeakModeDesc": MessageLookupByLibrary.simpleMessage(
      "Fake-IP ルール DNS、厳格ルーティング、IPv6 無効化を強制し、WebRTC STUN・QUIC・DoT バイパスを遮断して漏洩を防ぎます。",
    ),
    "app": MessageLookupByLibrary.simpleMessage("アプリ"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("アプリアクセス制御"),
    "appBackground": MessageLookupByLibrary.simpleMessage("背景"),
    "appIconDesign": MessageLookupByLibrary.simpleMessage("アプリアイコンのデザイン"),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage("ローカルプロキシがありません"),
    "appProxyAddFromFile": MessageLookupByLibrary.simpleMessage(
      "ファイルから選択（.exe / .app）",
    ),
    "appProxyAddFromFileApp": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.app)",
    ),
    "appProxyAddFromFileExe": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.exe)",
    ),
    "appProxyAddManual": MessageLookupByLibrary.simpleMessage("プロセス名を手入力"),
    "appProxyAddedBadge": MessageLookupByLibrary.simpleMessage("追加済み"),
    "appProxyManualHint": MessageLookupByLibrary.simpleMessage(
      "例：Cursor.exe、ChatGPT*、*/Cursor.app/*",
    ),
    "appProxyManualInlineHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Cursor.exe, ChatGPT*",
    ),
    "appProxyManualInlineLabel": MessageLookupByLibrary.simpleMessage(
      "Or enter a process name or rule",
    ),
    "appProxyPatternLabel": MessageLookupByLibrary.simpleMessage(
      "プロセス名またはパスパターン",
    ),
    "appProxyRouteMultiCount": m3,
    "appProxyTunPromptConfirm": MessageLookupByLibrary.simpleMessage("有効にして許可"),
    "appProxyTunPromptMessage": MessageLookupByLibrary.simpleMessage(
      "多くのデスクトップ AI アプリはシステムプロキシを使用しません。この機能を使うには仮想アダプターの有効化が必要です。次のシステム確認画面で必ず管理者権限を許可してください。",
    ),
    "appProxyTunPromptTitle": MessageLookupByLibrary.simpleMessage(
      "仮想アダプターを有効にして権限を許可",
    ),
    "appRulesExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "出口を利用できません",
    ),
    "appRulesLocalOnly": MessageLookupByLibrary.simpleMessage("この端末のみに保存"),
    "appRulesSynced": MessageLookupByLibrary.simpleMessage("アカウントと同期済み"),
    "appearanceCompactSidebarDescription": MessageLookupByLibrary.simpleMessage(
      "ウィンドウが小さいときにスペースを節約します",
    ),
    "appearanceCustomDescription": MessageLookupByLibrary.simpleMessage(
      "配色と背景",
    ),
    "appearanceDarkHint": MessageLookupByLibrary.simpleMessage("常にダークを使います。"),
    "appearanceFollowSystemHint": MessageLookupByLibrary.simpleMessage(
      "端末の表示設定に従います。",
    ),
    "appearanceLightHint": MessageLookupByLibrary.simpleMessage("常にライトを使います。"),
    "appearanceMyThemeSuffix": MessageLookupByLibrary.simpleMessage(" · マイテーマ"),
    "appearancePreviewConnectedDelay": MessageLookupByLibrary.simpleMessage(
      "接続済み · 37 ms",
    ),
    "appearancePreviewLineLabel": MessageLookupByLibrary.simpleMessage(
      "現在のライン",
    ),
    "appearancePreviewLineName": MessageLookupByLibrary.simpleMessage(
      "東京レジデンシャル · 04",
    ),
    "appearancePureBlackBackground": MessageLookupByLibrary.simpleMessage(
      "純黒の背景",
    ),
    "appearancePureBlackDescriptionDesktop":
        MessageLookupByLibrary.simpleMessage("ダークモード時に有効"),
    "appearanceSunriseSunset": MessageLookupByLibrary.simpleMessage("日の出と日の入り"),
    "appearanceSunriseSunsetHint": MessageLookupByLibrary.simpleMessage(
      "毎日 6:00 にライト、18:00 にダークへ切り替えます。",
    ),
    "appearanceTextSize": MessageLookupByLibrary.simpleMessage("文字サイズ"),
    "appearanceThemeHelp": MessageLookupByLibrary.simpleMessage(
      "「マイテーマ」を長押しすると名前の変更や削除ができます",
    ),
    "appearanceThemeHelpDesktop": MessageLookupByLibrary.simpleMessage(
      "「マイテーマ」を右クリックすると名前の変更や削除ができます",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを追加"),
    "applied": MessageLookupByLibrary.simpleMessage("適用しました"),
    "applyNow": MessageLookupByLibrary.simpleMessage("今すぐ適用"),
    "arguments": MessageLookupByLibrary.simpleMessage("引数"),
    "authentication": MessageLookupByLibrary.simpleMessage("認証"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "認証が有効な間、システムプロキシは適用されません。",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("許可"),
    "authorized": MessageLookupByLibrary.simpleMessage("許可済み"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoChangePort": MessageLookupByLibrary.simpleMessage("空いているポートに変更"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("更新の自動チェック"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("接続を自動的に閉じる"),
    "autoInclude": MessageLookupByLibrary.simpleMessage("自動で含める"),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自動起動"),
    "autoRoute": MessageLookupByLibrary.simpleMessage("自動ルート"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動実行"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "自動実行はアプリを開いたときにプロキシを開始します。",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを自動設定"),
    "autoSwitchNotice": MessageLookupByLibrary.simpleMessage("回線切替のお知らせ"),
    "autoSwitchNoticeBody": m4,
    "autoSwitchNoticeDescription": MessageLookupByLibrary.simpleMessage(
      "自動グループが回線を切り替えたときに軽いヒントを表示します。",
    ),
    "autoSwitchNoticeFailedBody": m5,
    "autoSwitchNoticeTimeoutBody": m6,
    "autoSwitchNoticeTitle": m7,
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔"),
    "back": MessageLookupByLibrary.simpleMessage("戻る"),
    "backgroundAurora": MessageLookupByLibrary.simpleMessage("オーロラ"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage("背景のぼかし"),
    "backgroundCustomImage": MessageLookupByLibrary.simpleMessage("カスタム画像"),
    "backgroundDusk": MessageLookupByLibrary.simpleMessage("夕暮れ"),
    "backgroundGlobe": MessageLookupByLibrary.simpleMessage("グローブ"),
    "backgroundGold": MessageLookupByLibrary.simpleMessage("暖かな金色"),
    "backgroundHalo": MessageLookupByLibrary.simpleMessage("光輪"),
    "backgroundMist": MessageLookupByLibrary.simpleMessage("朝霧"),
    "backgroundMountains": MessageLookupByLibrary.simpleMessage("山々"),
    "backgroundNebula": MessageLookupByLibrary.simpleMessage("星雲"),
    "backgroundOrbit": MessageLookupByLibrary.simpleMessage("軌道"),
    "backgroundOverlay": MessageLookupByLibrary.simpleMessage("オーバーレイの濃さ"),
    "backgroundOverlayLight": MessageLookupByLibrary.simpleMessage("薄い"),
    "backgroundOverlayStrong": MessageLookupByLibrary.simpleMessage("濃い"),
    "backgroundPlanet": MessageLookupByLibrary.simpleMessage("惑星"),
    "backgroundResidentialCheck": MessageLookupByLibrary.simpleMessage(
      "バックグラウンドで住宅回線を確認",
    ),
    "backgroundResidentialCheckDescription":
        MessageLookupByLibrary.simpleMessage(
          "バックグラウンドで10分ごとに現在の住宅回線出口を確認します。少量の通信量を使用します。",
        ),
    "backgroundSolid": MessageLookupByLibrary.simpleMessage("単色"),
    "backgroundStarfield": MessageLookupByLibrary.simpleMessage("星軌"),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage("バックアップと復元"),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "このバックアップは新しいバージョンのアプリで作成されています。アプリを更新してから復元してください",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("バックアップが完了しました"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("基本情報"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("基本ポリシー"),
    "batchImport": MessageLookupByLibrary.simpleMessage("一括インポート"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage("1 行に 1 項目"),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "1行に1つのリンクを入力してください",
    ),
    "batchPreviewTip": m8,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "1行に1つのURLを入力してください",
    ),
    "betaChannel": MessageLookupByLibrary.simpleMessage("ベータに参加"),
    "betaChannelConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "ベータ版は安定性が低い場合があります。「ベータに参加」をオフにするといつでも退出でき、その後は正式版のみ更新されます。",
    ),
    "betaChannelConfirmTitle": MessageLookupByLibrary.simpleMessage("ベータに参加"),
    "betaChannelDesc": MessageLookupByLibrary.simpleMessage(
      "新機能や新バージョンをいち早く体験できます。安定性が低い場合がありますが、いつでも退出できます。",
    ),
    "betaReleaseTitle": MessageLookupByLibrary.simpleMessage("ベータ版の更新があります"),
    "binaryData": MessageLookupByLibrary.simpleMessage("バイナリデータ"),
    "bind": MessageLookupByLibrary.simpleMessage("連携"),
    "bindCodeHint": MessageLookupByLibrary.simpleMessage("例: ABCD-EFGH"),
    "bindCodeInvalidError": MessageLookupByLibrary.simpleMessage(
      "バインドコードが無効または期限切れです。パネルで再発行してください。",
    ),
    "bindDevice": MessageLookupByLibrary.simpleMessage("この端末をバインド"),
    "bindDeviceLimitError": m9,
    "bindDeviceSuccess": MessageLookupByLibrary.simpleMessage("端末のバインドが完了しました"),
    "bindExistingNeedsUnbindError": MessageLookupByLibrary.simpleMessage(
      "この端末は既にバインドされています。先に現在のバインドを解除し、ネットワークを確認してから再試行してください。",
    ),
    "bindFromQrImage": MessageLookupByLibrary.simpleMessage("QRコード画像を選択"),
    "bindNetworkError": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーです。接続を確認して再試行してください。",
    ),
    "bindRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "試行回数が多すぎます。しばらくしてから再試行してください。",
    ),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("ブラックリストモード"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("QUIC をブロック"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("ボディ書き換え"),
    "brandName": MessageLookupByLibrary.simpleMessage("天機クラウド"),
    "brightness": MessageLookupByLibrary.simpleMessage("明度"),
    "businessAccentColor": MessageLookupByLibrary.simpleMessage("アクセントカラー"),
    "businessAccount": MessageLookupByLibrary.simpleMessage("アカウント"),
    "businessActivity": MessageLookupByLibrary.simpleMessage("アクティビティ"),
    "businessActivityConnectionsEmpty": MessageLookupByLibrary.simpleMessage(
      "接続するとここにリアルタイムの接続が表示されます",
    ),
    "businessActivityDesc": MessageLookupByLibrary.simpleMessage(
      "Runtime logs, connections, DNS queries",
    ),
    "businessAdvancedFootnote": MessageLookupByLibrary.simpleMessage(
      "通常は変更不要です。誤った値は接続できなくなる可能性がありますが、ここでいつでも既定値に戻せます。",
    ),
    "businessAiServiceLabel": MessageLookupByLibrary.simpleMessage("AI サービス"),
    "businessAiServices": MessageLookupByLibrary.simpleMessage(
      "ChatGPT · Claude",
    ),
    "businessAllLines": MessageLookupByLibrary.simpleMessage("すべての回線"),
    "businessAllowBypassDescription": MessageLookupByLibrary.simpleMessage(
      "選択したアプリを VPN の対象外にします。",
    ),
    "businessAppProxyTitle": MessageLookupByLibrary.simpleMessage("アプリ別プロキシ"),
    "businessAuthorizeTun": MessageLookupByLibrary.simpleMessage("仮想アダプターを承認"),
    "businessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Windows へのサインイン後、バックグラウンドで実行",
    ),
    "businessAutoLaunchTitle": MessageLookupByLibrary.simpleMessage("起動時に自動起動"),
    "businessAutoRunDesc": MessageLookupByLibrary.simpleMessage("前回の回線とモードを使用"),
    "businessAutoRunTitle": MessageLookupByLibrary.simpleMessage("起動後に自動接続"),
    "businessAutoTest": MessageLookupByLibrary.simpleMessage("自動テスト"),
    "businessBackupDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルとアプリ設定をバックアップファイルに保存します。",
    ),
    "businessBackupNow": MessageLookupByLibrary.simpleMessage("今すぐバックアップ"),
    "businessCards": MessageLookupByLibrary.simpleMessage("カード"),
    "businessChangeLine": MessageLookupByLibrary.simpleMessage("回線を変更"),
    "businessCheckedAt": m10,
    "businessChooseLine": MessageLookupByLibrary.simpleMessage("回線を変更"),
    "businessClickToConnect": MessageLookupByLibrary.simpleMessage("クリックして接続"),
    "businessClientVersion": MessageLookupByLibrary.simpleMessage(
      "クライアントバージョン",
    ),
    "businessClientVersionDesc": MessageLookupByLibrary.simpleMessage(
      "現在インストールされているクライアントバージョン",
    ),
    "businessCloseAllConnections": MessageLookupByLibrary.simpleMessage(
      "すべて閉じる",
    ),
    "businessCloseWindow": MessageLookupByLibrary.simpleMessage("ウィンドウを閉じるとき"),
    "businessConfigCount": m11,
    "businessConnectVia": m12,
    "businessConnectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "接続中 · クリックして切断",
    ),
    "businessContactSupport": MessageLookupByLibrary.simpleMessage("サポートに連絡"),
    "businessCopyErrorInfo": MessageLookupByLibrary.simpleMessage("エラー情報をコピー"),
    "businessCurrent": MessageLookupByLibrary.simpleMessage("現在"),
    "businessCurrentLine": MessageLookupByLibrary.simpleMessage("現在の回線"),
    "businessCurrentLineState": m13,
    "businessCurrentNode": MessageLookupByLibrary.simpleMessage("現在のノード"),
    "businessDashboardEditorHint": MessageLookupByLibrary.simpleMessage(
      "ドラッグで並べ替え。接続と出口モードは上部に固定されます。",
    ),
    "businessDatacenter": MessageLookupByLibrary.simpleMessage("データセンター"),
    "businessDelayTestShort": MessageLookupByLibrary.simpleMessage("速度測定"),
    "businessDelayTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "businessDeleteSubscriptionConfirm": MessageLookupByLibrary.simpleMessage(
      "現在のサブスクリプションを削除しますか？",
    ),
    "businessDetectedAt": MessageLookupByLibrary.simpleMessage("検出"),
    "businessDeveloperOptionsDescription": MessageLookupByLibrary.simpleMessage(
      "これらのオプションは問題の診断に使います。通常は変更する必要はありません。",
    ),
    "businessDeveloperOptionsTitle": MessageLookupByLibrary.simpleMessage(
      "開発者向けオプション",
    ),
    "businessDisclaimerAgree": MessageLookupByLibrary.simpleMessage("同意して続行"),
    "businessDisclaimerAndPrivacy": MessageLookupByLibrary.simpleMessage(
      "免責事項とプライバシー",
    ),
    "businessDisclaimerSubtitle": MessageLookupByLibrary.simpleMessage(
      "初回起動時に表示されます",
    ),
    "businessDisclaimerTitle": MessageLookupByLibrary.simpleMessage(
      "使用前にお読みください",
    ),
    "businessDisconnect": MessageLookupByLibrary.simpleMessage("切断"),
    "businessDnsFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "businessDnsProxyResolved": MessageLookupByLibrary.simpleMessage("プロキシで解決"),
    "businessDnsSucceeded": MessageLookupByLibrary.simpleMessage("成功"),
    "businessEnableRules": MessageLookupByLibrary.simpleMessage(
      "スマートルーティングを有効化",
    ),
    "businessErrorSolutions": MessageLookupByLibrary.simpleMessage(
      "次の方法をお試しください",
    ),
    "businessErrorStepChangePort": MessageLookupByLibrary.simpleMessage(
      "設定 → インバウンドとポートでポートを変更する",
    ),
    "businessErrorStepClosePort": MessageLookupByLibrary.simpleMessage(
      "ポート 7890 を使用中のプログラムを終了して天機雲を再起動する",
    ),
    "businessEveryHours": m14,
    "businessExitAnomaly": MessageLookupByLibrary.simpleMessage(
      "回線に異常があります。サポートにお問い合わせください",
    ),
    "businessExitCheckPassed": MessageLookupByLibrary.simpleMessage(
      "出口確認に成功しました",
    ),
    "businessExitCountryMismatch": m15,
    "businessExitKindMismatch": MessageLookupByLibrary.simpleMessage(
      "出口の種類が選択した回線と一致しません",
    ),
    "businessExitMismatchNotice": m16,
    "businessExitProbeDescription": MessageLookupByLibrary.simpleMessage(
      "出口チェックの結果がありません。プロキシは動作中の可能性があります。再確認するか、診断を実行してください。",
    ),
    "businessExitProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "出口を確認できません",
    ),
    "businessExitVerified": MessageLookupByLibrary.simpleMessage(
      "接続済み · 出口検証済み",
    ),
    "businessExitVerifiedDetail": m17,
    "businessExitVerifiedShort": MessageLookupByLibrary.simpleMessage(
      "出口を確認済み",
    ),
    "businessExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "プランの期限切れ。更新後すぐに復元します。",
    ),
    "businessExpiryDate": m18,
    "businessExpiryDateLabel": MessageLookupByLibrary.simpleMessage("有効期限"),
    "businessFollowSystem": MessageLookupByLibrary.simpleMessage("システムに従う"),
    "businessGeoEveryDay": MessageLookupByLibrary.simpleMessage("毎日"),
    "businessGeoEveryHours": m19,
    "businessGroupHeader": MessageLookupByLibrary.simpleMessage("グループ"),
    "businessGroupLocked": MessageLookupByLibrary.simpleMessage("ロック中"),
    "businessHelp": MessageLookupByLibrary.simpleMessage("ヘルプ"),
    "businessHome": MessageLookupByLibrary.simpleMessage("ホーム"),
    "businessHotkeyHint": MessageLookupByLibrary.simpleMessage(
      "行を選択してショートカットを設定または変更",
    ),
    "businessImportAgain": MessageLookupByLibrary.simpleMessage("再インポート"),
    "businessImportRenew": MessageLookupByLibrary.simpleMessage("更新"),
    "businessInstalled": MessageLookupByLibrary.simpleMessage("Installed"),
    "businessIntercept": MessageLookupByLibrary.simpleMessage("ブロック"),
    "businessKernelRestart": MessageLookupByLibrary.simpleMessage("コアを再起動"),
    "businessKernelStartFailed": MessageLookupByLibrary.simpleMessage(
      "天机云サービスを起動できませんでした",
    ),
    "businessKernelUptime": MessageLookupByLibrary.simpleMessage("稼働時間"),
    "businessLegal": MessageLookupByLibrary.simpleMessage("法律情報"),
    "businessLineColumnsAuto": MessageLookupByLibrary.simpleMessage("自動"),
    "businessLineColumnsOne": MessageLookupByLibrary.simpleMessage("1列"),
    "businessLineColumnsThree": MessageLookupByLibrary.simpleMessage("3列"),
    "businessLineColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "1行あたりの列数",
    ),
    "businessLineColumnsTwo": MessageLookupByLibrary.simpleMessage("2列"),
    "businessLineCount": MessageLookupByLibrary.simpleMessage("件"),
    "businessLineFailed": MessageLookupByLibrary.simpleMessage(
      "回線の切り替えを完了できませんでした。再試行してください。",
    ),
    "businessLineGroupOrder": MessageLookupByLibrary.simpleMessage("グループの並び替え"),
    "businessLineGroupOrderHint": MessageLookupByLibrary.simpleMessage(
      "ハンドルをドラッグして上部グループタブの順序を変更できます。",
    ),
    "businessLineLayoutTitle": MessageLookupByLibrary.simpleMessage("表示レイアウト"),
    "businessLineSelectionHint": MessageLookupByLibrary.simpleMessage(
      "選んだ回線を自動で確認します。",
    ),
    "businessLineSelectionHintShort": MessageLookupByLibrary.simpleMessage(
      "選んだ回線を自動で確認します。",
    ),
    "businessLineTitle": MessageLookupByLibrary.simpleMessage("既定の回線"),
    "businessLines": MessageLookupByLibrary.simpleMessage("回線"),
    "businessLinesEmpty": MessageLookupByLibrary.simpleMessage(
      "回線が読み込まれていません。サブスクリプションを確認してください。",
    ),
    "businessLinesLoading": MessageLookupByLibrary.simpleMessage(
      "利用可能な回線を読み込み中…",
    ),
    "businessLocalDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Printers, NAS, and other local devices bypass the proxy",
    ),
    "businessLocalDirectDescMobile": MessageLookupByLibrary.simpleMessage(
      "プリンターや NAS などはプロキシを使いません",
    ),
    "businessLocalExport": MessageLookupByLibrary.simpleMessage(
      "ローカルファイルにエクスポート",
    ),
    "businessLocalPorts": MessageLookupByLibrary.simpleMessage("ローカルポート"),
    "businessLocked": MessageLookupByLibrary.simpleMessage("固定"),
    "businessLockedExit": MessageLookupByLibrary.simpleMessage("出口を固定"),
    "businessMainlandDirect": MessageLookupByLibrary.simpleMessage("中国本土直通"),
    "businessManage": MessageLookupByLibrary.simpleMessage("管理"),
    "businessManualSelect": MessageLookupByLibrary.simpleMessage("手動選択"),
    "businessMine": MessageLookupByLibrary.simpleMessage("マイ"),
    "businessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "トレイアイコンに接続状態を常に表示",
    ),
    "businessMinimizeToTray": MessageLookupByLibrary.simpleMessage("トレイに最小化"),
    "businessMitmWarning": MessageLookupByLibrary.simpleMessage(
      "MITM は一致するドメインの HTTPS トラフィックを復号します。信頼できるモジュールでのみ有効にしてください。",
    ),
    "businessMonthTraffic": MessageLookupByLibrary.simpleMessage("この端末の通信統計"),
    "businessMonthUsed": MessageLookupByLibrary.simpleMessage("今月の使用量"),
    "businessMoreAppearance": MessageLookupByLibrary.simpleMessage(
      "その他の外観オプション",
    ),
    "businessMultiplier": m20,
    "businessNetworkStack": MessageLookupByLibrary.simpleMessage("ネットワークスタック"),
    "businessNoExitInfo": MessageLookupByLibrary.simpleMessage("出口情報なし"),
    "businessNoSubscription": MessageLookupByLibrary.simpleMessage(
      "まだデバイスがバインドされていません",
    ),
    "businessNotConnected": MessageLookupByLibrary.simpleMessage("未接続"),
    "businessNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "businessNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "businessOnDemandConnection": MessageLookupByLibrary.simpleMessage(
      "オンデマンド接続",
    ),
    "businessOnDemandConnectionDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect automatically when the chosen Wi-Fi is connected",
    ),
    "businessOnDemandEmpty": MessageLookupByLibrary.simpleMessage(
      "Wi-Fiネットワークを追加すると、接続時にアプリを一時停止できます。",
    ),
    "businessOnboardingFactDashboard": MessageLookupByLibrary.simpleMessage(
      "ダッシュボードで接続統計を確認",
    ),
    "businessOnboardingFactImport": MessageLookupByLibrary.simpleMessage(
      "デバイスを追加して回線を取得",
    ),
    "businessOnboardingFactStatus": MessageLookupByLibrary.simpleMessage(
      "回線の接続状態を確認",
    ),
    "businessOnboardingFailedChangeLink": MessageLookupByLibrary.simpleMessage(
      "別のサブスクリプションリンクを使う",
    ),
    "businessOnboardingFailedDays": m21,
    "businessOnboardingFailedExpiredDescription": m22,
    "businessOnboardingFailedExpiredTitle":
        MessageLookupByLibrary.simpleMessage("このサブスクリプションは有効期限切れです"),
    "businessOnboardingFailedPackage": MessageLookupByLibrary.simpleMessage(
      "プラン",
    ),
    "businessOnboardingFailedPastedUrl": MessageLookupByLibrary.simpleMessage(
      "貼り付けたリンク",
    ),
    "businessOnboardingFailedRenew": MessageLookupByLibrary.simpleMessage(
      "更新する",
    ),
    "businessOnboardingFailedRetainedConfig":
        MessageLookupByLibrary.simpleMessage(
          "以前の設定は保持されており、クライアントは引き続き利用できます。",
        ),
    "businessOnboardingFailedRetry": MessageLookupByLibrary.simpleMessage(
      "再確認",
    ),
    "businessOnboardingFailedStatus": MessageLookupByLibrary.simpleMessage(
      "状態",
    ),
    "businessOnboardingFailedStep": m23,
    "businessOnboardingHeroTitle": MessageLookupByLibrary.simpleMessage(
      "3ステップで天機雲に接続",
    ),
    "businessOnboardingImportConnect": MessageLookupByLibrary.simpleMessage(
      "インポートして接続",
    ),
    "businessOnboardingScanFile": MessageLookupByLibrary.simpleMessage(
      "QRコードをスキャン / ファイルを選択",
    ),
    "businessOnboardingUrlHint": MessageLookupByLibrary.simpleMessage(
      "天機雲のリンクを貼り付け",
    ),
    "businessOnboardingUrlLabel": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンク",
    ),
    "businessOpenSource": MessageLookupByLibrary.simpleMessage("オープンソースライセンス"),
    "businessOpenSourceDescription": MessageLookupByLibrary.simpleMessage(
      "FlClash ベース · GPL-3.0",
    ),
    "businessOpenSourceProjects": MessageLookupByLibrary.simpleMessage(
      "Project · Core · FlClash",
    ),
    "businessOrdinaryWebExit": MessageLookupByLibrary.simpleMessage(
      "一般ウェブサイトの出口",
    ),
    "businessOutboundLabel": MessageLookupByLibrary.simpleMessage("出力"),
    "businessOverrideSettings": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの上書き",
    ),
    "businessPersonalizationTitle": MessageLookupByLibrary.simpleMessage(
      "外観とカスタマイズ",
    ),
    "businessPortConflictTip": MessageLookupByLibrary.simpleMessage(
      "ポート 7890 は他のプログラムが使用中のため、天機雲は待ち受けできません。ネットワーク設定は変更されていないため、通常どおり閲覧できます。",
    ),
    "businessPrivacyTerms": MessageLookupByLibrary.simpleMessage(
      "プライバシーポリシー · 利用規約",
    ),
    "businessProfileAddAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "自動更新",
    ),
    "businessProfileAddClipboardRecognized":
        MessageLookupByLibrary.simpleMessage(
          "クリップボードから Tianji Cloud のリンクを検出しました",
        ),
    "businessProfileAddCustomDescription": MessageLookupByLibrary.simpleMessage(
      "既存のサブスクリプションにルールを追加",
    ),
    "businessProfileAddCustomTitle": MessageLookupByLibrary.simpleMessage(
      "カスタム設定",
    ),
    "businessProfileAddFileDescription": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "businessProfileAddFileTitle": MessageLookupByLibrary.simpleMessage(
      "ローカルファイル",
    ),
    "businessProfileAddLinkDescription": MessageLookupByLibrary.simpleMessage(
      "ユーザーパネルからコピー",
    ),
    "businessProfileAddLinkTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンク",
    ),
    "businessProfileAddMoreOptions": MessageLookupByLibrary.simpleMessage(
      "その他のオプション",
    ),
    "businessProfileAddNameHint": MessageLookupByLibrary.simpleMessage(
      "空欄の場合はサブスクリプション内のプラン名を使用",
    ),
    "businessProfileAddNameLabel": MessageLookupByLibrary.simpleMessage(
      "名前（任意）",
    ),
    "businessProfileAddSubmit": MessageLookupByLibrary.simpleMessage(
      "インポートして検証",
    ),
    "businessProfileAddTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを追加",
    ),
    "businessProfileAddUrlHint": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクを貼り付け",
    ),
    "businessProfileAddUrlLabel": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンク",
    ),
    "businessProfileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "インポート時に検証します。解析に失敗しても現在の設定は上書きされません。",
    ),
    "businessProfileEditDelete": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションを削除",
    ),
    "businessProfileEditDeleteDescription":
        MessageLookupByLibrary.simpleMessage(
          "この端末の設定のみ削除します。Tianji Cloud アカウントとプランには影響しません。",
        ),
    "businessProfileEditDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを削除",
    ),
    "businessProfileEditExpire": MessageLookupByLibrary.simpleMessage("有効期限"),
    "businessProfileEditExtendDescription":
        MessageLookupByLibrary.simpleMessage("有効なオーバーライド："),
    "businessProfileEditExtendSuffix": MessageLookupByLibrary.simpleMessage(
      " 件",
    ),
    "businessProfileEditExtensionTitle": MessageLookupByLibrary.simpleMessage(
      "拡張オーバーライドとスクリプト",
    ),
    "businessProfileEditGroupCountSuffix": MessageLookupByLibrary.simpleMessage(
      " グループ",
    ),
    "businessProfileEditHide": MessageLookupByLibrary.simpleMessage("非表示"),
    "businessProfileEditLineCountSeparator":
        MessageLookupByLibrary.simpleMessage(" 件 · "),
    "businessProfileEditLineLabel": MessageLookupByLibrary.simpleMessage("回線"),
    "businessProfileEditManage": MessageLookupByLibrary.simpleMessage("管理"),
    "businessProfileEditOpen": MessageLookupByLibrary.simpleMessage("開く"),
    "businessProfileEditPlan": MessageLookupByLibrary.simpleMessage("プラン"),
    "businessProfileEditPreviewDescription":
        MessageLookupByLibrary.simpleMessage(
          "読み取り専用プレビューです。変更にはカスタム設定を使用してください。",
        ),
    "businessProfileEditPrivacy": MessageLookupByLibrary.simpleMessage(
      "このリンクには個人トークンが含まれています。共有しないでください。",
    ),
    "businessProfileEditRawTitle": MessageLookupByLibrary.simpleMessage(
      "元の設定を表示",
    ),
    "businessProfileEditRenew": MessageLookupByLibrary.simpleMessage(
      "更新 / アップグレード",
    ),
    "businessProfileEditShow": MessageLookupByLibrary.simpleMessage("表示"),
    "businessProfileEditSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "プラン情報",
    ),
    "businessProfileEditTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを編集",
    ),
    "businessProfilesSortDescription": MessageLookupByLibrary.simpleMessage(
      "ドラッグして順序を変更します。先にあるサブスクリプションがダッシュボードとトレイに優先表示されます。",
    ),
    "businessProfilesSortTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの順序を変更",
    ),
    "businessProvidersTitle": MessageLookupByLibrary.simpleMessage(
      "プロキシセットとルールセット",
    ),
    "businessProxyCardDensity": MessageLookupByLibrary.simpleMessage(
      "プロキシカードの密度",
    ),
    "businessProxyCheckedGroup": m24,
    "businessProxyDnsRemote": MessageLookupByLibrary.simpleMessage(
      "プロキシ通信のドメインは回線側で解決されます",
    ),
    "businessProxyIcons": MessageLookupByLibrary.simpleMessage("プロキシアイコン"),
    "businessProxyNextConnection": MessageLookupByLibrary.simpleMessage(
      "変更は次回の接続時に反映されます",
    ),
    "businessProxyProviders": MessageLookupByLibrary.simpleMessage("プロキシセット"),
    "businessProxyReconnect": MessageLookupByLibrary.simpleMessage("今すぐ再接続"),
    "businessProxySearchHint": MessageLookupByLibrary.simpleMessage("アプリを検索"),
    "businessProxySelectedBypass": MessageLookupByLibrary.simpleMessage(
      "チェックしたアプリはプロキシを迂回",
    ),
    "businessProxySelectedCount": m25,
    "businessProxySelectedOnly": MessageLookupByLibrary.simpleMessage(
      "チェックしたアプリのみプロキシ",
    ),
    "businessProxyTraffic": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "businessProxyUncheckedGroup": MessageLookupByLibrary.simpleMessage("未選択"),
    "businessRecheck": MessageLookupByLibrary.simpleMessage("再確認"),
    "businessRegionAT": MessageLookupByLibrary.simpleMessage("オーストリア"),
    "businessRegionAU": MessageLookupByLibrary.simpleMessage("オーストラリア"),
    "businessRegionBE": MessageLookupByLibrary.simpleMessage("ベルギー"),
    "businessRegionBR": MessageLookupByLibrary.simpleMessage("ブラジル"),
    "businessRegionCA": MessageLookupByLibrary.simpleMessage("カナダ"),
    "businessRegionCO": MessageLookupByLibrary.simpleMessage("コロンビア"),
    "businessRegionCZ": MessageLookupByLibrary.simpleMessage("チェコ"),
    "businessRegionDE": MessageLookupByLibrary.simpleMessage("ドイツ"),
    "businessRegionFR": MessageLookupByLibrary.simpleMessage("フランス"),
    "businessRegionGB": MessageLookupByLibrary.simpleMessage("イギリス"),
    "businessRegionHK": MessageLookupByLibrary.simpleMessage("香港"),
    "businessRegionIT": MessageLookupByLibrary.simpleMessage("イタリア"),
    "businessRegionJP": MessageLookupByLibrary.simpleMessage("日本"),
    "businessRegionKR": MessageLookupByLibrary.simpleMessage("韓国"),
    "businessRegionLocalDns": MessageLookupByLibrary.simpleMessage(
      "中国本土のドメインはローカル DNS で解決されます",
    ),
    "businessRegionRO": MessageLookupByLibrary.simpleMessage("ルーマニア"),
    "businessRegionSE": MessageLookupByLibrary.simpleMessage("スウェーデン"),
    "businessRegionSG": MessageLookupByLibrary.simpleMessage("シンガポール"),
    "businessRegionTW": MessageLookupByLibrary.simpleMessage("台湾"),
    "businessRegionUS": MessageLookupByLibrary.simpleMessage("アメリカ"),
    "businessRemainingLabel": MessageLookupByLibrary.simpleMessage("残り"),
    "businessReplace": MessageLookupByLibrary.simpleMessage("変更"),
    "businessResidential": MessageLookupByLibrary.simpleMessage("住宅"),
    "businessResidentialBroadband": MessageLookupByLibrary.simpleMessage(
      "住宅用ブロードバンド",
    ),
    "businessResidentialCheckDesc": MessageLookupByLibrary.simpleMessage(
      "Warn when the residential exit is abnormal",
    ),
    "businessResidentialLockedHint": m26,
    "businessResidentialModeTitle": MessageLookupByLibrary.simpleMessage(
      "住宅回線の出口方式",
    ),
    "businessResidentialShort": MessageLookupByLibrary.simpleMessage("住宅"),
    "businessRestoreAction": MessageLookupByLibrary.simpleMessage("復元…"),
    "businessRestoreFromFileWebDav": MessageLookupByLibrary.simpleMessage(
      "ファイルまたは WebDAV から復元",
    ),
    "businessRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "既定の回線だけ変更し、他のルールはそのままです。",
    ),
    "businessRuleModeRequired": MessageLookupByLibrary.simpleMessage(
      "スマートルーティングが無効のため、この既定の回線は現在適用されていません。",
    ),
    "businessRuleProviders": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "businessScanPrompt": MessageLookupByLibrary.simpleMessage(
      "バインド用 QR コードを枠内に入れてください",
    ),
    "businessSearchEscClose": MessageLookupByLibrary.simpleMessage("Esc で閉じる"),
    "businessSearchFilterHint": MessageLookupByLibrary.simpleMessage(
      "Only lines matching a name or region are shown",
    ),
    "businessSearchHint": MessageLookupByLibrary.simpleMessage("回線名または地域を検索"),
    "businessSearchNoMatchHint": MessageLookupByLibrary.simpleMessage(
      "Try another keyword, such as a region or a line name",
    ),
    "businessSearchResultCount": m27,
    "businessSelected": MessageLookupByLibrary.simpleMessage("選択中"),
    "businessSelectionStale": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションまたはモードが変わりました。回線選択を開き直してください。",
    ),
    "businessSettingsAboutAndUpdate": MessageLookupByLibrary.simpleMessage(
      "情報とアップデート",
    ),
    "businessSettingsAdvanced": MessageLookupByLibrary.simpleMessage("詳細"),
    "businessSettingsAdvancedSummary": MessageLookupByLibrary.simpleMessage(
      "接続、ルールと上書き、ネットワークアクティビティ",
    ),
    "businessSettingsAppearance": MessageLookupByLibrary.simpleMessage("外観"),
    "businessSettingsBehavior": MessageLookupByLibrary.simpleMessage("動作"),
    "businessSettingsChannelBeta": MessageLookupByLibrary.simpleMessage(
      "Beta channel",
    ),
    "businessSettingsChannelStable": MessageLookupByLibrary.simpleMessage(
      "Stable channel",
    ),
    "businessSettingsCommon": MessageLookupByLibrary.simpleMessage("よく使う項目"),
    "businessSettingsGeneralSummary": MessageLookupByLibrary.simpleMessage(
      "言語、通知、プライバシー",
    ),
    "businessSettingsGeoData": MessageLookupByLibrary.simpleMessage("Geo データ"),
    "businessSettingsGeoDataDesc": MessageLookupByLibrary.simpleMessage("自動更新"),
    "businessSettingsHotkeys": MessageLookupByLibrary.simpleMessage("ショートカット"),
    "businessSettingsIcons": MessageLookupByLibrary.simpleMessage("アイコン"),
    "businessSettingsInboundPorts": MessageLookupByLibrary.simpleMessage(
      "受信とポート",
    ),
    "businessSettingsInboundPortsDesc": MessageLookupByLibrary.simpleMessage(
      "ポート、LAN プロキシ、外部コントローラー、認証",
    ),
    "businessSettingsKernelOptions": MessageLookupByLibrary.simpleMessage(
      "コアオプション",
    ),
    "businessSettingsKernelOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "テスト URL、統一遅延、TCP 並列、Hosts",
    ),
    "businessSettingsNetworkAdvanced": MessageLookupByLibrary.simpleMessage(
      "ネットワーク（詳細）",
    ),
    "businessSettingsNetworkSummary": MessageLookupByLibrary.simpleMessage(
      "IPv6, LAN direct, residential check",
    ),
    "businessSettingsOther": MessageLookupByLibrary.simpleMessage("その他"),
    "businessSettingsPrivacy": MessageLookupByLibrary.simpleMessage("プライバシー"),
    "businessSettingsReminders": MessageLookupByLibrary.simpleMessage("リマインダー"),
    "businessSettingsRules": MessageLookupByLibrary.simpleMessage("ルールと上書き"),
    "businessSettingsRulesAndKernel": MessageLookupByLibrary.simpleMessage(
      "ルールとコア",
    ),
    "businessSettingsRulesDesc": MessageLookupByLibrary.simpleMessage(
      "追加ルール、スクリプト、ルールセット、フィルター、プロキシ",
    ),
    "businessSettingsStartup": MessageLookupByLibrary.simpleMessage("起動"),
    "businessSettingsStartupWindow": MessageLookupByLibrary.simpleMessage(
      "起動とウィンドウ",
    ),
    "businessSettingsTroubleshoot": MessageLookupByLibrary.simpleMessage(
      "トラブルシューティング",
    ),
    "businessSettingsTroubleshootAndSystem":
        MessageLookupByLibrary.simpleMessage("トラブルシューティングとシステム"),
    "businessSettingsTun": MessageLookupByLibrary.simpleMessage("仮想アダプターの設定"),
    "businessSettingsTunDescDesktop": MessageLookupByLibrary.simpleMessage(
      "ネットワークスタック、送信アダプター、MTU、ルート",
    ),
    "businessSettingsTunDescMobile": MessageLookupByLibrary.simpleMessage(
      "ネットワークスタック、MTU、ルート",
    ),
    "businessSettingsUpdateSummary": MessageLookupByLibrary.simpleMessage(
      "Beta, auto-update, version",
    ),
    "businessSilentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start without showing the main window",
    ),
    "businessSmartRouting": MessageLookupByLibrary.simpleMessage("スマートルーティング"),
    "businessSortByDelay": MessageLookupByLibrary.simpleMessage("遅延順に並べ替え"),
    "businessSortDefault": MessageLookupByLibrary.simpleMessage("並び替え：デフォルト"),
    "businessSortDelay": MessageLookupByLibrary.simpleMessage("並び替え：遅延"),
    "businessStartingService": MessageLookupByLibrary.simpleMessage(
      "サービスを起動中…",
    ),
    "businessStatusActive": MessageLookupByLibrary.simpleMessage("有効"),
    "businessStatusExpiringSoon": MessageLookupByLibrary.simpleMessage(
      "まもなく期限切れ",
    ),
    "businessSubscriptionAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの自動更新",
    ),
    "businessSubscriptionAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "回線の変更後に自動で更新",
    ),
    "businessSubscriptionDetails": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの詳細",
    ),
    "businessSubscriptionUpdatedAt": m28,
    "businessSubscriptions": MessageLookupByLibrary.simpleMessage("サブスクリプション"),
    "businessSubstitutedCategories": m29,
    "businessSwitchConfirmBody": MessageLookupByLibrary.simpleMessage(
      "切り替えると、プロキシを使う接続は一時的に再接続します。",
    ),
    "businessSwitchConfirmTitle": m30,
    "businessSwitchMode": MessageLookupByLibrary.simpleMessage("モードを切り替え"),
    "businessSystemProxyDescription": MessageLookupByLibrary.simpleMessage(
      "HTTP 通信をシステムプロキシ経由にします。",
    ),
    "businessSystemProxyHttp": MessageLookupByLibrary.simpleMessage(
      "アプリに HTTP プロキシを提供",
    ),
    "businessSystemProxyTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Only apps that honor the system proxy (browsers, etc.)",
    ),
    "businessTapToConnect": MessageLookupByLibrary.simpleMessage("タップして接続"),
    "businessTestAll": MessageLookupByLibrary.simpleMessage("すべて測定"),
    "businessToolsAppearance": MessageLookupByLibrary.simpleMessage("外観モード"),
    "businessToolsAppearanceLanguage": MessageLookupByLibrary.simpleMessage(
      "外観と言語",
    ),
    "businessToolsConnectionRequests": MessageLookupByLibrary.simpleMessage(
      "接続とリクエスト",
    ),
    "businessToolsGeneral": MessageLookupByLibrary.simpleMessage("一般"),
    "businessToolsLocalDirect": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワーク機器を直接接続",
    ),
    "businessToolsPerAppProxy": MessageLookupByLibrary.simpleMessage(
      "アプリごとのプロキシ",
    ),
    "businessToolsRuntimeLogs": MessageLookupByLibrary.simpleMessage("実行ログ"),
    "businessToolsSimplifiedChinese": MessageLookupByLibrary.simpleMessage(
      "簡体字中国語",
    ),
    "businessTrafficNotOnTianji": MessageLookupByLibrary.simpleMessage(
      "通信が天机回線を経由していません",
    ),
    "businessTrafficPerMonth": m31,
    "businessTrafficScope": MessageLookupByLibrary.simpleMessage(
      "この端末の統計 · サブスクリプション使用量には含まれません",
    ),
    "businessTrafficTotal": m32,
    "businessTunCaption": MessageLookupByLibrary.simpleMessage("すべてのアプリ通信を処理"),
    "businessTunDevice": MessageLookupByLibrary.simpleMessage("アダプター名"),
    "businessTunExcludedRoutes": MessageLookupByLibrary.simpleMessage("除外ルート"),
    "businessTunMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "businessTunRouteCount": MessageLookupByLibrary.simpleMessage("件"),
    "businessTunStackGvisorDescription": MessageLookupByLibrary.simpleMessage(
      "TCP と UDP に gVisor のユーザー空間スタックを使用",
    ),
    "businessTunStackMipsDescription": MessageLookupByLibrary.simpleMessage(
      "TCP と UDP にユーザー空間スタック mipstack を使用",
    ),
    "businessTunStackMixed": MessageLookupByLibrary.simpleMessage("混合"),
    "businessTunStackMixedDescription": MessageLookupByLibrary.simpleMessage(
      "TCP はシステムスタック、UDP は gVisor を使用し、互換性に優れます",
    ),
    "businessTunStackSystemDescription": MessageLookupByLibrary.simpleMessage(
      "TCP と UDP に OS のネットワークスタックを使用",
    ),
    "businessTunTakeoverDescription": MessageLookupByLibrary.simpleMessage(
      "仮想アダプターがターミナル、ゲーム、システムプロキシを使わないアプリを含むすべてのアプリの通信を処理します。システムサービスを管理者権限で実行してください。",
    ),
    "businessTunTakeoverMode": MessageLookupByLibrary.simpleMessage(
      "通信の引き継ぎ方法",
    ),
    "businessTunTakeoverRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended · All apps go through Tianji Cloud, including games and the command line",
    ),
    "businessTunUnauthorizedTitle": MessageLookupByLibrary.simpleMessage(
      "仮想アダプター未承認",
    ),
    "businessTypographyLayout": MessageLookupByLibrary.simpleMessage(
      "文字とレイアウト",
    ),
    "businessUnboundDescription": MessageLookupByLibrary.simpleMessage(
      "デバイスをバインドすると、プラン・残り日数・通信量がここに表示されます。",
    ),
    "businessUpdateAvailable": m33,
    "businessUpdateDaily": MessageLookupByLibrary.simpleMessage("毎日"),
    "businessUpdateHour1": MessageLookupByLibrary.simpleMessage("1 時間ごと"),
    "businessUpdateHour12": MessageLookupByLibrary.simpleMessage("12 時間ごと"),
    "businessUpdateHour6": MessageLookupByLibrary.simpleMessage("6 時間ごと"),
    "businessUsagePercent": m34,
    "businessVersion": MessageLookupByLibrary.simpleMessage("バージョン"),
    "businessViewDiagnostics": MessageLookupByLibrary.simpleMessage("診断を見る"),
    "businessVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "businessVpnPermission": MessageLookupByLibrary.simpleMessage(
      "初回接続時に VPN の許可が必要です",
    ),
    "businessWebDavBackup": MessageLookupByLibrary.simpleMessage(
      "WebDAV バックアップ",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "除外ドメインはシステムプロキシが有効な場合のみ適用されます。",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "プライベートアドレスをバイパス",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("キャッシュ"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("キャッシュアルゴリズム"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("キャッシュサイズ"),
    "cacheReleased": MessageLookupByLibrary.simpleMessage("キャッシュを解放しました"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QRコードをスキャンするには、システム設定でカメラへのアクセスを許可するか、アルバムからQRコード画像を選択してください。",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "カメラの権限が必要です",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage("カメラを使用できません"),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("すべて選択解除"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("保存できません"),
    "certificate": MessageLookupByLibrary.simpleMessage("証明書"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "プロキシの切り替えに失敗したため、前回の選択に戻しました",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage("破壊的変更"),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("新機能"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("不具合修正"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("パフォーマンス"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("取り消し"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage("TLS証明書を検証"),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "TLS 証明書の検証を無効にすると、サブスクリプションとバックアップが中間者攻撃にさらされます。",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("更新を確認"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("すでに最新バージョンです"),
    "checkUpdateTooFrequent": MessageLookupByLibrary.simpleMessage(
      "更新の確認が頻繁すぎます。しばらくしてから再試行してください",
    ),
    "checkingExit": MessageLookupByLibrary.simpleMessage("出口を確認中…"),
    "chooseFile": MessageLookupByLibrary.simpleMessage("ファイルを選択"),
    "cipher": MessageLookupByLibrary.simpleMessage("暗号方式"),
    "clearData": MessageLookupByLibrary.simpleMessage("データを消去"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "すべてのプロファイル、設定、ローカルデータを削除してアプリを終了します。もう一度開くと最初から始められます。",
    ),
    "clearDataFailed": m35,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("DNSキャッシュをクリア"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "DNSキャッシュのクリアに失敗しました",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("検索をクリア"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "クライアントフィンガープリント",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("クリップボードへエクスポート"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("クリップボードからインポート"),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "クリップボードに有効なパッケージ名がありません",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーできませんでした。選択範囲が大きすぎる可能性があります",
    ),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "closeAllConnections": MessageLookupByLibrary.simpleMessage("すべての接続を閉じる"),
    "closeConnection": MessageLookupByLibrary.simpleMessage("接続を閉じる"),
    "closeConnections": MessageLookupByLibrary.simpleMessage("接続を閉じる"),
    "cloudBackupAutoDesc": MessageLookupByLibrary.simpleMessage(
      "設定とプリファレンスは自動的に Tianji クラウドへバックアップされます。サブスクリプション URL や鍵は送信されません。",
    ),
    "cloudBackupConflictDesc": MessageLookupByLibrary.simpleMessage(
      "別の端末が新しいバックアップをアップロードしています。上書きするか、先にクラウドから復元してください。",
    ),
    "cloudBackupConflictTitle": MessageLookupByLibrary.simpleMessage(
      "クラウドに新しいバックアップがあります",
    ),
    "cloudBackupNotFound": MessageLookupByLibrary.simpleMessage(
      "クラウドバックアップがありません",
    ),
    "cloudBackupNow": MessageLookupByLibrary.simpleMessage("今すぐバックアップ"),
    "cloudBackupOverwrite": MessageLookupByLibrary.simpleMessage("クラウドを上書き"),
    "cloudBackupRestoreFirst": MessageLookupByLibrary.simpleMessage("先に復元"),
    "cloudBackupRestorePreview": m36,
    "cloudBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Tianji クラウドバックアップ",
    ),
    "cloudBackupTooLarge": MessageLookupByLibrary.simpleMessage(
      "バックアップデータが 256 KiB の上限を超えています",
    ),
    "cloudRestoreNow": MessageLookupByLibrary.simpleMessage("クラウドから復元"),
    "color": MessageLookupByLibrary.simpleMessage("カラー"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("配色スタイル"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compact": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "compactSidebar": MessageLookupByLibrary.simpleMessage("コンパクトなサイドバー"),
    "compatible": MessageLookupByLibrary.simpleMessage("互換モード"),
    "confirm": MessageLookupByLibrary.simpleMessage("OK"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "すべてのデータを消去してもよろしいですか？",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "このプロキシグループを削除してもよろしいですか？",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "現在のウィンドウを閉じてもよろしいですか？",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "コアを強制クラッシュさせてもよろしいですか？",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage("輻輳制御"),
    "congestionController": MessageLookupByLibrary.simpleMessage("TCP 輻輳制御"),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 輻輳制御は mips スタックでのみ有効です。",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "connecting": MessageLookupByLibrary.simpleMessage("接続中…"),
    "connection": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionAddDomainRule": MessageLookupByLibrary.simpleMessage(
      "このドメインのルールを追加",
    ),
    "connectionBlockedLabel": MessageLookupByLibrary.simpleMessage("ブロック済み"),
    "connectionCloseThis": MessageLookupByLibrary.simpleMessage("この接続を閉じる"),
    "connectionGroup": MessageLookupByLibrary.simpleMessage("グループ"),
    "connectionLocalDevice": MessageLookupByLibrary.simpleMessage("このデバイス"),
    "connectionMatchedRule": MessageLookupByLibrary.simpleMessage("適用ルール"),
    "connectionProcessPath": MessageLookupByLibrary.simpleMessage("プロセスパス"),
    "connectionSearchHint": MessageLookupByLibrary.simpleMessage(
      "ドメイン、アプリ、ルールを検索",
    ),
    "connectionSniffedDomain": MessageLookupByLibrary.simpleMessage(
      "検出されたドメイン",
    ),
    "connectionSourceAddress": MessageLookupByLibrary.simpleMessage("送信元アドレス"),
    "connectionStartTime": MessageLookupByLibrary.simpleMessage("開始時刻"),
    "connectionStats": MessageLookupByLibrary.simpleMessage("接続統計"),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "ライブ接続、最近のリクエスト、DNS クエリ",
    ),
    "connectionSummary": m37,
    "connectionSustained": MessageLookupByLibrary.simpleMessage("経過"),
    "connectionTargetIp": MessageLookupByLibrary.simpleMessage("宛先 IP"),
    "connectionTrafficPath": MessageLookupByLibrary.simpleMessage("通信経路"),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionsAndRequests": MessageLookupByLibrary.simpleMessage("接続とリクエスト"),
    "connectionsLiveShort": MessageLookupByLibrary.simpleMessage("ライブ"),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続状態："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage("内容は空にできません"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "グローバル追加ルールを管理",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("Base64 としてコピー"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("cURL としてコピー"),
    "copyDestination": MessageLookupByLibrary.simpleMessage("宛先をコピー"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("環境変数をコピー"),
    "copyHost": MessageLookupByLibrary.simpleMessage("ホストをコピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("リクエストをコピー"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("レスポンスをコピー"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage("レスポンス本文をコピー"),
    "copySubscriptionLink": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクをコピー",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "core": MessageLookupByLibrary.simpleMessage("コア"),
    "coreBlockedByPolicyTip": m38,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows のスマート アプリ コントロールが、署名されていない TianjiCloudCore.exe をブロックしました。Windows セキュリティ → アプリとブラウザーの制御 → スマート アプリ コントロールの設定で「オフ」を選び、天机云を再起動してください。一度オフにすると、Windows を再インストールしない限り再度オンにはできません。",
    ),
    "coreRecoveryFailed": m39,
    "coreRecoveryInterrupted": MessageLookupByLibrary.simpleMessage(
      "接続が切断されました。自動的に復旧しています…",
    ),
    "coreRecoverySucceeded": MessageLookupByLibrary.simpleMessage("接続を復旧しました"),
    "coreStartupFailure": MessageLookupByLibrary.simpleMessage("コアの起動に失敗しました"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コアの状態"),
    "coreStopped": MessageLookupByLibrary.simpleMessage("コアが停止しました"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage("アプリとコアの接続が切れました"),
    "coreStoppedWithReason": m40,
    "country": MessageLookupByLibrary.simpleMessage("地域"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("クラッシュを検出しました"),
    "crashDetectedTip": m41,
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "createProfileFromUrlTip": m42,
    "creationTime": MessageLookupByLibrary.simpleMessage("作成日時"),
    "currentExpiry": MessageLookupByLibrary.simpleMessage("有効期限"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "起動ボタンがあるため削除できません",
    ),
    "currentProfileLabel": MessageLookupByLibrary.simpleMessage("現在"),
    "currentThemeSet": MessageLookupByLibrary.simpleMessage("現在のセット"),
    "currentUsage": MessageLookupByLibrary.simpleMessage("今月の使用量"),
    "custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customAddProxy": MessageLookupByLibrary.simpleMessage("プロキシを追加"),
    "customColor": MessageLookupByLibrary.simpleMessage("カスタムカラー"),
    "customEditorPanelEmpty": MessageLookupByLibrary.simpleMessage(
      "項目を選択すると、ここで設定を編集できます。",
    ),
    "customGroupMemberSummary": m43,
    "customGroupRuleUsage": m44,
    "customGroupsLabel": MessageLookupByLibrary.simpleMessage("グループ"),
    "customImportDroppedSubRules": m45,
    "customImportFromLink": MessageLookupByLibrary.simpleMessage("リンクから読み込む"),
    "customIssueCoreRejected": m46,
    "customIssueDialerLoop": m47,
    "customIssueDuplicateName": m48,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage("名前が空です"),
    "customIssueGroupLoop": m49,
    "customIssueInvalidEmptyFallback": m50,
    "customIssueInvalidFilter": m51,
    "customIssueMissingDialer": m52,
    "customIssueMissingProviders": m53,
    "customIssueMissingProxies": m54,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "プロキシもプロキシプロバイダーも選択されていないため、コアはこのグループを拒否します",
    ),
    "customIssueReservedName": m55,
    "customIssuesSummary": m56,
    "customPreviewMerged": MessageLookupByLibrary.simpleMessage("統合結果をプレビュー"),
    "customProfile": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customProvidersAndDialers": MessageLookupByLibrary.simpleMessage(
      "プロバイダーとダイヤル",
    ),
    "customProxyCardTitle": MessageLookupByLibrary.simpleMessage("カスタムプロキシ"),
    "customProxyGroupUsage": m57,
    "customProxySubscriptionNote": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションのプロキシは、ここにあるプロキシと一緒に表示されます。",
    ),
    "customProxyUnreferenced": MessageLookupByLibrary.simpleMessage("未参照"),
    "customResources": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customRoutingAdd": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "customRoutingAddTitle": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "customRoutingAppTab": MessageLookupByLibrary.simpleMessage("アプリ"),
    "customRoutingAppsLocal": MessageLookupByLibrary.simpleMessage(
      "アプリ · この端末のみ",
    ),
    "customRoutingByRegion": MessageLookupByLibrary.simpleMessage(
      "地域別（最速を自動選択）",
    ),
    "customRoutingChooseExit": m58,
    "customRoutingDescription": MessageLookupByLibrary.simpleMessage(
      "アプリやサイトの経路を選びます。それ以外の通信は回線ページの選択に従います。ルールはアカウントに同期され、端末を変えても引き継がれます。",
    ),
    "customRoutingDirect": MessageLookupByLibrary.simpleMessage(
      "プロキシを使わない（直接）",
    ),
    "customRoutingDomainHelper": MessageLookupByLibrary.simpleMessage(
      "Subdomains apply too (e.g. chat.openai.com).",
    ),
    "customRoutingEffect": m59,
    "customRoutingEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "例：ChatGPT は米国、Telegram は日本へ。他の通信には影響しません。",
    ),
    "customRoutingEntryCount": m60,
    "customRoutingEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "アプリやサイトの経路を指定",
    ),
    "customRoutingFastestDelay": m61,
    "customRoutingFastestPrefix": MessageLookupByLibrary.simpleMessage(
      "現在の最速：",
    ),
    "customRoutingFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "全体設定に従う",
    ),
    "customRoutingInstalledCount": m62,
    "customRoutingLineCount": m63,
    "customRoutingMore": MessageLookupByLibrary.simpleMessage(
      "その他：回線 / グループ / 複数自動選択",
    ),
    "customRoutingNextChooseExit": MessageLookupByLibrary.simpleMessage(
      "次へ：回線を選択",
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
    "customRoutingSave": MessageLookupByLibrary.simpleMessage("ルールを保存"),
    "customRoutingSearchAppsHint": MessageLookupByLibrary.simpleMessage(
      "Search apps",
    ),
    "customRoutingServiceTab": MessageLookupByLibrary.simpleMessage("よく使うサービス"),
    "customRoutingServicesHint": MessageLookupByLibrary.simpleMessage(
      "人気サービスを選ぶと、そのアプリとサイトの両方が追加されます。",
    ),
    "customRoutingSitesAccount": MessageLookupByLibrary.simpleMessage(
      "ウェブサイト · アカウント同期",
    ),
    "customRoutingSitesDescription": MessageLookupByLibrary.simpleMessage(
      "ウェブサイトルールはアカウントに同期され、端末を替えても保持されます。",
    ),
    "customRoutingSitesNotice": MessageLookupByLibrary.simpleMessage(
      "Website rules follow your account, so they also apply on other devices signed in to the same account.",
    ),
    "customRoutingTitle": MessageLookupByLibrary.simpleMessage("カスタムルール"),
    "customRoutingTunEnable": MessageLookupByLibrary.simpleMessage("有効にする"),
    "customRoutingTunNotice": MessageLookupByLibrary.simpleMessage(
      "アプリルールを有効にするには仮想ネットワークをオンにしてください",
    ),
    "customRoutingWebsiteTab": MessageLookupByLibrary.simpleMessage("ウェブサイト"),
    "customRuleCardTitle": MessageLookupByLibrary.simpleMessage("マイルール"),
    "customRulePresets": MessageLookupByLibrary.simpleMessage("プリセットから追加"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ダッシュボード"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage("追加できるカード"),
    "dashboardCardsTitle": MessageLookupByLibrary.simpleMessage("ホームカード"),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "変更の保存に失敗したため、元に戻しました",
    ),
    "daysAgo": m68,
    "daysAgoShort": m69,
    "daysUnit": MessageLookupByLibrary.simpleMessage("日"),
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "ローカルで信頼されていなくても復号",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "ほかの DNS サーバーのドメイン名を解決します。IP アドレスのみ指定できます。",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage("デフォルトの選択"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "defaultTianjiUserAgent": MessageLookupByLibrary.simpleMessage(
      "デフォルト（Tianji Cloud）",
    ),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "設定は name と type を含む YAML マッピングである必要があります",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("遅延"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "delayTest": MessageLookupByLibrary.simpleMessage("遅延テスト"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage("遅延テストのタイムアウト"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteLook": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMultipTip": m70,
    "deleteTip": m71,
    "desc": MessageLookupByLibrary.simpleMessage(
      "ClashMetaベースのマルチプラットフォーム対応プロキシクライアント。シンプルで使いやすく、オープンソースで広告もありません。",
    ),
    "desktopAsnDescription": MessageLookupByLibrary.simpleMessage(
      "自律システムデータベース",
    ),
    "desktopFakeIpExplanation": MessageLookupByLibrary.simpleMessage(
      "198.18.0.0/16 は fake-IP の割り当て範囲です。実際の DNS 解決は出口側で行われ、ローカル ISP を経由しません。",
    ),
    "desktopGeoIpDescription": MessageLookupByLibrary.simpleMessage(
      "IP ロケーションデータベース",
    ),
    "desktopGeoSiteDescription": MessageLookupByLibrary.simpleMessage(
      "ドメイン分類データベース",
    ),
    "desktopResourceLatest": MessageLookupByLibrary.simpleMessage("最新です"),
    "desktopResourceUpdateNote": m72,
    "desktopRuleSetDescription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションから配信",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("宛先"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("宛先GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("宛先IP ASN"),
    "detailRiskFootnote": MessageLookupByLibrary.simpleMessage(
      "誤って変更すると接続できなくなる場合があります。サポートの案内に従って変更してください。",
    ),
    "details": m73,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "サードパーティAPIに依存しているため、参考値です",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("開発者モード"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "開発者モードが有効になりました。",
    ),
    "diagnosticsCheckConnection": MessageLookupByLibrary.simpleMessage(
      "接続と選択した回線を確認して再試行してください。",
    ),
    "diagnosticsCheckLine": MessageLookupByLibrary.simpleMessage(
      "選択した回線を確認して再試行してください。",
    ),
    "diagnosticsChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "diagnosticsDnsFootnote": MessageLookupByLibrary.simpleMessage(
      "Proxy domains are resolved by the line · Mainland domains by the local DNS",
    ),
    "diagnosticsEnableTun": MessageLookupByLibrary.simpleMessage(
      "仮想ネットワークアダプターを有効にする",
    ),
    "diagnosticsFailed": MessageLookupByLibrary.simpleMessage("未合格"),
    "diagnosticsImportSubscription": MessageLookupByLibrary.simpleMessage(
      "先にこの端末をバインドしてください。",
    ),
    "diagnosticsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "diagnosticsIpv6Blocked": MessageLookupByLibrary.simpleMessage(
      "IPv6トラフィックは天機雲が引き受け、コアで無効化されているため外部へは送信されません。",
    ),
    "diagnosticsIpv6Checking": MessageLookupByLibrary.simpleMessage(
      "IPv6トラフィックを確認しています。",
    ),
    "diagnosticsIpv6Direct": MessageLookupByLibrary.simpleMessage(
      "IPv6は天機雲に引き受けられておらず、直接接続する可能性があります。",
    ),
    "diagnosticsIpv6NoNetwork": MessageLookupByLibrary.simpleMessage(
      "この端末にIPv6ネットワークはありません。",
    ),
    "diagnosticsIpv6ProxyOnly": MessageLookupByLibrary.simpleMessage(
      "システムプロキシはすべてのアプリを捕捉できず、IPv6が直接接続する場合があります。仮想ネットワークアダプターを有効にしてください。",
    ),
    "diagnosticsIpv6Routed": MessageLookupByLibrary.simpleMessage(
      "IPv6トラフィックは天機雲が引き受け、ルート経由で送信されます。",
    ),
    "diagnosticsIpv6Unavailable": MessageLookupByLibrary.simpleMessage(
      "IPv6ネットワーク情報を取得できません。",
    ),
    "diagnosticsIpv6VpnNotRouted": MessageLookupByLibrary.simpleMessage(
      "VPNがIPv6を引き受けていません。「ネットワーク」設定でIPv6をオンにしてから再接続してください。",
    ),
    "diagnosticsIpv6VpnOff": MessageLookupByLibrary.simpleMessage(
      "天機雲のVPNがオフのため、IPv6が直接接続する可能性があります。先にVPNに接続してください。",
    ),
    "diagnosticsLineCheck": MessageLookupByLibrary.simpleMessage("選択した回線と一致"),
    "diagnosticsPassed": MessageLookupByLibrary.simpleMessage("成功"),
    "diagnosticsRestartService": MessageLookupByLibrary.simpleMessage(
      "サービスを再起動して再試行してください。",
    ),
    "diagnosticsRunAgain": MessageLookupByLibrary.simpleMessage("再診断"),
    "diagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "Checking each item. This takes about 10 seconds.",
    ),
    "diagnosticsRunningAction": MessageLookupByLibrary.simpleMessage(
      "Diagnosing…",
    ),
    "diagnosticsSelection": MessageLookupByLibrary.simpleMessage("既定経路の出口検証"),
    "diagnosticsServiceCheck": MessageLookupByLibrary.simpleMessage("サービスは動作中"),
    "diagnosticsStart": MessageLookupByLibrary.simpleMessage("診断開始"),
    "diagnosticsSubscriptionCheck": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを利用可能",
    ),
    "diagnosticsSummary": m74,
    "diagnosticsTitle": MessageLookupByLibrary.simpleMessage("ワンクリック診断"),
    "diagnosticsUnavailableNotice": MessageLookupByLibrary.simpleMessage(
      "DNS 出口、ブラウザーの WebRTC、NTP の検査は利用できません。",
    ),
    "diagnosticsUnverified": MessageLookupByLibrary.simpleMessage("検出できず"),
    "diagnosticsWebsiteCheck": MessageLookupByLibrary.simpleMessage(
      "ウェブサイトを開けるか",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("ダイヤラープロキシ"),
    "dialerProxyLoopStopped": m75,
    "dialog": MessageLookupByLibrary.simpleMessage("ダイアログ"),
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "直接接続する通信のドメイン名を解決します。",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "ICMP 転送を無効化",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "ICMP 転送を無効にすると仮想アダプターが ping に直接応答するため、ping に実際の遅延が表示されなくなります。",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage("TCP キープアライブを無効化"),
    "disableUDP": MessageLookupByLibrary.simpleMessage("UDPを無効化"),
    "disabled": MessageLookupByLibrary.simpleMessage("無効"),
    "discardChanges": MessageLookupByLibrary.simpleMessage("変更を破棄しますか？"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "本声明は本ソフトウェアの性質、リスク、責任を説明するものであり、GPL-3.0 に加わる追加条項ではなく、同ライセンスがあなたに与える実行、複製、改変、配布などのいかなる権利も制限しません。両者が異なる場合は GPL-3.0 が優先します。",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "オープンソースライセンスとの関係",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "この声明を読み、理解しました",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "内容を理解したことを確認するため、以下の声明を読み、下のチェックボックスをオンにしてください：",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage("声明の確認"),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "本声明は今後のバージョンで改訂されることがあり、各バージョンに付属する内容が適用されます。",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage("本声明の変更"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "天机云（以下「本ソフトウェア」）を使用する前に、本声明をよくお読みのうえ十分に理解してください。「同意する」をタップすると、以下の内容を読み理解したことになります。続行しない場合は「終了」をタップしてください。",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "適用法で認められる最大限の範囲において、開発者およびすべての貢献者は、本ソフトウェアの使用または使用不能に起因する直接的、間接的、偶発的、特別、懲罰的または結果的な損害（データの消失、機器の損傷、ネットワーク障害、業務の中断、逸失利益、およびそれに起因する法的紛争を含むがこれらに限らない）について、その可能性を知らされていた場合であっても、一切責任を負いません。",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage("責任の制限"),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "本ソフトウェアは GPL-3.0 ライセンスのもとで公開されたオープンソースソフトウェアです。同ライセンスに従って実行、研究、改変、配布することができます。本ソフトウェアまたはその改変版を配布する場合は、同じく GPL-3.0 のもとでソースコードを提供し、元の著作権表示を保持する必要があります。\n\n本ソフトウェアに含まれるサードパーティコンポーネント（Clash.Meta コアを含む）は、それぞれのライセンスに従います。他者が改変または配布したバージョンにより生じた問題について、原作者は責任を負いません。",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "オープンソースライセンス",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "本ソフトウェア自体は、プロキシサーバー、ノード、サブスクリプション、ネットワーク接続サービスを一切提供しておらず、それらのサービス提供者と提携、代理、保証の関係はありません。",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "本ソフトウェアは、サブスクリプション URL、ノード情報、設定内容、閲覧したウェブサイト、接続記録、通信内容、ログを収集またはアップロードしません。これらのデータは端末内にのみ保存され、開発者がアクセスすることはできません。\n\n本ソフトウェアが外部ネットワークにアクセスするのは、プロファイル更新時に指定されたサブスクリプション URL へアクセスする場合や、アップデート確認時に GitHub へアクセスする場合など、該当する機能を使用したときのみです。\n\n本ソフトウェアには、どのプラットフォームでも統計やクラッシュレポートのサービスは一切組み込まれていません。",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "データ収集とプライバシー",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "お住まいの国または地域で本ソフトウェアの使用が合法であることはご自身で確認する必要があり、本ソフトウェアを使用したすべての行為とその結果について、ご自身が単独で法的責任を負います。\n\nインポートするサブスクリプション、ノード、設定はご自身の判断で選択したものです。その出所の適法性、内容の安全性、サービスの安定性については、利用者と各提供者の間で解決してください。",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "利用者の責任",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage("上記の声明を入力"),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "声明の内容と一致しません",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "内容を理解したことを確認するため、以下の声明を下の入力欄に正確に入力してください：",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage("声明の復唱"),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "本ソフトウェアは Clash.Meta（mihomo）コアをベースとしたオープンソースのネットワークプロキシクライアントであり、設定管理、ルールによる振り分け、トラフィック転送などのローカルツール機能のみを提供します。",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "ソフトウェアの性質",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンク、設定ファイル、ルールセット、スクリプト、外部リソース、外部リンクはすべて第三者が提供するものであり、開発者はその適法性、正確性、安全性、可用性を審査または保証することはできず、また行いません。\n\nサードパーティのコンテンツの使用に起因する情報漏えい、財産上の損失、アカウント停止その他の損失は、利用者と第三者の間で解決するものとし、開発者は一切責任を負いません。",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "サードパーティのコンテンツ",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "有料配布、抱き合わせ販売、商用サービスの一部としての利用など、本ソフトウェアを用いて誰かが行う商業活動は本ソフトウェアの開発者とは無関係であり、開発者はそれを推奨、支援、保証しません。\n\nお住まいの国または地域の法令はご自身で遵守してください。本ソフトウェアの違法な使用により生じた結果はご自身の責任となります。",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage("使用について"),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "本ソフトウェアは「現状のまま」かつ「提供可能な範囲で」提供され、商品性、特定目的への適合性、非侵害、継続的な可用性、エラーやセキュリティ上の脆弱性がないことの保証を含め、明示または黙示を問わずいかなる保証も伴いません。\n\n開発者は、本ソフトウェアが利用者の要件を満たすこと、また中断やエラーなく動作することを保証しません。",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage("無保証"),
    "disconnectAll": MessageLookupByLibrary.simpleMessage("Disconnect all"),
    "disconnected": MessageLookupByLibrary.simpleMessage("切断済み"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "dnsAnswerResults": MessageLookupByLibrary.simpleMessage("解析結果"),
    "dnsBlocked": MessageLookupByLibrary.simpleMessage("ブロック済み"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("DNSキャッシュをクリアしました"),
    "dnsExit": MessageLookupByLibrary.simpleMessage("DNS 出口"),
    "dnsExitUnavailable": MessageLookupByLibrary.simpleMessage("検査結果なし"),
    "dnsHandling": MessageLookupByLibrary.simpleMessage("処理"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "追加しない場合、ポート 53 宛てのすべての DNS 問い合わせをハイジャックします（any:53）。",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNSハイジャック"),
    "dnsIpv4": MessageLookupByLibrary.simpleMessage("IPv4"),
    "dnsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "ここで追加した項目は、すべての URL・ファイルプロファイルの DNS を上書きします。追加していない項目はプロファイル自身の設定のままです。カスタムプロファイルの DNS はその内容で設定します。",
    ),
    "dnsProxyRoute": MessageLookupByLibrary.simpleMessage("プロキシ経由"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS クエリ"),
    "dnsResolver": MessageLookupByLibrary.simpleMessage("DNSサーバー"),
    "dnsResourcesDesktop": MessageLookupByLibrary.simpleMessage("DNS とリソース"),
    "dnsResponseDomainMissing": MessageLookupByLibrary.simpleMessage(
      "ドメインが見つかりません",
    ),
    "dnsResponseRefused": MessageLookupByLibrary.simpleMessage("サーバー拒否"),
    "dnsResponseServerError": MessageLookupByLibrary.simpleMessage("サーバーエラー"),
    "dnsResponseSuccess": MessageLookupByLibrary.simpleMessage("解析成功"),
    "dnsRouteDirect": MessageLookupByLibrary.simpleMessage("国内は直接接続"),
    "dnsRouteProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "dnsRouteRejected": MessageLookupByLibrary.simpleMessage("ブロック済み"),
    "dnsRouteResult": MessageLookupByLibrary.simpleMessage("ルート結果"),
    "dnsUpstream": MessageLookupByLibrary.simpleMessage("上流 DNS"),
    "docked": MessageLookupByLibrary.simpleMessage("固定"),
    "domain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "done": MessageLookupByLibrary.simpleMessage("完了"),
    "download": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage("ダウンロード帯域幅"),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage("更新をダウンロード中"),
    "duration": MessageLookupByLibrary.simpleMessage("経過時間"),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("ダッシュボードを編集"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("グローバルルールを編集"),
    "editProxy": MessageLookupByLibrary.simpleMessage("プロキシを編集"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループを編集"),
    "editRule": MessageLookupByLibrary.simpleMessage("ルールを編集"),
    "editSsid": MessageLookupByLibrary.simpleMessage("SSIDを編集"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage("エディターを利用できません"),
    "elapsed": MessageLookupByLibrary.simpleMessage("所要時間"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("空グループのフォールバック"),
    "emptyTip": m76,
    "en": MessageLookupByLibrary.simpleMessage("英語"),
    "enabled": MessageLookupByLibrary.simpleMessage("有効"),
    "enterBindCode": MessageLookupByLibrary.simpleMessage("バインドコードを入力"),
    "entries": MessageLookupByLibrary.simpleMessage(" 件"),
    "error": MessageLookupByLibrary.simpleMessage("エラー"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("エラーの詳細"),
    "es": MessageLookupByLibrary.simpleMessage("スペイン語"),
    "eventAlerts": MessageLookupByLibrary.simpleMessage("イベント通知"),
    "exclude": MessageLookupByLibrary.simpleMessage("最近のタスクから隠す"),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage("除外宛先ポート"),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("除外フィルター"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage("除外インターフェース"),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage("除外送信元ポート"),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("除外SSID"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "除外した SSID の Wi-Fi に接続すると、アプリの実行状態が自動的に切り替わります。",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("除外ユーザー ID"),
    "existsTip": m77,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage("全画面表示を終了"),
    "exitNodes": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("期待するステータス"),
    "expireTime": MessageLookupByLibrary.simpleMessage("有効期限"),
    "expiredStatus": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage("証明書をエクスポート"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportHar": MessageLookupByLibrary.simpleMessage("HAR をエクスポート"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "exportShort": MessageLookupByLibrary.simpleMessage("エクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポートが完了しました"),
    "exportSupportReport": MessageLookupByLibrary.simpleMessage("サポート用レポートを出力"),
    "extend": MessageLookupByLibrary.simpleMessage("拡張"),
    "extendMode": MessageLookupByLibrary.simpleMessage("拡張モード"),
    "extendOverridesScripts": MessageLookupByLibrary.simpleMessage(
      "拡張の上書きとスクリプト",
    ),
    "extendScript": MessageLookupByLibrary.simpleMessage("拡張スクリプト"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部コントローラー"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "外部コントローラーを有効にすると、ポート 9090 でコアを制御できます。",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "外部コントローラーのシークレット",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("特大"),
    "fade": MessageLookupByLibrary.simpleMessage("フェード"),
    "failedCount": m78,
    "failedItem": m79,
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fake-IPフィルター"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "これらのドメインには Fake-IP ではなく実際の IP を返します。whitelist モードでは、これらだけが Fake-IP を使います。",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage("Fake-IPフィルターモード"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fake-IP範囲"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage("Fake-IP範囲（IPv6）"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Fake-IP TTL"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "フォールバックフィルターが Nameserver の結果を汚染とみなしたときは、こちらの結果を使います。",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("フォールバックフィルター"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "これらのドメインは、直接 Fallback で解決します。",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "これらの GeoSite カテゴリのドメインは、直接 Fallback で解決します。",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Nameserver がこれらの範囲の IP を返したときは、Fallback の結果を使います。",
    ),
    "feedbackContent": MessageLookupByLibrary.simpleMessage("内容"),
    "feedbackContentHint": MessageLookupByLibrary.simpleMessage(
      "発生している問題やご希望の機能を入力してください",
    ),
    "feedbackIdea": MessageLookupByLibrary.simpleMessage("機能の提案"),
    "feedbackIssue": MessageLookupByLibrary.simpleMessage("問題が発生した"),
    "feedbackSubmit": MessageLookupByLibrary.simpleMessage("送信"),
    "feedbackSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "送信できませんでした。しばらくしてからお試しください。",
    ),
    "feedbackSuccess": MessageLookupByLibrary.simpleMessage(
      "受け付けました。できるだけ早く返信します。",
    ),
    "feedbackSuccessDesc": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply.",
    ),
    "feedbackSuccessDescWithLog": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply. Logs were uploaded too.",
    ),
    "feedbackTextInvalid": MessageLookupByLibrary.simpleMessage(
      "文字が無効か長すぎます。修正してからお試しください。",
    ),
    "feedbackTextRequired": MessageLookupByLibrary.simpleMessage(
      "内容を入力してください。",
    ),
    "feedbackTitle": MessageLookupByLibrary.simpleMessage("ご意見・ご要望"),
    "feedbackTooFrequent": MessageLookupByLibrary.simpleMessage(
      "送信が多すぎます。しばらくしてからお試しください。",
    ),
    "feedbackTooFrequentMinutes": m80,
    "feedbackType": MessageLookupByLibrary.simpleMessage("種類"),
    "feedbackUnavailable": MessageLookupByLibrary.simpleMessage(
      "現在送信できません。しばらくしてからお試しください。",
    ),
    "feedbackUploadLogs": MessageLookupByLibrary.simpleMessage("ログもアップロードする"),
    "feedbackUploadLogsDesc": MessageLookupByLibrary.simpleMessage(
      "ログがあると原因の特定に役立ちます",
    ),
    "feedbackViewReply": MessageLookupByLibrary.simpleMessage("返信を見る"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "ファイルが変更されています。変更を保存しますか？",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("フィルター"),
    "filters": MessageLookupByLibrary.simpleMessage("フィルター"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検出"),
    "floating": MessageLookupByLibrary.simpleMessage("フローティング"),
    "followProfile": MessageLookupByLibrary.simpleMessage("プロファイルに従う"),
    "followSystem": MessageLookupByLibrary.simpleMessage("システムに従う"),
    "followSystemAccent": MessageLookupByLibrary.simpleMessage(
      "システムのアクセントカラーに従う",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("フォント"),
    "fontSize": MessageLookupByLibrary.simpleMessage("サイズ"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("DNSマッピングを強制"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS マッピングを強制すると、DNS マッピングでドメインを得た接続もスニッフィングします。",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("強制するドメイン"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "強制するドメインもスニッフィングします。ドメインを持つその他の接続は対象外です。",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "コアを強制再起動してもよろしいですか？",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("フランス語"),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "ここで追加した項目は、すべてのプロファイルの該当設定を上書きします。追加していない項目はプロファイル自身の設定のままで、プロファイルにない場合はコアの既定値を使います。",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage("証明書を生成"),
    "geoDataTitle": MessageLookupByLibrary.simpleMessage("Geo データ"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m81,
    "geoUpdated": m82,
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低メモリモード"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("開く"),
    "goDownload": MessageLookupByLibrary.simpleMessage("ダウンロードへ"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "追加ルール設定へ移動",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("スクリプト設定へ移動"),
    "grid": MessageLookupByLibrary.simpleMessage("グリッド"),
    "groupBy": MessageLookupByLibrary.simpleMessage("グループ"),
    "groupCount": m83,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("個"),
    "groupTimeoutCount": m84,
    "groupTypeAutomatic": MessageLookupByLibrary.simpleMessage("自動選択"),
    "groupTypeFallback": MessageLookupByLibrary.simpleMessage("障害時に切替"),
    "groupTypeLoadBalance": MessageLookupByLibrary.simpleMessage("負荷分散"),
    "groupTypeManual": MessageLookupByLibrary.simpleMessage("手動選択"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "hashByInUser": MessageLookupByLibrary.simpleMessage("インバウンドユーザーでハッシュ"),
    "headerRewrite": MessageLookupByLibrary.simpleMessage("ヘッダー書き換え"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("ヘルスチェック"),
    "healthTelemetryBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Helps us improve stability; no browsing content is included",
    ),
    "healthTelemetryDescription": MessageLookupByLibrary.simpleMessage(
      "天机云が不安定な回線を見つけられるよう、回線の成功率と遅延のみを送信します。閲覧履歴や IP は送信しません。",
    ),
    "healthTelemetryTitle": MessageLookupByLibrary.simpleMessage("匿名利用統計"),
    "heapInUse": MessageLookupByLibrary.simpleMessage("使用中のヒープ"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Helper サービスが利用できないため、仮想アダプターを有効にできません。天机云を再インストールしてください。",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("16進数"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("リストから隠す"),
    "hideIp": MessageLookupByLibrary.simpleMessage("IP を隠す"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("パスワードを隠す"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "タイムアウトしたプロキシを隠す",
    ),
    "homeAiAvailability": MessageLookupByLibrary.simpleMessage("AI の可用性"),
    "homeCardsFixedSection": MessageLookupByLibrary.simpleMessage("上部に固定"),
    "homeCardsShownSection": MessageLookupByLibrary.simpleMessage(
      "ホームに表示（ドラッグで並べ替え）",
    ),
    "homeCardsTitle": MessageLookupByLibrary.simpleMessage("ホームカード"),
    "homeClickToDisconnect": MessageLookupByLibrary.simpleMessage(
      "Tap to disconnect",
    ),
    "homeConnectAriaBusy": MessageLookupByLibrary.simpleMessage("接続中"),
    "homeConnectAriaOff": MessageLookupByLibrary.simpleMessage("未接続。タップして接続"),
    "homeConnectAriaOn": MessageLookupByLibrary.simpleMessage("接続済み。タップして切断"),
    "homeConnectHintBusy": MessageLookupByLibrary.simpleMessage("接続中…"),
    "homeConnectHintOn": MessageLookupByLibrary.simpleMessage("保護中 · タップして切断"),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "homeEditCards": MessageLookupByLibrary.simpleMessage("Edit cards"),
    "homeEditHomeCards": MessageLookupByLibrary.simpleMessage(
      "Edit home cards",
    ),
    "homeExitIp": MessageLookupByLibrary.simpleMessage("Exit IP"),
    "homeExitIpUnavailable": MessageLookupByLibrary.simpleMessage(
      "一時的に検出できません",
    ),
    "homeExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "プランの期限が切れました。更新すると接続できます。",
    ),
    "homeExpiredStatus": MessageLookupByLibrary.simpleMessage("未接続 · プラン期限切れ"),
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
    "homeRenewNow": MessageLookupByLibrary.simpleMessage("更新"),
    "homeSessionDuration": MessageLookupByLibrary.simpleMessage("This session"),
    "homeSoonNotice": m85,
    "homeSubscriptionTraffic": MessageLookupByLibrary.simpleMessage(
      "Subscription & traffic",
    ),
    "homeSwitchLine": MessageLookupByLibrary.simpleMessage("Switch line"),
    "homeTakeoverChange": MessageLookupByLibrary.simpleMessage("変更"),
    "homeTakeoverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "ブラウザなどシステムプロキシに従うアプリが天机云を経由します",
    ),
    "homeTakeoverTunDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのアプリが天机云を経由します",
    ),
    "homeTakeoverUnauthorized": MessageLookupByLibrary.simpleMessage("未承認"),
    "homeThisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "homeTunHint": MessageLookupByLibrary.simpleMessage(
      "仮想アダプター: すべてのアプリが天机云を経由します。システムプロキシを使わないゲームやコマンドラインも対象です。権限がない場合はシステムプロキシに切り替わり、許可後に戻ります。",
    ),
    "homeTunStartFailedNotice": MessageLookupByLibrary.simpleMessage(
      "仮想NICの起動に失敗、システムプロキシ使用中",
    ),
    "homeTunUnauthorizedNotice": MessageLookupByLibrary.simpleMessage(
      "仮想NIC未許可のためシステムプロキシ使用中",
    ),
    "homeVerified": MessageLookupByLibrary.simpleMessage("Verified"),
    "hopInterval": MessageLookupByLibrary.simpleMessage("ホップ間隔"),
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hostname": MessageLookupByLibrary.simpleMessage("ホスト名"),
    "hotkeyConflictWith": m86,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "グローバルホットキーはウィンドウが非表示でも有効です。アクションをタップしてキーの組み合わせを記録します。",
    ),
    "hotkeyFootnote": MessageLookupByLibrary.simpleMessage(
      "行をタップして新しい組み合わせキーを押します。Esc でクリア。",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("ホットキー管理"),
    "hotkeyNeedsModifier": m87,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("未設定"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "登録できませんでした。他のアプリが使用している可能性があります",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("時間"),
    "hoursAgo": m88,
    "hoursAgoShort": m89,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "メモリ不足のため記録されていません。",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "スキーマなしで Protobuf として解析しました。フィールド番号のみで、型は推測です。",
    ),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "このボディは先頭部分のみ記録されています。",
    ),
    "httpBodyUndecoded": m90,
    "httpCapture": MessageLookupByLibrary.simpleMessage("HTTP キャプチャ"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "ホスト名に記載したホストへのリクエストを記録し、接続の詳細で確認できます。記録はメモリ上にのみ保持されます。",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage("最大記録数"),
    "httpCaptureLimitDesc": m91,
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "ホストが記載されていないため、何も記録されません。MITM ページの「ホスト名」または接続の詳細から追加してください。",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage("キャプチャはオフです"),
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "リクエストには Cookie、トークン、パスワード、フォームの内容が含まれることがあります。共有する内容と相手を確認してください。",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "プライベートな情報を含みます",
    ),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "このリクエストの記録は消去されました",
    ),
    "httpRequests": MessageLookupByLibrary.simpleMessage("HTTP リクエスト"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "キャプチャをオンにする前のリクエストや、消去済みのリクエストは表示されません。",
    ),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage("HTTPS 復号"),
    "hue": MessageLookupByLibrary.simpleMessage("色相"),
    "icon": MessageLookupByLibrary.simpleMessage("アイコン"),
    "iconRecords": MessageLookupByLibrary.simpleMessage("アイコン履歴"),
    "iconSets": MessageLookupByLibrary.simpleMessage("アイコンセット"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "アイコンセットはまだありません。「カスタムプロファイルのリソース → アイコンセット」で追加できます",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("背景あり"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("非表示"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("背景なし"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("アイコンURL"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "電池の最適化を無視",
    ),
    "immediateUpdate": MessageLookupByLibrary.simpleMessage("今すぐ更新"),
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "このファイルはインポートできる設定ではありません",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "インポートすると、このプロファイルの現在のプロキシグループ、ルール、設定が置き換えられます",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromLink": MessageLookupByLibrary.simpleMessage("リンクからインポート"),
    "importSubscription": MessageLookupByLibrary.simpleMessage("デバイスをバインド"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "inProgress": MessageLookupByLibrary.simpleMessage("進行中"),
    "inUse": MessageLookupByLibrary.simpleMessage("使用中"),
    "inbound": MessageLookupByLibrary.simpleMessage("インバウンド"),
    "includeInterface": MessageLookupByLibrary.simpleMessage("対象インターフェース"),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "対象インターフェースから入る通信だけが仮想アダプターを通り、除外インターフェースは無効になります。",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("対象ユーザー ID"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("無期限"),
    "init": MessageLookupByLibrary.simpleMessage("初期化"),
    "initFailed": MessageLookupByLibrary.simpleMessage("起動に失敗しました"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "天机云の起動中にエラーが発生したため、続行できません。詳細をコピーして問題を報告できます。繰り返し発生する場合は、データを消去すると起動できるようになることがあります。",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("発信元"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("発信元"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "プロキシグループ名を入力してください",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage("ルールの内容を入力してください"),
    "installCertificate": MessageLookupByLibrary.simpleMessage("システムにインストール"),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "証明書をインストールしました",
    ),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "アプリ一覧の権限が拒否されたため、インストール済みアプリを取得できません。システム設定から手動で許可してください。",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "このシステムでは、許可するまでインストール済みアプリの一覧が提供されません。許可すると、アプリごとのプロキシを設定できます。",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "アプリ一覧の権限が必要です",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage("インストール済みのフォント"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("スマート選択"),
    "intercept": MessageLookupByLibrary.simpleMessage("ブロック"),
    "interfaceAndKernelCombined": MessageLookupByLibrary.simpleMessage("画面と合算"),
    "interfaceMemory": MessageLookupByLibrary.simpleMessage("画面のメモリ"),
    "interfaceName": MessageLookupByLibrary.simpleMessage("インターフェース名"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドインターフェース",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("クリア"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage("設定に従う"),
    "internet": MessageLookupByLibrary.simpleMessage("インターネット"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("イントラネットIP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage("無効なバックアップファイル"),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "192.168.0.0/16 のような CIDR 形式の IP 範囲を入力してください",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "DSCP マークは 63 を超えられません",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "ドメインまたは IP アドレスを入力してください",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("有効なアイコンセットではありません"),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクまたはプロキシの共有リンクではありません",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "0.0.0.0:1053 のようなアドレスとポートを入力してください",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "tcp または udp のみ対応しています",
    ),
    "invalidOfCount": m92,
    "invalidPolicy": m93,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "443 や 8000-9000 のようなポートまたは範囲を入力してください",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "この QR コードにはバインドコードがありません",
    ),
    "invalidProxy": m94,
    "invalidProxyProvider": m95,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "80 や 8000-9000 のような数値または範囲を / 区切りで入力してください",
    ),
    "invalidRuleSet": m96,
    "invalidSubRule": m97,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP アドレス"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("不正利用の履歴"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("検出"),
    "ipNodesSwitchedNotice": MessageLookupByLibrary.simpleMessage(
      "現在のネットワークでは通常回線に接続できないため、IP 回線に自動的に切り替えました。",
    ),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("組織"),
    "ipPureBroadcast": MessageLookupByLibrary.simpleMessage("ブロードキャスト IP"),
    "ipPureCheck": MessageLookupByLibrary.simpleMessage("IPPure チェック"),
    "ipPureFailed": MessageLookupByLibrary.simpleMessage(
      "このノード経由で IPPure を取得できませんでした",
    ),
    "ipPureFraudScore": MessageLookupByLibrary.simpleMessage("リスクスコア"),
    "ipPureNative": MessageLookupByLibrary.simpleMessage("ネイティブ IP"),
    "ipPureOpenWeb": MessageLookupByLibrary.simpleMessage("IPPure で開く"),
    "ipPureRiskHigh": MessageLookupByLibrary.simpleMessage("高リスク"),
    "ipPureRiskLow": MessageLookupByLibrary.simpleMessage("低リスク"),
    "ipPureRiskMedium": MessageLookupByLibrary.simpleMessage("中リスク"),
    "ipPureTitle": MessageLookupByLibrary.simpleMessage("IPPure 純度"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "IP タイプを判定できませんでした",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("良好"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("レベル"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("普通"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("再確認"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("リスクあり"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("品質"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("採用したソース"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("各ソース"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "アウトバウンド IP が不一致",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("判定不可"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("レート制限"),
    "ipType": MessageLookupByLibrary.simpleMessage("タイプ"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("ビジネス"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("データセンター"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("モバイル回線"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("住宅"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("タイプ不明"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("IP バージョン"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "IPv6 トラフィックは IPv6 が有効なときだけ受信します。",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("IPv6タイムアウト（ms）"),
    "itemsCount": m98,
    "ja": MessageLookupByLibrary.simpleMessage("日本語"),
    "justNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage("TCP キープアライブ待機時間"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCPキープアライブ間隔",
    ),
    "kernelGroupConnection": MessageLookupByLibrary.simpleMessage("接続"),
    "kernelGroupResolve": MessageLookupByLibrary.simpleMessage("名前解決"),
    "kernelIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "コアが IPv6 トラフィックを処理するか",
    ),
    "kernelMemory": MessageLookupByLibrary.simpleMessage("コアのメモリ"),
    "kernelOptions": MessageLookupByLibrary.simpleMessage("コアオプション"),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "ko": MessageLookupByLibrary.simpleMessage("韓国語"),
    "label": MessageLookupByLibrary.simpleMessage("ラベル"),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "large": MessageLookupByLibrary.simpleMessage("大"),
    "lastBackupTime": MessageLookupByLibrary.simpleMessage("前回のバックアップ"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("最終更新"),
    "later": MessageLookupByLibrary.simpleMessage("後で"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage("起動が完了しませんでした"),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "前回、アプリは起動中に予期せず終了しました。今回の自動セットアップはスキップしました。手動で起動して再試行できます。",
    ),
    "launcherIconBlueWhite": MessageLookupByLibrary.simpleMessage("ブルーに白"),
    "launcherIconChangeFailed": MessageLookupByLibrary.simpleMessage(
      "アイコンを変更できませんでした。もう一度お試しください。",
    ),
    "launcherIconDefault": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "launcherIconLoadFailed": MessageLookupByLibrary.simpleMessage(
      "現在のアイコンを読み込めませんでした。下から選択できます。",
    ),
    "launcherIconMinimalWhite": MessageLookupByLibrary.simpleMessage(
      "ミニマルホワイト",
    ),
    "launcherIconRefreshNote": MessageLookupByLibrary.simpleMessage(
      "切り替え後、ホーム画面の更新に少し時間がかかる場合があります",
    ),
    "launcherIconTitle": MessageLookupByLibrary.simpleMessage("アプリアイコン"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "line": MessageLookupByLibrary.simpleMessage("Line"),
    "lineIssueTip": m99,
    "lineRate": MessageLookupByLibrary.simpleMessage("倍率"),
    "lineUnavailableAction": MessageLookupByLibrary.simpleMessage("回線を変更"),
    "lineUnavailableNotice": m100,
    "lineWrap": MessageLookupByLibrary.simpleMessage("折り返し"),
    "link": MessageLookupByLibrary.simpleMessage("リンク"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("リキッドグラス"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リッスン"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage("リッスンのルーティングマーク"),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "リッスンのルーティングマークは Linux でのみ有効です。",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage("ライブ接続"),
    "loading": MessageLookupByLibrary.simpleMessage("読み込み中…"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "localImage": MessageLookupByLibrary.simpleMessage("ローカル画像"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークの権限が拒否されたため gvisor スタックを使用します。LAN にはアクセスできません。",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("ローカルプロキシ"),
    "localProxyPort": MessageLookupByLibrary.simpleMessage("ローカルプロキシポート"),
    "locationPermission": MessageLookupByLibrary.simpleMessage("位置情報の権限"),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "位置情報の権限が拒否されたため、現在の Wi-Fi 名を取得できません。システム設定で位置情報の権限を手動で有効にしてください。",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "システムの要件により、Wi-Fi 名の取得には位置情報の権限が必要です。Android では「常に許可」を選択してください。そうしないと、アプリがバックグラウンドにあるときに Wi-Fi 名を取得できません。",
    ),
    "locationPermissionGuide": m101,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "位置情報の権限が必要です",
    ),
    "log": MessageLookupByLibrary.simpleMessage("ログ"),
    "logFilterError": MessageLookupByLibrary.simpleMessage("エラー"),
    "logFilterInfo": MessageLookupByLibrary.simpleMessage("情報"),
    "logFilterWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "logLevel": MessageLookupByLibrary.simpleMessage("ログレベル"),
    "logLevelDebug": MessageLookupByLibrary.simpleMessage("デバッグ"),
    "logLevelSilent": MessageLookupByLibrary.simpleMessage("記録しない"),
    "logRecordLevel": MessageLookupByLibrary.simpleMessage("記録レベル"),
    "logRecordsDescription": MessageLookupByLibrary.simpleMessage(
      "Send the code to support and they can find the matching logs. Tap a row to copy it.",
    ),
    "logRecordsEmpty": MessageLookupByLibrary.simpleMessage(
      "まだログをアップロードしていません",
    ),
    "logRecordsUnavailable": MessageLookupByLibrary.simpleMessage(
      "一時的に取得できません",
    ),
    "logRedactionNotice": MessageLookupByLibrary.simpleMessage(
      "エクスポートしたレポートでは、購読トークン、パスワード、UUID、秘密鍵、Authorization と Cookie ヘッダーを伏せます。",
    ),
    "logRequestAgree": MessageLookupByLibrary.simpleMessage("同意して送信"),
    "logRequestDecline": MessageLookupByLibrary.simpleMessage("今はしない"),
    "logRequestReason": m102,
    "logRequestTitle": MessageLookupByLibrary.simpleMessage("サポートがログを要求しています"),
    "logSaveLocal": MessageLookupByLibrary.simpleMessage("ログを本機に保存"),
    "logSettings": MessageLookupByLibrary.simpleMessage("ログ設定"),
    "logUploadAction": MessageLookupByLibrary.simpleMessage("サポートにログを送信"),
    "logUploadCodeGuidance": MessageLookupByLibrary.simpleMessage(
      "ログコードをサポートにお送りください。後で「設定 → ログアップロード履歴」またはウェブパネルの「マイデバイス」でも確認できます。",
    ),
    "logUploadCodeHint": MessageLookupByLibrary.simpleMessage(
      "この番号をサポートに送ってください",
    ),
    "logUploadContactSupport": MessageLookupByLibrary.simpleMessage("サポートに連絡"),
    "logUploadCopied": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "logUploadCopyCode": MessageLookupByLibrary.simpleMessage("コピー"),
    "logUploadDoneNote": MessageLookupByLibrary.simpleMessage(
      "Send this code to support. The upload removed URLs and IPs.",
    ),
    "logUploadExportFallback": MessageLookupByLibrary.simpleMessage(
      "ファイルに書き出す",
    ),
    "logUploadFailed": m103,
    "logUploadFeedbackSubmit": MessageLookupByLibrary.simpleMessage(
      "ログをアップロードしてサポートに連絡",
    ),
    "logUploadNoSubscription": MessageLookupByLibrary.simpleMessage(
      "先に天机云のサブスクリプションを選択してください。",
    ),
    "logUploadNoteLabel": MessageLookupByLibrary.simpleMessage(
      "問題の説明（任意、500 文字以内）",
    ),
    "logUploadPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "送信前に URL と IP を削除します。",
    ),
    "logUploadRecords": MessageLookupByLibrary.simpleMessage("ログアップロード履歴"),
    "logUploadSheetTitle": MessageLookupByLibrary.simpleMessage("サポートにログを送信"),
    "logUploadSubmit": MessageLookupByLibrary.simpleMessage("送信"),
    "logUploadSuccess": MessageLookupByLibrary.simpleMessage("ログを送信しました"),
    "logcat": MessageLookupByLibrary.simpleMessage("ログキャプチャ"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "ログキャプチャを無効にすると、ログの入り口が非表示になります。",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage("ログと診断"),
    "logsRunning": MessageLookupByLibrary.simpleMessage("実行ログ"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "loopback": MessageLookupByLibrary.simpleMessage("UWP ループバック解除"),
    "loose": MessageLookupByLibrary.simpleMessage("ゆったり"),
    "macosBusinessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "サインイン後にバックグラウンドで実行",
    ),
    "macosBusinessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "メニューバーアイコンに接続状態を常に表示",
    ),
    "macosBusinessMinimizeToMenuBar": MessageLookupByLibrary.simpleMessage(
      "メニューバーに最小化",
    ),
    "mainlandDirect": MessageLookupByLibrary.simpleMessage("中国本土直結"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("ローカルマップ"),
    "matchCase": MessageLookupByLibrary.simpleMessage("大文字と小文字を区別"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage("送信元IPにマッチ"),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRule": MessageLookupByLibrary.simpleMessage("一致したルール"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("一致したルール"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("最大失敗回数"),
    "maxLengthTip": m104,
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage("常駐メモリ"),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("アプリと共有"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("未使用のヒープ"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("使用中のヒープ"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "コアは実行されていません",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage("ランタイムのオーバーヘッド"),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("ゴルーチンスタック"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスの常駐メモリからの推定値で、システムの表示とは異なる場合があります。",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "コアはアプリと同じプロセスで動作します。コア分はランタイム統計から推定し、残りはアプリと共有メモリとして計上します。",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage("アプリとコアが使用するメモリ"),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("メモリを解放しました"),
    "memoryReleasedSize": m105,
    "menuConnect": MessageLookupByLibrary.simpleMessage("接続"),
    "menuContactSupport": MessageLookupByLibrary.simpleMessage("お問い合わせ"),
    "menuDisconnect": MessageLookupByLibrary.simpleMessage("切断"),
    "menuHelp": MessageLookupByLibrary.simpleMessage("ヘルプ"),
    "menuRecheckExit": MessageLookupByLibrary.simpleMessage("出口を再確認"),
    "menuWindow": MessageLookupByLibrary.simpleMessage("ウインドウ"),
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("これはメッセージです。"),
    "messages": MessageLookupByLibrary.simpleMessage("メッセージ"),
    "messagesAllRead": MessageLookupByLibrary.simpleMessage("すべて既読にする"),
    "messagesEmpty": MessageLookupByLibrary.simpleMessage("メッセージはありません"),
    "messagesNotifications": MessageLookupByLibrary.simpleMessage("通知"),
    "method": MessageLookupByLibrary.simpleMessage("メソッド"),
    "mihomoCompatibleUserAgent": MessageLookupByLibrary.simpleMessage(
      "Mihomo 互換",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了時に最小化"),
    "minutes": MessageLookupByLibrary.simpleMessage("分"),
    "minutesAgo": m106,
    "minutesAgoShort": m107,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage("ローカルファイルを追加"),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "ローカルマップのルールを追加",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage("拒否ルールを追加"),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("添付ファイル"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "行は script-path=a.js のようにファイル名で添付ファイルを参照します。",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "復号されるのはユーザー証明書を信頼するアプリ（主にブラウザ）だけです。",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "エクスポートして、復号したいデバイスで信頼してください。",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Flatpak 版ブラウザには、エクスポートした証明書を手動でインポートする必要があります。",
    ),
    "mitmCertificateSavedTip": m108,
    "mitmCertutilMissing": m109,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "クライアントが証明書を拒否しました。証明書をインストールするか、アプリが証明書を固定している場合はこのホストを除外してください。",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage("このホストを復号"),
    "mitmDecryptHostTip": m110,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "オンにすると、天机云は復号するホストに送られるすべての内容（Cookie やパスワードを含む）を読み取れます。書き換えが必要なホストに限ってオンにしてください。",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage("復号から除外"),
    "mitmExcludeHostTip": m111,
    "mitmFileTooLarge": m112,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "先頭の - は除外を表し、最初に一致した項目が優先されます。",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage("無視された行"),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "root が見つかったため、証明書は Magisk、KernelSU または APatch のモジュール「TianjiCloud MITM CA」としてシステムの信頼できる証明書に追加されます。以後この端末のすべてのアプリが信頼し、秘密鍵を持つ人はこの端末の HTTPS 通信を復号できます。元に戻すには証明書を再生成するか、root マネージャーでモジュールを削除して再起動してください。root が拒否された場合はユーザー証明書としてインストールします。",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "root が見つからないため、ユーザー証明書としてのみインストールできます。復号されるのはユーザー証明書を信頼するアプリ（主にブラウザ）だけで、他のアプリは記載したホストへの接続に失敗するため、それらのホストは記載しないでください。Android 11 以降はシステム設定で手動でインストールを完了します。",
    ),
    "mitmMissingStores": m113,
    "mitmModule": MessageLookupByLibrary.simpleMessage("モジュール"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Surge モジュール、Loon プラグイン、Quantumult X スニペット、Stash オーバーライドのいずれでもありません",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "ルーティングルールはプロファイル自身のルールより前に入ります。",
    ),
    "mitmModuleScriptsChanged": m114,
    "mitmModuleSystemTip": m115,
    "mitmModules": MessageLookupByLibrary.simpleMessage("モジュール"),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("モジュールを新規作成"),
    "mitmOldCertificateLeftTip": m116,
    "mitmOldSystemCertificateLeftTip": m117,
    "mitmRemoveOldCertificateTip": m118,
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "証明書は端末の再起動後に有効になります。",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "証明書を保持する Magisk、KernelSU、APatch が見つかりません。端末の再起動後にもう一度インストールしてください。",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage("ルーティングルール"),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "このモジュールは Stash のオーバーライドのため、ルールをコピーしました。手動で追加してください。",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage("今すぐ実行"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "スクリプトは出力なしで終了しました",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "スクリプトは一致したホストの通信を読み取り、変更できます。Cookie やトークンも含まれ、独自にリクエストを送ることもできます。提供元を信頼できる場合にのみオンにしてください。",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "このモジュールのスクリプトを実行しますか？",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "条件付きの書き換えには対応していません",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage("引数でオフになっています"),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage("このイベントには対応していません"),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage("jq による書き換えには対応していません"),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "JSON 本文の書き換えには対応していません",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "ファイルがまだダウンロードされていません",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "DIRECT と REJECT のポリシーのみに対応しています",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "ヘッダー全体を 1 つのテキストとして書き換えることには対応していません",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "この行が指すファイルは添付されていません。URL を使うか、添付してください",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage("この種類のルールには対応していません"),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "この種類のスクリプトには対応していません",
    ),
    "mitmSkipSection": m119,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage("この設定には対応していません"),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage("この行を読み取れません"),
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "証明書をシステムの信頼されたルートに追加できませんでした",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("確認中…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage("未インストール"),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("信頼済み"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage("完全には信頼されていません"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixedポート"),
    "mobilePlanValidity": MessageLookupByLibrary.simpleMessage("プラン有効期限"),
    "mobileRemainingTraffic": MessageLookupByLibrary.simpleMessage("今月の残り通信量"),
    "mobileTrafficNotProxiedDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシをオンにするとモバイル通信を経由",
    ),
    "mobileTrafficNotProxiedTitle": MessageLookupByLibrary.simpleMessage(
      "モバイル通信は天機雲を経由していません",
    ),
    "mode": MessageLookupByLibrary.simpleMessage("モード"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("モノクロームアイコン"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "monthsAgo": m120,
    "monthsAgoShort": m121,
    "more": MessageLookupByLibrary.simpleMessage("その他"),
    "myThemeName": MessageLookupByLibrary.simpleMessage("マイ外観"),
    "myThemes": MessageLookupByLibrary.simpleMessage("マイテーマ"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "既定で使う DNS サーバーです。例：223.5.5.5、tls://1.1.1.1、https://dns.google/dns-query",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "一致したドメインは、Nameserver と Fallback より優先してここで指定した DNS サーバーを使います。",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("ボトムバー"),
    "network": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "networkAccessDeniedError": m122,
    "networkBadResponseError": m123,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "リクエストはキャンセルされました",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "サーバーに接続できませんでした。ネットワーク接続またはプロキシ設定を確認してください",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "サーバーのアドレスを解決できませんでした。URL が正しいこと、DNS が使えることを確認してください",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("ネットワーク名"),
    "networkNotFoundError": m124,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "リクエストが多すぎます（HTTP 429）。しばらく待ってから再試行してください",
    ),
    "networkRequestFailed": m125,
    "networkSecret": MessageLookupByLibrary.simpleMessage("ネットワークシークレット"),
    "networkServerError": m126,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("ネットワーク速度"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("トラフィックの引き継ぎ"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "リクエストがタイムアウトしました。ネットワークまたはプロキシを確認してから再試行してください",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "安全な接続に失敗しました。サーバー証明書が無効か、接続が傍受されている可能性があります",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("ネットワーク種別"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("次の一致"),
    "no": MessageLookupByLibrary.simpleMessage("いいえ"),
    "noData": MessageLookupByLibrary.simpleMessage("データがありません"),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報がありません"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage("今後表示しない"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークがありません"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("ネットワーク不使用アプリ"),
    "noResolve": MessageLookupByLibrary.simpleMessage("IPを解決しない"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage("ホスト名を解決しない"),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("一致する結果はありません"),
    "nodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "この外部リソースはテキストファイルではありません",
    ),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "notRunning": MessageLookupByLibrary.simpleMessage("停止中"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "現在のプロキシグループは選択できません",
    ),
    "noticeAcknowledge": MessageLookupByLibrary.simpleMessage("了解"),
    "noticeDateTime": m127,
    "noticeLevelCritical": MessageLookupByLibrary.simpleMessage("緊急"),
    "noticeLevelInfo": MessageLookupByLibrary.simpleMessage("情報"),
    "noticeLevelWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "noticeMeta": m128,
    "noticePublishedAt": m129,
    "noticeValidBetween": m130,
    "noticeValidFrom": m131,
    "noticeValidUntil": m132,
    "noticeView": MessageLookupByLibrary.simpleMessage("表示"),
    "noticeViewDetails": MessageLookupByLibrary.simpleMessage("詳細を見る"),
    "notices": MessageLookupByLibrary.simpleMessage("お知らせ"),
    "noticesActive": MessageLookupByLibrary.simpleMessage("現在有効"),
    "noticesAllCount": m133,
    "noticesEmpty": MessageLookupByLibrary.simpleMessage("お知らせはありません"),
    "noticesEnded": MessageLookupByLibrary.simpleMessage("終了"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("同期間隔（分）"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルを追加して始めましょう",
    ),
    "nullTip": m134,
    "numberRangeTip": m135,
    "numberTip": m136,
    "obfs": MessageLookupByLibrary.simpleMessage("難読化"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("難読化ホスト"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("難読化モード"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("難読化パラメータ"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage("難読化パスワード"),
    "onDemand": MessageLookupByLibrary.simpleMessage("オンデマンド"),
    "onDemandAddWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi を追加"),
    "onDemandAllowed": MessageLookupByLibrary.simpleMessage("許可済み"),
    "onDemandExcludeGroup": MessageLookupByLibrary.simpleMessage(
      "プロキシ不要の Wi-Fi",
    ),
    "onDemandGoAuthorize": MessageLookupByLibrary.simpleMessage("許可する"),
    "onDemandLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名の取得に必要です",
    ),
    "onDemandPermissions": MessageLookupByLibrary.simpleMessage("権限"),
    "onDemandToggleDesc": MessageLookupByLibrary.simpleMessage(
      "下の Wi-Fi に接続すると自動で切断し、離れると復帰します",
    ),
    "onboardingCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "インターネットアクセスを確認しています…",
    ),
    "onboardingClipboardEmpty": MessageLookupByLibrary.simpleMessage(
      "クリップボードに内容がありません",
    ),
    "onboardingConfirmNote": MessageLookupByLibrary.simpleMessage(
      "上のサブスクリプションリンク全体を確認してからインポートしてください。",
    ),
    "onboardingConfirmTitle": MessageLookupByLibrary.simpleMessage("回線を取得"),
    "onboardingConnect": MessageLookupByLibrary.simpleMessage("接続"),
    "onboardingConnectFailed": MessageLookupByLibrary.simpleMessage(
      "接続できませんでした。後でもう一度お試しください。",
    ),
    "onboardingConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "onboardingConnectedNoInternet": MessageLookupByLibrary.simpleMessage(
      "接続済みですが、インターネットにアクセスできません",
    ),
    "onboardingConnecting": MessageLookupByLibrary.simpleMessage("接続しています…"),
    "onboardingConnectingDescription": MessageLookupByLibrary.simpleMessage(
      "接続後、実際に一度インターネットへアクセスして確認します。",
    ),
    "onboardingContinue": MessageLookupByLibrary.simpleMessage("続ける"),
    "onboardingDescription": MessageLookupByLibrary.simpleMessage(
      "ユーザーパネルの「我的设备」で「添加设备」を選ぶと、QRコードとバインドコードが表示されます。",
    ),
    "onboardingExit": MessageLookupByLibrary.simpleMessage("出口"),
    "onboardingExpireDate": MessageLookupByLibrary.simpleMessage("有効期限"),
    "onboardingFailureEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "プランの期限が切れているか、今月の通信量を使い切った可能性があります。更新または通信量のリセット後、「再試行」を押してください。",
    ),
    "onboardingFailureEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションに利用可能なノードがありません",
    ),
    "onboardingFailureExpiredDescription": MessageLookupByLibrary.simpleMessage(
      "パネルでサブスクリプションをリセットした可能性があります。ユーザーパネルからサブスクリプションアドレスをコピーし直して、ここに貼り付けてください。",
    ),
    "onboardingFailureExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクの有効期限が切れています",
    ),
    "onboardingFailureNotSubscriptionDescription":
        MessageLookupByLibrary.simpleMessage(
          "ユーザーパネルで「サブスクリプションアドレスをコピー」を押し、ここに貼り付けてください。",
        ),
    "onboardingFailureNotSubscriptionTitle":
        MessageLookupByLibrary.simpleMessage("これはサブスクリプションリンクではありません"),
    "onboardingFailureUnknownDescription": MessageLookupByLibrary.simpleMessage(
      "ネットワークを確認して再試行してください。",
    ),
    "onboardingFailureUnknownTitle": MessageLookupByLibrary.simpleMessage(
      "インポートに失敗しました",
    ),
    "onboardingFailureUnreachableDescription":
        MessageLookupByLibrary.simpleMessage(
          "現在のネットワークがこのドメインを制限している可能性があります。ステータスページに予備アドレスがあります。後でもう一度お試しください。",
        ),
    "onboardingFailureUnreachableTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションアドレスに接続できません",
    ),
    "onboardingImported": m137,
    "onboardingImporting": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを取得しています…",
    ),
    "onboardingImportingDescription": MessageLookupByLibrary.simpleMessage(
      "ノード一覧とプラン情報を読み込んでいます",
    ),
    "onboardingInternetVerified": MessageLookupByLibrary.simpleMessage(
      "インターネットアクセス · 確認済み",
    ),
    "onboardingNoSubscription": MessageLookupByLibrary.simpleMessage(
      "バインドコードがまだありませんか？ユーザーパネルを開く",
    ),
    "onboardingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "現在のノードが一時的に利用できない可能性があります。ノードを切り替えると解決することがほとんどです。",
    ),
    "onboardingNotNow": MessageLookupByLibrary.simpleMessage("今はしない"),
    "onboardingOpenPanel": MessageLookupByLibrary.simpleMessage("ユーザーパネルを開く"),
    "onboardingPasteAgain": MessageLookupByLibrary.simpleMessage("もう一度貼り付ける"),
    "onboardingPasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "クリップボードからサブスクリプションリンクを貼り付け",
    ),
    "onboardingPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "クリップボードを読み取るのはボタンを押したときだけです。サブスクリプションリンクはこの端末にのみ保存されます。",
    ),
    "onboardingRemainingTraffic": MessageLookupByLibrary.simpleMessage("残り通信量"),
    "onboardingScanQr": MessageLookupByLibrary.simpleMessage(
      "パネルの QR コードをスキャン",
    ),
    "onboardingSwitchNode": MessageLookupByLibrary.simpleMessage("ノードを切り替える"),
    "onboardingTitle": MessageLookupByLibrary.simpleMessage("この端末をバインドして開始"),
    "onboardingViewStatus": MessageLookupByLibrary.simpleMessage("予備アドレスを見る"),
    "onboardingVpnDescription": MessageLookupByLibrary.simpleMessage(
      "The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.",
    ),
    "onboardingVpnTitle": MessageLookupByLibrary.simpleMessage("システムの許可が必要です"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "プロキシトラフィックのみ集計",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "optional": MessageLookupByLibrary.simpleMessage("任意"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("元の URL"),
    "other": MessageLookupByLibrary.simpleMessage("その他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("その他の貢献者"),
    "otherProfilesTitle": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "outbound": MessageLookupByLibrary.simpleMessage("アウトバウンド"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("出口"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("アウトバウンド IP"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "outboundModeDescription": MessageLookupByLibrary.simpleMessage(
      "通常は「ルール」のままにしてください。グローバルでは中国本土の通信もプロキシ経由になり、直接接続ではすべての回線が使えなくなります。",
    ),
    "outboundModeDirectWarning": MessageLookupByLibrary.simpleMessage(
      "直接接続モードが有効です",
    ),
    "outboundModeGlobalWarning": MessageLookupByLibrary.simpleMessage(
      "グローバルモードが有効です",
    ),
    "outboundModeRestoreRule": MessageLookupByLibrary.simpleMessage("ルールに戻す"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("宛先を上書き"),
    "overrideEntries": MessageLookupByLibrary.simpleMessage("上書き項目"),
    "overridesLabel": MessageLookupByLibrary.simpleMessage("オーバーライド"),
    "overview": MessageLookupByLibrary.simpleMessage("概要"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("純粋なIPを解析"),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "pasteFromClipboardImport": MessageLookupByLibrary.simpleMessage(
      "クリップボードから追加",
    ),
    "peers": MessageLookupByLibrary.simpleMessage("ピア"),
    "photoLibraryOpenFailed": MessageLookupByLibrary.simpleMessage(
      "フォトライブラリを開けませんでした。しばらくしてからもう一度お試しください。",
    ),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("アルバムから選択"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("最前面に固定"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAVを連携してください"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "有効なQRコードをアップロードしてください",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("プラグイン"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("プラグイン暗号方式"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("プラグインホスト"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("プラグインモード"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("プラグインパスワード"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("プラグインパス"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage("プラグインユーザー名"),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("別のポートを入力してください"),
    "portHopping": MessageLookupByLibrary.simpleMessage("ポートホッピング"),
    "portTip": m138,
    "portValue": m139,
    "ports": MessageLookupByLibrary.simpleMessage("ポート"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("事前共有鍵"),
    "preferred": MessageLookupByLibrary.simpleMessage("優先"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("前提条件"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("キーの組み合わせを押してください"),
    "preview": MessageLookupByLibrary.simpleMessage("ベータ"),
    "previewReadOnly": MessageLookupByLibrary.simpleMessage("読み取り専用"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("前の一致"),
    "privateKey": MessageLookupByLibrary.simpleMessage("秘密鍵"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage("秘密鍵のパスフレーズ"),
    "process": MessageLookupByLibrary.simpleMessage("プロセス"),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileAddCustomSourceDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルのプロキシ・グループ・ルールを作成",
    ),
    "profileAddFileSourceDesc": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "profileAddLinkSourceDesc": MessageLookupByLibrary.simpleMessage(
      "ユーザーパネルからリンクをコピー",
    ),
    "profileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "インポート前に検証します。解析に失敗しても現在のプロファイルは置き換えません。",
    ),
    "profileAlreadyExistsUpdated": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションは既に存在するため更新しました",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("有効な間隔を入力してください"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("自動更新間隔を入力してください"),
    "profileBatchImportSummary": m140,
    "profileDaysLeft": m141,
    "profileExpiresIn": m142,
    "profileExpiryNotifications": MessageLookupByLibrary.simpleMessage(
      "有効期限とデータ使用量の通知",
    ),
    "profileExpiryNotificationsDesc": MessageLookupByLibrary.simpleMessage(
      "Notifies you when the plan or traffic is nearly used up",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されています。自動更新を無効にしますか？",
    ),
    "profileImportSuccess": MessageLookupByLibrary.simpleMessage(
      "プロファイルをインポートしました",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル名を入力してください",
    ),
    "profilePreviewTitle": MessageLookupByLibrary.simpleMessage("設定プレビュー"),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用されます。追加していない項目はデフォルト値を使用します。",
    ),
    "profileShowPlanInfo": MessageLookupByLibrary.simpleMessage("ホームにプラン情報を表示"),
    "profileSwitchNote": MessageLookupByLibrary.simpleMessage(
      "切り替えると接続が再確立されます。失敗した場合は現在の設定を保持します。",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用され、ネットワーク設定の仮想アダプター上書き項目より優先されます。",
    ),
    "profileUpdatedAt": m143,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効なプロファイルURLを入力してください",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルのURLを入力してください",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイルの並べ替え"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "protocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("プロトコルパラメータ"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("プロトコルバージョン"),
    "providerBuiltIn": MessageLookupByLibrary.simpleMessage("内蔵"),
    "providerCount": m144,
    "providerInUse": m145,
    "providerLocalFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "providerOnlineSubscription": MessageLookupByLibrary.simpleMessage(
      "オンライン購読",
    ),
    "providerUpdateFailedUsingOld": MessageLookupByLibrary.simpleMessage(
      "更新失敗、旧バージョンを使用",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage("リモートリソースのみ対応しています"),
    "providers": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxiesCount": m146,
    "proxiesProfileLabel": m147,
    "proxiesRemovedTip": m148,
    "proxiesReplacedTip": m149,
    "proxyAvailability": m150,
    "proxyChains": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyConnectionDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "オフ · オンにすると天機雲ノード経由で転送されます",
    ),
    "proxyConnectionEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "オン · 端末の通信は天機雲ノード経由で転送されます",
    ),
    "proxyConnectionTitle": MessageLookupByLibrary.simpleMessage("プロキシ接続"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage("プロキシグループが空です"),
    "proxyGroupInUse": m151,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "起動するとここにグループが表示されます",
    ),
    "proxyGroupsCount": m152,
    "proxyProviders": MessageLookupByLibrary.simpleMessage("プロキシプロバイダー"),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシサーバーのドメイン名の解決にのみ使います。",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "一致したプロキシサーバーのドメイン名は、Proxy Server Nameserver より優先してここで指定した DNS サーバーを使います。",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("プロキシタイプ"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("キャッシュを整理"),
    "publicKey": MessageLookupByLibrary.simpleMessage("公開鍵"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("ピュアブラック"),
    "pureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "ダークモード時に有効。OLED 画面の消費電力を節約します",
    ),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("ピュアブラックモード"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("バインド用 QR コードをスキャン"),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "このリンクは長すぎて QR コードにできません。「リンクをコピー」を使ってください。",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("クイック操作"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("クイック編集"),
    "quickLines": MessageLookupByLibrary.simpleMessage("よく使う回線"),
    "recentDnsQueries": MessageLookupByLibrary.simpleMessage("最近の DNS クエリ"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("最近のリクエスト"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("おすすめ"),
    "recordType": MessageLookupByLibrary.simpleMessage("レコードタイプ"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直す"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage("証明書を再生成"),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "新しい証明書が現在の証明書を置き換えます。天机云は可能な場合、現在の証明書をこのデバイスの信頼されたルートから削除します。現在の証明書を信頼している他のデバイスには、新しい証明書をインストールする必要があります。",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("正規表現"),
    "releaseCache": MessageLookupByLibrary.simpleMessage("キャッシュを解放"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("メモリを解放"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "メモリの解放に失敗しました",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("リモート宛先"),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage("リモート DNS 解決"),
    "remoteTelegramSupport": MessageLookupByLibrary.simpleMessage(
      "Telegram サポート",
    ),
    "remoteUpdateRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "This version is too old. Please update to continue.",
    ),
    "remoteUpdateRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "アップデートが必要です",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("削除"),
    "rename": MessageLookupByLibrary.simpleMessage("名前を変更"),
    "renameLook": MessageLookupByLibrary.simpleMessage("名前を変更"),
    "renew": MessageLookupByLibrary.simpleMessage("更新する"),
    "renewUpgrade": MessageLookupByLibrary.simpleMessage("更新 / プランをアップグレード"),
    "replace": MessageLookupByLibrary.simpleMessage("置換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("すべて置換"),
    "request": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requestBody": MessageLookupByLibrary.simpleMessage("リクエストボディ"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("リクエストヘッダー"),
    "requests": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage("リクエストと更新"),
    "required": MessageLookupByLibrary.simpleMessage("必須"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "このページには変更があります。リセットしてもよろしいですか？",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("リセットしてもよろしいですか？"),
    "residentialActiveDesc": MessageLookupByLibrary.simpleMessage(
      "接続後、プロキシが必要な通信はこの回線を使用します。",
    ),
    "residentialApplyFailed": MessageLookupByLibrary.simpleMessage(
      "この回線を適用できませんでした。再試行するか、別の回線を選んでください。",
    ),
    "residentialApplying": MessageLookupByLibrary.simpleMessage("適用中…"),
    "residentialBulkBypass": MessageLookupByLibrary.simpleMessage(
      "動画と大容量ダウンロードは通常回線を使用し、住宅回線の通信量を消費しません。",
    ),
    "residentialBulkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "大容量通信の迂回が未確認です。動画やダウンロードが住宅回線を使う場合があります。",
    ),
    "residentialChange": MessageLookupByLibrary.simpleMessage("出口を変更"),
    "residentialChoose": MessageLookupByLibrary.simpleMessage("出口を選択"),
    "residentialExitLocked": MessageLookupByLibrary.simpleMessage(
      "住宅出口はダッシュボードで選択してください。住宅ルーティング有効中は他のグループから変更できません。",
    ),
    "residentialExitSheetSubtitle": MessageLookupByLibrary.simpleMessage(
      "AI とプロキシが必要なグループは選択した回線を使用します。",
    ),
    "residentialExitSheetTitle": MessageLookupByLibrary.simpleMessage(
      "住宅回線の出口を選択",
    ),
    "residentialExplanation": MessageLookupByLibrary.simpleMessage(
      "既定のプロキシ通信は選択した住宅回線を使用し、中国本土と直接通信はサブスクリプションに従います。大容量通信の迂回が有効な場合は下に表示します。一部の宛先ではサーバーが別の出口を使用する場合があります。",
    ),
    "residentialFollowSelected": MessageLookupByLibrary.simpleMessage(
      "AI とプロキシを選択した住宅回線に接続",
    ),
    "residentialLoadingCatalog": MessageLookupByLibrary.simpleMessage(
      "住宅回線を読み込み中…",
    ),
    "residentialLoadingCatalogDesc": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの利用可能な回線を読み込んでいます。",
    ),
    "residentialManageSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを管理",
    ),
    "residentialMissing": MessageLookupByLibrary.simpleMessage(
      "選択した住宅出口はこのサブスクリプションに存在しません。",
    ),
    "residentialMissingDesc": MessageLookupByLibrary.simpleMessage(
      "別の出口を選ぶまでプロキシ通信はブロックされます。中国本土への直結通信は変わりません。",
    ),
    "residentialNoPlan": MessageLookupByLibrary.simpleMessage(
      "利用可能な住宅回線がありません",
    ),
    "residentialNoPlanDesc": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションには現在利用できる住宅出口がありません。サブスクリプションのポリシーを使うか、サブスクリプションパネルを確認してください。",
    ),
    "residentialNoticeBody": m153,
    "residentialNoticeChange": MessageLookupByLibrary.simpleMessage("別の住宅回線"),
    "residentialNoticeRetry": MessageLookupByLibrary.simpleMessage("再試行"),
    "residentialNoticeTitle": MessageLookupByLibrary.simpleMessage(
      "住宅回線を一時的に利用できません",
    ),
    "residentialOutbound": MessageLookupByLibrary.simpleMessage("住宅回線"),
    "residentialPageExplanation": MessageLookupByLibrary.simpleMessage(
      "切り替えると、プロキシが必要なグループはすぐに選択した住宅回線から出るようになり、接続が一時的に再確立されます。中国本土と直接接続の通信は引き続きサブスクリプションに従います。一部の宛先はサーバー側の代替出口を使う場合があります。",
    ),
    "residentialPending": MessageLookupByLibrary.simpleMessage(
      "回線を切り替えています。しばらくお待ちください。",
    ),
    "residentialResetFailed": MessageLookupByLibrary.simpleMessage(
      "新しい出口は有効ですが、既存の接続を閉じられませんでした。再接続するまで以前の出口を使う場合があります。",
    ),
    "residentialRouteNote": MessageLookupByLibrary.simpleMessage(
      "IP カードは現在の確認先に対する出口を表示するだけで、すべてのサイトが同じ出口とは限りません。",
    ),
    "residentialSelected": MessageLookupByLibrary.simpleMessage("選択中"),
    "residentialSubscriptionPolicy": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションのポリシー",
    ),
    "residentialTitle": MessageLookupByLibrary.simpleMessage("住宅回線"),
    "residentialUnavailable": MessageLookupByLibrary.simpleMessage("利用不可"),
    "residentialUseExit": m154,
    "residentialUseSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションのポリシーを使用",
    ),
    "residentialUsingSubscription": MessageLookupByLibrary.simpleMessage(
      "住宅出口は未選択です。プロキシが必要な通信はサブスクリプションのポリシーに従います。",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔"),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "自動更新間隔は0より大きくしてください",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("リソース"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "ルールに従うを有効にすると DNS 接続がルールに従います。Proxy Server Nameserver の設定が必要です。",
    ),
    "response": MessageLookupByLibrary.simpleMessage("レスポンス"),
    "responseBody": MessageLookupByLibrary.simpleMessage("レスポンスボディ"),
    "responseCode": MessageLookupByLibrary.simpleMessage("応答コード"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage("レスポンスヘッダー"),
    "restart": MessageLookupByLibrary.simpleMessage("再起動"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("コアを再起動してもよろしいですか？"),
    "restartService": MessageLookupByLibrary.simpleMessage("サービスを再起動"),
    "restore": MessageLookupByLibrary.simpleMessage("復元"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("すべてのデータを復元"),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage("プロファイルのみ復元"),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("復元方式"),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage("互換"),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage("上書き"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage("復元が完了しました"),
    "result": MessageLookupByLibrary.simpleMessage("結果"),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("ルートアドレス"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage("ルート除外アドレス"),
    "routingMark": MessageLookupByLibrary.simpleMessage("ルーティングマーク"),
    "routingResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "ルーティングリソース",
    ),
    "routingResourcesSubtitle": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由と直接接続するサイトを決めます。",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("ロシア語"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage("論理ルール AND"),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage("完全なドメインにマッチ"),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインキーワードにマッチ",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインの正規表現でマッチ",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインサフィックスにマッチ",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "ワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "DSCPマークにマッチ（tproxy udpインバウンドのみ）",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "宛先ポート範囲にマッチ",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage("IPの国コードにマッチ"),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Geosite 内のドメインにマッチ",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage("インバウンド名にマッチ"),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドポートにマッチ",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドタイプにマッチ",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドユーザー名にマッチ（/ で複数指定可）",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "IPが属するASNにマッチ",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "IPアドレス範囲にマッチ（IP-CIDR6 は別名です）",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "IPアドレス範囲にマッチ",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "IPサフィックス範囲にマッチ",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのリクエストにマッチ（条件不要）",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "TCPまたはUDPにマッチ",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage("論理ルール NOT"),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("論理ルール OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名でマッチ（Androidではパッケージ名にマッチ）",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名の正規表現でマッチ（Androidではパッケージ名にマッチ）",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名のワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスのフルパスでマッチ",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスパスの正規表現でマッチ",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスパスのワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "再マッチ名にマッチ（複数は / で区切る）",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "ルールセットを参照します。rule-providersの設定が必要です",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPの国コードにマッチ",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPが属するASNにマッチ",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPアドレス範囲にマッチ",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPサフィックス範囲にマッチ",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "送信元ポート範囲にマッチ",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "サブルールへマッチします。括弧の使い方に注意してください",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "LinuxのユーザーIDにマッチ",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("ルールが空です"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "ルールは 1 項目に 1 つのルールを書いた YAML リストにしてください。例：- DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent を直接接続",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "DNS over TLS をブロック",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "プロキシのループバックを防止",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("QUIC をブロック"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("STUN をブロック"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("LAN 直接接続"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple と Microsoft に直接接続",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("ルールプロバイダー"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "ルールセットに使用できるエントリがありません",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "この mrs ファイルを読み込めません",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "ルールセットにドメインと IP 範囲が混在しているため、種類を判別できません",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルールターゲット"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "ルールは対応する種類で始めてください。例：DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("ルール"),
    "rulesCount": m155,
    "runTime": MessageLookupByLibrary.simpleMessage("稼働時間"),
    "running": MessageLookupByLibrary.simpleMessage("実行中"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("ランタイム設定"),
    "safeMode": MessageLookupByLibrary.simpleMessage("セーフモード"),
    "safeModeAppTitle": m156,
    "saturation": MessageLookupByLibrary.simpleMessage("彩度"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "saveCurrentLook": MessageLookupByLibrary.simpleMessage("マイテーマとして保存"),
    "saveLookFailed": MessageLookupByLibrary.simpleMessage(
      "外観を保存できませんでした。もう一度お試しください。",
    ),
    "scanBindQr": MessageLookupByLibrary.simpleMessage("QRコードでバインド"),
    "scene": MessageLookupByLibrary.simpleMessage("シーン"),
    "sceneAi": MessageLookupByLibrary.simpleMessage("AI"),
    "sceneAiNote": MessageLookupByLibrary.simpleMessage(
      "AI サービスは AI モードの経路を使用し、中国本土向け通信は直接接続",
    ),
    "sceneDaily": MessageLookupByLibrary.simpleMessage("日常"),
    "sceneDailyBypass": MessageLookupByLibrary.simpleMessage(
      "大容量通信は住宅回線を自動的に迂回し、中国本土向け通信は直接接続",
    ),
    "sceneDailyNote": MessageLookupByLibrary.simpleMessage("中国本土向け通信は直接接続"),
    "sceneSuspended": MessageLookupByLibrary.simpleMessage("住宅回線モードではシーン切替を停止"),
    "sceneUnavailable": MessageLookupByLibrary.simpleMessage("シーンは利用できません"),
    "sceneUnavailableDesc": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションにはシーングループがまだありません。サポートへお問い合わせいただくか、プロキシページで切り替えてください。",
    ),
    "sceneUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "一部のルールを切り替えられませんでした",
    ),
    "sceneWatch": MessageLookupByLibrary.simpleMessage("視聴"),
    "sceneWatchNote": MessageLookupByLibrary.simpleMessage(
      "ストリーミングは視聴モードの経路を使用し、中国本土向け通信は直接接続",
    ),
    "script": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプトモード：拡張スクリプトでプロファイル全体を書き換えます",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage("選択項目へスクロール"),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secondsCount": m157,
    "secretKey": MessageLookupByLibrary.simpleMessage("キー"),
    "sectionsInEffect": m158,
    "select": MessageLookupByLibrary.simpleMessage("選択"),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage("ルールセットを選択してください"),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "振り分け戦略を選択してください",
    ),
    "selectionConfirming": MessageLookupByLibrary.simpleMessage("出口を確認しています…"),
    "selectionGroupOverridden": MessageLookupByLibrary.simpleMessage(
      "自動グループが別のノードを選びました。固定するにはノードを手動で選択してください。",
    ),
    "selectionNotCaptured": MessageLookupByLibrary.simpleMessage(
      "端末の通信はまだ取り込まれていません。下のシステムプロキシまたは仮想アダプターを有効にしてください。",
    ),
    "selectionRecheck": MessageLookupByLibrary.simpleMessage("再確認"),
    "selectionResidentialLocked": MessageLookupByLibrary.simpleMessage(
      "住宅回線がプロキシ通信を制御しています。住宅回線カードで回線を変更するか、サブスクリプションのルーティングに戻してください。",
    ),
    "selectionUnknown": MessageLookupByLibrary.simpleMessage(
      "出口が選択と異なります。原因を確認できませんでした。もう一度確認してください。",
    ),
    "selectionUnknownPending": MessageLookupByLibrary.simpleMessage(
      "出口が選択と異なります。原因を確認しています…",
    ),
    "send": MessageLookupByLibrary.simpleMessage("送信"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage("スマートフォンから送信"),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "スマートフォンから届いたリンクをインポートしますか？",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "このデバイスはローカルネットワークに接続されていません",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクまたはプロキシ共有リンク",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "送信しました。もう一方のデバイスでインポートを確認してください。",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "天机云にリンクを送信",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "スマートフォンからリンクを受け取るには、天机云がローカルネットワークにアクセスするための「付近のデバイス」権限が必要です。アプリの設定でオンにしてください。",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "スマートフォンのカメラでコードをスキャンし、開いたページにリンクを貼り付けてください。両方のデバイスを同じネットワークに接続する必要があります。",
    ),
    "server": MessageLookupByLibrary.simpleMessage("サーバー"),
    "service": MessageLookupByLibrary.simpleMessage("サービス"),
    "serviceAbnormalCount": m159,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage("すべて利用可能"),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("利用可能"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("ブロック済み"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("すべて検査"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("近日提供予定"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "許可されていない ISP",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("検出に失敗しました"),
    "serviceManage": MessageLookupByLibrary.simpleMessage("AI 検出項目"),
    "serviceMemory": MessageLookupByLibrary.simpleMessage("サービスのメモリ"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage("オリジナル作品のみ"),
    "servicePending": MessageLookupByLibrary.simpleMessage("未検査"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage("アクセス制限"),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "ダッシュボードに表示",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("サービス状態"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("利用不可"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage("対象外の地域"),
    "settingEntries": MessageLookupByLibrary.simpleMessage("設定項目"),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "settingsCount": m160,
    "shareLinkUnreadable": m161,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "リンクからプロキシを読み取れませんでした",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "別のデバイスの天机云でスキャンすると、このプロファイルをインポートできます。",
    ),
    "show": MessageLookupByLibrary.simpleMessage("表示"),
    "showLess": MessageLookupByLibrary.simpleMessage("折りたたむ"),
    "showMore": MessageLookupByLibrary.simpleMessage("展開"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "通知に停止ボタンを表示",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("パスワードを表示"),
    "sidebar": MessageLookupByLibrary.simpleMessage("サイドバー"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("サイレント起動"),
    "singleImport": MessageLookupByLibrary.simpleMessage("個別インポート"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "ここにはリンクを 1 つだけ入力してください。複数の場合は一覧のクイック編集を使ってください",
    ),
    "singleValueTip": m162,
    "siteRulesAddDomain": MessageLookupByLibrary.simpleMessage("ドメインを追加"),
    "siteRulesConflict": MessageLookupByLibrary.simpleMessage(
      "別の場所でルールが更新されたため、再読み込みしました。",
    ),
    "siteRulesDelete": MessageLookupByLibrary.simpleMessage("ルールを削除"),
    "siteRulesDomainLabel": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "siteRulesDuplicate": MessageLookupByLibrary.simpleMessage(
      "このウェブサイトのルールはすでにあります。",
    ),
    "siteRulesEnabled": MessageLookupByLibrary.simpleMessage("ルールを有効化"),
    "siteRulesInvalidDomain": MessageLookupByLibrary.simpleMessage(
      "有効なドメイン名を入力してください。",
    ),
    "siteRulesNoTargets": MessageLookupByLibrary.simpleMessage(
      "利用可能な出口がサーバーから返されませんでした。",
    ),
    "siteRulesNotBound": MessageLookupByLibrary.simpleMessage(
      "この端末を連携するとウェブサイトルールを管理できます。",
    ),
    "siteRulesNotEligible": MessageLookupByLibrary.simpleMessage(
      "現在のプランではウェブサイトルールを利用できません。",
    ),
    "siteRulesObject": MessageLookupByLibrary.simpleMessage("ウェブサイトまたはサービス"),
    "siteRulesOffline": MessageLookupByLibrary.simpleMessage(
      "ウェブサイトルールを読み込めません。接続を確認して再試行してください。",
    ),
    "siteRulesProtected": MessageLookupByLibrary.simpleMessage(
      "このドメインは保護されているため、振り分けできません。",
    ),
    "siteRulesRefresh": MessageLookupByLibrary.simpleMessage("再試行"),
    "siteRulesRequestFailed": MessageLookupByLibrary.simpleMessage(
      "リクエストに失敗しました。",
    ),
    "siteRulesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "ウェブサイトルールを保存できませんでした",
    ),
    "siteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "ルールを保存しました。サブスクリプションを更新中…",
    ),
    "siteRulesSaving": MessageLookupByLibrary.simpleMessage("ウェブサイトルールを保存中…"),
    "siteRulesSubscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "ルールは保存されましたが、サブスクリプションを更新できませんでした。再試行するか、後で手動更新してください。",
    ),
    "size": MessageLookupByLibrary.simpleMessage("サイズ"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("証明書の検証をスキップ"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("スキップするドメイン"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("スキップする宛先アドレス"),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "サーバー証明書の検証をスキップ",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("スキップする送信元アドレス"),
    "slide": MessageLookupByLibrary.simpleMessage("スライド"),
    "sliders": MessageLookupByLibrary.simpleMessage("スライダ"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "sniffer": MessageLookupByLibrary.simpleMessage("スニッファー"),
    "socksPort": MessageLookupByLibrary.simpleMessage("SOCKSポート"),
    "softStyle": MessageLookupByLibrary.simpleMessage("ソフト"),
    "sort": MessageLookupByLibrary.simpleMessage("並べ替え"),
    "source": MessageLookupByLibrary.simpleMessage("ソース"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("送信元IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊プロキシ"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊ルール"),
    "spectrum": MessageLookupByLibrary.simpleMessage("スペクトル"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage("速度統計"),
    "splitStrategy": MessageLookupByLibrary.simpleMessage("振り分け戦略"),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "振り分け戦略は空にできません",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("SSIDが空です"),
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("スタックトレース"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "標準モード：プロファイルにルールを追加します",
    ),
    "start": MessageLookupByLibrary.simpleMessage("開始"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("最初から作成"),
    "startVpn": MessageLookupByLibrary.simpleMessage("VPNを起動しています…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage("起動とバックグラウンド"),
    "status": MessageLookupByLibrary.simpleMessage("状態"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "DNS を無効にすると、システム DNS を使用します。",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "アップデートのダウンロードを中止しますか？",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("VPNを停止しています…"),
    "strategy": MessageLookupByLibrary.simpleMessage("戦略"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("厳格なルーティング"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "厳格なルーティングは DNS などの通信が仮想アダプターを迂回するのを防ぎます。IPv6 がオフの場合、この端末の IPv6 通信は遮断されます。",
    ),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "subscriptionAllEntriesFailed": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの更新に失敗しました：どの回線エントリにも現在接続できません",
    ),
    "subscriptionDetails": MessageLookupByLibrary.simpleMessage("詳細"),
    "subscriptionExpiryNoticeBody": m163,
    "subscriptionExpiryNoticeTitle": m164,
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage("サブスクリプション情報"),
    "subscriptionLink": MessageLookupByLibrary.simpleMessage("サブスクリプションリンク"),
    "subscriptionUserAgent": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの User-Agent",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage("sudo のパスワードを入力"),
    "suspended": MessageLookupByLibrary.simpleMessage("一時停止中…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("プロファイルを切り替え"),
    "switchProfileShort": MessageLookupByLibrary.simpleMessage("切替"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "system": MessageLookupByLibrary.simpleMessage("システム"),
    "systemApp": MessageLookupByLibrary.simpleMessage("システムアプリ"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemService": MessageLookupByLibrary.simpleMessage("システムサービス"),
    "systemServiceAbnormal": MessageLookupByLibrary.simpleMessage("異常"),
    "systemServiceDescription": MessageLookupByLibrary.simpleMessage(
      "管理者権限で実行し、仮想アダプター、ルート、システムプロキシの設定と復元を行います。",
    ),
    "systemServiceInstall": MessageLookupByLibrary.simpleMessage("インストール"),
    "systemServiceNotInstalled": MessageLookupByLibrary.simpleMessage(
      "未インストール",
    ),
    "systemServiceRefresh": MessageLookupByLibrary.simpleMessage("更新"),
    "systemServiceRepair": MessageLookupByLibrary.simpleMessage("修復"),
    "systemServiceRunning": MessageLookupByLibrary.simpleMessage(
      "インストール済み・実行中",
    ),
    "systemServiceRunningShort": MessageLookupByLibrary.simpleMessage("実行中"),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("タブアニメーション"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage("アイコンをタップして再試行"),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage("タップして許可"),
    "target": MessageLookupByLibrary.simpleMessage("宛先"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP同時接続"),
    "testInterval": MessageLookupByLibrary.simpleMessage("テスト間隔"),
    "testUrl": MessageLookupByLibrary.simpleMessage("テストURL"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("使用時にテスト"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキストの拡大縮小"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "アプリ内の文字はこの大きさで表示されます",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "themePresetAurora": MessageLookupByLibrary.simpleMessage("オーロラ"),
    "themePresetDefault": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "themePresetMidnight": MessageLookupByLibrary.simpleMessage("深夜"),
    "themePresetMinimal": MessageLookupByLibrary.simpleMessage("ミニマル"),
    "themePresetWarmGold": MessageLookupByLibrary.simpleMessage("ウォームゴールド"),
    "themePresets": MessageLookupByLibrary.simpleMessage("テーマ"),
    "tianjiBackupLineActive": MessageLookupByLibrary.simpleMessage(
      "Backup IP line",
    ),
    "tianjiCurrentLine": MessageLookupByLibrary.simpleMessage("現在の回線"),
    "tianjiLineIp": m165,
    "tianjiLineRegular": MessageLookupByLibrary.simpleMessage("通常回線"),
    "tianjiLineTitle": MessageLookupByLibrary.simpleMessage("回線"),
    "tianjiSubscriptionOnly": MessageLookupByLibrary.simpleMessage(
      "TianjiCloud サブスクリプションのみ対応しています",
    ),
    "tianjiSubscriptionUpdateInterval": m166,
    "tianjiSwitchBackAction": MessageLookupByLibrary.simpleMessage(
      "Switch back",
    ),
    "tianjiSwitchToRegularLine": MessageLookupByLibrary.simpleMessage(
      "通常回線に戻す",
    ),
    "tight": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "time": MessageLookupByLibrary.simpleMessage("時刻"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage("最初のバイトまでの時間"),
    "timeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("ティント"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "toggle": MessageLookupByLibrary.simpleMessage("切り替え"),
    "tolerance": MessageLookupByLibrary.simpleMessage("許容値"),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "torch": MessageLookupByLibrary.simpleMessage("ライト"),
    "total": MessageLookupByLibrary.simpleMessage("合計"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("ダウンロード量"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("合計トラフィック"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("アップロード量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("TProxyポート"),
    "traffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "trafficMainlandThisMonth": MessageLookupByLibrary.simpleMessage(
      "今月の中国本土への直接通信",
    ),
    "trafficOtherDirect": MessageLookupByLibrary.simpleMessage("直接通信（地域未確認）"),
    "trafficPeak": m167,
    "trafficSavedThisMonth": MessageLookupByLibrary.simpleMessage("今月の節約"),
    "trafficStats": MessageLookupByLibrary.simpleMessage("通信統計"),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "この端末の今月の中国本土直結通信、VPN 通信、節約したプロキシ通信です。",
    ),
    "trafficStatsScope": MessageLookupByLibrary.simpleMessage(
      "この端末の今月分のみを集計します。アプリが取得した通信が対象です。",
    ),
    "trafficTotal": m168,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("トラフィック統計"),
    "transport": MessageLookupByLibrary.simpleMessage("トランスポート"),
    "transportHeaders": m169,
    "trayCopyProxyCommand": MessageLookupByLibrary.simpleMessage(
      "ターミナル用プロキシコマンドをコピー",
    ),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage("切断"),
    "trayLaunchAtLogin": MessageLookupByLibrary.simpleMessage("ログイン時に起動"),
    "trayNotConnected": MessageLookupByLibrary.simpleMessage("未接続"),
    "trayOpenApp": MessageLookupByLibrary.simpleMessage("Tianji Cloud を開く…"),
    "trayPreferences": MessageLookupByLibrary.simpleMessage("環境設定"),
    "trayShowMainWindow": MessageLookupByLibrary.simpleMessage("メインウィンドウを表示"),
    "trayTun": MessageLookupByLibrary.simpleMessage("仮想アダプター"),
    "trustCertificate": MessageLookupByLibrary.simpleMessage("証明書を信頼"),
    "tun": MessageLookupByLibrary.simpleMessage("仮想アダプター"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "仮想アダプターの権限を取得できなかったため、オフにしました。",
    ),
    "tunAuthorizationFallback": MessageLookupByLibrary.simpleMessage(
      "仮想アダプターの使用が許可されるまで、システムプロキシを使用します。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("仮想アダプターは管理者モードでのみ有効です。"),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "ここで追加した項目は、すべてのプロファイルの仮想アダプター設定を上書きします。追加していない項目はプロファイル自身の設定のままです。カスタムプロファイル自身が追加した項目が優先されます。",
    ),
    "tunParams": MessageLookupByLibrary.simpleMessage("仮想アダプターの設定"),
    "tunStartFailedFallback": MessageLookupByLibrary.simpleMessage(
      "仮想ネットワークアダプターを起動できなかったため、一時的にシステムプロキシを使用します。",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("オフにする"),
    "turnOn": MessageLookupByLibrary.simpleMessage("オンにする"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("UDP リレーモード"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("UDP タイムアウト"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "UDP タイムアウトは秒単位で、gvisor・system・mixed スタックでのみ有効です。",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("最高"),
    "unbindDevice": MessageLookupByLibrary.simpleMessage("バインドを解除"),
    "unbindDeviceConfirm": MessageLookupByLibrary.simpleMessage(
      "この端末のバインドを解除しますか？ローカル鍵とサブスクリプションキャッシュが削除されます。",
    ),
    "unbindDeviceDesc": MessageLookupByLibrary.simpleMessage(
      "この端末のバインドを解除し、ローカル鍵とキャッシュを削除します",
    ),
    "unbindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "端末のバインドを解除しました",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("統一遅延"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "遅延結果からハンドシェイク時間を除く",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("不明なネットワークエラー"),
    "unmaximize": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unnamed": MessageLookupByLibrary.simpleMessage("名称未設定"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("固定を解除"),
    "unreadableProfileRows": m170,
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateAll": MessageLookupByLibrary.simpleMessage("すべて更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "更新をダウンロードできませんでした。",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "アップデートのダウンロードを開始しました。進行状況はダッシュボードで確認できます。",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "アップデートのダウンロードテスト",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage("更新に失敗しました"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "更新をインストールできませんでした。リリースページからダウンロードできます。",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "ダウンロードした更新を検証できませんでした。",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("アップデートの準備完了"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "The update has downloaded. Tap to install it. The connection will briefly drop during installation.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "更新をインストールするため天机云を終了し、完了後に再び起動します。",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("アップロード"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("アップロード帯域幅"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("URL 書き換え"),
    "urlTip": m171,
    "useHosts": MessageLookupByLibrary.simpleMessage("Hostsを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムのHostsを使用"),
    "usedShort": MessageLookupByLibrary.simpleMessage("使用済み"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("使用済みトラフィック"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
    "validUntil": m172,
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "view": MessageLookupByLibrary.simpleMessage("表示"),
    "viewAll": MessageLookupByLibrary.simpleMessage("すべて表示"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("仮想 IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("ビビッド"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "VPN関連の設定が変更されました。タップして再起動",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "VPN の権限が許可されなかったため、VPN は起動しませんでした。ほかのアプリが常時接続 VPN に設定されている場合も起動できません。",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN サービスを起動できませんでした。",
    ),
    "vpnTraffic": MessageLookupByLibrary.simpleMessage("VPN"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV設定"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("ホワイトリストモード"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("システムに書き込む"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "システムに書き込むを有効にするとシステムクロックも設定します。Android では無視されます。",
    ),
    "yearsAgo": m173,
    "yearsAgoShort": m174,
    "yes": MessageLookupByLibrary.simpleMessage("はい"),
    "zhCN": MessageLookupByLibrary.simpleMessage("簡体字中国語"),
    "zzAutoUpdateHours": m175,
    "zzAutoUpdateIntervalLabel": m176,
    "zzExpiryDate": m177,
    "zzProfileBasedOnOverrides": m178,
    "zzProfileExpiredDays": m179,
    "zzProfileImportHint": m180,
    "zzProfileImportedOn": m181,
    "zzQuickClipboard": MessageLookupByLibrary.simpleMessage("クリップボード"),
    "zzQuickLocalFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "zzQuickScan": MessageLookupByLibrary.simpleMessage("スキャン"),
    "zzRemaining": MessageLookupByLibrary.simpleMessage("残り"),
    "zzRemainingDayUnit": MessageLookupByLibrary.simpleMessage("日"),
    "zzRenewUpgradeShort": MessageLookupByLibrary.simpleMessage("更新 / アップグレード"),
    "zzTotalQuota": m182,
    "zzzAppRulesPendingSync": m183,
  };
}
