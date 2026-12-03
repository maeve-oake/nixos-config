{ pkgs, ... }:
{
  # Earlier draft of the layout used when configPath is unset.
  services.streamdeck.config = {
    defaultBrightness = 100;
    defaultPage = "home";
    renderFont = "${pkgs.roboto}/share/fonts/truetype/Roboto-Regular.ttf";
    pages = {
      home = {
        keys = {
          "0" = {
            display.text = {
              text = "0";
              border = 20;
            };
          };
          "1" = {
            display.text = {
              text = "1";
              image = "/home/maeve/Documents/streamdeck/icons/BACK.png";
            };
            actions = [
              {
                page = {
                  name = "weblinks";
                };
              }
            ];
          };
          "2" = {
            display.text = {
              text = "2";
            };
            actions = [
              {
                page = {
                  name = "weblinks";
                };
              }
            ];
          };
          "3" = {
            display.text = {
              text = "3";
            };
            actions = [
              {
                page = {
                  name = "weblinks";
                };
              }
            ];
          };
          "4" = {
            display.text = {
              text = "4";
            };
            actions = [
              {
                page = {
                  name = "weblinks";
                };
              }
            ];
          };
          "5" = {
            display.text = {
              text = "5";
            };
            actions = [
              {
                page = {
                  name = "weblinks";
                };
              }
            ];
          };
        };
      };
      weblinks = {
        keys = {
          "1" = {
            display.text = {
              text = "back";
            };
            actions = [
              {
                page = {
                  name = "home";
                };
              }
            ];
          };
        };
      };
      scripts = {
        keys = {

        };
      };
    };
  };
}
