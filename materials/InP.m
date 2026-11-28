function m = InP()
% INP  InP material data at T = 300 K.
% Edit the numbers here to change the material everywhere in the app.
% Sources: Ioffe NSM InP. The InP/InGaAs offset is set by materials/pairs/band_offsets.m (Forrest et al. 1984: dEc = 0.39 dEg).
m.name  = 'InP';
m.Eg    = 1.344;   % band gap (eV)
m.chi   = 4.38;   % electron affinity (eV)
m.eps_r = 12.5;   % relative permittivity
m.Nc    = 5.7e17;   % conduction-band effective density of states (cm^-3)
m.Nv    = 1.1e19;   % valence-band effective density of states (cm^-3)
% Doping-dependent mobility (Caughey-Thomas form, cm^2/V s):
%   mu(N) = mu_min + (mu_max - mu_min) / (1 + (N/N_ref)^alpha)
m.mu_n  = struct('mu_max', 5400,  'mu_min', 400,  'N_ref', 1.0e17, 'alpha', 0.5);
m.mu_p  = struct('mu_max', 200, 'mu_min', 20, 'N_ref', 1.0e17, 'alpha', 0.5);
% SRH lifetime: tau(N) = tau0 / (1 + N/N_srh)   (s)
m.tau_n0 = 1e-9;  m.tau_p0 = 1e-9;  m.N_srh = 1e19;  % III-V: radiative/Auger dominate, weak SRH doping dependence
% Critical field at N = 1e16 cm^-3 (V/cm), for the breakdown estimate (jsim_breakdown):
%   Ec(N) = Ec16 (N/1e16)^(1/8).  Ec16_est = true means scaled, not measured.
% Source: Hollis et al., SAND2020-13717C (osti.gov/servlets/purl/1835966), normalised data.
m.Ec16 = 5.0e5;  m.Ec16_est = false;
% Intrinsic density computed from Nc, Nv and Eg (cm^-3); set ni_override to
% a number to force a value (Nc and Nv are then scaled by the same factor).
m.ni = sqrt(m.Nc*m.Nv)*exp(-m.Eg/(2*0.025852));
m.ni_override = [];
end
