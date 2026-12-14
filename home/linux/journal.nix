{
  config,
  lib,
  pkgs,
  ...
}:
# The daily note on Mod+J: Neovim in a Ghostty quick terminal, a layer-shell
# surface on the overlay layer, so it sits above a fullscreen game and neither
# niri nor Kiri tiles it. A dedicated Ghostty instance waits from login on.
# The first press (and the first after a `:q`) starts Neovim; from then on the
# key only shows or hides a surface that is already running.
let
  busName = "bot.drake.journal";

  # Also what the Quickshell journal sheet (./niri) runs, as a second Neovim
  # in its own terminal widget. This file is the one place that knows where
  # the notes live.
  setup = pkgs.writeText "journal.lua" ''
    local chalet = vim.fn.expand("~/chalet")
    local root = chalet .. "/journals/"

    local function today()
      return root .. os.date("%Y/%m/%d") .. ".mg"
    end

    local function open_today()
      local path = today()
      vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
      vim.cmd("keepalt hide edit " .. vim.fn.fnameescape(path))
    end

    vim.api.nvim_create_user_command("JournalToday", open_today, {})

    local function in_journal(name)
      return name:sub(1, #root) == root
    end

    local group = vim.api.nvim_create_augroup("journal", {})

    -- The session outlives the day it was started on: showing it again on a
    -- later day moves from the old day's note to today's. Any other file that
    -- was opened on purpose stays put.
    vim.api.nvim_create_autocmd("FocusGained", {
      group = group,
      callback = function()
        local name = vim.api.nvim_buf_get_name(0)
        if in_journal(name) and name:match("%d%d%d%d/%d%d/%d%d%.mg$") and name ~= today() then
          pcall(open_today)
        end
      end,
    })

    -- Hiding the terminal is how the journal gets put away, so that is when
    -- the note is written: nothing unsaved sits in a window nobody can see.
    vim.api.nvim_create_autocmd("FocusLost", {
      group = group,
      callback = function()
        if in_journal(vim.api.nvim_buf_get_name(0)) then
          vim.cmd("silent! update")
        end
      end,
    })

    vim.fn.mkdir(root, "p")
    vim.cmd.cd(vim.fn.fnameescape(chalet))
    open_today()
  '';

  nvim = pkgs.writeShellScript "journal-nvim" ''
    exec ${lib.getExe config.programs.neovim.finalPackage} -S ${setup}
  '';

  # `%` is doubled: systemd expands specifiers in ExecStart.
  ghosttyArgs = [
    "--class=${busName}"
    "--gtk-single-instance=true"
    # No window of its own, and it outlives a `:q`: the next toggle starts a
    # fresh Neovim.
    "--initial-window=false"
    "--quit-after-last-window-closed=false"
    "--confirm-close-surface=false"
    "--command=${nvim}"
    "--quick-terminal-position=center"
    "--quick-terminal-size=70%%,70%%"
    "--gtk-quick-terminal-layer=overlay"
    "--gtk-quick-terminal-namespace=drake-journal"
    # Exclusive: the keyboard goes to the note even when the window under it
    # is a game that never gives focus up.
    "--quick-terminal-keyboard-interactivity=exclusive"
    "--quick-terminal-autohide=false"
  ];
in
{
  lib.journal = {
    inherit nvim;

    # One exec of busctl, no shell: what Mod+J runs under niri (./niri) and
    # Plasma (./plasma.nix). The bus starts the service below if it is down.
    toggle = [
      "${pkgs.systemd}/bin/busctl"
      "--user"
      "call"
      busName
      "/${lib.replaceStrings [ "." ] [ "/" ] busName}"
      "org.gtk.Actions"
      "Activate"
      "sava{sv}"
      "toggle-quick-terminal"
      "0"
      "0"
    ];
  };

  systemd.user.services.journal = {
    Unit = {
      Description = "Journal quick terminal";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = busName;
      ExecStart = "${lib.getExe config.programs.ghostty.package} ${lib.concatStringsSep " " ghosttyArgs}";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.dataFile."dbus-1/services/${busName}.service".text = ''
    [D-BUS Service]
    Name=${busName}
    Exec=${pkgs.coreutils}/bin/false
    SystemdService=journal.service
  '';
}
