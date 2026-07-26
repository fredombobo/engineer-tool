# Three-Phase Power Engineering Review

## Decision

`three-phase-power` may be implemented for balanced three-phase current/power conversion and approximate line-to-line voltage drop when the user supplies per-phase resistance and reactance. It is not an electrical installation design or protection study.

## Formula Boundary

- `S=sqrt(3)*U_L*I`, `P_in=S*PF`, `Q=S*sin(acos(PF))` for balanced sinusoidal three-phase RMS quantities.
- `P_out=P_in*eta`; inverse current mode solves the same chain for I.
- Concentrated end-load voltage drop: `dU=sqrt(3)*I*L*(R*cos(phi)+X*sin(phi))`, with L in km and R/X in ohm/km per phase.
- Line copper loss screen: `P_loss=3*I^2*R*L`.

## Sources And Status

- U.S. DOE, DOE-HDBK-1011/3-92, Basic AC Power and three-phase power triangle: https://www.energy.gov/sites/default/files/2026-04/DOE-HDBK-1011-92_VOL3.pdf
- ABB, *Electrical Installation Handbook*, Annex E three-phase power and voltage-drop equations: https://library.e.abb.com/public/e7db50d2e351a1e6c125704b00296284/1SDC010001D0203.pdf
- Schneider Electric balanced three-phase power explanation: https://productinfo.se.com/pm5100/pm5100-user-manual/PM5100%20User%20Manual/English/BM_PM5100UserManual_EAV15105_0000425845.ditamap/%24/C_VerifyingAccuracy_PowerTotCalcuation_0000034437

Source status is `partial`: equations are traceable, but R/X, efficiency, load distribution, allowable voltage drop, harmonic content and governing installation rules remain user/project inputs.

## Safety Controls

- Explicit balanced-system and sinusoidal screening assumptions.
- Line voltage is line-to-line RMS and efficiency is separated from electrical input active power.
- Voltage-drop limit is user entered; the app does not present a universal legal threshold.
- Excessive drop, low PF/efficiency, high current and high line loss produce warnings; drop at or above source voltage is rejected.

## Excluded Claims

- No conductor size, ampacity, derating, installation method or temperature correction.
- No short-circuit, arc-flash, protection coordination, earthing, harmonics or unbalance.
- No motor starting, transformer selection, power-factor correction capacitor sizing or code compliance.

## Review Result

Approved for local V1 implementation under the balanced screening boundary. Device acceptance is deferred until the expanded local tool set is complete.
