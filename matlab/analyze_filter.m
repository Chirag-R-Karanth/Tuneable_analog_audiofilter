function summary = analyze_filter(spiceCsv, measuredCsv)
%ANALYZE_FILTER Plot nominal gain/phase and estimate component sensitivity.
%   From this directory, run analyze_filter in base MATLAB.
%   Optional calls: analyze_filter("spice.csv", "bench.csv") or
%   analyze_filter("", "bench.csv"). Each CSV must have numeric columns
%   frequency_hz, gain_db, setting_hz. setting_hz is 350, 1000, or 3000.
%   Gain is 20*log10(abs(Vout/Vin)). Blank CSV paths omit that series.

    arguments
        spiceCsv (1,1) string = ""
        measuredCsv (1,1) string = ""
    end

    settings = filter_settings();
    labels = settings.labelsHz(:);
    frequency = logspace(1, 5, 801);
    s = 2i*pi*frequency;
    c1 = settings.c1Farad;
    c2 = settings.c2Farad;
    colors = lines(numel(labels));
    nominalCutoff = zeros(size(labels));
    nominalQ = zeros(size(labels));
    cutoffPercentiles = zeros(numel(labels), 3);

    % A local random stream keeps the analysis repeatable.
    stream = RandStream('mt19937ar', 'Seed', 42);
    sampleCount = 10000;
    componentTolerance = [settings.resistorTolerance, ...
        settings.resistorTolerance, repmat(settings.capacitorTolerance, 1, 4)];
    multipliers = 1 + (2*rand(stream, sampleCount, 6) - 1).*componentTolerance;

    figure('Name', 'Sallen-Key filter response');
    layout = tiledlayout(2, 1);
    gainAxes = nexttile(layout);
    hold(gainAxes, 'on');
    phaseAxes = nexttile(layout);
    hold(phaseAxes, 'on');

    for index = 1:numel(labels)
        resistance = settings.resistanceOhm(index);
        d2 = resistance^2*c1*c2;
        d1 = 2*resistance*c2;
        response = 1./(1 + d1*s + d2*s.^2);

        curveName = sprintf('MATLAB %g Hz', labels(index));
        semilogx(gainAxes, frequency, 20*log10(abs(response)), ...
            'Color', colors(index,:), 'DisplayName', curveName);
        semilogx(phaseAxes, frequency, angle(response)*180/pi, ...
            'Color', colors(index,:), 'DisplayName', curveName);

        [nominalCutoff(index), nominalQ(index)] = cutoff_frequency( ...
            resistance, resistance, c1, c2);

        samples = multipliers.*[resistance, resistance, ...
            settings.c1PartsFarad, settings.c2PartsFarad];
        sampleCutoff = cutoff_frequency(samples(:,1), samples(:,2), ...
            sum(samples(:,3:4), 2), sum(samples(:,5:6), 2));
        sortedCutoff = sort(sampleCutoff);
        cutoffPercentiles(index,:) = interp1((1:sampleCount)', ...
            sortedCutoff, 1+(sampleCount-1)*[0.025, 0.5, 0.975]);
    end

    plot_overlay(gainAxes, spiceCsv, 'SPICE', '--', labels, colors);
    plot_overlay(gainAxes, measuredCsv, 'Bench', '.', labels, colors);
    set([gainAxes, phaseAxes], 'XScale', 'log');
    grid(gainAxes, 'on');
    grid(phaseAxes, 'on');
    ylabel(gainAxes, 'Gain (dB)');
    ylabel(phaseAxes, 'Phase (degrees)');
    xlabel(phaseAxes, 'Frequency (Hz)');
    legend(gainAxes, 'Location', 'southwest');
    linkaxes([gainAxes, phaseAxes], 'x');

    summary = table(labels, nominalCutoff, nominalQ, ...
        cutoffPercentiles(:,1), cutoffPercentiles(:,2), cutoffPercentiles(:,3), ...
        'VariableNames', {'SettingHz', 'NominalCutoffHz', 'NominalQ', ...
        'CutoffP025Hz', 'CutoffP50Hz', 'CutoffP975Hz'});
    disp(summary);
end

function [cutoffHz, quality] = cutoff_frequency(r1, r2, c1, c2)
    d2 = r1.*r2.*c1.*c2;
    d1 = (r1+r2).*c2;
    quality = sqrt(d2)./d1;
    % At half power, x^2 + (1/Q^2 - 2)*x - 1 = 0, with x = w^2*d2.
    coefficient = 1./quality.^2 - 2;
    x = (sqrt(coefficient.^2 + 4) - coefficient)/2;
    cutoffHz = sqrt(x./d2)/(2*pi);
end

function plot_overlay(axesHandle, csvPath, source, style, labels, colors)
    if strlength(csvPath) == 0
        return
    end

    data = readtable(csvPath);
    required = {'frequency_hz', 'gain_db', 'setting_hz'};
    if ~all(ismember(required, data.Properties.VariableNames))
        error('AudioFilter:Columns', ...
            '%s must contain frequency_hz, gain_db, and setting_hz.', csvPath);
    end
    if isempty(data) || ~isnumeric(data.frequency_hz) || ...
            ~isnumeric(data.gain_db) || ~isnumeric(data.setting_hz) || ...
            any(~isfinite(data.frequency_hz) | data.frequency_hz <= 0) || ...
            any(~isfinite(data.gain_db)) || ...
            any(~ismember(data.setting_hz, labels))
        error('AudioFilter:OverlayData', ...
            '%s requires finite gains, positive frequencies, and valid settings.', csvPath);
    end

    data = sortrows(data, 'frequency_hz');
    for index = 1:numel(labels)
        rows = data.setting_hz == labels(index);
        if any(rows)
            semilogx(axesHandle, data.frequency_hz(rows), data.gain_db(rows), ...
                style, 'Color', colors(index,:), ...
                'DisplayName', sprintf('%s %g Hz', source, labels(index)));
        end
    end
end
