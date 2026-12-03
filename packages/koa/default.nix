{
  lib,
  rustPlatform,
  janet,
  src,
}:
let
  cargoPackage = (lib.importTOML "${src}/Cargo.toml").package;
in
rustPlatform.buildRustPackage {
  pname = cargoPackage.name;
  version = "${cargoPackage.version}-unstable-${src.lastModifiedDate or "unknown"}";
  inherit src;

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    outputHashes = {
      "janet-binds-0.1.0" = "sha256-GTDV78DMJrxtrjlSsBAYnjq74g93DDi5eT8yq/srz6I=";
      "tree-sitter-janet-simple-0.0.8" = "sha256-as6ypKcrI3zIVLZgpgIRLNIDtvXj6ukiEeht9fyXG5o=";
    };
  };

  # Janet's amalgamation only emits the out-of-line janet_wrap_integer for
  # NaN-boxed builds, but aarch64 forces JANET_NO_NANBOX, so janet-binds fails
  # to link there. Define the missing symbol in the vendored copy.
  postPatch = ''
    janetc=$(echo "$cargoDepsCopy"/janet-binds-*/csrc/janet.c)
    test -f "$janetc"
    cat >> "$janetc" <<'EOF'

    #ifdef JANET_NO_NANBOX
    Janet (janet_wrap_integer)(int32_t x) {
        return janet_wrap_number((double) x);
    }
    #endif
    EOF
  '';

  # build.rs compiles runtime/koa into a jimage with `janet`; janet-binds runs bindgen.
  nativeBuildInputs = [
    janet
    rustPlatform.bindgenHook
  ];

  # Tests drive a headless UI and Janet test suites; not needed to ship the binary.
  doCheck = false;

  meta = {
    inherit (cargoPackage) description;
    homepage = cargoPackage.repository;
    license = lib.licenses.gpl2Only;
    mainProgram = "koa";
  };
}
