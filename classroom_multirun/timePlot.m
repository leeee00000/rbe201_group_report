function fig=timePlot(A,B)
navy=[.06 .20 .29]; sea=[0 .45 .45]; gold=[.78 .33 .03]; red=[.74 .05 .16];
fig=figure('Name',char(B.label+" | Acquisition"),'Color','w','Position',[25 40 1170 850],'Visible','off');
tl=tiledlayout(fig,3,1,'TileSpacing','compact','Padding','compact');
title(tl,"DHT11 readings and response time    |    "+B.label+" UTC+8",'FontSize',17,'Color',navy);
subtitle(tl,sprintf('%d valid / %d requests   ·   %d first reads   ·   %d retries recovered   ·   %d timeout   ·   First trigger %s', ...
    B.valid,B.requests,B.first,B.retry,B.timeout,extractBetween(A.triggered_at(1),12,19)),'FontSize',11);
n=height(A); first=A.qc=="first"; turn=A.kind=="turn"; bad=~A.valid;
for k=1:3
    ax=nexttile(tl); hold(ax,'on'); x=A.elapsed_s;
    if k==1
        y=A.temperature_c; ylabel(ax,'Temperature (°C)'); margin=.09;
    elseif k==2
        y=A.humidity_rh; ylabel(ax,'Relative humidity (% RH)'); margin=.38;
    else
        x=(1:n)'; y=A.delay_s; ylabel(ax,'Delay (s)');
    end
    if k<=2
        plot(ax,x,y,'-','LineWidth',1.1,'Color',[.59 .71 .77]);
        ylim(ax,[min(y)-margin max(y)+margin]); xlim(ax,[-.02 1.02]*max(x));
        xlabel(ax,'Elapsed time at trigger (s)');
        for j=find(bad)'
            xline(ax,x(j),'--',A.software_ordinal(j)+"  timeout",'Color',red,'LabelOrientation','horizontal');
        end
    else
        stem(ax,x,y,'Color',[.55 .68 .73],'Marker','none','LineWidth',1.2);
        xlim(ax,[0 n+1]); ylim(ax,[-.07 1.22]*max([1;y]));
        xticks(ax,x); xticklabels(ax,A.software_ordinal); xtickangle(ax,65);
        xlabel(ax,'Software ID in trigger order (numeric = tape request, T or U = turn request)');
        for j=find(y>1)'
            text(ax,x(j),y(j)+.108*max(y),sprintf('%.2f',y(j)),'HorizontalAlignment','center','FontSize',8.5,'FontWeight','bold');
        end
    end
    h1=scatter(ax,x(first & ~turn),y(first & ~turn),44,navy,'filled','MarkerEdgeColor','w');
    h2=scatter(ax,x(first & turn),y(first & turn),53,sea,'s','filled','MarkerEdgeColor','w');
    h3=scatter(ax,x(~first & ~bad),y(~first & ~bad),61,'d','MarkerEdgeColor',gold,'MarkerFaceColor','w','LineWidth',1.5);
    h4=scatter(ax,x(bad),y(bad),78,red,'x','LineWidth',2);
    set(ax,'XColor',navy,'YColor',navy,'GridAlpha',.12,'FontSize',10,'Box','off','TickDir','out');
    grid(ax,'on');
end
lg=legend(ax,[h1 h2 h3 h4],{'First read at tape','First read at bend','Recovered by retry','Timeout'}, ...
    'Orientation','horizontal','Box','off','FontSize',11);
lg.Layout.Tile='south';
end
