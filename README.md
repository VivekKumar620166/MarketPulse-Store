# MarketPulse-Store — B2B Quick-Commerce & Wholesale Procurement (Flutter / BLoC)

A multi-feature B2B wholesale quick-commerce application built with **Flutter, Dart, BLoC, and Clean Architecture**, featuring slab-priced MOQ catalogs, GSTIN validation, credit-limit checkout guards, PO dispatch FSM, and RFQ negotiation.

## Engineering Highlights
- **6 Clean Architecture Features:** `auth`, `catalog`, `cart`, `orders`, `rfq`, `account` — each split into `data/`, `domain/`, and `presentation/`.
- **Wholesale Business Logic:** 8 MOQ slab-priced SKUs, 400ms debounced search, 12% GST + \$250 freight waiver calculation, and credit-limit guardrails.
- **Order & RFQ Workflows:** PO dispatch state machine with 1-tap Reorder and RFQ counter-offer (`-5%`) / accept actions.
- **Zero Hardcoded UI Strings:** All UI labels, validation messages, and badges centralized in `lib/core/constants/app_strings.dart` and `lib/shared/widgets/`.

## Architecture

```mermaid
flowchart TD
    UI["Flutter Pages & Bottom Sheets"] --> BLoC["Feature BLoCs (Catalog, Cart, Orders, RFQ)"]
    BLoC --> UC["Domain UseCases"]
    UC --> Repo["Repositories"]
    Repo --> DS["Local & Remote DataSources"]
```

## Verification & CI
```bash
flutter analyze --no-fatal-infos
flutter test
```
- **Test Suite:** `8` unit & widget tests passing (`0` failures).
