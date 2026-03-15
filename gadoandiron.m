% Scaling depth in "planar" mode does not change the magnetic flux in
% density plot

openfemm;
newdocument(0);

%% NOT SURE ABOUT THIS (needed to do some digging)
mi_addmaterial('Pure Gadolinium', ...
    1.1,  ...     % mu x — relative permeability in x (approx paramagnetic μr ≈ 1.1 at 300 K) 
    1.1,  ...     % mu y — same as mu x (isotropic metal response)
    0,    ...     % Hc — pure Gd metal is NOT a hard permanent magnet (no significant coercivity)
    0,    ...     % J — no applied source current
    7.63, ...     % Cduct — electrical conductivity ≈ 7.63 MS/m (σ ≈ 7.63×10^6 S/m) from resistivity data
    0,    ...     % Lam d — not laminated
    0,    ...     % Phi hmax — no significant hysteresis lag for linear paramagnet
    1,    ...     % Lam fill — fully dense metal
    0,    ...     % Lamtype — not laminated
    0,    ...     % Phi hx — no hysteresis lag in x
    0,    ...     % Phi hy — no hysteresis lag in y
    1,    ...     % nstr — single “strand” (not wire)
    0     ...    % dwire — not a wire
)
mi_getmaterial('Pure Iron');
mi_getmaterial('Air');

%% PROBLEM SETTING

mi_probdef(0, 'centimeters', 'planar', 1e-8, 1, 30);
frame_rate = 3;
y_axis = 5;
x_axis = 5;
h = 10; % Maximum distance between gadolinium and iron objects
n = 10; % The number of frames

% Gadolinium object specs
gado_x = 10; % width
gado_y = 1; % length

% Iron object specs
iron_x = 5;
iron_y = 5;

% Create a circuit spec for the coil
mi_addcircprop('Coil', 1, 1);

%%% DO WE NEED DIFFERENT COILS FOR DIFFERENT MATERIALS?

%% CODE

function analyze()
    mi_saveas('gadoandiron.FEM');
    mi_createmesh;
    mi_analyze;
    mi_loadsolution;
    mo_showdensityplot(1, 0, 0.00759254755237908, 5.41379792221522e-006, 'mag'); 
end

function [coor] = rect_center(x1, y1, x2, y2)
    coor(1) = (x1 + x2) / 2;
    coor(2) = (y1 + y2) / 2;
end

gado_rect = [y_axis - gado_x / 2, x_axis, y_axis + gado_x / 2, x_axis + gado_y];
mi_drawrectangle(gado_rect(1), gado_rect(2), gado_rect(3), gado_rect(4));
gado_label = rect_center(gado_rect(1), gado_rect(2), gado_rect(3), gado_rect(4));
mi_addblocklabel(gado_label(1), gado_label(2));
mi_selectlabel(gado_label(1), gado_label(2));
mi_setblockprop('Pure Gadolinium', 1, 0, 'Coil', 0, 0, 1000);
mi_clearselected;

air_label = [gado_rect(1) - 1, gado_rect(2) - 1];
mi_addblocklabel(air_label(1), air_label(2));
mi_selectlabel(air_label(1), air_label(2));
mi_setblockprop('Air', 1, 0, '<None>', 0, 0, 0);
mi_clearselected;

mi_makeABC(7, 14, 5, 12.5);
mi_zoomnatural;

for i = n:-1:0
    d_ax = x_axis + gado_y + (i / n) * h;

    iron_rect = [y_axis - iron_x / 2, d_ax, y_axis + iron_x / 2, d_ax + iron_y];
    mi_drawrectangle(iron_rect(1), iron_rect(2), iron_rect(3), iron_rect(4));

    iron_label = rect_center(iron_rect(1), iron_rect(2), iron_rect(3), iron_rect(4));
    mi_addblocklabel(iron_label(1), iron_label(2));
    mi_selectlabel(iron_label(1), iron_label(2));
    mi_setblockprop('Pure Iron', 1, 0, 'Coil', 0, 0, 1000);
    mi_clearselected;

    mi_refreshview;
    analyze;
    pause(frame_rate);

    if i == 0
        continue;
    end

    mi_selectrectangle(iron_rect(1), iron_rect(2), iron_rect(3), iron_rect(4));
    mi_selectlabel(iron_label(1), iron_label(2));
    mi_deleteselected;
    mi_clearselected;

end

