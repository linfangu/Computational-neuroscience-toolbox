function tar30 = time_mat(tar,nsec,nsession,samp_rate,options)
% prepare time matrix that contain the first (nsec) seconds of the first
% (nsession) sessions for each row of stimulus 
% note: any session with total length < nsec+1 will not be included 
arguments
    tar
    nsec
    nsession
    samp_rate
    options.aftersocial logical = 0 
    options.bv 
    options.skip = []
end
tar30=false(size(tar));
for t=1:size(tar,1)
    onsets=find(tar(t,2:end)-tar(t,1:end-1)==1)+1; % onset of social presentation
    if ~isempty(options.skip)
        onsets = onsets + options.skip*samp_rate;
    end
    offsets = find(tar(t,2:end)-tar(t,1:end-1)==-1);
    c=0;
    for o=1:length(offsets)
        if options.aftersocial
            bv_t=options.bv(:,onsets(o):offsets(o));
            if isempty(find(any(bv_t,1), 1))
                continue
            end
            onsets(o)=onsets(o)+find(any(bv_t,1),1)-1; % onset of social behavior
        end
        if offsets(o)-onsets(o)>(nsec+1)*samp_rate
            c=c+1;
            tar30(t,onsets(o):(onsets(o)+nsec*samp_rate-1))=1;
        end
        if c>=nsession
            break
        end
    end
end
tar30=logical(tar30);
if c<nsession
    error('not enough sessions, maximum %d',c)
end
