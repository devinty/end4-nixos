
{
  pkgs,
  end4-src,
  end4-pc-src,
}:

{
  end4-original = pkgs.applyPatches {
    name = "end4-original-patched";

    src = end4-src.outPath;

    patches = [
      ../patches/end4-nixos.patch
      ../patches/end4-settings.patch
      ../patches/end4-runtime.patch
    ];
  };

  end4-pc = pkgs.applyPatches {
    name = "end4-pc-patched";

    src = end4-pc-src.outPath;

    patches = [
      ../patches/end4-pc-nixos.patch
      ../patches/end4-pc-updater.patch
      ../patches/end4-pc-updates.patch
      ../patches/end4-pc-runtime.patch
    ];
  };
}
