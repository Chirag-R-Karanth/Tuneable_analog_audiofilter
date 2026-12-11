function [modelFile, result, sampleRate] = build_filter_model(settingHz, audioFile)
%BUILD_FILTER_MODEL Create and optionally simulate a Simulink audio filter.
%   modelFile = build_filter_model(1000) saves an .slx beside this file.
%   Open the model and click Run to view the input/output chirp on the Scope.
%   [~, run] = build_filter_model(350) also runs the chirp in MATLAB.
%   [~, run, sampleRate] = build_filter_model(3000, "clip.wav") uses the audio file
%   for that run and stores the filtered waveform in run.filtered_audio.
%   Use sound(run.filtered_audio.Data, sampleRate) to listen. The stereo
%   channels of a source clip are averaged for this mono filter.
%   Requires MATLAB and Simulink. No DSP or Control System Toolbox is used.

    arguments
        settingHz (1,1) double = 1000
        audioFile (1,1) string = ""
    end

    settings = filter_settings();
    index = find(settings.labelsHz == settingHz, 1);
    if isempty(index)
        error('AudioFilter:Setting', 'Choose 350, 1000, or 3000 Hz.');
    end
    if audioFile ~= "" && nargout < 2
        error('AudioFilter:CaptureAudio', ...
            'Request the second output to retrieve the filtered audio.');
    end

    model = sprintf('audio_filter_%gHz', settingHz);
    if bdIsLoaded(model)
        error('AudioFilter:ModelOpen', 'Close %s before rebuilding it.', model);
    end
    modelFile = fullfile(fileparts(mfilename('fullpath')), [model '.slx']);

    % 20 Hz to 15 kHz logarithmic sweep over two seconds.
    sampleRate = 48000;
    duration = 2;
    time = (0:sampleRate*duration)'/sampleRate;
    sweepRate = log(15000/20)/duration;
    phase = 2*pi*20*expm1(sweepRate*time)/sweepRate;
    source = timeseries(0.5*sin(phase), time);

    resistance = settings.resistanceOhm(index);
    denominator = [resistance^2*settings.c1Farad*settings.c2Farad, ...
        2*resistance*settings.c2Farad, 1];

    new_system(model);
    closeOnExit = onCleanup(@() close_system(model, 0));
    workspace = get_param(model, 'ModelWorkspace');
    assignin(workspace, 'input_audio', source);
    set_param(model, 'Solver', 'ode4', 'FixedStep', '1/48000', ...
        'StopTime', '2', 'ReturnWorkspaceOutputs', 'on');

    add_block('simulink/Sources/From Workspace', [model '/Input'], ...
        'VariableName', 'input_audio', 'Position', [40 60 145 90]);
    add_block('simulink/Continuous/Transfer Fcn', [model '/Sallen-Key'], ...
        'Numerator', '1', 'Denominator', mat2str(denominator, 16), ...
        'Position', [225 115 365 155]);
    add_block('simulink/Sinks/Scope', [model '/Scope'], ...
        'NumInputPorts', '2', 'Position', [475 47 520 103]);
    add_block('simulink/Sinks/To Workspace', [model '/Filtered waveform'], ...
        'VariableName', 'filtered_audio', 'SaveFormat', 'Timeseries', ...
        'Position', [475 135 595 165]);
    add_line(model, 'Input/1', 'Scope/1', 'autorouting', 'on');
    add_line(model, 'Input/1', 'Sallen-Key/1', 'autorouting', 'on');
    add_line(model, 'Sallen-Key/1', 'Scope/2', 'autorouting', 'on');
    add_line(model, 'Sallen-Key/1', 'Filtered waveform/1', 'autorouting', 'on');
    save_system(model, modelFile);

    if nargout > 1
        simInput = Simulink.SimulationInput(model);
        if audioFile ~= ""
            [samples, sampleRate] = audioread(audioFile);
            if size(samples, 1) < 2
                error('AudioFilter:AudioLength', 'Provide at least two audio samples.');
            end
            time = (0:size(samples, 1)-1)'/sampleRate;
            source = timeseries(mean(samples, 2), time);
            simInput = setVariable(simInput, 'input_audio', source, ...
                'Workspace', model);
            simInput = setModelParameter(simInput, ...
                'FixedStep', sprintf('1/%d', sampleRate), ...
                'StopTime', num2str(time(end), 16));
        end
        result = sim(simInput);
    end
end
