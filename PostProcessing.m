%Run this in folder containing all samples + valid folder
%Data(i).Strain is strain in percentage

clear;
clc;
close all

nominal_displ = input('Stretch magnitude (um): ');

workingDir = pwd;
d = dir(workingDir);

%Look through valid folder to find file locations
valid_dir = fullfile(workingDir,'valid');
valid_d = dir(valid_dir);
samplenum_loc = zeros(1,length(valid_d));
plate = zeros(1,length(valid_d));

for i = 4:length(valid_d)
    if ~valid_d(i).isdir
        split1 = strsplit(valid_d(i).name,{'_','.'});
        if strcmp(split1{1},'validy')
            samplenum_loc(i) = str2num(split1{2});
            if strcmp(split1{3},'Top')
                plate(i) = 1;
            elseif strcmp(split1{3},'Bottom')
                plate(i) = 2;
            end
        end
    end
end

validy_loc = find(samplenum_loc ~= 0);


Data = struct;

samplenum_index = unique(samplenum_loc);
samplenum_index(1) = [];

%Load validy data into Data structure
for i = samplenum_index
    loc = find(samplenum_loc == i); %location of validy for the current sample
    %Top plate
    Top_loc = loc(plate(loc) == 1); %File location of top plate
    Data(i).Top.validy = importdata(fullfile(valid_dir,valid_d(Top_loc).name),'\t');
    %Bottom plate
    Bottom_loc = loc(plate(loc) == 2); %File location of bottom plate
    Data(i).Bottom.validy = importdata(fullfile(valid_dir,valid_d(Bottom_loc).name),'\t');
end

%calculate averages of validy (Displacement_Average.m and Plot_2um.m)
for i = samplenum_index
    %individual plate calculations
    for p = 1:2
        if p == 1
            validy = Data(i).Top.validy;
        elseif p == 2
            validy = Data(i).Bottom.validy;
        end

        sizevalidy = size(validy);
        looppoints = sizevalidy(1,1);
        loopimages = sizevalidy(1,2);

        clear disply validyfirst

        validyfirst = mean(validy(:,1),2)*ones(1,sizevalidy(1,2)); %could be validy(:,1)*ones(1,size(validy,2));
        disply = validy-validyfirst;

        ave = -mean(disply);
        
        if p == 1
            Data(i).Top.ave = ave;
            Data(i).Top.displ = Data(i).Top.ave;
        elseif p == 2
            Data(i).Bottom.ave = ave;
            Data(i).Bottom.displ = Data(i).Bottom.ave;
        end
    end
    
    %sample calculations
    displ_Top = Data(i).Top.displ;
    displ_Bottom = Data(i).Bottom.displ;
    
    %estimate corr_factor
    %hold_ave_initial = mean(displ_Top(length(displ_Top)-20:length(displ_Top))); %works for experiments with short hold time
    cutoffval = mean(displ_Top)/2;
    firstval = find(displ_Top > cutoffval,1);
    hold_ave_initial = mean(displ_Top(firstval+1:firstval+21));
    corr_factor = nominal_displ/hold_ave_initial;
    
    displ_Top2 = displ_Top*corr_factor;
    displ_line = ones(1,length(displ_Top2))*nominal_displ;
    checkplot = 2;
    while checkplot == 2
        f = figure;
        plot(displ_Top2,'Linewidth',2);
        hold on
        plot(displ_line);
        checkplot = menu('Does Top Plate Look Good?','Yes','No');
        if checkplot == 1
            close(f)
            break
        else
            fprintf('corr_factor = %0.4f\n',corr_factor);
            corr_factor = input('New corr_factor = ');
            displ_Top2 = displ_Top*corr_factor;
        end
        close(f);
    end
    Data(i).corr_factor = corr_factor;
    Data(i).Top.displ = displ_Top*corr_factor;
    Data(i).Bottom.displ = displ_Bottom*corr_factor;
    
    Data(i).Strain = abs((Data(i).Top.displ - Data(i).Bottom.displ))/20*100;
    Data(i).Force = Data(i).Bottom.displ * 0.11;
    Data(i).Stress = Data(i).Force*1000/120;
    
    %Get rid of data from beginning of video before stretching starts so
    %graph starts when stretching begins
    startval = find(Data(i).Strain > 0.5, 1); %first frame of significant movement
    Data(i).Strain_start = Data(i).Strain(startval:end); %convert to percentage
    Data(i).Top.displ_start = Data(i).Top.displ(startval:end);
    Data(i).Bottom.displ_start = Data(i).Bottom.displ(startval:end);
    %Data(i).Force_match = (Data(i).Bottom.displ_start - Data(i).Bottom.displ(startval-1)) * 0.11;
    %Data(i).Stress_match = Data(i).Force_match*1000/120; %this and above
    %line can be used to exactly match force value from old code, also
    %change Stress variable in next for loop to Data(i).Stress_match (line
    %~150)
    Data(i).Force_start = Data(i).Bottom.displ(startval:end);
    Data(i).Stress_start = Data(i).Stress(startval:end);
end
%% Add time and save
v = VideoReader('/Users/4bzah/Downloads/Quant results no image/Quant 006 double/006.mp4');
Filelist = load('filenamelist.mat');
FrameDuration = v.Duration/length(Filelist.filenamelist);
%d = load('data.mat');
t = 0:FrameDuration:FrameDuration*(length(Data.Strain)-1); %create time vector of equal length to Strain
Data.Time = t;
%%
save('data.mat','Data')
disp('Finished');

figure
plot(Data.Time, Data.Strain)
xlabel('Time (s)'), ylabel('Strain')
figure
plot(Data.Time, Data.Stress)
xlabel('Time (s)'), ylabel('Stress (kPa)')


