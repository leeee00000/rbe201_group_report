function fig=overview(B,limit)
% Separate request outcomes from locations and interpolated area.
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
style(ax,B,62); xlabel(ax,'Area inside accepted triangles (m²)');
leg=legend(ax,h,{'Tape only','Added by bends'},'Orientation','horizontal','Box','off','FontSize',10);
leg.Units='normalized'; leg.Position=[.61 .443 .332 .039];
plot(bg,[.055 .954],[.415 .415],'Color',[.75 .81 .84]);
label(bg,.056,.374,'C    Observation coverage',14,navy,true);
label(bg,.416,.373,'Each supported position belongs to at least one retained triangle.',10.5,mid,false);
x=[.063 .248 .384 .547 .69 .828];
fields=["Run","Valid pairs","Unlocated","Crossings","Bends","Supported"];
for k=1:numel(x), label(bg,x(k),.321,fields(k),10,mid,true); end
for j=1:height(B)
    y=.277-(j-1)*.044;
    if mod(j,2)==1, rectangle(bg,'Position',[.055 y-.021 .90 .042],'EdgeColor','none','FaceColor',[.944 .964 .969]); end
    row=[B.label(j) string([B.valid(j) B.valid(j)-B.mapped_valid(j) B.mapped_tape(j) B.mapped_turn(j) B.mapped_valid(j)])];
    for k=1:numel(x)
        c=navy; if k==6, c=sea; end
        label(bg,x(k),y,row(k),11,c,k==6);
    end
end
label(bg,.056,.038,sprintf('Approximate trigger positions, maximum triangle edge %.2f m. Each run is mapped separately.',limit),10.5,mid,false);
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
