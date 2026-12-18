``attr:
title "AI tools"
kind "tool"
layer "home/desktop"
``

# AI tools

Coding agents and what they share.

- [Claude Code](claude.mg)
- [OpenCode](opencode.mg)
- [SEO](seo.mg): a CLI and MCP server both agents use
- [Extensions](extensions.mg): skills and plugins

``nix:file="home/desktop/ai/default.nix":
{ ... }:
{
  imports = [
    ./claude
    ./opencode
    ./seo
    ./extensions
  ];
}
``
