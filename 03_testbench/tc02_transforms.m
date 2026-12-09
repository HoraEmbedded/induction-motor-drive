function report = tc02_transforms
%TC02_TRANSFORMS Verify amplitude-invariant Clarke and Park transforms.
% Run startup_project first. Requires transforms.slx and Motor Control Blockset.
% The nominal model is never saved or edited by this test.
mdl = 'transforms';
load_system(mdl);
assert(strcmp(get_param(mdl,'Dirty'),'off'),'Save the nominal model first.');
gainPath = [mdl '/Power_scale'];
assert(str2double(get_param(gainPath,'Gain')) == 1.5,'Unexpected nominal power gain.');
tol = 1e-9;
tolRot = 1e-6;
Ts = 1e-5;

% Independent matrix reference.
[E,labels] = matrix_checks();
fprintf('\n===== TC-02: MATRIX VERIFICATION =====\n');
for j = 1:numel(E)
    fprintf('%-28s : %.3e\n',labels(j),E(j));
end
matrixOK = all(isfinite(E)) && all(E(1:end-1)<=tol) && E(end)<=tolRot;
fprintf('Random tests: 2000 | %s\n',verdict(matrixOK));

% Columns: Xv, Xi, frequency, voltage phase, current phase, theta0, sequence.
cases = [
    10       5       50   0    -0.5  0    1
    326.599  14.142  37   0.7   0.2  0.3  1
    10       5       50   0.4  -0.3  0.2 -1
    10       5        5   0    -0.5  0    1
];
names = ["Nominal","Offset","Reverse sequence","Low frequency"];
checkNames = ["Voltage dq","Current dq","Reconstruction","Power balance", ...
    "Power reference","Voltage zero","Current zero","Voltage alpha-beta", ...
    "Current alpha-beta","Voltage norm","Current norm","Signed alpha-beta rotation", ...
    "Signed dq rotation"];
limits = [repmat(tol,1,11),tolRot,tolRot];
errors = zeros(4,numel(limits));
samples = zeros(4,1);
for k = 1:4
    out = sim(scenario_input(mdl,cases(k,:),Ts));
    [errors(k,:),samples(k)] = scenario_checks(out,cases(k,:),Ts);
    fprintf('\n===== S%d: %s =====\n',k,names(k));
    for j = 1:numel(limits)
        fprintf('%-28s : %.3e\n',checkNames(j),errors(k,j));
    end
    fprintf('Samples: %d | %s\n',samples(k), ...
        verdict(all(isfinite(errors(k,:))) && all(errors(k,:)<=limits)));
end
scenarioOK = all(isfinite(errors),2) & all(errors<=limits,2);

% Fault 1: remove the amplitude-invariant power correction.
in = scenario_input(mdl,cases(1,:),Ts);
in = in.setBlockParameter(gainPath,'Gain','1');
out = sim(in);
[eGainRec,eGainPow] = fault_errors(out);
gainOK = isfinite(eGainPow) && eGainPow>tol && ...
    isfinite(eGainRec) && eGainRec<=tol && ...
    str2double(get_param(gainPath,'Gain'))==1.5;
fprintf('\n===== FAULT 1: POWER GAIN =====\n');
fprintf('Normalized reconstruction error: %.3e\n',eGainRec);
fprintf('Normalized power error         : %.3e\n',eGainPow);
fprintf('Fault detection: %s\n',verdict(gainOK));

% Fault 2: invert the sine on the inverse Park branch only.
[eInvRec,eInvPow] = inverse_fault(mdl,cases(1,:),Ts);
inverseOK = isfinite(eInvRec) && eInvRec>tol && ...
    isfinite(eInvPow) && eInvPow<=tol;
fprintf('\n===== FAULT 2: INVERSE PARK =====\n');
fprintf('Normalized reconstruction error: %.3e\n',eInvRec);
fprintf('Normalized power error         : %.3e\n',eInvPow);
fprintf('Fault detection: %s\n',verdict(inverseOK));

