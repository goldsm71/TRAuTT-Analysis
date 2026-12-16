function [grid_x,grid_y]=grid_generator(FileNameBase,PathNameBase, grid_x, grid_y);


% Check if a grid is loaded if not new variables will be created
if exist('grid_x','var')~=1
    grid_x=[];
end

if exist('grid_y','var')~=1
    grid_y=[];
end


% Prompt user for base image if no image already assigned
if exist('FileNameBase','var')~=1
    [FileNameBase,PathNameBase,FilterIndex] = uigetfile( ...
    {'*.bmp;*.tif;*.jpg;*.TIF;*.BMP;*.JPG','Image files (*.bmp,*.tif,*.jpg)';'*.*',  'All Files (*.*)'}, ...
    'Open base image for grid creation');
else 
    FilterIndex=1;
end
FilterIndex
FileNameBase
PathNameBase
% Check if an image is chosen, if true go to directory and load image, call
% gridtypeselection, if false end program
if FilterIndex~=0 
     cd(PathNameBase)   
     im_grid = imread(FileNameBase); 
     [grid_x,grid_y,FileNameBase,PathNameBase] = gridtypeselection(FileNameBase, PathNameBase, im_grid, grid_x, grid_y,1); %call gridselection
else %if not the empty variables will be cleared
     clear  FileNameBase PathNameBase FilterIndex
	 disp('No Image is chosen')
end

close all
end
%% Main Menu

function [grid_x,grid_y,FileNameBase,PathNameBase] = gridtypeselection(FileNameBase, PathNameBase, im_grid, grid_x, grid_y,~)
loadgrid =0;
% Code to select which kind of grid should be added and to display the actual grid
% Decide which type of grid you want to create
% In this area you should select the type of grid you want to add or create
%
hold off
imshow(im_grid,'InitialMagnification',100); %show chosen Image
%------------------------
% Load old grid?
% 
if loadgrid
loadoldgrid=menu(sprintf('Load old grid?'),...
'Yes','No');

if loadoldgrid==1
	[gridxname,Pathgridx] = uigetfile('*.dat','Open grid_x.dat'); %load grid_x
		if gridxname==0
			disp('You did not select a file!')
        end
    cd(Pathgridx);
    grid_x=importdata(gridxname,'\t');
	
	[gridyname,Pathgridy] = uigetfile('*.dat','Open grid_y.dat');%load grid_y
		if gridyname==0
			disp('You did not select a file!')
        end
    cd(Pathgridy);
    grid_y=importdata(gridyname,'\t');
    
    
end
end
hold on %plot old grid
plot(grid_x, grid_y,'+r')
hold off
%------------------------
% Grid selection

[grid_x,grid_y,FileNameBase,PathNameBase] = circ_grid(FileNameBase, PathNameBase, im_grid, grid_x, grid_y);
        
end


%% Select a circular area
function [grid_x,grid_y,FileNameBase,PathNameBase] = circ_grid(FileNameBase, PathNameBase, im_grid, grid_x, grid_y)

title(sprintf('Pick 6 points on the ring in clockwise order.') )

[x(1,1),y(1,1)]=ginput(1);
hold on
plot(x(1,1),y(1,1),'+g')

[x(2,1),y(2,1)]=ginput(1);
plot(x(2,1),y(2,1),'+g')

[x(3,1),y(3,1)]=ginput(1);
plot(x(3,1),y(3,1),'+g')

[x(4,1),y(4,1)]=ginput(1);
plot(x(4,1),y(4,1),'+g')

[x(5,1),y(5,1)]=ginput(1);
plot(x(5,1),y(5,1),'+g')

[x(6,1),y(6,1)]=ginput(1);
plot(x(6,1),y(6,1),'+g')


xnew=x;
ynew=y;


ellipse_t = fit_ellipse( xnew,ynew);

a = ellipse_t.long_axis/2;      % Length of semi-major axis
b = ellipse_t.short_axis/2;      % Length of semi-minor axis
phi = ellipse_t.phi; % Orientation angle in radians
X0 = ellipse_t.X0_in;     % X-coordinate of the center
Y0 = ellipse_t.Y0_in;     % Y-coordinate of the center


% Number of points
nPoints = 200;

% Angle for parametric equation of the ellipse
theta = linspace(0, 2*pi, nPoints);
% Parametric equation of the ellipse before rotation
X_ellipse = a * cos(theta);
Y_ellipse = b * sin(theta);

% Rotation matrix
R = [cos(phi) -sin(phi); sin(phi) cos(phi)];

% Initialize coordinates for the points on the ellipse
x = zeros(size(X_ellipse));
y = zeros(size(Y_ellipse));

% Rotate and translate each point
for i = 1:length(theta)
    % Rotate the point
    point = R * [X_ellipse(i); Y_ellipse(i)];
    
    % Translate the point
    x(i) = point(1) + X0;
    y(i) = point(2) + Y0;
end

plot(x,y,'-b')
drawnow

title('Segment of ellipse spreads over ')


% Accept the chosen circle, try again or give up 

confirmcircselection = menu(sprintf('Do you want to use this circle as basis?'),...
    'Yes','No, try again');
    
    % No, try again
    if confirmcircselection==2
        close all
        imshow(im_grid);
        hold on
        plot(grid_x,grid_y,'+r');
        hold off
        circ_grid(FileNameBase, PathNameBase, im_grid, grid_x, grid_y);
    end
    
    % Yes
    if confirmcircselection==1

        plot(x,y,'ob');

        % Save settings and grid files in the image directory for visualization/plotting later
        x=reshape(x,[],1);
        y=reshape(y,[],1);
        grid_x=[grid_x;x];
        grid_y=[grid_y;y];
        save grid_x.dat grid_x -ascii -tabs
        save grid_y.dat grid_y -ascii -tabs
        
        pause(5)
        hold off


    end

% close all    
end

