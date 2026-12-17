function fig=frameProof(inp)
% Raw JPEG bytes, preserved camera orientation. Times are approximate.
fig=figure('Visible','off','Color','w','Position',[50 50 1270 855],'Name','RBE201 | Camera evidence');
tl=tiledlayout(fig,3,4,'Padding','compact','TileSpacing','compact');
title(tl,'Checking the station sequence against recorded frames','FontSize',17,'Color',[.05 .17 .24]);
subtitle(tl,{'14 December: similar tape edges support a candidate alignment, but no unique room landmark confirms the start.', ...
    '15 December: the spur and apex precede the first turn. A cross is visible between requests 8 and 9.'},'FontSize',11);
keys=[repmat("D14_1431",1,2) repmat("D14_1453",1,2) repmat("D15_1442",1,8)];
ids=[6032 6750 3837 4518 14879 14899 14965 15189 15274 15343 15410 16993];
names=["14:31   #1","14:31   #6","14:53   S09","14:53   S15", ...
    "#4   S04","#5   Side spur","#6   Acute approach","#7   S05","#8   S06","S07   No request","#9   S08","#19   S18"];
for j=1:numel(ids)
    ax=nexttile(tl);
    image(ax,imread(fullfile(inp,keys(j),string(ids(j))+".jpg"))); axis(ax,'image'); axis(ax,'off');
    title(ax,names(j)+"   /   "+ids(j),'Color',[.08 .25 .32],'FontSize',10.5,'Interpreter','none');
end
end
