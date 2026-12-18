``attr:
title "Discord theme"
kind "bundle"
tool "discord"
layer "home/linux"
``

# Discord theme

The hand-written parts of [Discord](discord.mg)'s stylesheet. The generated
part is in [Ramp](ramp.mg).

## Tokens

The ramp only covers neutrals. Text, accent and status colours are mapped onto
base16 slots by hand.

``css:file="home/linux/equibop/tokens.css":
/* Foreground, accent, and surface overrides supplement the generated neutral ramp. */
.theme-light,
.theme-dark,
.theme-darker,
.theme-midnight,
.visual-refresh {
  --text-default: var(--base05) !important;
  --text-feedback-critical: var(--base08) !important;
  --text-feedback-info: var(--base0D) !important;
  --text-invert: var(--base00) !important;
  --text-muted: var(--base04) !important;
  --text-status-online: var(--base0B) !important;
  --text-strong: var(--base05) !important;
  --text-subtle: var(--base04) !important;

  --text-code: var(--base05) !important;
  --text-code-addition: var(--base0B) !important;
  --text-code-attribute: var(--base0D) !important;
  --text-code-builtin: var(--base09) !important;
  --text-code-bullet: var(--base0D) !important;
  --text-code-comment: var(--base03) !important;
  --text-code-decorator: var(--base09) !important;
  --text-code-deletion: var(--base08) !important;
  --text-code-error: var(--base08) !important;
  --text-code-escape: var(--base0E) !important;
  --text-code-keyword: var(--base08) !important;
  --text-code-link: var(--base0D) !important;
  --text-code-namespace: var(--base0D) !important;
  --text-code-number: var(--base09) !important;
  --text-code-operator: var(--base08) !important;
  --text-code-property: var(--base0C) !important;
  --text-code-regexp: var(--base0B) !important;
  --text-code-section: var(--base08) !important;
  --text-code-string: var(--base0B) !important;
  --text-code-tag: var(--base0E) !important;
  --text-code-title: var(--base0D) !important;
  --text-code-type: var(--base0E) !important;
  --text-code-variable: var(--base05) !important;

  --icon-default: var(--base05) !important;
  --icon-feedback-critical: var(--base08) !important;
  --icon-feedback-info: var(--base0D) !important;
  --icon-feedback-positive: var(--base0B) !important;
  --icon-feedback-warning: var(--base0A) !important;
  --icon-muted: var(--base04) !important;
  --icon-strong: var(--base05) !important;
  --icon-subtle: var(--base04) !important;

  --interactive-background-active: var(--base02) !important;
  --interactive-background-hover: var(--base01) !important;
  --interactive-background-selected: var(--base02) !important;
  --interactive-icon-active: var(--base05) !important;
  --interactive-icon-default: var(--base04) !important;
  --interactive-icon-hover: var(--base05) !important;
  --interactive-text-active: var(--base05) !important;
  --interactive-text-default: var(--base05) !important;
  --interactive-text-hover: var(--base05) !important;

  --button-outline-primary-text: var(--base05) !important;
  --control-critical-secondary-text-active: var(--base08) !important;
  --control-critical-secondary-text-default: var(--base08) !important;
  --control-critical-secondary-text-hover: var(--base08) !important;
  --control-icon-only-icon-active: var(--base05) !important;
  --control-icon-only-icon-default: var(--base04) !important;
  --control-icon-only-icon-hover: var(--base05) !important;
  --control-secondary-text-active: var(--base05) !important;
  --control-secondary-text-default: var(--base05) !important;
  --control-secondary-text-hover: var(--base05) !important;

  --input-background-default: var(--base02) !important;
  --input-border: var(--base02) !important;
  --input-placeholder-text-default: var(--base03) !important;
  --input-text-default: var(--base05) !important;

  --reaction-text-active: var(--base05) !important;
  --reaction-text-default: var(--base04) !important;
  --reaction-text-hover: var(--base05) !important;
  --reaction-text-reacted-default: var(--base0B) !important;
  /* Tint the reacted pill with the same accent as its count and border. */
  --reaction-background-reacted-default: color-mix(
    in oklab,
    var(--base0B) 15%,
    transparent
  ) !important;
  --reaction-background-reacted-hover: color-mix(
    in oklab,
    var(--base0B) 22%,
    transparent
  ) !important;
  --reaction-border-reacted-default: var(--base0B) !important;

  --notice-background-critical: var(--base01) !important;
  --notice-background-warning: var(--base01) !important;
  --notice-text-critical: var(--base08) !important;
  --notice-text-warning: var(--base0A) !important;

  --primary-330: var(--base04) !important;
  --primary-400: var(--base04) !important;

  --background-mod-muted: var(--base01) !important;
  --background-mod-normal: var(--base02) !important;
  --background-mod-strong: var(--base02) !important;
  --card-primary-pressed-bg: var(--base02) !important;
  --custom-poll-style-image-background: var(--base01) !important;
  --scrollbar-auto-scrollbar-color-thumb: var(--base03) !important;
  --spoiler-revealed-background: var(--base01) !important;

  --channeltabs-white: var(--base05) !important;

  /* ANSI codeblocks use chromatic primitives outside the neutral ramp. */
  --ansi-black: var(--base00) !important;
  --ansi-red: var(--base08) !important;
  --ansi-green: var(--base0B) !important;
  --ansi-yellow: var(--base0A) !important;
  --ansi-blue: var(--base0D) !important;
  --ansi-magenta: var(--base0E) !important;
  --ansi-cyan: var(--base0C) !important;
  --ansi-white: var(--base05) !important;
  --ansi-bright-black: var(--base03) !important;
  --ansi-bright-red: var(--base08) !important;
  --ansi-bright-green: var(--base0B) !important;
  --ansi-bright-yellow: var(--base0A) !important;
  --ansi-bright-blue: var(--base0D) !important;
  --ansi-bright-magenta: var(--base0E) !important;
  --ansi-bright-cyan: var(--base0C) !important;
  --ansi-bright-white: var(--base07) !important;
}

