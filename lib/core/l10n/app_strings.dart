import 'package:flutter_riverpod/flutter_riverpod.dart';

final appStringsProvider = Provider<AppStrings>((ref) => const AppStrings());

/// Plain, everyday English labels for elderly and non-technical users.
/// Every label is centralized here for easy maintenance.
class AppStrings {
  const AppStrings();

  // Navigation Tabs (max 4)
  String get tabOrders => 'Orders';
  String get tabMenu => 'Menu';
  String get tabInventory => 'Inventory';
  String get tabSummary => 'Summary';

  // Common Actions
  String get yesButton => 'Yes';
  String get noButton => 'No';
  String get cancelButton => 'Cancel';
  String get closeButton => 'Close';
  String get saveButton => 'Save';
  String get confirmButton => 'Confirm';
  String get editButton => 'Edit';
  String get deleteButton => 'Delete';
  String get addButton => 'Add';
  String get removeButton => 'Remove';

  // POS Screen
  String get posTitle => 'Take Order';
  String get pastOrdersButton => 'Past Orders';
  String get allCategory => 'All';
  String get currentOrderTitle => 'Current Order';
  String get emptyOrderMessage => 'No items yet. Tap a meal to add it.';
  String get outOfStockBadge => 'Sold out';
  String get clearOrder => 'Clear Order';
  String get completeOrder => 'Complete Order';
  String get viewOrder => 'View Order';
  String get totalLabel => 'Total';
  String itemsCount(int count) =>
      count == 1 ? '1 item' : '$count items';

  String lowStockBannerText(int count) => count == 1
      ? '1 item is low on stock — Tap to view'
      : '$count items are low on stock — Tap to view';

  String addedMealFeedback(String mealName) => 'Added 1 $mealName';
  String cannotAddOutOfStock(String mealName) => '$mealName is sold out.';
  String notEnoughStockFeedback(String mealName) =>
      'Not enough ingredients left for another $mealName.';
  String get clearOrderConfirmTitle => 'Clear the whole order?';
  String get clearOrderConfirmBody =>
      'All items in this current order will be removed.';

  // Payment / Change Calculator Sheet
  String get paymentSheetTitle => 'Payment & Change';
  String get cashMethod => 'Cash';
  String get gcashMethod => 'GCash';
  String get amountDueLabel => 'Amount Due';
  String get amountReceivedLabel => 'Amount Received';
  String get changeLabel => 'Change';
  String get exactAmountButton => 'Exact Amount';
  String get clearAmountButton => 'Clear';
  String get backspaceButton => 'Back';
  String get confirmAndSaveOrder => 'Confirm & Save';
  String get confirmGcashPayment => 'Confirm GCash Payment';
  String gcashVerifyInstruction(String amountFormatted) =>
      'Check that $amountFormatted arrived in the GCash app, then tap Confirm.';
  String get gcashRefLabel => 'Last 4 digits of GCash Ref (Optional)';
  String get gcashRefHint => 'e.g. 4821';
  String get showGcashQrButton => 'Show GCash QR';
  String get noGcashQrMessage =>
      'No GCash QR code uploaded yet. Add one in Settings.';
  String get gcashQrTitle => 'Scan to Pay with GCash';
  String get insufficientCashHint => 'Amount received is less than total';

  String orderCompletedTitle(String totalFormatted) =>
      'Order saved! Total: $totalFormatted';
  String orderCompletedWithChange(
    String totalFormatted,
    String changeFormatted,
  ) =>
      'Done! Total: $totalFormatted · Change: $changeFormatted';

  // Edit Registered Orders
  String editingOrderTitle(String orderNumber) => 'Editing Order #$orderNumber';
  String get editOrderButton => 'Edit Order';
  String get cantEditPastDays => "Can't edit past days.";
  String get newTag => 'New';
  String get addedJustNow => 'Added just now';
  String get originalTotalLabel => 'Original Total';
  String get newTotalLabel => 'New Total';
  String get differenceLabel => 'Difference';
  String get noPriceChangeLabel => 'No price change';
  String balanceDueLabel(String amountFormatted) =>
      'Balance due: $amountFormatted';
  String refundDueLabel(String amountFormatted) =>
      'Refund due: $amountFormatted';
  String get saveChangesButton => 'Save Changes';
  String get cancelEditingButton => 'Cancel Editing';
  String get confirmRefundButton => 'Confirm Refund';
  String get discardEditConfirmTitle => 'Discard your changes?';
  String get discardEditConfirmBody =>
      'Your edits to this order will not be saved.';
  String get noChangesToSave => 'No changes to save.';
  String orderUpdatedFeedback(String orderNumber) =>
      'Order #$orderNumber updated!';
  String orderRefundedFeedback(String orderNumber, String amountFormatted) =>
      'Order #$orderNumber updated · Refunded $amountFormatted';
  String get refundDialogTitle => 'Confirm Refund';
  String refundMethodInstruction(String amountFormatted) =>
      'Choose how to refund $amountFormatted to the customer.';
  String get editedBadge => 'Edited';
  String get historySectionTitle => 'History';
  String get paymentsSectionTitle => 'Payments';
  String get refundLabel => 'Refund';

