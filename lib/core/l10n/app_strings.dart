import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supported display languages.
/// Change [defaultLanguage] below to switch the app's default language.
enum AppLanguage { taglish, english }

const AppLanguage defaultLanguage = AppLanguage.taglish;

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => defaultLanguage;

  void setLanguage(AppLanguage lang) => state = lang;

  void toggle() {
    state = state == AppLanguage.taglish
        ? AppLanguage.english
        : AppLanguage.taglish;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(languageProvider);
  return AppStrings(lang);
});

/// Plain, everyday words for elderly and non-technical users.
/// Every label is centralized here so text can be adjusted in one place.
class AppStrings {
  final AppLanguage language;

  const AppStrings(this.language);

  bool get _isTaglish => language == AppLanguage.taglish;

  // Navigation Tabs (max 4)
  String get tabOrders => _isTaglish ? 'Order' : 'Orders';
  String get tabMenu => 'Menu';
  String get tabInventory => _isTaglish ? 'Stock' : 'Inventory';
  String get tabSummary => _isTaglish ? 'Kita' : 'Summary';

  // POS Screen
  String get posTitle => _isTaglish ? 'Kumuha ng Order' : 'Take Order';
  String get pastOrdersButton =>
      _isTaglish ? 'Mga Natapos' : 'Past Orders';
  String get allCategory => _isTaglish ? 'Lahat' : 'All';
  String get currentOrderTitle =>
      _isTaglish ? 'Kasalukuyang Order' : 'Current Order';
  String get emptyOrderTitle =>
      _isTaglish ? 'Wala pang laman ang order.' : 'No items in order yet.';
  String get emptyOrderHint => _isTaglish
      ? 'Pindutin ang pagkain sa kaliwa para idagdag.'
      : 'Tap a meal to add it to the order.';
  String get outOfStockBadge => _isTaglish ? 'Ubos na' : 'Out of Stock';
  String get clearOrder => _isTaglish ? 'Burahin Lahat' : 'Clear Order';
  String get completeOrder => _isTaglish ? 'Tapos na' : 'Complete Order';
  String get viewOrder => _isTaglish ? 'Tingnan ang Order' : 'View Order';
  String get totalLabel => 'Total';
  String get subtotalLabel => 'Subtotal';
  String itemsCount(int count) =>
      count == 1 ? '1 item' : '$count items';

  // Confirmations & Feedback
  String addedMealFeedback(String mealName) =>
      _isTaglish ? 'Nadagdag: 1 $mealName' : 'Added 1 $mealName';
  String cannotAddOutOfStock(String mealName) => _isTaglish
      ? 'Ubos na ang $mealName.'
      : '$mealName is out of stock.';
  String notEnoughStockFeedback(String mealName) => _isTaglish
      ? 'Kulang na ang stock para sa isa pang $mealName.'
      : 'Not enough ingredients left for another $mealName.';
  String get clearOrderConfirmTitle =>
      _isTaglish ? 'Burahin ang buong order?' : 'Clear the whole order?';
  String get clearOrderConfirmBody => _isTaglish
      ? 'Mawawala lahat ng nakalista sa order na ito.'
      : 'All items in this current order will be removed.';
  String get yesButton => _isTaglish ? 'Oo' : 'Yes';
  String get noButton => _isTaglish ? 'Hindi' : 'No';
  String get cancelButton => _isTaglish ? 'Kanselahin' : 'Cancel';
  String get closeButton => _isTaglish ? 'Isara' : 'Close';

  // Payment / Change Calculator Sheet
  String get paymentSheetTitle =>
      _isTaglish ? 'Bayad at Sukli' : 'Payment & Change';
  String get amountDueLabel => _isTaglish ? 'Babayaran' : 'Amount Due';
  String get amountReceivedLabel =>
      _isTaglish ? 'Binayad na Pera' : 'Amount Received';
  String get changeLabel => _isTaglish ? 'Sukli' : 'Change';
  String get exactAmountButton => _isTaglish ? 'Sakto' : 'Exact Amount';
  String get clearAmountButton => _isTaglish ? 'Bura' : 'Clear';
  String get backspaceButton => _isTaglish ? 'Bawas' : 'Back';
  String get confirmAndSaveOrder =>
      _isTaglish ? 'I-save ang Order' : 'Confirm & Save';
  String get insufficientCashHint => _isTaglish
      ? 'Kulang pa ang bayad'
      : 'Amount received is less than total';

  String orderCompletedTitle(String totalFormatted) => _isTaglish
      ? 'Nai-save ang order! Total: $totalFormatted'
      : 'Order saved! Total: $totalFormatted';
  String orderCompletedWithChange(
    String totalFormatted,
    String changeFormatted,
  ) =>
      _isTaglish
          ? 'Tapos na! Total: $totalFormatted • Sukli: $changeFormatted'
          : 'Done! Total: $totalFormatted • Change: $changeFormatted';

  // Placeholder titles for upcoming steps
  String comingSoonTitle(String section) =>
      _isTaglish ? '$section — Susunod na gagawin' : '$section — Coming next';
}
