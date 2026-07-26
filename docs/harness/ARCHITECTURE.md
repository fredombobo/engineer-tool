# Architecture

## Runtime Shape

The app is a single-entry HarmonyOS Stage application. `Index.ets` renders `AppShell`, which hosts tab navigation and tool pages.

## Domain Layer

Domain modules are pure ArkTS and should not import ArkUI, storage, preferences, or platform APIs.

## UI Layer

ArkUI pages transform domain view models into screen layouts. Shared components are role-based ports of the mini-program components: tool layout, unit input, result card, formula trace, and warning banner.

## Storage Layer

`AppStateStore` owns disclaimer, recent tools, favorite tools, and calculation history. It is local-first and can later be backed by HarmonyOS Preferences.

## Reference Boundary

The imported CodeBuddy project under the Codex skill is not a production dependency.
