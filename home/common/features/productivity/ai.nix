{
  config,
  pkgs,
  lib,
  osConfig,
  inputs,
  ...
}: let
  client = config.ai-client.enable;
  server = config.ai-client.enable;
in {
  options = {
    # ollama.service.enable = lib.mkEnableOption "Enable ollama service module";
    # ollama.tools.enable = lib.mkEnableOption "Enable ollama clients";
    # llama-cpp.enable = lib.mkEnableOption "Enable llama-cpp";
    ai-server.enable = lib.mkEnableOption "Enable local AI server";
    ai-client.enable = lib.mkEnableOption "Enable AI client";
    ai.sandbox.extraAllowedDomains = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Extra network.allowedDomains to add to the pi sandbox.json on top of the defaults";
    };
  };
  config =
    # let
    #   llamaPackage =
    #     if osConfig.hardware.amdgpu.initrd.enable
    #     then pkgs.llama-cpp-rocm
    #     else pkgs.llama-cpp;
    # in
    {
      # imports = [ inputs.pi-packages.homeModules.default ];
      home.packages =
        with pkgs;
          []
          ++ (lib.optionals client [
            # oterm
            # alpaca
            # aider-chat
            # lmstudio
            # opencode
            codegraph
          ])
        # ++ (lib.optionals config.ai-server.enable [
        #   llamaPackage
        # ]);
        ;

      services.ollama = lib.mkIf config.ai-server.enable {
        enable = true;
        acceleration = lib.optionals osConfig.hardware.amdgpu.initrd.enable "rocm";
        # acceleration = "rocm"; # Will be set in machine config
        environmentVariables = {
          #   HCC_AMDGPU_TARGET = "gfx1030"; # used to be necessary, but doesn't seem to anymore
          OLLAMA_KEEP_ALIVE = "3m";
          # OLLAMA_CONTEXT_LENGTH = "32768";
          OLLAMA_CONTEXT_LENGTH = "65536";
          OLLAMA_KV_CACHE_TYPE = "q4_0";
        };
      };

      programs.opencode = {
        enable = false; # config.ai-client.enable;
        settings = {
          compaction.auto = false;
          plugin = [
            "billion-context"
            "@dietrichgebert/ponytail"
            "opencode-caveman"
          ];
          permission = {
            read = {
              "*" = "allow";
              "*.env" = "deny";
              "*.env.*" = "deny";
              "*.env.example" = "allow";
              "~/.ssh/*" = "deny";
            };
            edit = {
              "*" = "allow";
              "*.env" = "deny";
              "*.env.*" = "deny";
              "*.env.example" = "allow";
              "~/.ssh/*" = "deny";
            };
            bash = {
              "*" = "allow";
              "rm -rf /*" = "deny";
              "rm -rf ~" = "deny";
              "rm -rf /" = "deny";
            };
            external_directory = "allow";
            webfetch = "allow";
            websearch = "allow";
            question = "allow";
            todowrite = "allow";
          };
        };
      };

      xdg.configFile."opencode/AGENTS.md" = {
        enable = config.programs.opencode.enable;
        text = ''
          - **Read surgically.** Read only the line ranges you need (offset/limit). Never re-read a file you've already seen unless it may have changed. Never read an entire large file.
          - **Search narrowly.** Use tight glob/grep patterns and cap results (e.g., `rg --max-count 20`, `| head -50`). If 2–3 targeted searches fail, ask me instead of exploring further.
          - **Keep command output small.** Pipe potentially long output through `head`/`tail`/`grep`, or redirect to a file and read only the relevant part.
          - **Edit minimally.** Prefer small targeted edits over rewriting files. Never print code back to me that you've just written or read — I can see the tool calls.
          - **Be terse.** Don't restate the task or explain your reasoning unless I ask. Finish with bullet lists or at most 1–2 sentences.
          - **Batch tool calls.** Make independent calls in parallel rather than one per turn. Run the cheapest check that validates a change; run full test suites only when I ask or the change touches tested paths.
          - **No subagents unless I explicitly ask.** They re-read context and multiply cost.
          - **If the task is ambiguous, ask one short question** instead of guessing and doing expensive rework.
          - **Stop when done.** No unsolicited cleanup, comments, docstrings, or extra verification passes.
          - **Searching** When searching, if nothing is found after checking 5 sources, stop searching immediately.
          - **Language** Casual, relaxed, or sloppy language is totally fine to use.
        '';
      };

      programs.pi-coding-agent = {
        enable = config.ai-client.enable;
        configDir = "${config.xdg.configHome}/pi";
        extraPackages = with pkgs; [nodejs ripgrep bubblewrap socat];
        # mutableSettings = true;
        settings = {
          defaultThinkingLevel = "low";
          hideThinkingBlock = true;
          compaction = {
            enabled = true;
            reserveTokens = 127144;
            keepRecentTokens = 4000;
          };
          # pi-packages' homeModule is broken upstream (mkPiPackage call), so use its flake packages directly.
          # packages = map (n: "${inputs.pi-packages.packages.${pkgs.stdenv.hostPlatform.system}."pi-${n}"}") [
          #   "juicesharp-rpiv-ask-user-question" # structured ask-the-user dialogs
          #   "juicesharp-rpiv-todo" # visible task list
          #   "gotgenes-pi-permission-system" # permission/policy controls
          #   "pi-cc-extensions" # Claude Code-style TUI, themes, utilities
          #   "dietrichgebert-ponytail" # lazy senior dev skill
          #   "pi-caveman" # terse output mode
          #   "billion-context" # context compression
          #   "pi-lens" # LSP/lint/format feedback
          #   # "taterdoge-pi-remember-model" # Remember the last selected model does not work with read only settings
          # ];
          packages = [
            "npm:@juicesharp/rpiv-ask-user-question"
            "npm:@juicesharp/rpiv-todo"
            "npm:@gotgenes/pi-permission-system"
            "npm:pi-cc-extensions"
            "npm:@dietrichgebert/ponytail"
            "npm:pi-caveman"
            "npm:billion-context"
            "npm:pi-lens"
            "npm:@vndv/pi-codegraph"
            "npm:@majorgilles/pi-grill-me"
          ];
        };
      };

      home.file = lib.mkIf config.programs.pi-coding-agent.enable {
        "${config.programs.pi-coding-agent.configDir}/mcp.json".text = builtins.toJSON {
          mcpServers = {
            # nixos = {
            #   command = "${lib.getExe pkgs.mcp-nixos}";
            # };
          };
        };

        "${config.programs.pi-coding-agent.configDir}/extensions/pi-permission-system/config.json".text = builtins.toJSON {
          # yoloMode = true;
          permission = {
            "*" = "allow";
            path = {
              "*" = "allow";
              "*.env" = "deny";
              "*.env.*" = "deny";
              "*.env.example" = "allow";
              "~/.ssh/*" = "deny";
            };
            bash = {
              "*" = "allow";
              "rm -rf /*" = "deny";
              "rm -rf ~" = "deny";
              "rm -rf /" = "deny";
              "rm -rf /tmp/*" = "allow";
            };
            # external_directory = "allow";
            external_directory = {
              "*" = "ask";
              "/nix/store/*" = "allow";
            };
          };
        };

        "${config.programs.pi-coding-agent.configDir}/agent/sandbox.json".text = builtins.toJSON {
          enabled = true;
          permissionPromptTimeoutSeconds = 600;
          allowBrowserProcess = true;
          network = {
            allowLocalBinding = true;
            allowUnauthenticatedSocksProxy = true;
            allowAllUnixSockets = true;
            allowedDomains = (
              [
                "localhost"
                "127.0.0.1"
                # "html.duckduckgo.com"
                # "*.npmjs.org"
                # "*.pypi.org"
                # "*.github.com"
                # "raw.githubusercontent.com"
                # "mcp.context7.com"
              ]
              ++ config.ai.sandbox.extraAllowedDomains
            );
            deniedDomains = [];
          };
          filesystem = {
            denyRead = ["/home"];
            allowRead = [
              "."
              # "~/projects"
              "~/.config"
              "~/.cargo"
              "~/.local"
              "/nix/store"
              "~/.cache"
            ];
            allowWrite = [
              "."
              "/tmp"
              "~/.pi/"
              "~/.cache/uv"
              "~/.rustup"
              "~/.agent-browser"
            ];
            denyWrite = [
              ".env"
              ".env.*"
              "*.pem"
              "*.key"
            ];
          };
        };
      };

      # In your Nix configuration
      # nix.settings = {
      #   extra-substituters = ["https://nix-cache.lsinfra.de/pi-packages"];
      #   extra-trusted-public-keys = ["pi-packages:OF+SNU2ALJB8M+cQP/RfFOuKIOMN0w4WiV8k01pvUC4="];
      # };
    };
}
