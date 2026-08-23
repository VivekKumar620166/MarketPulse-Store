class AppStrings {
  AppStrings._();

  static const String appName = 'MarketPulse B2B';
  static const String tabCatalog = 'Catalog';
  static const String tabCart = 'Cart';
  static const String tabOrders = 'Orders';
  static const String tabRfq = 'RFQ Desk';
  static const String tabAccount = 'Store';

  static const String searchHint = 'Search SKU code, brand, or molecule...';
  static const String allCategories = 'All';
  static const String sortLabel = 'Sort';
  static const String cacheStaleTag = 'SWR CACHED';
  static const String cacheFreshTag = 'LIVE API';
  static const String moqPrefix = 'MOQ';
  static const String mrpPrefix = 'MRP';
  static const String stockLabel = 'In Stock';
  static const String addMoqCta = 'Add MOQ';
  static const String bulkTiersHeading = 'Wholesale Slab Pricing';
  static const String emptyCatalog = 'No matching wholesale SKUs found';
  static const String clearFilters = 'Reset Filters';

  static const String emptyCart = 'Your B2B purchase order cart is empty';
  static const String emptyCartHint = 'Add items by MOQ from the catalog to calculate tiered pricing and GST.';
  static const String poNumberLabel = 'Internal PO Reference (optional)';
  static const String poNumberHint = 'e.g. PO-MED-2026-41';
  static const String subtotalLabel = 'Taxable Subtotal';
  static const String gstLabel = 'GST (12%)';
  static const String freightLabel = 'Cold-Chain Freight';
  static const String freightFreeTag = 'WAIVED';
  static const String payableTotalLabel = 'Net PO Payable';
  static const String bulkSavingsTag = 'Bulk Tier Savings';
  static const String submitBulkPo = 'Submit Bulk PO';
  static const String checkoutSuccess = 'Purchase order submitted to warehouse dispatch.';
  static const String creditWarning = 'Order exceeds available retailer credit line';

  static const String ordersEmpty = 'No purchase orders placed yet';
  static const String reorderCta = 'Reorder SKUs';
  static const String advanceStageCta = 'Simulate Dispatch Step';

  static const String rfqHint = 'Enter SKU qty & target rate...';
  static const String rfqTargetPriceHint = 'Target Rate USD';
  static const String rfqEmptyPrompt = 'Raise an MOQ negotiation or rate inquiry directly with the supply desk.';
  static const String sendRfq = 'Raise RFQ';
  static const String acceptQuoteCta = 'Accept Quote';
  static const String counterOfferCta = 'Counter -5%';

  static const String loginTitle = 'Distributor Portal Sign In';
  static const String loginSubtitle = 'Enter registered GSTIN and work email to unlock wholesale credit pricing.';
  static const String gstinHint = '15-char GSTIN (e.g. 27AAACP1234A1Z5)';
  static const String emailHint = 'buyer@pharmacy.in';
  static const String demoGstin = '27AAACP1234A1Z5';
  static const String demoEmail = 'buyer@apexmedicos.in';
  static const String signInCta = 'Verify & Open Storefront';
  static const String signOutCta = 'Sign Out Storefront';
  static const String creditLineHeading = 'Credit Line Utilization';
  static const String deliverySlotHeading = 'Preferred Dispatch Slot';
  static const String clearCacheCta = 'Clear SWR Catalog Cache';
  static const String cacheClearedToast = 'Catalog SWR cache cleared cleanly.';
  static const String noInternet = 'Network unavailable, serving cached wholesale catalog';
  static const String rfqAckPrefix = 'Quote desk locked tentative slab rate for: ';

  static const double gstRate = 0.12;
  static const double freightWaiverThresholdUsd = 250.0;
  static const double standardFreightUsd = 18.0;
}
