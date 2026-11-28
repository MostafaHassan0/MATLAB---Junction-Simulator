function G = jsim_grading(cfg, j)
% JSIM_GRADING  Profile of junction j from the configuration (widths in cm).
%   cfg.grade(j).kind : 'abrupt', 'doping', 'composition' or 'both'
%   cfg.grade(j).w    : total grading width (nm)
% A configuration without a "grade" field is abrupt everywhere.
%   G.dop, G.comp : is the doping / the composition graded?
%   G.r1, G.r2    : doping ramp on the left / right of the interface (0 = abrupt)
%   G.c1, G.c2    : composition grade on the left / right of the interface
%   G.e1, G.e2    : how far any grading reaches into the left / right layer
% pn junction: Nd - Na = a x with one slope a = (N1 + N2)/w, so the metallurgical
% junction stays at the interface and r1 : r2 = N1 : N2.  The composition grade is
% split like the depletion region, c1 : c2 = N2 : N1, so it lies mostly in the lightly
% doped layer (as in a real HBT); in the heavily doped layer it would be a barrier.
% Isotype doping is graded symmetrically, w/2 on each side.
G.kind = 'abrupt'; G.w = 0;
if isfield(cfg, 'grade') && numel(cfg.grade) >= j && ~isempty(cfg.grade(j).kind)
    G.kind = cfg.grade(j).kind; G.w = cfg.grade(j).w*1e-7;
end
if ~any(strcmp(G.kind, {'abrupt', 'doping', 'composition', 'both'}))
    error('jsim:grade', 'unknown junction profile "%s"', G.kind);
end
if ~strcmp(G.kind, 'abrupt') && ~(isfinite(G.w) && G.w > 0)
    error('jsim:grade', 'The grading width of junction %d must be a positive number (nm).', j);
end
G.dop  = any(strcmp(G.kind, {'doping', 'both'}));
G.comp = any(strcmp(G.kind, {'composition', 'both'}));
A = cfg.layers(j); B = cfg.layers(j+1);
isPN = lower(A.type(1)) ~= lower(B.type(1));
G.r1 = 0; G.r2 = 0;
if G.dop
    G.r1 = G.w/2; G.r2 = G.w/2;
    if isPN, G.r1 = G.w*A.N/(A.N + B.N); G.r2 = G.w*B.N/(A.N + B.N); end
end
G.c1 = G.comp*G.w*B.N/(A.N + B.N); G.c2 = G.comp*G.w*A.N/(A.N + B.N);
G.e1 = max(G.r1, G.c1); G.e2 = max(G.r2, G.c2);
G.warn = '';
% hand-set widths: keep the grade inside its layers
lim = [room(cfg, j), room(cfg, j+1)];
s = min([1, lim(1)/max(G.e1, 1e-30), lim(2)/max(G.e2, 1e-30)]);
if s < 1
    G.warn = sprintf('grading width reduced from %.3g to %.3g nm to fit the layers', G.w*1e7, s*G.w*1e7);
    G.w = s*G.w; G.r1 = s*G.r1; G.r2 = s*G.r2; G.c1 = s*G.c1; G.c2 = s*G.c2;
    G.e1 = s*G.e1; G.e2 = s*G.e2;
elseif G.comp && ~G.dop && strcmp(A.mat.name, B.mat.name)
    G.warn = 'same material on both sides, so composition grading has no effect';
end
end

function d = room(cfg, k)
% largest grade reach allowed in layer k (cm); automatic widths adapt instead
W = cfg.layers(k).W;
if isnan(W) || W <= 0, d = Inf; return; end
f = 0.8; if k > 1 && k < numel(cfg.layers), f = 0.45; end
d = f*W*1e-4;
end
