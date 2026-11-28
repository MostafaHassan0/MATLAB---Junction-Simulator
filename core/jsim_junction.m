function J = jsim_junction(A, B, EFl, EFr, C, G)
% JSIM_JUNCTION  Depletion approximation for the junction between layer A
% (left) and layer B (right), hetero or homo, pn or isotype.
%   G : optional profile from jsim_grading (graded doping); omitted = abrupt
%   EFl, EFr : Fermi levels of the two neutral layers (eV) (bias included)
% Built-in voltage comes from the work-function difference,
%   q*psi_l - q*psi_r = (EFr + W_B) - (EFl + W_A),  W = chi - (EF - Ec),
% and for a pn junction the depletion widths are (M&K Sec. 4.2, hetero form)
%   x1 = sqrt( 2 e1 e2 N2 Vt / (q N1 (e1 N1 + e2 N2)) ),  x2 = x1 N1/N2.
q = C.q; kT = C.kT;
if nargin < 6, G.r1 = 0; G.r2 = 0; end
J.dEc  = A.chi - B.chi;                       % Ec(B) - Ec(A) (eV)
J.dEv  = (A.chi + A.Eg) - (B.chi + B.Eg);     % Ev(B) - Ev(A) (eV)
dpsi   = (EFr + B.Wf) - (EFl + A.Wf);         % psi_left - psi_right (V)
dpsi0  = B.Wf - A.Wf;                         % same, at equilibrium
J.kind = [A.type B.type];
J.isPN = A.type ~= B.type;
J.Va   = EFl - EFr;                           % forward-positive bias (n|p and isotype)
if A.type == 'p' && B.type == 'n', J.Va = -J.Va; end
J.warn = ''; J.ok = true;                     % ok = false: no depletion solution
if J.isPN
    s = 1; if A.type == 'p', s = -1; end       % field points from n to p
    J.Vbi = s*dpsi0;  J.Vt = s*dpsi;
    Vte = J.Vt;
    if Vte < 2*kT
        Vte = 2*kT; J.ok = false;
        J.warn = 'forward bias reaches V_bi: depletion approximation no longer valid (high injection)';
    end
    e1 = A.eps; e2 = B.eps; N1 = A.N; N2 = B.N;
    J.x1   = sqrt(2*e1*e2*N2*Vte/(q*N1*(e1*N1 + e2*N2)));
    J.x2   = J.x1*N1/N2;
    J.Emax = q*N1*J.x1/e1;                                % V/cm (left side of interface)
    J.Cj   = sqrt(q*e1*e2*N1*N2/(2*(e1*N1 + e2*N2)*Vte)); % F/cm^2
    J.sgn  = s;
    % share of Vt on each side (useful for the HBT spike discussion)
    J.V1 = q*N1*J.x1^2/(2*e1);  J.V2 = q*N2*J.x2^2/(2*e2);
    if G.r1 > 0 || G.r2 > 0                               % graded doping
        [J.x1, J.x2, ok] = graded_widths(A, B, Vte, N1*J.x1, G, C);
        J.ok = ok;
        if ~ok && isempty(J.warn)
            J.warn = 'forward bias too high for the graded depletion approximation';
        end
        [Q, M1] = jsim_ramp(J.x1, N1, G.r1);  [~, M2] = jsim_ramp(J.x2, N2, G.r2);
        J.Emax = q*Q/e1;  J.Cj = 1/(J.x1/e1 + J.x2/e2);
        J.V1 = q*M1/e1;   J.V2 = q*M2/e2;
    end
else
    J.Vbi = abs(dpsi0);  J.Vt = abs(dpsi);
    sg = sign(dpsi); if sg == 0, sg = 1; end
    if A.type == 'n', depLeft = dpsi > 0; else, depLeft = dpsi < 0; end
    J.x1 = 0; J.x2 = 0;
    if depLeft
        J.x1 = sqrt(2*A.eps*J.Vt/(q*A.N)); J.Emax = q*A.N*J.x1/A.eps;
    else
        J.x2 = sqrt(2*B.eps*J.Vt/(q*B.N)); J.Emax = q*B.N*J.x2/B.eps;
    end
    J.Cj = NaN; J.sgn = sg; J.V1 = NaN; J.V2 = NaN;
    J.warn = 'isotype junction: depletion approximation only on the depleted side (accumulation layer from the numerical solution)';
end
J.W = J.x1 + J.x2;
end

function [x1, x2, ok] = graded_widths(A, B, Vt, Qabr, G, C)
% Depletion depths for the doping ramp Nd - Na = a x, clipped at the layer doping.
% The unknown is the charge Q (cm^-2) on each side (equal by neutrality):
%   q M1/e1 + q M2/e2 + kT ln(N1/N(x1)) + kT ln(N2/N(x2)) = Vt
% The logarithms are the part of the drop that lies in the neutral part of the
% ramp when the depletion edge is still inside it (M&K: Vbi depends on N at the
% edges).  They vanish once the edges reach the uniform layers.  The physical
% root is the largest Q.  The left side F is convex in Q and F >= 0 at the abrupt
% charge Qabr, so Newton steps from there approach the root from above.  If the
% forward bias is so high that there is no root (ok = false) the minimum is used.
Q = Qabr; ok = false;
for it = 1:60
    [F, dF] = excess(Q, A, B, Vt, G, C);
    if dF <= 0, break; end
    d = F/dF;
    if d >= Q, break; end
    Q = Q - d;
    if abs(d) < 1e-10*Q, ok = true; break; end
end
if ~ok
    lo = 1e-8*Qabr; hi = Qabr;                  % dF/dQ changes sign at the minimum
    for it = 1:60
        Q = sqrt(lo*hi); [~, dF] = excess(Q, A, B, Vt, G, C);
        if dF < 0, lo = Q; else, hi = Q; end
    end
end
x1 = side(Q, A, G.r1); x2 = side(Q, B, G.r2);
end

function [F, dF] = excess(Q, A, B, Vt, G, C)
[a, m1, l1] = side(Q, A, G.r1);  [b, m2, l2] = side(Q, B, G.r2);
F  = C.q*(m1/A.eps + m2/B.eps) - Vt;
dF = C.q*(a/A.eps + b/B.eps);
if l1 > 0, F = F + C.kT*l1; dF = dF - C.kT/(2*Q); end
if l2 > 0, F = F + C.kT*l2; dF = dF - C.kT/(2*Q); end
end

function [s, M, l] = side(Q, L, r)
% depth s, moment M and l = ln(N/N(s)) of one side that holds the charge Q
Qr = L.N*r/2;
if r > 0 && Q < Qr
    s = sqrt(2*r*Q/L.N);  l = log(r/s);
else
    s = r + (Q - Qr)/L.N; l = 0;
end
[~, M] = jsim_ramp(s, L.N, r);
end
