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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.2/steadytube-macos-arm64.tar.gz"
      sha256 "e523fbc53b9657a07cd29c00dd80e032d2dbc1a521429f65ed4d6633b6d12506"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.2/steadytube-macos-x64.tar.gz"
      sha256 "8cdcc2820952470033bb681706028194e7e3242c81a86dacebf828e478d27b66"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.2/steadytube-linux-x64.tar.gz"
      sha256 "9c09874ed89f12ce12c9122b7107d32cf1bb8b2b914bbff118097a3dd492c453"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.2/steadytube-linux-arm64.tar.gz"
      sha256 "1cfdb7f506f07a35ee604364feda1f01d90ff51ce821217a363df1e054b5dc16"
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
