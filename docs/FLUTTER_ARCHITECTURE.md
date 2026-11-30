# Flutter App Architecture Guide

A complete architecture guide for a Flutter app (Android + iOS) that talks to a REST backend through Dio. It covers Clean Architecture with feature-first folders, Cubit state management, `get_it` + `injectable` DI, typed error handling, the Dio client with interceptors and logging, authentication, `go_router`, generated localization (Arabic RTL + English LTR), a central design system, generated asset references with image caching, platform setup and an optional testing workflow.

---

## How to use this document

**For developers:** read sections 1 to 7 once before writing the first feature. They define the shape every feature follows. Sections 8 onward are reference material for each concern. Use [§22](#22-checklist-adding-a-new-feature) every time you add a feature.

**For AI coding agents:** treat this document as the project's binding architecture rules.

- Follow the folder structure, layer boundaries and naming exactly.
- Never put API calls, storage access or business logic in widgets.
- Cubits call use cases only.
- Every expected error is a typed `Failure` returned through `Either`; never throw to the UI.
- No hardcoded user-facing strings, colors, sizes or asset paths.
- Every new string goes in both ARB files (`en` and `ar`).
- Run `dart run build_runner build --delete-conflicting-outputs` after changing DI annotations or assets, then `dart format .` and `flutter analyze` with zero warnings.
- Tests are optional unless asked. When writing them, follow [§20](#20-testing-optional-step-by-step) in order.
- Check [§23](#23-rules-and-prohibited-patterns) before finishing any task.
- When asked to commit, or to commit and push, follow [§24](#24-git-commits-and-push) exactly: Conventional Commits messages, and push only when push was asked for.

Replace `<app>` with the package name in `pubspec.yaml`.

---

## Table of contents

1. [Tech stack](#1-tech-stack)
2. [Architecture overview](#2-architecture-overview)
3. [Folder structure](#3-folder-structure)
4. [The three layers, in detail](#4-the-three-layers-in-detail)
5. [Cross-feature dependencies and wrapping plugins](#5-cross-feature-dependencies-and-wrapping-plugins)
6. [Error handling](#6-error-handling)
7. [State management with Cubit](#7-state-management-with-cubit)
8. [Dependency injection](#8-dependency-injection)
9. [Networking with Dio](#9-networking-with-dio)
10. [Authentication and session](#10-authentication-and-session)
11. [Local storage: preferences and secure storage](#11-local-storage-preferences-and-secure-storage)
12. [Logging](#12-logging)
13. [Routing with go_router](#13-routing-with-go_router)
14. [Localization and RTL](#14-localization-and-rtl)
15. [Design system, theme and colors](#15-design-system-theme-and-colors)
16. [Assets: generated references and image caching](#16-assets-generated-references-and-image-caching)
17. [App startup and the app widget](#17-app-startup-and-the-app-widget)
18. [Environments and secrets](#18-environments-and-secrets)
19. [Android and iOS platform setup](#19-android-and-ios-platform-setup)
20. [Testing (optional, step by step)](#20-testing-optional-step-by-step)
21. [Tooling, lints and CI](#21-tooling-lints-and-ci)
22. [Checklist: adding a new feature](#22-checklist-adding-a-new-feature)
23. [Rules and prohibited patterns](#23-rules-and-prohibited-patterns)
24. [Git: commits and push](#24-git-commits-and-push)

---

## 1. Tech stack

| Concern | Package |
| --- | --- |
| Flutter version pinning | FVM (`.fvmrc`) |
| State management | `flutter_bloc` (Cubit), `equatable` |
| Dependency injection | `get_it`, `injectable`, `injectable_generator` (dev) |
| Result type | `fpdart` (`Either<Failure, T>`, `Unit`) |
| HTTP client | `dio` |
| Logging | `logger` (behind an `AppLogger` interface) |
| Routing | `go_router` |
| Localization | `flutter_localizations`, `intl`, `gen_l10n` |
| Secure storage (tokens) | `flutter_secure_storage` |
| Preferences (language, theme) | `shared_preferences` |
| Generated asset references | `flutter_gen_runner` (dev), `flutter_svg` |
| Network image cache | `cached_network_image`, `flutter_cache_manager` |
| Code generation runner | `build_runner` (dev) |
| Launcher icons / native splash | `flutter_launcher_icons`, `flutter_native_splash` (dev) |
| Tests | `flutter_test`, `bloc_test`, `mocktail`, `http_mock_adapter`, `fake_async`, `integration_test` |
| Optional: JSON code generation | `json_serializable` + `json_annotation` |

Add packages with `flutter pub add <name>` (or `flutter pub add --dev <name>`) so you get current compatible versions. Keep caret constraints (`^x.y.z`). When you hold a package back on purpose, leave a comment in `pubspec.yaml` saying why. Don't add a package that duplicates something already in this list.

---

## 2. Architecture overview

Clean Architecture, organized **by feature first**, then by layer inside each feature.

```text
┌──────────────────────────── Presentation ────────────────────────────┐
│ Page (provides Cubit) → View (pure UI) → BlocBuilder / BlocListener  │
│ Cubit: calls use cases, holds immutable State                        │
└───────────────────────────────┬──────────────────────────────────────┘
                                │ depends on
┌───────────────────────────────▼──────── Domain (pure Dart) ──────────┐
│ Entities · Repository contracts (abstract) · Use cases · Failures    │
└───────────────────────────────▲──────────────────────────────────────┘
                                │ implements
┌───────────────────────────────┴──────── Data ────────────────────────┐
│ RepositoryImpl → RemoteDataSource (Dio) / LocalDataSource (prefs)    │
│ DTOs + mappers (fromJson / toDomain / toJson)                        │
└──────────────────────────────────────────────────────────────────────┘
```

### The dependency rule

- **Presentation** depends on Domain. It never imports anything from `data/`.
- **Data** implements the contracts that Domain defines.
- **Domain** depends on nothing: no Flutter, no Dio, no storage plugins, no DTOs. It describes *what* the app does; the other layers describe *how*.

### What goes where

| Layer | Contains | Never contains |
| --- | --- | --- |
| Presentation | Pages, views, widgets, Cubits, states, route constants | Dio, data sources, repository implementations, JSON, business rules |
| Domain | Entities, repository interfaces, use cases, feature failures, value objects | Flutter imports, Dio, DTOs, plugins |
| Data | DTOs, mappers, remote/local data sources, repository implementations | Widgets, Cubits, BuildContext |

### Request flow (loading a list)

```text
User opens screen → Page creates Cubit → cubit.load()
  → Cubit emits loading → calls GetProducts()                (use case)
    → ProductsRepository (abstract) → ProductsRepositoryImpl
      → ProductsRemoteDataSource → Dio → interceptors → HTTP
      ← JSON → ProductDto.fromJson → dto.toDomain() → Product
      (any exception) → safeCall → ApiErrorMapper → Failure
    ← Either<Failure, List<Product>>
  → Cubit folds: emit ready(products) / empty / failure(failure)
→ BlocBuilder rebuilds View; errors shown via l10n.messageFor(failure)
```

---

## 3. Folder structure

```text
lib/
├── main.dart                       # bootstrap: DI → error capture → startup → runApp
├── app.dart                        # MaterialApp.router (theme, locale, router)
├── core/                           # ONLY code shared by 2+ features
│   ├── config/                     # env.dart (dart-define), feature_flags.dart
│   ├── di/                         # injection.dart, injection.config.dart (generated),
│   │                               # register_module.dart
│   ├── network/
│   │   ├── api_endpoints.dart
│   │   ├── api_error_body.dart     # parses the backend error JSON
│   │   ├── api_error_mapper.dart   # DioException → Failure
│   │   ├── safe_call.dart          # try/catch → Either<Failure, T>
│   │   ├── paginated_response.dart
│   │   ├── network_module.dart     # @module building both Dio instances
│   │   └── interceptors/           # headers, auth, retry, network log
│   ├── session/                    # token_store.dart, session_events.dart
│   ├── logging/                    # app_logger.dart, app_bloc_observer.dart
│   ├── error/                      # failure.dart
│   ├── l10n/                       # app_en.arb, app_ar.arb, generated files,
│   │                               # failure_message.dart, l10n_extension.dart, locale_holder.dart
│   ├── routing/                    # app_router.dart, main_shell.dart, router_refresh_stream.dart
│   ├── design_system/
│   │   ├── tokens.dart             # colors (seeds), spacing, radius, sizes, breakpoints, typography
│   │   ├── app_theme.dart          # buildLightTheme / buildDarkTheme + ThemeExtension
│   │   ├── components/             # AppButton, AppTextField, AppCard, AppEmptyView, AppErrorView…
│   │   └── images/                 # app_network_image.dart, app_image_cache_manager.dart
│   ├── gen/                        # assets.gen.dart, fonts.gen.dart (flutter_gen output)
│   ├── media/                      # plugin wrappers shared by features (image picker…)
│   ├── date/                       # app_clock.dart, app_date_formatter.dart
│   ├── formatting/                 # money / number formatters
│   └── utils/                      # small, genuinely generic helpers only
└── features/
    ├── auth/                       # login, AuthCubit (app-wide)
    ├── settings/                   # language, theme, SettingsCubit (app-wide)
    ├── startup/                    # splash gate + AppStartupCubit
    └── <feature_name>/
        ├── data/
        │   ├── datasources/        # <feature>_remote_data_source.dart, <feature>_local_data_source.dart
        │   ├── models/             # <entity>_dto.dart (+ mapper extensions)
        │   └── repositories/       # <feature>_repository_impl.dart
        ├── domain/
        │   ├── entities/           # <entity>.dart, <feature>_failures.dart
        │   ├── repositories/       # <feature>_repository.dart (abstract)
        │   ├── ports/              # interfaces this feature needs from other features (optional)
        │   └── usecases/           # one file per action: get_products.dart, delete_product.dart
        └── presentation/
            ├── cubit/              # <screen>_cubit.dart + <screen>_state.dart
            ├── pages/              # <screen>_page.dart (Page + View)
            ├── widgets/            # widgets used only by this feature
            └── <feature>_routes.dart

assets/
├── images/       (+ 2.0x/, 3.0x/ variants)
├── icons/        (SVG)
├── animations/   (Lottie, optional)
└── fonts/

config/
├── env.example.json     # committed, placeholder values
├── env.dev.json         # git-ignored
├── env.staging.json     # git-ignored
└── env.prod.json        # git-ignored

test/                    # mirrors lib/ exactly
├── core/ …
├── features/<feature>/{data,domain,presentation}/…
├── fixtures/            # JSON payloads copied from the real API
└── helpers/             # pump_app.dart, fixture_reader.dart, fakes
integration_test/        # end-to-end flows (optional)
```

### Rules

- Something moves into `core/` only when **two or more features** use it and its behavior is stable. Don't extract a "shared" component that one feature uses.
- No top-level catch-all folders (`lib/widgets/`, `lib/services/`, `lib/models/`, `lib/repositories/`, or a `utils/` full of unrelated code).
- `core/` never imports from `features/`. When core needs something a feature provides, the feature implements a core interface and DI connects them ([§8](#8-dependency-injection)).
- Files are `snake_case.dart`, classes `PascalCase`, members `camelCase`. Avoid vague names like `Utils`, `Helper`, `Manager`; prefer specific ones such as `MoneyFormatter` or `ApiErrorMapper`.
- Inside `lib/`, use relative imports (configure `injectable` with `preferRelativeImports: true`). Tests import through `package:<app>/…`.

---

## 4. The three layers, in detail

All examples use a `products` feature backed by a REST API.

### 4.1 Domain: entities

Plain Dart, immutable, `Equatable`. No `fromJson` here; JSON belongs to the Data layer.

```dart
// features/products/domain/entities/product.dart
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.priceMinor, // money as integer minor units (piasters, cents), never double
    this.imageUrl,
  });

  final String id;
  final String name;
  final int priceMinor;
  final String? imageUrl;

  @override
  List<Object?> get props => [id, name, priceMinor, imageUrl];
}
```

### 4.2 Domain: repository contract

```dart
// features/products/domain/repositories/products_repository.dart
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/product.dart';

abstract class ProductsRepository {
  Future<Either<Failure, List<Product>>> getProducts({int page = 1});
  Future<Either<Failure, Product>> getProduct(String id);
  Future<Either<Failure, Product>> createProduct({required String name, required int priceMinor});
  Future<Either<Failure, Unit>> deleteProduct(String id);
}
```

### 4.3 Domain: use cases

One class per business action, exposed through `call()`. Validation and business rules live here, **before** any network call. Cubits depend on use cases, never on repositories, so even a thin `Get*` use case is kept for that boundary. Use cases with real logic (validation, coordinating several repositories) are where most business tests go.

```dart
// features/products/domain/usecases/get_products.dart
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../entities/product.dart';
import '../repositories/products_repository.dart';

@injectable
class GetProducts {
  const GetProducts(this._repository);

  final ProductsRepository _repository;

  Future<Either<Failure, List<Product>>> call({int page = 1}) {
    if (page < 1) {
      return Future.value(left<Failure, List<Product>>(const ValidationFailure('page < 1')));
    }
    return _repository.getProducts(page: page);
  }
}
```

```dart
// features/products/domain/usecases/create_product.dart
@injectable
class CreateProduct {
  const CreateProduct(this._repository);

  final ProductsRepository _repository;

  Future<Either<Failure, Product>> call({required String name, required int priceMinor}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return left(const ProductNameRequiredFailure());
    if (priceMinor <= 0) return left(const InvalidPriceFailure());
    return _repository.createProduct(name: trimmed, priceMinor: priceMinor);
  }
}
```

### 4.4 Domain: feature-specific failures

```dart
// features/products/domain/entities/products_failures.dart
import '../../../../core/error/failure.dart';

class ProductNameRequiredFailure extends Failure {
  const ProductNameRequiredFailure() : super('Product name is required');
}

class InvalidPriceFailure extends Failure {
  const InvalidPriceFailure() : super('Price must be greater than zero');
}

class ProductOutOfStockFailure extends Failure {
  const ProductOutOfStockFailure() : super('Product is out of stock');
}
```

### 4.5 Data: DTO + mapper

DTOs mirror the API's JSON exactly. Mappers convert between DTOs and entities, so an API change touches only the Data layer.

```dart
// features/products/data/models/product_dto.dart
import '../../domain/entities/product.dart';

class ProductDto {
  const ProductDto({
    required this.id,
    required this.name,
    required this.priceMinor,
    this.imageUrl,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) => ProductDto(
    id: json['id'] as String,
    name: json['name'] as String,
    priceMinor: (json['price_minor'] as num).toInt(),
    imageUrl: json['image_url'] as String?,
  );

  final String id;
  final String name;
  final int priceMinor;
  final String? imageUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price_minor': priceMinor,
    'image_url': imageUrl,
  };
}

extension ProductDtoMapper on ProductDto {
  Product toDomain() => Product(id: id, name: name, priceMinor: priceMinor, imageUrl: imageUrl);
}
```

> With many models, `json_serializable` removes the boilerplate (`@JsonSerializable(fieldRename: FieldRename.snake)` + `part 'product_dto.g.dart';`). The mapper extension stays the same either way.

**Paginated responses:** parse the envelope once in a generic DTO.

```dart
// core/network/paginated_response.dart
class PaginatedResponse<T> {
  const PaginatedResponse({required this.items, required this.page, required this.hasMore});

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) => PaginatedResponse(
    items: (json['items'] as List<dynamic>).cast<Map<String, dynamic>>().map(itemFromJson).toList(),
    page: (json['page'] as num).toInt(),
    hasMore: json['has_more'] as bool,
  );

  final List<T> items;
  final int page;
  final bool hasMore;
}
```

### 4.6 Data: remote data source

The only place that knows about Dio. It **throws** (`DioException`, or `FormatException`/`TypeError` on unexpected JSON); the repository catches.

```dart
// features/products/data/datasources/products_remote_data_source.dart
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/paginated_response.dart';
import '../models/product_dto.dart';

abstract class ProductsRemoteDataSource {
  Future<PaginatedResponse<ProductDto>> fetchProducts({required int page, CancelToken? cancelToken});
  Future<ProductDto> fetchProduct(String id);
  Future<ProductDto> createProduct({required String name, required int priceMinor});
  Future<void> deleteProduct(String id);
}

@LazySingleton(as: ProductsRemoteDataSource)
class ProductsRemoteDataSourceImpl implements ProductsRemoteDataSource {
  ProductsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedResponse<ProductDto>> fetchProducts({
    required int page,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.products,
      queryParameters: {'page': page},
      cancelToken: cancelToken,
    );
    return PaginatedResponse.fromJson(response.data!, ProductDto.fromJson);
  }

  @override
  Future<ProductDto> fetchProduct(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.product(id));
    return ProductDto.fromJson(response.data!);
  }

  @override
  Future<ProductDto> createProduct({required String name, required int priceMinor}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.products,
      data: {'name': name, 'price_minor': priceMinor},
    );
    return ProductDto.fromJson(response.data!);
  }

  @override
  Future<void> deleteProduct(String id) => _dio.delete<void>(ApiEndpoints.product(id));
}
```

### 4.7 Data: repository implementation

Maps DTOs to entities and converts every error to a `Failure` through `safeCall` ([§6.5](#65-safecall-the-only-trycatch-in-the-data-layer)).

```dart
// features/products/data/repositories/products_repository_impl.dart
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/safe_call.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_remote_data_source.dart';
import '../models/product_dto.dart';

@LazySingleton(as: ProductsRepository)
class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._remote);

  final ProductsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Product>>> getProducts({int page = 1}) => safeCall(() async {
    final response = await _remote.fetchProducts(page: page);
    return [for (final dto in response.items) dto.toDomain()];
  });

  @override
  Future<Either<Failure, Product>> getProduct(String id) =>
      safeCall(() async => (await _remote.fetchProduct(id)).toDomain());

  @override
  Future<Either<Failure, Product>> createProduct({required String name, required int priceMinor}) =>
      safeCall(() async => (await _remote.createProduct(name: name, priceMinor: priceMinor)).toDomain());

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) => safeCall(() async {
    await _remote.deleteProduct(id);
    return unit;
  });
}
```

When the backend returns business error codes for this feature (for example `out_of_stock`), map them to feature failures here with `onApiError` ([§6.6](#66-mapping-backend-business-codes-to-feature-failures)).

---

## 5. Cross-feature dependencies and wrapping plugins

### 5.1 Features don't reach into each other

A feature never imports another feature's `data/` layer and never calls another feature's repository directly. When feature A needs something from feature B:

1. A declares a small interface (a **port**) in `features/a/domain/ports/`, named after what A needs, for example `CartItemCounter`.
2. B implements it in `features/b/data/` and registers it with `@LazySingleton(as: CartItemCounter)`.
3. A's use case depends on the port only.

```dart
// features/checkout/domain/ports/cart_item_counter.dart
abstract class CartItemCounter {
  Future<Either<Failure, int>> countItems();
}

// features/cart/data/services/cart_item_counter_impl.dart
@LazySingleton(as: CartItemCounter)
class CartItemCounterImpl implements CartItemCounter {
  CartItemCounterImpl(this._remote);
  final CartRemoteDataSource _remote;

  @override
  Future<Either<Failure, int>> countItems() => safeCall(() => _remote.fetchCount());
}
```

Importing another feature's **domain entities** is acceptable when the concept is genuinely shared; if many features need it, move the entity to `core/`.

### 5.2 Every plugin sits behind an interface

Platform plugins (`image_picker`, `share_plus`, `local_auth`, `url_launcher`, `permission_handler`, notifications…) are wrapped behind an app-owned interface, and only the implementation imports the plugin. This keeps plugins out of Cubits and widgets, makes them mockable, and lets you swap a plugin without touching features.

```dart
// core/media/image_picker_service.dart
abstract class ImagePickerService {
  /// Returns the picked file path, or `right(null)` when the user cancels.
  Future<Either<Failure, String?>> pickFromGallery();
  Future<Either<Failure, String?>> takePhoto();
}

@LazySingleton(as: ImagePickerService)
class ImagePickerServiceImpl implements ImagePickerService {
  ImagePickerServiceImpl(this._picker);
  final ImagePicker _picker; // registered in RegisterModule

  @override
  Future<Either<Failure, String?>> pickFromGallery() => _pick(ImageSource.gallery);

  @override
  Future<Either<Failure, String?>> takePhoto() => _pick(ImageSource.camera);

  Future<Either<Failure, String?>> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 2000, imageQuality: 85);
      return right(file?.path);
    } on PlatformException catch (e) {
      return left(PermissionFailure(e.code));
    }
  }
}
```

### 5.3 Time is injected too

Never call `DateTime.now()` in business logic. Inject an `AppClock` so time-based rules are testable:

```dart
// core/date/app_clock.dart
abstract class AppClock {
  DateTime now();
}

@LazySingleton(as: AppClock)
class SystemAppClock implements AppClock {
  const SystemAppClock();

  @override
  DateTime now() => DateTime.now();
}
```

---

## 6. Error handling

Errors are designed, not caught at random. Each layer has one job:

| Layer | Responsibility |
| --- | --- |
| Data source | Throws: `DioException` from Dio, `FormatException`/`TypeError` from bad JSON, `PlatformException` from plugins. |
| Interceptors | Handle cross-cutting errors before anyone else sees them: 401 → refresh the token and replay; transient errors → retry. |
| Repository | Catches **every expected error** through `safeCall` and returns `Either<Failure, T>`. Maps backend business codes to feature failures. |
| Use case | Returns a `Failure` for broken business rules (validation) without calling the repository. |
| Cubit | Stores the `Failure` in state. Never inspects exceptions. |
| UI | Shows `l10n.messageFor(failure)`, puts field errors under form fields, offers retry. |
| Global handlers | Catch what slipped through (bugs): log, report, show a calm fallback. |

### 6.1 Error flow

```text
HTTP 422 {"code":"validation","message":"…","errors":{"email":"taken"}}
  → Dio throws DioException(type: badResponse)
  → AuthInterceptor / RetryInterceptor: not their concern → pass on
  → NetworkLogInterceptor logs it (debug builds)
  → data source rethrows → repository safeCall catches
  → ApiErrorMapper parses the body → ServerValidationFailure(fieldErrors: {email: taken})
  → Cubit: emit(state.copyWith(failure: failure, isSubmitting: false))
  → View: email field shows l10n.fieldErrorFor('taken'); snackbar shows messageFor(failure)
```

### 6.2 The `Failure` hierarchy

```dart
// core/error/failure.dart
import 'package:equatable/equatable.dart';

/// Base type for every expected error. Never thrown, always returned via
/// Either<Failure, T>. [message] is developer diagnostics only and is never
/// shown to the user.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

// ---------------------------------------------------------------- input

/// A local precondition failed before any call was made.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

// -------------------------------------------------------------- network

/// No connection, DNS failure, socket or TLS error.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Connect, send or receive timeout.
class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message);
}

/// The request was cancelled on purpose (screen closed, newer search). The UI ignores it.
class CancelledFailure extends Failure {
  const CancelledFailure(super.message);
}

// --------------------------------------------------------------- server

/// 5xx, or a server failure without a more specific type.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode, this.code});

  final int? statusCode;
  final String? code; // backend error code, if any

  @override
  List<Object?> get props => [message, statusCode, code];
}

/// 400 / 422, with optional per-field errors (field → backend error code).
class ServerValidationFailure extends Failure {
  const ServerValidationFailure(super.message, {this.fieldErrors = const {}, this.code});

  final Map<String, String> fieldErrors;
  final String? code;

  @override
  List<Object?> get props => [message, fieldErrors, code];
}

/// 401 after the refresh failed: the session is gone.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// 403: authenticated but not allowed.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message);
}

/// 404.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// 409: the resource changed or already exists.
class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// 429: too many requests.
class RateLimitedFailure extends Failure {
  const RateLimitedFailure(super.message, {this.retryAfter});

  final Duration? retryAfter;

  @override
  List<Object?> get props => [message, retryAfter];
}

/// The response didn't have the expected shape.
class ParsingFailure extends Failure {
  const ParsingFailure(super.message);
}

// --------------------------------------------------------------- device

/// Secure storage or preferences read/write failed.
class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// A permission (camera, photos, location…) was denied.
class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {this.permanentlyDenied = false});

  final bool permanentlyDenied;

  @override
  List<Object?> get props => [message, permanentlyDenied];
}

/// Anything else. Seeing this in logs means a mapping is missing.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
```

Feature failures (`ProductOutOfStockFailure`) extend `Failure` in the feature's `domain/entities/<feature>_failures.dart`.

### 6.3 Parsing the backend error body

Agree on one error shape with the backend. A common one:

```json
{ "code": "validation", "message": "The given data was invalid.", "errors": { "email": "taken" } }
```

```dart
// core/network/api_error_body.dart
class ApiErrorBody {
  const ApiErrorBody({this.code, this.message, this.fieldErrors = const {}});

  /// Never throws: an unexpected body just yields empty fields.
  factory ApiErrorBody.tryParse(Object? data) {
    if (data is! Map<String, dynamic>) return const ApiErrorBody();
    final errors = data['errors'];
    return ApiErrorBody(
      code: data['code'] as String?,
      message: data['message'] as String?,
      fieldErrors: errors is Map<String, dynamic>
          ? {
              for (final e in errors.entries)
                // Some backends send a list per field: take the first entry.
                e.key: e.value is List ? '${(e.value as List).first}' : '${e.value}',
            }
          : const {},
    );
  }

  final String? code;
  final String? message; // server text: log it, never show it directly
  final Map<String, String> fieldErrors;
}
```

### 6.4 `ApiErrorMapper`: `DioException` → `Failure`

```dart
// core/network/api_error_mapper.dart
import 'dart:io';

import 'package:dio/dio.dart';

import '../error/failure.dart';
import 'api_error_body.dart';

abstract final class ApiErrorMapper {
  static Failure map(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure('timeout'),
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => const NetworkFailure('connection'),
    DioExceptionType.cancel => const CancelledFailure('cancelled'),
    DioExceptionType.badResponse => fromResponse(e.response),
    DioExceptionType.unknown => switch (e.error) {
      SocketException() || HttpException() => const NetworkFailure('socket'),
      FormatException() => const ParsingFailure('format'),
      _ => UnknownFailure('${e.error.runtimeType}'),
    },
  };

  static Failure fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final body = ApiErrorBody.tryParse(response?.data);
    final diagnostics = 'http $status ${body.code ?? ''}'.trim();
    return switch (status) {
      400 || 422 => ServerValidationFailure(diagnostics, fieldErrors: body.fieldErrors, code: body.code),
      401 => UnauthorizedFailure(diagnostics),
      403 => ForbiddenFailure(diagnostics),
      404 => NotFoundFailure(diagnostics),
      409 => ConflictFailure(diagnostics),
      429 => RateLimitedFailure(diagnostics, retryAfter: _retryAfter(response)),
      _ => ServerFailure(diagnostics, statusCode: status, code: body.code),
    };
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final seconds = int.tryParse(response?.headers.value('retry-after') ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }
}
```

### 6.5 `safeCall`: the only try/catch in the data layer

```dart
// core/network/safe_call.dart
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';

import '../error/failure.dart';
import 'api_error_mapper.dart';

/// Lets a repository turn a backend business code into a feature failure.
/// Return null to keep the generic mapping.
typedef ApiErrorOverride = Failure? Function(DioException error, Failure mapped);

/// Runs [body] and converts every expected error into a typed [Failure].
/// Programming errors (StateError, ArgumentError, failed null checks) are NOT
/// caught: they are bugs and must reach the global error handler.
Future<Either<Failure, T>> safeCall<T>(
  Future<T> Function() body, {
  ApiErrorOverride? onApiError,
}) async {
  try {
    return Right(await body());
  } on DioException catch (e) {
    final mapped = ApiErrorMapper.map(e);
    return Left(onApiError?.call(e, mapped) ?? mapped);
  } on FormatException catch (e) {
    return Left(ParsingFailure(e.message));
  } on TypeError catch (e) {
    // A fromJson cast failed: the API returned an unexpected shape.
    return Left(ParsingFailure('unexpected response shape: $e'));
  } on PlatformException catch (e) {
    return Left(StorageFailure('${e.code}: ${e.message}'));
  }
}
```

A `ParsingFailure` means the app and the API disagree about the contract. In debug the network log interceptor already shows the raw response; in release, report `ParsingFailure` and `UnknownFailure` through `AppLogger.error` so they reach crash reporting.

### 6.6 Mapping backend business codes to feature failures

```dart
@override
Future<Either<Failure, Unit>> addToCart(String productId) => safeCall(
  () async {
    await _remote.addToCart(productId);
    return unit;
  },
  onApiError: (_, mapped) => switch (mapped) {
    ConflictFailure() => const ProductOutOfStockFailure(),
    ServerValidationFailure(code: 'out_of_stock') => const ProductOutOfStockFailure(),
    _ => null,
  },
);
```

### 6.7 Failure → user message

One exhaustive mapping from failure type to localized text. Screens never build error text themselves.

```dart
// core/l10n/failure_message.dart
import '../error/failure.dart';
import 'app_localizations.dart';

extension FailureMessage on AppLocalizations {
  String messageFor(Failure? failure) => switch (failure) {
    null => errorUnknown,
    ValidationFailure() || ServerValidationFailure() => errorValidation,
    NetworkFailure() => errorNetwork,
    TimeoutFailure() => errorTimeout,
    ServerFailure() => errorServer,
    UnauthorizedFailure() => errorSessionExpired,
    ForbiddenFailure() => errorForbidden,
    NotFoundFailure() => errorNotFound,
    ConflictFailure() => errorConflict,
    RateLimitedFailure() => errorRateLimited,
    ParsingFailure() => errorServer, // the user can't act on it differently
    StorageFailure() => errorStorage,
    PermissionFailure(permanentlyDenied: true) => errorPermissionPermanentlyDenied,
    PermissionFailure() => errorPermissionDenied,
    CancelledFailure() => '', // never shown
    // Feature failures:
    ProductNameRequiredFailure() => productNameRequired,
    InvalidPriceFailure() => productInvalidPrice,
    ProductOutOfStockFailure() => productOutOfStock,
    _ => errorUnknown,
  };

  /// Backend field error codes → localized text for form fields.
  String fieldErrorFor(String code) => switch (code) {
    'required' => fieldRequired,
    'taken' => fieldAlreadyTaken,
    'too_short' => fieldTooShort,
    _ => fieldInvalid,
  };
}
```

> When the mapping grows large, split it: a core extension for the core failures, plus a `messageFor` per feature that falls back to the core one.

### 6.8 Errors in the UI

| Situation | How it is shown |
| --- | --- |
| First load failed | Full-screen `AppErrorView` with message + retry |
| Refresh or load-more failed with data on screen | Keep the data; show a snackbar or an inline retry row at the end of the list |
| Form submit failed | Keep the form and re-enable the button; field errors under the fields; general message in a snackbar or banner |
| Cancelled request | Nothing |
| Unauthorized | Nothing on the screen: the auth flow redirects to login ([§10](#10-authentication-and-session)) |
| Permission permanently denied | Dialog explaining why, with a button that opens system settings |

```dart
// core/design_system/components/app_error_view.dart
class AppErrorView extends StatelessWidget {
  const AppErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  static const retryKey = Key('app_error_view_retry');

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: context.colors.error),
          const SizedBox(height: AppSpacing.md),
          Text(message, textAlign: TextAlign.center, style: context.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          TextButton(key: retryKey, onPressed: onRetry, child: Text(context.l10n.commonRetry)),
        ],
      ),
    ),
  );
}
```

Field errors in a form:

```dart
BlocBuilder<CreateProductCubit, CreateProductState>(
  buildWhen: (p, c) => p.failure != c.failure,
  builder: (context, state) {
    final fieldErrors = switch (state.failure) {
      ServerValidationFailure(:final fieldErrors) => fieldErrors,
      _ => const <String, String>{},
    };
    final nameError = fieldErrors['name'];
    return AppTextField(
      label: context.l10n.productNameLabel,
      errorText: switch (state.failure) {
        ProductNameRequiredFailure() => context.l10n.productNameRequired,
        _ => nameError == null ? null : context.l10n.fieldErrorFor(nameError),
      },
      onChanged: context.read<CreateProductCubit>().nameChanged,
    );
  },
);
```

### 6.9 Global error handling (bugs that escaped)

Installed in `main.dart` ([§17](#17-app-startup-and-the-app-widget)):

```dart
void _installGlobalErrorHandlers(AppLogger logger) {
  // Framework errors (build, layout, paint).
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // keeps the red screen and console output in debug
    logger.error('Flutter error', error: details.exception, stackTrace: details.stack);
  };

  // Uncaught async errors outside the framework.
  PlatformDispatcher.instance.onError = (error, stack) {
    logger.error('Uncaught error', error: error, stackTrace: stack);
    return true;
  };

  // Release: a calm fallback instead of a grey box when a widget throws.
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const Material(
      child: Center(child: Icon(Icons.error_outline)),
    );
  }
}
```

`AppBlocObserver.onError` also logs errors thrown inside Cubits ([§12.2](#122-bloc-observer)). Connect `AppLogger.error` to a crash reporter (Firebase Crashlytics or Sentry) for release builds.

### 6.10 Error rules

- No empty `catch (_) {}`. Every catch maps to a `Failure`, or logs and rethrows.
- Don't catch `Exception` or `Object` broadly in features. Only `safeCall` catches, and only expected types.
- Exceptions are not control flow. Expected outcomes (not found, invalid input) are `Failure`s.
- `Failure.message` and the server's `message` are for logs only. The UI always goes through `messageFor`.
- Failures carry codes, never sensitive content (no tokens, passwords, emails or amounts).
- Every new failure type gets a line in `messageFor` and strings in both ARB files.
- `UnknownFailure` in logs is a bug report: add the missing mapping.

---

## 7. State management with Cubit

`flutter_bloc` Cubits for all screen state. Don't add a second state-management library. Use a `Bloc` with events only where event transformers truly help (search with `restartable()`, submit with `droppable()` from `bloc_concurrency`).

### 7.1 State: one immutable class with a `status` enum

Prefer **one state class with explicit fields** over many state subclasses. It is immutable, extends `Equatable`, and changes only through `copyWith`. Nullable fields get a `clearX` flag so they can be reset to `null`.

```dart
// features/products/presentation/cubit/products_state.dart
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/product.dart';

enum ProductsStatus { loading, ready, empty, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.loading,
    this.products = const [],
    this.failure,
    this.deletingId,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.page = 1,
  });

  final ProductsStatus status;
  final List<Product> products;

  /// The latest failure. With status == failure it is the full-screen error;
  /// with status == ready it is a transient error (snackbar).
  final Failure? failure;

  /// Set while a delete is in flight; delete actions are disabled meanwhile.
  final String? deletingId;
  final bool isLoadingMore;
  final bool hasMore;
  final int page;

  bool get isDeleting => deletingId != null;

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    Failure? failure,
    bool clearFailure = false,
    String? deletingId,
    bool clearDeleting = false,
    bool? isLoadingMore,
    bool? hasMore,
    int? page,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      failure: clearFailure ? null : failure ?? this.failure,
      deletingId: clearDeleting ? null : deletingId ?? this.deletingId,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
    );
  }

  @override
  List<Object?> get props => [status, products, failure, deletingId, isLoadingMore, hasMore, page];
}
```

### 7.2 Cubit

```dart
// features/products/presentation/cubit/products_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/get_products.dart';
import 'products_state.dart';

@injectable // factory: a new instance per screen
class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._getProducts, this._deleteProduct) : super(const ProductsState());

  final GetProducts _getProducts;
  final DeleteProduct _deleteProduct;

  /// Incremented per load, so a slow, outdated response can't overwrite a newer one.
  int _loadId = 0;

  Future<void> load() async {
    final loadId = ++_loadId;
    emit(state.copyWith(status: ProductsStatus.loading, clearFailure: true));
    final result = await _getProducts(page: 1);
    if (isClosed || loadId != _loadId) return;
    result.fold(
      (failure) => emit(state.copyWith(status: ProductsStatus.failure, failure: failure)),
      (products) => emit(
        state.copyWith(
          status: products.isEmpty ? ProductsStatus.empty : ProductsStatus.ready,
          products: products,
          page: 1,
          hasMore: products.isNotEmpty,
        ),
      ),
    );
  }

  /// Pull-to-refresh: keeps the current list visible while reloading.
  Future<void> refresh() async {
    final loadId = ++_loadId;
    final result = await _getProducts(page: 1);
    if (isClosed || loadId != _loadId) return;
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (products) => emit(
        state.copyWith(
          status: products.isEmpty ? ProductsStatus.empty : ProductsStatus.ready,
          products: products,
          page: 1,
          hasMore: products.isNotEmpty,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.status != ProductsStatus.ready) return;
    emit(state.copyWith(isLoadingMore: true, clearFailure: true));
    final next = state.page + 1;
    final result = await _getProducts(page: next);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isLoadingMore: false, failure: failure)),
      (more) => emit(
        state.copyWith(
          isLoadingMore: false,
          products: [...state.products, ...more], // a new list, never mutate
          page: next,
          hasMore: more.isNotEmpty,
        ),
      ),
    );
  }

  Future<void> delete(String id) async {
    if (state.isDeleting) return; // ignore double taps
    emit(state.copyWith(deletingId: id, clearFailure: true));
    final result = await _deleteProduct(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(clearDeleting: true, failure: failure)),
      (_) => emit(
        state.copyWith(
          clearDeleting: true,
          products: [for (final p in state.products) if (p.id != id) p],
        ),
      ),
    );
  }
}
```

**Search with debounce and cancellation:**

```dart
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._search) : super(const SearchState());

  final SearchProducts _search;
  Timer? _debounce;
  CancelToken? _cancelToken;

  void queryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _run(query));
  }

  Future<void> _run(String query) async {
    _cancelToken?.cancel(); // the previous request becomes a CancelledFailure
    final token = _cancelToken = CancelToken();
    emit(state.copyWith(status: SearchStatus.loading, query: query));
    final result = await _search(query, cancelToken: token);
    if (isClosed || token != _cancelToken) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: SearchStatus.failure, failure: failure));
      },
      (items) => emit(state.copyWith(status: SearchStatus.ready, items: items)),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _cancelToken?.cancel();
    return super.close();
  }
}
```

> `CancelToken` comes from Dio. Passing it through the use case and repository into the data source is an accepted, deliberate exception to "Domain has no Dio". To keep Domain fully clean, wrap it in a small `core/network/request_cancel.dart` type and convert it in the data source.

### 7.3 Cubit rules

- Call **use cases only**: no repositories, data sources, Dio or plugins.
- Every data screen has explicit `loading`, `ready`, `empty` and `failure` states. No spinner without an end; failure states offer retry.
- Duplicate protection: `if (state.isSubmitting) return;` plus a disabled button (`AppButton(isLoading: …)`).
- Race protection: request counters (`_loadId`) or tokens, and `if (isClosed) return;` after every `await`.
- Cancel timers, stream subscriptions and `CancelToken`s in `close()`.
- Replace lists in state, never mutate them.
- **Scope:** screen Cubits are `@injectable` (factory) and created by their page. App-wide Cubits (`AuthCubit`, `SettingsCubit`, `AppStartupCubit`) are `@lazySingleton` and provided once at the root with `BlocProvider.value`.

### 7.4 Page + View split

Every screen file has two widgets:

- **`XPage`** creates the Cubit through `getIt` and starts it.
- **`XView`** is pure UI that reads the Cubit from context. Widget tests pump the View with a `MockCubit` and need no DI.

```dart
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProductsCubit>()..load(),
    child: const ProductsView(),
  );
}

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});

  // Stable keys as static consts so tests can find widgets.
  static const Key listKey = Key('products_list');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.productsTitle)),
      body: BlocConsumer<ProductsCubit, ProductsState>(
        // Side effects (snackbars, navigation, dialogs) only in listeners.
        listenWhen: (p, c) =>
            c.status == ProductsStatus.ready && c.failure != null && p.failure != c.failure,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.messageFor(state.failure)))),
        buildWhen: (p, c) =>
            p.status != c.status ||
            p.products != c.products ||
            p.isLoadingMore != c.isLoadingMore ||
            p.deletingId != c.deletingId,
        builder: (context, state) => switch (state.status) {
          ProductsStatus.loading => const Center(child: CircularProgressIndicator()),
          ProductsStatus.empty => AppEmptyView(
            message: l10n.productsEmpty,
            actionLabel: l10n.productsAdd,
            onAction: () => context.push(ProductsRoutes.create),
          ),
          ProductsStatus.failure => AppErrorView(
            message: l10n.messageFor(state.failure),
            onRetry: context.read<ProductsCubit>().load,
          ),
          ProductsStatus.ready => RefreshIndicator(
            onRefresh: context.read<ProductsCubit>().refresh,
            child: ListView.builder(
              key: listKey,
              itemCount: state.products.length + (state.hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == state.products.length) {
                  context.read<ProductsCubit>().loadMore();
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final product = state.products[i];
                return ProductTile(
                  key: ValueKey(product.id),
                  product: product,
                  isDeleting: state.deletingId == product.id,
                  onTap: () => context.push(ProductsRoutes.detail(product.id)),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}
```

### 7.5 Widget rules

- `build()` stays light: no I/O, heavy calculation or side effects.
- Use `buildWhen`, `listenWhen` and `BlocSelector` to keep rebuilds small.
- Long lists use `ListView.builder` (or slivers) with stable keys.
- Prefer small `StatelessWidget`s and `const` constructors; split widgets that get hard to read.
- Empty states say what's empty and what the user can do next.

---

## 8. Dependency injection

`get_it` + `injectable`; the generated wiring lives in `lib/core/di/injection.config.dart`.

```dart
// core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(preferRelativeImports: true)
Future<void> configureDependencies({String? environment}) async =>
    getIt.init(environment: environment);
```

| Annotation | Use for |
| --- | --- |
| `@injectable` | Factory: use cases, screen Cubits |
| `@lazySingleton` | Shared services, interceptors, app-wide Cubits |
| `@LazySingleton(as: Contract)` | Repository, data source and service implementations bound to their interface |
| `@module` | Third-party objects you can't annotate (`Dio`, `FlutterSecureStorage`, `SharedPreferencesAsync`, `ImagePicker`) |
| `@Named('x')` | Two instances of one type (the main `Dio` and the plain `Dio`) |
| `@Environment('dev')`, `@dev`, `@prod` | Swap implementations per environment (a fake data source in dev) |
| `@preResolve` | Async factories awaited during `init`. Avoid: it delays the first frame |
| `@ignoreParam` | Constructor params with defaults that DI should skip (timeouts, test hooks) |
| `@disposeMethod` | Cleanup when a singleton is reset (closing streams) |

```dart
// core/di/register_module.dart
@module
abstract class RegisterModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @lazySingleton
  SharedPreferencesAsync get preferences => SharedPreferencesAsync();

  @lazySingleton
  ImagePicker get imagePicker => ImagePicker();

  /// Injected instead of using rootBundle directly, so tests can supply a fixture bundle.
  @lazySingleton
  AssetBundle get assetBundle => rootBundle;
}
```

The Dio instances are built in `NetworkModule` ([§9.3](#93-building-dio)).

Regenerate after adding or changing annotations:

```bash
dart run build_runner build --delete-conflicting-outputs
# or keep it running:
dart run build_runner watch --delete-conflicting-outputs
```

Rules:

- Nothing creates its own dependencies. Everything comes through constructors; widgets use `getIt` only inside `XPage` to create the Cubit.
- `configureDependencies()` only **registers**. No I/O, so the first frame isn't delayed; startup I/O belongs in `AppStartupCubit` ([§17](#17-app-startup-and-the-app-widget)).
- Modules are the **composition root**: the one place allowed to connect core interfaces to feature implementations.

---

## 9. Networking with Dio

### 9.1 Files

```text
core/network/
├── api_endpoints.dart
├── api_error_body.dart
├── api_error_mapper.dart
├── safe_call.dart
├── paginated_response.dart
├── network_module.dart                 # @module building both Dio instances
└── interceptors/
    ├── headers_interceptor.dart        # Accept-Language, app version, platform
    ├── auth_interceptor.dart           # Bearer token + refresh on 401 (queued)
    ├── retry_interceptor.dart          # backoff for transient errors, idempotent requests only
    └── network_log_interceptor.dart    # pretty request/response logs (debug only)
core/session/
├── token_store.dart
└── session_events.dart
```

### 9.2 Endpoints

```dart
abstract final class ApiEndpoints {
  // auth
  static const login = '/v1/auth/login';
  static const refreshToken = '/v1/auth/refresh';
  static const logout = '/v1/auth/logout';
  static const me = '/v1/me';

  // products
  static const products = '/v1/products';
  static String product(String id) => '/v1/products/$id';
}
```

### 9.3 Building Dio

Two clients:

- **`Dio` (main):** used by every data source. Has the full interceptor chain.
- **`@Named('plainDio')`:** no `AuthInterceptor`. Used to refresh the token and to replay a request after a refresh. Replaying through the main client from inside the queued auth interceptor would deadlock if the replay also got a 401.

Interceptor order matters. Dio runs interceptors **in the order they were added**, for requests, responses and errors alike:

1. `HeadersInterceptor`: common headers.
2. `AuthInterceptor`: adds the token; on 401, refreshes once and replays.
3. `RetryInterceptor`: transient network and 5xx errors.
4. `NetworkLogInterceptor`, **last**, so it logs the final headers. Each retry goes through the chain again and is logged as its own attempt.

```dart
// core/network/network_module.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../config/env.dart';
import '../logging/app_logger.dart';
import '../session/session_events.dart';
import '../session/token_store.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/headers_interceptor.dart';
import 'interceptors/network_log_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: Env.apiBaseUrl,
  connectTimeout: const Duration(seconds: 15),
  sendTimeout: const Duration(seconds: 30),
  receiveTimeout: const Duration(seconds: 30),
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
  headers: {'Accept': 'application/json'},
);

@module
abstract class NetworkModule {
  @Named('plainDio')
  @lazySingleton
  Dio plainDio(HeadersInterceptor headers, AppLogger logger) {
    final dio = Dio(_baseOptions());
    dio.interceptors.addAll([
      headers,
      if (!kReleaseMode) NetworkLogInterceptor(logger),
    ]);
    return dio;
  }

  @lazySingleton
  Dio dio(
    HeadersInterceptor headers,
    TokenStore tokens,
    SessionEvents sessionEvents,
    AppLogger logger,
    @Named('plainDio') Dio plainDio,
  ) {
    final dio = Dio(_baseOptions());
    dio.interceptors.addAll([
      headers,
      AuthInterceptor(tokens: tokens, plainDio: plainDio, sessionEvents: sessionEvents, logger: logger),
      RetryInterceptor(dio: dio, logger: logger),
      if (!kReleaseMode) NetworkLogInterceptor(logger),
    ]);
    return dio;
  }
}
```

### 9.4 Headers interceptor

The language comes from `LocaleHolder`, a tiny core singleton that `SettingsCubit` updates whenever the language changes. Core never imports the settings feature, and the first request after switching to Arabic already sends `ar`.

```dart
// core/l10n/locale_holder.dart
@lazySingleton
class LocaleHolder {
  String languageCode = 'en';
}
```

```dart
// core/network/interceptors/headers_interceptor.dart
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../config/env.dart';
import '../../l10n/locale_holder.dart';

@lazySingleton
class HeadersInterceptor extends Interceptor {
  HeadersInterceptor(this._locale);

  final LocaleHolder _locale;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll({
      'Accept-Language': _locale.languageCode,
      'X-App-Version': Env.appVersion,
      'X-Platform': Platform.isIOS ? 'ios' : 'android',
    });
    handler.next(options);
  }
}
```

### 9.5 Auth interceptor

A `QueuedInterceptor`, so concurrent 401s are handled one at a time and the token is refreshed **once**.

```dart
// core/network/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';
import '../../session/session_events.dart';
import '../../session/token_store.dart';
import '../api_endpoints.dart';

/// Per-request opt-out for public endpoints (login, register, forgot password):
/// `Options(extra: {AuthInterceptor.skipAuth: true})`.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStore tokens,
    required Dio plainDio,
    required SessionEvents sessionEvents,
    required AppLogger logger,
  }) : _tokens = tokens,
       _plainDio = plainDio,
       _sessionEvents = sessionEvents,
       _logger = logger;

  static const skipAuth = 'skipAuth';

  final TokenStore _tokens;
  final Dio _plainDio;
  final SessionEvents _sessionEvents;
  final AppLogger _logger;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipAuth] != true) {
      final token = await _tokens.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || request.extra[skipAuth] == true) {
      return handler.next(err);
    }

    // A request queued behind us may have failed with the old token while an
    // earlier one already refreshed it: just replay with the new token.
    final current = await _tokens.readAccessToken();
    if (current != null && request.headers['Authorization'] != 'Bearer $current') {
      return _replay(request, current, handler);
    }

    final refreshed = await _refresh();
    if (refreshed == null) {
      await _tokens.clear();
      _sessionEvents.notifyExpired(); // AuthCubit → unauthenticated → router → login
      return handler.next(err);
    }
    return _replay(request, refreshed, handler);
  }

  Future<String?> _refresh() async {
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken == null) return null;
    try {
      final response = await _plainDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      final data = response.data!;
      final access = data['access_token'] as String;
      await _tokens.save(
        accessToken: access,
        refreshToken: data['refresh_token'] as String? ?? refreshToken,
      );
      return access;
    } on DioException catch (e) {
      _logger.warning('Token refresh failed: ${e.type.name} ${e.response?.statusCode ?? ''}');
      return null;
    }
  }

  Future<void> _replay(RequestOptions request, String token, ErrorInterceptorHandler handler) async {
    request.headers['Authorization'] = 'Bearer $token';
    try {
      handler.resolve(await _plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
```

### 9.6 Retry interceptor

Only transient failures, only idempotent requests. A `POST` is retried only when it carries an `Idempotency-Key` header and the backend honors it. Never blindly retry payments, orders or any other mutation that could be applied twice.

```dart
// core/network/interceptors/retry_interceptor.dart
import 'dart:math';

import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required Dio dio,
    required AppLogger logger,
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 400),
  }) : _dio = dio,
       _logger = logger;

  final Dio _dio;
  final AppLogger _logger;
  final int maxAttempts;
  final Duration baseDelay;
  final _random = Random();

  static const _attemptKey = 'retryAttempt';
  static const _idempotentMethods = {'GET', 'HEAD', 'OPTIONS', 'PUT', 'DELETE'};

  bool _isRetryable(DioException e) {
    final options = e.requestOptions;
    final idempotent = _idempotentMethods.contains(options.method.toUpperCase()) ||
        options.headers.containsKey('Idempotency-Key');
    if (!idempotent) return false;
    return switch (e.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => const {502, 503, 504}.contains(e.response?.statusCode),
      _ => false,
    };
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final attempt = (err.requestOptions.extra[_attemptKey] as int?) ?? 0;
    if (attempt + 1 >= maxAttempts || !_isRetryable(err)) return handler.next(err);

    // Exponential backoff with jitter: 400ms, 800ms, … (+0–200ms).
    final delay = baseDelay * pow(2, attempt) + Duration(milliseconds: _random.nextInt(200));
    _logger.info(
      '🔁 Retry ${attempt + 1}/${maxAttempts - 1} '
      '${err.requestOptions.method} ${err.requestOptions.path} in ${delay.inMilliseconds}ms',
    );
    await Future<void>.delayed(delay);
    final options = err.requestOptions..extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
```

### 9.7 Network log interceptor

See [§12.3](#123-network-log-interceptor).

### 9.8 Uploads, downloads and other details

- **Upload with progress:**

  ```dart
  final form = FormData.fromMap({
    'title': title,
    'file': await MultipartFile.fromFile(path, filename: p.basename(path)),
  });
  await _dio.post<void>(
    ApiEndpoints.uploads,
    data: form,
    onSendProgress: (sent, total) => onProgress(sent / total),
  );
  ```

  Compress images before uploading (`image_picker`'s `maxWidth`/`imageQuality`, or `flutter_image_compress`), and validate type and size first.
- **Download:** `_dio.download(url, savePath, onReceiveProgress: …, cancelToken: …)`.
- **Per-request timeout:** `Options(receiveTimeout: const Duration(minutes: 2))` for a slow endpoint instead of raising the global timeout.
- **Idempotency key** for retry-safe POSTs: `Options(headers: {'Idempotency-Key': const Uuid().v4()})`, generated once per user action, not once per attempt.
- **No connection:** don't pre-check connectivity before a request. Just make the call and let `NetworkFailure` drive the UI; "connected to Wi-Fi" doesn't mean "has internet".
- **Android release:** `<uses-permission android:name="android.permission.INTERNET"/>` must be in `android/app/src/main/AndroidManifest.xml`. Debug builds get it automatically; release builds don't, and every request fails without it.

---

## 10. Authentication and session

### 10.1 Pieces

| Piece | Responsibility |
| --- | --- |
| `TokenStore` (core) | Reads and writes access and refresh tokens in secure storage |
| `SessionEvents` (core) | Broadcasts "session expired" from the interceptor |
| `AuthInterceptor` (core) | Adds the token, refreshes on 401, fires `SessionEvents` when the refresh fails |
| `auth` feature | Login and logout use cases, repository, `LoginCubit`, `AuthCubit` (app-wide) |
| Router | Redirects based on `AuthCubit` state through `refreshListenable` |

### 10.2 Token store and session events

```dart
// core/session/token_store.dart
@lazySingleton
class TokenStore {
  TokenStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> save({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }

  Future<bool> hasSession() async => (await readRefreshToken()) != null;
}
```

```dart
// core/session/session_events.dart
@lazySingleton
class SessionEvents {
  final _expired = StreamController<void>.broadcast();

  Stream<void> get expired => _expired.stream;

  void notifyExpired() => _expired.add(null);

  @disposeMethod
  Future<void> dispose() => _expired.close();
}
```

### 10.3 `AuthCubit` (app-wide)

```dart
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user});

  final AuthStatus status;
  final User? user;

  AuthState copyWith({AuthStatus? status, User? user, bool clearUser = false}) => AuthState(
    status: status ?? this.status,
    user: clearUser ? null : user ?? this.user,
  );

  @override
  List<Object?> get props => [status, user];
}

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._restoreSession, this._logout, this._sessionEvents) : super(const AuthState()) {
    _expiredSub = _sessionEvents.expired.listen((_) => _onExpired());
  }

  final RestoreSession _restoreSession; // reads tokens, optionally fetches /me
  final Logout _logout;
  final SessionEvents _sessionEvents;
  late final StreamSubscription<void> _expiredSub;

  /// Called once by AppStartupCubit.
  Future<void> restore() async {
    final result = await _restoreSession();
    emit(result.fold(
      (_) => state.copyWith(status: AuthStatus.unauthenticated, clearUser: true),
      (user) => user == null
          ? state.copyWith(status: AuthStatus.unauthenticated, clearUser: true)
          : state.copyWith(status: AuthStatus.authenticated, user: user),
    ));
  }

  /// Called by LoginCubit after a successful login.
  void authenticated(User user) => emit(state.copyWith(status: AuthStatus.authenticated, user: user));

  Future<void> logout() async {
    await _logout(); // calls the API (best effort), clears tokens and private caches
    emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
  }

  void _onExpired() {
    if (state.status == AuthStatus.unauthenticated) return;
    emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
  }

  @override
  Future<void> close() {
    _expiredSub.cancel();
    return super.close();
  }
}
```

The login screen has its own `LoginCubit` (form state, submit, field errors). It calls a `Login` use case and then `AuthCubit.authenticated(user)`. The router takes care of navigation; the login screen doesn't push anything itself.

**On logout**, clear everything private to the user: tokens, user-specific preferences, the image cache ([§16.3](#163-network-image-caching)), and any app-wide Cubit state that belongs to the user.

---

## 11. Local storage: preferences and secure storage

| Data | Where |
| --- | --- |
| Tokens, PINs, anything secret | `flutter_secure_storage` (Keychain / Keystore) |
| Language, theme, onboarding seen, simple flags | `shared_preferences` (`SharedPreferencesAsync`) |
| Everything else | The backend |

Storage is accessed only through a feature's local data source, wrapped by its repository like any other source.

```dart
// features/settings/data/datasources/settings_local_data_source.dart
@lazySingleton
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme_mode';

  Future<String?> readLanguage() => _prefs.getString(_languageKey);
  Future<void> writeLanguage(String code) => _prefs.setString(_languageKey, code);
  Future<String?> readThemeMode() => _prefs.getString(_themeKey);
  Future<void> writeThemeMode(String mode) => _prefs.setString(_themeKey, mode);
}
```

```dart
// features/settings/data/repositories/settings_repository_impl.dart
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<Either<Failure, AppLanguage?>> getLanguage() =>
      safeCall(() async => AppLanguage.tryFromCode(await _local.readLanguage()));

  @override
  Future<Either<Failure, Unit>> setLanguage(AppLanguage language) => safeCall(() async {
    await _local.writeLanguage(language.code);
    return unit;
  });
}
```

Namespace keys per feature (`settings.`, `auth.`, `onboarding.`) so features never collide.

---

## 12. Logging

One `AppLogger` interface backed by the `logger` package. Console output is readable in debug, and crash reporting can be plugged in later without touching callers.

### 12.1 `AppLogger`

```dart
// core/logging/app_logger.dart
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract class AppLogger {
  void debug(String message);
  void info(String message);
  void warning(String message, {Object? error, StackTrace? stackTrace});
  void error(String message, {Object? error, StackTrace? stackTrace});
}

@LazySingleton(as: AppLogger)
class ConsoleAppLogger implements AppLogger {
  ConsoleAppLogger()
    : _logger = Logger(
        // Verbose logs only in debug; release keeps warnings and errors.
        level: kReleaseMode ? Level.warning : Level.trace,
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 8,
          lineLength: 100,
          colors: true, // set false if the Xcode console shows raw escape codes
          printEmojis: true,
          dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
        ),
      );

  final Logger _logger;

  @override
  void debug(String message) => _logger.d(message);

  @override
  void info(String message) => _logger.i(message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    // Release: forward to a crash reporter here, for example
    // FirebaseCrashlytics.instance.recordError(error ?? message, stackTrace);
  }
}
```

### 12.2 Bloc observer

Logs every state change and every error thrown inside a Cubit.

```dart
// core/logging/app_bloc_observer.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_logger.dart';

class AppBlocObserver extends BlocObserver {
  AppBlocObserver(this._logger);

  final AppLogger _logger;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _logger.debug('🧊 ${bloc.runtimeType}\n'
        '  from: ${change.currentState}\n'
        '  to:   ${change.nextState}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.error('🧊 ${bloc.runtimeType} threw', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
```

Enable it in debug only (`main.dart`). States print through `Equatable`'s `toString`; add `@override bool get stringify => true;` to state classes for readable output, and keep secrets out of states.

### 12.3 Network log interceptor

Logs each request and its response or error as a readable block: method, full URL with query, headers (secrets masked), pretty-printed JSON body (truncated), status and duration. It is added only when `!kReleaseMode`.

```dart
// core/network/interceptors/network_log_interceptor.dart
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';

class NetworkLogInterceptor extends Interceptor {
  NetworkLogInterceptor(this._logger, {this.maxBodyChars = 3000});

  final AppLogger _logger;
  final int maxBodyChars;

  static const _startKey = 'logStartedAt';
  static const _redactedHeaders = {'authorization', 'cookie', 'set-cookie', 'x-api-key'};
  static const _redactedFields = {
    'password', 'password_confirmation', 'token', 'access_token', 'refresh_token',
    'otp', 'pin', 'card_number', 'cvv', 'secret',
  };
  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;
    _logger.debug([
      '➡️  ${options.method} ${options.uri}',
      'Headers: ${_headers(options.headers)}',
      if (options.data != null) 'Body:\n${_body(options.data)}',
    ].join('\n'));
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    _logger.debug([
      '✅ ${response.statusCode} ${o.method} ${o.uri} (${_elapsed(o)})',
      'Body:\n${_body(response.data)}',
    ].join('\n'));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    _logger.warning([
      '❌ ${err.response?.statusCode ?? err.type.name} ${o.method} ${o.uri} (${_elapsed(o)})',
      if (err.message != null) 'Message: ${err.message}',
      if (err.response?.data != null) 'Body:\n${_body(err.response?.data)}',
    ].join('\n'));
    handler.next(err);
  }

  String _elapsed(RequestOptions o) {
    final start = o.extra[_startKey] as int?;
    return start == null ? '?ms' : '${DateTime.now().millisecondsSinceEpoch - start}ms';
  }

  String _headers(Map<String, dynamic> headers) => {
    for (final e in headers.entries)
      e.key: _redactedHeaders.contains(e.key.toLowerCase()) ? '***' : e.value,
  }.toString();

  String _body(Object? data) {
    if (data is FormData) {
      return 'FormData(fields: ${data.fields.map((f) => f.key).toList()}, '
          'files: ${data.files.map((f) => f.key).toList()})';
    }
    final text = switch (data) {
      Map<String, dynamic>() || List<dynamic>() => _encoder.convert(_redact(data)),
      _ => '$data',
    };
    return text.length > maxBodyChars
        ? '${text.substring(0, maxBodyChars)}… (${text.length} chars)'
        : text;
  }

  Object? _redact(Object? value) => switch (value) {
    Map<String, dynamic>() => {
      for (final e in value.entries)
        e.key: _redactedFields.contains(e.key.toLowerCase()) ? '***' : _redact(e.value),
    },
    List<dynamic>() => [for (final v in value) _redact(v)],
    _ => value,
  };
}
```

Sample console output:

```text
┌───────────────────────────────────────────────
│ 12:04:31.512 (+0:00:02.114)
├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
│ 🐛 ➡️  GET https://api.example.com/v1/products?page=1
│ 🐛 Headers: {Accept: application/json, Accept-Language: ar, Authorization: ***}
└───────────────────────────────────────────────
┌───────────────────────────────────────────────
│ 🐛 ✅ 200 GET https://api.example.com/v1/products?page=1 (182ms)
│ 🐛 Body:
│ 🐛 { "items": [ { "id": "p1", "name": "…" } ], "page": 1, "has_more": true }
└───────────────────────────────────────────────
```

### 12.4 In-app network inspector (dev and staging builds)

To browse requests on a test device without a debugger (useful for QA), add an in-app inspector such as `talker_flutter` + `talker_dio_logger`, opened from a hidden debug menu. Keep it behind `AppLogger` and out of production builds (`if (!Env.isProd)`).

### 12.5 Logging rules

- Never log passwords, tokens, OTPs, PINs, card numbers, API keys or personal data. Extend the redaction lists for your domain.
- Debug logs are off in release, and the network interceptor isn't even added in release.
- Use levels deliberately: `debug` for flow, `info` for milestones, `warning` for recoverable problems, `error` for bugs and crashes.
- No `print` or `debugPrint` in app code (`avoid_print` lint). Everything goes through `AppLogger`.
- Navigation is logged by `go_router`'s `debugLogDiagnostics: !kReleaseMode`.

---

## 13. Routing with go_router

**One** central router in `core/routing/app_router.dart`. Widgets don't make navigation decisions beyond calling `context.push`/`context.go` with a route constant.

### 13.1 Router

```dart
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  debugLogDiagnostics: !kReleaseMode,
  refreshListenable: GoRouterRefreshStream(getIt<AuthCubit>().stream),
  redirect: _guard,
  errorBuilder: (context, state) => const NotFoundPage(), // unknown routes, bad deep links
  routes: [
    GoRoute(path: OnboardingRoutes.onboarding, builder: (_, __) => const OnboardingPage()),
    GoRoute(path: AuthRoutes.login, builder: (_, __) => const LoginPage()),
    // Bottom navigation: each branch keeps its own Navigator and back stack.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (_, __) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: ProductsRoutes.list,
            builder: (_, __) => const ProductsPage(),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const CreateProductPage()),
              GoRoute(
                path: ':id',
                builder: (_, state) => ProductDetailPage(productId: state.pathParameters['id']!),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: SettingsRoutes.settings, builder: (_, __) => const SettingsPage()),
        ]),
      ],
    ),
  ],
);
```

### 13.2 Route constants per feature

Each feature owns its paths in `presentation/<feature>_routes.dart`. Never type a path string in a widget.

```dart
abstract final class ProductsRoutes {
  static const list = '/products';
  static const create = '/products/new';
  static String detail(String id) => '/products/$id';
}

context.push(ProductsRoutes.detail(product.id)); // onto the stack
context.go(SettingsRoutes.settings);             // replace / switch branch
context.pop(result);                             // back, optionally with a result
```

- Pass IDs through path and query parameters. Use `extra` only for optional data: it is lost on deep links and app restore, so the page must work from the ID alone.
- To get a result back: `final created = await context.push<bool>(ProductsRoutes.create);`

### 13.3 Guards

```dart
String? _guard(BuildContext context, GoRouterState state) {
  final auth = getIt<AuthCubit>().state.status;
  final onboardingDone = getIt<OnboardingCubit>().state.isDone;
  final loc = state.matchedLocation;

  if (!onboardingDone) {
    return loc == OnboardingRoutes.onboarding ? null : OnboardingRoutes.onboarding;
  }
  if (auth == AuthStatus.unknown) return null; // startup hasn't finished; the splash covers this
  final onLogin = loc == AuthRoutes.login;
  if (auth == AuthStatus.unauthenticated) return onLogin ? null : AuthRoutes.login;
  if (onLogin) return '/';
  return null;
}
```

```dart
// core/routing/router_refresh_stream.dart
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
```

The router is mounted only after startup is ready ([§17](#17-app-startup-and-the-app-widget)), so redirects always see settled state. To keep a deep link through login, add `?from=${state.uri}` when redirecting to login and `go` there after authenticating.

### 13.4 Responsive shell

`MainShell` picks the layout from the Material window size class, measured by available width:

- below 600dp: a bottom `NavigationBar`, content at full width;
- 600dp and up: a `NavigationRail` on the leading edge, content centered and capped at `AppBreakpoints.maxContentWidth`.

Both widgets mirror automatically under RTL. Switch branches with `navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex)` so tapping the active tab returns to its root.

### 13.5 Navigating from outside widgets

Push-notification taps, deep links and share intents get `appRouter` at startup and call `appRouter.push(...)`. There is only ever one navigation system.

### 13.6 Unsaved changes

Forms with unsaved input wrap their page in `PopScope(canPop: !state.isDirty, onPopInvokedWithResult: …)` and ask for confirmation with the shared confirm dialog.

---

## 14. Localization and RTL

Generated localization with `gen_l10n`, Arabic + English, ARB files in `lib/core/l10n/`.

### 14.1 Setup

```yaml
# pubspec.yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: any   # pinned by flutter_localizations
flutter:
  generate: true
```

```yaml
# l10n.yaml
arb-dir: lib/core/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
nullable-getter: false   # AppLocalizations.of(context) is non-null
```

Generated files land next to the ARBs; exclude them from analysis. They regenerate on `flutter pub get` and `flutter run`, or with `flutter gen-l10n`.

### 14.2 ARB files

```json
{
  "@@locale": "en",
  "appTitle": "My App",
  "productsTitle": "Products",
  "productsCount": "{count, plural, =0{No products} =1{1 product} other{{count} products}}",
  "@productsCount": { "placeholders": { "count": { "type": "int" } } },
  "greeting": "Hello {name}",
  "@greeting": { "placeholders": { "name": { "type": "String" } } },
  "commonRetry": "Retry",
  "errorNetwork": "No internet connection. Check your network and try again.",
  "errorTimeout": "The server took too long to respond. Try again.",
  "errorServer": "Something went wrong on our side. Try again later.",
  "errorSessionExpired": "Your session has ended. Please sign in again.",
  "errorUnknown": "Something went wrong. Try again."
}
```

```json
{
  "@@locale": "ar",
  "appTitle": "تطبيقي",
  "productsTitle": "المنتجات",
  "productsCount": "{count, plural, =0{لا توجد منتجات} =1{منتج واحد} =2{منتجان} few{{count} منتجات} many{{count} منتجًا} other{{count} منتج}}",
  "greeting": "أهلًا {name}",
  "commonRetry": "إعادة المحاولة",
  "errorNetwork": "لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.",
  "errorTimeout": "استغرق الخادم وقتًا طويلًا للرد. حاول مرة أخرى.",
  "errorServer": "حدث خطأ من جهتنا. حاول لاحقًا.",
  "errorSessionExpired": "انتهت جلستك. سجّل الدخول مرة أخرى.",
  "errorUnknown": "حدث خطأ ما. حاول مرة أخرى."
}
```

- Arabic plurals need `zero/one/two/few/many/other`; don't copy the English structure.
- Key naming: `<feature><Thing>` (`productsTitle`, `productNameRequired`); shared keys start with `common`, errors with `error`, field errors with `field`.

### 14.3 Accessor

```dart
// core/l10n/l10n_extension.dart
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

// Text(context.l10n.productsTitle)
```

### 14.4 Switching language

- `SettingsCubit` (app-wide `@lazySingleton`) holds `language` and `themeMode`. `changeLanguage()` emits first, so the switch is instant, then persists through a use case. It also updates `LocaleHolder` so API calls send the new `Accept-Language`.
- First launch: the device language if it's Arabic or English, otherwise English.
- `MaterialApp.router` sits inside a `BlocBuilder<SettingsCubit, SettingsState>` with `buildWhen` on language and theme only ([§17.2](#172-the-app-widget)).
- Switching language must not reset navigation; `StatefulShellRoute` keeps each branch's stack.

### 14.5 Numbers, dates, money

- All date formatting goes through one `AppDateFormatter` built on `intl`'s `DateFormat` with the current locale. Show server UTC timestamps in local time with `dateTime.toLocal()`.
- All money formatting goes through one `MoneyFormatter` using `NumberFormat.currency(locale: …, symbol: …)`. Never concatenate amount and currency strings.
- Store money as integer minor units, never `double`.
- **Digits in Arabic:** `intl` uses Eastern Arabic digits (٠-٩) by default for `ar`. If the product wants Western digits, format with the locale `ar_u_nu_latn` through one helper used by every formatter:

  ```dart
  String numeralLocaleFor(String languageCode) =>
      languageCode == 'ar' ? 'ar_u_nu_latn' : languageCode;
  ```

### 14.6 RTL rules

- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `BorderRadiusDirectional` and `TextAlign.start`/`end`. Avoid `left` and `right`.
- Directional icons must flip. Material's back arrow adapts on its own; for custom chevrons and arrows, check `Directionality.of(context)` or use `Transform.flip(flipX: isRtl, …)`.
- LTR values inside Arabic text (phone numbers, codes, emails) may need `Directionality(textDirection: TextDirection.ltr, child: …)`.
- No `letterSpacing` on Arabic text: it pulls the joined letters apart.
- Test important screens in both `ar` and `en` ([§20, step 5](#step-5-widget-test-the-view)).
- **No hardcoded user-facing strings.** `Text('Add')` is prohibited.

---

## 15. Design system, theme and colors

Everything visual lives in `lib/core/design_system/`.

### 15.1 Tokens

```dart
// core/design_system/tokens.dart

/// Seed and brand colors: the ONLY place raw Color(0x…) values are allowed.
/// Widgets never read AppColors directly; they read the theme
/// (context.colors / context.semanticColors).
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF1F6F5C);
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF1A7347);
  static const Color warning = Color(0xFF8D5A09);
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32, xxl = 48;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 8, md = 12, lg = 16, pill = 999;
}

class AppSizes {
  const AppSizes._();

  static const double minTouchTarget = 48;
  static const double iconSm = 16, iconMd = 24, iconLg = 32;
}

class AppDurations {
  const AppDurations._();

  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
}

/// Material window size classes, measured by available width.
class AppBreakpoints {
  const AppBreakpoints._();

  static const double medium = 600, expanded = 840, maxContentWidth = 720;
}

/// One type scale, written into ThemeData.textTheme so custom widgets and
/// Material components share it.
class AppTypography {
  const AppTypography._();

  static const headline = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24);
  static const title = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 24 / 18);
  static const body = TextStyle(fontSize: 16, height: 24 / 16);
  static const bodyMuted = TextStyle(fontSize: 14, height: 20 / 14); // color set at the call site
  static const label = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 16 / 12);
  static const amount = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()], // aligned digits for money
  );
}
```

### 15.2 Semantic colors Material doesn't have: `ThemeExtension`

```dart
// core/design_system/app_theme.dart
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
  });

  final Color success, successSurface, warning, warningSurface;

  static const light = AppSemanticColors(
    success: AppColors.success,
    successSurface: Color(0xFFE4F5EC),
    warning: AppColors.warning,
    warningSurface: Color(0xFFFCEFDB),
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF4ADE93),
    successSurface: Color(0xFF1C3B2C),
    warning: Color(0xFFF2B84B),
    warningSurface: Color(0xFF3B2E13),
  );

  @override
  AppSemanticColors copyWith({Color? success, Color? successSurface, Color? warning, Color? warningSurface}) =>
      AppSemanticColors(
        success: success ?? this.success,
        successSurface: successSurface ?? this.successSurface,
        warning: warning ?? this.warning,
        warningSurface: warningSurface ?? this.warningSurface,
      );

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors => Theme.of(this).extension<AppSemanticColors>()!;
}
```

### 15.3 Themes

```dart
ThemeData _buildTheme(Brightness brightness, AppSemanticColors semantic) {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: brightness);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: FontFamily.cairo);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall!.merge(AppTypography.headline),
      titleMedium: base.textTheme.titleMedium!.merge(AppTypography.title),
      bodyLarge: base.textTheme.bodyLarge!.merge(AppTypography.body),
      bodyMedium: base.textTheme.bodyMedium!.merge(AppTypography.bodyMuted),
      labelMedium: base.textTheme.labelMedium!.merge(AppTypography.label),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface, foregroundColor: scheme.onSurface, elevation: 0),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    extensions: [semantic],
  );
}

ThemeData buildLightTheme() => _buildTheme(Brightness.light, AppSemanticColors.light);
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark, AppSemanticColors.dark);
```

Theme mode (light, dark or system) is held by `SettingsCubit` and persisted like the language.

### 15.4 Shared components

These live in `core/design_system/components/`:

| Component | Notes |
| --- | --- |
| `AppButton` | Primary action. `isLoading` shows a spinner **and** disables the button (double-tap protection). Min height 48 |
| `AppTextField` | Label, `errorText`, keyboard type, show/hide toggle for passwords |
| `AppCard` | Standard surface, radius and padding |
| `AppEmptyView` | Icon, message, optional action |
| `AppErrorView` | Message + retry ([§6.8](#68-errors-in-the-ui)) |
| `showAppConfirmDialog` | Returns `Future<bool>`; the destructive variant colors the confirm button |
| `AppNetworkImage` | The only way to show remote images ([§16.3](#163-network-image-caching)) |
| `AppScaffold` / `AppTopBar` | Optional wrappers when every screen shares the same chrome |

```dart
class AppButton extends StatelessWidget {
  const AppButton({required this.label, required this.onPressed, super.key, this.isLoading = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
    child: FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      child: isLoading
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpacing.sm)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    ),
  );
}
```

### 15.5 Design rules

- No raw `Color(0x…)`, font sizes, paddings or radii in feature code. Use `context.colors.*`, `context.semanticColors.*`, `context.textTheme.*`, `AppSpacing.*` and `AppRadius.*`.
- A component moves into the design system only once two or more features use it.
- Touch targets are at least 48dp; text meets WCAG AA contrast in both themes; meaning is never carried by color alone; icon-only widgets get semantic labels.
- Respect large system font sizes: use minimum heights rather than fixed heights, and let text wrap or ellipsize.
- Animations communicate state. Prefer implicit animations (`AnimatedSwitcher`, `AnimatedSize`) and respect `MediaQuery.disableAnimationsOf(context)`.

---

## 16. Assets: generated references and image caching

### 16.1 Asset folders

```text
assets/
├── images/          onboarding.png   (+ 2.0x/onboarding.png, 3.0x/onboarding.png)
├── icons/           home.svg, cart.svg
├── animations/      loading.json     (Lottie, optional)
└── fonts/           Cairo-Regular.ttf, Cairo-Bold.ttf
```

File names are `snake_case`. Export PNGs at 1x, 2x and 3x (Flutter picks the right one), use SVG for icons, and compress images before committing.

### 16.2 Generated asset references (`flutter_gen`)

Without it, asset paths are strings and typos fail at runtime. With it, every asset is a typed, autocompleted constant.

```bash
flutter pub add flutter_svg
flutter pub add --dev flutter_gen_runner build_runner
```

```yaml
# pubspec.yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/animations/
  fonts:
    - family: Cairo
      fonts:
        - asset: assets/fonts/Cairo-Regular.ttf
        - asset: assets/fonts/Cairo-Bold.ttf
          weight: 700

flutter_gen:
  output: lib/core/gen/
  line_length: 100
  integrations:
    flutter_svg: true
    # lottie: true
```

The same command that generates DI also generates assets:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Usage:

```dart
import '../../../../core/gen/assets.gen.dart';
import '../../../../core/gen/fonts.gen.dart';

Assets.images.onboarding.image(width: 240, fit: BoxFit.contain);
Assets.icons.home.svg(
  width: AppSizes.iconMd,
  colorFilter: ColorFilter.mode(context.colors.primary, BlendMode.srcIn),
);
Assets.images.onboarding.path;       // when a String path is needed
Assets.images.onboarding.provider(); // ImageProvider
const TextStyle(fontFamily: FontFamily.cairo);
```

Exclude `lib/core/gen/**` from analysis.

**Precache** images shown on the first frames (onboarding, login header) to avoid a flash:

```dart
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  precacheImage(Assets.images.onboarding.provider(), context);
}
```

### 16.3 Network image caching

```bash
flutter pub add cached_network_image flutter_cache_manager
```

**One cache manager** for the app:

```dart
// core/design_system/images/app_image_cache_manager.dart
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AppImageCacheManager extends CacheManager with ImageCacheManager {
  AppImageCacheManager()
    : super(Config(
        key,
        stalePeriod: const Duration(days: 14), // re-download after 14 days
        maxNrOfCacheObjects: 400,              // disk cache cap
      ));

  static const key = 'appImageCache';
}
```

**One image widget** for every feature:

```dart
// core/design_system/images/app_network_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../di/injection.dart';
import '../app_theme.dart';
import '../tokens.dart';
import 'app_image_cache_manager.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.md,
    this.headers,
    this.semanticLabel,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final Map<String, String>? headers; // for example auth headers for private images
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: context.colors.surfaceContainerHighest);
    final url = this.url;
    // Decode at display size, not original size: a big memory saving in lists.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = width == null ? null : (width! * dpr).round();

    return Semantics(
      label: semanticLabel,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: url == null || url.isEmpty
              ? placeholder
              : CachedNetworkImage(
                  imageUrl: url,
                  cacheManager: getIt<AppImageCacheManager>(),
                  httpHeaders: headers,
                  fit: fit,
                  memCacheWidth: cacheWidth,
                  fadeInDuration: AppDurations.fast,
                  placeholder: (_, __) => placeholder,
                  errorWidget: (_, __, ___) => ColoredBox(
                    color: context.colors.surfaceContainerHighest,
                    child: Icon(Icons.broken_image_outlined, color: context.colors.onSurfaceVariant),
                  ),
                ),
        ),
      ),
    );
  }
}
```

Rules:

- Never use `Image.network` directly. Always use `AppNetworkImage`.
- Give list thumbnails a `width` so `memCacheWidth` applies. Decoding a 4000px photo into a 64px avatar is the most common memory problem in Flutter lists.
- Optional in-memory cap in `main()`: `PaintingBinding.instance.imageCache.maximumSizeBytes = 150 << 20;`
- On logout, clear private images: `await getIt<AppImageCacheManager>().emptyCache();`
- Prefer the backend serving resized variants (`?w=200`) for thumbnails.

---

## 17. App startup and the app widget

### 17.1 `main.dart`

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(environment: Env.environment); // registration only, no I/O

  final logger = getIt<AppLogger>();
  if (!kReleaseMode) Bloc.observer = AppBlocObserver(logger);
  _installGlobalErrorHandlers(logger); // §6.9

  final startup = getIt<AppStartupCubit>();
  unawaited(startup.start());
  unawaited(startup.whenReady.then((_) {
    // Services that need a ready app: push-notification taps, deep links…
    // for example getIt<NotificationTapRouter>().start(appRouter);
  }));

  runApp(const App());
}
```

### 17.2 The app widget

```dart
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
      BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
      BlocProvider<AppStartupCubit>.value(value: getIt<AppStartupCubit>()),
    ],
    child: BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (p, c) => p.language != c.language || p.themeMode != c.themeMode,
      builder: (context, settings) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: settings.themeMode.toFlutter(),
        locale: Locale(settings.language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: (locale, _) =>
            locale?.languageCode == 'ar' ? const Locale('ar') : const Locale('en'),
        routerConfig: appRouter,
        scaffoldMessengerKey: appScaffoldMessengerKey, // snackbars from outside a page, if ever needed
        builder: (context, child) => AppStartupGate(child: child!),
      ),
    ),
  );
}
```

### 17.3 Startup cubit and splash gate

`AppStartupCubit` (`@lazySingleton`) runs the startup I/O while a splash is visible:

1. `SettingsCubit.initialize()` (language, theme).
2. `OnboardingCubit.initialize()` (seen or not).
3. `AuthCubit.restore()` (tokens → authenticated or not).

Requirements:

- **Idempotent:** calling `start()` twice returns the same in-flight future.
- **Timeout** per attempt (for example 10 seconds), leading to a failed state with retry.
- **Memoized steps:** a retry re-runs only the steps that failed.
- **Stale-attempt guard:** an attempt counter, so a timed-out attempt that finishes late can't overwrite the current one.
- A `whenReady` future, so `main.dart` can start late services.

`AppStartupGate` shows the splash while preparing, an error with retry if startup failed, and the router's `child` once ready. Because the router renders only after startup, every redirect sees settled state.

Native splash colors (Android `launch_background`, iOS `LaunchScreen`) match the Flutter splash, so there's no flash between them; `flutter_native_splash` generates them.

Permissions (camera, notifications, location) are requested **when the feature needs them**, with an explanation first, never all at startup.

---

## 18. Environments and secrets

Compile-time configuration through `--dart-define-from-file`. The real files are git-ignored; only the example is committed.

```json
{
  "APP_ENV": "dev",
  "API_BASE_URL": "https://api-dev.example.com",
  "APP_VERSION": "1.0.0"
}
```

```dart
// core/config/env.dart — the ONLY file in lib/ that reads these values
abstract final class Env {
  static const environment = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.0.0');

  static bool get isProd => environment == 'prod';
  static bool get isConfigured => apiBaseUrl.isNotEmpty;
}
```

```bash
flutter run --dart-define-from-file=config/env.dev.json
flutter build apk --release --dart-define-from-file=config/env.prod.json
flutter build appbundle --release --dart-define-from-file=config/env.prod.json
flutter build ipa --release --dart-define-from-file=config/env.prod.json
```

`.vscode/launch.json`:

```json
{
  "configurations": [
    { "name": "dev", "request": "launch", "type": "dart",
      "args": ["--dart-define-from-file=config/env.dev.json"] },
    { "name": "staging", "request": "launch", "type": "dart",
      "args": ["--dart-define-from-file=config/env.staging.json"] },
    { "name": "prod (profile)", "request": "launch", "type": "dart", "flutterMode": "profile",
      "args": ["--dart-define-from-file=config/env.prod.json"] }
  ]
}
```

`.gitignore` additions:

```text
config/*.json
!config/*.example.json
android/key.properties
android/app/*.jks
android/app/*.keystore
```

**Feature flags** that hide unfinished features live in `core/config/feature_flags.dart` as `const bool` values, each owned by the feature it gates. While a flag is off, no route or button leads to that feature.

Rules:

- No secrets in source. Only client-safe values go in `dart-define` (they can be extracted from the binary). Real secrets (third-party API keys, signing keys) stay on the backend.
- Tokens and PINs live in secure storage, never in `SharedPreferences`.
- **Flavors** (Android `productFlavors` + iOS schemes) are needed only if dev and prod must be installed side by side with different bundle IDs. Otherwise env files are enough.

---

## 19. Android and iOS platform setup

### 19.1 Shared

- Pin Flutter with **FVM** (`.fvmrc` → `{"flutter": "<version>"}`) and use the same version in CI.
- App icon: `flutter_launcher_icons` (`flutter_launcher_icons.yaml`), then `dart run flutter_launcher_icons`.
- Native splash: `flutter_native_splash`, then `dart run flutter_native_splash:create`.
- The version lives only in `pubspec.yaml` (`version: 1.2.0+4` = name + build number); both platforms read it.
- Localize the app's display name per platform (Android `values-ar/strings.xml`, iOS `InfoPlist.strings`).

### 19.2 Android

- Kotlin DSL `android/app/build.gradle.kts`. `compileSdk`, `minSdk` and `targetSdk` come from `flutter.*`; raise `minSdk` explicitly only when a plugin requires it (`flutter_secure_storage` needs 23+).
- **Release signing:** the keystore path and passwords go in git-ignored `android/key.properties`. Gradle uses them when present and falls back to debug signing otherwise, so other machines can still build. In CI, decode the keystore from a secret.
- R8 is on for release; add keep rules to `proguard-rules.pro` when a plugin needs them.
- Predictive back: `android:enableOnBackInvokedCallback="true"` on `<application>`, paired with `PredictiveBackPageTransitionsBuilder` in the theme.
- **`INTERNET` permission** in the main manifest (required for release builds).
- Declare only the permissions you use.
- Cleartext HTTP stays off. To reach a local API from the emulator, use `http://10.0.2.2:<port>` with a **debug-only** `network_security_config.xml` in `src/debug/`.
- Per-app language (Android 13+): add `android:localeConfig="@xml/locales_config"` listing `en` and `ar`.

### 19.3 iOS

- Set the deployment target in the Xcode project and the `Podfile` (`platform :ios, '<version>'`).
- Add an `Info.plist` usage description for every permission you request (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSFaceIDUsageDescription`, `NSLocationWhenInUseUsageDescription`…), localized in `ar.lproj/InfoPlist.strings` and `en.lproj/InfoPlist.strings`.
- Add `CFBundleLocalizations` with `en` and `ar` to `Info.plist`, so iOS knows the app supports Arabic (per-app language in Settings, system dialogs in the right language).
- App Transport Security: HTTPS only, no `NSAllowsArbitraryLoads`.
- Keychain: `KeychainAccessibility.first_unlock_this_device` keeps tokens out of iCloud backups and device transfers while staying readable after the first unlock.
- After adding a plugin, run `cd ios && pod install` (Flutter usually does it for you).
- Push notifications need the Push capability and an APNs key; background work needs the matching Background Modes.

---

## 20. Testing (optional, step by step)

Tests are **optional per feature**. When you decide to test a feature, go through these steps **in order**: each is cheaper than the next and catches most bugs early. Stop wherever you like; step 1 alone is already worth having.

Dev packages:

```bash
flutter pub add --dev bloc_test mocktail
flutter pub add --dev http_mock_adapter   # fake Dio responses (step 3b)
flutter pub add --dev fake_async          # control timers: debounce, retry delays
```

Test files mirror `lib/` exactly: `lib/features/products/domain/usecases/get_products.dart` → `test/features/products/domain/usecases/get_products_test.dart`.

### Step 1: Use case

Pure Dart with a mocked repository. Tests the business rules.

```dart
class _MockRepo extends Mock implements ProductsRepository {}

void main() {
  late _MockRepo repo;
  late CreateProduct createProduct;

  setUp(() {
    repo = _MockRepo();
    createProduct = CreateProduct(repo);
  });

  test('rejects an empty name without calling the repository', () async {
    final result = await createProduct(name: '  ', priceMinor: 100);
    expect(result, const Left<Failure, Product>(ProductNameRequiredFailure()));
    verifyNever(() => repo.createProduct(name: any(named: 'name'), priceMinor: any(named: 'priceMinor')));
  });

  test('trims the name and forwards it to the repository', () async {
    const tea = Product(id: 'p1', name: 'Tea', priceMinor: 100);
    when(() => repo.createProduct(name: 'Tea', priceMinor: 100)).thenAnswer((_) async => const Right(tea));
    expect(await createProduct(name: ' Tea ', priceMinor: 100), const Right<Failure, Product>(tea));
  });
}
```

### Step 2: DTO and mapper

Keep real API payloads in `test/fixtures/`.

```dart
// test/helpers/fixture_reader.dart
String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

test('ProductDto parses the API payload and maps to domain', () {
  final json = jsonDecode(fixture('product.json')) as Map<String, dynamic>;
  expect(
    ProductDto.fromJson(json).toDomain(),
    const Product(id: 'p1', name: 'Tea', priceMinor: 2500),
  );
});
```

### Step 3a: Repository error mapping

Mock the data source and check that each exception becomes the right `Failure`.

```dart
class _MockRemote extends Mock implements ProductsRemoteDataSource {}

DioException dioError(DioExceptionType type, {int? status, Object? data}) {
  final ro = RequestOptions(path: '/v1/products');
  return DioException(
    requestOptions: ro,
    type: type,
    response: status == null ? null : Response<dynamic>(requestOptions: ro, statusCode: status, data: data),
  );
}

void main() {
  late _MockRemote remote;
  late ProductsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = ProductsRepositoryImpl(remote);
  });

  test('connection error → NetworkFailure', () async {
    when(() => remote.fetchProducts(page: 1)).thenThrow(dioError(DioExceptionType.connectionError));
    expect((await repository.getProducts()).getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('422 → ServerValidationFailure with field errors', () async {
    when(() => remote.createProduct(name: 'x', priceMinor: 1)).thenThrow(
      dioError(
        DioExceptionType.badResponse,
        status: 422,
        data: {'code': 'validation', 'errors': {'name': 'taken'}},
      ),
    );
    final failure = (await repository.createProduct(name: 'x', priceMinor: 1)).getLeft().toNullable();
    expect(failure, isA<ServerValidationFailure>());
    expect((failure! as ServerValidationFailure).fieldErrors, {'name': 'taken'});
  });

  test('unexpected JSON shape → ParsingFailure', () async {
    when(() => remote.fetchProduct('p1')).thenThrow(TypeError());
    expect((await repository.getProduct('p1')).getLeft().toNullable(), isA<ParsingFailure>());
  });
}
```

`ApiErrorMapper` itself is also worth one test file, with one test per status code and exception type.

### Step 3b: Remote data source (optional)

Checks paths, query parameters and parsing against a fake Dio:

```dart
test('fetchProducts calls GET /v1/products?page=1 and parses items', () async {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
  DioAdapter(dio: dio).onGet(
    '/v1/products',
    (server) => server.reply(200, {'items': <dynamic>[], 'page': 1, 'has_more': false}),
    queryParameters: {'page': 1},
  );
  final result = await ProductsRemoteDataSourceImpl(dio).fetchProducts(page: 1);
  expect(result.items, isEmpty);
});
```

### Step 4: Cubit

Mock the use cases and assert the **exact** sequence of states.

```dart
class _MockGetProducts extends Mock implements GetProducts {}

class _MockDeleteProduct extends Mock implements DeleteProduct {}

void main() {
  late _MockGetProducts getProducts;
  late _MockDeleteProduct deleteProduct;
  const tea = Product(id: 'p1', name: 'Tea', priceMinor: 2500);

  setUp(() {
    getProducts = _MockGetProducts();
    deleteProduct = _MockDeleteProduct();
  });

  ProductsCubit build() => ProductsCubit(getProducts, deleteProduct);

  blocTest<ProductsCubit, ProductsState>(
    'load: loading → ready',
    setUp: () => when(() => getProducts(page: 1)).thenAnswer((_) async => const Right([tea])),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProductsState(),
      ProductsState(status: ProductsStatus.ready, products: [tea]),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load: empty list → empty',
    setUp: () => when(() => getProducts(page: 1)).thenAnswer((_) async => const Right([])),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProductsState(),
      ProductsState(status: ProductsStatus.empty, hasMore: false),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load: the failure is kept for the UI',
    setUp: () => when(() => getProducts(page: 1)).thenAnswer((_) async => const Left(NetworkFailure('x'))),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProductsState(),
      ProductsState(status: ProductsStatus.failure, failure: NetworkFailure('x')),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'delete ignores a second tap while the first is in flight',
    setUp: () => when(() => deleteProduct('p1')).thenAnswer((_) async => const Right(unit)),
    seed: () => const ProductsState(status: ProductsStatus.ready, products: [tea]),
    build: build,
    act: (cubit) => cubit..delete('p1')..delete('p1'),
    verify: (_) => verify(() => deleteProduct('p1')).called(1),
  );
}
```

> A Cubit doesn't emit a state equal to the current one (except for its very first emission), so the first `ProductsState()` above is the loading emission. Keep this in mind when writing expectations.

### Step 5: Widget test the View

Pump the **View** with a `MockCubit`, so no DI is needed. Render it in Arabic and English, light and dark.

```dart
// test/helpers/pump_app.dart
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpWidget(MaterialApp(
    locale: locale,
    theme: buildLightTheme(),
    darkTheme: buildDarkTheme(),
    themeMode: themeMode,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ));
}
```

```dart
class _MockProductsCubit extends MockCubit<ProductsState> implements ProductsCubit {}

void main() {
  late _MockProductsCubit cubit;
  const tea = Product(id: 'p1', name: 'Tea', priceMinor: 2500);

  setUp(() => cubit = _MockProductsCubit());

  Widget view() => BlocProvider<ProductsCubit>.value(value: cubit, child: const ProductsView());

  testWidgets('failure shows the message and retry calls load', (tester) async {
    when(() => cubit.state).thenReturn(
      const ProductsState(status: ProductsStatus.failure, failure: NetworkFailure('x')),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    await tester.pumpApp(view());
    expect(find.text('No internet connection. Check your network and try again.'), findsOneWidget);
    await tester.tap(find.byKey(AppErrorView.retryKey));
    verify(() => cubit.load()).called(1);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('renders without overflow: $locale $mode', (tester) async {
        when(() => cubit.state).thenReturn(
          const ProductsState(status: ProductsStatus.ready, products: [tea], hasMore: false),
        );
        await tester.pumpApp(view(), locale: locale, themeMode: mode);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
```

### Step 6: Integration test (optional, critical flows only)

`integration_test/<flow>_test.dart` runs the real app on a device or emulator. Keep it for flows that must never break (login, checkout, the main create flow). Run against a fake data source registered under a `test` DI environment, or a mock server, so results are deterministic.

```bash
flutter test integration_test/login_flow_test.dart -d <device-id>
```

### Optional extras

- **Golden tests** for design-system components in RTL and dark mode (`matchesGoldenFile`), to catch visual regressions.
- **Interceptor tests** with `http_mock_adapter`: 401 → refresh → replay; a failed refresh fires `SessionEvents`; retry happens only for idempotent requests (use `fake_async` for the delays).

### Commands and helpers

```bash
flutter test                                    # everything
flutter test test/features/products             # one feature
flutter test --coverage && genhtml coverage/lcov.info -o coverage/html   # needs lcov installed
```

Useful helpers in `test/helpers/`: `pump_app.dart`, `fixture_reader.dart`, `FakeClock implements AppClock`, `dio_error.dart`. Call `registerFallbackValue(...)` in `setUpAll` for custom types used with `any()`.

---

## 21. Tooling, lints and CI

### 21.1 `analysis_options.yaml`

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.config.dart"
    - "lib/core/gen/**"
    - "lib/core/l10n/app_localizations*.dart"
    - build/**

linter:
  rules:
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_locals
    - avoid_print
    - require_trailing_commas
    - unawaited_futures
    - prefer_single_quotes
    - always_declare_return_types
    - avoid_dynamic_calls
    - use_build_context_synchronously
```

### 21.2 Everyday commands

```bash
fvm flutter pub get
dart run build_runner build --delete-conflicting-outputs   # DI + assets (+ JSON if used)
flutter gen-l10n                                           # translations
dart format .
flutter analyze
flutter test
```

### 21.3 CI (GitHub Actions)

```yaml
name: CI
on:
  push: { branches: [main] }
  pull_request: { branches: [main] }
concurrency: { group: ci-${{ github.ref }}, cancel-in-progress: true }
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: subosito/flutter-action@v2
        with: { flutter-version: "<same as .fvmrc>", channel: stable, cache: true }
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs   # skip if generated files are committed
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test --reporter=github
```

A release workflow can build a signed APK or AAB on version tags (`on: push: tags: ['v*']`), decoding the keystore and `key.properties` from repository secrets.

**Generated code:** either commit generated files (`injection.config.dart`, the l10n output, `assets.gen.dart`) for faster CI and reviewable diffs, or generate them in CI. Pick one and stay consistent.

---

## 22. Checklist: adding a new feature

1. **Folders:** `lib/features/<name>/{data/{datasources,models,repositories},domain/{entities,repositories,usecases},presentation/{cubit,pages,widgets}}`.
2. **Domain:**
   - entities (`Equatable`, immutable, money as `int`);
   - an abstract repository returning `Either<Failure, T>`;
   - one use case per action (`@injectable`, `call()`), with validation inside;
   - feature failures in `entities/<name>_failures.dart`;
   - ports for anything needed from other features.
3. **Data:**
   - endpoints in `ApiEndpoints`;
   - DTOs with `fromJson`/`toJson` and a `toDomain()` mapper;
   - a remote data source (`@LazySingleton(as: …)`, uses Dio, throws);
   - a local data source if the feature stores preferences;
   - `RepositoryImpl` (`@LazySingleton(as: Repo)`) using `safeCall`, with `onApiError` for business codes.
4. **Presentation:**
   - `XState` (status enum + fields + `copyWith` + `Equatable`);
   - `XCubit` (`@injectable`, use cases only, duplicate and race guards, cleanup in `close()`);
   - `XPage` (BlocProvider + getIt) and `XView` (loading, ready, empty, failure with retry);
   - side effects only in listeners;
   - feature widgets in `presentation/widgets/`.
5. **Errors:** every new failure in `messageFor`; field errors under the fields; strings in both ARB files.
6. **Routing:** `<name>_routes.dart` constants plus `GoRoute`s in `app_router.dart`; a guard if the screen needs auth.
7. **Localization:** every string in `app_en.arb` and `app_ar.arb`; directional paddings and alignment.
8. **Design:** tokens, theme colors and shared components only; images through `Assets.*` or `AppNetworkImage`.
9. **Generate:** `dart run build_runner build --delete-conflicting-outputs`.
10. **Verify:** `dart format .` and `flutter analyze` (zero warnings). Run the feature in Arabic and English, light and dark, on a small phone and a tablet, and at least once with the network off.
11. **Tests (optional):** [§20](#20-testing-optional-step-by-step) steps 1 to 5, as far as you choose.

---

## 23. Rules and prohibited patterns

### Always

- Presentation → Domain ← Data. Domain has no Flutter, Dio, plugins or DTOs.
- Repositories and use cases return `Either<Failure, T>`; the UI shows `messageFor(failure)`.
- State is immutable and changes only through `copyWith`; lists in state are replaced, never mutated.
- Every data screen has loading, empty, error (with retry) and success states.
- Every submit has duplicate protection: a disabled button plus a Cubit guard.
- Arabic RTL and English LTR from day one.
- Every dependency comes through DI, and every plugin sits behind an interface.
- Every design value comes from the design system.
- Every log line goes through `AppLogger`, with secrets redacted.

### Never

- API calls, storage access or business logic in widgets.
- A Cubit calling Dio, a data source, a plugin or a repository directly.
- A feature importing another feature's `data/` layer.
- Empty `catch` blocks, broad `catch (e)` in features, or raw exceptions and server messages shown to users.
- Hardcoded user-facing strings, colors, sizes, durations or asset paths.
- `Image.network`, `print`, or `DateTime.now()` in business logic.
- Secrets in source code, or logs containing tokens, passwords or personal data.
- Automatic retry of non-idempotent requests.
- A second state-management library, or a global `widgets/`/`services/`/`models/` dumping folder.
- `dynamic`, `// ignore` or force unwraps (`!`) without a documented reason.
- Navigation or snackbars triggered from `build()` instead of a listener.

---

## 24. Git: commits and push

Every commit follows **[Conventional Commits](https://www.conventionalcommits.org/)**. The message must say clearly what changed and why, so the history reads as a changelog and release notes can be generated from it.

### 24.1 Message format

```text
<type>(<scope>): <subject>

<body>

<footer>
```

**Header** (required, one line, at most 72 characters):

- `type`: one of the types below, lowercase.
- `scope`: the feature or area touched, in `snake_case` matching the folder name (`products`, `auth`, `network`, `design_system`, `l10n`, `routing`, `di`, `android`, `ios`, `ci`). Leave the scope out only when a change truly spans the whole app.
- `subject`: imperative mood ("add", "fix", "remove", not "added" or "adds"), lowercase first letter, no period at the end. It says what the commit does, not how.

| Type | Use for |
| --- | --- |
| `feat` | A new user-facing feature or capability |
| `fix` | A bug fix |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | A performance improvement |
| `style` | Formatting only (no logic change) |
| `test` | Adding or fixing tests only |
| `docs` | Documentation only |
| `build` | Dependencies, `pubspec.yaml`, Gradle, Podfile, code generation config |
| `ci` | CI workflows |
| `chore` | Maintenance that fits nothing above (generated files, cleanup) |
| `revert` | Reverting an earlier commit |

**Body** (required for anything beyond a trivial one-line change): a blank line after the header, wrapped at 72 characters.

- First, one or two sentences on **why** the change was needed (the problem or the goal).
- Then a bullet list of **what** was done, one bullet per meaningful change, naming the layer or file area: domain, data, presentation, routing, l10n, tests.
- Mention anything a reviewer must know: new dependencies, new environment keys, migrations of stored preferences, manual steps.

**Footer** (when relevant):

- `BREAKING CHANGE: <what breaks and how to migrate>` for incompatible changes (also add `!` after the type or scope: `feat(auth)!: …`).
- Issue references: `Closes #42`, `Refs #17`.

### 24.2 Examples

```text
feat(products): add paginated product list with pull-to-refresh

Users had no way to browse the catalog; this adds the first products
screen backed by GET /v1/products.

- domain: Product entity, ProductsRepository contract, GetProducts and
  DeleteProduct use cases
- data: ProductDto with mapper, remote data source, repository using
  safeCall
- presentation: ProductsCubit (load, refresh, loadMore, delete with
  duplicate-tap guard) and ProductsPage/ProductsView with loading,
  empty, error and ready states
- routing: /products and /products/:id routes
- l10n: English and Arabic strings for the screen and its errors

Closes #12
```

```text
fix(network): stop refresh loop when the refresh token is rejected

A 401 from the refresh endpoint was retried through the main client,
which hit the auth interceptor again and refreshed forever.

- refresh and replay now go through the plain Dio client
- a failed refresh clears tokens and fires SessionEvents, so the user
  lands on the login screen
```

```text
build(deps): add cached_network_image and flutter_cache_manager
```

```text
feat(auth)!: require email verification before login

BREAKING CHANGE: the login endpoint now returns 403 with code
"email_unverified" for unverified accounts; older app versions show a
generic error.
```

### 24.3 One logical change per commit

- A commit contains one coherent change. If the body needs "and also…" for an unrelated change, split it into two commits.
- Don't mix formatting-only changes with logic changes.
- Generated files (`injection.config.dart`, `assets.gen.dart`, l10n output) go in the same commit as the change that produced them, if the project commits generated code ([§21.3](#213-ci-github-actions)).

### 24.4 Before every commit

1. `dart run build_runner build --delete-conflicting-outputs` if annotations or assets changed.
2. `dart format .`
3. `flutter analyze`: zero errors and warnings.
4. `flutter test` if the project has tests for the touched area.
5. Review `git status` and `git diff --staged`. Stage files explicitly (`git add <paths>`), not `git add -A` blindly.
6. Make sure nothing secret is staged: `config/env.*.json` (except the example), `android/key.properties`, keystores, `.env` files, API keys or tokens in code.

If a check fails, fix it first. Don't commit with `--no-verify` and don't commit known-broken code unless explicitly asked to.

### 24.5 What to do for each request (for AI agents)

| The user says | Do this |
| --- | --- |
| "commit" | Run the checks in §24.4, stage the relevant files, write a Conventional Commits message that describes the change, and commit. **Do not push.** Report the commit hash and the message. |
| "commit and push" | Everything in "commit", then push the current branch. If the branch has no upstream, use `git push -u origin <branch>`. Report the hash, the message and the branch pushed. |
| "push" | Push the existing commits of the current branch. Don't create new commits. |
| Nothing about Git | Don't commit or push on your own. |

Rules for every case:

- If the work contains several unrelated changes, make several commits, each with its own message.
- Never `git push --force` (or `--force-with-lease`), never rewrite published history, never amend a commit that was already pushed, unless explicitly asked.
- If the push is rejected because the remote moved, `git pull --rebase`, resolve conflicts, re-run the checks, then push. Stop and ask if the conflicts aren't trivial.
- Don't change Git config, hooks or the commit author.
- Commit messages describe the change only. No AI or tool attribution: no `Co-Authored-By` lines for tools, no "Generated with…" text, no emojis.

### 24.6 Branches

- `main` is always releasable.
- Work on short-lived branches named `<type>/<short-description>`: `feat/products-list`, `fix/refresh-loop`, `chore/upgrade-dio`.
- Pull request titles follow the same Conventional Commits format as the header; the PR description reuses the commit body (why + what + how to test).
- With squash merges, the squashed commit message must also follow this format.