  // Simple GCash QR Settings
  String get settingsTitle => 'Settings';
  String get gcashQrSettingsTitle => 'GCash QR Code';
  String get gcashQrSettingsSubtitle =>
      'Upload your GCash QR image so customers can scan it during checkout.';
  String get uploadGcashQrButton => 'Upload GCash QR';
  String get replaceGcashQrButton => 'Replace QR Image';
  String get removeGcashQrButton => 'Remove QR';
  String get gcashQrSavedFeedback => 'GCash QR image saved.';
  String get gcashQrRemovedFeedback => 'GCash QR image removed.';
  String get gcashQrEmptyNote => 'No QR image uploaded yet (optional).';

  // Menu Management
  String get menuTitle => 'Menu';
  String get addMealButton => 'Add Meal';
  String get editMealTitle => 'Edit Meal';
  String get deleteMealButton => 'Delete Meal';
  String get mealNameLabel => 'Meal Name';
  String get mealPriceLabel => 'Price (₱)';
  String get mealCategoryLabel => 'Category';
  String get mealPhotoLabel => 'Photo (Optional)';
  String get noPhotoOption => 'No Photo';
  String get pickGalleryButton => 'Gallery';
  String get pickCameraButton => 'Camera';
  String get linkedIngredientsLabel => 'Ingredients Used per Order';
  String get addIngredientButton => 'Add Ingredient';
  String get availableLabel => 'Available';
  String get soldOutLabel => 'Sold out';
  String removeMealConfirmTitle(String name) =>
      'Delete $name from the menu?';
  String get removeMealConfirmBody =>
      'It will no longer appear on the Orders screen.';
  String mealSavedFeedback(String name) => 'Saved $name';
  String mealRemovedFeedback(String name) => 'Deleted $name';
  String get invalidMealInput => 'Please enter a meal name and valid price.';

  // Inventory Tracking
  String get inventoryTitle => 'Inventory';
  String get stockLogButton => 'Stock Log';
  String get stockLogTitle => 'Stock Log';
  String get stockLogFilterAll => 'All';
  String get stockLogFilterOrders => 'From Orders';
  String get stockLogFilterManual => 'Manual';
  String get noStockTransactionsYet =>
      'No inventory updates yet. Complete an order or adjust stock to see them here.';
  String get addInventoryItemButton => 'Add Item';
  String get editInventoryItemTitle => 'Edit Item';
  String get deleteInventoryItemButton => 'Delete Item';
  String get addStockButton => 'Add Stock';
  String get reduceStockButton => 'Reduce';
  String get lowStockBadge => 'Low Stock';
  String get itemNameLabel => 'Item Name';
  String get unitLabel => 'Unit';
  String get currentQtyLabel => 'Current Quantity';
  String get lowStockThresholdLabel => 'Low-Stock Warning At';
  String get costPerUnitLabel => 'Cost per Unit (₱, optional)';
  String get setCostHintBanner =>
      'Set the cost of each item to see accurate profit';
  String get adjustAmountLabel => 'How much?';
  String get adjustReasonLabel => 'Reason (Optional)';
  String get reasonSpoiled => 'Spoiled';
  String get reasonStaffMeal => 'Used for staff meal';
  String get reasonOther => 'Other';
  String removeItemConfirmTitle(String name) =>
      'Delete $name from inventory?';
  String get removeItemConfirmBody =>
      'This item will be removed from your inventory list.';
  String stockUpdatedFeedback(String name, String newQty) =>
      'Updated $name: $newQty';
  String get invalidInventoryInput =>
      'Please enter an item name and valid quantity.';

  // Completed Orders History
  String get orderHistoryTitle => 'Completed Orders';
  String get todayLabel => 'Today';
  String get yesterdayLabel => 'Yesterday';
  String ordersCountLabel(int count) =>
      count == 1 ? '1 order' : '$count orders';
  String get noOrdersYet => 'No completed orders yet.';
  String get orderDetailsTitle => 'Order Details';
  String get paidLabel => 'Paid';

  // Daily Profit / Summary
  String get summaryTitle => 'Summary';
  String get todaysSummaryTitle => "Today's Summary";
  String get salesLabel => 'Sales';
  String get costLabel => 'Ingredient Cost';
  String get profitLabel => 'Profit';
  String get costFallbackNote =>
      'Note: Some ingredients have no cost set (counted as ₱0).';
  String get last7DaysTitle => 'Last 7 Days';
  String get pastDaysTitle => 'Past Days (Tap to view orders)';
  String get viewPastOrdersButton => 'View All Orders';
}
