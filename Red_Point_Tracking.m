% Load video
videoFile = 'video.mp4';
vidObj = VideoReader(videoFile);

numObjects = 3; % Number of object

frameData = table();
frameData.Frame = zeros(0, 1); % add frame number to the column

% Create X and Y column for every object
for obj = 1:numObjects
    frameData.(sprintf('X%d', obj)) = zeros(0, 1); 
    frameData.(sprintf('Y%d', obj)) = zeros(0, 1); 
end

% Open figure window
hFig = figure('Name', 'Basit Renk Tespiti', 'Position', [100 100 640 480]);

% Red threshold
redThresh = 0.27;

frameNumber = 0;

% Get image dimension
tmpFrame = readFrame(vidObj);
imgHeight = size(tmpFrame, 1);

while hasFrame(vidObj)
    
    img = readFrame(vidObj); % Take a square
    frameNumber = frameNumber + 1;
    %img = fliplr(img); % Flip image on horizontal axis (mirror image)
    
    % RGB to gray
    if size(img, 3) == 3
        gray = rgb2gray(img);
    else
        gray = img;
    end
    if size(img, 3) == 3
        redChannel = img(:,:,1); % R->1, G->2, B->3 % RGB color channel
        % Red color detection
        diffRed = imsubtract(redChannel, gray);
        diffRed = medfilt2(diffRed, [10 10]);
        binRed = imbinarize(diffRed, redThresh);
        
        % Write the number to the image
        redStats = regionprops(binRed, 'Centroid', 'BoundingBox');

        newRow = {frameNumber};

        % Add the coordinates for every detected object
        % Note: Using a different loop variable (k_obj) here to avoid confusion
        % with 'k' in the drawing loop, although it's not strictly necessary
        % if scopes are managed.
        for k_obj = 1:numObjects
            if k_obj <= length(redStats)
                % Central coordinates of object
                centroid = redStats(k_obj).Centroid;
                % Transform Y coordinates (reference bottom edge)
                transformedY_data = imgHeight - centroid(2); % Renamed for clarity if needed
                newRow = [newRow, centroid(1), transformedY_data]; % Add transformed coordinates
            else
                newRow = [newRow, NaN, NaN];
            end
        end

        frameData = [frameData; newRow];

        output = img;

        % Define points array outside the loop for efficiency
        points = ['C', 'D', 'P'];

        % Draw rectangle with BoundingBox
        % Iterate up to the minimum of detected objects or numObjects
        % to prevent indexing errors with the 'points' array.
        num_to_label = min(length(redStats), numObjects); % Determine how many objects to label

        for k = 1:num_to_label % Corrected loop condition
            % Coordinates of the Bounding box
            bb = redStats(k).BoundingBox;
            output = insertShape(output, 'Rectangle', bb, 'LineWidth', 2, 'Color', 'green');

            % Show original and transformed coordinates
            originalY = redStats(k).Centroid(2);
            transformedY_display = imgHeight - originalY; % Y coordinate for display
            
            % Ensure points(k) is valid by using num_to_label in the loop
            text_str = sprintf('%c(%0.1f, %0.1f)', points(k), redStats(k).Centroid(1), transformedY_display);
            output = insertText(output, redStats(k).Centroid, text_str, 'FontSize', 20, 'BoxColor', 'blue', 'TextColor', 'black', 'BoxOpacity', 0);
        end

        imshow(output);
        drawnow;
    end
end
outputFile = 'coordinates_GRF.xlsx';
writetable(frameData, outputFile);

clear k numObjects obj videoFile originalY transformedY_display transformedY_data newRow gray diffRed centroid tmpFrame redStats bb points text_str binRed redChannel redThresh outputFile vidObj hFig imgHeight img output;