% Check nominal operation again after both fault tests.
out = sim(scenario_input(mdl,cases(1,:),Ts));
[restored,~] = scenario_checks(out,cases(1,:),Ts);
restoredOK = all(isfinite(restored)) && all(restored<=limits) && ...
    strcmp(get_param(mdl,'Dirty'),'off') && ...
    str2double(get_param(gainPath,'Gain'))==1.5;
report = struct('matrixErrors',E,'matrixLabels',labels, ...
    'scenarioErrors',errors,'scenarioNames',names,'checkNames',checkNames, ...
    'samples',samples,'limits',limits,'scenarioPass',scenarioOK, ...
    'gainFaultErrors',[eGainRec,eGainPow],'inverseFaultErrors',[eInvRec,eInvPow], ...
    'restoredErrors',restored,'pass',matrixOK && all(scenarioOK) && ...
    gainOK && inverseOK && restoredOK);
fprintf('\n===== TC-02 SUMMARY =====\n');
fprintf('Matrix checks     : %s\n',verdict(matrixOK));
fprintf('Scenarios passed  : %d/4\n',sum(scenarioOK));
fprintf('Max scenario error (non-rotation): %.3e\n',max(errors(:,1:11),[],'all'));
fprintf('Max signed rotation error        : %.3e\n',max(errors(:,12:13),[],'all'));
fprintf('Fault tests passed: %d/2\n',double(gainOK)+double(inverseOK));
fprintf('Nominal restored  : %s\n',verdict(restoredOK));
fprintf('TC-02 %s\n',verdict(report.pass));
assert(report.pass,'TC-02 validation failed.');
end

function in = scenario_input(mdl,c,Ts)
vars = {'X_v','X_i','f_test','phi_v','phi_i','th0','phSeq','Ts'};
values = [c,Ts];
in = Simulink.SimulationInput(mdl);
for j = 1:numel(vars)
    in = in.setVariable(vars{j},values(j),'Workspace',mdl);
end
end

function [E,N] = scenario_checks(out,c,Ts)
L = out.logsout;
t = L.getElement('v_dq').Values.Time(:);
N = numel(t);
assert(N>=1000 && all(abs(diff(t)-Ts)<1e-10),'Unexpected sample grid.');
Xv=c(1); Xi=c(2); f=c(3); pv=c(4); pi_i=c(5); th0=c(6); s=c(7);
Vdq = read_signal(L,'v_dq',t,2);
Idq = read_signal(L,'i_dq',t,2);
Vabc = read_signal(L,'v_abc',t,3);
Vback = read_signal(L,'v_abc_back',t,3);
Vab = read_signal(L,'v_ab',t,2);
Iab = read_signal(L,'i_ab',t,2);
Pabc = read_signal(L,'p_abc',t,1);
Pdq = read_signal(L,'p_dq',t,1);
Vzero = read_signal(L,'v_zero',t,1);
Izero = read_signal(L,'i_zero',t,1);
omega = 2*pi*f;
theta = omega*t+th0;
av = s*(omega*t+pv);
ai = s*(omega*t+pi_i);
Vref = Xv*[cos(av-theta),sin(av-theta)];
Iref = Xi*[cos(ai-theta),sin(ai-theta)];
VabRef = Xv*[cos(av),sin(av)];
IabRef = Xi*[cos(ai),sin(ai)];
Pbase = 1.5*Xv*Xi;
Pref = Pbase*cos(pv-pi_i);
E = [
    max(abs(Vdq-Vref),[],'all')/Xv
    max(abs(Idq-Iref),[],'all')/Xi
    max(abs(Vabc-Vback),[],'all')/Xv
    max(abs(Pabc-Pdq),[],'all')/Pbase
    max(abs(Pabc-Pref),[],'all')/Pbase
    max(abs(Vzero),[],'all')/Xv
    max(abs(Izero),[],'all')/Xi
    max(abs(Vab-VabRef),[],'all')/Xv
    max(abs(Iab-IabRef),[],'all')/Xi
    max(abs(vecnorm(Vdq,2,2)-Xv))/Xv
    max(abs(vecnorm(Idq,2,2)-Xi))/Xi
    rotation_error(Vab,t,s*omega,omega)
    rotation_error(Vdq,t,(s-1)*omega,omega)
    ]';
