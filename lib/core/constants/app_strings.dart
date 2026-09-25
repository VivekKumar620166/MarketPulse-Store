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
  static const List<String> defaultCategories = [
    allCategories,
    'Diagnostics',
    'FMCG',
    'Devices',
    'Surgical',
    'Logistics',
  ];

  static const String sortLabel = 'Sort';
  static const String sortDefault = 'Sort: Default';
  static const String sortPriceLow = 'Price: Low-High';
  static const String sortPriceHigh = 'Price: High-Low';
  static const String sortStockHigh = 'Stock: Highest';
  static const String cacheStaleTag = 'SWR CACHED';
  static const String cacheFreshTag = 'LIVE API';
  static const String moqPrefix = 'MOQ';
  static const String mrpPrefix = 'MRP';
  static const String unitsSuffix = 'units';
  static const String batchExpiryLabel = 'Batch Expiry';
  static const String stockLabel = 'In Stock';
  static const String addMoqCta = 'Add MOQ';
  static const String bulkTiersHeading = 'Wholesale Slab Pricing';
  static const String emptyCatalog = 'No matching wholesale SKUs found';
  static const String clearFilters = 'Reset Filters';

  static const String emptyCart = 'Your B2B purchase order cart is empty';
  static const String emptyCartHint = 'Add items by MOQ from the catalog to calculate tiered pricing and GST.';
  static const String decrementSymbol = '-';
  static const String incrementSymbol = '+';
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
  static const String slabRatePrefix = 'Slab Rate: ';

  static const String loginTitle = 'Distributor Portal Sign In';
  static const String loginSubtitle = 'Enter registered GSTIN and work email to unlock wholesale credit pricing.';
  static const String gstinHint = '15-char GSTIN (e.g. 27AAACP1234A1Z5)';
  static const String emailHint = 'buyer@pharmacy.in';
  static const String demoGstin = '27AAACP1234A1Z5';
  static const String demoEmail = 'buyer@apexmedicos.in';
  static const String signInCta = 'Verify & Open Storefront';
  static const String signOutCta = 'Sign Out Storefront';

  static const String kycVerifiedBadge = 'KYC VERIFIED';
  static const String gstinLabel = 'GSTIN';
  static const String buyerEmailLabel = 'Buyer Email';
  static const String availableCreditLabel = 'Available Credit';
  static const String creditLimitLabel = 'Credit Limit';
  static const String creditLineHeading = 'Credit Line Utilization';
  static const String deliverySlotHeading = 'Preferred Dispatch Slot';
  static const String slotMorning = 'Morning Same-Day';
  static const String slotAfternoon = 'Afternoon Express';
  static const String slotNextDay = 'Next-Day Standard';
  static const String clearCacheCta = 'Clear SWR Catalog Cache';
  static const String cacheClearedToast = 'Catalog SWR cache cleared cleanly.';
  static const String noInternet = 'Network unavailable, serving cached wholesale catalog';
  static const String rfqAckPrefix = 'Quote desk locked tentative slab rate for: ';

  static const String errGstinRequired = 'GSTIN is required';
  static const String errGstinInvalid = 'Enter valid 15-character GSTIN';
  static const String errEmailRequired = 'Business email is required';
  static const String errEmailInvalid = 'Enter valid business email';
  static const String errPositiveRate = 'Enter a valid positive rate';

  static const double gstRate = 0.12;
  static const double freightWaiverThresholdUsd = 250.0;
  static const double standardFreightUsd = 18.0;

  static String moqLabel(int moq) => '$moqPrefix ($moq $unitsSuffix)';
  static String slabMinUnits(int minQty) => '$minQty+ $unitsSuffix';
  static String addMoqButtonLabel(int moq) => '$addMoqCta ($moq)';
  static String cartLineMeta(String unitPrice, String lineTotal) => '$unitPrice/unit · $lineTotal';
  static String orderMetaLine(int skuCount, String payable, String ts) =>
      '$skuCount SKUs · $payable · $ts';
}
