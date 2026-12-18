``attr:
title "Extensions"
kind "bundle"
tool "ai"
layer "home/desktop"
``

# Extensions

Skills and plugins for the agents, linked from pinned sources so that they
can't drift from the flake lock.

``nix:file="home/desktop/ai/extensions/default.nix":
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
``

## Rex

``markdown:file="home/desktop/ai/extensions/rex/SKILL.md":
---
name: rex
description:
  Use the rex CLI to manage Rex sessions, open tabs, arrange panes, run
  commands, inspect terminal output, and control connected Rex apps.
metadata:
  rex-stub: "2"
---

<!-- Installed by "rex skill setup". Remove it with "rex skill remove". -->

Run `rex __internal skill` and follow the guide it prints. The guide comes from
the installed Rex CLI, so it describes the commands available in that version.

If the command fails, the installed Rex version predates the guide. Start with
`rex whoami --json`, then use `rex --help` and `rex COMMAND --help`.
``
