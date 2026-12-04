import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const String workerUrl =
    'https://afghani-exchange-api.abdullah-alingari.workers.dev/api/rates';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('AdMob initialization error: $e');
  }

  runApp(const AfghaniExchangeApp());
}

const Map<String, String> flags = {
  'AFN': '🇦🇫', 'USD': '🇺🇸', 'EUR': '🇪🇺', 'GBP': '🇬🇧',
  'PKR': '🇵🇰', 'INR': '🇮🇳', 'IRR': '🇮🇷', 'IRT': '🇮🇷',
  'CNY': '🇨🇳', 'CNH': '🇨🇳', 'TRY': '🇹🇷', 'AED': '🇦🇪',
  'SAR': '🇸🇦', 'QAR': '🇶🇦', 'KWD': '🇰🇼', 'CAD': '🇨🇦',
  'AUD': '🇦🇺', 'JPY': '🇯🇵', 'CHF': '🇨🇭', 'RUB': '🇷🇺',
  'SEK': '🇸🇪', 'NOK': '🇳🇴', 'DKK': '🇩🇰', 'NZD': '🇳🇿',
  'SGD': '🇸🇬', 'MYR': '🇲🇾', 'THB': '🇹🇭', 'BDT': '🇧🇩',
  'LKR': '🇱🇰', 'NPR': '🇳🇵', 'IQD': '🇮🇶', 'OMR': '🇴🇲',
  'BHD': '🇧🇭', 'EGP': '🇪🇬', 'ZAR': '🇿🇦', 'BRL': '🇧🇷',
  'KRW': '🇰🇷', 'HKD': '🇭🇰', 'PLN': '🇵🇱', 'CZK': '🇨🇿',
  'HUF': '🇭🇺', 'UAH': '🇺🇦', 'GEL': '🇬🇪', 'AZN': '🇦🇿',
  'KZT': '🇰🇿', 'UZS': '🇺🇿', 'TJS': '🇹🇯', 'TMT': '🇹🇲',
};

