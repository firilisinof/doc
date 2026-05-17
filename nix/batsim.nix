{ stdenv, lib
, meson, ninja, pkg-config
, simgrid, intervalset, boost, rapidjson, redox, zeromq, docopt_cpp, pugixml
, debug ? false
}:

stdenv.mkDerivation rec {
  name = "batsim";

  src = lib.sourceByRegex ../batsim [
    "^meson\.build$"
    "^meson_options\.txt$"
    "^src(/.*)?$"
    "^test(/.*)?$"
    "^tools(/.*)?$"
    "^events(/.*)?$"
    "^platforms(/.*)?$"
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];
  # runtimeDeps is used to generate multi-layered docker contained
  runtimeDeps = [
    simgrid
    intervalset
    rapidjson
    redox
    zeromq
    docopt_cpp
    pugixml
  ];
  buildInputs = [
    boost
  ] ++ runtimeDeps;

  ninjaFlags = [ "-v" ];
  enableParallelBuilding = true;

  mesonBuildType = if debug then "debug" else "release";
  CXXFLAGS = if debug then "-O0" else "";
  hardeningDisable = if debug then [ "fortify" ] else [];
  dontStrip = debug;
}