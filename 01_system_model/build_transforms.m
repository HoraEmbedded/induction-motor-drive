function build_transforms
%BUILD_TRANSFORMS Generate the M2 transform verification model.
% R2024b / Motor Control Blockset. Run from the project MATLAB path.
here = fileparts(mfilename('fullpath'));
mdl = 'transforms';
target = fullfile(here,[mdl '.slx']);
assert(~isfile(target),'Model already exists; back it up before rebuilding.');
assert(~bdIsLoaded(mdl),'Close the existing transforms model first.');
load_system('simulink');
load_system('mcblib');
lib = 'mcblib/Controls/Math Transforms/';
new_system(mdl);
set_param(mdl,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep','Ts','StopTime','floor(1/(f_test*Ts))*Ts', ...
    'SignalLogging','on','SignalLoggingName','logsout', ...
    'ReturnWorkspaceOutputs','on');
ws = get_param(mdl,'ModelWorkspace');
params = struct('X_v',10,'X_i',5,'f_test',50,'phi_v',0, ...
    'phi_i',-0.5,'th0',0,'phSeq',1,'Ts',1e-5);
fn = fieldnames(params);
for k = 1:numel(fn)
    assignin(ws,fn{k},params.(fn{k}));
end

% Two identical forward paths. The third Clarke component is logged.
for k = 1:2
    if k == 1
        prefix = 'v'; y = 80;
    else
        prefix = 'i'; y = 420;
    end
    phases = {'a','b','c'};
    offsets = {'0','-phSeq*2*pi/3','phSeq*2*pi/3'};
    for j = 1:3
        n = [prefix phases{j}];
        yy = y+65*(j-1);
        block('simulink/Sources/Sine Wave',n,[30 yy 105 yy+35], ...
            'Amplitude',['X_' prefix],'Frequency','2*pi*f_test', ...
            'Phase',['pi/2+phi_' prefix '+(' offsets{j} ')'], ...
            'SampleTime','Ts');
    end
    mux = [prefix '_abc_mux'];
    cl = [prefix '_Clarke'];
    dm = [prefix '_ab0_split'];
    ab = [prefix '_ab_mux'];
    pk = [prefix '_Park'];
    dq = [prefix '_dq_mux'];
    block('simulink/Signal Routing/Mux',mux,[155 y 160 y+165],'Inputs','3');
    for j = 1:3
        wire([prefix phases{j} '/1'],[mux '/' num2str(j)]);
    end
    block([lib 'Clarke Transform'],cl,[230 y+45 340 y+115], ...
        'PhaseInput','Three inputs','EnPowerInv','off');
    logwire([mux '/1'],[cl '/1'],[prefix '_abc']);
    block('simulink/Signal Routing/Demux',dm,[390 y+15 395 y+150],'Outputs','3');
    wire([cl '/1'],[dm '/1']);
    block('simulink/Signal Routing/Mux',ab,[455 y+10 460 y+75],'Inputs','2');
    wire([dm '/1'],[ab '/1']);
    wire([dm '/2'],[ab '/2']);
    block('simulink/Sinks/Terminator',[prefix '_ab_sink'],[510 y-30 530 y-10]);
    logwire([ab '/1'],[prefix '_ab_sink/1'],[prefix '_ab']);
    block('simulink/Sinks/Terminator',[prefix '_zero_sink'],[460 y+145 480 y+165]);
    logwire([dm '/3'],[prefix '_zero_sink/1'],[prefix '_zero']);
    block([lib 'Park Transform'],pk,[570 y+20 680 y+130], ...
        'PhaseInput','Two inputs','AxisAlignment','D-axis', ...
        'ThetaInput','Sine and Cosine electrical position');
    wire([dm '/1'],[pk '/1']);
    wire([dm '/2'],[pk '/2']);
    block('simulink/Signal Routing/Mux',dq,[730 y+25 735 y+105],'Inputs','2');
    wire([pk '/1'],[dq '/1']);
    wire([pk '/2'],[dq '/2']);
