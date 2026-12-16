function fig=roomPlot(A,B,f,G)
navy=[.055 .19 .26]; red=[.73 .06 .16]; teal=[.0 .38 .37];
fig=figure('Name',char(B.label+" | Floor plan"),'Color','white','Position',[30 25 1310 924],'Visible','off');
if ~any(A.used_in_map)
    ax=axes(fig,'Position',[.10 .20 .83 .60]); hold(ax,'on')
    title(ax,"Location review    |    "+B.label+" UTC+8",'FontSize',19,'Color',navy);
    subtitle(ax,'Unconfirmed start. Open symbols show one candidate alignment. No interpolation or paired comparison.','FontSize',12);
    for k=1:height(A)
        if strlength(A.candidate(k))==0, continue; end
        n=str2double(extractAfter(A.candidate(k),1));
        plot(ax,k,n,'o','MarkerSize',10,'LineWidth',1.6,'Color',teal);
        text(ax,k,n+.62,A.candidate(k),'FontWeight','bold','HorizontalAlignment','center');
    end
    text(ax,12,14,{'Final leg','unresolved'},'HorizontalAlignment','center','FontWeight','bold','Color',red);
    xlim(ax,[.5 12.6]); ylim(ax,[8 21.8]); yticks(ax,9:20); xticks(ax,1:12);
    xline(ax,4.5,'--','Left pair','LabelOrientation','horizontal');
    xline(ax,7.5,'--','Right pair','LabelOrientation','horizontal');
    yline(ax,18,':','S18 candidate only','LabelHorizontalAlignment','left','Color',red);
    grid(ax,'on'); xlabel(ax,'Software ordinal'); ylabel(ax,'Candidate S number');
    return
end
% At 155 mm print width, leave the date and method to the LaTeX caption.
paper=B.key=="D15_1448";
if paper, fig.Position=[30 25 915 625]; end
tl=tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
if ~paper
    title(tl,"Classroom temperature and humidity    |    "+B.label+" UTC+8",'FontSize',18,'Color',navy);
    subtitle(tl,{sprintf('%d valid / %d requests   ·   %d mapped tape readings   ·   %d mapped bend readings   ·   %.1f m² shaded (%.1f%% of drawing)', ...
        B.valid,B.requests,B.mapped_tape,B.mapped_turn,B.area_m2,B.area_pct), ...
        'Trigger positions are approximate. Grey areas have no estimate. E and F mark the planned start and finish.'},'FontSize',11);
