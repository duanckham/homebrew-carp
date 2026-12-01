class Carp < Formula
  desc "Cloudflare WARP client over MASQUE"
  homepage "https://github.com/duanckham/carp"
  url "https://github.com/duanckham/carp/releases/download/carp-release-0.1.0-0f38e6a4939e/carp-0.1.0-0f38e6a4939e-macos-universal.tar.gz"
  sha256 "3d3273075ed9cb7e4a262fb63174ddde9955b6661277b8c64429ad1aad947e51"
  version "0.1.0"
  revision 1796094735
  license "MIT"

  depends_on :macos

  def install
    bin.install "carp"
  end

  test do
    assert_match "carp version", shell_output("#{bin}/carp --version")
  end
end
