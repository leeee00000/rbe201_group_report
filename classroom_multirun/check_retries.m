function results = check_retries()
% Rebuild the mesh after each selection. Same run and geometry in all four cases.
root = fileparts(mfilename('fullpath'));
T = readtable(fullfile(root,'results','D15_1448','stations.csv'),'TextType','string');
T = T(T.used_in_map == 1 & T.status == "success",:);
assert(height(T)==50 && numel(unique(T.physical_station))==50)
bends = logical([0;0;1;1]);
retries = logical([0;1;0;1]);
pairs = zeros(4,1);
vertices = pairs;
area_m2 = pairs;
for i = 1:4
    keep = (bends(i) | T.kind=="tape") & (retries(i) | T.attempt==1);
    A = T(keep,:);
    pairs(i) = height(A);
    p = [A.x_m_approx A.y_m_approx];
    dt = delaunayTriangulation(p);
    f = dt.ConnectivityList;
    for k = 1:3
        delta = p(f(:,k),:) - p(f(:,mod(k,3)+1),:);
        f = f(vecnorm(delta,2,2)<=1.85,:);
    end
    u = p(f(:,2),:) - p(f(:,1),:);
    v = p(f(:,3),:) - p(f(:,1),:);
    area_m2(i) = sum(abs(u(:,1).*v(:,2)-u(:,2).*v(:,1)))/2;
    vertices(i) = numel(unique(f));
    if i==3
        assert(isequal(A.physical_station(setdiff(1:height(A),f(:))),"T14"))
    end
end
results = table(bends,retries,pairs,vertices,area_m2);
disp(results)
assert(isequal(pairs,[31;34;44;50]) && isequal(vertices,[31;34;43;50]))
assert(all(abs(area_m2-[26.78;31.30;42.11;52.41])<0.005))
end