end
p=[A.x_m_approx A.y_m_approx];
for k=1:2
    ax=nexttile(tl); hold(ax,'on');
    fill(ax,G.wall(:,1),G.wall(:,2),[.928 .949 .963],'EdgeColor',[.21 .42 .46],'LineWidth',1.55);
    if k==1
        z=A.temperature_c; lim=[13.9 16.1]; steps=44;
        colors=[1 .937 .715;.983 .602 .266;.70 .173 .075]; label='Temperature (°C)';
        ticks=[13.9 14.5 15 15.5 16.1];
    else
        z=A.humidity_rh; lim=[51 56]; steps=40;
        colors=[.81 .946 .91;.24 .702 .744;.028 .27 .498]; label='Relative humidity (% RH)';
        ticks=51:56;
    end
    pal=interp1([0 .5 1],colors,linspace(0,1,steps+1));
    paint(ax,f,p,z,pal,lim);
    colormap(ax,pal); clim(ax,lim);
    cb=colorbar(ax,'eastoutside'); cb.Ticks=ticks; cb.FontSize=9;
    if paper
        cb.FontSize=13;
        title(ax,label,'Color',navy,'FontSize',16,'FontWeight','bold');
    else
        title(ax,label,'Color',navy,'FontSize',14);
        span=z(A.used_in_map);
        subtitle(ax,sprintf('Mapped values   %.1f to %.1f',min(span),max(span)),'FontSize',10);
    end
    r=G.path;
    h0=plot(ax,r(:,1),r(:,2),'-','Color',[.26 .32 .36],'LineWidth',1.05);
    for j=3:2:17
        v=r(j+1,:)-r(j,:); u=v/norm(v);
        mid=r(j,:)+.5*v; if j==17, mid=r(j,:)+.23*v; end
        q=mid+[.11*u;-.1*u+.074*fliplr(u);-.1*u-.074*fliplr(u)];
        fill(ax,q(:,1),q(:,2),[.20 .29 .34],'EdgeColor','none');
    end
    a=A.used_in_map & A.kind=="tape"; b=A.used_in_map & A.kind=="turn";
    h1=scatter(ax,p(a,1),p(a,2),51,navy,'filled','MarkerEdgeColor','w','LineWidth',1.05);
    h2=scatter(ax,p(b,1),p(b,2),62,teal,'s','filled','MarkerEdgeColor','w','LineWidth',1.2);
    c=A.used_in_map & A.qc=="retry";
    h3=scatter(ax,p(c,1),p(c,2),129,'o','MarkerEdgeColor',navy,'LineWidth',1.1);
    bad=~A.valid & isfinite(p(:,1));
    h4=scatter(ax,p(bad,1),p(bad,2),108,red,'x','LineWidth',2.6);
    if B.key=="D15_1442"
        scatter(ax,G.S(7,1),G.S(7,2),64,'s','MarkerFaceColor','white','MarkerEdgeColor',red,'LineWidth',1.5);
        text(ax,G.S(7,1),-.35,'S07 gap','Color',red,'HorizontalAlignment','center','FontWeight','bold','FontSize',9);
    end
    i=find(A.physical_station=="S18",1);
    if paper
        for name=["S18","S19"]
            q=find(A.physical_station==name);
            text(ax,p(q,1),p(q,2)+.44,name,'FontWeight','bold','FontSize',12, ...
                'Color',navy,'HorizontalAlignment','center');
        end
        text(ax,-.67,-.17,'O','Color',navy,'FontSize',13,'FontWeight','bold');
        text(ax,-.68,8.35,'U','Color',navy,'FontSize',13,'FontWeight','bold');
        text(ax,6.50,.05,'P','Color',navy,'FontSize',13,'FontWeight','bold');
    elseif ~isempty(i)
        c=navy; if ~A.valid(i), c=red; end
        text(ax,p(i,1),p(i,2)+.36,'S18','FontWeight','bold','BackgroundColor','w','Margin',1,'Color',c,'HorizontalAlignment','center');
    end
    if paper
        text(ax,-.34,-1.48,'E','FontSize',13,'FontWeight','bold','Color',teal);
        text(ax,2.88,8.11,'F','FontSize',13,'FontWeight','bold','Color',navy);
    else
        text(ax,r(1,1)-.05,r(1,2)-.24,'E','FontWeight','bold','Color',teal);
        text(ax,r(end,1)+.12,r(end,2)-.11,'F','FontWeight','bold','Color',navy);
    end
    axis(ax,'equal');
    set(ax,'XLim',[-1.65 7.8],'YLim',[-2.4 9.58],'XTick',-1:7,'YTick',-2:9, ...
        'GridAlpha',.095,'Layer','top','FontSize',10,'TickDir','out','Box','off','XColor',navy,'YColor',navy);
    grid(ax,'on');
    if paper
        set(ax,'FontSize',13,'XTick',0:2:6,'YTick',-2:2:8,'GridAlpha',.19);
        xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
    else
        xlabel(ax,'x from O towards P (m)'); ylabel(ax,'y from O towards U (m)');
    end
end
if paper
    blank=patch(ax,NaN,NaN,[.928 .949 .963],'EdgeColor',[.21 .42 .46]);
    lg=legend(ax,[h0 h1 h2 h3 blank],{'Route','Crossing','Bend','Retry','No estimate'}, ...
        'Orientation','horizontal','Box','off','FontSize',13);
else
    lg=legend(ax,[h0 h1 h2 h3 h4],{'Planned route','Tape trigger','Bend trigger','Retry ring','Timeout'}, ...
        'Orientation','horizontal','Box','off','FontSize',11);
end
lg.Layout.Tile='south';
end

function paint(ax,f,p,z,pal,lim)
% Vector isobands. Clip each retained triangle at its local linear contours.
% Do not display a new extremum or assign synthetic data to a trigger.
if isempty(f), return; end
t=(z-lim(1))/diff(lim)*(size(pal,1)-1);
assert(all(t(f(:))>=-1e-7 & t(f(:))<=size(pal,1)-1+1e-7));
for j=1:size(pal,1)
    cut=j-1.5;
    polys=zeros(4,2,size(f,1)); counts=zeros(1,size(f,1));
    for i=1:size(f,1)
        ids=f(i,:); v=t(ids); q=p(ids,:);
        if max(v)<cut || min(v)>=cut+1, continue; end
        n=0;
        for a=1:3
            b=mod(a,3)+1;
            if v(a)>=cut, n=n+1; polys(n,:,i)=q(a,:); end
            if xor(v(a)>=cut,v(b)>=cut)
                n=n+1; polys(n,:,i)=q(a,:)+(q(b,:)-q(a,:))*(cut-v(a))/(v(b)-v(a));
            end
        end
        counts(i)=n;
    end
    for m=3:4
        if ~any(counts==m), continue; end
        v=reshape(permute(polys(1:m,:,counts==m),[1 3 2]),[],2);
        patch(ax,'Vertices',v,'Faces',reshape(1:size(v,1),m,[])', ...
            'FaceColor',pal(j,:),'EdgeColor',pal(j,:),'LineWidth',.14);
    end
end
end
