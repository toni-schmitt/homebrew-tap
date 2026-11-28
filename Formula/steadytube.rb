# Generated from packaging/steadytube.rb.tmpl in
# toni-schmitt/steadytube by the `update-tap` job of that repo's release
# workflow, which substitutes the version and each tarball's checksum from
# the release being published.
#
# Edit the template, never this file: the next release overwrites it.
class Steadytube < Formula
  desc "Local IPv4 Invidious bridge for stock FreeTube"
  homepage "https://github.com/toni-schmitt/steadytube"
  license "MIT"

  depends_on "deno"
  depends_on "ffmpeg"
  depends_on "yt-dlp"

  on_macos do
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.1/steadytube-macos-arm64.tar.gz"
      sha256 "f124674070a9aacbb6846af575d3a733bbf03894121845ab4c63b3b94f44ad87"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.1/steadytube-macos-x64.tar.gz"
      sha256 "1d1d7f8661c2e398451a4cb1410eee4e3dfa26f6edabe0df0b661f40d0d69282"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.1/steadytube-linux-x64.tar.gz"
      sha256 "7dda9f75b136f4c76a79481459749b13f51c39009cc99e3869dc8a3730c7ac91"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.1/steadytube-linux-arm64.tar.gz"
      sha256 "4c0145a6b3c135f7e252f190fbb54061e9cf99578442e602325292ebf759f621"
    end
  end

  def install
    bin.install "steadytube"
    doc.install "LICENSE", "THIRD_PARTY_NOTICES.txt"
  end

  service do
    run [opt_bin/"steadytube"]
    keep_alive crashed: true
    environment_variables PATH: std_service_path_env
    log_path var/"log/steadytube.log"
    error_log_path var/"log/steadytube.log"
  end

  def caveats
    <<~EOS
      Start SteadyTube in the background (starts automatically on login):

        brew services start steadytube

      Then open FreeTube -> Settings -> General Settings:
        - Preferred API Backend: Invidious API
        - Invidious Instance:    http://127.0.0.1:8787
        - Revert to non-preferred backend on failure: ON

      Optional config file: ~/.config/steadytube/config.json
    EOS
  end

  test do
    assert_match "steadytube", shell_output("#{bin}/steadytube --version")
  end
end
