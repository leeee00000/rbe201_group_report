function writePlot(fig,dest,name)
% Only close the figure made by this call. Never touch unrelated windows.
prefix=fullfile(dest,name);
drawnow;
exportgraphics(fig,prefix+".png",'Resolution',180,'BackgroundColor','white','Padding',14);
exportgraphics(fig,prefix+".pdf",'ContentType','vector','BackgroundColor','white','Padding',14);
savefig(fig,prefix+".fig");
close(fig)
end
