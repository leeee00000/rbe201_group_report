% Unmodified geometry from classroom_1453/build_room_maps.m in the parent zip.
function [xy,wall,route,anchors,link] = floorDrawing(out)
% Pixel centres digitised in the original 1008 x 1251 JPEG (MATLAB 1-based).
% Source: codex-clipboard-6bf56ade-3552-44d8-9521-03eebd5dac0e.jpg
% Local dark circles/squares were fitted at each labelled marker. The bar
% ends use darkness-weighted centres over image rows 1096:1099. Extra digits
% are retained for reproducibility. One pixel corresponds to about 1.3 cm.
bar = [777.662 853.747]; % 1 m
ppm = diff(bar);
corners = [
    275.746 230.437  % A
    894.568 347.469  % B
    894.598 977.333  % C
    275.754 1094.355  % D
    325.580 1027.494  % E (start)
    803.564 940.505  % P (acute turn)
    340.019 295.558  % U
    809.227 391.982  % V
    549.377 298.010  % F (planned finish)
    712.672 939.694  % purple endpoint 1
    719.510 964.293  % purple endpoint 2
    333.220 935.463  % O
];
S = [
    431.613 1028.666  % S01
    522.622 1020.498  % S02
    607.422 996.546  % S03
    699.123 970.544  % S04
    698.432 939.037  % S05
    607.435 938.345  % S06
    515.764 937.650  % S07
    424.788 936.296  % S08
    425.475 845.202  % S09
    517.164 845.884  % S10
    608.127 846.569  % S11
    699.773 847.934  % S12
    700.473 756.184  % S13
    609.500 755.518  % S14
    517.824 754.780  % S15
    426.831 753.434  % S16
    427.517 662.388  % S17
    518.506 663.079  % S18
    610.173 663.717  % S19
    701.186 665.114  % S20
    702.514 573.351  % S21
    610.850 572.642  % S22
    519.856 571.961  % S23
    428.202 570.609  % S24
    429.577 479.526  % S25
    520.569 480.227  % S26
    612.265 480.882  % S27
    703.221 482.273  % S28
    703.872 390.512  % S29
    612.890 389.792  % S30
    521.235 389.150  % S31
    430.271 387.733  % S32
    430.941 296.671  % S33
    522.614 297.386  % S34
];
% Compute perpendicular distances to the finite AB and DC segments.
pairs = [5 4;6 3;7 1;8 2];
four = vecnorm(corners(pairs(:,1),:)-corners(pairs(:,2),:),2,2);
walls = [wallDistance(S(2,:),corners(4,:),corners(3,:)); ...
         wallDistance(corners(9,:),corners(1,:),corners(2,:))];
purple = norm(corners(10,:)-corners(11,:));
% Compare regular rows S05-S34 only. Exclude the oblique entrance.
G = [8 7 6 5;9 10 11 12;16 15 14 13;17 18 19 20; ...
     24 23 22 21;25 26 27 28;32 31 30 29;33 34 NaN NaN];
gridX = nan(size(G)); gridY = gridX;
gridX(isfinite(G)) = S(G(isfinite(G)),1);
gridY(isfinite(G)) = S(G(isfinite(G)),2);
rowStep = hypot(diff(gridX,1,1),diff(gridY,1,1));
colStep = hypot(diff(gridX,1,2),diff(gridY,1,2));
pitch = [mean(rowStep,'all','omitnan');mean(colStep,'all','omitnan')];
names = ["ED";"PC";"UA";"VB";"S02 perpendicular to DC";"F perpendicular to AB"; ...
    "Purple segment";"Row spacing (mean)";"Within-row spacing (mean)"];
label = [110;122;122;133;35;20;34.1;120;NaN];
observed = 100/ppm*[four;walls;purple;pitch];
delta = observed-label;
rmse = sqrt(mean(delta(1:4).^2));
peak = max(abs(delta(1:4)));
checks = table(names,label,round(observed,1),round(delta,1), ...
    'VariableNames',{'geometry','label_cm','from_drawing_cm','drawing_minus_label_cm'});
writetable(checks,fullfile(out,'geometry_checks.csv'));
fprintf('Scale %.3f px/m. Four corners only: RMSE %.2f cm, max |difference| %.2f cm.\n',ppm,rmse,peak);
fprintf('Approximate straight OP %.2f m, OU %.2f m.\n', ...
    norm(corners(6,:)-corners(12,:))/ppm,norm(corners(7,:)-corners(12,:))/ppm);


% Additional green wall centres digitised on the same drawing.
left = [271.92 261;266.34 293;261.33 325;256.76 357;252.67 389;248.97 421;245.71 453;242.91 485;240.51 517;238.7 549;237.16 581;236.08 613;235.83 645;235.78 677;235.93 709;236.83 741;237.96 773;239.81 805;241.9 837;244.28 869;247.23 901;251 933;254.95 965;259.27 997;264 1029;269.31 1061];
right = [893.28 366;888.45 393;884.18 420;880.42 447;877.04 474;874.04 501;871.65 528;869.63 555;867.96 582;866.84 609;866 636;865.86 663;865.91 690;866.18 717;867.44 744;868.92 771;870.8 798;873.04 825;875.93 852;879.06 879;882.8 906;886.94 933];
edge = [corners(1:2,:);right;corners(3:4,:);flipud(left);corners(1,:)];
ex = corners(6,:)-corners(12,:); ex = ex/norm(ex);
ey = [ex(2) -ex(1)];
meters = @(p) (p-corners(12,:))*[ex;ey]'/ppm;
xy = meters(S); wall = meters(edge); anchors = meters(corners);
link = anchors(10:11,:); % The purple segment carries no station.
% Reconstruct straight lanes from the drawing. Left and right turns use
% O/U and P/V respectively. Approximate first shallow bend digitised at E.
route = [anchors(5,:);meters([492.5 1029.2]);anchors(6,:);anchors(12,:)];
for k=1:6
    thisRow = 9+4*(k-1);
    h = mean(xy(thisRow:thisRow+3,2));
    ends = [0 anchors(6,1)];
    if mod(k,2)==0, ends = fliplr(ends); end
    route = [route;ends(:),[h;h]]; %#ok<AGROW>
end
route(15,:) = anchors(8,:);
route = [route;anchors(7,:);anchors(9,:)];
assert(size(route,1)==18 && all(inpolygon(route(:,1),route(:,2),wall(:,1),wall(:,2))));
writetable(array2table(route,'VariableNames',{'route_x_m','route_y_m'}),fullfile(out,'planned_route.csv'));
writetable(array2table(wall,'VariableNames',{'wall_x_m','wall_y_m'}),fullfile(out,'drawn_boundary.csv'));
end

function d = wallDistance(p,a,b)
v = b-a;
t = dot(p-a,v)/dot(v,v);
assert(t>=0 && t<=1,'Foot of perpendicular is outside the segment.');
d = norm(p-(a+t*v));
end