const Map<String, Map<String, String>> translations = {
  'ps': {
    'appName': 'افغان اسعار',
    'markets': 'بازارونه',
    'world': 'نړیوال اسعار',
    'history': 'تاریخچه',
    'developer': 'د جوړوونکي په اړه',
    'bank': 'د افغانستان بانک',
    'sarai': 'سرای شهزاده',
    'khorasan': 'خراسان مارکېټ',
    'kandahar': 'کندهار',
    'nangarhar': 'ننګرهار',
    'buy': 'اخیستل',
    'sell': 'پلورل',
    'currency': 'اسعار',
    'refresh': 'تازه کول',
    'lastUpdate': 'وروستی تازه کېدل',
    'loading': 'مهرباني وکړئ، انتظار وکړئ...',
    'error': 'د معلوماتو په ترلاسه کولو کې ستونزه راغله',
    'noData': 'اوس مهال معلومات نشته',
    'darkMode': 'تیاره بڼه',
    'language': 'ژبه',
    'settings': 'تنظیمات',
    'converter': 'د اسعارو تبدیل',
    'amount': 'اندازه',
    'from': 'له',
    'to': 'ته',
    'convert': 'تبدیل',
    'clearHistory': 'تاریخچه پاکول',
    'noHistory': 'تر اوسه تاریخچه نشته',
    'developerName': 'عبدالله ایمن',
    'changePhoto': 'عکس بدلول',
    'choosePhoto': 'له ګالري څخه عکس وټاکئ',
    'cancel': 'لغوه',
    'save': 'ساتل',
    'worldRates': 'نړیوال نرخونه',
    'marketRates': 'د بازار نرخونه',
    'unit': 'واحد',
    'transferBuy': 'حواله اخیستل',
    'transferSell': 'حواله پلورل',
    'updated': 'تازه شو',
    'failed': 'تازه کول ناکام شول',
  },
  'fa': {
    'appName': 'افغان اسعار',
    'markets': 'بازارها',
    'world': 'ارزهای جهانی',
    'history': 'تاریخچه',
    'developer': 'درباره سازنده',
    'bank': 'بانک افغانستان',
    'sarai': 'سرای شهزاده',
    'khorasan': 'مارکیت خراسان',
    'kandahar': 'قندهار',
    'nangarhar': 'ننگرهار',
    'buy': 'خرید',
    'sell': 'فروش',
    'currency': 'ارز',
    'refresh': 'تازه‌سازی',
    'lastUpdate': 'آخرین به‌روزرسانی',
    'loading': 'لطفاً منتظر باشید...',
    'error': 'در دریافت اطلاعات مشکل به وجود آمد',
    'noData': 'در حال حاضر اطلاعات موجود نیست',
    'darkMode': 'حالت تاریک',
    'language': 'زبان',
    'settings': 'تنظیمات',
    'converter': 'تبدیل ارز',
    'amount': 'مقدار',
    'from': 'از',
    'to': 'به',
    'convert': 'تبدیل',
    'clearHistory': 'پاک کردن تاریخچه',
    'noHistory': 'هنوز تاریخچه‌ای وجود ندارد',
    'developerName': 'عبدالله ایمن',
    'changePhoto': 'تغییر عکس',
    'choosePhoto': 'انتخاب عکس از گالری',
    'cancel': 'لغو',
    'save': 'ذخیره',
    'worldRates': 'نرخ‌های جهانی',
    'marketRates': 'نرخ‌های بازار',
    'unit': 'واحد',
    'transferBuy': 'خرید حواله',
    'transferSell': 'فروش حواله',
    'updated': 'به‌روزرسانی شد',
    'failed': 'به‌روزرسانی ناموفق بود',
  },
  'en': {
    'appName': 'Afghani Exchange',
    'markets': 'Markets',
    'world': 'World',
    'history': 'History',
    'developer': 'Developer',
    'bank': 'Da Afghanistan Bank',
    'sarai': 'Sarai Shahzada',
    'khorasan': 'Khorasan Market',
    'kandahar': 'Kandahar',
    'nangarhar': 'Nangarhar',
    'buy': 'Buy',
    'sell': 'Sell',
    'currency': 'Currency',
    'refresh': 'Refresh',
    'lastUpdate': 'Last updated',
    'loading': 'Please wait...',
    'error': 'Could not load information',
    'noData': 'No information available',
    'darkMode': 'Dark mode',
    'language': 'Language',
    'settings': 'Settings',
    'converter': 'Currency converter',
    'amount': 'Amount',
    'from': 'From',
    'to': 'To',
    'convert': 'Convert',
    'clearHistory': 'Clear history',
    'noHistory': 'No history yet',
    'developerName': 'Abdullah Eman',
    'changePhoto': 'Change photo',
    'choosePhoto': 'Choose photo from gallery',
    'cancel': 'Cancel',
    'save': 'Save',
    'worldRates': 'World rates',
    'marketRates': 'Market rates',
    'unit': 'Unit',
    'transferBuy': 'Transfer buy',
    'transferSell': 'Transfer sell',
    'updated': 'Updated',
    'failed': 'Update failed',
  },
};

String formatRate(dynamic value) {
  final number = double.tryParse(value.toString());
  if (number == null) return value.toString();
  return number >= 100
      ? number.toStringAsFixed(2)
      : number.toStringAsFixed(4);
}

// Google official test banner ad
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? bannerAd;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    loadBanner();
  }

  void loadBanner() {
    final ad = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed: $error');
          ad.dispose();
          if (mounted) {
            setState(() {
              bannerAd = null;
              loaded = false;
            });
          }
        },
      ),
    );

    bannerAd = ad;
    ad.load();
  }

  @override
  void dispose() {
    bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded || bannerAd == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: bannerAd!.size.width.toDouble(),
      height: bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: bannerAd!),
    );
  }
}

