% Reproduce the two sampling plans. Schematic units only, y increases down.
base = fileparts(mfilename('fullpath'));
r = readtable(fullfile(base,'..','evidence','run-0a780535-sampling.csv'),'TextType','string');
% console_navigation.py DEFAULT_LAYOUT, see sources.md
v = [70 170;70 272;188 560;188 170;305 170;305 560;422 560;422 170;
     539 170;539 560;656 560;656 170;773 170;773 560;890 560;890 170;
     1007 170;1007 356];
rows = [248 326 404 482]';
P = zeros(0,2); T = v(2:end-1,:); ids = strings(0,1);
for i = 1:size(v,1)-1
    d = v(i+1,:)-v(i,:);
    if d(2) ~= 0
        u = (rows-v(i,2))/d(2);
        for t = sort(u(u>0 & u<1))'
            P(end+1,:) = v(i,:) + t*d;
            ids(end+1,1) = sprintf('P%02d',size(P,1));
        end
    end
    if i <= size(T,1)
        ids(end+1,1) = sprintf('T%02d',i);
    end
end
assert(isequal(ids,r.label) && size(P,1)==34 && size(T,1)==16)
assert(all(r.pending_event<r.success_event) && numel(unique(r.success_event))==50)
assert(all(isfinite([r.temperature_c;r.humidity_rh])))
for k=1:2
    f=figure('Visible','off','Color','white','Position',[100 100 800 390]);
    ax=axes(f,'Position',[0 0 1 1]); hold(ax,'on')
    set(ax,'YDir','reverse','FontName','Arial')
    axis(ax,'equal'); axis(ax,[15 1060 110 620]); axis(ax,'off')
    for y=rows'
        plot(ax,[42 1032],[y y],':','Color',[.71 .76 .81],'LineWidth',1.5)
    end
    plot(ax,v(:,1),v(:,2),'-','Color',[.35 .42 .49],'LineWidth',2.5)
    plot(ax,P(:,1),P(:,2),'o','MarkerSize',10,'MarkerFaceColor','#00609b','MarkerEdgeColor','w')
    % Identify both gaps discussed in the text on both panels.
    for j=[8 9 28 29]
        text(ax,P(j,1)+15,P(j,2)-23,sprintf('P%02d',j),...
            'FontSize',16,'FontWeight','bold','Color','#004671')
    end
    if k==2
        plot(ax,T(:,1),T(:,2),'d','MarkerSize',13,'MarkerFaceColor','#c54b0c','MarkerEdgeColor','w')
        for j=[2:16]
            text(ax,T(j,1),T(j,2)+sign(T(j,2)-350)*37,sprintf('T%02d',j),...
                'HorizontalAlignment','center','FontWeight','bold','FontSize',17,'Color','#9e3304')
        end
        text(ax,97,282,'T01','FontWeight','bold','FontSize',17,'Color','#9e3304')
    end
    text(ax,70,134,'A','HorizontalAlignment','center','FontSize',16,'FontWeight','bold')
    text(ax,1007,389,'B','HorizontalAlignment','center','FontSize',16,'FontWeight','bold')
    exportgraphics(ax,fullfile(base,sprintf('plan%d.pdf',k)),'ContentType','vector',...
        'BackgroundColor','white','Padding','figure')
    close(f)
end
