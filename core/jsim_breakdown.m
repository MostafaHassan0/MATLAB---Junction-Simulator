function dev = jsim_breakdown(dev, C)
% JSIM_BREAKDOWN  Doping-based avalanche breakdown estimate of each pn junction.
% Critical field of a one-sided abrupt junction of doping N (cm^-3):
%   Ec(N) = Ec16 (N/1e16)^(1/8)        (Ec16 is in the material files)
% This is the same as an ionisation coefficient alpha = A E^7 with
%   A = 8 q 1e16/(eps Ec16^8),
% so breakdown is taken where the integral of A E^7 over the depletion region is 1.
% That covers two-sided, hetero and graded junctions: for an abrupt junction it is
%   (E1/Ec1(N1))^8 + (E2/Ec2(N2))^8 = 1,  E1, E2 = field on each side.
% Adds dev.BD(j):
%   BV     : estimated reverse voltage (V), NaN = not a pn junction, 0 = the field is
%            already critical without bias, Inf = above 1e5 V
%   Emax   : field on the left side of the interface at BV (V/cm)
%   x1, x2 : depletion depths at BV (cm)
%   mech   : 'avalanche', 'mixed' or 'tunnelling' (from BV against 4 Eg/q and 6 Eg/q)
%   est    : true if a critical field is scaled from another material
%   thin   : layers that would be fully depleted before BV
% and warnings when the applied reverse bias comes close to BV.
for j = 1:dev.nL-1
    A = dev.L(j); B = dev.L(j+1); G = dev.G(j);
    D = struct('BV', NaN, 'Emax', NaN, 'x1', NaN, 'x2', NaN, 'mech', '', 'est', false, 'thin', []);
    if dev.J(j).isPN
        D.est = A.Ec16_est || B.Ec16_est;
        [I0, J, g] = ionisation(A, B, G, C, 0);
        if I0 >= 1
            D.BV = 0;
        elseif ionisation(A, B, G, C, 1e5) < 1
            D.BV = Inf;
        else
            lo = 0; hi = 1e5;                  % the integral grows with reverse voltage
            for it = 1:60
                mid = (lo + hi)/2;
                if hi > 4*lo, mid = max(sqrt(lo*hi), 1e-3); end
                if mid >= hi || mid <= lo, mid = (lo + hi)/2; end
                if ionisation(A, B, G, C, mid) < 1, lo = mid; else, hi = mid; end
                if hi - lo < 1e-6*hi, break; end
            end
            D.BV = hi;
        end
        if isfinite(D.BV), [~, J, g] = ionisation(A, B, G, C, D.BV); end
        if isfinite(D.BV), D.Emax = J.Emax; D.x1 = J.x1; D.x2 = J.x2; end
        if D.BV < 4*g, D.mech = 'tunnelling';
        elseif D.BV < 6*g, D.mech = 'mixed';
        else, D.mech = 'avalanche';
        end
        D.thin = thin_layers(dev, j, D);
        V = -dev.V(j);                          % reverse voltage
        if V > 0 && D.BV == 0
            dev.warn{end+1} = sprintf('junction %d: so heavily doped that the field is above critical without bias; expect tunnelling current', j);
        elseif V > 0 && V >= D.BV
            dev.warn{end+1} = sprintf('junction %d: reverse bias %.3g V is ABOVE the estimated breakdown voltage %.3g V (%s); breakdown current is not modelled', j, V, D.BV, D.mech);
        elseif V > 0 && V >= 0.8*D.BV
            dev.warn{end+1} = sprintf('junction %d: reverse bias %.3g V is within 20 %% of the estimated breakdown voltage %.3g V (%s)', j, V, D.BV, D.mech);
        end
    end
    if j == 1, dev.BD = D; else, dev.BD(j) = D; end
end
end

function [I, J, g] = ionisation(A, B, G, C, Vr)
% ionisation integral at reverse voltage Vr; g = gap of the side that contributes most
EFr = A.EF + Vr; if A.type == 'p', EFr = A.EF - Vr; end
J = jsim_junction(A, B, A.EF, EFr, C, G);
I1 = side(A, J.x1, G.r1, C);  I2 = side(B, J.x2, G.r2, C);
I = I1 + I2;
g = A.Eg; if I2 > I1, g = B.Eg; end
end

function I = side(L, x, r, C)
% integral of A E^7 over one side (depth x, doping ramp r)
k = 8*C.q*1e16/(L.eps*L.Ec16);
Qx = jsim_ramp(x, L.N, r);
if r <= 0
    I = k*x*(C.q*Qx/(L.eps*L.Ec16))^7/8;       % triangular field
else
    s = linspace(0, x, 401);
    E = C.q*(Qx - jsim_ramp(s, L.N, r))/L.eps;
    I = trapz(s, k*(E/L.Ec16).^7);
end
end

function k = thin_layers(dev, j, D)
% layers with a fixed width that are depleted before BV (automatic end layers grow)
k = [];
if ~isfinite(D.BV) || D.BV == 0, return; end
d1 = D.x1; d2 = D.x2;
if j > 1, d1 = d1 + dev.J(j-1).x2; end
if j < dev.nL-1, d2 = d2 + dev.J(j+1).x1; end
isBase = @(m) m > 1 && m < dev.nL;
if (isBase(j) || ~dev.L(j).auto) && d1 > dev.L(j).width, k(end+1) = j; end
if (isBase(j+1) || ~dev.L(j+1).auto) && d2 > dev.L(j+1).width, k(end+1) = j + 1; end
end
