# Engineering Design

## Goal

Build a HarmonyOS Stage ArkTS/ArkUI skeleton that supports traceable engineering calculators.

## Architecture

- `domain/core`: shared calculator contracts.
- `domain/tools/<tool>`: one pure calculator package per tool.
- `data`: tool catalog and static engineering data.
- `storage`: local-first state persistence.
- `ui/components`: reusable ArkUI components.
- `ui/pages`: app-level and tool-level pages.

## Interfaces

Each tool module must expose:

- `defaultInput(): TInput`
- `validate(input: TInput): ValidationResult`
- `calculate(input: TInput): CalcResult<TInput, TOutput>`
- `format(result: CalcResult<TInput, TOutput>): FormattedResult`

## Data Model

Calculation results include raw inputs, normalized inputs, assumptions, formula trace lines, outputs, warnings, and creation time.

## Security and Privacy

V1 stores only local tool preferences/history. Do not store credentials, private keys, user secrets, or cloud tokens.

## Rollout

Start with `unit-converter`, verify on DevEco/Previewer, then port one calculator at a time.

## Acceptance Criteria

- Project opens in DevEco Studio.
- `unit-converter` runs without UI dependency.
- Static checks pass.
- Full HarmonyOS build/test runs after SDK installation.
