{ stdenv, lib, cmake, perl, python3, boost, nlohmann_json, eigen
, debug ? false
, optimize ? (!debug)
}:

let
  optionOnOff = option: if option then "on" else "off";
in

stdenv.mkDerivation {
  name = "simgrid";

  src = lib.sourceByRegex ../simgrid [
    "^CMakeLists\.txt$"
    "^MANIFEST\.in(\.in)?$"
    "^FindSimGrid\.cmake$"
    "^COPYING$"
    "^LICENSE-LGPL-2\.1$"
    "^ChangeLog$"
    "^NEWS$"
    "^AUTHORS$"
    "^include(/.*)?$"
    "^src(/.*)?$"
    "^tools(/.*)?$"
    "^contrib(/.*)?$"
    "^teshsuite(/.*)?$"
    "^examples(/.*)?$"
  ];

  propagatedBuildInputs = [ nlohmann_json boost ];
  nativeBuildInputs = [ cmake perl python3 eigen ];

  # "Release" does not work. non-debug mode is Debug compiled with optimization
  cmakeBuildType = "Debug";
  cmakeFlags = [
    "-Denable_java=off"
    "-Denable_python=off"
    "-Denable_fortran=off"
    "-Denable_msg=off"
    "-Denable_documentation=off"
    "-Denable_model-checking=off"
    "-Denable_ns3=off"
    "-Denable_lua=off"
    "-Denable_maintainer_mode=off"
    "-Denable_mallocators=on"
    "-Denable_debug=on"
    "-Denable_smpi=on"
    "-Denable_compile_warnings=off"
    "-Denable_compile_optimizations=${optionOnOff optimize}"
    "-Denable_lto=${optionOnOff optimize}"
  ];
  makeFlags = lib.optional debug "VERBOSE=1";

  preBuild = ''
    patchShebangs ..
  '';

  # needed by tests (so libsimgrid.so is found)
  preConfigure = ''
    export LD_LIBRARY_PATH="$PWD/build/lib"
  '';

  doCheck = stdenv.hostPlatform.isLinux;
  preCheck = ''
    cat <<EOW >CTestCustom.cmake
    SET(CTEST_CUSTOM_TESTS_IGNORE smpi-replay-multiple)
    EOW
    make tests -j $NIX_BUILD_CORES
  '';

  hardeningDisable = lib.optionals debug [ "fortify" ];
  dontStrip = debug;
}
