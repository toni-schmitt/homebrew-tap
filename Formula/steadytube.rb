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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.1.0/steadytube-macos-arm64.tar.gz"
      sha256 "1b4c6a155245d6d4f33a9f143c3f8b10d7c5d0cb78fb05a3dcb3d5c74cce68ec"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.1.0/steadytube-macos-x64.tar.gz"
      sha256 "3244beb65936e82426ffb23b124d6d68b53b6e69db32428304044b815d4ddf60"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.1.0/steadytube-linux-x64.tar.gz"
      sha256 "4e018830c9ef482f452a5a492c6d38120b903a969f2c65efddc638799c0eab06"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.1.0/steadytube-linux-arm64.tar.gz"
      sha256 "b2c92614d0aea10c652eda97b31d9657e6bf7c5f833eb58ab2678b3e861d3737"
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
