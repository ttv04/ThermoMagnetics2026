% Open FEMM
openfemm;
newdocument(0);

% Define problem


% Set up the material needed: Air and Copper 18 AWG blocks
mi_getmaterial('Air');
mi_getmaterial('18 AWG');

% Create a circuit spec for the coil
mi_addcircprop('Coil', 1, 1);


function analyze()
    mi_saveas('circle.FEM');
    mi_createmesh;
    mi_analyze;
    mi_loadsolution;
    mo_showdensityplot(1, 0, 0.00759254755237908, 5.41379792221522e-006, 'mag'); 
end


frame_rate = 10;

n = 4;
circ_ang = 360;
max_seg = 10;

center = [5, 5];
radius = 1;

function [x, y] = arc_point(alpha, center, radius)
    x = center(1) + radius * cosd(alpha);
    y = center(2) + radius * sind(alpha);
end

function [x, y] = arc_midpoint(alpha1, alpha2, center, radius)
    
    alpha = (alpha1 + alpha2) / 2;

    [x_, y_] = arc_point(alpha, center, radius);
    x = x_;
    y = y_;
    
end

function [x, y] = arc_center(alpha1, alpha2, center, radius)
    [x_mid, y_mid] = arc_midpoint(alpha1, alpha2, center, radius);
    
    x = (x_mid + center(1)) / 2;
    y = (y_mid + center(2)) / 2;

end

function [x, y] = midpoint(x1, y1, x2, y2)
    x = (x1 + x2) / 2;
    y = (y1 + y2) / 2;
end

segs = zeros(n, 2);

for i = 1:n
    alpha = (i - 1) * circ_ang / n;
    [x, y] = arc_point(alpha, center, radius);
    segs(i, 1) = x;
    segs(i, 2) = y;

    mi_addnode(segs(i, 1), segs(i, 2));
end
mi_addnode(center(1), center(2));

mi_zoomnatural;

air_x = center(1) + radius;
air_y = center(2) + radius;
mi_addblocklabel(air_x, air_y);
mi_selectlabel(air_x, air_y);
mi_setblockprop('Air', 1, 0, '<None>', 0, 0, 0);
mi_clearselected;
mi_refreshview;

mi_addsegment(center(1), center(2), segs(1, 1), segs(1, 2));

% Create IABC boundary
mi_makeABC(7, 2, 5, 5);

for i = 1:n
    node1 = i;
    node2 = i + 1;
    if node2 == n + 1
        node2 = 1;
    end

    alpha1 = node1 * circ_ang / n;
    alpha2 = node2 * circ_ang / n;


    x1 = segs(node1, 1);
    y1 = segs(node1, 2);
    x2 = segs(node2, 1);
    y2 = segs(node2, 2);

    mi_addarc(x1, y1, x2, y2, circ_ang / n, max_seg);

    [x, y] = arc_center(0, alpha1, center, radius);

    mi_addsegment(center(1), center(2), x2, y2);
    mi_addblocklabel(x, y); 
    mi_selectlabel(x, y);
    mi_setblockprop('18 AWG', 1, 0, 'Coil', 0, 0, 1000);
    mi_clearselected;

    if i == n
        [mid_x, mid_y] = midpoint(center(1), center(2), x2, y2);
        mi_selectsegment(mid_x, mid_y);
        mi_deleteselectedsegments;
    end


    % mi_setblockprop('Steel', 0, 1, 'a', 0, 0, 0);
    
    mi_probdef(0,'inches','axi',1e-8,0,30);
    mi_refreshview;
    analyze();
    pause(frame_rate);
    
    [mid_x, mid_y] = midpoint(center(1), center(2), x2, y2);
    mi_selectsegment(mid_x, mid_y);
    mi_deleteselectedsegments;

    if i == n
        continue;
    end
    
    mi_selectlabel(x, y);
    mi_deleteselectedlabels;

end

%{
for i = 1:n
    node1 = i;
    node2 = i + 1;
    if node2 == n + 1
        node2 = 1;
    end

    pause(frame_rate);

    midpoint_x = (segs(node1, 1) + segs(node2, 1)) / 2;
    midpoint_y = (segs(node1, 2) + segs(node2, 2)) / 2;

    mi_selectarcsegment(midpoint_x, midpoint_y);
    mi_deleteselectedarcsegments;
    mi_refreshview;
end
%}

% disp(segs);