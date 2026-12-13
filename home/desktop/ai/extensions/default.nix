{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # Skill, agents and hooks in one link, straight from the flake pin. The
  # marketplace plugin and `impeccable install` both copy themselves into
  # ~/.claude instead and drift from the lock.
  programs.claude-code.plugins.impeccable = "${inputs.impeccable}/plugin";

  # OpenCode has no plugin loader for it; upstream ships a build for its layout.
  programs.opencode.settings.skills.paths = [ "${inputs.impeccable}/.opencode/skills" ];
  xdg.configFile."opencode/commands/impeccable.md".source =
    "${inputs.impeccable}/.opencode/commands/impeccable.md";

  # The stub `rex skill setup` writes; the guide itself comes from the CLI.
  # OpenCode also loads skills from ~/.claude/skills. Rex only ships for macOS.
  home.file.".claude/skills/rex/SKILL.md" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = ./rex/SKILL.md;
  };
}
