function fig=bendEffect(A,B,G,tapeFaces,fullFaces)
% Reprocess the same time window both ways. Coverage, not a second trial.
fig=figure('Color','w','Visible','off','Position',[30 30 1310 935],'Name','Effect of sampling at bends');
% Use larger labels for the main run at the report's 155 mm print width.
paper=B.key=="D15_1448";
if paper, fig.Position=[30 30 915 645]; end
tl=tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
ink=[.035 .164 .234]; sea=[.004 .39 .35]; red=[.69 .085 .14];
if ~paper
    title(tl,"How bend readings change the map    |    "+B.label+" UTC+8",'FontSize',18,'Color',ink);
    subtitle(tl,{sprintf('Same run, same 1.80 m edge limit   ·   Adding %d bend readings increases the area by %.2f m² (%.1f%% relative).', ...
        B.mapped_turn,B.area_m2-B.tape_area_m2,100*(B.area_m2/B.tape_area_m2-1)), ...
        'Shading shows the interpolation area. The right-hand strip remains outside the limit despite the measured corners.'},'FontSize',11);
end
p=[A.x_m_approx A.y_m_approx];
for k=1:2
    ax=nexttile(tl); hold(ax,'on');
    fill(ax,G.wall(:,1),G.wall(:,2),[.935 .949 .96],'EdgeColor',[.20 .39 .445],'LineWidth',1.5);
    idx=A.kind=="tape" & A.used_in_map;
    if k==1
        f=tapeFaces; shade=[.69 .833 .9]; area=B.tape_area_m2; lab='A    Tape readings only';
    else
        idx=A.used_in_map;
        f=fullFaces; shade=[.64 .865 .811]; area=B.area_m2; lab='B    Tape and bend readings';
    end
    patch(ax,'Faces',f,'Vertices',p,'FaceColor',shade,'EdgeColor',shade,'LineWidth',.22);
    if paper
        labels=["34 crossings","34 crossings + 16 bends"];
        title(ax,labels(k),'Color',ink,'FontSize',16,'FontWeight','bold');
        subtitle(ax,sprintf('%.2f m²  (%.1f%%)',area,100*area/G.area),'FontSize',14);
    else
        title(ax,lab,'Color',ink,'FontSize',14);
        subtitle(ax,sprintf('%d located readings    /    %.2f m²    /    %.1f%% of the drawing',nnz(idx),area,100*area/G.area),'FontSize',11);
    end
    r=G.path;
    route=plot(ax,r(:,1),r(:,2),'-','LineWidth',1.15,'Color',[.245 .331 .371]);
    a=idx & A.kind=="tape"; b=idx & A.kind=="turn";
    tape=scatter(ax,p(a,1),p(a,2),53,ink,'filled','MarkerEdgeColor','w','LineWidth',1.1);
    if k==2
        turn=scatter(ax,p(b,1),p(b,2),75,'s','MarkerFaceColor',sea,'MarkerEdgeColor','w','LineWidth',1.2);
    end
    for j=find(idx)'
        x=p(j,1); y=p(j,2); id=A.physical_station(j); col=ink;
        fs=9;
        if paper
            fs=12;
            if b(j)
                col=sea;
                if id=="T01", x=x-.32; y=y+.39;
                elseif id=="T16", x=x+.56; y=y-.36;
                elseif x>3, x=x-.56; y=y+.35;
                else, x=x+.56; y=y+.35; end
            else
                if k==2 && id~="S18", continue; end
                if id=="S04", x=x+.49; y=y-.21;
                elseif ismember(id,["S33","S34"]), y=y-.37;
                else, y=y+.36; end
                if id=="S18", col=red; end
            end
        elseif b(j)
            col=sea;
            if id=="T01", y=y+.32; elseif id=="T02", x=x+.39; y=y+.09;
            elseif x>3, x=x+.42; else, x=x-.41; end
        else
            if k==2 && id~="S18", continue; end
            if ismember(id,["S04","S33","S34"]), y=y-.25; else, y=y+.255; end
            if id=="S18", col=red; end
        end
        text(ax,x,y,id,'Color',col,'HorizontalAlignment','center','FontWeight','bold','FontSize',fs);
    end
    if ~any(A.physical_station=="S07")
        plot(ax,G.S(7,1),G.S(7,2),'x','LineWidth',2,'Color',red,'MarkerSize',9);
        text(ax,G.S(7,1),-.30,'S07 gap','Color',red,'FontWeight','bold','HorizontalAlignment','center');
    end
    if paper
        text(ax,-.34,-1.48,'E','FontSize',13,'FontWeight','bold','Color',ink);
        text(ax,2.88,8.10,'F','FontSize',13,'FontWeight','bold','Color',ink);
    else
        text(ax,r(1,1)-.06,r(1,2)-.25,'E','FontWeight','bold','Color',ink);
        text(ax,r(end,1)+.17,r(end,2)-.07,'F','FontWeight','bold','Color',ink);
    end
    axis(ax,'equal');
    set(ax,'XLim',[-1.67 7.85],'YLim',[-2.44 9.61],'XTick',-1:7,'YTick',-2:9, ...
        'GridAlpha',.08,'Layer','top','FontSize',10,'TickDir','out','Box','off','XColor',ink,'YColor',ink);
    grid(ax,'on');
    if paper
        set(ax,'FontSize',13,'XTick',0:2:6,'YTick',-2:2:8,'GridAlpha',.19);
        xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
    else
        xlabel(ax,'x from O towards P (m)'); ylabel(ax,'y from O towards U (m)');
    end
end
if paper
    blank=patch(ax,NaN,NaN,[.935 .949 .96],'EdgeColor',[.20 .39 .445]);
    lg=legend(ax,[route tape turn blank],{'Route','Crossing','Bend','No estimate'}, ...
        'Orientation','horizontal','Box','off','FontSize',13);
    lg.Layout.Tile='south';
end
end
