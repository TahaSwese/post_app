# GEMINI.md — working agreement for AI agents on this codebase
strictly follow these rules:
This is an opinionated Flutter starter. Follow these conventions exactly; they
are deliberate. When a task conflicts with them, surface the conflict instead of
silently diverging.

## Architecture: clean architecture, feature-first

```text
lib/
  app/                     # root App widget + app-wide cubits (locale)
  core/                    # shared infrastructure (no business logic)
    config/                # flavor, network (Dio + interceptors), routes, themes, guards
    constants/             # app_colors, app_strings, app_sizes, app_assets
    exceptions/            # AppException + typed exceptions; Failure hierarchy
    resources/             # connection_checker, data_state (Either mapping), app_observer, type_def
    usecases/              # UseCase<T, Params> base
    utils/                 # token_manager, secure_screen, validators
    widgets/               # app_error, loading, custom_button, custom_text_field
  features/<feature>/      # one folder per feature, three layers (below)
  bootstrap.dart           # runZonedGuarded → Firebase → DI → runApp(App())
  injection_container.dart # GetIt service locator (`sl`)
  main_dev.dart / main_prod.dart  # flavor entrypoints
```

A **feature** has three layers — depend strictly **inward** (presentation → domain ← data):

```text
features/<feature>/
  domain/        # entities (Equatable), repositories (abstract), usecases (extend UseCase)
  data/          # models (extend entity), datasources (abstract + impl), repositories (impl)
  presentation/  # cubit + state, pages (+ part-file components)
```

## Hard rules

- **State:** use **Cubit** (`flutter_bloc`) + an `Equatable` state with `copyWith`. State enums drive the UI. Guard every `emit` after an `await` with `if (isClosed) return;`.
- **Errors:** repositories return `Either<Failure, T>` (`dartz`). Datasources throw typed exceptions (`core/exceptions/`); the repository `try/catch`es and maps them to `Failure`s. Presentation calls `result.fold(onFailure, onSuccess)`.
- **Use cases:** every domain action is a `UseCase<ReturnType, Params>` (see `core/usecases/usecase.dart`); params go in a small `…Params` class; the use case just delegates to the repository.
- **Models extend entities and are `@JsonSerializable` — never hand-parsed
  JSON.** No `map['key'] as …` in a model or a datasource: a model is
  `part 'foo_model.g.dart';` + `@JsonSerializable()` on the class, its
  `factory Foo.fromMap(RepositoryMap json) => _$FooModelFromJson(json);`, and
  every rename or conversion stated on the **`super.` constructor parameter**
  (`@JsonKey(name: …, fromJson: …, readValue: …)`), so the entity stays pure
  (no annotations, no serialization). The generator's own casts are strict
  (`as int` throws on `3.0` or `"3"`, `DateTime.parse` throws on `""`), so any
  field that is not a plain always-present string goes through a reader from
  `core/resources/json_readers.dart` (`readInt`, `readDouble`, `readDate`,
  `readText`, `readList`, …); an enum code or an Arabic-first name is a private
  top-level function beside the model, built on those. A key that combines
  several JSON fields uses `readValue`. Two generator traps: a parameter with
  a default in the entity gets that default for a missing key **without
  calling the reader** (use `readValue`, which always runs, when the two
  differ); and a `readValue` that already returns a `DateTime` or an enum
  still gets re-decoded unless the field also has a pass-through `fromJson`
  (`passDateTime`). A response row that the datasource composes into an
  entity with other data (home dashboard rows, lookups) is a plain
  `@JsonSerializable` DTO that extends nothing — still never a raw map. `build.yaml` turns `toJson` **off** by
  default; a class that is sent or stored opts in with `createToJson: true`
  (request bodies are `@JsonSerializable(createFactory: false)` classes, not
  map literals, once they carry more than a field or two). Run build_runner
  after any model change; `*.g.dart` is generated, never hand-edited.
  `test/core/json_models_test.dart` fails if a model is hand-parsed.
