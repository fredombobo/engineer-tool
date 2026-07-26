# Pump System Curve Engineering Review

## Decision

`pump-system-curve` may use a transparent two-point quadratic pump curve and two-point system curve to screen one steady operating intersection. It must not infer a manufacturer curve beyond that approximation.

## Formula Boundary

- Pump curve: `H_p=H_0-aQ^2`, with `a=(H_0-H_p,ref)/Q_ref^2`.
- System curve: `H_sys=H_static+kQ^2`, with `k=(H_sys,ref-H_static)/Q_ref^2`.
- Intersection: `Q_op=sqrt((H_0-H_static)/(a+k))`.
- Hydraulic/shaft power use `rho*g*Q*H` and user-entered pump efficiency at the estimated operating point.

## Sources And Status

- U.S. DOE, *Improving Pumping System Performance*, system/pump curve and operating-point guidance: https://www.energy.gov/sites/default/files/2014/05/f16/pump.pdf
- DOE-HDBK-1012/3-92, centrifugal pump characteristic/system curve intersection: https://www.energy.gov/sites/default/files/2026-04/DOE-HDBK-1012-92_VOL3.pdf

Source status is `partial`: the curve-intersection concept is verified, while the quadratic shape and constant efficiency are explicit user-facing approximations.

## Safety Controls

- Pump reference head must be below shutoff head; system reference head must be above static head.
- Shutoff head must exceed static head for a positive-flow intersection.
- Warn when the intersection is far from the reference flow, static head dominates, or assumed efficiency is low.

## Excluded Claims

- No BEP, POR/AOR, NPSHr, cavitation, minimum flow, motor, VFD, series/parallel or transient analysis.
- No digitization of manufacturer curves and no guarantee outside the entered reference range.

## Review Result

Approved for local V1 screening. Device acceptance is deferred until the expanded local tool set is complete.
