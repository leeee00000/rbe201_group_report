function fig=overview(B,H)
% Compare denominators separately. Only measurements at supported locations
% enter the third panel. A missing result is never replaced by a later run.
fig=figure('Color','w','Visible','off','Position',[15 35 1290 888],'Name','RBE201 | Five-run comparison');
navy=[.045 .17 .253]; mid=[.25 .38 .45]; sea=[.02 .47 .45]; amber=[.92 .53 .13]; red=[.72 .08 .14];
bg=axes(fig,'Position',[0 0 1 1],'Visible','off','XLim',[0 1],'YLim',[0 1]); hold(bg,'on')
label(bg,.055,.953,'Five classroom runs    /    DHT11 measurements',21,navy,true);
label(bg,.055,.905,'14–15 December 2026   ·   UTC+8   ·   Each row is one recorded run. Readings at bends began on 15 December.',11.5,mid,false);
plot(bg,[.055 .954],[.876 .876],'Color',[.75 .81 .84]);
label(bg,.056,.830,'A    Readings per run',14,navy,true);
label(bg,.538,.830,'B    Estimated interpolation area',14,navy,true);
ax=axes(fig,'Position',[.146 .553 .321 .238]); hold(ax,'on');
h=barh(ax,[B.first B.retry B.timeout+B.other_failure],.59,'stacked','EdgeColor','none');
h(1).FaceColor=navy; h(2).FaceColor=amber; h(3).FaceColor=red;
for j=1:height(B)
    text(ax,B.requests(j)+1,j,sprintf('%d/%d',B.valid(j),B.requests(j)),'FontWeight','bold','FontSize',9.5,'Color',navy);
end
style(ax,B,61); xlabel(ax,'Requests (count)  ·  labels show valid / total');
leg=legend(ax,h,{'First read','Retry','Failed'},'Orientation','horizontal','Box','off','FontSize',10);
leg.Units='normalized'; leg.Position=[.142 .443 .305 .039];
ax=axes(fig,'Position',[.626 .553 .319 .238]); hold(ax,'on');
h=barh(ax,[B.tape_area_m2 B.area_m2-B.tape_area_m2],.59,'stacked','EdgeColor','none');
h(1).FaceColor=[.28 .44 .55]; h(2).FaceColor=sea;
for j=1:height(B)
    if B.mapped_valid(j)==0, s='Location pending'; else, s=sprintf('%.1f',B.area_m2(j)); end
    text(ax,B.area_m2(j)+.8,j,s,'FontWeight','bold','FontSize',9.5,'Color',navy);
end
style(ax,B,50); xlabel(ax,'Area inside accepted triangles (m²)');
leg=legend(ax,h,{'Tape only','Added by bends'},'Orientation','horizontal','Box','off','FontSize',10);
leg.Units='normalized'; leg.Position=[.61 .443 .332 .039];
plot(bg,[.055 .954],[.415 .415],'Color',[.75 .81 .84]);
label(bg,.056,.374,'C    Physical station S18',14,navy,true);
label(bg,.357,.373,'Second crossing between the second pair of right turns and the next left pair',10.5,mid,false);
x=[.063 .230 .414 .559 .696 .835];
fields=["Run","Software #18 at","S18 request","Result","Temp. (°C)","RH (%)"];
for k=1:numel(x), label(bg,x(k),.321,fields(k),10,mid,true); end
for j=1:height(H)
    y=.277-(j-1)*.044;
    if mod(j,2)==1, rectangle(bg,'Position',[.055 y-.021 .90 .042],'EdgeColor','none','FaceColor',[.944 .964 .969]); end
    loc=H.software18_physical_station(j);
    if loc=="", loc="No #18"; end
    n=H.S18_ordinal(j);
    v="—"; rh="—"; col=mid;
    if H.S18_status(j)=="success"
        v=string(sprintf('%.1f',H.temperature_c(j))); rh=string(H.humidity_rh(j)); col=sea;
    elseif H.S18_status(j)=="timeout"
        col=red;
    else
        n="Pending";
    end
    row=[B.label(j) loc n H.S18_status(j) v rh];
    for k=1:numel(x)
        c=navy; if k>=4, c=col; end
        label(bg,x(k),y,row(k),11,c,k>=3);
    end
end
label(bg,.056,.038,'Area uses approximate trigger positions and a 1.80 m maximum triangle edge. Request yield does not measure autonomous route completion.',10.5,mid,false);
end

function style(ax,B,n)
set(ax,'YDir','reverse','YTick',1:height(B),'YTickLabel',B.label,'YLim',[.48 height(B)+.52], ...
    'XLim',[0 n],'Box','off','XGrid','on','GridAlpha',.12,'TickDir','out','FontSize',10, ...
    'XColor',[.16 .25 .32],'YColor',[.16 .25 .32]);
end

function label(ax,x,y,s,sz,col,bold)
w='normal'; if bold, w='bold'; end
text(ax,x,y,s,'Color',col,'FontSize',sz,'FontWeight',w,'VerticalAlignment','middle','Interpreter','none');
end