- **DI:** register in `injection_container.dart` — `registerLazySingleton` for datasources/repositories/usecases/infra, `registerFactory` for cubits. Resolve with `sl<T>()`. Pages inject their cubit via `AutoRouteWrapper.wrappedRoute` → `BlocProvider(create: (_) => sl<XCubit>())`.
- **Routing:** `auto_route`. Annotate pages with `@RoutePage()`, add the route in `core/config/routes/app_router.dart`, then run build_runner. Protect routes with `guards: [authGuard]`.
- **Persistence:** **only** `flutter_secure_storage` (encrypted). Never add
  `shared_preferences`.
  **Always write through `appSecureStorage`** (`core/utils/secure_store.dart`),
  never a bare `FlutterSecureStorage()` — it pins the Keychain accessibility to
  `first_unlock_this_device`, and the attribute is fixed when an item is first
  created, so a single unguarded construction permanently leaks that key into
  encrypted device backups. `test/core/secure_storage_options_test.dart` fails
  if one appears.
  **On iOS the Keychain outlives the app.** Deleting the app leaves every key
  behind, so a reinstall would open still signed in. `InstallGuard`
  (`core/utils/install_guard.dart`, called first in `bootstrap`) spots that via
  a marker file in the app-support directory — which *is* deleted with the app
  — and clears storage when the marker is missing. Never key
  "has the user seen X" off secure storage alone; it survives a reinstall. Values are strings — convert ints/bools. Reads are async (don't read in constructors; fire an async init guarded by `isClosed`).
  **A second `FlutterSecureStorage` MUST declare an Android `storageNamespace`.**
  There is exactly one today — the biometric gate in `core/utils/sign_in_method.dart`
  — and it names `allyhr.signin`. Without a namespace, two instances share one
  Android **KeyStore alias**, one prefs file and one set of algorithm markers,
  while asking for different key ciphers. The plugin then re-encrypts the whole
  store on *every alternating call* ("Algorithm changed detected"), which costs
  two authenticated round trips each time — and when it settles on the ordinary
  instance's key, that key was generated with
  `setUserAuthenticationRequired(false)`, so the "gated" value is sitting there
  **behind a key that authenticates nobody**. A failed migration then hits
  `resetOnError`, whose default is `true`, and wipes the lot.
  `test/core/secure_storage_options_test.dart` fails if the namespace goes away.
- **Screen capture:** wrap a screen that shows money, an identity document or
  somebody else's records in `SecureScreenGuard` — payslips, the statement,
  pay history, the document viewer, both profiles and the three approval
  reviews already are, and `test/core/transport_hardening_test.dart` fails if
  one of them loses it. Everything else stays capturable, so an announcement
  can still be screenshotted and shared. Android gets `FLAG_SECURE`; iOS has
  no equivalent and uses the secure-text-entry layer trick in
  `SecureScreenBridge.swift` — **read its header before touching it**, and
  re-check it on a real device after every iOS major. The app-switcher
  thumbnail is separate, app-wide, and handled in `SceneDelegate`.
- **Two different jobs, two different mechanisms. Don't merge them.**
  - *Unlocking the stored session* (sign-in) releases a credential, so the OS
    access control on the keychain item is what makes it real: fail the prompt
    and the bytes stay encrypted. `SignInPreference`.
  - *Proving presence* (`StepUpAuth`, `ResumeLock.unlock`) releases nothing —
    the session is already live — so it calls `Biometrics.authenticate()`.
    It used to read the gated item instead, which **silently stopped prompting
    on Android**: `flutter_secure_storage` unwraps the app key once per process
    and keeps it, so every read after the morning's sign-in was served from
    memory. The approval gate and the lock screen's button were both no-ops.
- **`Biometrics` (`core/utils/biometric_capability.dart`) is the only file that
  imports `local_auth`**, and the only place the word "authenticated" is
  defined: `BiometricOutcome.grantsAccess` is an equality against one value, so
  anything added to that enum later denies by default. Never read an exception,
  a timeout, a cancellation or an unsupported device as success.
  `test/core/biometric_gate_test.dart` pins all of it.
- **`MainActivity` must extend `FlutterFragmentActivity`.** `BiometricPrompt` is
  a fragment; under a plain `FlutterActivity`, `local_auth` answers
  `NOT_FRAGMENT_ACTIVITY` to every call, draws no sheet, and looks from Dart
  exactly like a phone with no sensor.
- **Policy, applied on both sides: biometrics OR the device credential.**
  `Biometrics.allowDeviceCredential` states it once, because the way this
  breaks is a capability *check* that asks about biometrics while the
  authentication that follows accepts a passcode. An approver whose sensor has
  stopped reading their thumb still has to be able to approve.
- **The second confirmation is on for approvals and off everywhere else.**
  Android's `setConfirmationRequired` / `local_auth`'s `sensitiveTransaction`
  makes a recognised face press a button as well. That is consent, not a match,
  and it is worth the tap before an irreversible decision — not before a
  sign-in, where iOS has no equivalent and the two platforms would disagree
  about what signing in costs.
- **Irreversible decisions re-prompt.** Approving or refusing a request goes
  through `StepUpAuth.confirm()` inside the review cubits — signing in that
  morning is not the same as being the person who pressed approve. Enrolment
  after the first password sign-in **turns biometrics on by default**
  (`enableIfSupported`) on any device that can: an approver with nothing
  enrolled would be waved straight through the gate. It never overrides
  somebody who turned the switch off — `hasChosen()` is what tells a default
  from a decision.
  **Enrolment writes the credential and then reads it back**, and only records
  the preference if that works. The read is the point: neither platform
  evaluates an access-control flag until something reads, and on iOS that read
  is what raises the one-per-install "Would Like to Use Face ID" alert. With
  the write alone the alert turned up a launch later, on the unlock screen.
  **Turning biometrics OFF requires a live authentication** — it removes the
  approval gate, so an unlocked phone left on a desk would otherwise be one
  switch away from silent approvals.
- **A prod release build refuses to start on an emulator**
  (`DeviceIntegrity.isDisallowedHost`, checked in `bootstrap`). Narrow on
  purpose: debug, profile and the whole dev flavor run anywhere. It is a
  speed bump built from self-reported `Build` properties, not a boundary —
  the server authorises every request regardless.
- **One bounded exception to "secure storage only":** the home-screen widgets.
  `MainActivity.saveWidgetData` writes to plain `SharedPreferences` and
  `HomeWidgetBridge.swift` to the App Group container, because a widget has to
  draw with the app not running — an app-held key would defeat the purpose.
  Keep what is stored to the minimum the widget paints, never a payload; the
  widgets declare no lock-screen families, so nothing renders on a locked
  screen; and `HomeWidgetBridge.clear()` runs on logout.
- **Pages:** for multi-section screens, split UI into `part` files of private `_Widget`s under `pages/<page>/components/` (see the header comment pattern). Keep `_Widget`s private to the screen.
- **Theming:** colors come from `AppColors`, spacing from `AppSizes`. Don't
  hardcode hex/padding. Scaffolds are transparent over a global background
  gradient (`App.builder`).
  **Light and dark are both supported.** `AppColors.x` are *getters* that read
  the active `AppPalette` (`core/constants/app_palette.dart`), generated from
  the Figma "Color" variable collection's Light/Dark modes. Consequences:
  - A colour is **not a compile-time constant**, so a widget that names one
    cannot be `const`. The analyzer catches this; drop the `const`.
  - Never cache a colour in a `static final`/field — it would freeze one mode.
    Derive it in a getter (see `AppColors.backgroundGradient`).
  - `AppTheme.resolved` builds the `ThemeData` for whichever palette is active;
    `_ThemedApp` in `app/app.dart` calls `AppColors.applyBrightness` above
    `MaterialApp`. Don't hand Flutter a separate `darkTheme` — the palette
    would not follow it.
  - **Changing mode needs a full rebuild, and a re-key will not give you one.**
    `auto_route` holds its navigator behind two GlobalKeys, so replacing the
    subtree above it reparents the navigator intact and every screen keeps the
    palette it was built with. `_ThemedApp` therefore calls
    `WidgetsBinding.reassembleApplication()` — the same thing hot reload does —
    after the frame in which the mode changed. `test/core/theme_switch_test.dart`
    models the GlobalKey and fails if that call goes away.
  - Two tokens flip role rather than shade: `brandRed` is the **accent**
    (red in light, `#1F74AE` blue in dark) and `brandHeader` is the **band**
    (red, navy in dark). Use `brandFixedRed` for artwork that must stay red.
  - Mode is chosen in `ThemeCubit` (light / dark / follow the device) and
    persisted in secure storage, like `LocaleCubit`.
- **i18n/RTL:** Arabic + English are supported; the app is RTL-capable and
  direction follows the locale (never pin a screen to `TextDirection.rtl` —
  the only allowed `Directionality` overrides are LTR ones around numerals).
  User-facing strings live in `lib/l10n/app_ar.arb` (the template) and
  `app_en.arb`; `flutter gen-l10n` runs as part of the build and writes
  `lib/l10n/gen/` (never hand-edit it). Read copy with `context.l10n.foo` in
  widgets and `L10n.current.foo` in the layers with no `BuildContext` (data
  sources, `data_state`, validators). Counted phrases use ICU plurals — Arabic
  needs the dual form. Anything composed in the data layer is re-fetched on a
  locale change, so cubits holding such copy listen to `LocaleCubit`.
- **Networking:** use the `DioService` from DI; base URL comes from `FlavorConfig.instance.baseUrl`. Auth token attach + 401 handling live in `AuthInterceptor`.

## How to add a feature (recipe)

1. `domain/entities/foo.dart` — `class Foo extends Equatable`.
2. `domain/repositories/foo_repository.dart` — abstract, methods return `Future<Either<Failure, T>>`.
3. `domain/usecases/get_foo_usecase.dart` — `extends UseCase<Foo, GetFooParams>`.
4. `data/models/foo_model.dart` — `@JsonSerializable()`, `extends Foo`, `@JsonKey`s on the `super.` params, `fromMap` → `_$FooModelFromJson`.
5. `data/datasources/foo_remote_datasource.dart` — abstract + impl using `DioService`, throwing typed exceptions.
6. `data/repositories/foo_repository_impl.dart` — implements the domain repo, `try/catch` → `Either`.
7. `presentation/cubit/foo_cubit.dart` (+ `foo_state.dart` as a `part`).
8. `presentation/pages/foo_page.dart` — `@RoutePage`, `AutoRouteWrapper`, `BlocProvider(create: (_) => sl<FooCubit>())`.
9. Register everything in `injection_container.dart`.
10. Add the route in `app_router.dart`, then `dart run build_runner build --delete-conflicting-outputs` (routes + models).

## The iOS Simulator has no GPU

`liquid_glass_widgets` compiles custom fragment shaders. On the simulator Metal
is serialised over XPC to a `SimMetalHost` helper, and compiling a runtime
effect there can break that bridge — which kills the app outright
(`Namespace METAL, Code 102`). `RuntimePlatform.supportsRuntimeShaders`
(`core/utils/runtime_platform.dart`) is false on the simulator, and both the
glass tab bar and the glass switch fall back to their Material twins there.
**Never call a shader-compiling API without that guard**, and remember the glass
treatment can only be judged on a real device.

## Flavors & commands

Two flavors, `dev` and `prod`, each with its own entrypoint:

```sh
flutter run            --flavor dev  -t lib/main_dev.dart
tool/build_release.sh appbundle                                              # Play Store
tool/build_release.sh apk                                                    # sideload
dart run build_runner build --delete-conflicting-outputs                     # regenerate routes + models
flutter analyze
```

Use **App Bundle** or `--split-per-abi` for releases (a universal APK carries every ABI).

**Release builds go through `tool/build_release.sh`, never `flutter build`
directly.** It adds `--obfuscate --split-debug-info`, refuses to run when
`android/key.properties` is missing (the fallback is the debug key, which Play
refuses and anyone can re-sign), and refuses to overwrite a symbol archive —
an obfuscated build whose symbols were lost is a build whose crash reports
nobody can read.

## Re-branding & Firebase (do not hand-edit)

- Rename the project: `tool/rename.sh --name <pkg> --org <com.x> --app-name "<Display>"`.
- Wire Firebase for both flavors: `tool/setup_firebase.sh <dev-project-id> <prod-project-id>`.
- `firebase_options_*.dart` are **placeholders** until that script runs; `bootstrap.dart` initializes Firebase in a try/catch and no-ops gracefully, so the app runs without Firebase configured.

## Conventions checklist before you finish

- `flutter analyze` is clean.
- New colours are added to `AppPalette` **in both modes**, not as a literal.
- No `shared_preferences`, no hardcoded user-facing strings/colors/padding —
  new copy goes in both .arb files (`flutter gen-l10n` reports what English owes).
- New routes and models regenerated (`*.gr.dart`, `*.g.dart` up to date) and not hand-edited.
  Both are git-ignored — never commit them; run build_runner after a clone or
  pull (`tool/build_release.sh` runs it before every release build).
- Every model is `@JsonSerializable`; no hand-read `map['…']` in models or datasources.
- Repositories return `Either<Failure, T>`; presentation never imports the `data/` layer of a feature directly.
