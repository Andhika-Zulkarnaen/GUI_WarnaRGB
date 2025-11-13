function rgb_viewer_gui_v2()
    % === Membuat GUI ===
    f = figure('Name','RGB Pixel Viewer - Versi 2', 'NumberTitle','off', ...
               'Position',[200 100 1000 500]);

    % Tombol Pilih Gambar
    uicontrol('Style','pushbutton', 'String','Pilih Gambar',...
              'Position',[30 450 120 30], 'Callback',@loadImage);

    % Area tampilan gambar
    ax1 = axes('Parent',f, 'Units','pixels', 'Position',[180 180 300 250]);
    title(ax1, 'Gambar Asli');
    axis(ax1, 'off');

    ax2 = axes('Parent',f, 'Units','pixels', 'Position',[520 180 300 250]);
    title(ax2, 'Gambar Olahan (Grayscale)');
    axis(ax2, 'off');

    % Area teks info RGB
    infoText = uicontrol('Style','text','Position',[30 390 140 50], ...
                         'HorizontalAlignment','left', ...
                         'String','Klik gambar untuk lihat RGB');

    % Area histogram
    axHist = axes('Parent',f, 'Units','pixels', 'Position',[180 30 640 120]);
    title(axHist, 'Histogram Warna RGB');

    % Simpan data dalam GUI
    data.ax1 = ax1;
    data.ax2 = ax2;
    data.axHist = axHist;
    data.infoText = infoText;
    guidata(f, data);
end

function loadImage(src, ~)
    data = guidata(src);

    % === Pilih file gambar ===
    [file, path] = uigetfile( ...
    {'*.jpg;*.jpeg','JPEG Image (*.jpg, *.jpeg)'; ...
     '*.png','PNG Image (*.png)'; ...
     '*.bmp','Bitmap Image (*.bmp)'; ...
     '*.*','Semua File (*.*)'}, ...
    'Pilih File Gambar', ...
    'C:\Users\Acer\Documents');

    if isequal(file,0)
        disp('Tidak ada file yang dipilih.');
        return;
    end

    % === Baca dan tampilkan gambar ===
    img = imread(fullfile(path,file));
    imHandle1 = imshow(img, 'Parent', data.ax1);
    title(data.ax1, 'Klik gambar untuk lihat nilai RGB');

    % === Proses olahan grayscale ===
    grayImg = rgb2gray(img);
    imshow(grayImg, 'Parent', data.ax2);
    title(data.ax2, 'Gambar Olahan (Grayscale)');

    % === Tampilkan histogram RGB ===
    cla(data.axHist);
    hold(data.axHist, 'on');

    % Pisahkan masing-masing channel RGB
    R = img(:,:,1);
    G = img(:,:,2);
    B = img(:,:,3);

    % Tampilkan histogram tiap warna
    histogram(data.axHist, R(:), 256, 'FaceColor','r', 'EdgeColor','none', 'FaceAlpha',0.4);
    histogram(data.axHist, G(:), 256, 'FaceColor','g', 'EdgeColor','none', 'FaceAlpha',0.4);
    histogram(data.axHist, B(:), 256, 'FaceColor','b', 'EdgeColor','none', 'FaceAlpha',0.4);

    hold(data.axHist, 'off');
    title(data.axHist, 'Histogram Warna RGB');
    xlabel(data.axHist, 'Intensitas (0–255)');
    ylabel(data.axHist, 'Jumlah Piksel');

    % === Klik gambar asli untuk nilai RGB ===
    set(imHandle1, 'ButtonDownFcn', @(~,~) showPixelValue(data.ax1, img, data.infoText));
end

function showPixelValue(ax, img, infoText)
    coords = get(ax, 'CurrentPoint');
    x = round(coords(1,1));
    y = round(coords(1,2));
    [rows, cols, ~] = size(img);

    if x > 0 && y > 0 && x <= cols && y <= rows
        rgb = squeeze(img(y, x, :));
        set(infoText, 'String', sprintf('x=%d, y=%d\nR=%d, G=%d, B=%d', ...
            x, y, rgb(1), rgb(2), rgb(3)));
    end
end
