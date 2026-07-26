# Humid Air Properties Engineering Review

## Decision

`humid-air-properties` may be implemented as an HVAC/process-air state-point calculator from dry-bulb temperature, relative humidity, and absolute pressure. It does not perform wet-bulb measurement correction, air-mixing, coil, humidification, dehumidification, comfort, or equipment-sizing calculations.

## Formula Boundary

- Saturation vapor pressure uses the SI ASHRAE 2017 equations above/below the water triple point as implemented and independently tested by PsychroLib.
- Vapor partial pressure is `p_v=RH*p_ws` under the ideal-mixture definition.
- Humidity ratio is `W=0.621945*p_v/(P-p_v)`.
- Dew/frost point is found by numerically inverting the same saturation-pressure function.
- Enthalpy is `h=1.006*T+W*(2501+1.86*T)` in kJ/kg dry air.
- Specific volume is `v=R_da*T_K*(1+1.607858W)/P`; moist-air density is `(1+W)/v`.

## Sources And Status

- PsychroLib overview and source implementation, based on ASHRAE Handbook Fundamentals 2017 Chapter 1: https://github.com/psychrometrics/psychrolib/blob/master/docs/overview.md and https://psychrometrics.github.io/psychrolib/_modules/psychrolib.html
- Meyer and Thevenard, JOSS 2019, PsychroLib reproducibility paper: https://www.theoj.org/joss-papers/joss.01137/10.21105.joss.01137.pdf
- NIST, *The Use of Dew-Point Temperature in Humidity Calculations*, for RH, vapor-pressure and dew-point definitions: https://nvlpubs.nist.gov/nistpubs/jres/74c/jresv74cn3-4p117_a1b.pdf

Source status is `partial`: the formulas are traceable and PsychroLib is a validated open implementation, but this repository does not redistribute the ASHRAE handbook text or claim metrology-grade enhancement-factor corrections.

## Safety Controls

- Input scope is dry bulb `-40..80 degC`, RH `1..100%`, and absolute pressure `20..200 kPa(a)`.
- The saturation vapor pressure must remain below total pressure.
- The same saturation correlation is used for forward and inverse calculations to avoid dew-point inconsistency near freezing.
- Results below 0 degC are labeled as frost-point region.
- Near-saturation, dry-air, high-temperature, and nonstandard-pressure states receive explicit warnings.

## Excluded Claims

- No enhancement factor, real-gas or high-pressure humidity metrology.
- No contaminants, solvents, combustion gas, or non-air carrier-gas correction.
- No wet-bulb, HVAC process-line, comfort or indoor-air-quality recommendation.
- No equipment capacity or condensation-control design approval.

## Review Result

Approved for local V1 implementation within the declared state-point screening boundary. Device acceptance is deferred until the expanded local tool set is complete.
