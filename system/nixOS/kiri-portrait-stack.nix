{ inputs, pkgs, ... }:
# Kiri, patched so a portrait output (taller than wide: desktop's DP-3) stacks
# windows in one column, up to three, instead of opening a column per window.
# Same idea as scripts/niri-layout.janet under niri, minus the overflow
# scrolling: a column always splits exactly one screen's height. A fourth
# window starts a new column, and later ones stack there.
#
# Every edit is --replace-fail, so a Kiri update that moves this code fails
# the build here instead of silently dropping the behaviour.
{
  programs.kiri.package =
    (pkgs.callPackage "${inputs.kiri}/nix/package.nix" { }).overrideAttrs
      (old: {
        postPatch = (old.postPatch or "") + ''
          # Grid: the column a window joins on a portrait output, or null for a new column.
          substituteInPlace src/lib/layout/Grid.ts --replace-fail \
          '    public getLastFocusedColumn() {
          ' \
          '    // dotfiles patch: a portrait output stacks windows in one column, up to three
              public getStackColumn(): Column|null {
                  const area = this.desktop.tilingArea;
                  if (area.height <= area.width) {
                      return null;
                  }
                  const column = this.getLastFocusedColumn() ?? this.getLastColumn();
                  return column !== null && column.getWindowCount() < 3 ? column : null;
              }

              public getLastFocusedColumn() {
          '

          # Every column on a portrait output is full width: when a window joins it…
          substituteInPlace src/lib/layout/Column.ts --replace-fail \
          '        if (this.width === 0) {
                      this.setWidth(window.client.preferredWidth, false);' \
          '        const portraitArea = this.grid.desktop.tilingArea;
                  if (portraitArea.height > portraitArea.width) {
                      this.setWidth(portraitArea.width, false);
                  } else if (this.width === 0) {
                      this.setWidth(window.client.preferredWidth, false);'

          # …and when a whole column moves onto that output.
          substituteInPlace src/lib/layout/Column.ts --replace-fail \
          '            this.refitToArea(fromArea.width, this.width, this.fixedWidth, fromArea.height);
                      for (const window' \
          '            this.refitToArea(fromArea.width, this.width, this.fixedWidth, fromArea.height);
                      const portraitArea = targetGrid.desktop.tilingArea;
                      if (portraitArea.height > portraitArea.width) {
                          this.setWidth(portraitArea.width, false);
                      }
                      for (const window'

          # A newly tiled window.
          substituteInPlace src/lib/world/clientState/Tiled.ts --replace-fail \
          '            } else {
                          const previousColumn = grid.getLastFocusedColumn();' \
          '            } else if (grid.getStackColumn() !== null) {
                          column = grid.getStackColumn()!;
                          window = new Window(client, column);
                      } else {
                          const previousColumn = grid.getLastFocusedColumn();'

          # A tiled window whose output or desktop changed outside Kiri.
          substituteInPlace src/lib/world/clientState/Tiled.ts --replace-fail \
          '            const newColumn = new Column(grid, grid.getLastFocusedColumn() ?? grid.getLastColumn());
                      const passFocus' \
          '            const newColumn = grid.getStackColumn() ?? new Column(grid, grid.getLastFocusedColumn() ?? grid.getLastColumn());
                      const passFocus'

          # window-move-to-monitor-*.
          substituteInPlace src/lib/keyBindings/Actions.ts --replace-fail \
          '        const newColumn = new Column(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                  const fromWidth = column.getRegularWidth();
                  const fixed = column.fixedWidth;
                  holdCursorWarp(() => {
                      window.moveToColumn(newColumn, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                      newColumn.refitToArea(fromArea.width, fromWidth, fixed, fromArea.height);' \
          '        const stack = newGrid.getStackColumn();
                  const newColumn = stack ?? new Column(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                  const fromWidth = column.getRegularWidth();
                  const fixed = column.fixedWidth;
                  holdCursorWarp(() => {
                      window.moveToColumn(newColumn, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                      if (stack === null) {
                          newColumn.refitToArea(fromArea.width, fromWidth, fixed, fromArea.height);
                      }'

          # column-move-to-monitor-* (window-move-to-monitor-* lands here for a lone window).
          substituteInPlace src/lib/keyBindings/Actions.ts --replace-fail \
          '        column.homeOutput = undefined;
                  holdCursorWarp(() => {
                      column.moveToGrid(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());' \
          '        column.homeOutput = undefined;
                  const stack = column.getWindowCount() === 1 ? newGrid.getStackColumn() : null;
                  holdCursorWarp(() => {
                      if (stack !== null) {
                          window.moveToColumn(stack, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                      } else {
                          column.moveToGrid(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                      }'

          # column-move-to-desktop-* (window-move-to-desktop-* lands here for a lone window).
          substituteInPlace src/lib/keyBindings/Actions.ts --replace-fail \
          '        const wasFocused = window.isFocused();
                  column.moveToGrid(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());' \
          '        const wasFocused = window.isFocused();
                  const stack = column.getWindowCount() === 1 ? newGrid.getStackColumn() : null;
                  if (stack !== null) {
                      window.moveToColumn(stack, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                      window.client.kwinClient.desktops = [newGrid.desktop.kwinDesktop];
                  } else {
                      column.moveToGrid(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                  }'

          # window-move-to-desktop-*.
          substituteInPlace src/lib/keyBindings/Actions.ts --replace-fail \
          '        const newColumn = new Column(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                  window.moveToColumn(newColumn, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                  window.client.kwinClient.desktops' \
          '        const newColumn = newGrid.getStackColumn() ?? new Column(newGrid, newGrid.getLastFocusedColumn() ?? newGrid.getLastColumn());
                  window.moveToColumn(newColumn, true, wasFocused ? FocusPassing.Type.Immediate : FocusPassing.Type.None);
                  window.client.kwinClient.desktops'
        '';
      });
}
