# Generated from packaging/steadytube.rb.tmpl in toni-schmitt/steadytube by
# the update workflow of toni-schmitt/homebrew-tap, which fills in the version
# and each tarball's checksum from the release being published.
#
# Edit the template, never the generated file: the next release overwrites it.
class Steadytube < Formula
  desc "Local IPv4 Invidious bridge for stock FreeTube"
  homepage "https://github.com/toni-schmitt/steadytube"
  license "MIT"

  depends_on "deno"
  depends_on "ffmpeg"
  depends_on "yt-dlp"

  on_macos do
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.5/steadytube-macos-arm64.tar.gz"
      sha256 "f18c23d42ed6244b856bba075f2848e8025663ce8ff9d6d604159a9dc6d5738b"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.5/steadytube-macos-x64.tar.gz"
      sha256 "f4eabd9d1c62be8b5a73766d686e41bc2a960166349519cf785fee8a53d4116b"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.5/steadytube-linux-x64.tar.gz"
      sha256 "17e8fdc428b61884f75b2f3b80273953d7a328b89a865940308dc71c72577ea5"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.5/steadytube-linux-arm64.tar.gz"
      sha256 "6b6122b1613a9fefa44ee8ce49a7010aa98c3e52718c57e61a7ee55e25ce1a15"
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

      To play members-only and age-restricted videos too, sign in to YouTube:

        steadytube setup

      Optional config file: ~/.config/steadytube/config.json
    EOS
  end

  test do
    assert_match "steadytube", shell_output("#{bin}/steadytube --version")
  end
end
