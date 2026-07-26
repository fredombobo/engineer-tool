# Compressed Air Receiver Engineering Review

## Decision

Implement three ideal-gas screening modes: available standard storage, receiver volume from a demand interval, and isolated pressure-decay leakage. All pressures are absolute and the standard state is explicit.

## Sources And Status

- U.S. DOE, *Improving Compressed Air System Performance*, receiver storage equation and pressure-decay leak guidance: https://www1.eere.energy.gov/manufacturing/tech_assistance/pdfs/compressed_air_sourcebook.pdf
- DOE compressed-air systems and current Sourcebook: https://www.energy.gov/cmei/ito/compressed-air-systems

Source status is `partial`: the DOE relationship is traceable; the implementation adds ideal-gas temperature normalization and does not model transient heat transfer.

## Safety Boundary

- `V_s=V*(P_high-P_low)/P_s*(T_s/T_g)` with absolute pressure and Kelvin temperature.
- Receiver sizing algebraically inverts the same equation; leak flow divides isolated standard volume loss by elapsed time.
- No pressure-vessel mechanical sizing, safety valve, compressor power, piping, air quality or legal standard claim.

## Review Result

Approved for local V1 screening; device acceptance is deferred until the expanded set is complete.
