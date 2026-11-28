function [Q, M] = jsim_ramp(s, N, r)
% JSIM_RAMP  Charge and first moment of one side of a (graded) junction.
% Doping at distance s from the junction: N*s/r inside the ramp (s < r), N beyond.
%   Q = integral_0^s N(t) dt      (cm^-2),  field     = q Q/eps
%   M = integral_0^s t N(t) dt    (cm^-1),  potential = q M/eps
% r = 0 is the abrupt junction.
if r <= 0
    Q = N*s;  M = N*s.^2/2;
else
    u = min(s, r);
    Q = N*u.^2/(2*r) + N*max(s - r, 0);
    M = N*u.^3/(3*r) + N*(max(s, r).^2 - r^2)/2;
end
end
