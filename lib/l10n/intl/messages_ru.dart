// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(count) => "Выбрано: ${count}";

  static String m1(name) => "«${name}» добавлен в локальные прокси";

  static String m2(name) => "«${name}» уже есть в локальных прокси";

  static String m3(count) => "${count} маршрутов";

  static String m4(node) => "${node} временно недоступна";

  static String m5(node) => "Не удалось подключиться к ${node}";

  static String m6(node) => "${node}: тайм-аут";

  static String m7(node) => "Автоматически переключено на ${node}";

  static String m8(count, skipped) =>
      "Будет добавлено: ${count}, пропущено (уже есть): ${skipped}";

  static String m9(used, limit) =>
      "Достигнут лимит устройств (${used} / ${limit}). Отвяжите одно в разделе «Мои устройства».";

  static String m10(time) => "Проверено в ${time}";

  static String m11(count) =>
      "${Intl.plural(count, one: '1 конфигурация', few: '${count} конфигурации', other: '${count} конфигураций')}";

  static String m12(line) => "Трафик пойдёт через «${line}»";

  static String m13(name, status) => "Сейчас: ${name} · ${status}";

  static String m14(hours) => "Каждые ${hours} ч";

  static String m15(actual, expected) =>
      "Выход находится в регионе «${actual}», а выбранная линия — в регионе «${expected}»";

  static String m16(expected, actual) =>
      "The exit does not match the selected line: the selected line is in ${expected}, but the actual exit is in ${actual}. Tap to check again.";

  static String m17(name, ip) =>
      "Выбранная линия «${name}» совпадает с выходом ${ip}";

  static String m18(date) => "Срок истекает ${date}";

  static String m19(hours) => "Каждые ${hours} ч";

  static String m20(value) => "Коэффициент ${value}×";

  static String m21(days) => "Истёк ${days} дн. назад";

  static String m22(date) =>
      "Срок действия плана истёк ${date}. Продлите его и повторно проверьте ту же ссылку.";

  static String m23(step, total) =>
      "Шаг ${step} из ${total} · Проверка подписки";

  static String m24(count) => "Отмечено · ${count}";

  static String m25(count) => "Выбрано приложений: ${count}";

  static String m26(name) =>
      "Домашняя группа закреплена за «${name}». Измените её в списке домашних линий.";

  static String m27(count) => "Found ${count} lines across all groups";

  static String m28(time) => "Подписка обновлена ${time}";

  static String m29(categories) =>
      "Категории с прямым выходом через дата-центр: ${categories}";

  static String m30(name) => "Переключиться на ${name}?";

  static String m31(quota) => "${quota} / мес.";

  static String m32(quota) => "Всего ${quota}";

  static String m33(version) => "Доступна новая версия: ${version}";

  static String m34(percent) => "Использовано ${percent}%";

  static String m35(detail) => "Не удалось очистить данные: ${detail}";

  static String m36(time, platform, version) =>
      "Время копии: ${time}\nУстройство: ${platform} (${version})\n\nВосстановить настройки из этой копии?";

  static String m37(count, download, upload) =>
      "Всего подключений: ${count} · Загрузка ${download} · Отправка ${upload} · Выберите строку, чтобы увидеть цепочку и совпавшее правило";

  static String m38(code) =>
      "Windows отказалась запускать TianjiCloudCore.exe (ошибка ${code}). Политики контроля приложений, такие как Smart App Control или AppLocker, блокируют неподписанные программы; разрешите 天机云 в этой политике или отключите её и повторите попытку.";

  static String m39(count) =>
      "Соединение прервано. Автоматическое восстановление не удалось после ${count} попыток";

  static String m40(reason) => "Приложение потеряло связь с ядром: ${reason}";

  static String m41(name) =>
      "Приложение два раза подряд не смогло завершить запуск. Чтобы разорвать цикл, профиль ${name} снят с выбора, а автоматическая настройка пропущена. Вы можете выбрать его снова в любой момент.";

  static String m42(url) => "Создать профиль по ссылке ${url}?";

  static String m43(members, count) => "${members} и ещё ${count}";

  static String m44(count) => "Используется в правилах: ${count}";

  static String m45(count, label) =>
      "${Intl.plural(count, one: 'Пользовательские профили не поддерживают подправила, поэтому отброшено ${label} правило SUB-RULE', few: 'Пользовательские профили не поддерживают подправила, поэтому отброшено ${label} правила SUB-RULE', many: 'Пользовательские профили не поддерживают подправила, поэтому отброшено ${label} правил SUB-RULE', other: 'Пользовательские профили не поддерживают подправила, поэтому отброшено ${label} правила SUB-RULE')}";

  static String m46(message) =>
      "Ядро не может разобрать этот прокси: ${message}";

  static String m47(proxy, target) =>
      "${proxy} подключается через ${target}, а ${target} снова ведёт к ${proxy}, поэтому подключение зацикливается";

  static String m48(name) =>
      "Имя ${name} уже занято другим прокси или группой прокси";

  static String m49(path) =>
      "Группы прокси ссылаются друг на друга по кругу: ${path}";

  static String m50(name) =>
      "Резервом для пустой группы может быть только прокси, а ${name} не существует или является группой прокси";

  static String m51(name, message) =>
      "${name}: недопустимое регулярное выражение: ${message}";

  static String m52(name) => "Прокси для подключения ${name} не существует";

  static String m53(names) => "Эти провайдеры прокси не существуют: ${names}";

  static String m54(names) => "Эти прокси или политики не существуют: ${names}";

  static String m55(name) =>
      "${name} — встроенное имя политики, его нельзя использовать";

  static String m56(count) =>
      "Проблем: ${count}, применение профиля может завершиться ошибкой";

  static String m57(count) => "Используется в группах: ${count}";

  static String m58(object) => "Куда направлять ${object}?";

  static String m59(object, route) =>
      "Применяется сразу: ${object} использует ${route}, остальной трафик без изменений";

  static String m60(count, names) =>
      "Активно правил: ${count} · ${names} и другие";

  static String m61(delay) => "Сейчас быстрее всего: ${delay} мс";

  static String m62(installed, selected) =>
      "${installed} apps installed · ${selected} selected";

  static String m63(count) => "${count} линий";

  static String m64(count) => "Next: choose a line (${count})";

  static String m65(region) => "${region} (автовыбор быстрейшего)";

  static String m66(region, delay) =>
      "По региону: ${region} (быстрейший ${delay} мс)";

  static String m67(region) => "По региону: ${region}";

  static String m68(count) =>
      "${Intl.plural(count, one: '${count} день назад', few: '${count} дня назад', many: '${count} дней назад', other: '${count} дня назад')}";

  static String m69(count) => "${count} дн. назад";

  static String m70(label) =>
      "Вы уверены, что хотите удалить выбранные элементы (${label})?";

  static String m71(label) => "Вы уверены, что хотите удалить «${label}»?";

  static String m72(hours) =>
      "Ресурсы проверяются каждые ${hours} ч.; при ошибке загрузки продолжает использоваться предыдущая версия.";

  static String m73(label) => "Сведения: ${label}";

  static String m74(failed, passed, unverified) =>
      "Failed ${failed} · Passed ${passed} · Unverified ${unverified}";

  static String m75(name) =>
      "Подключение через ${name} ведёт обратно к прокси, который его использует, поэтому соединение остановлено";

  static String m76(label) => "Поле «${label}» не может быть пустым";

  static String m77(label) => "«${label}» уже существует";

  static String m78(count) => "Ошибок: ${count}. Нажмите, чтобы посмотреть";

  static String m79(label, message) => "${label}: ${message}";

  static String m80(minutes) =>
      "Слишком частые отправки. Повторите примерно через ${minutes} мин.";

  static String m81(name) => "${name}: уже последняя версия";

  static String m82(name) => "${name}: обновлено";

  static String m83(count) => "Групп: ${count}";

  static String m84(count) => "Тайм-аут: ${count}";

  static String m85(days) =>
      "Тариф истекает через ${days} дн., затем подключение недоступно.";

  static String m86(action) =>
      "Уже используется для «${action}». Выберите другое сочетание.";

  static String m87(modifiers) =>
      "Добавьте хотя бы одну из клавиш: ${modifiers}";

  static String m88(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m89(count) => "${count} ч назад";

  static String m90(encoding) =>
      "Не удалось декодировать ${encoding}, показаны данные в том виде, в каком они были переданы.";

  static String m91(memory, body) =>
      "Когда записей станет столько или они займут ${memory} памяти, самые старые удаляются первыми. От каждого тела сохраняются первые ${body}.";

  static String m92(invalid, total) =>
      "Недействительно: ${invalid} из ${total}";

  static String m93(target) => "${target} — недопустимая политика";

  static String m94(proxyName) => "${proxyName} — недопустимый прокси";

  static String m95(providerName) =>
      "${providerName} — недопустимый провайдер прокси";

  static String m96(ruleSet) => "${ruleSet} — недопустимый набор правил";

  static String m97(subRule) => "${subRule} — недопустимый SUB_RULE";

  static String m98(count) =>
      "${Intl.plural(count, one: '${count} элемент', few: '${count} элемента', many: '${count} элементов', other: '${count} элемента')}";

  static String m99(line, message) => "Строка ${line}: ${message}";

  static String m100(node) => "Текущая линия ${node} недоступна";

  static String m101(appName) =>
      "1. Откройте Системные настройки > Конфиденциальность и безопасность\n2. Выберите Службы геолокации\n3. Найдите и отметьте ${appName} в списке\n\nПосле настройки вернитесь в приложение и продолжайте работу. Спасибо за сотрудничество.";

  static String m102(reason) =>
      "Поддержка хочет просмотреть ваши журналы: ${reason}";

  static String m103(reason) => "Не удалось отправить: ${reason}";

  static String m104(label, max) => "«${label}» — не более ${max} символов";

  static String m105(size) => "Освобождено ${size}";

  static String m106(count) =>
      "${Intl.plural(count, one: '${count} минуту назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m107(count) => "${count} мин назад";

  static String m108(fileName) =>
      "Файл ${fileName} сохранён в «Загрузки». Установите его в настройках: Безопасность › Шифрование и учётные данные › Установка сертификата › Сертификат ЦС.";

  static String m109(command) =>
      "Chrome и Firefox используют собственные хранилища сертификатов, для которых нужен certutil: ${command}";

  static String m110(host) =>
      "Добавить ${host} в список имён хостов? 天机云 сможет читать всё, что на него отправляется, включая cookie и пароли.";

  static String m111(host) =>
      "Добавить -${host} в начало списка имён хостов? После этого узел никогда не будет расшифровываться.";

  static String m112(size) => "Файл больше ${size} МБ";

  static String m113(stores) => "Ещё не добавлен в: ${stores}";

  static String m114(name) =>
      "Скрипты модуля ${name} изменились, модуль выключен";

  static String m115(system) =>
      "Написан для ${system}; некоторые строки могут не подходить к приложениям на этом устройстве.";

  static String m116(name) =>
      "Не удалось удалить старый сертификат ${name}. Удалите его из доверенных корневых сертификатов вручную.";

  static String m117(name) =>
      "Старый сертификат ${name} всё ещё среди доверенных системных сертификатов. Разрешите 天机云 доступ root в менеджере root и создайте сертификат заново или удалите там модуль «TianjiCloud MITM CA» и перезагрузите устройство.";

  static String m118(name) =>
      "Удалите старый сертификат ${name} в настройках: Безопасность › Шифрование и учётные данные › Надёжные учётные данные › Пользователь, затем установите новый.";

  static String m119(section) => "Раздел [${section}] не поддерживается";

  static String m120(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m121(count) => "${count} мес. назад";

  static String m122(code) =>
      "Сервер запретил доступ (HTTP ${code}). Возможно, ссылка устарела или учётные данные неверны";

  static String m123(code) => "Сервер отклонил запрос (HTTP ${code})";

  static String m124(code) =>
      "По этому адресу ничего не найдено (HTTP ${code}). Проверьте правильность URL";

  static String m125(detail) => "Сетевой запрос не выполнен: ${detail}";

  static String m126(code) =>
      "На сервере произошла ошибка (HTTP ${code}). Повторите попытку позже";

  static String m127(month, day, time) => "${day}.${month} ${time}";

  static String m128(level, date) => "${level} · ${date}";

  static String m129(date) => "Опубликовано ${date}";

  static String m130(start, end) => "${start} — ${end}";

  static String m131(date) => "Действует с ${date}";

  static String m132(date) => "Действует до ${date}";

  static String m133(count) => "Все уведомления (${count})";

  static String m134(label) => "Пока нет: ${label}";

  static String m135(label, min, max) =>
      "Значение «${label}» должно быть от ${min} до ${max}";

  static String m136(label) => "Значение «${label}» должно быть числом";

  static String m137(count) => "Импортировано · ${count} узлов";

  static String m138(label) =>
      "Значение «${label}» должно быть от 1024 до 49151";

  static String m139(port) => "Порт ${port}";

  static String m140(success, updated, failed, reason) =>
      "Импортировано: ${success}, обновлено: ${updated}, ошибок: ${failed}. Первая ошибка: ${reason}";

  static String m141(days) => "Осталось дней: ${days}";

  static String m142(date, days) => "Истекает ${date}, осталось дней: ${days}";

  static String m143(time) => "Обновлено ${time}";

  static String m144(count) => "${count} элементов";

  static String m145(label, profiles) =>
      "«${label}» всё ещё используется профилями: ${profiles}. После удаления они будут работать неправильно. Вы уверены, что хотите удалить его?";

  static String m146(count, label) =>
      "${Intl.plural(count, other: '${label} прокси')}";

  static String m147(name, count) => "${name} и другие (${count} прокси)";

  static String m148(removed) =>
      "Будут удалены прокси: ${removed}. Строка с изменённым именем считается новым прокси, а пользовательские профили, ссылающиеся на удалённые, пометят их как отсутствующие. Применить?";

  static String m149(removed, added) =>
      "Будут удалены прокси: ${removed}. Будут добавлены: ${added}. Строка с изменённым именем считается новым прокси, а пользовательские профили, ссылающиеся на удалённые, пометят их как отсутствующие. Применить?";

  static String m150(available, total) => "Доступно ${available}/${total}";

  static String m151(label) =>
      "На «${label}» всё ещё ссылаются правила, группы прокси, прокси для подключения, DNS или NTP этого профиля, и после удаления эти ссылки перестанут работать. Вы уверены, что хотите удалить её?";

  static String m152(count, label) =>
      "${Intl.plural(count, one: '${label} группа прокси', few: '${label} группы прокси', many: '${label} групп прокси', other: '${label} группы прокси')}";

  static String m153(line) =>
      "Три проверки линии «${line}» подряд завершились неудачно. Проверьте линию или повторите попытку.";

  static String m154(name) => "Использовать ${name}";

  static String m155(count, label) =>
      "${Intl.plural(count, one: '${label} правило', few: '${label} правила', many: '${label} правил', other: '${label} правила')}";

  static String m156(appName) => "${appName} (Безопасный режим)";

  static String m157(count) =>
      "${Intl.plural(count, one: '${count} секунда', few: '${count} секунды', many: '${count} секунд', other: '${count} секунды')}";

  static String m158(count) => "Действуют: ${count}";

  static String m159(count) => "Проблем: ${count}";

  static String m160(count) =>
      "${Intl.plural(count, one: '${count} настройка', few: '${count} настройки', many: '${count} настроек', other: '${count} настройки')}";

  static String m161(link) => "Не удалось прочитать прокси из ${link}";

  static String m162(label) => "«${label}» — только одно значение";

  static String m163(name, date) => "${name} · ${date}";

  static String m164(days) => "До окончания плана осталось ${days} дн.";

  static String m165(region) => "IP-линия · ${region}";

  static String m166(hours) => "Каждые ${hours} ч (задаётся Tianji Cloud)";

  static String m167(value) => "Пик ${value}";

  static String m168(value) => "Всего ${value}";

  static String m169(transport) => "Заголовки ${transport}";

  static String m170(count) =>
      "Не удалось прочитать профилей: ${count}; они пропущены.";

  static String m171(label) => "Значение «${label}» должно быть URL";

  static String m172(date) => "Действителен до ${date}";

  static String m173(count) =>
      "${Intl.plural(count, one: '${count} год назад', few: '${count} года назад', many: '${count} лет назад', other: '${count} года назад')}";

  static String m174(count) =>
      "${Intl.plural(count, one: '${count} г. назад', few: '${count} г. назад', many: '${count} л. назад', other: '${count} г. назад')}";

  static String m175(hours) => "автообновление каждые ${hours} ч";

  static String m176(count, unit) => "Автообновление каждые ${count} ${unit}";

  static String m177(date) => "Истекает ${date}";

  static String m178(count) =>
      "На основе текущей подписки · правил переопределения: ${count}";

  static String m179(count) => "Ссылка подписки · истекла ${count} дн. назад";

  static String m180(scheme) =>
      "Можно также открыть ссылку привязки ${scheme} в браузере, чтобы привязать устройство.";

  static String m181(date) => "Локальный файл · импортирован ${date}";

  static String m182(quota) => "Всего ${quota}";

  static String m183(count) =>
      "Не удалось синхронизировать локальные правила (${count}): некоторые выходы недоступны";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "accentAmber": MessageLookupByLibrary.simpleMessage("Янтарный"),
    "accentCoral": MessageLookupByLibrary.simpleMessage("Коралловый"),
    "accentForest": MessageLookupByLibrary.simpleMessage("Лесной"),
    "accentGraphite": MessageLookupByLibrary.simpleMessage("Графитовый"),
    "accentSakura": MessageLookupByLibrary.simpleMessage("Сакура"),
    "accentTeal": MessageLookupByLibrary.simpleMessage("Бирюзовый"),
    "accentTianjiBlue": MessageLookupByLibrary.simpleMessage("Небесно-синий"),
    "accentViolet": MessageLookupByLibrary.simpleMessage("Фиолетовый"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Контроль доступа"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Через VPN проходят только выбранные приложения",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Контроль доступа приложений отключён",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Выбранные приложения исключаются из VPN",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "action": MessageLookupByLibrary.simpleMessage("Действие"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage(
      "Проверить все задержки",
    ),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Прямой режим"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage(
      "Глобальный режим",
    ),
    "actionMode": MessageLookupByLibrary.simpleMessage("Переключить режим"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Режим правил"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Старт/Стоп"),
    "actionTun": MessageLookupByLibrary.simpleMessage("Виртуальный адаптер"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Обновить профили",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Показать/Скрыть"),
    "add": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Добавить прокси"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Добавить фильтры"),
    "addNodes": MessageLookupByLibrary.simpleMessage("Добавить узлы"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Добавить параметр",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Добавить группу прокси",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage(
      "Добавить параметр",
    ),
    "addSsid": MessageLookupByLibrary.simpleMessage("Добавить SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Добавить в локальные прокси",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Добавленные правила"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Дополнительные параметры",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Префикс имени"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Суффикс имени"),
    "address": MessageLookupByLibrary.simpleMessage("Адрес"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Введите корректный адрес WebDAV",
    ),
    "adjustDashboardCardsDescription": MessageLookupByLibrary.simpleMessage(
      "Менять порядок, добавлять или скрывать карточки",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Расширенная конфигурация",
    ),
    "advancedConfigGroup": MessageLookupByLibrary.simpleMessage("Конфигурация"),
    "advancedConfigNotice": MessageLookupByLibrary.simpleMessage(
      "Эти изменения могут нарушить подключение. Вносите их только по рекомендации поддержки.",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Зашифрованный профиль",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Секретный ключ age"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "Профиль зашифрован с помощью age, для расшифровки нужен секретный ключ age",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "aiAvailability": MessageLookupByLibrary.simpleMessage("Доступность ИИ"),
    "aiChecksFootnote": MessageLookupByLibrary.simpleMessage(
      "«Доступность ИИ» на главной и быстрая диагностика проверяют эти сервисы",
    ),
    "all": MessageLookupByLibrary.simpleMessage("Все"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "Все используемые прокси",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Все используемые провайдеры прокси",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Разрешить приложениям обходить VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Разрешить LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("Разрешённые IP"),
    "alreadyInLocalProxies": m2,
    "alreadyLatest": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "alwaysOnVpn": MessageLookupByLibrary.simpleMessage(
      "Всегда включённый VPN",
    ),
    "alwaysOnVpnAlwaysOnOnly": MessageLookupByLibrary.simpleMessage(
      "Включено; включите ещё защиту от обрыва",
    ),
    "alwaysOnVpnDescription": MessageLookupByLibrary.simpleMessage(
      "Включите в системных настройках — без утечек при обрыве",
    ),
    "alwaysOnVpnGoToSettings": MessageLookupByLibrary.simpleMessage(
      "Открыть настройки",
    ),
    "alwaysOnVpnHintLockdown": MessageLookupByLibrary.simpleMessage(
      "Блокировать соединения без VPN",
    ),
    "alwaysOnVpnHintTitle": MessageLookupByLibrary.simpleMessage(
      "Включите оба пункта в настройках",
    ),
    "alwaysOnVpnHintVpn": MessageLookupByLibrary.simpleMessage(
      "Постоянная VPN",
    ),
    "alwaysOnVpnIntroConnected": MessageLookupByLibrary.simpleMessage(
      "После включения телефон останется без интернета, пока VPN не подключён (например, когда закончится тариф). При необходимости это можно в любой момент отключить в системных настройках.",
    ),
    "alwaysOnVpnIntroLocation": MessageLookupByLibrary.simpleMessage(
      "Google также определяет местоположение по окружающим Wi-Fi и вышкам сотовой связи, и прокси на это не влияет. Если это важно, отключите «Точность геолокации Google» в системных настройках.",
    ),
    "alwaysOnVpnLater": MessageLookupByLibrary.simpleMessage("Не сейчас"),
    "alwaysOnVpnPointCutoff": MessageLookupByLibrary.simpleMessage(
      "Без VPN сети нет",
    ),
    "alwaysOnVpnPointCutoffDesc": MessageLookupByLibrary.simpleMessage(
      "Например, при окончании тарифа; отключить можно в системе в любой момент",
    ),
    "alwaysOnVpnPointLocation": MessageLookupByLibrary.simpleMessage(
      "Стабильнее местоположение",
    ),
    "alwaysOnVpnPointLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Снижает риск, что Google определит регион как Китай",
    ),
    "alwaysOnVpnPointNoLeak": MessageLookupByLibrary.simpleMessage(
      "Без утечек при обрыве",
    ),
    "alwaysOnVpnPointNoLeakDesc": MessageLookupByLibrary.simpleMessage(
      "Пока VPN не подключён, трафик не идёт в обход",
    ),
    "alwaysOnVpnProtected": MessageLookupByLibrary.simpleMessage(
      "Защита при обрыве включена",
    ),
    "alwaysOnVpnRecommended": MessageLookupByLibrary.simpleMessage(
      "Рекомендуется: без утечек при обрыве",
    ),
    "alwaysOnVpnStatusOff": MessageLookupByLibrary.simpleMessage("Выкл."),
    "alwaysOnVpnStatusOn": MessageLookupByLibrary.simpleMessage("Вкл."),
    "alwaysOnVpnStatusPartial": MessageLookupByLibrary.simpleMessage(
      "Частично",
    ),
    "androidSharedMemory": MessageLookupByLibrary.simpleMessage(
      "На Android ядро работает в процессе приложения, поэтому память объединена.",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("Ответы"),
    "antiLeakMode": MessageLookupByLibrary.simpleMessage(
      "Усиленная защита от утечек",
    ),
    "antiLeakModeBoundaryNote": MessageLookupByLibrary.simpleMessage(
      "Примечание: прокси защищает сетевой уровень, но отпечатки JS, WebGL и Canvas внутри браузера ограничиваются настройками самого браузера.",
    ),
    "antiLeakModeBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "При отключении блокирует трафик в обход Tianji Cloud",
    ),
    "antiLeakModeBusinessDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Blocks traffic from bypassing the proxy while Tianji Cloud is disconnected",
    ),
    "antiLeakModeBusinessNote": MessageLookupByLibrary.simpleMessage(
      "With leak protection on, there is no internet while disconnected until you reconnect or turn it off.",
    ),
    "antiLeakModeDesc": MessageLookupByLibrary.simpleMessage(
      "Принудительно включает Fake-IP DNS по правилам, строгую маршрутизацию, отключает IPv6 и блокирует обход через WebRTC STUN, QUIC и DoT.",
    ),
    "app": MessageLookupByLibrary.simpleMessage("Приложение"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Контроль доступа приложений",
    ),
    "appBackground": MessageLookupByLibrary.simpleMessage("Фон"),
    "appIconDesign": MessageLookupByLibrary.simpleMessage(
      "Дизайн значка приложения",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage(
      "Нет локальных прокси",
    ),
    "appProxyAddFromFile": MessageLookupByLibrary.simpleMessage(
      "Выбрать файл или приложение",
    ),
    "appProxyAddFromFileApp": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.app)",
    ),
    "appProxyAddFromFileExe": MessageLookupByLibrary.simpleMessage(
      "Choose software from this computer (.exe)",
    ),
    "appProxyAddManual": MessageLookupByLibrary.simpleMessage(
      "Ввести имя процесса вручную",
    ),
    "appProxyAddedBadge": MessageLookupByLibrary.simpleMessage("Добавлено"),
    "appProxyManualHint": MessageLookupByLibrary.simpleMessage(
      "Напр.: Cursor.exe, ChatGPT* или */Cursor.app/*",
    ),
    "appProxyManualInlineHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Cursor.exe, ChatGPT*",
    ),
    "appProxyManualInlineLabel": MessageLookupByLibrary.simpleMessage(
      "Or enter a process name or rule",
    ),
    "appProxyPatternLabel": MessageLookupByLibrary.simpleMessage(
      "Имя процесса или шаблон пути",
    ),
    "appProxyRouteMultiCount": m3,
    "appProxyTunPromptConfirm": MessageLookupByLibrary.simpleMessage(
      "Включить и разрешить",
    ),
    "appProxyTunPromptMessage": MessageLookupByLibrary.simpleMessage(
      "Многие ИИ-программы игнорируют системный прокси. Для их работы нужен виртуальный адаптер — обязательно подтвердите запрос прав администратора на следующем шаге.",
    ),
    "appProxyTunPromptTitle": MessageLookupByLibrary.simpleMessage(
      "Включите виртуальный адаптер и выдайте права",
    ),
    "appRulesExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Выход недоступен",
    ),
    "appRulesLocalOnly": MessageLookupByLibrary.simpleMessage(
      "Сохранено только на этом устройстве",
    ),
    "appRulesSynced": MessageLookupByLibrary.simpleMessage(
      "Синхронизировано с аккаунтом",
    ),
    "appearanceCompactSidebarDescription": MessageLookupByLibrary.simpleMessage(
      "Экономит место в узком окне",
    ),
    "appearanceCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Цвета и фон",
    ),
    "appearanceDarkHint": MessageLookupByLibrary.simpleMessage(
      "Всегда тёмная тема.",
    ),
    "appearanceFollowSystemHint": MessageLookupByLibrary.simpleMessage(
      "Следовать настройке оформления устройства.",
    ),
    "appearanceLightHint": MessageLookupByLibrary.simpleMessage(
      "Всегда светлая тема.",
    ),
    "appearanceMyThemeSuffix": MessageLookupByLibrary.simpleMessage(
      " · Моя тема",
    ),
    "appearancePreviewConnectedDelay": MessageLookupByLibrary.simpleMessage(
      "Подключено · 37 мс",
    ),
    "appearancePreviewLineLabel": MessageLookupByLibrary.simpleMessage(
      "Текущая линия",
    ),
    "appearancePreviewLineName": MessageLookupByLibrary.simpleMessage(
      "Токио, резидентская · 04",
    ),
    "appearancePureBlackBackground": MessageLookupByLibrary.simpleMessage(
      "Чёрный фон",
    ),
    "appearancePureBlackDescriptionDesktop":
        MessageLookupByLibrary.simpleMessage("Действует в тёмной теме"),
    "appearanceSunriseSunset": MessageLookupByLibrary.simpleMessage(
      "Рассвет и закат",
    ),
    "appearanceSunriseSunsetHint": MessageLookupByLibrary.simpleMessage(
      "Светлая тема в 6:00 и тёмная в 18:00 каждый день.",
    ),
    "appearanceTextSize": MessageLookupByLibrary.simpleMessage("Размер текста"),
    "appearanceThemeHelp": MessageLookupByLibrary.simpleMessage(
      "Удерживайте «Мою тему», чтобы переименовать или удалить",
    ),
    "appearanceThemeHelpDesktop": MessageLookupByLibrary.simpleMessage(
      "Нажмите правой кнопкой на «Мою тему», чтобы переименовать или удалить",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Добавлять системный DNS",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Применено"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Применить сейчас"),
    "arguments": MessageLookupByLibrary.simpleMessage("Аргументы"),
    "authentication": MessageLookupByLibrary.simpleMessage("Аутентификация"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Пока включена аутентификация, системный прокси не применяется.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "authorized": MessageLookupByLibrary.simpleMessage("Разрешено"),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoChangePort": MessageLookupByLibrary.simpleMessage(
      "Выбрать свободный порт",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Автопроверка обновлений",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Автозакрытие соединений",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage(
      "Автоматическое включение",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Автозапуск"),
    "autoRoute": MessageLookupByLibrary.simpleMessage(
      "Автоматическая маршрутизация",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Автовключение"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Автовключение запускает прокси при открытии приложения.",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Автонастройка системного DNS",
    ),
    "autoSwitchNotice": MessageLookupByLibrary.simpleMessage(
      "Уведомления о смене линии",
    ),
    "autoSwitchNoticeBody": m4,
    "autoSwitchNoticeDescription": MessageLookupByLibrary.simpleMessage(
      "Показывать подсказку, когда автоматическая группа меняет линию.",
    ),
    "autoSwitchNoticeFailedBody": m5,
    "autoSwitchNoticeTimeoutBody": m6,
    "autoSwitchNoticeTitle": m7,
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Назад"),
    "backgroundAurora": MessageLookupByLibrary.simpleMessage("Сияние"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage("Размытие фона"),
    "backgroundCustomImage": MessageLookupByLibrary.simpleMessage(
      "Своё изображение",
    ),
    "backgroundDusk": MessageLookupByLibrary.simpleMessage("Сумерки"),
    "backgroundGlobe": MessageLookupByLibrary.simpleMessage("Глобус"),
    "backgroundGold": MessageLookupByLibrary.simpleMessage("Тёплое золото"),
    "backgroundHalo": MessageLookupByLibrary.simpleMessage("Сияние"),
    "backgroundMist": MessageLookupByLibrary.simpleMessage("Утренний туман"),
    "backgroundMountains": MessageLookupByLibrary.simpleMessage("Горы"),
    "backgroundNebula": MessageLookupByLibrary.simpleMessage("Туманность"),
    "backgroundOrbit": MessageLookupByLibrary.simpleMessage("Орбита"),
    "backgroundOverlay": MessageLookupByLibrary.simpleMessage(
      "Затемнение фона",
    ),
    "backgroundOverlayLight": MessageLookupByLibrary.simpleMessage("Слабое"),
    "backgroundOverlayStrong": MessageLookupByLibrary.simpleMessage("Сильное"),
    "backgroundPlanet": MessageLookupByLibrary.simpleMessage("Планета"),
    "backgroundResidentialCheck": MessageLookupByLibrary.simpleMessage(
      "Фоновая проверка домашнего IP",
    ),
    "backgroundResidentialCheckDescription": MessageLookupByLibrary.simpleMessage(
      "Проверять текущий домашний IP каждые 10 минут в фоне. Используется небольшой объём трафика.",
    ),
    "backgroundSolid": MessageLookupByLibrary.simpleMessage("Сплошной цвет"),
    "backgroundStarfield": MessageLookupByLibrary.simpleMessage(
      "Звёздный путь",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Резервное копирование"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование и восстановление",
    ),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "Резервная копия создана более новой версией приложения. Обновите приложение перед восстановлением",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервная копия создана",
    ),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Основная информация"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Базовые политики"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Массовый импорт"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage(
      "По одному элементу в строке",
    ),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "По одной ссылке на строку",
    ),
    "batchPreviewTip": m8,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "По одному URL на строку",
    ),
    "betaChannel": MessageLookupByLibrary.simpleMessage(
      "Участвовать в бета-тестировании",
    ),
    "betaChannelConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Бета-версии могут быть менее стабильными. Вы можете выйти в любой момент, отключив участие; после этого будут доступны только стабильные обновления.",
    ),
    "betaChannelConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Участвовать в бета-тестировании",
    ),
    "betaChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Попробуйте новые функции и версии раньше; выйти можно в любое время, хотя стабильность может быть ниже.",
    ),
    "betaReleaseTitle": MessageLookupByLibrary.simpleMessage(
      "Доступно бета-обновление",
    ),
    "binaryData": MessageLookupByLibrary.simpleMessage("Двоичные данные"),
    "bind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "bindCodeHint": MessageLookupByLibrary.simpleMessage("Напр.: ABCD-EFGH"),
    "bindCodeInvalidError": MessageLookupByLibrary.simpleMessage(
      "Код недействителен или истёк. Получите новый в панели.",
    ),
    "bindDevice": MessageLookupByLibrary.simpleMessage("Привязать устройство"),
    "bindDeviceLimitError": m9,
    "bindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Устройство успешно привязано",
    ),
    "bindExistingNeedsUnbindError": MessageLookupByLibrary.simpleMessage(
      "Это устройство уже привязано. Сначала отвяжите текущее устройство, проверьте сеть и повторите попытку.",
    ),
    "bindFromQrImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать изображение QR-кода",
    ),
    "bindNetworkError": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети. Проверьте подключение и повторите попытку.",
    ),
    "bindRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Слишком много попыток. Повторите позже.",
    ),
    "blacklistMode": MessageLookupByLibrary.simpleMessage(
      "Режим чёрного списка",
    ),
    "blockQuic": MessageLookupByLibrary.simpleMessage("Блокировать QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("Перезапись тела"),
    "brandName": MessageLookupByLibrary.simpleMessage("Tianji Cloud"),
    "brightness": MessageLookupByLibrary.simpleMessage("Яркость"),
    "businessAccentColor": MessageLookupByLibrary.simpleMessage("Цвет акцента"),
    "businessAccount": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "businessActivity": MessageLookupByLibrary.simpleMessage("Активность"),
    "businessActivityConnectionsEmpty": MessageLookupByLibrary.simpleMessage(
      "После подключения здесь появятся подключения в реальном времени.",
    ),
    "businessActivityDesc": MessageLookupByLibrary.simpleMessage(
      "Runtime logs, connections, DNS queries",
    ),
    "businessAdvancedFootnote": MessageLookupByLibrary.simpleMessage(
      "Обычно менять не нужно. Неверное значение может нарушить подключение; здесь всегда можно вернуть настройки по умолчанию.",
    ),
    "businessAiServiceLabel": MessageLookupByLibrary.simpleMessage(
      "Сервисы ИИ",
    ),
    "businessAiServices": MessageLookupByLibrary.simpleMessage(
      "ChatGPT · Claude",
    ),
    "businessAllLines": MessageLookupByLibrary.simpleMessage("Все линии"),
    "businessAllowBypassDescription": MessageLookupByLibrary.simpleMessage(
      "Разрешить выбранным приложениям обходить VPN.",
    ),
    "businessAppProxyTitle": MessageLookupByLibrary.simpleMessage(
      "Прокси для приложений",
    ),
    "businessAuthorizeTun": MessageLookupByLibrary.simpleMessage(
      "Авторизовать адаптер",
    ),
    "businessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Работать в фоне после входа в Windows",
    ),
    "businessAutoLaunchTitle": MessageLookupByLibrary.simpleMessage(
      "Запускать при входе",
    ),
    "businessAutoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать прежнюю линию и режим",
    ),
    "businessAutoRunTitle": MessageLookupByLibrary.simpleMessage(
      "Подключаться при запуске",
    ),
    "businessAutoTest": MessageLookupByLibrary.simpleMessage("Автотест"),
    "businessBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Сохранить профили и настройки приложения в файл.",
    ),
    "businessBackupNow": MessageLookupByLibrary.simpleMessage(
      "Создать резервную копию",
    ),
    "businessCards": MessageLookupByLibrary.simpleMessage("Карточки"),
    "businessChangeLine": MessageLookupByLibrary.simpleMessage("Сменить линию"),
    "businessCheckedAt": m10,
    "businessChooseLine": MessageLookupByLibrary.simpleMessage("Сменить линию"),
    "businessClickToConnect": MessageLookupByLibrary.simpleMessage(
      "Нажмите для подключения",
    ),
    "businessClientVersion": MessageLookupByLibrary.simpleMessage(
      "Версия клиента",
    ),
    "businessClientVersionDesc": MessageLookupByLibrary.simpleMessage(
      "Установленная версия клиента",
    ),
    "businessCloseAllConnections": MessageLookupByLibrary.simpleMessage(
      "Закрыть все",
    ),
    "businessCloseWindow": MessageLookupByLibrary.simpleMessage(
      "При закрытии окна",
    ),
    "businessConfigCount": m11,
    "businessConnectVia": m12,
    "businessConnectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "Подключено · нажмите для отключения",
    ),
    "businessContactSupport": MessageLookupByLibrary.simpleMessage(
      "Связаться с поддержкой",
    ),
    "businessCopyErrorInfo": MessageLookupByLibrary.simpleMessage(
      "Скопировать сведения об ошибке",
    ),
    "businessCurrent": MessageLookupByLibrary.simpleMessage("Текущий"),
    "businessCurrentLine": MessageLookupByLibrary.simpleMessage(
      "Текущий маршрут",
    ),
    "businessCurrentLineState": m13,
    "businessCurrentNode": MessageLookupByLibrary.simpleMessage("Текущий узел"),
    "businessDashboardEditorHint": MessageLookupByLibrary.simpleMessage(
      "Перетащите, чтобы изменить порядок. Подключение и режим выхода закреплены сверху.",
    ),
    "businessDatacenter": MessageLookupByLibrary.simpleMessage("Дата-центр"),
    "businessDelayTestShort": MessageLookupByLibrary.simpleMessage(
      "Проверить скорость",
    ),
    "businessDelayTimeout": MessageLookupByLibrary.simpleMessage("Тайм-аут"),
    "businessDeleteSubscriptionConfirm": MessageLookupByLibrary.simpleMessage(
      "Удалить текущую подписку?",
    ),
    "businessDetectedAt": MessageLookupByLibrary.simpleMessage("проверено"),
    "businessDeveloperOptionsDescription": MessageLookupByLibrary.simpleMessage(
      "Эти параметры помогают диагностировать проблемы. Обычно менять их не нужно.",
    ),
    "businessDeveloperOptionsTitle": MessageLookupByLibrary.simpleMessage(
      "Параметры разработчика",
    ),
    "businessDisclaimerAgree": MessageLookupByLibrary.simpleMessage(
      "Согласиться и продолжить",
    ),
    "businessDisclaimerAndPrivacy": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности и конфиденциальность",
    ),
    "businessDisclaimerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Показывается при первом запуске",
    ),
    "businessDisclaimerTitle": MessageLookupByLibrary.simpleMessage(
      "Прочитайте перед использованием",
    ),
    "businessDisconnect": MessageLookupByLibrary.simpleMessage("Отключить"),
    "businessDnsFailed": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "businessDnsProxyResolved": MessageLookupByLibrary.simpleMessage(
      "Разрешено через прокси",
    ),
    "businessDnsSucceeded": MessageLookupByLibrary.simpleMessage("Успешно"),
    "businessEnableRules": MessageLookupByLibrary.simpleMessage(
      "Включить умную маршрутизацию",
    ),
    "businessErrorSolutions": MessageLookupByLibrary.simpleMessage(
      "Попробуйте выполнить следующие действия",
    ),
    "businessErrorStepChangePort": MessageLookupByLibrary.simpleMessage(
      "Измените порт в Настройки → Входящие подключения и порты",
    ),
    "businessErrorStepClosePort": MessageLookupByLibrary.simpleMessage(
      "Закройте программу, использующую порт 7890, и снова откройте TianjiCloud",
    ),
    "businessEveryHours": m14,
    "businessExitAnomaly": MessageLookupByLibrary.simpleMessage(
      "Сбой линии. Обратитесь в поддержку",
    ),
    "businessExitCheckPassed": MessageLookupByLibrary.simpleMessage(
      "Проверка выхода пройдена",
    ),
    "businessExitCountryMismatch": m15,
    "businessExitKindMismatch": MessageLookupByLibrary.simpleMessage(
      "Тип выхода не совпадает с выбранной линией",
    ),
    "businessExitMismatchNotice": m16,
    "businessExitProbeDescription": MessageLookupByLibrary.simpleMessage(
      "Проверка выхода не вернула результат. Прокси может продолжать работать. Повторите проверку или запустите диагностику.",
    ),
    "businessExitProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось подтвердить выход",
    ),
    "businessExitVerified": MessageLookupByLibrary.simpleMessage(
      "Подключено · Выход проверен",
    ),
    "businessExitVerifiedDetail": m17,
    "businessExitVerifiedShort": MessageLookupByLibrary.simpleMessage(
      "Выход проверен",
    ),
    "businessExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Тариф истёк. Восстановится сразу после продления.",
    ),
    "businessExpiryDate": m18,
    "businessExpiryDateLabel": MessageLookupByLibrary.simpleMessage(
      "Дата истечения",
    ),
    "businessFollowSystem": MessageLookupByLibrary.simpleMessage(
      "Как в системе",
    ),
    "businessGeoEveryDay": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "businessGeoEveryHours": m19,
    "businessGroupHeader": MessageLookupByLibrary.simpleMessage("Группы"),
    "businessGroupLocked": MessageLookupByLibrary.simpleMessage(
      "Заблокировано",
    ),
    "businessHelp": MessageLookupByLibrary.simpleMessage("Помощь"),
    "businessHome": MessageLookupByLibrary.simpleMessage("Главная"),
    "businessHotkeyHint": MessageLookupByLibrary.simpleMessage(
      "Выберите строку, чтобы задать или изменить сочетание клавиш",
    ),
    "businessImportAgain": MessageLookupByLibrary.simpleMessage(
      "Импортировать снова",
    ),
    "businessImportRenew": MessageLookupByLibrary.simpleMessage("Продлить"),
    "businessInstalled": MessageLookupByLibrary.simpleMessage("Installed"),
    "businessIntercept": MessageLookupByLibrary.simpleMessage("Блокировать"),
    "businessKernelRestart": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро",
    ),
    "businessKernelStartFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить сервис Tianji",
    ),
    "businessKernelUptime": MessageLookupByLibrary.simpleMessage(
      "Время работы",
    ),
    "businessLegal": MessageLookupByLibrary.simpleMessage(
      "Правовая информация",
    ),
    "businessLineColumnsAuto": MessageLookupByLibrary.simpleMessage("Авто"),
    "businessLineColumnsOne": MessageLookupByLibrary.simpleMessage("1 колонка"),
    "businessLineColumnsThree": MessageLookupByLibrary.simpleMessage(
      "3 колонки",
    ),
    "businessLineColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "Колонок в ряду",
    ),
    "businessLineColumnsTwo": MessageLookupByLibrary.simpleMessage("2 колонки"),
    "businessLineCount": MessageLookupByLibrary.simpleMessage("линий"),
    "businessLineFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось завершить переключение. Повторите попытку.",
    ),
    "businessLineGroupOrder": MessageLookupByLibrary.simpleMessage(
      "Порядок групп",
    ),
    "businessLineGroupOrderHint": MessageLookupByLibrary.simpleMessage(
      "Перетащите маркеры, чтобы настроить порядок вкладок групп сверху.",
    ),
    "businessLineLayoutTitle": MessageLookupByLibrary.simpleMessage(
      "Макет отображения",
    ),
    "businessLineSelectionHint": MessageLookupByLibrary.simpleMessage(
      "Выбранная линия проверяется автоматически.",
    ),
    "businessLineSelectionHintShort": MessageLookupByLibrary.simpleMessage(
      "Выбранная линия проверяется автоматически.",
    ),
    "businessLineTitle": MessageLookupByLibrary.simpleMessage(
      "Линия по умолчанию",
    ),
    "businessLines": MessageLookupByLibrary.simpleMessage("Линии"),
    "businessLinesEmpty": MessageLookupByLibrary.simpleMessage(
      "Линии ещё не загружены. Проверьте подписку.",
    ),
    "businessLinesLoading": MessageLookupByLibrary.simpleMessage(
      "Загрузка доступных линий…",
    ),
    "businessLocalDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Printers, NAS, and other local devices bypass the proxy",
    ),
    "businessLocalDirectDescMobile": MessageLookupByLibrary.simpleMessage(
      "Принтеры, NAS и т. п. идут без прокси",
    ),
    "businessLocalExport": MessageLookupByLibrary.simpleMessage(
      "Экспорт в локальный файл",
    ),
    "businessLocalPorts": MessageLookupByLibrary.simpleMessage(
      "Локальные порты",
    ),
    "businessLocked": MessageLookupByLibrary.simpleMessage("Закреплено"),
    "businessLockedExit": MessageLookupByLibrary.simpleMessage(
      "Выход закреплён",
    ),
    "businessMainlandDirect": MessageLookupByLibrary.simpleMessage(
      "Прямое подключение к материковому Китаю",
    ),
    "businessManage": MessageLookupByLibrary.simpleMessage("Управлять"),
    "businessManualSelect": MessageLookupByLibrary.simpleMessage(
      "Выбор вручную",
    ),
    "businessMine": MessageLookupByLibrary.simpleMessage("Я"),
    "businessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "Значок в трее всегда показывает состояние соединения",
    ),
    "businessMinimizeToTray": MessageLookupByLibrary.simpleMessage(
      "Свернуть в трей",
    ),
    "businessMitmWarning": MessageLookupByLibrary.simpleMessage(
      "MITM расшифровывает HTTPS-трафик для совпавших доменов. Включайте его только для доверенных модулей.",
    ),
    "businessMonthTraffic": MessageLookupByLibrary.simpleMessage(
      "Трафик этого устройства",
    ),
    "businessMonthUsed": MessageLookupByLibrary.simpleMessage(
      "Использовано за месяц",
    ),
    "businessMoreAppearance": MessageLookupByLibrary.simpleMessage(
      "Другие параметры оформления",
    ),
    "businessMultiplier": m20,
    "businessNetworkStack": MessageLookupByLibrary.simpleMessage(
      "Сетевой стек",
    ),
    "businessNoExitInfo": MessageLookupByLibrary.simpleMessage(
      "Нет данных о выходе",
    ),
    "businessNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Устройство ещё не привязано",
    ),
    "businessNotConnected": MessageLookupByLibrary.simpleMessage(
      "Не подключено",
    ),
    "businessNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Not installed",
    ),
    "businessNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "businessOnDemandConnection": MessageLookupByLibrary.simpleMessage(
      "Подключение по требованию",
    ),
    "businessOnDemandConnectionDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect automatically when the chosen Wi-Fi is connected",
    ),
    "businessOnDemandEmpty": MessageLookupByLibrary.simpleMessage(
      "Добавьте сеть Wi-Fi, чтобы при подключении к ней приостанавливать приложение.",
    ),
    "businessOnboardingFactDashboard": MessageLookupByLibrary.simpleMessage(
      "Смотрите статистику подключений на панели",
    ),
    "businessOnboardingFactImport": MessageLookupByLibrary.simpleMessage(
      "Добавьте устройство и получите линии",
    ),
    "businessOnboardingFactStatus": MessageLookupByLibrary.simpleMessage(
      "Проверяйте состояние подключения линий",
    ),
    "businessOnboardingFailedChangeLink": MessageLookupByLibrary.simpleMessage(
      "Использовать другую ссылку подписки",
    ),
    "businessOnboardingFailedDays": m21,
    "businessOnboardingFailedExpiredDescription": m22,
    "businessOnboardingFailedExpiredTitle":
        MessageLookupByLibrary.simpleMessage("Срок действия подписки истёк"),
    "businessOnboardingFailedPackage": MessageLookupByLibrary.simpleMessage(
      "План",
    ),
    "businessOnboardingFailedPastedUrl": MessageLookupByLibrary.simpleMessage(
      "Вставленная ссылка",
    ),
    "businessOnboardingFailedRenew": MessageLookupByLibrary.simpleMessage(
      "Продлить",
    ),
    "businessOnboardingFailedRetainedConfig":
        MessageLookupByLibrary.simpleMessage(
          "Предыдущая конфигурация сохранена, клиент продолжает работать.",
        ),
    "businessOnboardingFailedRetry": MessageLookupByLibrary.simpleMessage(
      "Проверить снова",
    ),
    "businessOnboardingFailedStatus": MessageLookupByLibrary.simpleMessage(
      "Статус",
    ),
    "businessOnboardingFailedStep": m23,
    "businessOnboardingHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Подключение к Tianji Cloud за три шага",
    ),
    "businessOnboardingImportConnect": MessageLookupByLibrary.simpleMessage(
      "Импортировать и подключиться",
    ),
    "businessOnboardingScanFile": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код / выбрать файл",
    ),
    "businessOnboardingUrlHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку Tianji Cloud",
    ),
    "businessOnboardingUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Ссылка на подписку",
    ),
    "businessOpenSource": MessageLookupByLibrary.simpleMessage(
      "Лицензии открытого ПО",
    ),
    "businessOpenSourceDescription": MessageLookupByLibrary.simpleMessage(
      "На основе FlClash · GPL-3.0",
    ),
    "businessOpenSourceProjects": MessageLookupByLibrary.simpleMessage(
      "Project · Core · FlClash",
    ),
    "businessOrdinaryWebExit": MessageLookupByLibrary.simpleMessage(
      "Выход для обычных сайтов",
    ),
    "businessOutboundLabel": MessageLookupByLibrary.simpleMessage("Выход"),
    "businessOverrideSettings": MessageLookupByLibrary.simpleMessage(
      "Переопределения подписки",
    ),
    "businessPersonalizationTitle": MessageLookupByLibrary.simpleMessage(
      "Внешний вид и персонализация",
    ),
    "businessPortConflictTip": MessageLookupByLibrary.simpleMessage(
      "Порт 7890 занят другой программой, поэтому TianjiCloud не может его прослушивать. Сетевые настройки не изменены, вы можете продолжить просмотр сайтов.",
    ),
    "businessPrivacyTerms": MessageLookupByLibrary.simpleMessage(
      "Политика конфиденциальности · Условия обслуживания",
    ),
    "businessProfileAddAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Автообновление",
    ),
    "businessProfileAddClipboardRecognized":
        MessageLookupByLibrary.simpleMessage(
          "В буфере обнаружена ссылка на подписку Tianji Cloud.",
        ),
    "businessProfileAddCustomDescription": MessageLookupByLibrary.simpleMessage(
      "Добавить правила к существующей подписке",
    ),
    "businessProfileAddCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Своя конфигурация",
    ),
    "businessProfileAddFileDescription": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "businessProfileAddFileTitle": MessageLookupByLibrary.simpleMessage(
      "Локальный файл",
    ),
    "businessProfileAddLinkDescription": MessageLookupByLibrary.simpleMessage(
      "Скопируйте из панели пользователя",
    ),
    "businessProfileAddLinkTitle": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки",
    ),
    "businessProfileAddMoreOptions": MessageLookupByLibrary.simpleMessage(
      "Дополнительные параметры",
    ),
    "businessProfileAddNameHint": MessageLookupByLibrary.simpleMessage(
      "Оставьте пустым, чтобы использовать название плана из подписки",
    ),
    "businessProfileAddNameLabel": MessageLookupByLibrary.simpleMessage(
      "Название (необязательно)",
    ),
    "businessProfileAddSubmit": MessageLookupByLibrary.simpleMessage(
      "Импортировать и проверить",
    ),
    "businessProfileAddTitle": MessageLookupByLibrary.simpleMessage(
      "Добавить подписку",
    ),
    "businessProfileAddUrlHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку подписки",
    ),
    "businessProfileAddUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки",
    ),
    "businessProfileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "При импорте сначала выполняется проверка. Ошибка разбора не заменит активный профиль.",
    ),
    "businessProfileEditDelete": MessageLookupByLibrary.simpleMessage(
      "Удалить подписку",
    ),
    "businessProfileEditDeleteDescription": MessageLookupByLibrary.simpleMessage(
      "Удаляется только локальная конфигурация. Аккаунт и тариф Tianji Cloud не затрагиваются.",
    ),
    "businessProfileEditDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить подписку",
    ),
    "businessProfileEditExpire": MessageLookupByLibrary.simpleMessage(
      "Истекает",
    ),
    "businessProfileEditExtendDescription":
        MessageLookupByLibrary.simpleMessage("Активных переопределений: "),
    "businessProfileEditExtendSuffix": MessageLookupByLibrary.simpleMessage(
      " items",
    ),
    "businessProfileEditExtensionTitle": MessageLookupByLibrary.simpleMessage(
      "Переопределения и скрипты",
    ),
    "businessProfileEditGroupCountSuffix": MessageLookupByLibrary.simpleMessage(
      " групп",
    ),
    "businessProfileEditHide": MessageLookupByLibrary.simpleMessage("Скрыть"),
    "businessProfileEditLineCountSeparator":
        MessageLookupByLibrary.simpleMessage(" · "),
    "businessProfileEditLineLabel": MessageLookupByLibrary.simpleMessage(
      "Линии",
    ),
    "businessProfileEditManage": MessageLookupByLibrary.simpleMessage(
      "Управлять",
    ),
    "businessProfileEditOpen": MessageLookupByLibrary.simpleMessage("Открыть"),
    "businessProfileEditPlan": MessageLookupByLibrary.simpleMessage("Тариф"),
    "businessProfileEditPreviewDescription": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр только для чтения. Для изменений используйте пользовательскую конфигурацию.",
    ),
    "businessProfileEditPrivacy": MessageLookupByLibrary.simpleMessage(
      "Ссылка содержит личный токен. Не передавайте её другим.",
    ),
    "businessProfileEditRawTitle": MessageLookupByLibrary.simpleMessage(
      "Просмотр исходной конфигурации",
    ),
    "businessProfileEditRenew": MessageLookupByLibrary.simpleMessage(
      "Продлить / улучшить",
    ),
    "businessProfileEditShow": MessageLookupByLibrary.simpleMessage("Показать"),
    "businessProfileEditSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "Информация о тарифе",
    ),
    "businessProfileEditTitle": MessageLookupByLibrary.simpleMessage(
      "Изменить подписку",
    ),
    "businessProfilesSortDescription": MessageLookupByLibrary.simpleMessage(
      "Перетащите подписку, чтобы изменить порядок. Подписки выше отображаются первыми на панели и в трее.",
    ),
    "businessProfilesSortTitle": MessageLookupByLibrary.simpleMessage(
      "Изменить порядок подписок",
    ),
    "businessProvidersTitle": MessageLookupByLibrary.simpleMessage(
      "Наборы прокси и правил",
    ),
    "businessProxyCardDensity": MessageLookupByLibrary.simpleMessage(
      "Плотность карточек прокси",
    ),
    "businessProxyCheckedGroup": m24,
    "businessProxyDnsRemote": MessageLookupByLibrary.simpleMessage(
      "Домены прокси-трафика разрешаются на стороне линии",
    ),
    "businessProxyIcons": MessageLookupByLibrary.simpleMessage("Значки прокси"),
    "businessProxyNextConnection": MessageLookupByLibrary.simpleMessage(
      "Изменения вступят в силу при следующем подключении",
    ),
    "businessProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Наборы прокси",
    ),
    "businessProxyReconnect": MessageLookupByLibrary.simpleMessage(
      "Переподключить сейчас",
    ),
    "businessProxySearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск приложений",
    ),
    "businessProxySelectedBypass": MessageLookupByLibrary.simpleMessage(
      "Обходить прокси для отмеченных приложений",
    ),
    "businessProxySelectedCount": m25,
    "businessProxySelectedOnly": MessageLookupByLibrary.simpleMessage(
      "Проксировать отмеченные приложения",
    ),
    "businessProxyTraffic": MessageLookupByLibrary.simpleMessage("Прокси"),
    "businessProxyUncheckedGroup": MessageLookupByLibrary.simpleMessage(
      "Не отмечено",
    ),
    "businessRecheck": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "businessRegionAT": MessageLookupByLibrary.simpleMessage("Австрия"),
    "businessRegionAU": MessageLookupByLibrary.simpleMessage("Австралия"),
    "businessRegionBE": MessageLookupByLibrary.simpleMessage("Бельгия"),
    "businessRegionBR": MessageLookupByLibrary.simpleMessage("Бразилия"),
    "businessRegionCA": MessageLookupByLibrary.simpleMessage("Канада"),
    "businessRegionCO": MessageLookupByLibrary.simpleMessage("Колумбия"),
    "businessRegionCZ": MessageLookupByLibrary.simpleMessage("Чехия"),
    "businessRegionDE": MessageLookupByLibrary.simpleMessage("Германия"),
    "businessRegionFR": MessageLookupByLibrary.simpleMessage("Франция"),
    "businessRegionGB": MessageLookupByLibrary.simpleMessage("Великобритания"),
    "businessRegionHK": MessageLookupByLibrary.simpleMessage("Гонконг"),
    "businessRegionIT": MessageLookupByLibrary.simpleMessage("Италия"),
    "businessRegionJP": MessageLookupByLibrary.simpleMessage("Япония"),
    "businessRegionKR": MessageLookupByLibrary.simpleMessage("Южная Корея"),
    "businessRegionLocalDns": MessageLookupByLibrary.simpleMessage(
      "Домены материкового Китая разрешаются локально",
    ),
    "businessRegionRO": MessageLookupByLibrary.simpleMessage("Румыния"),
    "businessRegionSE": MessageLookupByLibrary.simpleMessage("Швеция"),
    "businessRegionSG": MessageLookupByLibrary.simpleMessage("Сингапур"),
    "businessRegionTW": MessageLookupByLibrary.simpleMessage("Тайвань"),
    "businessRegionUS": MessageLookupByLibrary.simpleMessage("США"),
    "businessRemainingLabel": MessageLookupByLibrary.simpleMessage("Осталось"),
    "businessReplace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "businessResidential": MessageLookupByLibrary.simpleMessage("Резидентский"),
    "businessResidentialBroadband": MessageLookupByLibrary.simpleMessage(
      "Домашний широкополосный доступ",
    ),
    "businessResidentialCheckDesc": MessageLookupByLibrary.simpleMessage(
      "Warn when the residential exit is abnormal",
    ),
    "businessResidentialLockedHint": m26,
    "businessResidentialModeTitle": MessageLookupByLibrary.simpleMessage(
      "Режим резидентного выхода",
    ),
    "businessResidentialShort": MessageLookupByLibrary.simpleMessage(
      "Резидентский",
    ),
    "businessRestoreAction": MessageLookupByLibrary.simpleMessage(
      "Восстановить…",
    ),
    "businessRestoreFromFileWebDav": MessageLookupByLibrary.simpleMessage(
      "Восстановить из файла или WebDAV",
    ),
    "businessRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "Меняется только линия по умолчанию, остальные правила прежние.",
    ),
    "businessRuleModeRequired": MessageLookupByLibrary.simpleMessage(
      "Умная маршрутизация выключена. Эта линия по умолчанию сейчас не применяется.",
    ),
    "businessRuleProviders": MessageLookupByLibrary.simpleMessage(
      "Наборы правил",
    ),
    "businessScanPrompt": MessageLookupByLibrary.simpleMessage(
      "Поместите QR-код привязки в рамку",
    ),
    "businessSearchEscClose": MessageLookupByLibrary.simpleMessage(
      "Esc — закрыть",
    ),
    "businessSearchFilterHint": MessageLookupByLibrary.simpleMessage(
      "Only lines matching a name or region are shown",
    ),
    "businessSearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск линии или региона",
    ),
    "businessSearchNoMatchHint": MessageLookupByLibrary.simpleMessage(
      "Try another keyword, such as a region or a line name",
    ),
    "businessSearchResultCount": m27,
    "businessSelected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "businessSelectionStale": MessageLookupByLibrary.simpleMessage(
      "Подписка или режим изменились. Откройте выбор линии заново.",
    ),
    "businessSettingsAboutAndUpdate": MessageLookupByLibrary.simpleMessage(
      "О приложении и обновлениях",
    ),
    "businessSettingsAdvanced": MessageLookupByLibrary.simpleMessage(
      "Дополнительно",
    ),
    "businessSettingsAdvancedSummary": MessageLookupByLibrary.simpleMessage(
      "Подключение, правила и переопределения, сетевая активность",
    ),
    "businessSettingsAppearance": MessageLookupByLibrary.simpleMessage(
      "Внешний вид",
    ),
    "businessSettingsBehavior": MessageLookupByLibrary.simpleMessage(
      "Поведение",
    ),
    "businessSettingsChannelBeta": MessageLookupByLibrary.simpleMessage(
      "Beta channel",
    ),
    "businessSettingsChannelStable": MessageLookupByLibrary.simpleMessage(
      "Stable channel",
    ),
    "businessSettingsCommon": MessageLookupByLibrary.simpleMessage("Основное"),
    "businessSettingsGeneralSummary": MessageLookupByLibrary.simpleMessage(
      "Язык, напоминания, конфиденциальность",
    ),
    "businessSettingsGeoData": MessageLookupByLibrary.simpleMessage(
      "Данные Geo",
    ),
    "businessSettingsGeoDataDesc": MessageLookupByLibrary.simpleMessage(
      "Автообновление",
    ),
    "businessSettingsHotkeys": MessageLookupByLibrary.simpleMessage(
      "Горячие клавиши",
    ),
    "businessSettingsIcons": MessageLookupByLibrary.simpleMessage("Значки"),
    "businessSettingsInboundPorts": MessageLookupByLibrary.simpleMessage(
      "Входящие подключения и порты",
    ),
    "businessSettingsInboundPortsDesc": MessageLookupByLibrary.simpleMessage(
      "Порты, прокси для LAN, внешний контроллер, аутентификация",
    ),
    "businessSettingsKernelOptions": MessageLookupByLibrary.simpleMessage(
      "Параметры ядра",
    ),
    "businessSettingsKernelOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "URL проверки, единая задержка, параллелизм TCP, Hosts",
    ),
    "businessSettingsNetworkAdvanced": MessageLookupByLibrary.simpleMessage(
      "Сеть (дополнительно)",
    ),
    "businessSettingsNetworkSummary": MessageLookupByLibrary.simpleMessage(
      "IPv6, LAN direct, residential check",
    ),
    "businessSettingsOther": MessageLookupByLibrary.simpleMessage("Другое"),
    "businessSettingsPrivacy": MessageLookupByLibrary.simpleMessage(
      "Конфиденциальность",
    ),
    "businessSettingsReminders": MessageLookupByLibrary.simpleMessage(
      "Напоминания",
    ),
    "businessSettingsRules": MessageLookupByLibrary.simpleMessage(
      "Правила и переопределения",
    ),
    "businessSettingsRulesAndKernel": MessageLookupByLibrary.simpleMessage(
      "Правила и ядро",
    ),
    "businessSettingsRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Доп. правила, скрипты, наборы правил, фильтры, прокси",
    ),
    "businessSettingsStartup": MessageLookupByLibrary.simpleMessage("Запуск"),
    "businessSettingsStartupWindow": MessageLookupByLibrary.simpleMessage(
      "Запуск и окно",
    ),
    "businessSettingsTroubleshoot": MessageLookupByLibrary.simpleMessage(
      "Диагностика",
    ),
    "businessSettingsTroubleshootAndSystem":
        MessageLookupByLibrary.simpleMessage("Диагностика и система"),
    "businessSettingsTun": MessageLookupByLibrary.simpleMessage(
      "Параметры виртуального адаптера",
    ),
    "businessSettingsTunDescDesktop": MessageLookupByLibrary.simpleMessage(
      "Сетевой стек, исходящий адаптер, MTU, маршруты",
    ),
    "businessSettingsTunDescMobile": MessageLookupByLibrary.simpleMessage(
      "Сетевой стек, MTU, маршруты",
    ),
    "businessSettingsUpdateSummary": MessageLookupByLibrary.simpleMessage(
      "Beta, auto-update, version",
    ),
    "businessSilentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start without showing the main window",
    ),
    "businessSmartRouting": MessageLookupByLibrary.simpleMessage(
      "Умная маршрутизация",
    ),
    "businessSortByDelay": MessageLookupByLibrary.simpleMessage(
      "Сортировать по задержке",
    ),
    "businessSortDefault": MessageLookupByLibrary.simpleMessage(
      "Сортировка: по умолчанию",
    ),
    "businessSortDelay": MessageLookupByLibrary.simpleMessage(
      "Сортировка: задержка",
    ),
    "businessStartingService": MessageLookupByLibrary.simpleMessage(
      "Запуск службы…",
    ),
    "businessStatusActive": MessageLookupByLibrary.simpleMessage("Активна"),
    "businessStatusExpiringSoon": MessageLookupByLibrary.simpleMessage(
      "Скоро истекает",
    ),
    "businessSubscriptionAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Автообновление подписки",
    ),
    "businessSubscriptionAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Обновлять после изменения линий",
    ),
    "businessSubscriptionDetails": MessageLookupByLibrary.simpleMessage(
      "Сведения о подписке",
    ),
    "businessSubscriptionUpdatedAt": m28,
    "businessSubscriptions": MessageLookupByLibrary.simpleMessage("Подписки"),
    "businessSubstitutedCategories": m29,
    "businessSwitchConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Подключения через прокси ненадолго переподключатся.",
    ),
    "businessSwitchConfirmTitle": m30,
    "businessSwitchMode": MessageLookupByLibrary.simpleMessage("Сменить режим"),
    "businessSystemProxyDescription": MessageLookupByLibrary.simpleMessage(
      "Направлять HTTP через системный прокси.",
    ),
    "businessSystemProxyHttp": MessageLookupByLibrary.simpleMessage(
      "Предоставлять приложениям HTTP-прокси",
    ),
    "businessSystemProxyTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "Only apps that honor the system proxy (browsers, etc.)",
    ),
    "businessTapToConnect": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы подключиться",
    ),
    "businessTestAll": MessageLookupByLibrary.simpleMessage("Проверить все"),
    "businessToolsAppearance": MessageLookupByLibrary.simpleMessage(
      "Режим оформления",
    ),
    "businessToolsAppearanceLanguage": MessageLookupByLibrary.simpleMessage(
      "Внешний вид и язык",
    ),
    "businessToolsConnectionRequests": MessageLookupByLibrary.simpleMessage(
      "Подключения и запросы",
    ),
    "businessToolsGeneral": MessageLookupByLibrary.simpleMessage("Общие"),
    "businessToolsLocalDirect": MessageLookupByLibrary.simpleMessage(
      "Подключать устройства локальной сети напрямую",
    ),
    "businessToolsPerAppProxy": MessageLookupByLibrary.simpleMessage(
      "Прокси для приложений",
    ),
    "businessToolsRuntimeLogs": MessageLookupByLibrary.simpleMessage(
      "Журнал работы",
    ),
    "businessToolsSimplifiedChinese": MessageLookupByLibrary.simpleMessage(
      "Упрощённый китайский",
    ),
    "businessTrafficNotOnTianji": MessageLookupByLibrary.simpleMessage(
      "Трафик не проходит через линию Tianji",
    ),
    "businessTrafficPerMonth": m31,
    "businessTrafficScope": MessageLookupByLibrary.simpleMessage(
      "Только это устройство · Не входит в лимит подписки",
    ),
    "businessTrafficTotal": m32,
    "businessTunCaption": MessageLookupByLibrary.simpleMessage(
      "Маршрутизировать трафик всех приложений",
    ),
    "businessTunDevice": MessageLookupByLibrary.simpleMessage("Имя адаптера"),
    "businessTunExcludedRoutes": MessageLookupByLibrary.simpleMessage(
      "Исключённые маршруты",
    ),
    "businessTunMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "businessTunRouteCount": MessageLookupByLibrary.simpleMessage("маршрутов"),
    "businessTunStackGvisorDescription": MessageLookupByLibrary.simpleMessage(
      "TCP и UDP используют пользовательский сетевой стек gVisor",
    ),
    "businessTunStackMipsDescription": MessageLookupByLibrary.simpleMessage(
      "TCP и UDP используют сетевой стек mipstack в пространстве пользователя",
    ),
    "businessTunStackMixed": MessageLookupByLibrary.simpleMessage("Смешанный"),
    "businessTunStackMixedDescription": MessageLookupByLibrary.simpleMessage(
      "TCP использует системный стек, UDP — gVisor; высокая совместимость",
    ),
    "businessTunStackSystemDescription": MessageLookupByLibrary.simpleMessage(
      "TCP и UDP используют сетевой стек ОС",
    ),
    "businessTunTakeoverDescription": MessageLookupByLibrary.simpleMessage(
      "Виртуальный адаптер обрабатывает трафик всех приложений, включая терминалы, игры и приложения без системного прокси. Системная служба должна работать от имени администратора.",
    ),
    "businessTunTakeoverMode": MessageLookupByLibrary.simpleMessage(
      "Перехват трафика",
    ),
    "businessTunTakeoverRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended · All apps go through Tianji Cloud, including games and the command line",
    ),
    "businessTunUnauthorizedTitle": MessageLookupByLibrary.simpleMessage(
      "Виртуальный адаптер не авторизован",
    ),
    "businessTypographyLayout": MessageLookupByLibrary.simpleMessage(
      "Текст и макет",
    ),
    "businessUnboundDescription": MessageLookupByLibrary.simpleMessage(
      "После привязки здесь появятся тариф, оставшиеся дни и трафик.",
    ),
    "businessUpdateAvailable": m33,
    "businessUpdateDaily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "businessUpdateHour1": MessageLookupByLibrary.simpleMessage("Каждый час"),
    "businessUpdateHour12": MessageLookupByLibrary.simpleMessage(
      "Каждые 12 часов",
    ),
    "businessUpdateHour6": MessageLookupByLibrary.simpleMessage(
      "Каждые 6 часов",
    ),
    "businessUsagePercent": m34,
    "businessVersion": MessageLookupByLibrary.simpleMessage("Версия"),
    "businessViewDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Открыть диагностику",
    ),
    "businessVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "businessVpnPermission": MessageLookupByLibrary.simpleMessage(
      "При первом подключении разрешите VPN",
    ),
    "businessWebDavBackup": MessageLookupByLibrary.simpleMessage(
      "Резервная копия WebDAV",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Исключённые домены"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Исключённые домены действуют только при включённом системном прокси.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Обходить частные адреса",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Кэш"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Алгоритм кэша"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Кэш повреждён. Очистить его?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Размер кэша"),
    "cacheReleased": MessageLookupByLibrary.simpleMessage("Кэш освобождён"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешите доступ к камере в системных настройках, чтобы сканировать QR-коды, или выберите изображение QR-кода из галереи.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Требуется доступ к камере",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Камера недоступна",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Снять выделение"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("Не удалось сохранить"),
    "certificate": MessageLookupByLibrary.simpleMessage("Сертификат"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Не удалось переключить прокси; восстановлен предыдущий выбор",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Важные изменения",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("Новые функции"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("Исправления"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage(
      "Производительность",
    ),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Откаты"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage(
      "Проверять TLS-сертификаты",
    ),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Без проверки TLS-сертификатов подписки и резервные копии уязвимы для атаки «человек посередине».",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Проверить обновления"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "У вас уже последняя версия",
    ),
    "checkUpdateTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Слишком частые проверки обновлений. Повторите попытку позже",
    ),
    "checkingExit": MessageLookupByLibrary.simpleMessage("Проверяем выход…"),
    "chooseFile": MessageLookupByLibrary.simpleMessage("Выбрать файл"),
    "cipher": MessageLookupByLibrary.simpleMessage("Шифр"),
    "clearData": MessageLookupByLibrary.simpleMessage("Очистить данные"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "Все профили, настройки и локальные данные будут удалены, после чего приложение закроется. Откройте его снова, чтобы начать заново.",
    ),
    "clearDataFailed": m35,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Очистить кэш DNS"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось очистить кэш DNS",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Очистить поиск"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Отпечаток клиента",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Экспорт в буфер обмена",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Импорт из буфера обмена",
    ),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "В буфере обмена нет допустимых имён пакетов",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось скопировать в буфер обмена. Возможно, выделение слишком велико",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "closeAllConnections": MessageLookupByLibrary.simpleMessage(
      "Закрыть все подключения",
    ),
    "closeConnection": MessageLookupByLibrary.simpleMessage(
      "Закрыть соединение",
    ),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Закрыть соединения",
    ),
    "cloudBackupAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Настройки автоматически сохраняются на сервер Tianji. Ссылки подписки и ключи не отправляются.",
    ),
    "cloudBackupConflictDesc": MessageLookupByLibrary.simpleMessage(
      "Другое устройство загрузило более новую копию. Перезаписать облако или сначала восстановить?",
    ),
    "cloudBackupConflictTitle": MessageLookupByLibrary.simpleMessage(
      "В облаке есть более новая копия",
    ),
    "cloudBackupNotFound": MessageLookupByLibrary.simpleMessage(
      "Резервная копия в облаке не найдена",
    ),
    "cloudBackupNow": MessageLookupByLibrary.simpleMessage(
      "Создать копию сейчас",
    ),
    "cloudBackupOverwrite": MessageLookupByLibrary.simpleMessage(
      "Перезаписать облако",
    ),
    "cloudBackupRestoreFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала восстановить",
    ),
    "cloudBackupRestorePreview": m36,
    "cloudBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Облачное резервное копирование Tianji",
    ),
    "cloudBackupTooLarge": MessageLookupByLibrary.simpleMessage(
      "Размер резервной копии превышает 256 КиБ",
    ),
    "cloudRestoreNow": MessageLookupByLibrary.simpleMessage(
      "Восстановить из облака",
    ),
    "color": MessageLookupByLibrary.simpleMessage("Цвет"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Стиль палитры"),
    "columns": MessageLookupByLibrary.simpleMessage("Столбцы"),
    "compact": MessageLookupByLibrary.simpleMessage("Компактный"),
    "compactSidebar": MessageLookupByLibrary.simpleMessage(
      "Компактная боковая панель",
    ),
    "compatible": MessageLookupByLibrary.simpleMessage("Режим совместимости"),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите удалить все данные?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите удалить эту группу прокси?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите закрыть текущее окно?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите принудительно завершить ядро со сбоем?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Управление перегрузкой",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Управление перегрузкой TCP",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Управление перегрузкой TCP действует только со стеком mips.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "connecting": MessageLookupByLibrary.simpleMessage("Подключение…"),
    "connection": MessageLookupByLibrary.simpleMessage("Соединение"),
    "connectionAddDomainRule": MessageLookupByLibrary.simpleMessage(
      "Добавить правило для домена",
    ),
    "connectionBlockedLabel": MessageLookupByLibrary.simpleMessage(
      "Заблокировано",
    ),
    "connectionCloseThis": MessageLookupByLibrary.simpleMessage(
      "Закрыть это соединение",
    ),
    "connectionGroup": MessageLookupByLibrary.simpleMessage("Группа"),
    "connectionLocalDevice": MessageLookupByLibrary.simpleMessage(
      "Это устройство",
    ),
    "connectionMatchedRule": MessageLookupByLibrary.simpleMessage(
      "Совпавшее правило",
    ),
    "connectionProcessPath": MessageLookupByLibrary.simpleMessage(
      "Путь процесса",
    ),
    "connectionSearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск домена, приложения или правила",
    ),
    "connectionSniffedDomain": MessageLookupByLibrary.simpleMessage(
      "Обнаруженный домен",
    ),
    "connectionSourceAddress": MessageLookupByLibrary.simpleMessage(
      "Исходный адрес",
    ),
    "connectionStartTime": MessageLookupByLibrary.simpleMessage("Время начала"),
    "connectionStats": MessageLookupByLibrary.simpleMessage(
      "Статистика подключений",
    ),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Подключения, запросы и DNS-запросы",
    ),
    "connectionSummary": m37,
    "connectionSustained": MessageLookupByLibrary.simpleMessage("Длительность"),
    "connectionTargetIp": MessageLookupByLibrary.simpleMessage("IP назначения"),
    "connectionTrafficPath": MessageLookupByLibrary.simpleMessage(
      "Маршрут трафика",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionsAndRequests": MessageLookupByLibrary.simpleMessage(
      "Подключения и запросы",
    ),
    "connectionsLiveShort": MessageLookupByLibrary.simpleMessage("Активные"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Подключение: "),
    "content": MessageLookupByLibrary.simpleMessage("Содержимое"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Содержимое не может быть пустым",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Управление глобальными добавленными правилами",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage(
      "Копировать как Base64",
    ),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("Копировать как cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage(
      "Копировать адрес назначения",
    ),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Копировать переменные окружения",
    ),
    "copyHost": MessageLookupByLibrary.simpleMessage("Копировать хост"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("Копировать запрос"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("Копировать ответ"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage(
      "Копировать тело ответа",
    ),
    "copySubscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Копировать ссылку подписки",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreBlockedByPolicyTip": m38,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Smart App Control в Windows заблокировал неподписанный TianjiCloudCore.exe. Откройте Безопасность Windows → Управление приложениями и браузером → Параметры Smart App Control, выберите «Выкл.» и снова запустите 天机云. Повторно включить Smart App Control без переустановки Windows нельзя.",
    ),
    "coreRecoveryFailed": m39,
    "coreRecoveryInterrupted": MessageLookupByLibrary.simpleMessage(
      "Соединение прервано. Выполняется автоматическое восстановление…",
    ),
    "coreRecoverySucceeded": MessageLookupByLibrary.simpleMessage(
      "Соединение восстановлено",
    ),
    "coreStartupFailure": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить ядро",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Статус ядра"),
    "coreStopped": MessageLookupByLibrary.simpleMessage("Ядро остановлено"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage(
      "Приложение потеряло связь с ядром",
    ),
    "coreStoppedWithReason": m40,
    "country": MessageLookupByLibrary.simpleMessage("Регион"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Обнаружен сбой"),
    "crashDetectedTip": m41,
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест сбоя"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "createProfileFromUrlTip": m42,
    "creationTime": MessageLookupByLibrary.simpleMessage("Время создания"),
    "currentExpiry": MessageLookupByLibrary.simpleMessage("Истекает"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Содержит кнопку запуска, удалить нельзя",
    ),
    "currentProfileLabel": MessageLookupByLibrary.simpleMessage("Текущий"),
    "currentThemeSet": MessageLookupByLibrary.simpleMessage("Текущий набор"),
    "currentUsage": MessageLookupByLibrary.simpleMessage(
      "Использовано за период",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Вручную"),
    "customAddProxy": MessageLookupByLibrary.simpleMessage("Добавить прокси"),
    "customColor": MessageLookupByLibrary.simpleMessage("Свой цвет"),
    "customEditorPanelEmpty": MessageLookupByLibrary.simpleMessage(
      "Выберите элемент, чтобы изменить его настройки здесь.",
    ),
    "customGroupMemberSummary": m43,
    "customGroupRuleUsage": m44,
    "customGroupsLabel": MessageLookupByLibrary.simpleMessage("Группы"),
    "customImportDroppedSubRules": m45,
    "customImportFromLink": MessageLookupByLibrary.simpleMessage(
      "Импортировать по ссылке",
    ),
    "customIssueCoreRejected": m46,
    "customIssueDialerLoop": m47,
    "customIssueDuplicateName": m48,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "Имя не задано",
    ),
    "customIssueGroupLoop": m49,
    "customIssueInvalidEmptyFallback": m50,
    "customIssueInvalidFilter": m51,
    "customIssueMissingDialer": m52,
    "customIssueMissingProviders": m53,
    "customIssueMissingProxies": m54,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "Не выбраны ни прокси, ни провайдеры прокси, поэтому ядро отклонит эту группу",
    ),
    "customIssueReservedName": m55,
    "customIssuesSummary": m56,
    "customPreviewMerged": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр итоговой конфигурации",
    ),
    "customProfile": MessageLookupByLibrary.simpleMessage("Пользовательский"),
    "customProvidersAndDialers": MessageLookupByLibrary.simpleMessage(
      "Провайдеры и цепочки",
    ),
    "customProxyCardTitle": MessageLookupByLibrary.simpleMessage(
      "Пользовательские прокси",
    ),
    "customProxyGroupUsage": m57,
    "customProxySubscriptionNote": MessageLookupByLibrary.simpleMessage(
      "Прокси подписки будут показаны вместе с этими прокси.",
    ),
    "customProxyUnreferenced": MessageLookupByLibrary.simpleMessage(
      "Не используется",
    ),
    "customResources": MessageLookupByLibrary.simpleMessage("Пользовательские"),
    "customRoutingAdd": MessageLookupByLibrary.simpleMessage(
      "Добавить правило",
    ),
    "customRoutingAddTitle": MessageLookupByLibrary.simpleMessage(
      "Добавить правило",
    ),
    "customRoutingAppTab": MessageLookupByLibrary.simpleMessage("Приложение"),
    "customRoutingAppsLocal": MessageLookupByLibrary.simpleMessage(
      "Приложения · Только это устройство",
    ),
    "customRoutingByRegion": MessageLookupByLibrary.simpleMessage(
      "По региону (самый быстрый)",
    ),
    "customRoutingChooseExit": m58,
    "customRoutingDescription": MessageLookupByLibrary.simpleMessage(
      "Выберите приложение или сайт и маршрут. Остальной трафик следует выбору на странице линий. Правила привязаны к аккаунту и сохраняются при смене устройства.",
    ),
    "customRoutingDirect": MessageLookupByLibrary.simpleMessage(
      "Без прокси (напрямую)",
    ),
    "customRoutingDomainHelper": MessageLookupByLibrary.simpleMessage(
      "Subdomains apply too (e.g. chat.openai.com).",
    ),
    "customRoutingEffect": m59,
    "customRoutingEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Например, ChatGPT через США, Telegram через Японию; остальной трафик не меняется.",
    ),
    "customRoutingEntryCount": m60,
    "customRoutingEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "Выберите маршрут для приложения или сайта",
    ),
    "customRoutingFastestDelay": m61,
    "customRoutingFastestPrefix": MessageLookupByLibrary.simpleMessage(
      "Сейчас быстрейший: ",
    ),
    "customRoutingFollowGlobal": MessageLookupByLibrary.simpleMessage(
      "Следовать общему выбору",
    ),
    "customRoutingInstalledCount": m62,
    "customRoutingLineCount": m63,
    "customRoutingMore": MessageLookupByLibrary.simpleMessage(
      "Ещё: линии / группы / автоматический выбор нескольких",
    ),
    "customRoutingNextChooseExit": MessageLookupByLibrary.simpleMessage(
      "Далее: выбрать линию",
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
      "Сохранить правило",
    ),
    "customRoutingSearchAppsHint": MessageLookupByLibrary.simpleMessage(
      "Search apps",
    ),
    "customRoutingServiceTab": MessageLookupByLibrary.simpleMessage(
      "Популярные сервисы",
    ),
    "customRoutingServicesHint": MessageLookupByLibrary.simpleMessage(
      "Популярный сервис добавит и приложение, и сайт.",
    ),
    "customRoutingSitesAccount": MessageLookupByLibrary.simpleMessage(
      "Сайты · Синхронизация с аккаунтом",
    ),
    "customRoutingSitesDescription": MessageLookupByLibrary.simpleMessage(
      "Правила сайтов будут синхронизироваться с аккаунтом и сохранятся при смене устройства.",
    ),
    "customRoutingSitesNotice": MessageLookupByLibrary.simpleMessage(
      "Website rules follow your account, so they also apply on other devices signed in to the same account.",
    ),
    "customRoutingTitle": MessageLookupByLibrary.simpleMessage(
      "Пользовательские правила",
    ),
    "customRoutingTunEnable": MessageLookupByLibrary.simpleMessage("Включить"),
    "customRoutingTunNotice": MessageLookupByLibrary.simpleMessage(
      "Для правил приложений нужно включить виртуальный сетевой интерфейс",
    ),
    "customRoutingWebsiteTab": MessageLookupByLibrary.simpleMessage("Сайт"),
    "customRuleCardTitle": MessageLookupByLibrary.simpleMessage("Мои правила"),
    "customRulePresets": MessageLookupByLibrary.simpleMessage(
      "Добавить из набора",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "dark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Панель"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Можно добавить",
    ),
    "dashboardCardsTitle": MessageLookupByLibrary.simpleMessage(
      "Карточки главного экрана",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить изменение; оно отменено",
    ),
    "daysAgo": m68,
    "daysAgoShort": m69,
    "daysUnit": MessageLookupByLibrary.simpleMessage("дн."),
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "Расшифровывать без локального доверия",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешает имена других DNS-серверов. Только IP-адреса.",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Выбор по умолчанию",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "defaultTianjiUserAgent": MessageLookupByLibrary.simpleMessage(
      "По умолчанию (Tianji Cloud)",
    ),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "Конфигурация должна быть YAML-словарём с полями name и type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Сбой"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Тест задержки"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Тайм-аут теста задержки",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteLook": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteMultipTip": m70,
    "deleteTip": m71,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Многоплатформенный прокси-клиент на основе ClashMeta: простой и удобный, с открытым исходным кодом и без рекламы.",
    ),
    "desktopAsnDescription": MessageLookupByLibrary.simpleMessage(
      "База данных автономных систем",
    ),
    "desktopFakeIpExplanation": MessageLookupByLibrary.simpleMessage(
      "198.18.0.0/16 — диапазон адресов fake-IP; реальные DNS-запросы выполняются на выходном узле, минуя местного провайдера.",
    ),
    "desktopGeoIpDescription": MessageLookupByLibrary.simpleMessage(
      "База данных местоположений IP",
    ),
    "desktopGeoSiteDescription": MessageLookupByLibrary.simpleMessage(
      "База категорий доменов",
    ),
    "desktopResourceLatest": MessageLookupByLibrary.simpleMessage("Актуально"),
    "desktopResourceUpdateNote": m72,
    "desktopRuleSetDescription": MessageLookupByLibrary.simpleMessage(
      "Правила из подписки",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Назначение"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "GeoIP назначения",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "ASN IP назначения",
    ),
    "detailRiskFootnote": MessageLookupByLibrary.simpleMessage(
      "Неверное изменение может нарушить подключение. Меняйте только по рекомендации поддержки.",
    ),
    "details": m73,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Использует сторонний API; только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика включён.",
    ),
    "diagnosticsCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Проверьте подключение и выбранную линию, затем повторите попытку.",
    ),
    "diagnosticsCheckLine": MessageLookupByLibrary.simpleMessage(
      "Проверьте выбранную линию и повторите попытку.",
    ),
    "diagnosticsChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "diagnosticsDnsFootnote": MessageLookupByLibrary.simpleMessage(
      "Proxy domains are resolved by the line · Mainland domains by the local DNS",
    ),
    "diagnosticsEnableTun": MessageLookupByLibrary.simpleMessage(
      "Включить виртуальный сетевой адаптер",
    ),
    "diagnosticsFailed": MessageLookupByLibrary.simpleMessage("Не пройдено"),
    "diagnosticsImportSubscription": MessageLookupByLibrary.simpleMessage(
      "Сначала привяжите устройство.",
    ),
    "diagnosticsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "diagnosticsIpv6Blocked": MessageLookupByLibrary.simpleMessage(
      "Трафик IPv6 перехватывается Tianji Cloud, но ядро отключило IPv6, поэтому ничего не отправляется.",
    ),
    "diagnosticsIpv6Checking": MessageLookupByLibrary.simpleMessage(
      "Проверка трафика IPv6.",
    ),
    "diagnosticsIpv6Direct": MessageLookupByLibrary.simpleMessage(
      "IPv6 не перехватывается Tianji Cloud и может подключаться напрямую.",
    ),
    "diagnosticsIpv6NoNetwork": MessageLookupByLibrary.simpleMessage(
      "На устройстве нет сети IPv6.",
    ),
    "diagnosticsIpv6ProxyOnly": MessageLookupByLibrary.simpleMessage(
      "Системный прокси охватывает не все приложения, IPv6 может идти напрямую. Включите виртуальный сетевой адаптер.",
    ),
    "diagnosticsIpv6Routed": MessageLookupByLibrary.simpleMessage(
      "Трафик IPv6 перехватывается Tianji Cloud и идёт через маршрут.",
    ),
    "diagnosticsIpv6Unavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось получить сведения о сети IPv6.",
    ),
    "diagnosticsIpv6VpnNotRouted": MessageLookupByLibrary.simpleMessage(
      "VPN не перехватывает IPv6. Включите IPv6 в настройках сети и переподключитесь.",
    ),
    "diagnosticsIpv6VpnOff": MessageLookupByLibrary.simpleMessage(
      "VPN Tianji Cloud выключен, поэтому IPv6 может подключаться напрямую. Сначала подключите VPN.",
    ),
    "diagnosticsLineCheck": MessageLookupByLibrary.simpleMessage(
      "Линия соответствует выбору",
    ),
    "diagnosticsPassed": MessageLookupByLibrary.simpleMessage("Пройдено"),
    "diagnosticsRestartService": MessageLookupByLibrary.simpleMessage(
      "Перезапустите службу и повторите попытку.",
    ),
    "diagnosticsRunAgain": MessageLookupByLibrary.simpleMessage("Повторить"),
    "diagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "Checking each item. This takes about 10 seconds.",
    ),
    "diagnosticsRunningAction": MessageLookupByLibrary.simpleMessage(
      "Diagnosing…",
    ),
    "diagnosticsSelection": MessageLookupByLibrary.simpleMessage(
      "Проверка выхода маршрута по умолчанию",
    ),
    "diagnosticsServiceCheck": MessageLookupByLibrary.simpleMessage(
      "Служба запущена",
    ),
    "diagnosticsStart": MessageLookupByLibrary.simpleMessage("Начать"),
    "diagnosticsSubscriptionCheck": MessageLookupByLibrary.simpleMessage(
      "Подписка доступна",
    ),
    "diagnosticsSummary": m74,
    "diagnosticsTitle": MessageLookupByLibrary.simpleMessage(
      "Быстрая диагностика",
    ),
    "diagnosticsUnavailableNotice": MessageLookupByLibrary.simpleMessage(
      "Проверки выхода DNS, WebRTC браузера и NTP недоступны.",
    ),
    "diagnosticsUnverified": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить",
    ),
    "diagnosticsWebsiteCheck": MessageLookupByLibrary.simpleMessage(
      "Открываются ли сайты",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage(
      "Прокси для подключения",
    ),
    "dialerProxyLoopStopped": m75,
    "dialog": MessageLookupByLibrary.simpleMessage("Диалог"),
    "direct": MessageLookupByLibrary.simpleMessage("Прямой"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешает домены прямых соединений.",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Отключить пересылку ICMP",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "При отключённой пересылке ICMP виртуальный адаптер сам отвечает на ping, поэтому ping больше не показывает реальную задержку.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Отключить TCP keep-alive",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Отключить UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Выключено"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Отменить изменения?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности",
    ),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "Это заявление описывает характер, риски и ответственность при использовании Программы. Оно не является дополнительным условием к GPL-3.0 и не ограничивает никаких прав, которые даёт вам эта лицензия, включая право запускать, копировать, изменять и распространять Программу. При расхождении действует GPL-3.0.",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "Связь с открытой лицензией",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "Я прочитал(а) и понимаю это заявление",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "Чтобы подтвердить, что вы ознакомились с ним, прочитайте следующее заявление и отметьте пункт ниже:",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage(
      "Подтвердите заявление",
    ),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "Это заявление может меняться в следующих версиях; к каждой версии относится заявление, поставляемое с ней.",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Изменения заявления",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Перед использованием 天机云 («Программа») внимательно прочитайте это заявление и убедитесь, что понимаете его. Нажимая «Согласен», вы подтверждаете, что прочитали и поняли изложенное ниже. Если не хотите продолжать, нажмите «Выход».",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "В максимальной степени, допустимой применимым законодательством, ни разработчики, ни участники проекта не несут ответственности за любой прямой, косвенный, случайный, особый, штрафной или последующий ущерб, возникший в результате использования или невозможности использования Программы, включая, помимо прочего, потерю данных, повреждение устройства, сбои сети, прерывание деятельности, упущенную выгоду или связанные с этим правовые споры, даже если они были предупреждены о возможности такого ущерба.",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Ограничение ответственности",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "Программа распространяется с открытым исходным кодом по лицензии GPL-3.0. По этой лицензии вы можете запускать, изучать, изменять и распространять её; распространяя Программу или её изменённую версию, вы должны также предоставить исходный код по GPL-3.0 и сохранить исходные уведомления об авторских правах.\n\nСторонние компоненты Программы, включая ядро Clash.Meta, распространяются по своим лицензиям. Исходные авторы не отвечают за проблемы версий, изменённых или распространяемых другими.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "Лицензия с открытым исходным кодом",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "Сама Программа не предоставляет прокси-серверы, узлы, подписки или услуги доступа к сети и не состоит в партнёрских, агентских или гарантийных отношениях с поставщиками таких услуг.",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "Программа не собирает и не отправляет адреса ваших подписок, сведения об узлах, содержимое конфигураций, посещённые сайты, записи о подключениях, содержимое трафика и журналы. Эти данные хранятся только на вашем устройстве, и у разработчиков нет к ним доступа.\n\nПрограмма обращается к сети только при использовании соответствующих функций, например загружает указанный вами адрес подписки при обновлении профиля или обращается к GitHub при проверке обновлений.\n\nПрограмма не содержит никаких сервисов статистики или отчётов о сбоях ни на одной платформе.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Сбор данных и конфиденциальность",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "Вы самостоятельно убеждаетесь, что использование Программы законно в вашей стране или регионе, и единолично несёте юридическую ответственность за все действия с ней и их последствия.\n\nПодписки, узлы и конфигурации, которые вы импортируете, выбираете вы сами. Законность их источника, безопасность содержимого и надёжность сервиса — вопрос между вами и их поставщиками.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Ваша ответственность",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage(
      "Введите заявление выше",
    ),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "Не совпадает с текстом заявления",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "Чтобы подтвердить, что вы ознакомились с ним, полностью введите следующее заявление в поле ниже:",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage(
      "Повторите заявление",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "Программа — это клиент сетевого прокси с открытым исходным кодом на основе ядра Clash.Meta (mihomo). Она предоставляет только локальные инструменты: управление конфигурациями, маршрутизацию по правилам и пересылку трафика.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Характер программы",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "Ссылки на подписки, файлы конфигурации, наборы правил, скрипты, внешние ресурсы и внешние ссылки предоставляются третьими лицами. Разработчики не могут проверять и не проверяют их законность, точность, безопасность и доступность и не дают на них никаких гарантий.\n\nУтечка данных, финансовые потери, блокировка аккаунта или иной ущерб, вызванные сторонним контентом, урегулируются между вами и третьим лицом; разработчики не несут за это никакой ответственности.",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "Сторонний контент",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "Любая коммерческая деятельность с использованием Программы, включая платное распространение, продажу в комплекте или использование в составе коммерческого сервиса, не связана с разработчиками Программы, которые её не одобряют, не поддерживают и не гарантируют.\n\nВы сами отвечаете за соблюдение законов страны или региона, где находитесь, и несёте последствия любого незаконного использования Программы.",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Об использовании",
    ),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "Программа предоставляется «как есть» и «по мере доступности», без каких-либо явных или подразумеваемых гарантий, включая, помимо прочего, гарантии товарной пригодности, пригодности для определённой цели, ненарушения прав, бесперебойной работы, отсутствия ошибок и уязвимостей.\n\nРазработчики не гарантируют, что Программа будет соответствовать вашим потребностям или работать без сбоев и ошибок.",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage(
      "Отсутствие гарантий",
    ),
    "disconnectAll": MessageLookupByLibrary.simpleMessage("Disconnect all"),
    "disconnected": MessageLookupByLibrary.simpleMessage("Отключено"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Доступна новая версия",
    ),
    "dnsAnswerResults": MessageLookupByLibrary.simpleMessage("Результаты"),
    "dnsBlocked": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("Кэш DNS очищен"),
    "dnsExit": MessageLookupByLibrary.simpleMessage("Выход DNS"),
    "dnsExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Результат недоступен",
    ),
    "dnsHandling": MessageLookupByLibrary.simpleMessage("Обработка"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Без этого параметра виртуальный адаптер перехватывает все DNS-запросы на порт 53 (any:53).",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("Перехват DNS"),
    "dnsIpv4": MessageLookupByLibrary.simpleMessage("IPv4"),
    "dnsIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Добавленные здесь параметры заменяют DNS всех профилей из URL и файлов; остальные остаются такими, как в профиле. DNS пользовательского профиля задаётся в его содержимом.",
    ),
    "dnsProxyRoute": MessageLookupByLibrary.simpleMessage("Через прокси"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS-запросы"),
    "dnsResolver": MessageLookupByLibrary.simpleMessage("DNS-сервер"),
    "dnsResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "DNS и ресурсы",
    ),
    "dnsResponseDomainMissing": MessageLookupByLibrary.simpleMessage(
      "Домен не найден",
    ),
    "dnsResponseRefused": MessageLookupByLibrary.simpleMessage(
      "Сервер отклонил запрос",
    ),
    "dnsResponseServerError": MessageLookupByLibrary.simpleMessage(
      "Ошибка сервера",
    ),
    "dnsResponseSuccess": MessageLookupByLibrary.simpleMessage("Имя разрешено"),
    "dnsRouteDirect": MessageLookupByLibrary.simpleMessage(
      "Прямое подключение внутри страны",
    ),
    "dnsRouteProxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "dnsRouteRejected": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "dnsRouteResult": MessageLookupByLibrary.simpleMessage(
      "Результат маршрута",
    ),
    "dnsUpstream": MessageLookupByLibrary.simpleMessage("Вышестоящий DNS"),
    "docked": MessageLookupByLibrary.simpleMessage("Закреплённая"),
    "domain": MessageLookupByLibrary.simpleMessage("Домен"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "download": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Скорость загрузки",
    ),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage(
      "Загрузка обновления",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("Изменить панель"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Редактировать глобальные правила",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Редактировать прокси"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Редактировать группу прокси",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Редактировать правило"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Изменить SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Редактор недоступен",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Время"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage(
      "Резерв для пустой группы",
    ),
    "emptyTip": m76,
    "en": MessageLookupByLibrary.simpleMessage("Английский"),
    "enabled": MessageLookupByLibrary.simpleMessage("Включено"),
    "enterBindCode": MessageLookupByLibrary.simpleMessage(
      "Ввести код привязки",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "error": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Подробности ошибки"),
    "es": MessageLookupByLibrary.simpleMessage("Испанский"),
    "eventAlerts": MessageLookupByLibrary.simpleMessage(
      "Уведомления о событиях",
    ),
    "exclude": MessageLookupByLibrary.simpleMessage("Скрыть из недавних задач"),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Исключённые порты назначения",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Фильтр исключения"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Исключённые интерфейсы",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Исключённые исходные порты",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("Исключённые SSID"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "При подключении к Wi-Fi с исключённым SSID состояние работы приложения переключается автоматически.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage(
      "Исключённые ID пользователей",
    ),
    "existsTip": m77,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage(
      "Выйти из полноэкранного режима",
    ),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Выходные узлы"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Ожидаемый статус"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Срок действия"),
    "expiredStatus": MessageLookupByLibrary.simpleMessage("Истекла"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage(
      "Экспортировать сертификат",
    ),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportHar": MessageLookupByLibrary.simpleMessage("Экспорт HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportShort": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт выполнен"),
    "exportSupportReport": MessageLookupByLibrary.simpleMessage(
      "Экспортировать отчёт для поддержки",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Расширение"),
    "extendMode": MessageLookupByLibrary.simpleMessage("Режим расширения"),
    "extendOverridesScripts": MessageLookupByLibrary.simpleMessage(
      "Переопределения и скрипты расширения",
    ),
    "extendScript": MessageLookupByLibrary.simpleMessage("Скрипт расширения"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Внешний контроллер",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Внешний контроллер позволяет управлять ядром через порт 9090.",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "Секрет внешнего контроллера",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Очень крупный"),
    "fade": MessageLookupByLibrary.simpleMessage("Растворение"),
    "failedCount": m78,
    "failedItem": m79,
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр Fake-IP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Эти домены получают реальные IP вместо Fake-IP. В режиме whitelist Fake-IP получают только они.",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Режим фильтра Fake-IP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон Fake-IP"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Диапазон Fake-IP (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("TTL Fake-IP"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Используются вместо Nameserver, когда фильтр fallback считает его ответ подменённым.",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Фильтр fallback"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Эти домены сразу разрешаются через Fallback.",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Домены из этих категорий GeoSite сразу разрешаются через Fallback.",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Если Nameserver возвращает IP из этих диапазонов, используется ответ Fallback.",
    ),
    "feedbackContent": MessageLookupByLibrary.simpleMessage("Подробности"),
    "feedbackContentHint": MessageLookupByLibrary.simpleMessage(
      "Опишите проблему или функцию, которую хотите предложить",
    ),
    "feedbackIdea": MessageLookupByLibrary.simpleMessage("Предложение функции"),
    "feedbackIssue": MessageLookupByLibrary.simpleMessage("Проблема"),
    "feedbackSubmit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "feedbackSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось отправить. Повторите позже.",
    ),
    "feedbackSuccess": MessageLookupByLibrary.simpleMessage(
      "Получено. Мы скоро ответим.",
    ),
    "feedbackSuccessDesc": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply.",
    ),
    "feedbackSuccessDescWithLog": MessageLookupByLibrary.simpleMessage(
      "Once support replies, you\'ll find it in View reply. Logs were uploaded too.",
    ),
    "feedbackTextInvalid": MessageLookupByLibrary.simpleMessage(
      "Текст недействителен или слишком длинный. Исправьте и повторите.",
    ),
    "feedbackTextRequired": MessageLookupByLibrary.simpleMessage(
      "Введите текст отзыва.",
    ),
    "feedbackTitle": MessageLookupByLibrary.simpleMessage(
      "Отзывы и предложения",
    ),
    "feedbackTooFrequent": MessageLookupByLibrary.simpleMessage(
      "Слишком частые отправки. Повторите позже.",
    ),
    "feedbackTooFrequentMinutes": m80,
    "feedbackType": MessageLookupByLibrary.simpleMessage("Тип"),
    "feedbackUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сейчас отправить нельзя. Повторите позже.",
    ),
    "feedbackUploadLogs": MessageLookupByLibrary.simpleMessage(
      "Также отправить журналы",
    ),
    "feedbackUploadLogsDesc": MessageLookupByLibrary.simpleMessage(
      "Журналы помогут найти причину",
    ),
    "feedbackViewReply": MessageLookupByLibrary.simpleMessage(
      "Посмотреть ответ",
    ),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Файл изменён. Сохранить изменения?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Фильтр"),
    "filters": MessageLookupByLibrary.simpleMessage("Фильтры"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Поиск процесса"),
    "floating": MessageLookupByLibrary.simpleMessage("Плавающая"),
    "followProfile": MessageLookupByLibrary.simpleMessage("Как в профиле"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Как в системе"),
    "followSystemAccent": MessageLookupByLibrary.simpleMessage(
      "Использовать системный акцентный цвет",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Шрифт"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Размер"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Принудительно для DNS-сопоставлений",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "«Принудительно для DNS-сопоставлений» анализирует и соединения, домен которых получен из DNS-сопоставления.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage(
      "Принудительные домены",
    ),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Принудительные домены тоже анализируются; остальные соединения с доменом не затрагиваются.",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите принудительно перезапустить ядро?",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("Французский"),
    "general": MessageLookupByLibrary.simpleMessage("Общие"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Добавленные здесь параметры заменяют соответствующие настройки всех профилей; остальные остаются такими, как в профиле, а если профиль их не задаёт, действуют значения ядра по умолчанию.",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage(
      "Создать сертификат",
    ),
    "geoDataTitle": MessageLookupByLibrary.simpleMessage("Данные Geo"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m81,
    "geoUpdated": m82,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo: экономия памяти",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобальный"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Скачать"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Перейти к настройке добавленных правил",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Перейти к настройке скрипта",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Сетка"),
    "groupBy": MessageLookupByLibrary.simpleMessage("Группировать"),
    "groupCount": m83,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("групп"),
    "groupTimeoutCount": m84,
    "groupTypeAutomatic": MessageLookupByLibrary.simpleMessage("Автовыбор"),
    "groupTypeFallback": MessageLookupByLibrary.simpleMessage(
      "Переключение при сбое",
    ),
    "groupTypeLoadBalance": MessageLookupByLibrary.simpleMessage(
      "Балансировка нагрузки",
    ),
    "groupTypeManual": MessageLookupByLibrary.simpleMessage("Ручной выбор"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Кэшировать изменения?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Хешировать по пользователю входящего подключения",
    ),
    "headerRewrite": MessageLookupByLibrary.simpleMessage(
      "Перезапись заголовков",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Проверка состояния"),
    "healthTelemetryBusinessDesc": MessageLookupByLibrary.simpleMessage(
      "Helps us improve stability; no browsing content is included",
    ),
    "healthTelemetryDescription": MessageLookupByLibrary.simpleMessage(
      "Помогите Tianji Cloud находить нестабильные линии. Отправляются только успешность и задержка линий, без истории посещений и IP.",
    ),
    "healthTelemetryTitle": MessageLookupByLibrary.simpleMessage(
      "Анонимная статистика",
    ),
    "heapInUse": MessageLookupByLibrary.simpleMessage("Занятая куча"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Служба Helper недоступна, поэтому виртуальный адаптер включить нельзя. Переустановите 天机云.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Скрыть из списка"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Скрыть IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Скрыть пароль"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Скрывать прокси с таймаутом",
    ),
    "homeAiAvailability": MessageLookupByLibrary.simpleMessage(
      "Доступность ИИ",
    ),
    "homeCardsFixedSection": MessageLookupByLibrary.simpleMessage(
      "Закреплены сверху",
    ),
    "homeCardsShownSection": MessageLookupByLibrary.simpleMessage(
      "Показаны на главной (перетащите для сортировки)",
    ),
    "homeCardsTitle": MessageLookupByLibrary.simpleMessage("Карточки главной"),
    "homeClickToDisconnect": MessageLookupByLibrary.simpleMessage(
      "Tap to disconnect",
    ),
    "homeConnectAriaBusy": MessageLookupByLibrary.simpleMessage("Подключение"),
    "homeConnectAriaOff": MessageLookupByLibrary.simpleMessage(
      "Не подключено. Нажмите, чтобы подключиться",
    ),
    "homeConnectAriaOn": MessageLookupByLibrary.simpleMessage(
      "Подключено. Нажмите, чтобы отключить",
    ),
    "homeConnectHintBusy": MessageLookupByLibrary.simpleMessage("Подключение…"),
    "homeConnectHintOn": MessageLookupByLibrary.simpleMessage(
      "Защищено · Нажмите, чтобы отключить",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "homeEditCards": MessageLookupByLibrary.simpleMessage("Edit cards"),
    "homeEditHomeCards": MessageLookupByLibrary.simpleMessage(
      "Edit home cards",
    ),
    "homeExitIp": MessageLookupByLibrary.simpleMessage("Exit IP"),
    "homeExitIpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Временно недоступно",
    ),
    "homeExpiredNotice": MessageLookupByLibrary.simpleMessage(
      "Тариф истёк. Продлите, чтобы подключиться.",
    ),
    "homeExpiredStatus": MessageLookupByLibrary.simpleMessage(
      "Не подключено · Тариф истёк",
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
    "homeRenewNow": MessageLookupByLibrary.simpleMessage("Продлить"),
    "homeSessionDuration": MessageLookupByLibrary.simpleMessage("This session"),
    "homeSoonNotice": m85,
    "homeSubscriptionTraffic": MessageLookupByLibrary.simpleMessage(
      "Subscription & traffic",
    ),
    "homeSwitchLine": MessageLookupByLibrary.simpleMessage("Switch line"),
    "homeTakeoverChange": MessageLookupByLibrary.simpleMessage("Изменить"),
    "homeTakeoverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Приложения, использующие системный прокси, например браузеры, идут через 天机云",
    ),
    "homeTakeoverTunDesc": MessageLookupByLibrary.simpleMessage(
      "Все приложения идут через 天机云",
    ),
    "homeTakeoverUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Нет прав",
    ),
    "homeThisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "homeTunHint": MessageLookupByLibrary.simpleMessage(
      "Виртуальный адаптер: весь трафик приложений идёт через 天机云, включая игры и командную строку, которые игнорируют системный прокси. Без прав он переключается на системный прокси и возвращается после разрешения.",
    ),
    "homeTunStartFailedNotice": MessageLookupByLibrary.simpleMessage(
      "Адаптер не запустился, системный прокси",
    ),
    "homeTunUnauthorizedNotice": MessageLookupByLibrary.simpleMessage(
      "Нет доступа к адаптеру, системный прокси",
    ),
    "homeVerified": MessageLookupByLibrary.simpleMessage("Verified"),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Интервал перескока"),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hostname": MessageLookupByLibrary.simpleMessage("Имя хоста"),
    "hotkeyConflictWith": m86,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Глобальные горячие клавиши работают, даже когда окно скрыто. Нажмите на действие, чтобы записать сочетание клавиш.",
    ),
    "hotkeyFootnote": MessageLookupByLibrary.simpleMessage(
      "Нажмите строку и затем новую комбинацию; Esc — сбросить.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("Горячие клавиши"),
    "hotkeyNeedsModifier": m87,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Не задано"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не зарегистрировано: сочетание может быть занято другим приложением",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("часов"),
    "hoursAgo": m88,
    "hoursAgoShort": m89,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "Не записано: не хватало памяти.",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "Прочитано как Protobuf без схемы: только номера полей, типы предполагаемые.",
    ),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "Записано только начало тела.",
    ),
    "httpBodyUndecoded": m90,
    "httpCapture": MessageLookupByLibrary.simpleMessage("Захват HTTP"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "Записывает запросы к хостам из списка имён хостов; их можно посмотреть в сведениях о соединении. Записи хранятся только в памяти.",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage(
      "Максимум записей",
    ),
    "httpCaptureLimitDesc": m91,
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "Хосты не указаны, поэтому ничего не записывается. Добавьте их в поле «Имя хоста» на странице MITM или из сведений о соединении.",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage("Захват выключен"),
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "Запрос может содержать cookie, токены, пароли и данные форм. Проверьте, что и кому вы передаёте.",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Содержит личные данные",
    ),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "Запись этого запроса удалена",
    ),
    "httpRequests": MessageLookupByLibrary.simpleMessage("HTTP-запросы"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "Запросы, отправленные до включения захвата или уже удалённые, не показаны.",
    ),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage(
      "Расшифровка HTTPS",
    ),
    "hue": MessageLookupByLibrary.simpleMessage("Оттенок"),
    "icon": MessageLookupByLibrary.simpleMessage("Значок"),
    "iconRecords": MessageLookupByLibrary.simpleMessage("История значков"),
    "iconSets": MessageLookupByLibrary.simpleMessage("Наборы значков"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Наборов значков пока нет. Добавьте их в разделе «Ресурсы пользовательских профилей → Наборы значков»",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль значков"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("С подложкой"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Скрыто"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Без подложки"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL значка"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Игнорировать оптимизацию батареи",
    ),
    "immediateUpdate": MessageLookupByLibrary.simpleMessage("Обновить сейчас"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "Этот файл не является конфигурацией, которую можно импортировать",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "Импорт заменит текущие группы прокси, правила и настройки этого профиля",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromLink": MessageLookupByLibrary.simpleMessage("Импорт по ссылке"),
    "importSubscription": MessageLookupByLibrary.simpleMessage(
      "Привязать устройство",
    ),
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "inProgress": MessageLookupByLibrary.simpleMessage("Выполняется"),
    "inUse": MessageLookupByLibrary.simpleMessage("Используется"),
    "inbound": MessageLookupByLibrary.simpleMessage("Входящие"),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Включённые интерфейсы",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Через виртуальный адаптер идёт только трафик с включённых интерфейсов, а исключённые интерфейсы больше не действуют.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage(
      "Включённые ID пользователей",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Бессрочно"),
    "init": MessageLookupByLibrary.simpleMessage("Инициализация"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Не удалось запустить"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "При запуске 天机云 произошла ошибка, и работа не может быть продолжена. Скопируйте подробности, чтобы сообщить о проблеме. Если ошибка повторяется, очистка данных обычно позволяет снова запустить приложение.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Инициатор"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("Источник"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Введите название группы прокси",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Введите содержимое правила",
    ),
    "installCertificate": MessageLookupByLibrary.simpleMessage(
      "Установить в систему",
    ),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Сертификат установлен",
    ),
    "installedAppsPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "Разрешение на список приложений отклонено, поэтому установленные приложения недоступны. Предоставьте его вручную в системных настройках.",
    ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Эта система не выдаёт список установленных приложений без разрешения. Предоставьте его, чтобы настроить прокси для отдельных приложений.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Требуется разрешение на список приложений",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage(
      "Установленные шрифты",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Умный выбор"),
    "intercept": MessageLookupByLibrary.simpleMessage("Блокировка"),
    "interfaceAndKernelCombined": MessageLookupByLibrary.simpleMessage(
      "Объединено с интерфейсом",
    ),
    "interfaceMemory": MessageLookupByLibrary.simpleMessage(
      "Память интерфейса",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Имя интерфейса"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Исходящий интерфейс",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("Вручную"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Как в конфигурации",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Интернет"),
    "interval": MessageLookupByLibrary.simpleMessage("Интервал"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Внутренний IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Недопустимый файл резервной копии",
    ),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Введите диапазон IP в формате CIDR, например 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "Метка DSCP не может превышать 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Введите домен или IP-адрес",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Это не набор значков",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Это не ссылка на подписку и не ссылка на прокси",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Введите адрес и порт, например 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются только tcp и udp",
    ),
    "invalidOfCount": m92,
    "invalidPolicy": m93,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Введите порт или диапазон, например 443 или 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "В этом QR-коде нет кода привязки",
    ),
    "invalidProxy": m94,
    "invalidProxyProvider": m95,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Введите числа или диапазоны, например 80 или 8000-9000, через /",
    ),
    "invalidRuleSet": m96,
    "invalidSubRule": m97,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP-адрес"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Злоупотребления"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Метки"),
    "ipNodesSwitchedNotice": MessageLookupByLibrary.simpleMessage(
      "Обычная линия недоступна в этой сети, поэтому приложение переключилось на IP-линию.",
    ),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Организация"),
    "ipPureBroadcast": MessageLookupByLibrary.simpleMessage("Broadcast IP"),
    "ipPureCheck": MessageLookupByLibrary.simpleMessage("Проверка IPPure"),
    "ipPureFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запросить IPPure через этот узел",
    ),
    "ipPureFraudScore": MessageLookupByLibrary.simpleMessage("Оценка риска"),
    "ipPureNative": MessageLookupByLibrary.simpleMessage("Нативный IP"),
    "ipPureOpenWeb": MessageLookupByLibrary.simpleMessage("Открыть IPPure"),
    "ipPureRiskHigh": MessageLookupByLibrary.simpleMessage("Высокий риск"),
    "ipPureRiskLow": MessageLookupByLibrary.simpleMessage("Низкий риск"),
    "ipPureRiskMedium": MessageLookupByLibrary.simpleMessage("Средний риск"),
    "ipPureTitle": MessageLookupByLibrary.simpleMessage("Чистота IPPure"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось определить тип IP",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Хороший"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Уровень"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Обычный"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Рискованный"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("Качество"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("Источник ответа"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Источники"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "Другой исходящий IP",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Тип не определён"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Лимит запросов",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Тип"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Бизнес"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Дата-центр"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Мобильная сеть"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Домашний"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("Тип неизвестен"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("Версия IP"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Трафик IPv6 принимается, только когда IPv6 включён.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("Тайм-аут IPv6 (мс)"),
    "itemsCount": m98,
    "ja": MessageLookupByLibrary.simpleMessage("Японский"),
    "justNow": MessageLookupByLibrary.simpleMessage("Только что"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "Простой TCP keep-alive",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Интервал TCP keep-alive",
    ),
    "kernelGroupConnection": MessageLookupByLibrary.simpleMessage(
      "Подключение",
    ),
    "kernelGroupResolve": MessageLookupByLibrary.simpleMessage(
      "Разрешение имён",
    ),
    "kernelIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Обрабатывает ли ядро трафик IPv6",
    ),
    "kernelMemory": MessageLookupByLibrary.simpleMessage("Память ядра"),
    "kernelOptions": MessageLookupByLibrary.simpleMessage("Параметры ядра"),
    "key": MessageLookupByLibrary.simpleMessage("Ключ"),
    "ko": MessageLookupByLibrary.simpleMessage("Корейский"),
    "label": MessageLookupByLibrary.simpleMessage("Метка"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "large": MessageLookupByLibrary.simpleMessage("Крупный"),
    "lastBackupTime": MessageLookupByLibrary.simpleMessage(
      "Время последней резервной копии",
    ),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Последнее обновление"),
    "later": MessageLookupByLibrary.simpleMessage("Позже"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Запуск не завершён",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "В прошлый раз приложение неожиданно завершилось во время запуска. Автоматическая настройка для этого запуска пропущена; вы можете запустить её вручную.",
    ),
    "launcherIconBlueWhite": MessageLookupByLibrary.simpleMessage(
      "Белый на синем",
    ),
    "launcherIconChangeFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось изменить значок. Попробуйте ещё раз.",
    ),
    "launcherIconDefault": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "launcherIconLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать текущий значок. Вы всё ещё можете выбрать его ниже.",
    ),
    "launcherIconMinimalWhite": MessageLookupByLibrary.simpleMessage(
      "Минималистичный белый",
    ),
    "launcherIconRefreshNote": MessageLookupByLibrary.simpleMessage(
      "После смены рабочий стол может обновиться не сразу",
    ),
    "launcherIconTitle": MessageLookupByLibrary.simpleMessage(
      "Значок приложения",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Макет"),
    "light": MessageLookupByLibrary.simpleMessage("Светлая"),
    "line": MessageLookupByLibrary.simpleMessage("Line"),
    "lineIssueTip": m99,
    "lineRate": MessageLookupByLibrary.simpleMessage("Тариф"),
    "lineUnavailableAction": MessageLookupByLibrary.simpleMessage(
      "Сменить линию",
    ),
    "lineUnavailableNotice": m100,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Перенос строк"),
    "link": MessageLookupByLibrary.simpleMessage("Ссылка"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("Жидкое стекло"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "listen": MessageLookupByLibrary.simpleMessage("Прослушивание"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Метка маршрутизации",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "Метка маршрутизации действует только в Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Активные подключения",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Загрузка…"),
    "local": MessageLookupByLibrary.simpleMessage("Локально"),
    "localFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "localImage": MessageLookupByLibrary.simpleMessage("Локальное изображение"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Доступ к локальной сети запрещён: используется стек gvisor, локальная сеть недоступна.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Локальные прокси"),
    "localProxyPort": MessageLookupByLibrary.simpleMessage(
      "Локальный порт прокси",
    ),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Разрешение на геолокацию",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "Разрешение на геолокацию отклонено, поэтому невозможно получить имя текущей сети Wi-Fi. Включите разрешение на геолокацию вручную в системных настройках.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "По требованию системы для получения имени сети Wi-Fi необходимо разрешение на геолокацию. На Android выберите «Разрешить всегда», иначе имя сети Wi-Fi нельзя получить, пока приложение в фоне.",
    ),
    "locationPermissionGuide": m101,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Требуется разрешение на геолокацию",
    ),
    "log": MessageLookupByLibrary.simpleMessage("Лог"),
    "logFilterError": MessageLookupByLibrary.simpleMessage("Ошибки"),
    "logFilterInfo": MessageLookupByLibrary.simpleMessage("Информация"),
    "logFilterWarning": MessageLookupByLibrary.simpleMessage("Предупреждения"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Уровень логов"),
    "logLevelDebug": MessageLookupByLibrary.simpleMessage("Отладка"),
    "logLevelSilent": MessageLookupByLibrary.simpleMessage("Выкл."),
    "logRecordLevel": MessageLookupByLibrary.simpleMessage("Уровень записи"),
    "logRecordsDescription": MessageLookupByLibrary.simpleMessage(
      "Send the code to support and they can find the matching logs. Tap a row to copy it.",
    ),
    "logRecordsEmpty": MessageLookupByLibrary.simpleMessage(
      "Логи ещё не загружались",
    ),
    "logRecordsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Временно недоступно",
    ),
    "logRedactionNotice": MessageLookupByLibrary.simpleMessage(
      "В экспортированных отчетах скрываются токены подписки, пароли, UUID, закрытые ключи, а также заголовки Authorization и Cookie.",
    ),
    "logRequestAgree": MessageLookupByLibrary.simpleMessage(
      "Согласиться и отправить",
    ),
    "logRequestDecline": MessageLookupByLibrary.simpleMessage("Не сейчас"),
    "logRequestReason": m102,
    "logRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Поддержка запросила журналы",
    ),
    "logSaveLocal": MessageLookupByLibrary.simpleMessage(
      "Сохранять журнал на устройстве",
    ),
    "logSettings": MessageLookupByLibrary.simpleMessage("Настройки журнала"),
    "logUploadAction": MessageLookupByLibrary.simpleMessage(
      "Отправить журналы в поддержку",
    ),
    "logUploadCodeGuidance": MessageLookupByLibrary.simpleMessage(
      "Отправьте код логов в поддержку. Позже его можно найти в разделе «Настройки → История загрузок логов» или в веб-панели в разделе «Мои устройства».",
    ),
    "logUploadCodeHint": MessageLookupByLibrary.simpleMessage(
      "Сообщите этот номер поддержке",
    ),
    "logUploadContactSupport": MessageLookupByLibrary.simpleMessage(
      "Связаться с поддержкой",
    ),
    "logUploadCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "logUploadCopyCode": MessageLookupByLibrary.simpleMessage("Копировать"),
    "logUploadDoneNote": MessageLookupByLibrary.simpleMessage(
      "Send this code to support. The upload removed URLs and IPs.",
    ),
    "logUploadExportFallback": MessageLookupByLibrary.simpleMessage(
      "Экспортировать в файл",
    ),
    "logUploadFailed": m103,
    "logUploadFeedbackSubmit": MessageLookupByLibrary.simpleMessage(
      "Загрузить логи и связаться с поддержкой",
    ),
    "logUploadNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Сначала выберите подписку Tianji Cloud.",
    ),
    "logUploadNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Описание проблемы (необязательно, до 500 символов)",
    ),
    "logUploadPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Перед отправкой URL и IP удаляются.",
    ),
    "logUploadRecords": MessageLookupByLibrary.simpleMessage(
      "История загрузок логов",
    ),
    "logUploadSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Отправить журналы в поддержку",
    ),
    "logUploadSubmit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "logUploadSuccess": MessageLookupByLibrary.simpleMessage(
      "Журналы отправлены",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("Захват логов"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "При отключении захвата логов раздел логов скрывается.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Логи"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Логи и диагностика",
    ),
    "logsRunning": MessageLookupByLibrary.simpleMessage("Журнал работы"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест логов"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "Снятие ограничения loopback для UWP",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Свободный"),
    "macosBusinessAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Работать в фоне после входа",
    ),
    "macosBusinessMinimizeDesc": MessageLookupByLibrary.simpleMessage(
      "Значок строки меню всегда показывает состояние соединения",
    ),
    "macosBusinessMinimizeToMenuBar": MessageLookupByLibrary.simpleMessage(
      "Свернуть в строку меню",
    ),
    "mainlandDirect": MessageLookupByLibrary.simpleMessage(
      "Прямое соединение (материк)",
    ),
    "mapLocal": MessageLookupByLibrary.simpleMessage("Локальная подмена"),
    "matchCase": MessageLookupByLibrary.simpleMessage("Учитывать регистр"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage(
      "Сопоставлять IP источника",
    ),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRule": MessageLookupByLibrary.simpleMessage("Совпавшее правило"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("Сработавшие правила"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage(
      "Макс. число неудач",
    ),
    "maxLengthTip": m104,
    "maximize": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Резидентная память",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage(
      "Приложение и общая",
    ),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage(
      "Свободная куча",
    ),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage(
      "Используемая куча",
    ),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Ядро не запущено",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Накладные расходы среды",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("Стеки горутин"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Оценка по резидентной памяти процессов; может отличаться от данных системы.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро работает в процессе приложения. Его доля оценивается по статистике среды выполнения, остальное относится к приложению и общей памяти.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Память"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Память приложения и ядра",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage(
      "Память освобождена",
    ),
    "memoryReleasedSize": m105,
    "menuConnect": MessageLookupByLibrary.simpleMessage("Подключиться"),
    "menuContactSupport": MessageLookupByLibrary.simpleMessage(
      "Связаться с поддержкой",
    ),
    "menuDisconnect": MessageLookupByLibrary.simpleMessage("Отключиться"),
    "menuHelp": MessageLookupByLibrary.simpleMessage("Справка"),
    "menuRecheckExit": MessageLookupByLibrary.simpleMessage(
      "Повторно проверить выход",
    ),
    "menuWindow": MessageLookupByLibrary.simpleMessage("Окно"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Тест сообщения"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("Это сообщение."),
    "messages": MessageLookupByLibrary.simpleMessage("Сообщения"),
    "messagesAllRead": MessageLookupByLibrary.simpleMessage("Прочитать все"),
    "messagesEmpty": MessageLookupByLibrary.simpleMessage("Нет сообщений"),
    "messagesNotifications": MessageLookupByLibrary.simpleMessage(
      "Уведомления",
    ),
    "method": MessageLookupByLibrary.simpleMessage("Метод"),
    "mihomoCompatibleUserAgent": MessageLookupByLibrary.simpleMessage(
      "Совместимый с Mihomo",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать при выходе",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("минут"),
    "minutesAgo": m106,
    "minutesAgoShort": m107,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage(
      "Добавить локальный файл",
    ),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "Добавить правило локальной подмены",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage(
      "Добавить правило блокировки",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("Вложения"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "Строки ссылаются на вложения по имени файла, например script-path=a.js.",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "Расшифровываются только приложения, доверяющие пользовательским сертификатам, в основном браузеры.",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "Экспортируйте его и добавьте в доверенные на устройствах, трафик которых нужно расшифровывать.",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "В браузеры из Flatpak экспортированный сертификат нужно импортировать вручную.",
    ),
    "mitmCertificateSavedTip": m108,
    "mitmCertutilMissing": m109,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "Клиент отклонил сертификат. Установите сертификат или исключите этот хост, если приложение закрепляет свой сертификат.",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage(
      "Расшифровывать этот хост",
    ),
    "mitmDecryptHostTip": m110,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "天机云 сможет читать всё, что отправляется на расшифровываемые узлы, включая cookie и пароли. Включайте только для узлов, которые нужно перезаписывать.",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage(
      "Исключить из расшифровки",
    ),
    "mitmExcludeHostTip": m111,
    "mitmFileTooLarge": m112,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "Префикс - исключает хост; действует первое совпадение.",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage(
      "Пропущенные строки",
    ),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "Обнаружен root: сертификат будет добавлен в доверенные сертификаты системы как модуль Magisk, KernelSU или APatch «TianjiCloud MITM CA». После этого ему будут доверять все приложения устройства, а любой, у кого есть его закрытый ключ, сможет расшифровать HTTPS-трафик устройства. Чтобы отменить это, создайте сертификат заново или удалите модуль в root-менеджере и перезагрузите устройство. Если в root отказано, сертификат будет установлен как пользовательский.",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "Root не обнаружен: сертификат можно установить только как пользовательский. Расшифровываются только приложения, доверяющие пользовательским сертификатам, в основном браузеры; остальные не смогут подключиться к указанным узлам, поэтому не указывайте их узлы. Начиная с Android 11 установку нужно завершить вручную в настройках системы.",
    ),
    "mitmMissingStores": m113,
    "mitmModule": MessageLookupByLibrary.simpleMessage("Модуль"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Это не модуль Surge, не плагин Loon, не фрагмент Quantumult X и не переопределение Stash",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Правила маршрутизации идут перед правилами профиля.",
    ),
    "mitmModuleScriptsChanged": m114,
    "mitmModuleSystemTip": m115,
    "mitmModules": MessageLookupByLibrary.simpleMessage("Модули"),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("Новый модуль"),
    "mitmOldCertificateLeftTip": m116,
    "mitmOldSystemCertificateLeftTip": m117,
    "mitmRemoveOldCertificateTip": m118,
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "Сертификат начнёт действовать после перезагрузки устройства.",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "Не найден Magisk, KernelSU или APatch, чтобы сохранить сертификат. После перезагрузки устройства установите его снова.",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Правила маршрутизации",
    ),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "Этот модуль — переопределение Stash, поэтому правило скопировано, добавьте его вручную.",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage("Запустить сейчас"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "Скрипт завершился без вывода",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "Его скрипты читают и меняют трафик подходящих хостов, включая файлы cookie и токены, и могут сами отправлять запросы. Включайте, только если доверяете источнику.",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Запускать скрипты этого модуля?",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "Условные перезаписи не поддерживаются",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage(
      "Отключено аргументом",
    ),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage(
      "Это событие не поддерживается",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage(
      "Перезаписи jq не поддерживаются",
    ),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "Перезаписи тела JSON не поддерживаются",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Его файл ещё не загружен",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются только политики DIRECT и REJECT",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "Перезапись всех заголовков как одного текста не поддерживается",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "Файл из этой строки не прикреплён; укажите URL или прикрепите его",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage(
      "Этот тип правила не поддерживается",
    ),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "Этот тип скриптов не поддерживается",
    ),
    "mitmSkipSection": m119,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage(
      "Этот параметр не поддерживается",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage(
      "Эту строку не удалось прочитать",
    ),
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось добавить сертификат в доверенные корневые сертификаты системы",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("Проверка…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Не установлен",
    ),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("Доверенный"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage(
      "Доверие неполное",
    ),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "mobilePlanValidity": MessageLookupByLibrary.simpleMessage(
      "Срок действия тарифа",
    ),
    "mobileRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Осталось трафика",
    ),
    "mobileTrafficNotProxiedDesc": MessageLookupByLibrary.simpleMessage(
      "Включите прокси, чтобы трафик шёл через сервис",
    ),
    "mobileTrafficNotProxiedTitle": MessageLookupByLibrary.simpleMessage(
      "Мобильный трафик не идёт через Tianji Cloud",
    ),
    "mode": MessageLookupByLibrary.simpleMessage("Режим"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage(
      "Монохромный значок",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "monthsAgo": m120,
    "monthsAgoShort": m121,
    "more": MessageLookupByLibrary.simpleMessage("Ещё"),
    "myThemeName": MessageLookupByLibrary.simpleMessage("Мой вид"),
    "myThemes": MessageLookupByLibrary.simpleMessage("Мои темы"),
    "name": MessageLookupByLibrary.simpleMessage("Название"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-серверы по умолчанию, например 223.5.5.5, tls://1.1.1.1 или https://dns.google/dns-query.",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Совпавшие домены используют указанный здесь DNS-сервер вместо Nameserver и Fallback.",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("Нижняя панель"),
    "network": MessageLookupByLibrary.simpleMessage("Сеть"),
    "networkAccessDeniedError": m122,
    "networkBadResponseError": m123,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "Запрос отменён",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться к серверу. Проверьте подключение к сети или настройки прокси",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Не удалось определить адрес сервера. Проверьте правильность URL и работу DNS",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Имя сети"),
    "networkNotFoundError": m124,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Слишком много запросов (HTTP 429). Подождите немного и повторите попытку",
    ),
    "networkRequestFailed": m125,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Секрет сети"),
    "networkServerError": m126,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("Перехват трафика"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "Время ожидания запроса истекло. Проверьте сеть или прокси и повторите попытку",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Не удалось установить защищённое соединение. Сертификат сервера может быть недействителен, или соединение перехватывается",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Следующее совпадение"),
    "no": MessageLookupByLibrary.simpleMessage("Нет"),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Нет информации"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage(
      "Больше не напоминать",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Приложения без сети"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Не разрешать IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Не разрешать имя хоста",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage(
      "Ничего не найдено",
    ),
    "nodes": MessageLookupByLibrary.simpleMessage("Узлы"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "Этот внешний ресурс не является текстовым файлом",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "notRunning": MessageLookupByLibrary.simpleMessage("Не запущено"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Текущую группу прокси нельзя выбрать",
    ),
    "noticeAcknowledge": MessageLookupByLibrary.simpleMessage("Понятно"),
    "noticeDateTime": m127,
    "noticeLevelCritical": MessageLookupByLibrary.simpleMessage("Важно"),
    "noticeLevelInfo": MessageLookupByLibrary.simpleMessage("Информация"),
    "noticeLevelWarning": MessageLookupByLibrary.simpleMessage(
      "Предупреждение",
    ),
    "noticeMeta": m128,
    "noticePublishedAt": m129,
    "noticeValidBetween": m130,
    "noticeValidFrom": m131,
    "noticeValidUntil": m132,
    "noticeView": MessageLookupByLibrary.simpleMessage("Открыть"),
    "noticeViewDetails": MessageLookupByLibrary.simpleMessage("Подробнее"),
    "notices": MessageLookupByLibrary.simpleMessage("Уведомления"),
    "noticesActive": MessageLookupByLibrary.simpleMessage("Сейчас действуют"),
    "noticesAllCount": m133,
    "noticesEmpty": MessageLookupByLibrary.simpleMessage("Уведомлений нет"),
    "noticesEnded": MessageLookupByLibrary.simpleMessage("Завершены"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал синхронизации (минуты)",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль, чтобы начать",
    ),
    "nullTip": m134,
    "numberRangeTip": m135,
    "numberTip": m136,
    "obfs": MessageLookupByLibrary.simpleMessage("Обфускация"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Хост обфускации"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Режим обфускации"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("Параметр обфускации"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage("Пароль обфускации"),
    "onDemand": MessageLookupByLibrary.simpleMessage("По условию"),
    "onDemandAddWifi": MessageLookupByLibrary.simpleMessage("Добавить Wi-Fi"),
    "onDemandAllowed": MessageLookupByLibrary.simpleMessage("Разрешено"),
    "onDemandExcludeGroup": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi без прокси",
    ),
    "onDemandGoAuthorize": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "onDemandLocationDesc": MessageLookupByLibrary.simpleMessage(
      "Нужно для чтения имени Wi-Fi",
    ),
    "onDemandPermissions": MessageLookupByLibrary.simpleMessage("Разрешения"),
    "onDemandToggleDesc": MessageLookupByLibrary.simpleMessage(
      "Отключается в указанных Wi-Fi и возобновляется при уходе",
    ),
    "onboardingCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "Проверяем доступ в интернет…",
    ),
    "onboardingClipboardEmpty": MessageLookupByLibrary.simpleMessage(
      "В буфере обмена ничего нет",
    ),
    "onboardingConfirmNote": MessageLookupByLibrary.simpleMessage(
      "Перед импортом проверьте полную ссылку на подписку выше.",
    ),
    "onboardingConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Получение линий",
    ),
    "onboardingConnect": MessageLookupByLibrary.simpleMessage("Подключиться"),
    "onboardingConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться. Попробуйте позже.",
    ),
    "onboardingConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "onboardingConnectedNoInternet": MessageLookupByLibrary.simpleMessage(
      "Подключено, но интернет недоступен",
    ),
    "onboardingConnecting": MessageLookupByLibrary.simpleMessage(
      "Подключаемся…",
    ),
    "onboardingConnectingDescription": MessageLookupByLibrary.simpleMessage(
      "После подключения приложение сделает реальный запрос в интернет для проверки.",
    ),
    "onboardingContinue": MessageLookupByLibrary.simpleMessage("Продолжить"),
    "onboardingDescription": MessageLookupByLibrary.simpleMessage(
      "В панели пользователя откройте «我的设备» и нажмите «添加设备», чтобы получить QR-код и код привязки.",
    ),
    "onboardingExit": MessageLookupByLibrary.simpleMessage("Выход"),
    "onboardingExpireDate": MessageLookupByLibrary.simpleMessage("Истекает"),
    "onboardingFailureEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Возможно, срок тарифа истёк или месячный трафик израсходован. Продлите или сбросьте трафик, затем нажмите «Повторить».",
    ),
    "onboardingFailureEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "В подписке нет доступных узлов",
    ),
    "onboardingFailureExpiredDescription": MessageLookupByLibrary.simpleMessage(
      "Возможно, подписка была сброшена в панели. Скопируйте адрес подписки заново в панели пользователя и вставьте его сюда.",
    ),
    "onboardingFailureExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Срок действия ссылки на подписку истёк",
    ),
    "onboardingFailureNotSubscriptionDescription":
        MessageLookupByLibrary.simpleMessage(
          "Нажмите «Копировать адрес подписки» в панели пользователя и вставьте его сюда.",
        ),
    "onboardingFailureNotSubscriptionTitle":
        MessageLookupByLibrary.simpleMessage("Это не ссылка на подписку"),
    "onboardingFailureUnknownDescription": MessageLookupByLibrary.simpleMessage(
      "Проверьте сеть и попробуйте снова.",
    ),
    "onboardingFailureUnknownTitle": MessageLookupByLibrary.simpleMessage(
      "Не удалось импортировать",
    ),
    "onboardingFailureUnreachableDescription": MessageLookupByLibrary.simpleMessage(
      "Возможно, текущая сеть блокирует этот домен. На странице состояния есть резервные адреса, или попробуйте позже.",
    ),
    "onboardingFailureUnreachableTitle": MessageLookupByLibrary.simpleMessage(
      "Не удаётся подключиться к адресу подписки",
    ),
    "onboardingImported": m137,
    "onboardingImporting": MessageLookupByLibrary.simpleMessage(
      "Получаем подписку…",
    ),
    "onboardingImportingDescription": MessageLookupByLibrary.simpleMessage(
      "Читаем список узлов и сведения о тарифе",
    ),
    "onboardingInternetVerified": MessageLookupByLibrary.simpleMessage(
      "Доступ в интернет · проверено",
    ),
    "onboardingNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Ещё нет кода привязки? Открыть панель пользователя",
    ),
    "onboardingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Текущий узел может быть временно недоступен. Обычно помогает смена узла.",
    ),
    "onboardingNotNow": MessageLookupByLibrary.simpleMessage("Не сейчас"),
    "onboardingOpenPanel": MessageLookupByLibrary.simpleMessage(
      "Открыть панель пользователя",
    ),
    "onboardingPasteAgain": MessageLookupByLibrary.simpleMessage(
      "Вставить снова",
    ),
    "onboardingPasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Вставить ссылку на подписку из буфера обмена",
    ),
    "onboardingPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Буфер обмена читается только при нажатии кнопки. Ссылка на подписку хранится только на этом устройстве.",
    ),
    "onboardingRemainingTraffic": MessageLookupByLibrary.simpleMessage(
      "Остаток трафика",
    ),
    "onboardingScanQr": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR-код на панели",
    ),
    "onboardingSwitchNode": MessageLookupByLibrary.simpleMessage(
      "Сменить узел",
    ),
    "onboardingTitle": MessageLookupByLibrary.simpleMessage(
      "Привяжите устройство, чтобы начать",
    ),
    "onboardingViewStatus": MessageLookupByLibrary.simpleMessage(
      "Посмотреть резервный адрес",
    ),
    "onboardingVpnDescription": MessageLookupByLibrary.simpleMessage(
      "The system will ask whether to allow Tianji Cloud to create a VPN connection. Tap “OK”. You only need to allow it once, and Tianji Cloud never reads what you browse.",
    ),
    "onboardingVpnTitle": MessageLookupByLibrary.simpleMessage(
      "Требуется системное разрешение",
    ),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Учитывать только трафик прокси",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "optional": MessageLookupByLibrary.simpleMessage("Необязательно"),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("Исходный URL"),
    "other": MessageLookupByLibrary.simpleMessage("Другое"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Другие участники",
    ),
    "otherProfilesTitle": MessageLookupByLibrary.simpleMessage(
      "Другие конфигурации",
    ),
    "outbound": MessageLookupByLibrary.simpleMessage("Исходящие"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Выход"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("Исходящий IP"),
    "outboundMode": MessageLookupByLibrary.simpleMessage(
      "Режим исходящего трафика",
    ),
    "outboundModeDescription": MessageLookupByLibrary.simpleMessage(
      "Обычно оставляйте режим «Правила». Глобальный режим направляет через прокси и трафик материкового Китая, а прямой режим отключает все прокси-линии.",
    ),
    "outboundModeDirectWarning": MessageLookupByLibrary.simpleMessage(
      "Включён прямой режим",
    ),
    "outboundModeGlobalWarning": MessageLookupByLibrary.simpleMessage(
      "Включён глобальный режим",
    ),
    "outboundModeRestoreRule": MessageLookupByLibrary.simpleMessage(
      "Вернуть правила",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Подменять адрес назначения",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage(
      "Переопределяемые параметры",
    ),
    "overridesLabel": MessageLookupByLibrary.simpleMessage("Переопределения"),
    "overview": MessageLookupByLibrary.simpleMessage("Обзор"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Разбирать чистые IP"),
    "password": MessageLookupByLibrary.simpleMessage("Пароль"),
    "paste": MessageLookupByLibrary.simpleMessage("Вставить"),
    "pasteFromClipboardImport": MessageLookupByLibrary.simpleMessage(
      "Импорт из буфера",
    ),
    "peers": MessageLookupByLibrary.simpleMessage("Пиры"),
    "photoLibraryOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось открыть галерею. Попробуйте позже.",
    ),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("Выбрать из галереи"),
    "pinWindow": MessageLookupByLibrary.simpleMessage(
      "Закрепить поверх всех окон",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Привяжите WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Введите название скрипта",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Загрузите корректный QR-код",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Плагин"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("Шифр плагина"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Хост плагина"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Режим плагина"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("Пароль плагина"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Путь плагина"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage(
      "Имя пользователя плагина",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Введите другой порт",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Перескок портов"),
    "portTip": m138,
    "portValue": m139,
    "ports": MessageLookupByLibrary.simpleMessage("Порты"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Общий ключ"),
    "preferred": MessageLookupByLibrary.simpleMessage("Предпочтительный"),
    "prerequisites": MessageLookupByLibrary.simpleMessage(
      "Предварительные условия",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Нажмите сочетание клавиш",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Бета"),
    "previewReadOnly": MessageLookupByLibrary.simpleMessage("Только чтение"),
    "previousMatch": MessageLookupByLibrary.simpleMessage(
      "Предыдущее совпадение",
    ),
    "privateKey": MessageLookupByLibrary.simpleMessage("Закрытый ключ"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Пароль закрытого ключа",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Процесс"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileAddCustomSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Создать локальные прокси, группы и правила",
    ),
    "profileAddFileSourceDesc": MessageLookupByLibrary.simpleMessage(
      ".yaml / .yml",
    ),
    "profileAddLinkSourceDesc": MessageLookupByLibrary.simpleMessage(
      "Скопируйте ссылку из личного кабинета",
    ),
    "profileAddValidationNote": MessageLookupByLibrary.simpleMessage(
      "Импорт сначала проверяется. Ошибка разбора не заменяет активный профиль.",
    ),
    "profileAlreadyExistsUpdated": MessageLookupByLibrary.simpleMessage(
      "Эта подписка уже существует и была обновлена",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Введите корректный интервал"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Введите интервал автообновления"),
    "profileBatchImportSummary": m140,
    "profileDaysLeft": m141,
    "profileExpiresIn": m142,
    "profileExpiryNotifications": MessageLookupByLibrary.simpleMessage(
      "Уведомления об окончании срока и трафике",
    ),
    "profileExpiryNotificationsDesc": MessageLookupByLibrary.simpleMessage(
      "Notifies you when the plan or traffic is nearly used up",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Профиль изменён. Отключить автообновление?",
    ),
    "profileImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Профиль импортирован",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите название профиля",
    ),
    "profilePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр конфигурации",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Действует только для этого профиля; не добавленные параметры используют значения по умолчанию.",
    ),
    "profileShowPlanInfo": MessageLookupByLibrary.simpleMessage(
      "Показывать сведения о тарифе на главной",
    ),
    "profileSwitchNote": MessageLookupByLibrary.simpleMessage(
      "При переключении соединение будет восстановлено. При ошибке текущий профиль сохранится.",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Действует только для этого профиля и имеет приоритет над переопределяемыми параметрами виртуального адаптера в настройках сети.",
    ),
    "profileUpdatedAt": m143,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите корректный URL профиля",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите URL профиля",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "protocol": MessageLookupByLibrary.simpleMessage("Протокол"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("Параметр протокола"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("Версия протокола"),
    "providerBuiltIn": MessageLookupByLibrary.simpleMessage("Встроенный"),
    "providerCount": m144,
    "providerInUse": m145,
    "providerLocalFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "providerOnlineSubscription": MessageLookupByLibrary.simpleMessage(
      "Онлайн-подписка",
    ),
    "providerUpdateFailedUsingOld": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить, используется старая версия",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются только удалённые ресурсы",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Внешние ресурсы"),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesCount": m146,
    "proxiesProfileLabel": m147,
    "proxiesRemovedTip": m148,
    "proxiesReplacedTip": m149,
    "proxyAvailability": m150,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "proxyConnectionDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Выкл. · Включите для маршрутизации через Tianji Cloud",
    ),
    "proxyConnectionEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "Вкл. · Трафик устройства идёт через узлы Tianji Cloud",
    ),
    "proxyConnectionTitle": MessageLookupByLibrary.simpleMessage(
      "Прокси-подключение",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Группа прокси пуста",
    ),
    "proxyGroupInUse": m151,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Группы появятся здесь после запуска ядра",
    ),
    "proxyGroupsCount": m152,
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Используется только для разрешения имён прокси-серверов.",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Совпавшие имена прокси-серверов используют указанный здесь DNS-сервер вместо Proxy Server Nameserver.",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Тип прокси"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Открытый ключ"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Чисто чёрный"),
    "pureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "Действует в тёмной теме и экономит заряд на OLED-экранах",
    ),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Чисто чёрный режим"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR-код"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканируйте QR-код привязки",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "Ссылка слишком длинная для QR-кода. Используйте «Копировать ссылку».",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Быстрые действия"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Быстрое редактирование"),
    "quickLines": MessageLookupByLibrary.simpleMessage("Быстрые линии"),
    "recentDnsQueries": MessageLookupByLibrary.simpleMessage(
      "Последние DNS-запросы",
    ),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Последние запросы"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Рекомендуемые"),
    "recordType": MessageLookupByLibrary.simpleMessage("Тип записи"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Порт Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage(
      "Пересоздать сертификат",
    ),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "Новый сертификат заменит текущий; 天机云 по возможности удалит текущий из доверенных корневых сертификатов этого устройства. На каждое другое устройство, доверяющее текущему, нужно установить новый.",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("Регулярное выражение"),
    "releaseCache": MessageLookupByLibrary.simpleMessage("Освободить кэш"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Освободить память"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось освободить память",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Удалённо"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Удалённое назначение",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Удалённое разрешение DNS",
    ),
    "remoteTelegramSupport": MessageLookupByLibrary.simpleMessage(
      "Поддержка в Telegram",
    ),
    "remoteUpdateRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "This version is too old. Please update to continue.",
    ),
    "remoteUpdateRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "Требуется обновление",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Убрать"),
    "rename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "renameLook": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "renew": MessageLookupByLibrary.simpleMessage("Продлить"),
    "renewUpgrade": MessageLookupByLibrary.simpleMessage(
      "Продлить / сменить план",
    ),
    "replace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Заменить все"),
    "request": MessageLookupByLibrary.simpleMessage("Запрос"),
    "requestBody": MessageLookupByLibrary.simpleMessage("Тело запроса"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("Заголовки запроса"),
    "requests": MessageLookupByLibrary.simpleMessage("Запросы"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Запросы и обновления",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Обязательно"),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "На этой странице есть изменения. Вы уверены, что хотите выполнить сброс?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите выполнить сброс?",
    ),
    "residentialActiveDesc": MessageLookupByLibrary.simpleMessage(
      "После подключения трафик, которому нужен прокси, использует эту линию.",
    ),
    "residentialApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось применить линию. Повторите попытку или выберите другую.",
    ),
    "residentialApplying": MessageLookupByLibrary.simpleMessage("Применение…"),
    "residentialBulkBypass": MessageLookupByLibrary.simpleMessage(
      "Видео и большие загрузки идут по обычным линиям, экономя домашний трафик.",
    ),
    "residentialBulkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Обход больших загрузок не подтверждён; видео и загрузки могут расходовать домашний трафик.",
    ),
    "residentialChange": MessageLookupByLibrary.simpleMessage("Изменить выход"),
    "residentialChoose": MessageLookupByLibrary.simpleMessage("Выбрать выход"),
    "residentialExitLocked": MessageLookupByLibrary.simpleMessage(
      "Выберите домашний выход на панели. Пока домашняя маршрутизация активна, другие группы не могут её изменить.",
    ),
    "residentialExitSheetSubtitle": MessageLookupByLibrary.simpleMessage(
      "AI и группы, которым нужен прокси, будут использовать выбранный маршрут.",
    ),
    "residentialExitSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Выберите домашний выход",
    ),
    "residentialExplanation": MessageLookupByLibrary.simpleMessage(
      "Прокси-трафик по умолчанию использует выбранный домашний выход; прямой трафик следует подписке. Активный обход для больших загрузок указан ниже. Для отдельных адресов сервер может использовать другой выход.",
    ),
    "residentialFollowSelected": MessageLookupByLibrary.simpleMessage(
      "ИИ и прокси используют выбранный домашний выход",
    ),
    "residentialLoadingCatalog": MessageLookupByLibrary.simpleMessage(
      "Загрузка домашних линий…",
    ),
    "residentialLoadingCatalogDesc": MessageLookupByLibrary.simpleMessage(
      "Загрузка доступных линий из подписки.",
    ),
    "residentialManageSubscription": MessageLookupByLibrary.simpleMessage(
      "Управлять подпиской",
    ),
    "residentialMissing": MessageLookupByLibrary.simpleMessage(
      "Выбранного домашнего выхода больше нет в этой подписке.",
    ),
    "residentialMissingDesc": MessageLookupByLibrary.simpleMessage(
      "Проксируемый трафик блокируется, пока вы не выберете другой выход. Прямой трафик материкового Китая не меняется.",
    ),
    "residentialNoPlan": MessageLookupByLibrary.simpleMessage(
      "Нет доступных домашних линий",
    ),
    "residentialNoPlanDesc": MessageLookupByLibrary.simpleMessage(
      "В этой подписке сейчас нет доступного домашнего выхода. Продолжайте использовать политику подписки или проверьте панель подписки.",
    ),
    "residentialNoticeBody": m153,
    "residentialNoticeChange": MessageLookupByLibrary.simpleMessage(
      "Выбрать другую",
    ),
    "residentialNoticeRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "residentialNoticeTitle": MessageLookupByLibrary.simpleMessage(
      "Домашняя линия временно недоступна",
    ),
    "residentialOutbound": MessageLookupByLibrary.simpleMessage(
      "Домашний выход",
    ),
    "residentialPageExplanation": MessageLookupByLibrary.simpleMessage(
      "После переключения группы, которым нужен прокси, сразу выходят через выбранную домашнюю линию, а соединения ненадолго переустанавливаются; трафик материкового Китая и прямой трафик по-прежнему следуют подписке. Некоторые адреса могут использовать резервный выход на стороне сервера.",
    ),
    "residentialPending": MessageLookupByLibrary.simpleMessage(
      "Переключение линии. Подождите.",
    ),
    "residentialResetFailed": MessageLookupByLibrary.simpleMessage(
      "Новый выход активен, но существующие подключения не удалось закрыть. До переподключения они могут использовать прежний выход.",
    ),
    "residentialRouteNote": MessageLookupByLibrary.simpleMessage(
      "Карточка IP показывает выход только для текущей цели проверки, а не единый выход для всех сайтов.",
    ),
    "residentialSelected": MessageLookupByLibrary.simpleMessage("Выбран"),
    "residentialSubscriptionPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика подписки",
    ),
    "residentialTitle": MessageLookupByLibrary.simpleMessage("Домашний выход"),
    "residentialUnavailable": MessageLookupByLibrary.simpleMessage(
      "Недоступен",
    ),
    "residentialUseExit": m154,
    "residentialUseSubscription": MessageLookupByLibrary.simpleMessage(
      "Использовать политику подписки",
    ),
    "residentialUsingSubscription": MessageLookupByLibrary.simpleMessage(
      "Домашний выход не выбран. Проксируемый трафик идёт по политике подписки.",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления должен быть больше 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ресурсы"),
    "respectRules": MessageLookupByLibrary.simpleMessage("Соблюдать правила"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "«Соблюдать правила» направляет DNS-соединения по правилам; нужен Proxy Server Nameserver.",
    ),
    "response": MessageLookupByLibrary.simpleMessage("Ответ"),
    "responseBody": MessageLookupByLibrary.simpleMessage("Тело ответа"),
    "responseCode": MessageLookupByLibrary.simpleMessage("Код ответа"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage("Заголовки ответа"),
    "restart": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Вы уверены, что хотите перезапустить ядро?",
    ),
    "restartService": MessageLookupByLibrary.simpleMessage(
      "Перезапустить службу",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage(
      "Восстановить все данные",
    ),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage(
      "Восстановить только профили",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage(
      "Стратегия восстановления",
    ),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage(
      "Совместимость",
    ),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage(
      "Перезапись",
    ),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Восстановление выполнено",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Результат"),
    "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Адреса маршрутов"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Исключённые адреса маршрутов",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Метка маршрутизации"),
    "routingResourcesDesktop": MessageLookupByLibrary.simpleMessage(
      "Ресурсы маршрутизации",
    ),
    "routingResourcesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Определяет, какие сайты идут через прокси, а какие подключаются напрямую.",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("Русский"),
    "rule": MessageLookupByLibrary.simpleMessage("Правило"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Логическое правило AND",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить полный домен",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить ключевое слово в домене",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по регулярному выражению домена",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить суффикс домена",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставление по маске; поддерживаются только * и ?",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить метку DSCP (только для входящих tproxy UDP)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон портов назначения",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить код страны IP-адреса",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить домены из Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить имя входящего подключения",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить входящий порт",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить тип входящего подключения",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить имя пользователя входящего подключения; несколько имён разделяются /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить ASN, которой принадлежит IP",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон IP-адресов; IP-CIDR6 — просто псевдоним",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон IP-адресов",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон суффиксов IP",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставляет все запросы, условия не нужны",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить TCP или UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Логическое правило NOT",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage(
      "Логическое правило OR",
    ),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по имени процесса; на Android соответствует имени пакета",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по регулярному выражению имени процесса; на Android соответствует имени пакета",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по маске имени процесса; поддерживаются только * и ?",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по полному пути процесса",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по регулярному выражению пути процесса",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить по маске пути процесса; поддерживаются только * и ?",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить имя повторного сопоставления; несколько имён разделяются /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Ссылка на набор правил; требуется настроить rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить код страны IP источника",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить ASN IP источника",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон IP-адресов источника",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон суффиксов IP источника",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить диапазон портов источника",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Переход к подправилу; обратите внимание на скобки",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Сопоставить Linux USER ID",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("Правило пусто"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "Правила должны быть YAML-списком, по одному правилу в элементе, например - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent напрямую",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Блокировать DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Защита от петли прокси",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage(
      "Блокировать QUIC",
    ),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage(
      "Блокировать STUN",
    ),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "Локальная сеть напрямую",
    ),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple и Microsoft напрямую",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Набор правил"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "В наборе правил нет пригодных записей",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Не удаётся прочитать этот файл mrs",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "Набор правил смешивает домены и диапазоны IP, поэтому его тип не определить",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "Правило должно начинаться с поддерживаемого типа, например DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Правила"),
    "rulesCount": m155,
    "runTime": MessageLookupByLibrary.simpleMessage("Время работы"),
    "running": MessageLookupByLibrary.simpleMessage("Работает"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Конфигурация выполнения",
    ),
    "safeMode": MessageLookupByLibrary.simpleMessage("Безопасный режим"),
    "safeModeAppTitle": m156,
    "saturation": MessageLookupByLibrary.simpleMessage("Насыщенность"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveCurrentLook": MessageLookupByLibrary.simpleMessage(
      "Сохранить как мою тему",
    ),
    "saveLookFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить этот вид. Попробуйте ещё раз.",
    ),
    "scanBindQr": MessageLookupByLibrary.simpleMessage("Привязать по QR-коду"),
    "scene": MessageLookupByLibrary.simpleMessage("Сценарий"),
    "sceneAi": MessageLookupByLibrary.simpleMessage("AI"),
    "sceneAiNote": MessageLookupByLibrary.simpleMessage(
      "Сервисы ИИ используют маршруты режима ИИ; трафик в материковый Китай идёт напрямую",
    ),
    "sceneDaily": MessageLookupByLibrary.simpleMessage("Обычный"),
    "sceneDailyBypass": MessageLookupByLibrary.simpleMessage(
      "Большой трафик автоматически обходит домашний канал; трафик в материковый Китай идёт напрямую",
    ),
    "sceneDailyNote": MessageLookupByLibrary.simpleMessage(
      "Трафик в материковый Китай идёт напрямую",
    ),
    "sceneSuspended": MessageLookupByLibrary.simpleMessage(
      "Сценарии приостановлены в домашнем режиме",
    ),
    "sceneUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сценарии недоступны",
    ),
    "sceneUnavailableDesc": MessageLookupByLibrary.simpleMessage(
      "В этой подписке пока нет групп сценариев. Обратитесь в поддержку или настройте маршрутизацию на странице прокси.",
    ),
    "sceneUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Не все правила удалось переключить",
    ),
    "sceneWatch": MessageLookupByLibrary.simpleMessage("Видео"),
    "sceneWatchNote": MessageLookupByLibrary.simpleMessage(
      "Стриминг использует маршруты режима просмотра; трафик в материковый Китай идёт напрямую",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Режим скрипта: переписывает весь профиль скриптом расширения",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Прокрутить к выбранному",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "seconds": MessageLookupByLibrary.simpleMessage("секунд"),
    "secondsCount": m157,
    "secretKey": MessageLookupByLibrary.simpleMessage("Ключ"),
    "sectionsInEffect": m158,
    "select": MessageLookupByLibrary.simpleMessage("Выбрать"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать всё"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Выберите набор правил",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Выберите стратегию распределения",
    ),
    "selectionConfirming": MessageLookupByLibrary.simpleMessage(
      "Проверка выхода…",
    ),
    "selectionGroupOverridden": MessageLookupByLibrary.simpleMessage(
      "Автоматическая группа выбрала другой узел. Выберите узел вручную, чтобы закрепить его.",
    ),
    "selectionNotCaptured": MessageLookupByLibrary.simpleMessage(
      "Трафик устройства пока не перехватывается. Включите системный прокси или виртуальный адаптер ниже.",
    ),
    "selectionRecheck": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "selectionResidentialLocked": MessageLookupByLibrary.simpleMessage(
      "Домашняя линия управляет прокси-трафиком. Смените её в карточке или вернитесь к маршрутизации подписки.",
    ),
    "selectionUnknown": MessageLookupByLibrary.simpleMessage(
      "Выход отличается от выбранного. Причину подтвердить не удалось. Повторите проверку.",
    ),
    "selectionUnknownPending": MessageLookupByLibrary.simpleMessage(
      "Выход отличается от выбранного. Проверяем причину…",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Отправить"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage(
      "Отправить с телефона",
    ),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Импортировать ссылку с телефона?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Это устройство не подключено к локальной сети",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Ссылка на подписку или ссылка на прокси",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Отправлено. Подтвердите импорт на другом устройстве.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Отправить ссылку в 天机云",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Чтобы получить ссылку с телефона, 天机云 нужно разрешение «Устройства поблизости» для доступа к локальной сети. Включите его в настройках приложения.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте код камерой телефона и вставьте ссылку на открывшейся странице. Оба устройства должны быть в одной сети.",
    ),
    "server": MessageLookupByLibrary.simpleMessage("Сервер"),
    "service": MessageLookupByLibrary.simpleMessage("Служба"),
    "serviceAbnormalCount": m159,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage("Все доступны"),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Доступен"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Проверить все"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("Скоро появится"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "Недопустимый провайдер",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("Ошибка проверки"),
    "serviceManage": MessageLookupByLibrary.simpleMessage(
      "Элементы проверки ИИ",
    ),
    "serviceMemory": MessageLookupByLibrary.simpleMessage("Память службы"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Только оригиналы",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Не проверено"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Доступ ограничен",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Показан на панели",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("Состояние службы"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Недоступен"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Регион не поддерживается",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("параметры"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "settingsCount": m160,
    "shareLinkUnreadable": m161,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать прокси из ссылок",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте в 天机云 на другом устройстве, чтобы импортировать этот профиль.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Показать"),
    "showLess": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "showMore": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Кнопка остановки в уведомлении",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Показать пароль"),
    "sidebar": MessageLookupByLibrary.simpleMessage("Боковая панель"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Тихий запуск"),
    "singleImport": MessageLookupByLibrary.simpleMessage("По одному"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Здесь укажите одну ссылку, несколько можно задать в быстром редактировании списка",
    ),
    "singleValueTip": m162,
    "siteRulesAddDomain": MessageLookupByLibrary.simpleMessage(
      "Добавить домен",
    ),
    "siteRulesConflict": MessageLookupByLibrary.simpleMessage(
      "Правила изменились в другом месте. Данные обновлены.",
    ),
    "siteRulesDelete": MessageLookupByLibrary.simpleMessage("Удалить правило"),
    "siteRulesDomainLabel": MessageLookupByLibrary.simpleMessage("Домен"),
    "siteRulesDuplicate": MessageLookupByLibrary.simpleMessage(
      "Для этого сайта уже есть правило.",
    ),
    "siteRulesEnabled": MessageLookupByLibrary.simpleMessage(
      "Правило включено",
    ),
    "siteRulesInvalidDomain": MessageLookupByLibrary.simpleMessage(
      "Введите корректное доменное имя.",
    ),
    "siteRulesNoTargets": MessageLookupByLibrary.simpleMessage(
      "Сервер не вернул доступные выходы.",
    ),
    "siteRulesNotBound": MessageLookupByLibrary.simpleMessage(
      "Привяжите устройство, чтобы управлять правилами сайтов.",
    ),
    "siteRulesNotEligible": MessageLookupByLibrary.simpleMessage(
      "Ваш тариф не поддерживает правила сайтов.",
    ),
    "siteRulesObject": MessageLookupByLibrary.simpleMessage("Сайт или сервис"),
    "siteRulesOffline": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить правила сайтов. Проверьте подключение и повторите попытку.",
    ),
    "siteRulesProtected": MessageLookupByLibrary.simpleMessage(
      "Этот домен защищён, для него нельзя настроить маршрутизацию.",
    ),
    "siteRulesRefresh": MessageLookupByLibrary.simpleMessage("Повторить"),
    "siteRulesRequestFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось выполнить запрос.",
    ),
    "siteRulesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить правила сайтов",
    ),
    "siteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Правила сохранены. Обновление подписки…",
    ),
    "siteRulesSaving": MessageLookupByLibrary.simpleMessage(
      "Сохранение правил сайтов…",
    ),
    "siteRulesSubscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Правила сохранены, но подписку обновить не удалось. Повторите попытку или обновите её позже вручную.",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Размер"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Пропускать проверку сертификата",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Пропускаемые домены"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Пропускаемые адреса назначения",
    ),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "Пропускать проверку сертификата сервера",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Пропускаемые адреса источника",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Сдвиг"),
    "sliders": MessageLookupByLibrary.simpleMessage("Ползунки"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Протоколы"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Сниффер"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Порт SOCKS"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Мягкий"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Специальный прокси"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Специальные правила"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Спектр"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage(
      "Статистика скорости",
    ),
    "splitStrategy": MessageLookupByLibrary.simpleMessage(
      "Стратегия распределения",
    ),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Стратегия распределения не может быть пустой",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("Список SSID пуст"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Трассировка стека"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандартный"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Стандартный режим: добавляет правила поверх профиля",
    ),
    "start": MessageLookupByLibrary.simpleMessage("Старт"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("С нуля"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Запуск и фоновая работа",
    ),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "При отключённом DNS используется системный DNS.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Стоп"),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "Остановить загрузку обновления?",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Стратегия"),
    "strictRoute": MessageLookupByLibrary.simpleMessage(
      "Строгая маршрутизация",
    ),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Строгая маршрутизация не даёт трафику вроде DNS обходить виртуальный адаптер, а при выключенном IPv6 блокирует IPv6-соединения этого устройства.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "subscriptionAllEntriesFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить подписку: сейчас недоступен ни один из входов линии",
    ),
    "subscriptionDetails": MessageLookupByLibrary.simpleMessage("Подробнее"),
    "subscriptionExpiryNoticeBody": m163,
    "subscriptionExpiryNoticeTitle": m164,
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Информация о подписке",
    ),
    "subscriptionLink": MessageLookupByLibrary.simpleMessage("Ссылка подписки"),
    "subscriptionUserAgent": MessageLookupByLibrary.simpleMessage(
      "User-Agent подписки",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Введите пароль для sudo",
    ),
    "suspended": MessageLookupByLibrary.simpleMessage("Приостановлено…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Сменить профиль"),
    "switchProfileShort": MessageLookupByLibrary.simpleMessage("Переключить"),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизация"),
    "system": MessageLookupByLibrary.simpleMessage("Система"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Системные приложения"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemService": MessageLookupByLibrary.simpleMessage("Системная служба"),
    "systemServiceAbnormal": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "systemServiceDescription": MessageLookupByLibrary.simpleMessage(
      "Работает с правами администратора и настраивает или восстанавливает виртуальный адаптер, маршруты и системный прокси.",
    ),
    "systemServiceInstall": MessageLookupByLibrary.simpleMessage("Установить"),
    "systemServiceNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Не установлена",
    ),
    "systemServiceRefresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "systemServiceRepair": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "systemServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Установлена и запущена",
    ),
    "systemServiceRunningShort": MessageLookupByLibrary.simpleMessage(
      "Работает",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладки"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("Анимация вкладок"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Нажмите на значок, чтобы повторить",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы разрешить",
    ),
    "target": MessageLookupByLibrary.simpleMessage("Цель"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("Параллельный TCP"),
    "testInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал тестирования",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL для теста"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage(
      "Тестировать при использовании",
    ),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштаб текста"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Так будет выглядеть текст в приложении",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Цвет темы"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "themePresetAurora": MessageLookupByLibrary.simpleMessage("Сияние"),
    "themePresetDefault": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "themePresetMidnight": MessageLookupByLibrary.simpleMessage("Полночь"),
    "themePresetMinimal": MessageLookupByLibrary.simpleMessage("Минимализм"),
    "themePresetWarmGold": MessageLookupByLibrary.simpleMessage(
      "Тёплое золото",
    ),
    "themePresets": MessageLookupByLibrary.simpleMessage("Темы"),
    "tianjiBackupLineActive": MessageLookupByLibrary.simpleMessage(
      "Backup IP line",
    ),
    "tianjiCurrentLine": MessageLookupByLibrary.simpleMessage("Текущая линия"),
    "tianjiLineIp": m165,
    "tianjiLineRegular": MessageLookupByLibrary.simpleMessage("Обычная линия"),
    "tianjiLineTitle": MessageLookupByLibrary.simpleMessage("Линия"),
    "tianjiSubscriptionOnly": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются только подписки TianjiCloud",
    ),
    "tianjiSubscriptionUpdateInterval": m166,
    "tianjiSwitchBackAction": MessageLookupByLibrary.simpleMessage(
      "Switch back",
    ),
    "tianjiSwitchToRegularLine": MessageLookupByLibrary.simpleMessage(
      "Вернуться на обычную линию",
    ),
    "tight": MessageLookupByLibrary.simpleMessage("Плотный"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage(
      "Время до первого байта",
    ),
    "timeout": MessageLookupByLibrary.simpleMessage("Тайм-аут"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Тонированный"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Допуск"),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "torch": MessageLookupByLibrary.simpleMessage("Фонарик"),
    "total": MessageLookupByLibrary.simpleMessage("Всего"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Загружено"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Общий трафик"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Отдано"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Порт TProxy"),
    "traffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trafficMainlandThisMonth": MessageLookupByLibrary.simpleMessage(
      "Напрямую в Китай за месяц",
    ),
    "trafficOtherDirect": MessageLookupByLibrary.simpleMessage(
      "Напрямую (регион не подтверждён)",
    ),
    "trafficPeak": m167,
    "trafficSavedThisMonth": MessageLookupByLibrary.simpleMessage(
      "Сэкономлено за месяц",
    ),
    "trafficStats": MessageLookupByLibrary.simpleMessage("Статистика трафика"),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Прямой трафик материкового Китая, трафик VPN и сэкономленный прокси-трафик за этот месяц на этом устройстве.",
    ),
    "trafficStatsScope": MessageLookupByLibrary.simpleMessage(
      "Только этот устройство, за этот месяц. Учитывается трафик, перехваченный приложением.",
    ),
    "trafficTotal": m168,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Статистика трафика"),
    "transport": MessageLookupByLibrary.simpleMessage("Транспорт"),
    "transportHeaders": m169,
    "trayCopyProxyCommand": MessageLookupByLibrary.simpleMessage(
      "Скопировать команду прокси для терминала",
    ),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage("Отключиться"),
    "trayLaunchAtLogin": MessageLookupByLibrary.simpleMessage(
      "Автозапуск при входе",
    ),
    "trayNotConnected": MessageLookupByLibrary.simpleMessage("Не подключено"),
    "trayOpenApp": MessageLookupByLibrary.simpleMessage(
      "Открыть Tianji Cloud…",
    ),
    "trayPreferences": MessageLookupByLibrary.simpleMessage("Настройки"),
    "trayShowMainWindow": MessageLookupByLibrary.simpleMessage(
      "Показать главное окно",
    ),
    "trayTun": MessageLookupByLibrary.simpleMessage("Виртуальный адаптер"),
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Доверять сертификату",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Виртуальный адаптер"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось получить права для виртуального адаптера, поэтому он выключен.",
    ),
    "tunAuthorizationFallback": MessageLookupByLibrary.simpleMessage(
      "До получения разрешения для виртуального адаптера используется системный прокси.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "Виртуальный адаптер работает только в режиме администратора.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Добавленные здесь параметры заменяют настройки виртуального адаптера всех профилей; остальные остаются такими, как в профиле. Параметры, добавленные в самом пользовательском профиле, имеют приоритет.",
    ),
    "tunParams": MessageLookupByLibrary.simpleMessage(
      "Параметры виртуального адаптера",
    ),
    "tunStartFailedFallback": MessageLookupByLibrary.simpleMessage(
      "Виртуальный сетевой адаптер не запустился, поэтому временно используется системный прокси.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Выключить"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Включить"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage(
      "Режим ретрансляции UDP",
    ),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("Тайм-аут UDP"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Тайм-аут UDP задаётся в секундах и действует только со стеками gvisor, system и mixed.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Максимум"),
    "unbindDevice": MessageLookupByLibrary.simpleMessage("Отвязать устройство"),
    "unbindDeviceConfirm": MessageLookupByLibrary.simpleMessage(
      "Отвязать это устройство? Локальный ключ и кэш подписки будут удалены.",
    ),
    "unbindDeviceDesc": MessageLookupByLibrary.simpleMessage(
      "Отвязать устройство и удалить локальный ключ и кэш подписки",
    ),
    "unbindDeviceSuccess": MessageLookupByLibrary.simpleMessage(
      "Устройство отвязано",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Единая задержка"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Не учитывать время рукопожатия в задержке",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Неизвестная сетевая ошибка",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Свернуть в окно"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без названия"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("Открепить окно"),
    "unreadableProfileRows": m170,
    "update": MessageLookupByLibrary.simpleMessage("Обновить"),
    "updateAll": MessageLookupByLibrary.simpleMessage("Обновить все"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить обновление.",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "Загрузка обновления началась. Следите за ходом на главной странице.",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "Тест загрузки обновления",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage("Не удалось обновить"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось установить обновление. Его можно скачать на странице релиза.",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить загруженное обновление.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("Обновление готово"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "The update has downloaded. Tap to install it. The connection will briefly drop during installation.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "天机云 закроется для установки обновления и снова откроется после завершения.",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Отдача"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("Скорость отдачи"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("Перезапись URL"),
    "urlTip": m171,
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системный hosts",
    ),
    "usedShort": MessageLookupByLibrary.simpleMessage("использовано"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage(
      "Использованный трафик",
    ),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("Имя пользователя"),
    "validUntil": m172,
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "view": MessageLookupByLibrary.simpleMessage("Просмотр"),
    "viewAll": MessageLookupByLibrary.simpleMessage("Показать всё"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("Виртуальный IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Яркий"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "Настройки VPN изменены. Нажмите, чтобы перезапустить",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "Разрешение на VPN не выдано, поэтому VPN не запущен. Постоянная VPN, заданная для другого приложения, тоже мешает запуску.",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось запустить службу VPN.",
    ),
    "vpnTraffic": MessageLookupByLibrary.simpleMessage("VPN"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройка WebDAV",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage(
      "Режим белого списка",
    ),
    "writeToSystem": MessageLookupByLibrary.simpleMessage(
      "Записывать в систему",
    ),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "«Записывать в систему» также устанавливает системные часы; Android это игнорирует.",
    ),
    "yearsAgo": m173,
    "yearsAgoShort": m174,
    "yes": MessageLookupByLibrary.simpleMessage("Да"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Упрощённый китайский"),
    "zzAutoUpdateHours": m175,
    "zzAutoUpdateIntervalLabel": m176,
    "zzExpiryDate": m177,
    "zzProfileBasedOnOverrides": m178,
    "zzProfileExpiredDays": m179,
    "zzProfileImportHint": m180,
    "zzProfileImportedOn": m181,
    "zzQuickClipboard": MessageLookupByLibrary.simpleMessage("Буфер обмена"),
    "zzQuickLocalFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "zzQuickScan": MessageLookupByLibrary.simpleMessage("Сканировать"),
    "zzRemaining": MessageLookupByLibrary.simpleMessage("Осталось"),
    "zzRemainingDayUnit": MessageLookupByLibrary.simpleMessage("дн."),
    "zzRenewUpgradeShort": MessageLookupByLibrary.simpleMessage(
      "Продлить / улучшить",
    ),
    "zzTotalQuota": m182,
    "zzzAppRulesPendingSync": m183,
  };
}
