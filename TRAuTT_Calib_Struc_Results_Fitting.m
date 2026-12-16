%% Initial Settings
inputDirectory = '/Users/4bzah/Downloads/Unoptimized Calibration Stiffness Code Test/txt file results';
outputCsvFilename = '/Users/4bzah/Downloads/Unoptimized Calibration Stiffness Code Test/results.csv';

% Find all TXT files in the input folder
txtFiles = dir(fullfile(inputDirectory, '*.txt'));

% Number of measurements/files
numMeasures = length(txtFiles);

% Make sure files were found
if numMeasures == 0
    error('No .txt files were found in the input directory.');
end

%% Results initialization
Measure_Num = zeros(numMeasures,1);
Column = zeros(numMeasures,1);
Row = zeros(numMeasures,1);
Component = strings(numMeasures,1);
Iteration = zeros(numMeasures,1);

kstifas = zeros(numMeasures, 1);
kstas = zeros(numMeasures, 1);
rsquares = zeros(numMeasures, 1);

%% Loop through all txt files in folder
for i = 1:numMeasures
    % Get current txt file
    filename = txtFiles(i).name;
    filepath = fullfile(inputDirectory, filename);
    fprintf('\nProcessing file %d of %d:\n%s\n', i, numMeasures, filename);
   
    % Extract filename info (Measure_Num, Column, Row, Component, Iteration
    match = regexp(filename, '(\d+)\s*C(\d+)R(\d+)_?([A-Z]?)_?(\d+)\.txt',...
        'tokens', 'once', 'ignorecase');

    if isempty(match)
        warning('Filename did not match expected pattern: %s', filename);
        continue;
    end

    Measure_Num(i) = str2double(match{1});
    Column(i) = str2double(match{2});
    Row(i) = str2double(match{3});

    if isempty(match{4})
        Component(i) = "NA";
    else
        Component(i) = string(match{4});
    end

    Iteration(i) = str2double(match{5});

    % Read all lines in the text file
    lines = readlines(filename);

    % Find the extend segment
    extendLine = find(contains(lines, '# segment: extend'), 1);

    if isempty(extendLine)
        warning('No extend segment found in %s. Skipping file.', txtFiles(i).name);
        continue;
    end

    % Find the "# units:" line after the extend header
    unitsLine = find((1:length(lines))' > extendLine & contains(lines, '# units:'), 1);

    if isempty(unitsLine)
        warning('No units line found in %s. Skipping file.', txtFiles(i).name);
        continue;
    end

    % Find end of extend segment to prevent inclusion of retract data
    nextSegment = find((1:length(lines))' > unitsLine & contains(lines, '# segment:'), 1);

    if isempty(nextSegment)
        dataEnd = length(lines);
    else
        dataEnd = nextSegment - 1;
    end

    % Numeric data starts two lines after "# units:"
    dataLines = lines((unitsLine + 2):dataEnd);

    % Convert numeric data to matrix
    dataCell = cellfun(@(x) sscanf(x, '%f')', cellstr(dataLines), 'UniformOutput', false);

    % Remove blank/non-numeric rows
    dataCell = dataCell(~cellfun(@isempty, dataCell));

    % Combine into numeric matrix
    data = vertcat(dataCell{:});

   % Data extraction
    displacement = data(:,1);  % Column 1 = verticalTipPosition [m]
    force = data(:,2); % Column 2 = vDeflection [N]
    d_a = displacement'; f_a = force';

    % Zero all data for consistency
    d_a = d_a - d_a(1); f_a = f_a - f_a(1);

    % Plot data
    figure(1); plot(d_a, f_a);
    xlabel('Displacement [m]'); ylabel('Force [N]');
    title(filename, 'Interpreter', 'none');
    legend('Approach Average');

    % Select dmin
    [dmin_select, ~] = ginput(1); dmin = find(d_a >= dmin_select, 1);
    close(1);

    % Select 400 point portion of curve for fitting
    d_a = d_a(:, dmin:(dmin + 400)); f_a = f_a(:, dmin:(dmin + 400));

    % Curve envelope/smoothing
    [~, pks_a] = size(findpeaks(f_a));

    [envHiF_a, envLoF_a] = envelope(f_a, pks_a, 'peak');
    [envHid_a, envLod_a] = envelope(d_a, pks_a, 'peak');

    F_mean_a = (envHiF_a + envLoF_a)/2;
    d_mean_a = (envHid_a + envLod_a)/2;

    % Envelope/smoothed data plot
    figure(1); plot(envHid_a,envHiF_a, envLod_a,envLoF_a, d_mean_a,F_mean_a, d_a,f_a);
    xlabel('Displacement [m]'); ylabel('Force [N]'); title(filename, 'Interpreter', 'none');
    legend('High Envelope', 'Low Envelope', 'Average of Envelopes', 'Approach Average');

    % Stiffness calculation w/ linear fit
    kp = 1000; 
    dst_a = d_a - (f_a / kp);
    [fa,gofa] = fit(dst_a', f_a', 'poly1');

    % Linear fit plot
    figure(1);
    p1 = plot(fa, dst_a, f_a); p1(2).LineWidth = 2; grid on;
    xlabel('Displacement [m]'); ylabel('Force [N]'); title(filename, 'Interpreter', 'none');
  
    % Store results
    kstifas(i) = fa.p1; % Linear fit stiffness
    rsquares(i) = gofa.rsquare; % R-squared

    % Assuming absolutely linear
    kstas(i) = (f_a(end) - f_a(1)) / (dst_a(end) - dst_a(1));
    pause(2);
end

close all;

% Results table creation
resultsTable = table(Measure_Num, Column, Row, Component, Iteration,...
    kstifas, kstas, rsquares, 'VariableNames', {'Measure_Num', 'Column',...
    'Row', 'Component', 'Iteration', 'kstifa', 'ksta', 'rsquare'});

% Save results
writetable(resultsTable, outputCsvFilename);
fprintf('\nFinished processing TXT files.\n');
fprintf('Results saved to:\n%s\n', outputCsvFilename);
