clc; clearvars -except frames frame_jump

% Load necessary files

    load('grid_x.dat')              % file with x position, created by grid_generator.m

    load('grid_y.dat')              % file with y position, created by grid_generator.m

    load('filenamelist')            % file with the list of filenames to be processed

resume=0;



% Initialize variables
input_points_x=grid_x;
base_points_x=grid_x;

input_points_y=grid_y;
base_points_y=grid_y;



[row,col]=size(base_points_x);      % this will determine the number of master points we have to run through
[r,c]=size(filenamelist);                   % this will determine the number of images we have to loop through


% Open new figure so previous ones (if open) are not overwritten
h=figure;
imshow(filenamelist(1,:))           % show the first image
title('Initial Grid For Image Correlation (Note green crosses)')        % put a title
hold on
plot(grid_x,grid_y,'b+','LineWidth',2,'MarkerSize',10)            % plot the grid onto the image
hold off

% Start image correlation using cpcorr_2.m
g = waitbar(0,sprintf('Processing images'));        % initialize the waitbar
set(g,'Position',[275,50,275,50])                               % set the position of the waitbar [left bottom width height]
firstimage=1;

missed_pixels = []; % Initialize number of missed pixels per image
counted_pixels(1) = length(base_points_y); % Initialize number of pixels per image

if resume==1
    firstimage=Imagenum+1;
end
frame_num = 1; % Initialize frame number to calculate frame number for each image
current_frame = [];
for i=firstimage:(r-1)               % run through all images
    
    
    tic             % start the timer
    base = uint8(mean(double(imread(filenamelist(1,:))),3));            % read in the base image ( which is always  image number one. You might want to change that to improve correlation results in case the light conditions are changing during the experiment
    input = uint8(mean(double(imread(filenamelist((i+1),:))),3));       % read in the image which has to be correlated
    
    input_points_for(:,1)=reshape(input_points_x,[],1);         % we reshape the input points to one row of values since this is the shape cpcorr_2 will accept
    input_points_for(:,2)=reshape(input_points_y,[],1);
    base_points_for(:,1)=reshape(base_points_x,[],1);
    base_points_for(:,2)=reshape(base_points_y,[],1);
    [input_correl(:,:),n]=cpcorr_2(round(input_points_for), round(base_points_for), input, base);           % here we go and give all the markers and images to process to cpcorr_2.m which ic a function provided by the matlab image processing toolbox
    input_correl_x=input_correl(:,1);                                       % the results we get from cpcorr_2 for the x-direction
    input_correl_y=input_correl(:,2);                                       % the results we get from cpcorr_2 for the y-direction
    
    
    validx(:,i)=input_correl_x;                                                     % lets save the data
    savelinex=input_correl_x';
    dlmwrite('resultsimcorrx.txt', savelinex , 'delimiter', '\t', '-append');       % Here we save the result from each image; if you are desperately want to run this function with e.g. matlab 6.5 then you should comment this line out. If you do that the data will be saved at the end of the correlation step - good luck ;-)

    validy(:,i)=input_correl_y;
    saveliney=input_correl_y';
    dlmwrite('resultsimcorry.txt', saveliney , 'delimiter', '\t', '-append');

    waitbar(i/(r-1))                                                                        % update the waitbar
    
    % Update base and input points for cpcorr_2.m
    base_points_x=grid_x;
    base_points_y=grid_y;
    input_points_x=input_correl_x;
    input_points_y=input_correl_y;

    % Fit ellipse 
    [semiMajorAxis, semiMinorAxis, aspectRatio, phi] = fitEllipseToPoints(input_points_x, input_points_y);
    AR(i) = aspectRatio;
    semiMajorAxisT(i) = semiMajorAxis;
    semiMinorAxisT(i) = semiMinorAxis;
    phiT(i) = phi;

    
    imshow(filenamelist(i+1,:))                     % update image
    hold on
    plot(grid_x,grid_y,'b+','LineWidth',2,'MarkerSize',10)                                % plot start position of raster
    plot(input_correl_x,input_correl_y,'r+','LineWidth',2,'MarkerSize',10)        % plot actual position of raster
    hold off
    drawnow
    time(i)=toc;                                                 % take time
    estimatedtime=sum(time)/i*(r-1);            % estimate time to process
%     [h,m,s] = hms2mat(timedim(estimatedtime,'seconds','hms'));
%     title(['# Im.: ', num2str((r-1)),'; Proc. Im. #: ', num2str((i)),'; # Rasterp.:',num2str(row*col), '; Est. Time [h:m:s] ', num2str(h),':',num2str(m),':',num2str(s)])    % plot a title onto the image
    title(['# Im.: ', num2str((r-1)),'; Proc. Im. #: ', num2str((i)),'; # Rasterp.:',num2str(row*col), '; Est. Time [h:m:s] '])    % plot a title onto the image
    drawnow
    
    missed_pixels(i) = n; % Update number of missed pixels per image
    counted_pixels(i) = length(base_points_y)-missed_pixels(i); % Update number of pixels counted per image
    frame_num = frame_num + frame_jump;
    current_frame(i) = frame_num;
end   

close(g)
close all

%% save
vid = dir(fullfile(pwd, '*.mp4'));
vidfilename = fullfile(pwd, vid.name);
v = VideoReader(vidfilename);
Filelist = load(fullfile(pwd,'filenamelist.mat'));
FrameDuration = v.Duration/length(Filelist.filenamelist);
t = 0:FrameDuration:FrameDuration*(length(AR)-1); %create time vector of equal length to Strain

ART = table(current_frame', t', AR', semiMajorAxisT', semiMinorAxisT', phiT', missed_pixels', counted_pixels', 'VariableNames', ...
    {'Frame', 'Time', 'AR', 'SemiMajorAxis', 'SemiMinorAxis', 'Phi', 'Missed Pixels', 'Counted Pixels'});
writetable(ART, 'ART_a_temp.csv');

% ART = [t; AR; semiMajorAxisT; semiMinorAxisT; phiT]';
% csvwrite('ART_a_temp.csv',ART);