/* Discord's in-app Light theme paints selected pills from brand primitives,
   skipping the semantic tokens: --brand-160 is an unmapped near-white fill and
   Stylix maps its --brand-560 text to base01. Reuse the reacted pair instead. */
.theme-light {
  --brand-160: var(--reaction-background-reacted-default) !important;
  --brand-560: var(--reaction-text-reacted-default) !important;
}

/* Increase selection contrast over Stylix's base02 highlight. */
::selection {
  background-color: var(--base0D) !important;
  color: var(--base00) !important;
}
``

## Layout

The server bar moves to the right edge of the window, where
[Glide](../glide/glide.mg) keeps its tabs. The selectors are Discord's hashed class
names, so a Discord update can silently undo this.

``css:file="home/linux/equibop/layout.css":
/* Channel list on the left, server bar at the right window edge (matches
 * Glide's tabs).
 *
 * Discord lays the app out as one grid (.base_pog62O) whose server bar and
 * channel list share a subgrid sidebar; the resize handle and user panel are
 * positioned inside it. So the sidebar keeps the left column for the channel
 * list, and the server bar is positioned out of it, over a reserved column.
 * Hashed class names come from Discord's shipped CSS: if Discord renames
 * them, this silently stops applying. */
.base_pog62O {
  grid-template-areas:
    "titleBar titleBar titleBar"
    "notice notice guildsList"
    "channelsList page guildsList" !important;
  grid-template-columns: [start] min-content [channelsEnd] 1fr [pageEnd] min-content [end] !important;
}

/* Out of flow, the server bar can't size its column. Reserve it only while
   the bar shows, so fullscreen leaves no gap. */
.base_pog62O:has(
  .sidebar_pog62O:not(.hidden_pog62O) .wrapper_5dqHTG:not(.hidden_5dqHTG)
) {
  grid-template-columns:
    [start] min-content [channelsEnd] 1fr [pageEnd] var(
      --custom-guild-list-width
    )
    [end] !important;
}

.sidebar_pog62O {
  overflow: visible !important;
}

.sidebar_pog62O .wrapper_5dqHTG {
  grid-area: auto !important;
  position: absolute !important;
  inset-block: 0 !important;
  inset-inline-start: calc(100vw - var(--custom-guild-list-width)) !important;
  margin-bottom: 0 !important;
}

/* The sidebar's width used to include the server bar; now it's all channels,
   and the list sets it because a subgrid ignores its own width. */
.sidebarList_pog62O {
  width: var(--custom-guild-sidebar-width) !important;
}

/* The frame edge moves from the channel list to the page. */
.sidebarList_pog62O {
  border-inline-start: none !important;
}

.sidebarListRounded_pog62O {
  border-start-start-radius: 0 !important;
}

.page_pog62O {
  border-inline-end: 1px solid var(--app-frame-border);
}

/* Active/unread pills on the server bar's outer (right) edge. The pill
 * (.wrapper__o8_Xq > .item__o8_Xq) sits in an unstyled container, so pin it
 * against the guild list item instead, and mirror the notch itself. */
.listItem_rwEpIL :has(> .wrapper__o8_Xq) {
  position: static !important;
}

.listItem_rwEpIL .wrapper__o8_Xq {
  position: absolute !important;
  top: 0 !important;
  bottom: 0 !important;
  height: auto !important;
  inset-inline-start: auto !important;
  inset-inline-end: 0 !important;
}

.item__o8_Xq {
  margin-inline-start: 0 !important;
  inset-inline-start: auto !important;
  inset-inline-end: -4px !important;
  border-radius: 4px 0 0 4px !important;
  transform: translateX(4px) translateZ(0) !important;
}

.item__o8_Xq.visible__o8_Xq {
  transform: translateX(0) translateZ(0) !important;
}

.small__o8_Xq .item__o8_Xq {
  border-radius: var(--radius-round) 0 0 var(--radius-round) !important;
}

/* Friends page: drop the Active Now column. */
.nowPlayingColumn_zrUwGA {
  display: none !important;
}

/* Drop the member list beside the chat. */
.container_86es0b,
.membersWrap_86es0b {
  display: none !important;
}
``