end

% Shared angle reference, evaluated in radians using double precision.
block('simulink/Sources/Digital Clock','time',[30 770 100 805],'SampleTime','Ts');
block('simulink/Math Operations/Gain','omega_e',[145 770 225 805],'Gain','2*pi*f_test');
block('simulink/Math Operations/Bias','theta',[275 770 350 805],'Bias','th0');
block('simulink/Math Operations/Trigonometric Function','sin_theta',[400 735 480 770],'Operator','sin');
block('simulink/Math Operations/Trigonometric Function','cos_theta',[400 820 480 855],'Operator','cos');
wire('time/1','omega_e/1');
wire('omega_e/1','theta/1');
logwire('theta/1','sin_theta/1','theta_e');
wire('theta/1','cos_theta/1');
for prefix = {'v','i'}
    wire('sin_theta/1',[prefix{1} '_Park/3']);
    wire('cos_theta/1',[prefix{1} '_Park/4']);
end

% Voltage reconstruction.
block([lib 'Inverse Park Transform'],'Inverse_Park',[830 75 945 185], ...
    'PhaseInput','Two inputs','AxisAlignment','D-axis', ...
    'ThetaInput','Sine and Cosine electrical position');
wire('v_Park/1','Inverse_Park/1');
wire('v_Park/2','Inverse_Park/2');
wire('sin_theta/1','Inverse_Park/3');
wire('cos_theta/1','Inverse_Park/4');
block([lib 'Inverse Clarke Transform'],'Inverse_Clarke',[1005 75 1125 185], ...
    'PhaseInput','Two inputs','EnPowerInv','off');
wire('Inverse_Park/1','Inverse_Clarke/1');
wire('Inverse_Park/2','Inverse_Clarke/2');
block('simulink/Signal Routing/Mux','v_back_mux',[1180 75 1185 185],'Inputs','3');
for j=1:3
    wire(['Inverse_Clarke/' num2str(j)],['v_back_mux/' num2str(j)]);
end
block('simulink/Sinks/Terminator','v_back_sink',[1240 120 1260 140]);
logwire('v_back_mux/1','v_back_sink/1','v_abc_back');

% Independent power calculation in both coordinate systems.
block('simulink/Math Operations/Dot Product','Power_abc',[850 320 940 380]);
wire('v_abc_mux/1','Power_abc/1');
wire('i_abc_mux/1','Power_abc/2');
block('simulink/Math Operations/Dot Product','Power_dq_raw',[850 480 940 540]);
logwire('v_dq_mux/1','Power_dq_raw/1','v_dq');
logwire('i_dq_mux/1','Power_dq_raw/2','i_dq');
block('simulink/Math Operations/Gain','Power_scale',[1005 480 1090 540],'Gain','1.5');
wire('Power_dq_raw/1','Power_scale/1');
block('simulink/Sinks/Terminator','p_abc_sink',[1160 345 1180 365]);
block('simulink/Sinks/Terminator','p_dq_sink',[1160 500 1180 520]);
logwire('Power_abc/1','p_abc_sink/1','p_abc');
logwire('Power_scale/1','p_dq_sink/1','p_dq');

set_param(mdl,'SimulationCommand','update');
save_system(mdl,target);
open_system(mdl);
fprintf('Model saved: %s\n',target);

    function block(src,name,pos,varargin)
        add_block(src,[mdl '/' name],'Position',pos,varargin{:});
    end
    function h = wire(src,dst)
        h = add_line(mdl,src,dst,'autorouting','on');
    end
    function logwire(src,dst,name)
        h = wire(src,dst);
        set_param(h,'Name',name);
        parts = split(string(src),'/');
        ph = get_param([mdl '/' char(parts(1))],'PortHandles');
        set_param(ph.Outport(str2double(parts(2))),'DataLogging','on');
    end
end
