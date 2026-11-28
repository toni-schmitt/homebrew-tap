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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.0/steadytube-macos-arm64.tar.gz"
      sha256 "78645f2b90a9941c101409ef9af4915a4f5a7e2cc661d23253db1f5bb28b8d58"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.0/steadytube-macos-x64.tar.gz"
      sha256 "681e6af4044cb672c5e2101cbfbc54f61e9a7d78db90de3d70773e179bff0cc7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.0/steadytube-linux-x64.tar.gz"
      sha256 "1547224d9dd402312a82a406303c9ce5e2ee2c6f03d6f78e1841b0954e95ab48"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v0.2.0/steadytube-linux-arm64.tar.gz"
      sha256 "60e4dcc24000278f26a72aea0cb4a5db6eca115139f6f5b67c9dce0284c59656"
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
