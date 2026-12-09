import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supported display languages.
/// Change [defaultLanguage] below to switch the app's default language.
enum AppLanguage { english, taglish }

const AppLanguage defaultLanguage = AppLanguage.english;

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => defaultLanguage;

  void setLanguage(AppLanguage lang) => state = lang;

  void toggle() {
    state = state == AppLanguage.english
        ? AppLanguage.taglish
        : AppLanguage.english;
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

  // Common Actions
  String get yesButton => _isTaglish ? 'Oo' : 'Yes';
  String get noButton => _isTaglish ? 'Hindi' : 'No';
  String get cancelButton => _isTaglish ? 'Kanselahin' : 'Cancel';
  String get closeButton => _isTaglish ? 'Isara' : 'Close';
  String get saveButton => _isTaglish ? 'I-save' : 'Save';
  String get editButton => _isTaglish ? 'Palitan' : 'Edit';
  String get deleteButton => _isTaglish ? 'Tanggalin' : 'Delete';
  String get addButton => _isTaglish ? 'Idagdag' : 'Add';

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

  // Menu Management
  String get menuTitle => _isTaglish ? 'Ayusin ang Menu' : 'Menu';
  String get addMealButton => _isTaglish ? 'Bagong Pagkain' : 'Add Meal';
  String get editMealTitle => _isTaglish ? 'Palitan ang Pagkain' : 'Edit Meal';
  String get mealNameLabel => _isTaglish ? 'Pangalan ng Pagkain' : 'Meal Name';
  String get mealPriceLabel => _isTaglish ? 'Presyo (₱)' : 'Price (₱)';
  String get mealCategoryLabel => _isTaglish ? 'Kategorya' : 'Category';
  String get mealPhotoLabel =>
      _isTaglish ? 'Larawan (Opsyonal)' : 'Photo (Optional)';
  String get noPhotoOption => _isTaglish ? 'Walang Larawan' : 'No Photo';
  String get linkedIngredientsLabel =>
      _isTaglish ? 'Mga Sangkap na Nababawas' : 'Ingredients Used per Order';
  String get addIngredientButton =>
      _isTaglish ? 'Magdagdag ng Sangkap' : 'Add Ingredient';
  String get markOutOfStockLabel =>
      _isTaglish ? 'Markahan na Ubos na' : 'Mark as Out of Stock';
  String get availableLabel => _isTaglish ? 'Mayroon pa' : 'Available';
  String removeMealConfirmTitle(String name) => _isTaglish
      ? 'Tanggalin ang $name sa menu?'
      : 'Remove $name from the menu?';
  String get removeMealConfirmBody => _isTaglish
      ? 'Hindi na ito makikita sa pagkuha ng order.'
      : 'It will no longer appear on the Orders screen.';
  String mealSavedFeedback(String name) =>
      _isTaglish ? 'Nai-save ang $name' : 'Saved $name';
  String mealRemovedFeedback(String name) =>
      _isTaglish ? 'Natanggal ang $name' : 'Removed $name';
  String get invalidMealInput => _isTaglish
      ? 'Ilagay ang pangalan at tamang presyo.'
      : 'Please enter a meal name and valid price.';

  // Inventory Tracking
  String get inventoryTitle => _isTaglish ? 'Imbentaryo / Stock' : 'Inventory';
  String get addInventoryItemButton =>
      _isTaglish ? 'Bagong Stock' : 'Add Item';
  String get addStockButton => _isTaglish ? 'Dagdag' : 'Add Stock';
  String get reduceStockButton => _isTaglish ? 'Bawas' : 'Reduce';
  String get lowStockBadge => _isTaglish ? 'Paubos na' : 'Low Stock';
  String get itemNameLabel => _isTaglish ? 'Pangalan' : 'Item Name';
  String get unitLabel => _isTaglish ? 'Yunit' : 'Unit';
  String get currentQtyLabel => _isTaglish ? 'Dami Ngayon' : 'Current Quantity';
  String get lowStockThresholdLabel =>
      _isTaglish ? 'Babala kapag bumaba sa' : 'Low-Stock Warning At';
  String get costPerUnitLabel =>
      _isTaglish ? 'Puhunan bawat yunit (₱)' : 'Cost per Unit (₱, optional)';
  String get adjustAmountLabel => _isTaglish ? 'Ilan?' : 'How much?';
  String get adjustReasonLabel =>
      _isTaglish ? 'Dahilan (Opsyonal)' : 'Reason (Optional)';
  String get reasonSpoiled => _isTaglish ? 'Nasira / Panis' : 'Spoiled';
  String get reasonRestock => _isTaglish ? 'Bagong Bili' : 'Restocked';
  String get reasonCountFix => _isTaglish ? 'Tamang Bilang' : 'Count Correction';
  String removeItemConfirmTitle(String name) => _isTaglish
      ? 'Tanggalin ang $name sa stock?'
      : 'Delete $name from inventory?';
  String get removeItemConfirmBody => _isTaglish
      ? 'Mabubura ang item na ito sa listahan ng stock.'
      : 'This item will be removed from your inventory list.';
  String stockUpdatedFeedback(String name, String newQty) => _isTaglish
      ? 'Na-update ang $name: $newQty'
      : 'Updated $name: $newQty';
  String get invalidInventoryInput => _isTaglish
      ? 'Ilagay ang pangalan at tamang bilang.'
      : 'Please enter an item name and valid quantity.';

  // Completed Orders History
  String get orderHistoryTitle =>
      _isTaglish ? 'Mga Natapos na Order' : 'Completed Orders';
  String get todayLabel => _isTaglish ? 'Ngayong Araw' : 'Today';
  String get yesterdayLabel => _isTaglish ? 'Kahapon' : 'Yesterday';
  String ordersCountLabel(int count) =>
      count == 1 ? '1 order' : '$count orders';
  String get noOrdersYet =>
      _isTaglish ? 'Wala pang natapos na order.' : 'No completed orders yet.';
  String get orderDetailsTitle =>
      _isTaglish ? 'Detalye ng Order' : 'Order Details';
  String get paidLabel => _isTaglish ? 'Binayad' : 'Paid';

  // Daily Profit / Summary
  String get summaryTitle => _isTaglish ? 'Kita at Buod' : 'Daily Summary';
  String get todaysSummaryTitle =>
      _isTaglish ? 'Kita Ngayong Araw' : "Today's Summary";
  String get salesLabel => _isTaglish ? 'Benta' : 'Sales';
  String get costLabel => _isTaglish ? 'Puhunan' : 'Ingredient Cost';
  String get profitLabel => _isTaglish ? 'Tubo / Kita' : 'Profit';
  String get costFallbackNote => _isTaglish
      ? 'Paalala: may mga sangkap na walang nakalagay na puhunan.'
      : 'Note: Some ingredients have no cost set (counted as ₱0).';
  String get last7DaysTitle =>
      _isTaglish ? 'Benta sa Nakaraang 7 Araw' : 'Last 7 Days Sales';
  String get pastDaysTitle =>
      _isTaglish ? 'Mga Nakaraang Araw' : 'Past Days (Tap to view orders)';
  String get viewPastOrdersButton =>
      _isTaglish ? 'Tingnan Lahat ng Order' : 'View All Orders';
}
