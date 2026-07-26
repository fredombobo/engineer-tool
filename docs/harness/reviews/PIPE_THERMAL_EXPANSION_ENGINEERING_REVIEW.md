# Pipe Thermal Expansion Engineering Review

## Decision

`pipe-thermal-expansion` may be implemented as a preliminary displacement and restraint-stress screening tool. It must not size expansion loops, bellows, anchors, guides, supports, or equipment-nozzle loads.

## Formula Boundary

- Uniform free thermal strain: `epsilon=alpha*(T_operating-T_installation)`.
- Free axial movement: `dL=L*epsilon`.
- Fully restrained axial stress screening: `sigma=-E*epsilon`, using tension-positive sign convention.
- Partial-restraint screening: `sigma_screen=R*sigma`, where `R` is a user-entered factor from 0 to 1 and is not a pipe-flexibility model.
- Optional stress ratio: `abs(sigma_screen)/S_allowable`. The user must provide the allowable stress at design temperature from the governing code/material specification.

## Sources And Status

- NASA, *Thermal Expansion and Thermal Stress* relation (`dL=L*alpha*dT`, restrained thermal stress): https://ntrs.nasa.gov/api/citations/20230004376/downloads/20230004376.pdf
- U.S. Department of Energy, DOE-HDBK-1017/2-93, thermal expansion fundamentals and representative coefficients: https://www.energy.gov/sites/default/files/2026-04/DOE-HDBK-1017-93_VOL2.pdf
- NIST Technical Note 965 and NIST reference tables for representative material-property context: https://nvlpubs.nist.gov/nistpubs/Legacy/TN/nbstechnicalnote965.pdf
- NIST dimensional metrology FAQ notes that expansion coefficients vary with material and temperature: https://emtoolbox.nist.gov/faq/faq.asp

Source status is `partial`: the equations are standard fundamentals, while the bundled alpha/E presets are generic room-temperature engineering references, not grade-specific design data.

## Safety Controls

- Always show a screening-only warning.
- Preserve signed movement and stress; heating under restraint is compression and cooling is tension.
- Warn when movement magnitude exceeds 50 mm, when the entered allowable is exceeded, and when preset reference temperature bounds are crossed.
- Reject non-finite values, temperatures below absolute zero, non-positive length/alpha/E, restraint outside 0..1, and invalid optional allowable stress.
- Editing alpha/E while a preset identity is active is rejected; the UI switches edited values to custom material state.

## Excluded Claims

- No expansion-loop allowance or geometry output.
- No ASME B31 flexibility/stress compliance claim.
- No cyclic fatigue, stress intensification factor, occasional load, support friction, nonlinear restraint, bellows stability, or nozzle-load analysis.

## Review Result

Approved for local V1 implementation under the above screening boundary. Real-device acceptance remains deferred until the expanded local tool set is complete.
