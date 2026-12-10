final: prev:
let
  ccacheDir = "/run/media/stschiff/D/ccache";
  firefoxAudioUnwrapped = (prev.firefox-unwrapped.override {
    enableDebugSymbols = false;
    enablePGO = false;
    enableLTO = false;
    enableCrashReporter = false;
  }).overrideAttrs (old: {
    version = "161.0-audio";
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.ccache ];
    configureFlags = (old.configureFlags or [ ]) ++ [ "--with-ccache=${final.ccache}/bin/ccache" ];
    preConfigure = ''
      export CCACHE_DIR=${ccacheDir}
      export CCACHE_COMPRESS=1
      export CCACHE_UMASK=000
      export CCACHE_BASEDIR=$NIX_BUILD_TOP
      export CCACHE_MAXSIZE=30G
    '' + (old.preConfigure or "");
    src = final.fetchFromGitHub {
      owner = "chrisheib";
      repo = "firefox";
      rev = "9b2555d4f4a602337e455bff3cbe4d785095f0a5";
      hash = "sha256-BzSzFHA3n2nbH+6ZoW6vgU+DI72BCuArma65DGAAPFc=";
    };

    patches = [ ];
    postPatch =
      (old.postPatch or "")
      + ''
        substituteInPlace toolkit/xre/nsXREDirProvider.cpp \
          --replace-fail \
          'rv = NS_NewNativeLocalFile(dirname, getter_AddRefs(localDir));' \
          'const char* pathVar = PR_GetEnv("MOZ_SYSTEM_DIR");
          rv = NS_NewNativeLocalFile(
              (pathVar && *pathVar) ? nsDependentCString(pathVar)
                                    : reinterpret_cast<const nsCString&>(dirname),
              getter_AddRefs(localDir));'

        substituteInPlace docshell/base/nsAboutRedirector.cpp \
          --replace-fail \
          '    {"buildconfig", "chrome://global/content/buildconfig.html",
             nsIAboutModule::URI_SAFE_FOR_UNTRUSTED_CONTENT |
                 nsIAboutModule::IS_SECURE_CHROME_UI},' \
          ""

        substituteInPlace toolkit/content/jar.mn \
          --replace-fail \
          "*   content/global/buildconfig.html" \
          ""

        cat > sourcestamp.txt <<'EOF'
        20261120000000
        https://github.com/chrisheib/firefox/commit/9b2555d4f4a602337e455bff3cbe4d785095f0a5
        EOF
      '';

    meta = old.meta // {
      description = "Firefox with selectable time-stretching audio engines";
      homepage = "https://github.com/chrisheib/firefox";
    };
    passthru = (old.passthru or { }) // {
      version = "161.0-audio";
    };
  });
in
{
  firefox-unwrapped = firefoxAudioUnwrapped;
  firefox = prev.wrapFirefox firefoxAudioUnwrapped {
    version = "161.0-audio";
  };
}
