function [semiMajorAxis, semiMinorAxis, aspectRatio, phi] = fitEllipseToPoints(input_points_x, input_points_y)
    % Validate input
    assert(numel(input_points_x) == numel(input_points_y), 'X and Y points must have the same number of elements');

    % Fit the ellipse using the direct ellipse fitting method.
    % You can download the fit_ellipse code from File Exchange or implement your own.
    ellipse_t = fit_ellipse(input_points_x, input_points_y, gca);

    % Check if ellipse fit was successful
    if isempty(ellipse_t) || ~isstruct(ellipse_t)
        error('Ellipse fitting was unsuccessful. Ensure the fit_ellipse function is loaded and working properly.');
    end
    
    % Extract the axes lengths from the ellipse structure
    semiMajorAxis = ellipse_t.long_axis / 2;  % The length of the semi-major axis
    semiMinorAxis = ellipse_t.short_axis / 2; % The length of the semi-minor axis
    phi = ellipse_t.phi; % orientation in radians of the ellipse (tilt)
    
    % Compute the aspect ratio (assuming aspect ratio is defined as major/minor)
    aspectRatio = semiMajorAxis / semiMinorAxis;
    
    nargout = 0;
    if nargout == 1  % If no output is requested, display the results to the console
        disp(['Semi-major axis: ' num2str(semiMajorAxis)]);
        disp(['Semi-minor axis: ' num2str(semiMinorAxis)]);
        disp(['Aspect ratio: ' num2str(aspectRatio)]);
    end
end
