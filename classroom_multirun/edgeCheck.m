function fig=edgeCheck(A,B,previous,current,oldLimit,limit)
% Compare two edge limits on the SAME full set of recorded stations.
% Crop to the last two crossing columns. No extra vertices are introduced.
p=[A.x_m_approx A.y_m_approx];
right=find(A.kind=="turn" & A.used_in_map & p(:,1)>6);
assert(numel(right)==7);
ink=[.055 .19 .26]; sea=[.015 .38 .35]; amber=[.66 .31 .04];
fig=figure('Color','w','Visible','off','Position',[25 25 1100 800], ...
    'Name','Right-hand bends | Interpolation audit');
tl=tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
title(tl,'Which bend readings enter the interpolation?','Color',ink,'FontSize',18);
subtitle(tl,sprintf('Team DHT11 log   /   %s, 2026 (UTC+8)   /   Right edge of the route   /   Same %d readings in both tests', ...
    char(B.label),B.mapped_valid),'FontSize',12);
limits=[oldLimit limit];
for k=1:2
    ax=nexttile(tl); hold(ax,'on');
    if k==1, f=previous; else, f=current; end
    n=accumarray(f(:),ones(numel(f),1),[height(A) 1]);
    patch(ax,'Faces',f,'Vertices',p,'FaceColor',[.80 .93 .90], ...
        'EdgeColor',[.27 .56 .54],'LineWidth',1.05);
    cross=A.kind=="tape" & A.used_in_map;
    dots=scatter(ax,p(cross,1),p(cross,2),62,ink,'filled','MarkerEdgeColor','white');
    good=right(n(right)>0); unused=right(n(right)==0);
    bends=scatter(ax,p(good,1),p(good,2),95,sea,'s','filled','MarkerEdgeColor','white');
    open=scatter(ax,p(unused,1),p(unused,2),86,'s','MarkerFaceColor','white', ...
        'MarkerEdgeColor',amber,'LineWidth',1.8);
    for i=right'
        col=sea; if ~n(i), col=amber; end
        text(ax,6.43,p(i,2),sprintf('%s    %d',char(A.physical_station(i)),n(i)), ...
            'Color',col,'FontWeight','bold','FontSize',12,'VerticalAlignment','middle');
        text(ax,7.69,p(i,2),sprintf('%.1f °C    %d%%',A.temperature_c(i),A.humidity_rh(i)), ...
            'Color',ink,'FontSize',11,'VerticalAlignment','middle');
    end
    text(ax,6.43,7.75,'ID     Faces','FontSize',10,'FontWeight','bold','Color',ink);
    text(ax,7.69,7.75,'Temp.      RH','FontSize',10,'FontWeight','bold','Color',ink);
    title(ax,sprintf('%.2f m limit',limits(k)),'FontSize',15,'Color',ink);
    subtitle(ax,sprintf('%d of %d right bends used    /    %d of %d stations overall', ...
        numel(good),numel(right),nnz(n),B.mapped_valid),'FontSize',11.5);
    axis(ax,'equal');
    set(ax,'XLim',[3.18 9.65],'YLim',[-.68 8.09],'XTick',[3.6 4.8 6.18], ...
        'YTick',0:1.2:7.2,'YGrid','on','GridAlpha',.08,'FontSize',11, ...
        'XColor',ink,'YColor',ink,'TickDir','out','Box','off');
    xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
    if k==1, h=[dots bends open]; first=ax; end
end
lg=legend(first,h,{'Crossing','Bend in retained triangles','Bend with no retained triangle'}, ...
    'Orientation','horizontal','FontSize',11.5,'Box','off');
lg.Layout.Tile='south';
end
