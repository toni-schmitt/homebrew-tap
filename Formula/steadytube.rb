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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.2/steadytube-macos-arm64.tar.gz"
      sha256 "5dad8326e41d72adc539b2950a1424462f64de5076352c93ad7c0af293c51ae7"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.2/steadytube-macos-x64.tar.gz"
      sha256 "d7a7aab68a54db6c16da36b56fcfa017a677aa9a8791f216c9e97d3d6fbb4d31"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.2/steadytube-linux-x64.tar.gz"
      sha256 "a50c2517ae53d4965dd51ffe04289e81148796afeba4928b5d859475ba7296af"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.2/steadytube-linux-arm64.tar.gz"
      sha256 "f80a8a26896cd49b3df75f0884088d4ca5ad3f6b6cd085d2d24d1bf7b11c36ae"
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
