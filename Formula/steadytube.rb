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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.0/steadytube-macos-arm64.tar.gz"
      sha256 "9408f8dbd21b2828d4e432e2731243f4831238913dfcbc612e5aead6ff3eac3f"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.0/steadytube-macos-x64.tar.gz"
      sha256 "33211b32c1860356a727e7763913a6a4085d83894429f63bc7be463bf0dc0f9b"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.0/steadytube-linux-x64.tar.gz"
      sha256 "a30de8c3b28f6779cb0e27914e58f9c96305dc5fa462bf8dc8ee1cc63736b9a9"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.0/steadytube-linux-arm64.tar.gz"
      sha256 "2e2cf140ced3a0821f080df883399a3c9614e6020273871cec15fd1cd94196fc"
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
