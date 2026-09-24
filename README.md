# MarketPulse Store

**Domain 3 & 4: Quick-Commerce & B2B Storefront** | Flutter + Feature-First Clean Architecture + BLoC

## Key Engineering Highlights

- **Single-Flight 401 Mutex (`ApiClient`):** Concurrent 401 responses await one shared `Completer` token refresh before retrying requests cleanly.
- **Stale-While-Revalidate Cache (`SwrCacheService`):** Serves cached catalog immediately while transparently fetching fresh updates when TTL expires, with offline fallback.
- **Debounced Search + `O(1)` Cart (`CatalogBloc`):** 400ms event transformer suppresses rapid keystroke churn; cart quantity lookups use `Map<int, CartLine>` keyed by product ID.
- **B2B RFQ Workflow:** Built-in MOQ/price inquiry messaging alongside bulk cart submission.

## Verification

```bash
flutter pub get && flutter analyze && flutter test
```
