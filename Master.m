%% MP4 to TIF
clc; clear
% Add MP4 video to directory 
% Number should be dividable by total
MP4toTif

%% File list
filelist_generator 

%% Top - Actuator Ring
clc; clearvars -except frames frame_jump
grid_generator4

automate_image_HCC_V2

fclose('all');   % Make sure the files are closed before moving

% Recover sample number and output folder
mp4File = dir(fullfile(pwd, '*.mp4'));
if isempty(mp4File)
    error('No MP4 file found in the current folder.');
elseif length(mp4File) > 1
    error('More than one MP4 file found in the current folder.');
end
if isempty(mp4File)
    error('No MP4 file found in the current folder.');
elseif length(mp4File) > 1
    error('More than one MP4 file found in the current folder.');
end

% Get filename without extension
[~, sampleNum, ~] = fileparts(mp4File.name);

% Make sure filename is numeric
if isempty(regexp(sampleNum, '^\d+$', 'once'))
    error('MP4 filename must contain only the sample number, e.g. 006.mp4');
end

fprintf('Sample number detected: %s\n', sampleNum);

% Define Valid folder
validFolder = fullfile(pwd, 'Valid');

if ~exist(validFolder, 'dir')
    mkdir(validFolder);
end

% Source files created by automate_image_HCC_V2
originalFilePathX = fullfile(pwd, 'resultsimcorrx.txt');
originalFilePathY = fullfile(pwd, 'resultsimcorry.txt');
originalFilePathART = fullfile(pwd, 'ART_a_temp.csv');

% Destination files
newFilePathX = fullfile(validFolder, ['validx_' sampleNum '_Top.dat']);
newFilePathY = fullfile(validFolder, ['validy_' sampleNum '_Top.dat']);
newFilePathART = fullfile(validFolder, ['ART_' sampleNum '_Top.csv']);

% Make sure destination folder exists
if ~exist(fileparts(newFilePathX), 'dir')
    mkdir(fileparts(newFilePathX));
end
if ~exist(fileparts(newFilePathY), 'dir')
    mkdir(fileparts(newFilePathY));
end

% Check that the source files exist
if exist(originalFilePathX, 'file') ~= 2
    error('Top X source file not found: %s', originalFilePathX);
end
if exist(originalFilePathY, 'file') ~= 2
    error('Top Y source file not found: %s', originalFilePathY);
end
if exist(originalFilePathART, 'file') ~= 2
    error('Top ART source file not found: %s', originalFilePathART);
end

% Move the files
statusX = movefile(originalFilePathX, newFilePathX, 'f');
statusY = movefile(originalFilePathY, newFilePathY, 'f');
statusART = movefile(originalFilePathART, newFilePathART, 'f');

% Check result
if statusX == 1
    disp('Top X file renamed/moved successfully.')
else
    disp('Error: Top X file could not be renamed.')
end
if statusY == 1
    disp('Top Y file renamed/moved successfully.')
else
    disp('Error: Top Y file could not be renamed.')
end
if statusART == 1
    disp('Top ART file renamed/moved successfully.')
else
    disp('Error: Top ART file could not be renamed.')
end

%% Bottom - Sensor Ring
clc; clearvars -except frames frame_jump
grid_generator4

automate_image_HCC_V2

fclose('all');

% Recover sample number and output folder
mp4File = dir(fullfile(pwd, '*.mp4'));

if isempty(mp4File)
    error('No MP4 file found in the current folder.');
elseif length(mp4File) > 1
    error('More than one MP4 file found in the current folder.');
end

% Get filename without extension
[~, sampleNum, ~] = fileparts(mp4File.name);

% Make sure filename is numeric
if isempty(regexp(sampleNum, '^\d+$', 'once'))
    error('MP4 filename must contain only the sample number, e.g. 006.mp4');
end

fprintf('Sample number detected: %s\n', sampleNum);

% Define Valid folder
validFolder = fullfile(pwd, 'Valid');

if ~exist(validFolder, 'dir')
    mkdir(validFolder);
end

% Source files created by automate_image_HCC_V2
originalFilePathX = fullfile(pwd, 'resultsimcorrx.txt');
originalFilePathY = fullfile(pwd, 'resultsimcorry.txt');
originalFilePathART = fullfile(pwd, 'ART_a_temp.csv');

% Destination files
newFilePathX = fullfile(validFolder, ['validx_' sampleNum '_Bottom.dat']);
newFilePathY = fullfile(validFolder, ['validy_' sampleNum '_Bottom.dat']);
newFilePathART = fullfile(validFolder, ['ART_' sampleNum '_Bottom.csv']);

% Make sure destination folder exists
if ~exist(fileparts(newFilePathX), 'dir')
    mkdir(fileparts(newFilePathX));
end
if ~exist(fileparts(newFilePathY), 'dir')
    mkdir(fileparts(newFilePathY));
end

% Check that the source files exist
if exist(originalFilePathX, 'file') ~= 2
    error('Bottom X source file not found: %s', originalFilePathX);
end
if exist(originalFilePathY, 'file') ~= 2
    error('Bottom Y source file not found: %s', originalFilePathY);
end
if exist(originalFilePathART, 'file') ~= 2
    error('Bottom ART source file not found: %s', originalFilePathART);
end

% Move the files
statusX = movefile(originalFilePathX, newFilePathX, 'f');
statusY = movefile(originalFilePathY, newFilePathY, 'f');
statusART = movefile(originalFilePathART, newFilePathART, 'f');

% Check result
if statusX == 1
    disp('Bottom X file renamed/moved successfully.')
else
    disp('Error: Bottom X file could not be renamed.')
end
if statusY == 1
    disp('Bottom Y file renamed/moved successfully.')
else
    disp('Error: Bottom Y file could not be renamed.')
end
if statusART == 1
    disp('Bottom ART file renamed/moved successfully.')
else
    disp('Error: Bottom ART file could not be renamed.')
end

%% Combine Top and Bottom ART files
% Define the two ART files
topARTFile = fullfile(validFolder, ['ART_' sampleNum '_Top.csv']);

bottomARTFile = fullfile(validFolder,['ART_' sampleNum '_Bottom.csv']);

% Check that both files exist
if exist(topARTFile, 'file') ~= 2
    error('Top ART file not found: %s', topARTFile);
end
if exist(bottomARTFile, 'file') ~= 2
    error('Bottom ART file not found: %s', bottomARTFile);
end

% Read the CSV files
TopART = readtable(topARTFile);
BottomART = readtable(bottomARTFile);

% Add Component column
% Top = Actuator
% Bottom = Sensor
TopART.Component = repmat("Actuator", height(TopART), 1);
BottomART.Component = repmat("Sensor", height(BottomART), 1);

% Add Sample column
TopART.Sample = repmat(string(sampleNum), height(TopART), 1);
BottomART.Sample = repmat(string(sampleNum), height(BottomART), 1);

% Combine the two tables vertically
CombinedART = [TopART; BottomART];

% Define output filename
combinedARTFile = fullfile(validFolder, ['Results_Master_' sampleNum '.csv']);

% Save combined CSV
writetable(CombinedART, combinedARTFile);
fprintf('Combined ART file created: %s\n', combinedARTFile);