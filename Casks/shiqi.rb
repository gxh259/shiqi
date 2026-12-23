cask "shiqi" do
  version "1.7.1"
  sha256 "e491cf67e5bc536d75a08a6293fec8b52d453f54e54c73f95222e0c753ded7b4"

  url "https://github.com/gxh259/shiqi/releases/download/v#{version}/ShiQi-#{version}-universal.dmg"
  name "诗栖"
  name "ShiQi"
  desc "Offline poetry and landscape desktop wallpaper"
  homepage "https://github.com/gxh259/shiqi"

  depends_on macos: :ventura
  app "诗栖.app"
end
