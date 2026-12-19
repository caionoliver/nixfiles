{ inputs, ... }: {

  additions = final: _prev: {
    # import ../pkgs final.pkgs;
  };

  modifications = final: prev: {
    valkey = prev.valkey.overrideAttrs (oldAttrs: {
      doCheck = false;
    });

    syncthingtray = prev.syncthingtray.overrideAttrs (oldAttrs: {
      doCheck = false;
    });
  };
}
