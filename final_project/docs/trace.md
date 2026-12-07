# A planted crash, annotated (R38)

> Fill this in yourselves: plant the crash, run, paste the real trace.

**How to reproduce:** in `lib/features/catalog/model/product_dimensions.dart` change
`readField<num>(json, 'width').toDouble()` to `json['width'] as double`, run against the
real API (`--dart-define-from-file=env/dev.json`) and search for the product with id 122
(or scroll to it). dummyjson sends its width as an `int`, so the cast throws.

```
(paste the trace from the debug console here)
```

| What | Value |
|---|---|
| Message | `type 'int' is not a subtype of type 'double' in type cast` |
| First own frame | `ProductDimensions.fromJson (package:dormcart/features/catalog/model/product_dimensions.dart:LINE:COLUMN)` |
| Path to it | `HttpCatalogRepository.fetchPage` → `ProductPage.fromJson` → `Product.fromJson` → `ProductDimensions.fromJson` |
| Fix | read numbers as `num` and convert: `readField<num>(json, 'width').toDouble()` |
| Test that catches it | `test/features/catalog/model/product_test.dart` — "fromJson parses …" (`width: 10` is an int) |
