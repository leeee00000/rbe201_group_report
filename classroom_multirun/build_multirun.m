function summary=build_multirun(plots)
if nargin==0, plots=true; end
% RBE201TC, Data and time are read from the archived event exports.
% Run this function in MATLAB R2026b. The extractor is optional when inputs exist.
base=fileparts(mfilename('fullpath'));
inp=fullfile(base,'inputs'); out=fullfile(base,'results'); cmp=fullfile(out,'comparison');
if ~isfolder(cmp), mkdir(cmp); end
[S,wall,path]=floorDrawing(cmp);
% A right-hand cell is about 1.38 by 1.20 m (diagonal 1.83 m).
% Use the first tested limit that admits such a cell for BOTH layouts.
% Keep the old 1.80 m reconstruction as a separate sensitivity check.
oldLimit=1.80; support=table();
G=struct('S',S,'T',path(2:end-1,:),'wall',wall,'path',path,'limit',1.85, ...
    'area',polyarea(wall(:,1),wall(:,2)));
I=readtable(fullfile(inp,'index.csv'),'TextType','string','VariableNamingRule','preserve');
N=height(I); runs=cell(N,1); summary=table(); audit18=table(); allData=table(); sensitivity=table();
for i=1:N
    key=I.key(i);
    src=fullfile(inp,key); dest=fullfile(out,key);
    if ~isfolder(dest), mkdir(dest); end
    A=readRequests(fullfile(src,'requests.csv'));
    R=readtable(fullfile(src,'turns.csv'),'TextType','string');
    J=jsondecode(fileread(fullfile(src,'index.json'),'Encoding','UTF-8'));
    assert(I.run_id(i)==string(J.run_id) && I.source_sha(i)==string(J.source_sha));
    assert(height(A)==I.requests(i) && nnz(isfinite(A.marker_event))==I.markers(i));
    A.run_id=repmat(I.run_id(i),height(A),1);
    A=locate(A,R,key,G);
    A=movevars(A,{'run_id','software_ordinal','physical_station','candidate','confidence','basis'},'Before',1);
    t=A.used_in_map; good=A.valid; tape=A.kind=="tape";
    [f,area]=triangles(A,t,G);
    [ft,tapeArea]=triangles(A,t & tape,G);
    prior=G; prior.limit=oldLimit;
    fOld=triangles(A,t,prior);
    support=[support;vertexAudit(A,key,t,fOld,f,oldLimit,G.limit)]; %#ok<AGROW>
    if any(t)
        for limit=[1.70 1.80 1.85 1.90]
            alt=G; alt.limit=limit;
            [~,v0]=triangles(A,t & tape,alt); [faces,v1]=triangles(A,t,alt);
            sensitivity=[sensitivity;table(key,limit,v0,v1,v1-v0,100*v1/G.area, ...
                size(faces,1),numel(unique(faces(:))),limit==G.limit, ...
                'VariableNames',{'key','limit_m','tape_m2','full_m2','gain_m2','drawing_pct','triangles','vertices','primary'})]; %#ok<AGROW>
        end
    end
    if ~isempty(f)
        F=table(f(:,1),f(:,2),f(:,3),'VariableNames',{'trigger_row_1','trigger_row_2','trigger_row_3'});
        writetable(F,fullfile(dest,'triangles.csv'));
    end
    if key=="D14_1453"
        assert(I.run_id(i)=="run_20261214_145319_591644_3d9ac395" && height(A)==34 && nnz(good)==33);
        assert(isequal(find(A.qc=="retry")',[1 14 16 19 28]) && all(A.humidity_rh(good)==54));
        assert(A.status(18)=="timeout" && A.result_event(18)==4507 && A.delay_s(18)==10.024);
        assert(A.result_event(18)>A.result_event(20) && abs(area-28.41755518)<1e-5);
        assert(A.marker_event(end)<J.recovery_after_last_marker && J.recovery_after_last_marker<J.stop(1));
        [~,af]=triangles(A,A.qc=="first",G); [~,ap]=triangles(A,true(height(A),1),G);
        writetable(table(["first_read";"all_valid";"hypothetical_all_planned"],[af;area;ap], ...
            'VariableNames',{'filter_same_run','area_m2'}),fullfile(dest,'baseline_replay.csv'));
    end
    first=nnz(A.qc=="first"); retry=nnz(A.qc=="retry"); tout=nnz(A.status=="timeout");
    other=height(A)-first-retry-tout;
    label=extractBetween(key,2,3)+" Dec  "+extractBetween(key,5,6)+":"+extractBetween(key,7,8);
    B=table(key,label,I.run_id(i),I.markers(i),nnz(tape),nnz(~tape),height(A),first,retry,tout,other, ...
        nnz(good),100*nnz(good)/height(A),median(A.delay_s(good)),max(A.delay_s(good)), ...
        min(A.temperature_c(good)),max(A.temperature_c(good)),min(A.humidity_rh(good)),max(A.humidity_rh(good)), ...
        nnz(t & tape),nnz(t & ~tape),nnz(t),tapeArea,area,100*area/G.area, ...
        'VariableNames',{'key','label','run_id','navigation_markers','numeric_requests','corner_requests', ...
        'requests','first','retry','timeout','other_failure','valid','valid_pct','median_valid_delay_s', ...
        'max_valid_delay_s','min_c','max_c','min_rh','max_rh','mapped_tape','mapped_turn','mapped_valid', ...
        'tape_area_m2','area_m2','area_pct'});
    summary=[summary;B]; %#ok<AGROW>
    audit18=[audit18;inspect18(A,key)]; %#ok<AGROW>
    A.key=repmat(key,height(A),1);
    runs{i}=A;
    allData=[allData;A]; %#ok<AGROW>
    writetable(A,fullfile(dest,'stations.csv'),'Encoding','UTF-8');
    writetable(A(~A.used_in_map,:),fullfile(dest,'excluded_from_map.csv'),'Encoding','UTF-8');
    fprintf('%s: %d/%d valid, %d mapped, %.3f m2\n',key,B.valid,B.requests,B.mapped_valid,area);
    if plots && key=="D15_1448"
        writePlot(edgeCheck(A,B,fOld,f,oldLimit,G.limit),dest,'right_edge_check');
    end
    if plots && B.mapped_turn>0
        writePlot(bendEffect(A,B,G,ft,f),dest,'bend_effect');
    end
    if plots
        writePlot(timePlot(A,B),dest,'time_qc');
        writePlot(roomPlot(A,B,f,G),dest,'map');
    end
end
writetable(support,fullfile(cmp,'interpolation_audit.csv'));
writetable(summary,fullfile(cmp,'summary.csv'));
writetable(sensitivity,fullfile(cmp,'edge_sensitivity.csv'));
writetable(audit18,fullfile(cmp,'S18_check.csv'),'Encoding','UTF-8');
writetable(allData,fullfile(cmp,'all_requests.csv'),'Encoding','UTF-8');
paired(runs,summary,cmp);
if plots
    writePlot(overview(summary,G.limit),cmp,'comparison');
    writePlot(frameProof(inp),cmp,'frame_evidence');
end
end

function A=readRequests(file)
opts=detectImportOptions(file,'TextType','string','Encoding','UTF-8');
opts=setvartype(opts,{'software_ordinal','kind','triggered_at','result_at','status','qc','all_events','message'},'string');
opts=setvartype(opts,{'delay_s','attempt','temperature_c','humidity_rh','marker_event','checkpoint_event', ...
    'pending_event','result_event','extra_pending','extra_terminal'},'double');
A=readtable(file,opts);
parse=@(s)datetime(s,'InputFormat',"yyyy-MM-dd'T'HH:mm:ss.SSSXXX",'TimeZone','Asia/Shanghai');
ts=parse(A.triggered_at); fin=~ismissing(A.result_at);
dt=round(seconds(parse(A.result_at(fin))-ts(fin)),3);
assert(all(abs(A.delay_s(fin)-dt)<1e-6) && all(diff(ts)>=seconds(0)));
A.elapsed_s=round(seconds(ts-ts(1)),3);
A.valid=ismember(A.qc,["first","retry"]) & A.status=="success" & ...
    isfinite(A.temperature_c) & isfinite(A.humidity_rh) & A.humidity_rh>=0 & A.humidity_rh<=100;
A.temperature_c(~A.valid)=NaN; A.humidity_rh(~A.valid)=NaN;
assert(all((A.attempt>1)==(A.qc=="retry")));
end

function A=locate(A,R,key,G)
% Evidence gates apply to these runs only. A new run requires an explicit review.
N=height(A); ord=A.software_ordinal; n=str2double(ord); tape=A.kind=="tape";
s=nan(N,1); t=s; candidate=strings(N,1); basis=repmat("unreviewed",N,1);
R=R(isfinite(R.recenter_event),:);
kind=["acute_left" repelem(["right","left","right","left","right","left","right"],2)]';
if key=="D14_1431"
    assert(isequal(R.kind,["left";"left";"right";"right";"left"]) && ...
        isequal(R.marker_count_so_far',[4 4 7 7 11]) && isequal(n',1:12));
    candidate(1:11)=compose("S%02d",[9:12 14:20]');
    basis(:)="partial LL RR L; candidate only, origin unconfirmed";
    basis(12)="one final left confirmed, no second turn anchor";
elseif ismember(key,["D14_1434","D14_1453","D15_1442","D15_1448"])
    assert(isequal(R.kind,kind) && all(R.entry_event<R.recenter_event));
    assert(all(R.recenter_event(1:end-1)<R.entry_event(2:end)));
    anchor=[4 repelem(8:4:32,2)]';
    if key=="D14_1434"
        assert(isequal(n',1:31));
        anchor=anchor-3;
        s(tape)=n(tape)+3;
        basis(:)="one cross before unique acute left; seven four-cross legs and final pair";
    elseif key=="D15_1442"
        assert(isequal(n(tape)',1:35) && isequal(ord(~tape),compose("U%02d",(1:15)')));
        anchor(1)=6; anchor(2:end)=anchor(2:end)+1;
        s(n<=4)=n(n<=4);
        s(n==7)=5; s(n==8)=6; s(n>=9)=n(n>=9)-1;
        t(~tape)=(2:16)';
        basis(:)="turn-bounded four-cross legs after first right pair";
        basis(n<=4)="four crosses before short spur and acute apex";
        basis(n==5)="spur near S04, frame 14899; outside station set";
        basis(n==6)="acute approach, frame 14965; separate U01 already present";
        basis(n>=7 & n<=9)="frames 15189,15274,15343,15410; third cross has no request";
        basis(n==35)="final second cross, checkpoint 7144 and frame 19361, no marker event";
        basis(~tape)="U01 at acute bend, U02-U15 within confirmed turn windows";
        assert(A.checkpoint_event(n==35)==7144 && isnan(A.marker_event(n==35)));
    else
        assert(isequal(n(tape)',1:34));
        s(tape)=n(tape);
        basis(:)="four crosses before acute left; seven four-cross legs and final pair";
        if key=="D15_1448"
            assert(isequal(ord(~tape),compose("T%02d",(1:16)')));
            t(~tape)=(1:16)';
            basis(~tape)="turn ID within its entry-to-recentre interval";
            basis(t==1)="shallow bend between 1 and 2; frame 21882";
            assert(A.pending_event(n==1)<A.pending_event(t==1) && A.pending_event(t==1)<A.pending_event(n==2));
        end
    end
    assert(isequal(R.marker_count_so_far,anchor));
    for i=1:height(R)
        if any(t==i+1)
            q=A.pending_event(t==i+1);
            assert(isscalar(q) && q>R.entry_event(i) && q<R.recenter_event(i));
        end
    end
end
A.physical_station=strings(N,1); A.confidence=repmat("unresolved",N,1);
A.candidate=candidate; A.basis=basis;
p=nan(N,2); a=isfinite(s); b=isfinite(t);
A.physical_station(a)=compose("S%02d",s(a)); A.physical_station(b)=compose("T%02d",t(b));
p(a,:)=G.S(s(a),:); p(b,:)=G.T(t(b),:);
A.confidence(a)="route_supported"; A.confidence(b)="turn_proxy";
A.x_m_approx=p(:,1); A.y_m_approx=p(:,2);
A.used_in_map=A.valid & (a|b);
assert(numel(unique(A.physical_station(a|b)))==nnz(a|b));
assert(all(inpolygon(p(a|b,1),p(a|b,2),G.wall(:,1),G.wall(:,2))));
end

function [f,area]=triangles(A,mask,G)
p=[A.x_m_approx A.y_m_approx]; ids=find(mask); f=zeros(0,3); area=0;
if numel(ids)<3 || rank(p(ids,:)-p(ids(1),:))<2, return; end
dt=delaunayTriangulation(p(ids,:)); f=ids(dt.ConnectivityList);
for k=1:3
    v=p(f(:,k),:)-p(f(:,mod(k,3)+1),:);
    f=f(vecnorm(v,2,2)<=G.limit,:);
end
u=p(f(:,2),:)-p(f(:,1),:); v=p(f(:,3),:)-p(f(:,1),:);
area=sum(abs(u(:,1).*v(:,2)-u(:,2).*v(:,1)))/2;
end

function C=vertexAudit(A,key,eligible,oldFaces,faces,oldLimit,limit)
% A marker alone does not show that its values contributed to either map.
% Count occurrences in the exact triangles passed to both plotting panels.
n=height(A);
C=table(repmat(key,n,1),(1:n)',A.run_id,A.software_ordinal,A.physical_station, ...
    A.triggered_at,A.temperature_c,A.humidity_rh,A.qc,eligible, ...
    repmat(oldLimit,n,1),accumarray(oldFaces(:),ones(numel(oldFaces),1),[n 1]), ...
    repmat(limit,n,1),accumarray(faces(:),ones(numel(faces),1),[n 1]), ...
    'VariableNames',{'key','trigger_row','run_id','software_ordinal','physical_station', ...
    'triggered_at','temperature_c','humidity_rh','qc','eligible','previous_limit_m', ...
    'previous_triangles','limit_m','triangles'});
C.used_in_interpolation=C.triangles>0;
% A regression guard for these five archived runs only. Review a new
% geometry or station gap explicitly instead of growing the limit to fit.
lost=eligible & ~C.used_in_interpolation;
assert(~any(lost),'%s: isolated stations: %s',char(key),char(strjoin(A.physical_station(lost),', ')));
assert(~any(C.used_in_interpolation & ~eligible));
end

function B=inspect18(A,key)
o=find(A.software_ordinal=="18"); s=find(A.physical_station=="S18");
soft="absent"; at=""; softSeq=NaN; softTemp=NaN; softRh=NaN; softLag=NaN;
if ~isempty(o)
    soft=A.status(o); at=A.physical_station(o); softSeq=A.result_event(o);
    softTemp=A.temperature_c(o); softRh=A.humidity_rh(o); softLag=A.delay_s(o);
end
passed="yes"; id=""; status="unresolved"; tr=""; fin=""; temp=NaN; rh=NaN; lag=NaN;
mark=NaN; wait=NaN; last=NaN;
if isempty(s)
    passed="uncertain"; note="LL RR L; proposed S09 start makes #9 a candidate only";
else
    id=A.software_ordinal(s); status=A.status(s); tr=A.triggered_at(s); fin=A.result_at(s);
    temp=A.temperature_c(s); rh=A.humidity_rh(s); lag=A.delay_s(s);
    mark=A.marker_event(s); wait=A.pending_event(s); last=A.result_event(s);
    note="Second cross after the second right pair and before the second left pair. "+A.basis(s);
end
B=table(key,A.run_id(1),soft,at,softSeq,softTemp,softRh,softLag,passed,id,status,tr,fin,temp,rh,lag,mark,wait,last,note, ...
    'VariableNames',{'key','run_id','software18_status','software18_physical_station','software18_result_event', ...
    'software18_temp_c','software18_rh','software18_delay_s','passed_S18','S18_ordinal','S18_status','triggered_at', ...
    'result_at','temperature_c','humidity_rh','delay_s','marker_event','pending_event','result_event','evidence'});
B.candidate_only=""; B.candidate_event=NaN; B.candidate_temp_c=NaN; B.candidate_rh=NaN;
j=find(A.candidate=="S18");
if isscalar(j)
    B.candidate_only=A.software_ordinal(j); B.candidate_event=A.result_event(j);
    B.candidate_temp_c=A.temperature_c(j); B.candidate_rh=A.humidity_rh(j);
end
end

function paired(runs,H,folder)
pairs=table(); detail=table();
for i=1:numel(runs)
    a=runs{i}; a=a(a.used_in_map,:);
    for j=i+1:numel(runs)
        b=runs{j}; b=b(b.used_in_map,:);
        [id,ia,ib]=intersect(a.physical_station,b.physical_station);
        if isempty(id), continue; end
        dt=b.temperature_c(ib)-a.temperature_c(ia);
        dh=b.humidity_rh(ib)-a.humidity_rh(ia);
        for type=["tape","turn"]
            z=a.kind(ia)==type;
            if any(z)
                pairs=[pairs;table(H.key(i),H.key(j),type,nnz(z),mean(dt(z)),mean(dh(z)), ...
                    'VariableNames',{'earlier','later','type','n','mean_delta_c','mean_delta_rh_pp'})]; %#ok<AGROW>
            end
        end
        detail=[detail;table(a.key(ia),b.key(ib),id,a.triggered_at(ia),b.triggered_at(ib),dt,dh, ...
            'VariableNames',{'earlier','later','physical_station','trigger1','trigger2','delta_c','delta_rh_pp'})]; %#ok<AGROW>
    end
end
writetable(pairs,fullfile(folder,'paired_summary.csv'));
writetable(detail,fullfile(folder,'paired_points.csv'));
end
