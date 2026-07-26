# Project Brief

## Product

工程计算工具箱 is a HarmonyOS ArkTS/ArkUI application for practical engineering calculations.

## Current Goal

Create a Stage Model ArkTS/ArkUI application with migrated, traceable calculators. The repository now contains 55 locally closed tools across `基础与数据`, `流体输送`, `泵与风机`, `电气计算`, `容器与储罐`, `阀门与调节`, `传热计算`, and `蒸汽系统`. The last accepted phone package covered 50 tools; the five-tool expansion requires a fresh 55-tool device matrix. The bundle is `engineering.tool.calculationb`.

## Audience

Engineering users who need fast, traceable calculations with units, warnings, and formula traces.

## Constraints

- Use the imported `harmony-engineering-tools` skill only as a reference.
- Do not import or depend on the skill path in production code.
- Keep calculator logic pure and testable outside UI.
- Use local-first storage for disclaimer, recents, favorites, and history.
- Do not add cloud sync until there is a product decision.
- Mark unverified formulas or data sources as TODO/source-required.
- Do not copy unrelated signing material into this project. The active bundle is `engineering.tool.calculationb`.

## Environment Note

DevEco Studio 6.1, bundled Hvigor 6.24.3, and HarmonyOS API 23 SDK components are available on this machine. The active DevEco-compatible path is `C:\Users\13818\Documents\engineer-tool`; the older path with a space should not be used for DevEco open/sync/sign/build work.
