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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.4/steadytube-macos-arm64.tar.gz"
      sha256 "33feb9ac1fdfe86b5218ad5e8ce2d6c634c24817341afa2799df2a3026a500e6"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.4/steadytube-macos-x64.tar.gz"
      sha256 "c978295aa0d6ec7aacf3046b763663f4e76b2235f602d1b053a25aaebd7f5ee0"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.4/steadytube-linux-x64.tar.gz"
      sha256 "a5c6741b5788d79003c34dc7480a4df570f269a1e28d01ce8c6507a38116b149"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.4/steadytube-linux-arm64.tar.gz"
      sha256 "7aedabec2b3cc08115d78674b2916c41ffa4178d63c8780247e8a2ffc254af65"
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
