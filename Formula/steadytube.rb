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
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.1/steadytube-macos-arm64.tar.gz"
      sha256 "0aff842defe832a309083320bf8fff3c54de676f271f19f70297cff2e96af47e"
    end
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.1/steadytube-macos-x64.tar.gz"
      sha256 "0c60d5bf28ee6995a4276ce794d14c2340f825cadf0819b02eeafc621d67d4e7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.1/steadytube-linux-x64.tar.gz"
      sha256 "c15541116c4a58ac556b70e8502bb8c57bd113e2475268a3171cd6b7047489d7"
    end
    on_arm do
      url "https://github.com/toni-schmitt/steadytube/releases/download/v2026.12.1/steadytube-linux-arm64.tar.gz"
      sha256 "7d7e59e85164fd6c57cf5dd8c79b23655edafe8015eefa82f5f61c2e8144952c"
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