class AfghaniExchangeApp extends StatefulWidget {
  const AfghaniExchangeApp({super.key});

  @override
  State<AfghaniExchangeApp> createState() => _AfghaniExchangeAppState();
}

class _AfghaniExchangeAppState extends State<AfghaniExchangeApp> {
  String language = 'ps';
  bool darkMode = false;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        language = prefs.getString('language') ?? 'ps';
        darkMode = prefs.getBool('darkMode') ?? false;
        loaded = true;
      });
    } catch (e) {
      debugPrint('Settings error: $e');
      if (!mounted) return;
      setState(() => loaded = true);
    }
  }

  Future<void> updateLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);
    if (!mounted) return;
    setState(() => language = value);
  }

  Future<void> updateDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    if (!mounted) return;
    setState(() => darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Afghani Exchange',
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087A3D),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF087A3D),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087A3D),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF064E27),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: HomePage(
        language: language,
        darkMode: darkMode,
        onLanguageChanged: updateLanguage,
        onDarkModeChanged: updateDarkMode,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String language;
  final bool darkMode;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<bool> onDarkModeChanged;

  const HomePage({
    super.key,
    required this.language,
    required this.darkMode,
    required this.onLanguageChanged,
    required this.onDarkModeChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedMarket = 'bank';
  Map<String, dynamic> ratesData = {};
  bool loading = true;
  String? errorMessage;
  DateTime? lastUpdate;
  List<Map<String, dynamic>> history = [];
  String? developerPhoto;
  final TextEditingController amountController = TextEditingController();
  String fromCurrency = 'USD';
  String toCurrency = 'AFN';
  double? convertedAmount;

  String t(String key) =>
      translations[widget.language]?[key] ??
      translations['en']![key] ??
      key;

  @override
  void initState() {
    super.initState();
    loadSavedData();
    fetchRates();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedHistory = prefs.getString('history');
      if (!mounted) return;
      setState(() {
        if (savedHistory != null) {
          try {
            history = List<Map<String, dynamic>>.from(
              jsonDecode(savedHistory),
            );
          } catch (_) {
            history = [];
          }
        }
        developerPhoto = prefs.getString('developerPhoto');
      });
    } catch (e) {
      debugPrint('Saved data error: $e');
    }
  }

  Future<void> saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('history', jsonEncode(history));
  }

  Future<void> fetchRates() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await http
          .get(Uri.parse(workerUrl))
          .timeout(const Duration(seconds: 25));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response');
      }

      if (decoded['success'] == false) {
        throw Exception(decoded['error'] ?? 'Request failed');
      }

      final markets = decoded['markets'];
      if (markets is! Map) {
        throw Exception('Markets data not found');
      }

      if (!mounted) return;
      setState(() {
        ratesData = Map<String, dynamic>.from(markets);
        lastUpdate = DateTime.now();
        loading = false;
      });

      await addHistorySnapshot();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> addHistorySnapshot() async {
    final snapshot = {
      'date': DateTime.now().toIso8601String(),
      'markets': ratesData,
    };
    history.insert(0, snapshot);
    if (history.length > 50) {
      history = history.take(50).toList();
    }
    await saveHistory();
  }

  Map<String, dynamic> get currentMarketData {
    final data = ratesData[selectedMarket];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {};
  }

  List<dynamic> get currentRows {
    final rows = currentMarketData['rows'];
    return rows is List ? rows : [];
  }

  String get marketTitle {
    switch (selectedMarket) {
      case 'bank':
        return t('bank');
      case 'sarai':
        return t('sarai');
      case 'khorasan':
        return t('khorasan');
      case 'kandahar':
        return t('kandahar');
      case 'nangarhar':
        return t('nangarhar');
      default:
        return t('markets');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          widget.language == 'en' ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t('appName')),
          actions: [
            IconButton(
              tooltip: t('refresh'),
              onPressed: loading ? null : fetchRates,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: IndexedStack(
          index: selectedIndex,
          children: [
            marketsPage(),
            worldPage(),
            historyPage(),
            developerPage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() => selectedIndex = index);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.currency_exchange),
              label: t('markets'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.public),
              label: t('world'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.history),
              label: t('history'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person),
              label: t('developer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget marketsPage() {
    return RefreshIndicator(
      onRefresh: fetchRates,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          settingsCard(),
          const SizedBox(height: 12),
          marketSelector(),
          const SizedBox(height: 12),
          if (loading && ratesData.isEmpty)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null && ratesData.isEmpty)
            errorCard()
          else if (currentRows.isEmpty)
            emptyCard()
          else
            ratesTable(),
          const SizedBox(height: 18),
          converterCard(),
          const SizedBox(height: 15),
          const Center(child: AdBanner()),
          if (lastUpdate != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${t('lastUpdate')}: ${lastUpdate!.toLocal()}',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget settingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.language),
                const SizedBox(width: 10),
                Expanded(child: Text(t('language'))),
                DropdownButton<String>(
                  value: widget.language,
                  items: const [
                    DropdownMenuItem(value: 'ps', child: Text('پښتو')),
                    DropdownMenuItem(value: 'fa', child: Text('دری')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (value) {
                    if (value != null) widget.onLanguageChanged(value);
                  },
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.dark_mode),
                const SizedBox(width: 10),
                Expanded(child: Text(t('darkMode'))),
                Switch(
                  value: widget.darkMode,
                  onChanged: widget.onDarkModeChanged,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget marketSelector() {
    final markets = [
      ('bank', t('bank')),
      ('sarai', t('sarai')),
      ('khorasan', t('khorasan')),
      ('kandahar', t('kandahar')),
      ('nangarhar', t('nangarhar')),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('marketRates'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: markets.map((market) {
                return ChoiceChip(
                  label: Text(market.$2),
                  selected: selectedMarket == market.$1,
                  onSelected: (_) {
                    setState(() => selectedMarket = market.$1);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget ratesTable() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              marketTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(t('currency'))),
                DataColumn(label: Text(t('buy'))),
                DataColumn(label: Text(t('sell'))),
              ],
              rows: currentRows.map((item) {
                final row = item is Map
                    ? Map<String, dynamic>.from(item)
                    : <String, dynamic>{};
                final label =
                    (row['label'] ?? row['currency'] ?? '').toString();
                final currency = label.split('/').first;
                final flag = flags[currency] ?? '🌍';

                return DataRow(
                  cells: [
                    DataCell(Text('$flag  $label')),
                    DataCell(Text(formatRate(row['buy'] ?? '-'))),
                    DataCell(Text(formatRate(row['sell'] ?? '-'))),
                  ],
                );
              }).toList(),
            ),
          ),
          if (loading)
            const LinearProgressIndicator(minHeight: 2),
          if (currentMarketData['updatedAt'] != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                '${t('lastUpdate')}: ${currentMarketData['updatedAt']}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget errorCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, size: 42),
            const SizedBox(height: 10),
            Text(t('error')),
            const SizedBox(height: 10),
            Text(
              errorMessage ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: fetchRates,
              icon: const Icon(Icons.refresh),
              label: Text(t('refresh')),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.info_outline, size: 40),
              const SizedBox(height: 8),
              Text(t('noData')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: fetchRates,
                icon: const Icon(Icons.refresh),
                label: Text(t('refresh')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget converterCard() {
    final currencies = flags.keys.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('converter'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: t('amount'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.calculate),
              ),
              onChanged: (_) => setState(() => convertedAmount = null),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: fromCurrency,
                    decoration: InputDecoration(
                      labelText: t('from'),
                      border: const OutlineInputBorder(),
                    ),
                    items: currencies.map((code) {
                      return DropdownMenuItem(
                        value: code,
                        child: Text('${flags[code]} $code'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          fromCurrency = value;
                          convertedAmount = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.swap_horiz),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: toCurrency,
                    decoration: InputDecoration(
                      labelText: t('to'),
                      border: const OutlineInputBorder(),
                    ),
                    items: currencies.map((code) {
                      return DropdownMenuItem(
                        value: code,
                        child: Text('${flags[code]} $code'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          toCurrency = value;
                          convertedAmount = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: convertCurrency,
                child: Text(t('convert')),
              ),
            ),
            if (convertedAmount != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${convertedAmount!.toStringAsFixed(4)} $toCurrency',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void convertCurrency() {
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('amount'))),
      );
      return;
    }

    final world = ratesData['world'];
    final rates = world is Map ? world['rates'] : null;
    if (rates is! Map) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('noData'))),
      );
      return;
    }

    final fromRate = double.tryParse(rates[fromCurrency].toString());
    final toRate = double.tryParse(rates[toCurrency].toString());

    if (fromRate == null || toRate == null || fromRate == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('noData'))),
      );
      return;
    }

    setState(() {
      convertedAmount = amount / fromRate * toRate;
    });
  }

  Widget worldPage() {
    final world = ratesData['world'];
    final rates = world is Map ? world['rates'] : null;

    if (loading && ratesData.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (rates is! Map || rates.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.public, size: 48),
            const SizedBox(height: 12),
            Text(t('noData')),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: fetchRates,
              icon: const Icon(Icons.refresh),
              label: Text(t('refresh')),
            ),
          ],
        ),
      );
    }

    final entries = rates.entries.toList()
      ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));

    return RefreshIndicator(
      onRefresh: fetchRates,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.public, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t('worldRates'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: fetchRates,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
          ),
          ...entries.map((entry) {
            return Card(
              child: ListTile(
                leading: Text(
                  flags[entry.key.toString()] ?? '🌍',
                  style: const TextStyle(fontSize: 25),
                ),
                title: Text(entry.key.toString()),
                trailing: Text(
                  formatRate(entry.value),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget historyPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t('history'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: history.isEmpty ? null : clearHistory,
                icon: const Icon(Icons.delete_outline),
                label: Text(t('clearHistory')),
              ),
            ],
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? Center(child: Text(t('noHistory')))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    final date = DateTime.tryParse(
                      item['date']?.toString() ?? '',
                    );
                    final markets = item['markets'];
                    final bank = markets is Map ? markets['bank'] : null;
                    final rows = bank is Map ? bank['rows'] : null;

                    String usd = '-';
                    if (rows is List) {
                      for (final row in rows) {
                        if (row is Map &&
                            row['label'].toString().startsWith('USD')) {
                          usd = formatRate(row['sell'] ?? '-');
                          break;
                        }
                      }
                    }

                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.history),
                        ),
                        title: Text(
                          date?.toLocal().toString() ?? '-',
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: Text('USD: $usd AFN'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('clearHistory')),
        content: Text(t('clearHistory')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t('clearHistory')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => history.clear());
      await saveHistory();
    }
  }

  Widget developerPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 20),
        Center(
          child: GestureDetector(
            onTap: pickDeveloperPhoto,
            child: CircleAvatar(
              radius: 65,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              backgroundImage: developerPhoto != null
                  ? FileImage(File(developerPhoto!))
                  : null,
              child: developerPhoto == null
                  ? const Icon(Icons.person, size: 70)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            t('developerName'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Afghani Exchange',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const Icon(Icons.photo_camera),
            title: Text(t('changePhoto')),
            trailing: const Icon(Icons.chevron_right),
            onTap: pickDeveloperPhoto,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t('appName')),
            subtitle: const Text('Afghani Exchange'),
          ),
        ),
      ],
    );
  }

  Future<void> pickDeveloperPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final savedFile = await File(picked.path).copy(
        '${directory.path}/developer_profile.jpg',
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('developerPhoto', savedFile.path);

      if (!mounted) return;
      setState(() => developerPhoto = savedFile.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}
