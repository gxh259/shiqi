cask "shiqi" do
  version "1.7.2"
  sha256 "aa2d4e0110b9df4add4b86c7737e6925cb14d0dde2b941e7f7ce5985d4ad87bd"

  url "https://github.com/gxh259/shiqi/releases/download/v#{version}/ShiQi-#{version}-universal.dmg"
  name "诗栖"
  name "ShiQi"
  desc "Offline poetry and landscape desktop wallpaper"
  homepage "https://github.com/gxh259/shiqi"

  depends_on macos: :ventura
  app "诗栖.app"
end
