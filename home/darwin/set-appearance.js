ObjC.import("Foundation");
$.NSBundle.bundleWithPath(
  "/System/Library/PrivateFrameworks/SkyLight.framework",
).load;
ObjC.bindFunction("SLSGetAppearanceThemeLegacy", ["bool", []]);
ObjC.bindFunction("SLSSetAppearanceThemeLegacy", ["void", ["bool"]]);
function run(argv) {
  const dark = argv[0] === "dark";
  if (Boolean($.SLSGetAppearanceThemeLegacy()) !== dark)
    $.SLSSetAppearanceThemeLegacy(dark);
  if (Boolean($.SLSGetAppearanceThemeLegacy()) !== dark)
    throw new Error("macOS appearance did not change");
  return dark ? "dark" : "light";
}
