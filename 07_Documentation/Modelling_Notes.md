# Modelling notes

## 1. Reference conditions (TY01)
Nominal Fz = 3000 N. Sweep range: 1000–6000 N, longitudinal slip ±25%, slip angle ±15°, camber ±5°. These are selected study ranges, not a manufacturer specification. The parameter CSV stores all assumptions, and both the MATLAB and Python calculations read it.

## 2. Pure forces (TY02, TY03)
The reduced Magic Formula is

F(s) = D sin(C atan(B s − E (B s − atan(B s)))).

B controls initial stiffness, C the shape, D the force amplitude, and E curvature near/after the peak. At zero slip, dF/ds = B C D. For the longitudinal channel s = kappa (dimensionless), and for the lateral channel s = alpha_eff (rad).

All loads are positive normal load. Positive kappa gives positive driving force; negative kappa gives braking force. Positive alpha is defined as positive lateral force demand, not necessarily the sign of a vehicle's kinematic slip-angle convention. Positive gamma adds equivalent slip. Conversion from another vehicle coordinate convention may require signs to be reversed.

## 3. Load and camber (TY04, TY05)
mu_x = mu_x0 (Fz/Fz0)^(-nx); D_x = mu_x Fz.
mu_y = mu_y0 (Fz/Fz0)^(-ny) max(0, 1 − Cgamma gamma²); D_y = mu_y Fz.
alpha_eff = alpha + Kgamma gamma.

Positive exponents mean force rises sublinearly with normal load and the force amplitude per unit load decreases. Camber shifts the lateral curve and changes its amplitude. This is a symmetric illustrative camber law, not a prediction of a particular tyre's optimum camber. At Fz = 0, all forces and trail are zero.

## 4. Combined slip (TY06)
Calculate pure longitudinal and lateral forces independently and limit their resultant using a friction ellipse:

u = sqrt((Fx0 / Dx)^2 + (Fy0 / Dy)^2)
Fx = Fx0 / max(1,u)
Fy = Fy0 / max(1,u).

Near zero load, small denominator protection prevents division by zero. This is a radial projection onto the ellipse; inside the limit the pure forces are unchanged. It is a saturation approximation, not an experimentally fitted combined-slip weighting function.

## 5. Aligning moment (TY07)
trail = trail0 (Fz/Fz0)^(-nt) exp(−(alpha_eff/trailDecay)^2)
Mz = −trail Fy.

Trail falls with increasing effective slip angle. The restoring moment therefore decays at high slip even as lateral force remains substantial. No residual aligning torque or mechanical trail is included.

## 6. Verification (TY08)
The model tests examine zero slip, odd symmetry (zero camber), near-origin stiffness, zero contact load, the expected assumed load trends, combined force saturation, pure slip reduction, camber thrust direction and restoring moment sign. The separate MATLAB–Simulink check compares samples at identical inputs and times. This tests two implementations of the same equations; experimental validation would additionally require independent physical test data.

## 7. Performance (TY09)
At nominal load, calculations using the supplied coefficients give about 4950 N peak Fx at 10.78% slip and 5400 N peak Fy at 8.34° slip angle. The nominal longitudinal stiffness is 114345 N per unit slip ratio; cornering stiffness is 93960 N/rad. These are illustrative predictions, not measured grip values.

## Sources
- H. B. Pacejka, Tire and Vehicle Dynamics, 3rd ed., Elsevier, 2012 (general Magic Formula framework).
- A Procedure for Determining Tire-Road Friction Characteristics Using a Modification of the Magic Formula Based on Experimental Results, Sensors 18(3), 896, 2018. https://doi.org/10.3390/s18030896 (Eq. 1, pure-slip B,C,D,E form).
- MathWorks documentation: MATLAB Function block programmatic configuration and Simulink.SimulationInput.setExternalInput.

The numerical coefficients and simplified load/camber/trail/friction-ellipse extensions are project assumptions, not values supplied by these sources.
