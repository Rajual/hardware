# Architecture Selection: feature-first-sensor-modules

## Recommended Architecture: Candidate A, Vertical feature folders + manifest catalog

### Rationale
Each sensor is a self-contained folder (`lib/features/<id>/`) that exposes one `FeatureManifest`. A single `features_catalog.dart` lists the manifests and a `FeatureRegistry` builds menu, routes, DI, availability and theory from it. This gives zero synchronous cycles, 25% cross-cutting invariants and the lowest evolvability cost (1.6 components changed per new requirement). The trade-off is that isolation between features is enforced by Architecture_Tests rather than by the compiler.

### Components
| Component | Owned State | Responsibility |
|-----------|-------------|----------------|
| Feature (x21) | Its domain entities and rules, service impl, Bloc/Cubit state, local data, platform fragments, docs, theory, tests | Everything about one sensor; exposes `FeatureManifest` |
| SharedKernel (`lib/core`, `lib/shared`) | Failure/Result/Availability types, permission flow, lifecycle, `DemoScaffold`, generic learning kit, `FeatureManifest` type | Code used by 2+ features; never imports features |
| FeaturesCatalog (`lib/app/features_catalog.dart`) | Ordered list of manifests | Only file outside features that imports features |
| FeatureRegistry (`lib/app`) | GetIt registrations, subscription tracking, duplicate check | Builds menu, router, DI, support matrix, theory and debug-permissions from the catalog; no hardware calls at startup |
| ArchitectureGuards (`test/architecture`) | Import graph (read-only) | Enforce isolation, structure, docs and pubspec rules; checker is property-tested |
| PlatformSyncTool (`tool/sync_platform_declarations.dart`) | Managed blocks in AndroidManifest/Info.plist | Generate/verify declarations from per-feature fragments; idempotent |
| PortabilityTool (`tool/check_feature_portability.dart`) | Temporary project | Prove one feature + kernel compile and pass tests alone |

### Information Flow
| From \ To | Feature | SharedKernel | Catalog | Registry | Guards | SyncTool | PortabilityTool |
|------------|---------|--------------|---------|----------|--------|----------|-----------------|
| Feature | | → | | | | | |
| SharedKernel | | | | | | | |
| Catalog | → | | | | | | |
| Registry | → (manifest) | → | → | | | | |
| Guards | → (reads) | → (reads) | → (reads) | | | | |
| SyncTool | → (fragments) | | → | | | | |
| PortabilityTool | → (copies) | → (copies) | | | | | |

### Requirement Allocation
| Requirement | Component(s) |
|-------------|--------------|
| REQ-1 Feature per component | Feature, ArchitectureGuards |
| REQ-2 Feature internals | Feature, ArchitectureGuards |
| REQ-3 Shared kernel | SharedKernel, ArchitectureGuards |
| REQ-4 Isolation | ArchitectureGuards |
| REQ-5 Manifest | Feature, SharedKernel (type) |
| REQ-6 Catalog registration | FeaturesCatalog, FeatureRegistry |
| REQ-7 Permissions/platform | Feature, PlatformSyncTool |
| REQ-8 Docs | Feature, ArchitectureGuards |
| REQ-9 Demo/navigation | FeatureRegistry, Feature |
| REQ-10 Behavior-preserving migration | Migration process (all), ArchitectureGuards |
| REQ-11 Co-located tests | Feature |
| REQ-12 Architecture tests | ArchitectureGuards |
| REQ-13 Portability | PortabilityTool |
| REQ-14 Pubspec deps per feature | Feature, ArchitectureGuards |
| REQ-15 Native code | Feature, PlatformSyncTool |
| REQ-16 Startup/lifecycle | FeatureRegistry |
| REQ-17 Template/guide | Feature (`_template`), docs |

### Key Design-Induced Invariants
- The import graph is a star: features -> kernel only; the catalog is the single edge from `app` into features.
- The catalog order is the single source of truth for menu order, so reordering a list changes the UI and nothing else.
- Platform declarations are unioned and deduplicated by the sync tool, so a shared permission (e.g. location for `gps` and `ble`) is declared per feature but emitted once.
- Anything a second feature needs must first move to the kernel (promotion rule), which keeps features free of lateral imports.
- Tests inside `lib/features/<id>/test/` must be excluded from release builds and never imported by non-test code.

### Alternatives Considered
| Candidate | Strength | Weakness | Why Not Selected |
|-----------|----------|----------|-----------------|
| B: Each feature as its own Dart package | Compiler-enforced isolation, real per-feature pubspec, true portability | 22 pubspecs, version drift, plugin registration via path packages, conflicts with co-located tests and "no pubspec changes" | Higher evolvability cost; heavier than "copy the folder" |
| C: Feature folders + central Platform/Data boundary | One place to audit permissions and local data | Copying a feature no longer carries permissions or data; callback cycles; large central state | Violates the stated goal |

### Metrics Summary
| Metric | Selected (A) | Alt B | Alt C |
|--------|--------------|-------|-------|
| Cross-cutting reqs % | 65% | 53% | 82% |
| Cross-cutting invariants % | 25% | 17% | 58% |
| Flow density | 0.19 | 0.33 | 0.33 |
| God object score | 25% | 20% | 45% |
| Sync cycles | 0 | 0 | 2 |
| Max fan-in | 21 (SharedKernel) | 21 (core package) | 21 (central store) |
| Max fan-out | 21 (Registry) | 21 (app) | 21 (central store) |
| Evolvability cost | 1.6 | 1.9 | 2.6 |
