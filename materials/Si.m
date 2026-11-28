function m = Si()
% SI  Si material data at T = 300 K.
% Edit the numbers here to change the material everywhere in the app.
% Values from the course book: Muller & Kamins, Device Electronics for Integrated
% Circuits, 3rd ed. ("M&K").  Eg, chi, eps_r, Nc, Nv, ni: Table 1.3 (p. 52-53).
% Mobility: Fig. 1.16 (p. 31).  Critical field: Table 4.1 (p. 186).  Lifetimes are
% NOT from the book (it gives no single value or doping law).
m.name  = 'Si';
m.Eg    = 1.124;  % band gap (eV)
m.chi   = 4.05;   % electron affinity (eV)
m.eps_r = 11.7;   % relative permittivity
m.Nc    = 2.8e19;    % conduction-band effective density of states (cm^-3)
m.Nv    = 1.04e19;   % valence-band effective density of states (cm^-3)
% Doping-dependent mobility (Caughey-Thomas form, cm^2/V s):
%   mu(N) = mu_min + (mu_max - mu_min) / (1 + (N/N_ref)^alpha)
% electrons: arsenic set (phosphorus: 1414, 68.5, 9.20e16, 0.711); holes: boron set
m.mu_n  = struct('mu_max', 1417,  'mu_min', 52.2, 'N_ref', 9.68e16, 'alpha', 0.680);
m.mu_p  = struct('mu_max', 470.5, 'mu_min', 44.9, 'N_ref', 2.23e17, 'alpha', 0.719);
% SRH lifetime: tau(N) = tau0 / (1 + N/N_srh)   (s)
m.tau_n0 = 1e-6;  m.tau_p0 = 1e-6;  m.N_srh = 5e16;
% Critical field at N = 1e16 cm^-3 (V/cm), for the breakdown estimate (jsim_breakdown):
%   Ec(N) = Ec16 (N/1e16)^(1/8).  Ec16_est = true means scaled, not measured.
% M&K Table 4.1: BV = 63 V at 1e16 (p. 209), so Ec16 = sqrt(2 q N BV/eps) = 4.41e5.
% (Hollis et al., SAND2020-13717C, gives 3.7e5 from newer normalised data.)
m.Ec16 = 4.41e5; m.Ec16_est = false;
% Intrinsic density computed from Nc, Nv and Eg (cm^-3); set ni_override to
% a number to force a value (Nc and Nv are then scaled by the same factor).
m.ni = sqrt(m.Nc*m.Nv)*exp(-m.Eg/(2*0.025852));
% M&K uses ni = 1.45e10, which its own Nc, Nv and Eg do not give (they give 6.2e9).
% ni is kept as in the book, so the app works with Nc and Nv about 2.3 times larger.
m.ni_override = 1.45e10;
end
