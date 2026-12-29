{
  config,
  pkgs,
  ...
}: let
  desktop = "swayimg.desktop";
in {
  programs.swayimg = {
    enable = true;
    initLua = ''
      swayimg.mode = "viewer"                    -- mode at startup
      swayimg.antialiasing = true                -- anti-aliasing
      swayimg.decoration = false                 -- window title/buttons/borders
      swayimg.overlay = false                    -- window overlay mode
      swayimg.exif_orientation = true            -- image orientation by EXIF

      swayimg.text.visible = false               -- overlay visible state

      swayimg.viewer.on_key("q", function()
        swayimg.exit()
      end)
      swayimg.gallery.on_key("q", function()
        swayimg.exit()
      end)
      -- open next/previous image
      swayimg.viewer.on_key("space", function()
        swayimg.viewer.open("next")
      end)
      swayimg.viewer.on_key("backspace", function()
        swayimg.viewer.open("prev")
      end)
    '';
  };
  xdg.mimeApps.defaultApplications = {
    "image/bmp" = desktop;
    "image/gif" = desktop;
    "image/jpeg" = desktop;
    "image/jpg" = desktop;
    "image/pjpeg" = desktop;
    "image/jp2" = desktop;
    "image/jpeg2000" = desktop;
    "image/jpx" = desktop;
    "image/png" = desktop;
    "image/tiff" = desktop;
    "image/svg" = desktop;
    "image/x-bmp" = desktop;
    "image/x-pcx" = desktop;
    "image/x-png" = desktop;
    "image/x-portable-anymap" = desktop;
    "image/x-portable-bitmap" = desktop;
    "image/x-portable-graymap" = desktop;
    "image/x-portable-pixmap" = desktop;
    "image/x-tga" = desktop;
    "image/x-xbitmap" = desktop;
    "image/heif" = desktop;
  };
}
