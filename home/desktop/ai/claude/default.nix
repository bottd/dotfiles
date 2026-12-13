{
  config,
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
let
  json = pkgs.formats.json { };
in
{
  options.claude.extraSettings = lib.mkOption {
    inherit (json) type;
    default = { };
    description = ''
      Settings merged over settings.json. Setting any replaces the live
      symlink with a generated file, so repo edits then need a rebuild.
    '';
  };

  config = {
    # Only for the package and `plugins`. Its `settings` option stays unset so
    # settings.json below remains ours.
    programs.claude-code = {
      enable = true;
      package = inputs.claude-code.packages.${system}.default;
    };

    home = {
      file = {
        ".claude/settings.json".source =
          if config.claude.extraSettings == { } then
            config.lib.meta.createSymlink "home/desktop/ai/claude/settings.json"
          else
            json.generate "claude-settings.json" (
              lib.recursiveUpdate (lib.importJSON ./settings.json) config.claude.extraSettings
            );
      };

      shellAliases = {
        claudepb =
          if pkgs.stdenv.hostPlatform.isDarwin then ''claude "$(pbpaste)"'' else ''claude "$(wl-paste)"'';
      };
    };

    programs.git.ignores = [
      ".claude/settings.local.json"
      "CLAUDE.local.md"
      ".impeccable"
      "DESIGN.md"
    ];
  };
}
