{ stdenv, lib
, meson, ninja, pkg-config
, boost, gmp, rapidjson, intervalset, loguru, redox, cppzmq, zeromq
, debug ? false
}:

stdenv.mkDerivation {
  name = "batsched";

  src = lib.sourceByRegex ../batsched [
    "^meson\.build$"
    "^src(/.*)?$"
    "^test(/.*)?$"
    "^cmake(/.*)?$"
  ];

  # Temporary hack. Meson is no longer able to pick up Boost automatically.
  # https://github.com/NixOS/nixpkgs/issues/86131
  BOOST_INCLUDEDIR = "${lib.getDev boost}/include";
  BOOST_LIBRARYDIR = "${lib.getLib boost}/lib";

  nativeBuildInputs = [ meson ninja pkg-config ];
  buildInputs = [ boost gmp rapidjson intervalset loguru redox cppzmq zeromq ];

  ninjaFlags = [ "-v" ];
  mesonFlags = [ "-Dcpp_std=c++14" ];

  mesonBuildType = if debug then "debug" else "release";
  CXXFLAGS = if debug then "-O0" else "";
  hardeningDisable = if debug then [ "fortify" ] else [];
  dontStrip = debug;
}