end

function e = rotation_error(x,t,expected,base)
phase = unwrap(angle(complex(x(:,1),x(:,2))));
e = max(abs(diff(phase)./diff(t)-expected))/base;
end

function x = read_signal(L,name,t,width)
sig = L.getElement(name).Values;
assert(isequal(sig.Time(:),t),'Time grid mismatch: %s',name);
x = squeeze(sig.Data);
assert(isequal(size(x),[numel(t),width]),'Signal size mismatch: %s',name);
assert(all(isfinite(x),'all'),'Nonfinite signal: %s',name);
end

function [eRec,ePow] = fault_errors(out)
L = out.logsout;
t = L.getElement('v_abc').Values.Time(:);
v = read_signal(L,'v_abc',t,3);
vb = read_signal(L,'v_abc_back',t,3);
pa = read_signal(L,'p_abc',t,1);
pd = read_signal(L,'p_dq',t,1);
eRec = max(abs(v-vb),[],'all')/10;
ePow = max(abs(pa-pd),[],'all')/75;
end

function [eRec,ePow] = inverse_fault(mdl,c,Ts)
mf = 'transforms_fault_test';
assert(~bdIsLoaded(mf),'Close the previous temporary fault model.');
folder = tempname;
mkdir(folder);
cleanup = onCleanup(@()remove_copy(mf,folder)); %#ok<NASGU>
file = fullfile(folder,[mf '.slx']);
copyfile(get_param(mdl,'FileName'),file);
load_system(file);
add_block('simulink/Math Operations/Gain',[mf '/Fault_gain'], ...
    'Gain','-1','Position',[710 240 770 280]);
delete_line(mf,'sin_theta/1','Inverse_Park/3');
add_line(mf,'sin_theta/1','Fault_gain/1','autorouting','on');
add_line(mf,'Fault_gain/1','Inverse_Park/3','autorouting','on');
out = sim(scenario_input(mf,c,Ts));
[eRec,ePow] = fault_errors(out);
end

function remove_copy(mf,folder)
if bdIsLoaded(mf)
    close_system(mf,0);
end
if isfolder(folder)
    rmdir(folder,'s');
end
end

function [E,labels] = matrix_checks()
state = rng;
cleanup = onCleanup(@()rng(state)); %#ok<NASGU>
rng(1);
C = (2/3)*[1 -1/2 -1/2;0 sqrt(3)/2 -sqrt(3)/2];
Ci = [1 0;-1/2 sqrt(3)/2;-1/2 -sqrt(3)/2];
errors = zeros(2000,6);
for k = 1:2000
    theta = 2*pi*rand;
    P = [cos(theta) sin(theta);-sin(theta) cos(theta)];
    v = randn(3,1); i = randn(3,1);
    v = v-mean(v); i = i-mean(i);
    vab = C*v; iab = C*i;
    vdq = P*vab; idq = P*iab;
    vback = Ci*P'*vdq;
    errors(k,:) = [
        norm(P*P'-eye(2),'fro')
        norm(v-vback)/norm(v)
        abs(norm(vab)-norm(vdq))/norm(vab)
        abs(v'*i-1.5*(vdq'*idq))/(norm(v)*norm(i))
        norm(C*(v+2*ones(3,1))-C*v)/norm(vab)
        abs(sum(vback))/norm(v)
        ]';
end
theta = pi/2;
P = [cos(theta) sin(theta);-sin(theta) cos(theta)];
E = [norm(C*Ci-eye(2),'fro'); ...
    norm(Ci*C-(eye(3)-ones(3)/3),'fro'); ...
    max(errors,[],1)';norm(P*[1;0]-[0;-1])];
labels = ["Clarke identity","Clarke projection","Park orthogonality", ...
    "Round-trip reconstruction","Norm conservation","Power conservation", ...
    "Zero-sequence rejection","Reconstructed phase sum","Rotation direction"];
end

function text = verdict(ok)
if ok
    text = 'PASS';
else
    text = 'FAIL';
end
end
