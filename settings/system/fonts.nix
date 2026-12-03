{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    noto-fonts
    lxgw-wenkai
    cloudtide.fonts
    noto-fonts-cjk-serif
    noto-fonts-cjk-sans
  ];

}
